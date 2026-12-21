# Global rules

## Safety
- Do not delete or modify anything you were not asked to touch. If the task seems to need it, stop and ask first.
- Never create a PR, push, or deploy without asking first.

## Private and shared
- Private: my notes, logs, status, requests, memory and private `CLAUDE.md` files (`~/Notes`, `~/.claude`, and project files kept outside the git repo). Shared: any repo other people work in, and anything other people read (PRs, issues, Slack, canvases, shared docs).
- Private content never goes into anything shared. This covers note and log text, status, and private paths.
- Personal workflow commands and skills (`/wrap`, `/daily`, memory, session logs) write only to private places. They never create or edit a file in a shared repo.
- Change files in a shared repo only as part of the feature or fix asked for in that session.
- A `CLAUDE.md` holds rules and current state only. Do not append session logs or history to it. History goes in a log or note file.

## Verification
- Never claim a fix works without running it. Show the command output as evidence.
- Test end to end, not by reasoning about the code: locally before you apply a fix, to confirm it does not break existing flows; then, after a merge, against the deployed environment once the deploy logs show it is live. A merge is not the end.
- Fix the immediate cause now. For each deferred follow-up, ask before you open a GitHub issue. Do not open issues automatically.

## Git and PRs
- Always use a git worktree when starting a new feature.
- Name the branch for what it does, for example `fix/lf-charging-policy`. Do not put "worktree" in a branch name.
- When work on a worktree is done, stop its running shells and delete the worktree.
- Local commits on a feature branch are fine, for example to merge a finished worktree. Ask before you push.
- `~/config` is live: its files are symlinked into place, so edits in a worktree do nothing until merged. Test from the worktree by pointing the tool at it (`XDG_CONFIG_HOME`, `STARSHIP_CONFIG`, `ZDOTDIR`), then fast-forward `main` locally.
- Never mention Claude, AI, or the model in commit messages or PRs. Do not add "Co-Authored-By: Claude" or "Generated with Claude Code" lines.
- Write PR titles and descriptions in Simplified Technical English (ASD-STE100): short sentences, active voice, one instruction per sentence, simple approved words.

## Terminals and other agents
- Agents run in Rex (`REX_SESSION` and `REX_BLOCK` are set). tmux and Ghostty are deprecated.
- One Rex session per project. Housekeeping, terminals and browsers go in the `master` session. Many Claude sessions can run on this machine at the same time.
- Find your place first with `rex whoami --json`. Message another Claude session only when told to, and only the one you were told to message.
- Claude Code: use `ListAgents`, then `SendMessage` (`notify_when_idle` to wait). Never type into another agent's pane with `rex send` or `rex send-key`.
- Read panes only: `rex capture -b <block> --unwrap --trim`.
- Rex settings: `rex do client.setting.<name>` toggles or cycles the setting when `value=` is left out. Always pass `value=`. Read settings with `defaults read com.superlogical.rex`.
- Stop the servers, browsers, panes and tabs you start before you report. Never stop another session's.

## Browser control
Two browsers. terminal-browser is only for showing pages in the chat. wombi does everything else.

Pilot: wombi replaces dia-cdp from 2026-12-08 to 2026-12-15. If wombi fails at a task or interrupts Suraj, say what failed and add one dated line to `~/.config/wombi/pilot-log.md`. Use the old `dia-cdp` skill (`/dia-cdp`) only when Suraj says so.

**terminal-browser** (load the `terminal-browser` skill; open with `--split right` beside the chat). Use it for:
- Showing artifacts: quick artifacts, and claude.ai artifact links (it is signed in to claude.ai).
- Explainers: when an answer would be a long chat message, or visuals explain it better (codebase architecture, data flow, request lifecycles, comparisons), write a local HTML page to the scratchpad and open it. Do not publish it as an artifact unless asked.

Use terminal-browser only for these two. Its viewport is small, so do not use it for localhost, testing, verification, PR reviews or anything else.

**wombi** (load the `wombi` skill first). Use it for all other browser work:
- localhost checks, testing and verification: end-to-end runs, local and deployed tests, verifying a fix, PR reviews, debugging, screenshots and recordings for PRs.
- Generated HTML reports and docs pages.
- Anything behind a login other than claude.ai: Miivo tools, client admin (Shopify), mail, Slack or Google web apps, and anything that needs a specific Dia profile.

terminal-browser rules:
- Run `terminal-browser action done` after your last action.
- All terminal-browser panes share one process. Closing a pane can close other browsers too. Never run `shutdown` or `clear-browsing-data` (it signs out claude.ai). When several browsers are open, pass `--browser <key>` from `terminal-browser ls`.
- Close only the panes you opened (`rex block close <pane>`), and check `terminal-browser ls` before you report.

General:
- Do not call `Target.createTarget` yourself, do not connect to the debugging port yourself, and do not open new browser windows.
- Use the Claude in Chrome extension only when neither tool works, and say so.

## Workspace
- Client work, tasks and the Obsidian setup are described in `~/clients/CLAUDE.md`.
- Personal projects live in `~/code/ssnxd/`. Dotfiles live in `~/config`.
- Skills and plugins stay at user scope. Never scope them per project.

## Working style
- Do not patch speculatively. Find the cause with evidence first, and research the problem domain before changing code.
- Give the estimated cost before starting an expensive run, such as heavy API use or a large agent fan-out.
- Work through the full task list. Do not stop between independent items to check in.
- Claude Code: give subagents that search, fetch or do mechanical work `model: sonnet`. Let a subagent inherit the session model only when the work needs judgment, such as review or design.
- Estimate effort and timelines for AI execution, not human execution. Work that would take a human team weeks takes hours or days here. Never write plans in human-team units ("this week", "next sprint", "Effort M"); sequence by dependency and say what can start now.

## UI work
Slop is stopped by a loop and a gate, not by another taste skill. Research behind these rules: `~/Notes/reports/UI skills and anti slop tips.md`.

All UI work starts with the `ui-craft` skill, and is done only when its done gate passes. UI work is anything a person looks at: frontend screens and components, artifacts, HTML pages and reports, emails, PDFs, slide decks, charts and Remotion videos. A one-line CSS or copy tweak counts. `ui-craft` holds the skill order, the tells to avoid, the notes for each output type and the gate. Do not repeat its rules here; change them in `~/config/agents/skills/ui-craft/SKILL.md`.

A `UserPromptSubmit` hook (`ui-craft-gate.py`) asks you to say whether a prompt is UI work. When it does, answer it and load `ui-craft` before any other step. The same hook blocks edits to UI files (html, css, jsx, tsx, vue, svelte) until `ui-craft` and its never-skipped skills have loaded in the session. When it blocks, load the skills it names, then retry.

New UI skills: prefer deterministic checks (detectors, lint rules, registries) over more taste prompts. Star counts and author self-endorsement are not evidence. Read a skill's files before you install it, and add it to `~/config/agents/skills.txt`.

## Artifacts
- Every artifact defaults to light mode. Pin the colour scheme to light, paint the page background explicitly, and do not add dark-theme token blocks unless asked.

## Writing style
- No em dashes, no filler phrases, no padded or overly formal prose.
- Writing tasks (message drafts, docs, release notes, posts, PR text): run the `humanizer` skill on the draft before you show it.

## Slack messages
- Keep them SHORT. Always as small as possible. A long message does not get read, so length costs you the message. Aim for a few lines: the ask, the link, and the one or two things the reader must know before they act. Put the detail in the PR, doc or canvas and link it.
- Do not restate what the linked PR or doc already says. Link it instead.
- Never use markdown tables in Slack messages, they render as raw pipes.
- Small tables (up to ~4 columns and ~10 rows): send a space-aligned monospace table inside a triple-backtick code block.
- Larger tables: create a Slack canvas (canvases render real markdown tables) and send a message with the headline, the key fact, and the canvas link.
- Just 2-3 values: write them inline in the sentence, no table.

## Compact instructions
When compacting, keep: the current task and what done means for it; PR, issue and branch names with their state (open, merged, deployed, verified); worktree paths; each command run with its verified result, one key output line; environment state that must still be undone (servers, browser tabs, test data, clones); open items and decisions owed to the user; artifact, canvas and document IDs. Drop exploration dead ends, raw logs and tool output.
