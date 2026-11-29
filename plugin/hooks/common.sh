# odexis, shared by the automatic steps: which tool is running, the project's folder, the
# conversation's name, where the steps keep their own notes, and how each tool is answered.
# Read with "." after the step has put its input into $input.
# Tools: Claude Code names the project in the environment. Antigravity's input is marked by
# "hookEventName" (camel case), Cursor's by "cursor_version" or "workspace_roots"; Codex uses
# Claude Code's names and sets PLUGIN_ROOT, not CLAUDE_PROJECT_DIR.
tool=claude
case "$input" in
  *'"hookEventName"'*) tool=agy ;;
  *'"cursor_version"'* | *'"workspace_roots"'*) tool=cursor ;;
  *) [ -z "$CLAUDE_PROJECT_DIR" ] && [ -n "$PLUGIN_ROOT$CODEX_HOME" ] && tool=codex ;;
esac
field1() { printf '%s' "$input" | tr -d '\r\n' | sed -n -E "s/.*\"($1)\"[[:space:]]*:[[:space:]]*\"((\\\\.|[^\"\\\\])*)\".*/\\2/p" | head -n 1; }
proj="${CLAUDE_PROJECT_DIR:-$CURSOR_PROJECT_DIR}"
if [ -z "$proj" ]; then
  proj="$(printf '%s' "$input" | tr -d '\r\n' | sed -n -E 's/.*"(workspacePaths|workspace_roots)"[[:space:]]*:[[:space:]]*\[[[:space:]]*"((\\.|[^"\\])*)".*/\2/p' | head -n 1)"
  [ -n "$proj" ] || proj="$(field1 cwd)"
  proj="${proj//\\\\//}"
fi
proj="${proj:-$PWD}"
case "$proj" in /[A-Za-z]:/*) proj="${proj#/}" ;; esac   # /c:/... as some tools write a Windows path
# The conversation's name: the same field at the start and at the end of a conversation.
sid="$(field1 conversation_id)"; [ -n "$sid" ] || sid="$(field1 conversationId)"; [ -n "$sid" ] || sid="$(field1 session_id)"
sid="${sid//[^A-Za-z0-9_-]/}"
data="${CLAUDE_PLUGIN_DATA:-$PLUGIN_DATA}"
if [ -z "$data" ]; then   # no folder from the tool: the project's own Git folder, which is never among its files
  gd="$(git -C "$proj" rev-parse --absolute-git-dir 2>/dev/null)"
  [ -n "$gd" ] && data="$gd/odexis"
fi

# The state of the project's own files (everything but odexis/ and what Git ignores) as one
# name. Up to 3,000 files: every file's path, size and time of its last change, so the name is
# the same before and after a commit and another as soon as a file is added, changed or gone.
# Above that the whole cannot be looked at within a step's time: the name is then the last
# commit and what Git reports as changed or new (with those files' sizes and times), so there a
# commit counts as a change too; with more than 3,000 entries in that report (a rename is two) nothing is said.
# Nothing is written anywhere, and Git's own lock is not taken. Empty where the folder keeps no history.
# Not seen: a change that keeps a file's size within the same second, work inside a submodule.
work_sig() {
  git -C "$proj" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
  (
    cd "$proj" 2>/dev/null || exit 0
    if stat -c %s . >/dev/null 2>&1; then set -- -c '%n %s %Y' --; else set -- -f '%N %z %m' --; fi
    n=$(git ls-files -c -o --exclude-standard -- . ':(exclude)odexis' 2>/dev/null | head -n 3001 | wc -l)
    if [ "${n:-0}" -le 3000 ]; then
      git -c core.quotePath=false ls-files -c -o --exclude-standard -z -- . ':(exclude)odexis' 2>/dev/null |
        { xargs -0 stat "$@" 2>/dev/null; true; } | LC_ALL=C sort -u | cksum
    else
      # One entry a line, names as they are (-z), without taking Git's lock or refreshing its index.
      st="$(git --no-optional-locks status --porcelain=v1 -z --untracked-files=all -- . ':(exclude)odexis' 2>/dev/null | tr '\0' '\n')"
      [ "$(printf '%s\n' "$st" | head -n 3001 | wc -l)" -gt 3000 ] && exit 0
      {
        git rev-parse HEAD 2>/dev/null
        printf '%s\n' "$st"
        printf '%s\n' "$st" | cut -c4- | tr '\n' '\0' | { xargs -0 stat "$@" 2>/dev/null; true; }
      } | cksum
    fi
  )
}

esc() { local t="$1"; t="${t//\\/\\\\}"; t="${t//\"/\\\"}"; printf '%s' "$t"; }
# A fact for the model at the start of a conversation.
say() {
  case "$tool" in
    agy) local t="${1//[\"\\]/}"; printf '%s\n' "{\"injectSteps\":[{\"systemMessage\":{\"systemMessage\":\"$t\"}}]}" ;;
    cursor) printf '%s\n' "{\"additional_context\":\"$(esc "$1")\"}" ;;
    codex) printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"SessionStart\",\"additionalContext\":\"$(esc "$1")\"}}" ;;
    *) echo "$1" ;;
  esac
}
# At the end of a reply: the model goes on with this text.
go_on() {
  case "$tool" in
    agy) printf '%s\n' "{\"decision\":\"continue\",\"reason\":\"$(esc "$1")\"}" ;;
    cursor) printf '%s\n' "{\"followup_message\":\"$(esc "$1")\"}" ;;
    codex) printf '%s\n' "{\"decision\":\"block\",\"reason\":\"$(esc "$1")\"}" ;;
    *) printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"Stop\",\"additionalContext\":\"$(esc "$1")\"}}" ;;
  esac
}
# Is this end of a reply one that a step's own note already continued?
going_on() {
  case "$input" in *'"stop_hook_active":true'* | *'"stop_hook_active": true'* | *'"continuationActive":true'* | *'"continuationActive": true'* | *'"loop_count":'[1-9]* | *'"loop_count": '[1-9]*) return 0 ;; esac
  return 1
}
# Before a tool call: refuse it, with the reason for the model.
refuse() {
  case "$tool" in
    agy) printf '%s\n' "{\"decision\":\"deny\",\"reason\":\"$(esc "$1")\"}" ;;
    cursor) printf '%s\n' "{\"permission\":\"deny\",\"agent_message\":\"$(esc "$1")\",\"user_message\":\"$(esc "$1")\"}" ;;
    *) printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"deny\",\"permissionDecisionReason\":\"$(esc "$1")\"}}" ;;
  esac
}
