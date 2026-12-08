#!/usr/bin/python3
"""Claude Code PreToolUse hook (Bash).

Blocks `pkill` and `killall` (and `pgrep` feeding a `kill`) when the pattern would
hit more than the caller's own process. It asks the system what the command would
match right now, with the same arguments, and denies when the matches include a
GUI app, a system process, a shell or an agent session, or when there are many.

Why: `pkill -f "cat" -n` once killed every app on the machine. `-f` matches the
full command line, "cat" is inside "/Applications/", and BSD pkill reads a flag
placed after the pattern as a second pattern.

The hook fails open: on any error of its own it allows the command.
"""

import json
import os
import re
import shlex
import subprocess
import sys

MAX_MATCHES = 8
HOME = os.path.expanduser("~")
PROTECTED_PREFIXES = ("/Applications/", "/System/", "/Library/", "/usr/libexec/", "/usr/sbin/",
                      "/sbin/", HOME + "/Applications/", HOME + "/Library/")
PROTECTED_NAMES = {"claude", "codex", "login", "tmux", "rex", "Rex",
                   "launchd", "WindowServer", "loginwindow", "Finder", "Dock", "sshd", "ssh"}
SHELLS = {"bash", "sh", "zsh", "dash"}
WRAPPERS = {"command", "exec", "builtin", "nohup", "time", "sudo", "env", "nice", "timeout",
            "caffeinate", "xargs", "then", "do", "else", "if", "while", "until"}
ASSIGN = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*=")
SUBST = re.compile(r"\$\(((?:[^()]|\([^()]*\))*)\)|`([^`]*)`")
SIGNAL = re.compile(r"^-(\d+|(SIG)?[A-Z]{2,}[A-Z0-9]*)$")
PUNCT = set("();<>|&")
HINT = ("Kill by PID instead: find it with `pgrep -fl '<pattern>'` or `lsof -ti :<port>`, check the list, "
        "then `kill <pid>`. Or use a pattern that matches only your own process.")


def deny(reason):
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": "deny",
        "permissionDecisionReason": f"{reason} {HINT}"}}))
    sys.exit(0)


def simple_commands(text, depth=0):
    """Yield (argv, unresolved) for each simple command, also inside $(...), backticks and `sh -c`."""
    if depth > 4:
        return
    for m in SUBST.finditer(text):
        yield from simple_commands(m.group(1) or m.group(2) or "", depth + 1)
    try:
        lex = shlex.shlex(text, posix=True, punctuation_chars=True)
        lex.whitespace_split = True
        tokens = list(lex)
    except ValueError:
        tokens = text.split()
    seg, skip = [], False
    for tok in tokens + [";"]:
        if skip:
            skip = False
            continue
        if tok and set(tok) <= PUNCT:
            if "<" in tok or ">" in tok:  # a redirect: drop its fd number and its target
                if seg and seg[-1].isdigit():
                    seg.pop()
                skip = True
                continue
            if seg:
                yield from head(seg, depth)
            seg = []
            continue
        seg.append(tok)


def head(seg, depth):
    """Strip assignments and wrapper words, then yield the command, or recurse into `sh -c`."""
    i = 0
    while i < len(seg):
        w = seg[i]
        if ASSIGN.match(w):
            i += 1
        elif os.path.basename(w) in WRAPPERS:
            i += 1
            while i < len(seg) and (seg[i].startswith("-") or seg[i].replace(".", "").isdigit()
                                    or ASSIGN.match(seg[i]) or seg[i] == "{}"):
                i += 1
        else:
            break
    argv = seg[i:]
    if not argv:
        return
    name = os.path.basename(argv[0])
    if name in SHELLS and "-c" in argv:
        j = argv.index("-c")
        if j + 1 < len(argv):
            yield from simple_commands(argv[j + 1], depth + 1)
        return
    yield [name] + argv[1:]


def pgrep(args):
    """Return [(pid, command)] for what pgrep matches with these arguments."""
    try:
        out = subprocess.run(["/usr/bin/pgrep"] + args, capture_output=True, text=True, timeout=3)
    except Exception:
        return []
    pids = [p for p in out.stdout.split() if p.isdigit()]
    if not pids:
        return []
    ps = subprocess.run(["/bin/ps", "-o", "pid=,command=", "-p", ",".join(pids)],
                        capture_output=True, text=True, timeout=3)
    rows = []
    for line in ps.stdout.splitlines():
        pid, _, cmd = line.strip().partition(" ")
        rows.append((pid, cmd.strip()))
    return rows


def protected(cmd):
    words = cmd.split(" ")
    name = os.path.basename(words[0]).lstrip("-")
    if name in SHELLS | {"fish"}:
        # A shell that runs one command (`zsh -c "next start"`) is a task and may be killed.
        # A login or interactive shell is someone's terminal.
        return "-c" not in words[1:3]
    return (cmd.startswith(PROTECTED_PREFIXES) or ".app/Contents/" in cmd or name in PROTECTED_NAMES)


def pkill_to_pgrep(args):
    """pkill takes pgrep's selection flags plus a signal. Drop the signal and -I."""
    out, i = [], 0
    while i < len(args):
        a = args[i]
        if SIGNAL.match(a) or a == "-I":
            pass
        elif a == "-signal" and i + 1 < len(args):
            i += 1
        else:
            out.append(a)
        i += 1
    return out


def killall_to_pgreps(args):
    """killall matches whole process names (a regex with -m). One pgrep call per name."""
    regex, names, i = False, [], 0
    while i < len(args):
        a = args[i]
        if a in ("-u", "-t", "-c", "-s") and i + 1 < len(args):
            i += 1
        elif a == "-m":
            regex = True
        elif a.startswith("-"):
            pass
        else:
            names.append(a)
        i += 1
    return [([] if regex else ["-x"]) + ["--", n] for n in names]


def literal_len(args):
    """Length of the literal part of the patterns, for commands that cannot be resolved here."""
    pats = [a for a in args if not a.startswith("-")]
    return min((len(re.sub(r"\$\{?[A-Za-z_][A-Za-z0-9_]*\}?|\$\([^)]*\)|`[^`]*`", "", p).strip()) for p in pats),
               default=0)


def check(name, args, shown):
    if any("$" in a or "`" in a for a in args):
        # A variable or a substitution: the hook cannot know the value. Judge the literal part.
        if literal_len(args) < 6:
            deny(f"`{shown}` has a pattern that is mostly a variable, so it cannot be checked.")
        return
    calls = killall_to_pgreps(args) if name == "killall" else [pkill_to_pgrep(args)]
    rows = {}
    for call in calls:
        for pid, cmd in pgrep(call):
            rows[pid] = cmd
    if not rows:
        return
    bad = [(p, c) for p, c in rows.items() if protected(c)]
    if not bad and len(rows) <= MAX_MATCHES:
        return
    sample = "; ".join(f"{p} {c[:70]}" for p, c in (bad or list(rows.items()))[:5])
    what = (f"{len(bad)} of them an app, a system process, a terminal shell or an agent session" if bad
            else f"more than {MAX_MATCHES}")
    n = "1 process" if len(rows) == 1 else f"{len(rows)} processes"
    deny(f"`{shown}` would kill {n} right now, {what}. For example: {sample}.")


def main():
    data = json.load(sys.stdin)
    if data.get("tool_name") != "Bash":
        return
    text = data.get("tool_input", {}).get("command", "")
    if not re.search(r"\b(pkill|killall|pgrep)\b", text):
        return
    cmds = list(simple_commands(text))
    kills = any(c[0] == "kill" for c in cmds)
    for c in cmds:
        if c[0] in ("pkill", "killall") or (c[0] == "pgrep" and kills):
            check("pkill" if c[0] == "pgrep" else c[0], c[1:], " ".join(shlex.quote(w) for w in c))


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception:
        pass
