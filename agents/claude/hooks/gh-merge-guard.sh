#!/usr/bin/env bash
# Claude Code PreToolUse hook (Bash). Blocks PR merges that do not run as the
# MiivoDev account through `gh-as MiivoDev ...`.

set -euo pipefail

MERGE_USER="MiivoDev"

cmd="$(jq -r '.tool_input.command // empty')"
[[ -z $cmd ]] && exit 0

# What counts as a merge, after the gh/gh-as prefix.
merge_re='(pr[[:space:]]+merge|api[[:space:]][^|;&]*(/merge([^[:alnum:]_-]|$)|mergePullRequest|enablePullRequestAutoMerge))'

deny() {
	jq -n --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
	exit 0
}

hint="PRs must be merged as ${MERGE_USER}. Use: gh-as ${MERGE_USER} pr merge <number> [flags]. Do not use gh auth switch or GH_TOKEN."

# Plain gh (not gh-as) doing a merge.
if grep -Eq "(^|[^[:alnum:]_-])gh[[:space:]]+${merge_re}" <<<"$cmd"; then
	deny "Blocked: merge with plain gh runs as the active account. $hint"
fi

# gh-as with any account other than MERGE_USER doing a merge.
while read -r user; do
	[[ -z $user ]] && continue
	if [[ $(tr '[:upper:]' '[:lower:]' <<<"$user") != $(tr '[:upper:]' '[:lower:]' <<<"$MERGE_USER") ]]; then
		deny "Blocked: merge as ${user}. $hint"
	fi
done < <(grep -Eo "gh-as[[:space:]]+[^[:space:]]+[[:space:]]+${merge_re}" <<<"$cmd" | awk '{print $2}')

exit 0
