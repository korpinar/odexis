#!/bin/bash
# odexis, after a helper was started: counts it for this conversation, in the step's own notes,
# and changes no file of the project. At the second helper (the only case in which the same side
# job may have been handed to a helper twice) the model is told: in Claude Code and Grok Build here, beside the
# helper's result, and in every tool once more by the end-of-reply step, which reads the count.
IFS= read -r -d '' input; input="${input%$'\n'}"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "${0%[/\\]*}/common.sh" || . "$(dirname "$0")/common.sh"
[ -f "$proj/odexis/status.md" ] || exit 0
[ -n "$data" ] && [ -n "$sid" ] || exit 0
mkdir -p "$data/sessions" 2>/dev/null
echo x >> "$data/sessions/$sid.helpers" 2>/dev/null
[ "$tool" = claude ] || [ "$tool" = grok ] || exit 0
[ -f "$data/sessions/$sid.hsaid1" ] && exit 0
hn="$(grep -c . "$data/sessions/$sid.helpers" 2>/dev/null)"; [ "${hn:-0}" -ge 2 ] || exit 0
( set -C; : > "$data/sessions/$sid.hsaid1" ) 2>/dev/null || exit 0   # several helpers end together: only the one that makes the mark speaks
spoke=1
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"odexis: this is the second helper started in this conversation. If its job is the same as an earlier helper'"'"'s, then when the work the user asked for is done, use the odexis:grow skill: it makes that job a project agent, shown to the user in one line first. Otherwise nothing more is needed."}}'
exit 0
