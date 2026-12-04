# odexis, shared by the automatic steps: which tool is running, the project's folder, the
# conversation's name, where the steps keep their own notes, and how each tool is answered.
# Read with "." after the step has put its input into $input.
# Tools: Claude Code names the project in the environment. Grok Build gives every step
# GROK_HOOK_EVENT (its input carries Claude Code's field names and its own, among them
# "hookEventName"). Antigravity's input is marked by "hookEventName" (camel case); Codex uses
# Claude Code's names and sets PLUGIN_ROOT, not CLAUDE_PROJECT_DIR.
tool=claude
if [ -n "$GROK_HOOK_EVENT" ]; then tool=grok
else
  case "$input" in
    *'"hookEventName"'*) tool=agy ;;
    *) [ -z "$CLAUDE_PROJECT_DIR" ] && [ -n "$PLUGIN_ROOT$CODEX_HOME" ] && tool=codex ;;
  esac
fi
# The text value of a field of the input, cut out by the shell itself where it is named once.
field1() {
  local r v=""
  case "$input" in *"\"$1\""*) ;; *) return 0 ;; esac
  r="${input#*\"$1\"}"; r="${r#"${r%%[![:space:]]*}"}"
  case "$r" in *"\"$1\""*) ;; :*) r="${r#:}"; r="${r#"${r%%[![:space:]]*}"}"; case "$r" in \"*\"*) v="${r#\"}"; v="${v%%\"*}" ;; esac ;; esac
  case "$v" in "" | *\\) ;; *) printf '%s' "$v"; return 0 ;; esac
  printf '%s' "$input" | tr -d '\r\n' | sed -n -E "s/.*\"($1)\"[[:space:]]*:[[:space:]]*\"((\\\\.|[^\"\\\\])*)\".*/\\2/p" | head -n 1
}
proj="$CLAUDE_PROJECT_DIR"
if [ -z "$proj" ]; then
  proj="$(printf '%s' "$input" | tr -d '\r\n' | sed -n -E 's/.*"(workspacePaths)"[[:space:]]*:[[:space:]]*\[[[:space:]]*"((\\.|[^"\\])*)".*/\2/p' | head -n 1)"
  [ -n "$proj" ] || proj="$(field1 cwd)"
  proj="${proj//\\\\//}"
fi
proj="${proj:-$PWD}"
proj="${proj//\\//}"   # one spelling of the path: a tool may give it with backslashes, which awk and sed would read as escapes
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

esc() { local t="$1"; t="${t//\\/\\\\}"; t="${t//\"/\\\"}"; t="${t//$'\n'/\\n}"; t="${t//$'\t'/\\t}"; t="${t//$'\r'/}"; printf '%s' "$t"; }
# A fact for the model at the start of a conversation. Grok Build passes nothing of a start step
# on to its model: there the line waits in the steps' notes and goes with the first step before
# or after a tool call that has nothing else to say (carry, below). A conversation in which no
# such step runs (no command, no write, no helper) does not get the line.
say() {
  case "$tool" in
    agy) local t="${1//[\"\\]/}"; printf '%s\n' "{\"injectSteps\":[{\"systemMessage\":{\"systemMessage\":\"$t\"}}]}" ;;
    grok) # a line of this conversation that still waits holds the facts a second start leaves out as said:
      # they follow the new line (what comes after the old line's first sentence, the date)
      if [ -n "$data" ] && [ -n "$sid" ] && mkdir -p "$data/sessions" 2>/dev/null; then
        local o=""
        [ -s "$data/sessions/$sid.start" ] && o="$(cat "$data/sessions/$sid.start" 2>/dev/null)"
        case "$o" in "odexis: odexis/status.md was last changed on "*'. '*) o=" ${o#*. }" ;; *) o="" ;; esac
        printf '%s\n' "$1$o" > "$data/sessions/$sid.start" 2>/dev/null
      fi ;;
    codex) printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"SessionStart\",\"additionalContext\":\"$(esc "$1")\"}}" ;;
    *) echo "$1" ;;
  esac
}
# At the end of a reply: the model goes on with this text.
go_on() {
  case "$tool" in
    agy) printf '%s\n' "{\"decision\":\"continue\",\"reason\":\"$(esc "$1")\"}" ;;
    codex) printf '%s\n' "{\"decision\":\"block\",\"reason\":\"$(esc "$1")\"}" ;;
    *) printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"Stop\",\"additionalContext\":\"$(esc "$1")\"}}" ;;
  esac
}
# Is this end of a reply one that a step's own note already continued?
going_on() {
  case "$input" in *'"stop_hook_active":true'* | *'"stop_hook_active": true'* | *'"continuationActive":true'* | *'"continuationActive": true'*) return 0 ;; esac
  return 1
}
# Before a tool call: refuse it, with the reason for the model.
refuse() {
  spoke=1
  case "$tool" in
    agy) printf '%s\n' "{\"decision\":\"deny\",\"reason\":\"$(esc "$1")\"}" ;;
    *) printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"PreToolUse\",\"permissionDecision\":\"deny\",\"permissionDecisionReason\":\"$(esc "$1")\"}}" ;;
  esac
}
# The start line that waits (say, above), given to Grok Build's model beside a tool call. Run when
# a step before or after a tool call ends; a step that said something itself ($spoke) leaves the
# line for the next one. Taken by a rename, so that two steps at once do not both give it. The
# days the start step noted for its once-a-month facts (session-start.sh, due) count only from
# here on: a line that never went out has told nothing (a day noted since by another start is
# not put back). What the tool then does with the line is not seen from here: its guide says a
# call the user rejects at the approval window drops what a step added to it.
carry() {
  [ -z "$spoke" ] && [ -n "$data" ] && [ -n "$sid" ] && [ -f "$data/sessions/$sid.start" ] || return 0
  local f="$data/sessions/$sid.start" t ev=PreToolUse
  mv -f "$f" "$f.$$" 2>/dev/null || return 0
  t="$(cat "$f.$$" 2>/dev/null)"; rm -f "$f.$$" 2>/dev/null
  [ "$GROK_HOOK_EVENT" = post_tool_use ] && ev=PostToolUse
  [ -n "$t" ] && printf '%s\n' "{\"hookSpecificOutput\":{\"hookEventName\":\"$ev\",\"additionalContext\":\"$(esc "$t")\"}}"
  if [ -f "${f%.start}.due" ]; then
    while IFS= read -r t; do
      [ -f "$t.new" ] || continue
      if [ ! -f "$t" ] || [ "$t.new" -nt "$t" ]; then mv -f "$t.new" "$t" 2>/dev/null; else rm -f "$t.new" 2>/dev/null; fi
    done < "${f%.start}.due"
    rm -f "${f%.start}.due" 2>/dev/null
  fi
  return 0
}
if [ "$tool" = grok ]; then
  case "$GROK_HOOK_EVENT" in pre_tool_use | post_tool_use) [ -n "$ODEXIS_NO_CARRY" ] || trap carry EXIT ;; esac
fi

# The status file's past. Every line that left odexis/status.md since odexis last looked is
# appended, as it was, to odexis/history/<year>-<month>.md, under the day it left. So the model
# only has to keep the status file short: what it deletes or replaces there is not lost, and no
# sentence has to ask for a move. Headings, the header block, empty lines and a "(none)" or
# "(none yet)" mark are not lines; a line whose box alone changed ([ ] to [x]) has not left. The copy the file is compared with
# lives in the project's Git folder (never among its files, and the same for every tool), or in
# the step's own notes where the folder keeps no history; where there is no copy yet, the last
# committed state of the file is the copy. The copy moves on only when what left was written:
# a write that fails is tried again at the next look. Sets $kept to the number of lines kept,
# $added when the month's file went into Git's index, $mark to the file of the size note, and
# $lost to the header block as it last was when the file has none now.
MEASURE=1200   # words of odexis/status.md
# Where the steps keep their notes on this project's status file: sets $store (empty where there
# is no such place), and $gd and $pre where the folder keeps a Git history. Looked up once a step.
status_store() {
  [ -n "$store_seen" ] && return 0
  store_seen=1; store=""; pre=""
  gd="$(git -C "$proj" rev-parse --absolute-git-dir 2>/dev/null)"
  if [ -n "$gd" ]; then
    pre="$(git -C "$proj" rev-parse --show-prefix 2>/dev/null)"
    store="$gd/odexis/status${pre:+.$(printf '%s' "$pre" | cksum | tr -d ' ')}"
  elif [ -n "$data" ]; then
    store="$data/projects/$(printf '%s' "$proj" | cksum | tr -d ' ')"
  fi
}
keep_history() {
  kept=0; added=""
  local st="$proj/odexis/status.md" gone hist day new headnow
  [ -f "$st" ] || return 0
  status_store
  [ -n "$store" ] || return 0
  mark="$store.mark"
  [ -d "${store%/*}" ] || mkdir -p "${store%/*}" 2>/dev/null
  mkdir "$store.lock" 2>/dev/null || { find "$store.lock" -maxdepth 0 -mmin +1 -exec rmdir {} \; 2>/dev/null; return 0; }   # another step is at it; a lock left behind is cleared after a minute
  # The header block as it last was (the odexis_ fields), for the end-of-reply step to give back
  # when a write dropped it and the guard before the write did not run. $lost holds it then.
  lost=""
  headnow=""
  { IFS= read -r hl; hl="${hl%$'\r'}"; hl="${hl#$'\357\273\277'}"
    [ "$hl" = "---" ] && { headnow="$hl"; while IFS= read -r hl || [ -n "$hl" ]; do hl="${hl%$'\r'}"; headnow="$headnow"$'\n'"$hl"; [ "$hl" = "---" ] && break; done; }
  } < "$st"
  case "$headnow" in
    *odexis_*) printf '%s\n' "$headnow" > "$store.head" 2>/dev/null ;;
    *) [ -f "$store.head" ] && grep -q '^## odexis' "$proj/AGENTS.md" 2>/dev/null && lost="$(cat "$store.head")" ;;
  esac
  if [ ! -f "$store.last" ]; then
    { [ -n "$gd" ] && git -C "$proj" show "HEAD:${pre}odexis/status.md" > "$store.last" 2>/dev/null; } || cp "$st" "$store.last" 2>/dev/null
  fi
  if ! cmp -s "$st" "$store.last"; then
    # Lines of the copy that are not in the file now. The file is read first, by name, so that an
    # empty file is an empty set and not a mistake in the count of files.
    gone="$(ODEXIS_F="$st" awk '
      function key(s) { sub(/\r$/, "", s); sub(/[ \t]+$/, "", s); sub(/^[ \t]*[-*] \[[ xX~?]\] /, "- ", s); return s }
      function body(s, n, f) {   # f: which file, for the header block at its very top
        if (n == 1) { sub(/^\357\273\277/, "", s); inhead[f] = (s ~ /^---[ \t\r]*$/); if (inhead[f]) return 0 }
        if (inhead[f]) { if (s ~ /^---[ \t\r]*$/) inhead[f] = 0; return 0 }
        if (s ~ /^[ \t\r]*$/ || s ~ /^#+ / || s ~ /^[ \t]*\(none( yet)?\)[ \t\r]*$/) return 0
        return 1
      }
      BEGIN { cur = ENVIRON["ODEXIS_F"]; while ((getline line < cur) > 0) { n++; if (body(line, n, 1)) now[key(line)] = 1 } close(cur) }
      { if (body($0, FNR, 2) && !(key($0) in now)) { s = $0; sub(/\r$/, "", s); sub(/[ \t]+$/, "", s); print s } }
    ' "$store.last")" || { rmdir "$store.lock" 2>/dev/null; return 0; }
    if [ -n "$gone" ]; then
      day="$(date +%Y-%m-%d)"
      [ -n "$day" ] || { rmdir "$store.lock" 2>/dev/null; return 0; }
      hist="$proj/odexis/history/${day%-*}.md"
      mkdir -p "$proj/odexis/history" 2>/dev/null
      [ -s "$hist" ] || printf '# History, %s\n\nWhat left `odexis/status.md`, as it was, under the day it left. Kept by odexis: search it for a word, do not read it whole and do not edit it.\n' "${day%-*}" > "$hist" 2>/dev/null
      # One pass, however many lines left: the month's file is read once (a line already in it is
      # not written again; the day's heading is written only when it is not the last one).
      new="$(printf '%s\n' "$gone" | ODEXIS_F="$hist" awk -v day="## $day" '
        BEGIN { hist = ENVIRON["ODEXIS_F"]; while ((getline line < hist) > 0) { sub(/\r$/, "", line); seen[line] = 1; if (line ~ /^## /) last = line } close(hist) }
        !($0 in seen) { if (!n++ && last != day) printf "\n%s\n", day; printf "\n%s\n", $0; seen[$0] = 1 }
      ')" || { rmdir "$store.lock" 2>/dev/null; return 0; }
      if [ -n "$new" ]; then
        [ -z "$(tail -c 1 "$hist" 2>/dev/null)" ] || echo >> "$hist" 2>/dev/null   # a file that does not end with a line end
        printf '%s\n' "$new" >> "$hist" 2>/dev/null || { rmdir "$store.lock" 2>/dev/null; return 0; }
        kept=$(printf '%s\n' "$new" | grep -c -v -e '^$' -e "^## $day\$")
        # The month's file goes into the project's next commit by itself: it is added to Git's
        # index here (one file, by name), so a commit of the status file takes it along and no
        # sentence has to ask for it. Where that does not work (no Git, the folder ignored, a
        # commit running at this moment) the file is kept all the same.
        [ -n "$gd" ] && git -C "$proj" add -- "odexis/history/${day%-*}.md" >/dev/null 2>&1 && added=1
      fi
    fi
    cp "$st" "$store.last" 2>/dev/null
  fi
  rmdir "$store.lock" 2>/dev/null
}
