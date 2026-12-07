#!/usr/bin/python3
"""Claude Code PreToolUse hook (Bash).

Blocks PR merges that do not run as MiivoDev through `gh-as MiivoDev ...`.
The command is parsed like a shell: only words in command position count, so
text that merely mentions a merge (echo, commit messages, grep patterns,
heredoc bodies fed to cat) is allowed. Merges hidden in `$(...)`, backticks,
`bash -c`, `eval` or a heredoc fed to a shell are still caught.
"""

import json
import os
import re
import shlex
import sys

MERGE_USER = "MiivoDev"
HINT = (f"PRs must be merged as {MERGE_USER}. Use: gh-as {MERGE_USER} pr merge <number> [flags]. "
        "Do not use gh auth switch or GH_TOKEN.")

SEPARATORS = {";", ";;", "&", "&&", "||", "|", "|&", "(", ")", "{", "}", "!"}
SHELLS = {"bash", "sh", "zsh", "dash"}
# Words that run the next word as a command. Their own options and values are skipped.
WRAPPERS = {"command", "exec", "builtin", "nohup", "time", "sudo", "env", "nice",
            "timeout", "caffeinate", "xargs", "then", "do", "else", "if", "while", "until"}
ASSIGN = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*=")
API_MERGE = re.compile(r"(/merge($|[^\w-])|mergePullRequest|enablePullRequestAutoMerge)")
SUBST = re.compile(r"\$\(((?:[^()]|\([^()]*\))*)\)|`([^`]*)`")
HEREDOC = re.compile(r"<<(-?)\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\2")
FALLBACK = re.compile(r"(^|[^\w-])gh\s+(pr\s+merge|api\s[^|;&]*(/merge\b|mergePullRequest))")


def deny(reason):
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": "deny",
        "permissionDecisionReason": f"{reason} {HINT}"}}))
    sys.exit(0)


def is_merge(gh_args):
    """gh_args: words after `gh` (or after `gh-as <user>`)."""
    pos = [a for a in gh_args if not a.startswith("-")]
    if len(pos) >= 2 and pos[0] == "pr" and pos[1] == "merge":
        return True
    if pos and pos[0] == "api":
        return any(API_MERGE.search(a) for a in gh_args[1:])
    return False


def split_heredocs(text):
    """Remove heredoc bodies. Return (text without bodies, [(command line, body)])."""
    lines, out, bodies, i = text.split("\n"), [], [], 0
    while i < len(lines):
        line = lines[i]
        out.append(line)
        i += 1
        for strip_tabs, _, delim in HEREDOC.findall(line):
            body = []
            while i < len(lines):
                cur = lines[i].lstrip("\t") if strip_tabs else lines[i]
                i += 1
                if cur == delim:
                    break
                body.append(lines[i - 1])
            bodies.append((line, "\n".join(body)))
    return "\n".join(out), bodies


def simple_commands(text):
    text = text.replace("\\\n", "")
    lex = shlex.shlex(text.replace("\n", " ; "), posix=True, punctuation_chars=";&|(){}!")
    lex.whitespace_split = True
    lex.commenters = "#"
    cmd = []
    for tok in lex:
        if tok in SEPARATORS:
            if cmd:
                yield cmd
            cmd = []
        else:
            cmd.append(tok)
    if cmd:
        yield cmd


def command_word(words):
    """Index of the word that is run, after assignments and wrappers."""
    i, after_wrapper = 0, False
    while i < len(words):
        w = words[i]
        if ASSIGN.match(w):
            i += 1
        elif os.path.basename(w) in WRAPPERS:
            i, after_wrapper = i + 1, True
        elif after_wrapper and (w.startswith("-") or re.fullmatch(r"[\d.]+[smhd]?", w)):
            i += 1
        else:
            return i
    return None


def check(text, depth=0):
    if depth > 5:
        return
    text, bodies = split_heredocs(text)
    for line, body in bodies:
        first = line.split()
        if first and any(os.path.basename(w) in SHELLS for w in first[:3]):
            check(body, depth + 1)

    for m in SUBST.finditer(text):
        check(m.group(1) or m.group(2) or "", depth + 1)

    for words in simple_commands(text):
        for w in words:
            for m in SUBST.finditer(w):
                check(m.group(1) or m.group(2) or "", depth + 1)
        i = command_word(words)
        if i is None:
            continue
        name, args = os.path.basename(words[i]), words[i + 1:]
        if name == "gh" and is_merge(args):
            deny("Blocked: merge with plain gh runs as the active account.")
        if name == "gh-as" and args and is_merge(args[1:]) and args[0].lower() != MERGE_USER.lower():
            deny(f"Blocked: merge as {args[0]}.")
        if name in SHELLS:
            for j, a in enumerate(args):
                if re.fullmatch(r"-[a-z]*c[a-z]*", a) and j + 1 < len(args):
                    check(args[j + 1], depth + 1)
                    break
        if name == "eval":
            check(" ".join(args), depth + 1)


def main():
    try:
        cmd = json.load(sys.stdin).get("tool_input", {}).get("command") or ""
    except Exception:
        return
    if "merge" not in cmd.lower():
        return
    try:
        check(cmd)
    except ValueError:
        # Could not parse (for example an unclosed quote): fall back to a plain text match.
        if FALLBACK.search(cmd):
            deny("Blocked: could not parse the command and it looks like a merge.")


if __name__ == "__main__":
    main()
