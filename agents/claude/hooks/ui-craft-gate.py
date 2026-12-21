#!/usr/bin/python3
"""Claude Code hook: make UI work start with the ui-craft skill.

UserPromptSubmit: when the prompt has a UI word, inject a forced evaluation.
Claude must say YES or NO and, on YES, load ui-craft before anything else.
A plain regex picks the prompts; the evaluation step keeps a false match cheap.
Forced evaluation is the only hook wording measured to load skills reliably
(~100% against ~50% with no hook or a one-line reminder).

SessionStart (`session` argument, matcher compact): re-inject the short rule,
because a loaded skill is cut down after compaction.

PreToolUse (`guard` argument, matcher Edit|Write|MultiEdit): deny an edit to a
UI file (html, css, jsx, tsx, vue, svelte...) until the session transcript shows
ui-craft and its never-skipped skills loaded. Prose alone let small changes
skip steps in testing; this makes the order hold.
"""

import json
import os
import re
import sys

UI_EXT = {".html", ".htm", ".css", ".scss", ".sass", ".less", ".jsx", ".tsx",
          ".vue", ".svelte", ".astro", ".mdx"}
REQUIRED = ["ui-craft", "better-layout", "better-typography", "better-colors",
            "better-ui", "better-accessibility"]

UI_WORDS = re.compile(
    r"\b("
    r"ui|ux|frontend|front-end|interface|screen|page|landing|hero|component|"
    r"layout|design|restyle|style|styling|css|tailwind|html|artifact|"
    r"pdf|deck|slides?|presentation|pptx|keynote|chart|graph|dashboard|"
    r"email template|newsletter|remotion|video|animation|motion|transition|"
    r"font|typography|colou?rs?|palette|theme|dark mode|light mode|responsive|"
    r"mobile|viewport|figma|mock-?ups?|mocks?|wireframe|prototype|"
    r"button|modal|dialog|form|navbar|sidebar|card|icon|logo|banner|poster|"
    r"explainer|report page|visual|looks?|pretty|ugly|polish|pixel"
    r")\b",
    re.IGNORECASE,
)

EVAL = (
    "UI check, before any other step:\n"
    "1. EVALUATE: Does this request build, change, restyle or review anything a person will look at "
    "(screen, component, artifact, HTML page or report, email, PDF, deck, chart, video)? "
    "Answer YES or NO with one short reason.\n"
    "2. ACTIVATE: On YES, call Skill(\"ui-craft\") now, before you read files, plan or write code, "
    "and follow its order to the done gate. The evaluation is worthless unless you load the skill.\n"
    "On NO, continue as normal and say nothing about this check."
)

SESSION = (
    "Rule: all UI work (frontend, artifacts, HTML pages and reports, emails, PDFs, decks, charts, "
    "Remotion videos) starts with Skill(\"ui-craft\") and ends with its done gate. "
    "If you are in UI work and ui-craft is not in context, load it again now."
)


def emit(event, text):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": event, "additionalContext": text}}))


def loaded_skills(transcript_path):
    """Skill names the session has called, from its JSONL transcript."""
    found = set()
    try:
        with open(transcript_path, encoding="utf-8") as fh:
            for line in fh:
                if '"Skill"' not in line:
                    continue
                try:
                    entry = json.loads(line)
                except ValueError:
                    continue
                content = (entry.get("message") or {}).get("content")
                if not isinstance(content, list):
                    continue
                for block in content:
                    if (isinstance(block, dict) and block.get("type") == "tool_use"
                            and block.get("name") == "Skill"):
                        name = str((block.get("input") or {}).get("skill", ""))
                        found.add(name.split(":")[-1])
    except OSError:
        return None
    return found


def guard(data):
    path = str((data.get("tool_input") or {}).get("file_path", ""))
    if os.path.splitext(path)[1].lower() not in UI_EXT:
        return
    loaded = loaded_skills(data.get("transcript_path", ""))
    if loaded is None:  # no transcript to check: do not block
        return
    missing = [s for s in REQUIRED if s not in loaded]
    if not missing:
        return
    reason = (f"UI file edit blocked: {os.path.basename(path)}. Load these skills first, in order, "
              f"and check the change against each: {', '.join(missing)}. "
              "ui-craft steps 1 to 4 and 6 are never skipped, even for a one-line change. "
              "Then retry the edit.")
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": "deny",
        "permissionDecisionReason": reason,
    }}))


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "prompt"
    if mode == "session":
        emit("SessionStart", SESSION)
        return
    try:
        data = json.load(sys.stdin)
    except (json.JSONDecodeError, ValueError):
        return
    if mode == "guard":
        guard(data)
        return
    prompt = data.get("prompt") or ""
    if UI_WORDS.search(prompt):
        emit("UserPromptSubmit", EVAL)


if __name__ == "__main__":
    main()
