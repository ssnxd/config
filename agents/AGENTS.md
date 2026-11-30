# Global rules

## Safety
- Do not delete or modify anything you were not asked to touch. If the task seems to need it, stop and ask first.
- Never create a PR, push, or deploy without asking first.

## Verification
- Never claim a fix works without running it. Show the command output as evidence.
- Before applying a fix, confirm it does not break existing flows. Prefer a local end-to-end run over reasoning about the code.
- Judge UI in the running local app, not from the source.

## Deploys
- A merge is not the end. Monitor the deploy logs until the deploy is live, then run the same end-to-end test against the deployed environment.
- Fix the immediate cause now. For each deferred follow-up, ask before you open a GitHub issue. Do not open issues automatically.

## Git and PRs
- Always use a git worktree when starting a new feature.
- Name the branch for what it does, for example `fix/lf-charging-policy`. Do not put "worktree" in a branch name.
- When work on a worktree is done, stop its running shells and delete the worktree.
- Never mention Claude, AI, or the model in commit messages or PRs. Do not add "Co-Authored-By: Claude" or "Generated with Claude Code" lines.
- Write PR titles and descriptions in Simplified Technical English (ASD-STE100): short sentences, active voice, one instruction per sentence, simple approved words.

## Terminals and other agents
- Agents run in Rex or in tmux. Check which one first: `REX_SESSION` is set in Rex, `TMUX_PANE` in tmux.
- One session per project in either one. The `ssnxd` session is for general work: housekeeping, terminals and browsers. Many Claude sessions can run on this machine at the same time.
- Find your place first. Rex: `rex whoami --json`. Tmux: `tmux display-message -p -t "$TMUX_PANE" '#S:#I.#P'`. Message another Claude session only when told to, and only the one you were told to message.
- Use `ListAgents`, then `SendMessage` (`notify_when_idle` to wait). Never type into another agent's pane with `rex send`, `rex send-key` or `tmux send-keys`.
- Read panes only. Rex: `rex capture -b <block> --unwrap --trim`. Tmux: `tmux capture-pane -p -J -S -200` (`-J` joins wrapped lines).
- Stop the servers, browsers, panes and tabs you start before you report. Never stop another session's.

## Browser control
Two browsers. terminal-browser is only for showing pages in the chat. dia-cdp does everything else.

**terminal-browser** (load the `terminal-browser` skill; open with `--split right` beside the chat). Use it for:
- Showing artifacts: quick artifacts, and claude.ai artifact links (it is signed in to claude.ai).
- Explainers: when an answer would be a long chat message, or visuals explain it better (codebase architecture, data flow, request lifecycles, comparisons), write a local HTML page to the scratchpad and open it. Do not publish it as an artifact unless asked.

Use terminal-browser only for these two. Its viewport is small, so do not use it for localhost, testing, verification, PR reviews or anything else.

**dia-cdp** (load the `dia-cdp` skill first). Use it for all other browser work:
- localhost checks, testing and verification: end-to-end runs, local and deployed tests, verifying a fix, PR reviews, debugging, screenshots and recordings for PRs.
- Generated HTML reports and docs pages.
- Anything behind a login other than claude.ai: Miivo tools, client admin (Shopify), mail, Slack or Google web apps, and anything that needs a specific Dia profile.

terminal-browser rules:
- Run `terminal-browser action done` after your last action.
- All terminal-browser panes share one process. Closing a pane can close other browsers too. Never run `shutdown` or `clear-browsing-data` (it signs out claude.ai). When several browsers are open, pass `--browser <key>` from `terminal-browser ls`.
- Close only the panes you opened (`rex block close <pane>`), and check `terminal-browser ls` before you report.

General:
- Do not call `Target.createTarget` yourself and do not open new browser windows.
- Use the Claude in Chrome extension only when neither tool works, and say so.

## Workspace
- Client work, tasks and the Obsidian setup are described in `~/clients/CLAUDE.md`.
- Personal projects live in `~/code/ssnxd/`. Dotfiles live in `~/config`.
- Skills and plugins stay at user scope. Never scope them per project.

## Working style
- Do not patch speculatively. Find the cause with evidence first, and research the problem domain before changing code.
- Give the estimated cost before starting an expensive run, such as heavy API use or a large agent fan-out.
- Work through the full task list. Do not stop between independent items to check in.
- Give subagents that search, fetch or do mechanical work `model: sonnet`. Let a subagent inherit the session model only when the work needs judgment, such as review or design.
- Estimate effort and timelines for AI execution, not human execution. Work that would take a human team weeks takes hours or days here. Never write plans in human-team units ("this week", "next sprint", "Effort M"); sequence by dependency and say what can start now.

## Artifacts
- Every artifact defaults to light mode. Pin the colour scheme to light, paint the page background explicitly, and do not add dark-theme token blocks unless asked.

## Writing style
- No em dashes, no filler phrases, no padded or overly formal prose.

## Slack messages
- Keep them SHORT. Always as small as possible. A long message does not get read, so length costs you the message. Aim for a few lines: the ask, the link, and the one or two things the reader must know before they act. Put the detail in the PR, doc or canvas and link it.
- Do not restate what the linked PR or doc already says. Link it instead.
- Never use markdown tables in Slack messages, they render as raw pipes.
- Small tables (up to ~4 columns and ~10 rows): send a space-aligned monospace table inside a triple-backtick code block.
- Larger tables: create a Slack canvas (canvases render real markdown tables) and send a message with the headline, the key fact, and the canvas link.
- Just 2-3 values: write them inline in the sentence, no table.

## Compact instructions
When compacting, keep: the current task and what done means for it; PR, issue and branch names with their state (open, merged, deployed, verified); worktree paths; each command run with its verified result, one key output line; environment state that must still be undone (servers, browser tabs, test data, clones); open items and decisions owed to the user; artifact, canvas and document IDs. Drop exploration dead ends, raw logs and tool output.
