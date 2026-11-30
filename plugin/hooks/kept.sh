#!/bin/bash
# odexis, after the status file was edited: what left it is kept in odexis/history/ at once
# (common.sh, keep_history) and added to the project's next commit, so that it is there before
# the work is committed. The model is told in one line, beside the edit's result, only when
# something was kept.
input="$(cat)"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "$(dirname "$0")/common.sh"
case "$input" in *status.md*) ;; *) exit 0 ;; esac
keep_history
[ "${kept:-0}" -gt 0 ] || exit 0
msg="odexis: what left odexis/status.md with this edit is kept, as it was, in odexis/history/$(date +%Y-%m).md. odexis writes that file itself"
if [ -n "$added" ]; then msg="$msg and has added it to the project's next commit: nobody needs to open it or to add it."
else msg="$msg: nobody needs to open it."; fi
case "$tool" in
  agy) ;;   # Antigravity takes no text from a step after a tool call
  cursor) printf '%s\n' "{\"additional_context\":\"$(esc "$msg")\"}" ;;
  *) printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"PostToolUse\",\"additionalContext\":\"$(esc "$msg")\"}}" ;;
esac
exit 0
