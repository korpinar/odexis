#!/bin/bash
# odexis, session start: reports facts about the project's odexis files and gives no orders. The
# files it writes: what left the status file since the last look is kept in odexis/history/, and a
# status file that lost its header block gets it back, once. On
# Windows, where the status header says so, it also sets the system's hidden mark on the tools' own
# folders (the block at the end). Silent in a project that has nothing to do with odexis.
IFS= read -r -d '' input; input="${input%$'\n'}"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "${0%[/\\]*}/common.sh" || . "$(dirname "$0")/common.sh"
status="$proj/odexis/status.md"
# The two commands only the user starts, the way this tool starts them.
case "$tool" in grok) SETUP=/setup; PRUNE=/prune ;; codex) SETUP='$odexis:setup'; PRUNE='$odexis:prune' ;; *) SETUP=/odexis:setup; PRUNE=/odexis:prune ;; esac
loads=0
[ -f "$proj/CLAUDE.md" ] && grep -q '@odexis/status\.md' "$proj/CLAUDE.md" 2>/dev/null && loads=1
if [ ! -f "$status" ] && [ "$loads" = 0 ]; then
  # Not set up. Say one fact only where the project itself turns odexis on.
  cat "$proj/.claude/settings.json" "$proj/.claude/settings.local.json" 2>/dev/null | tr -d '\r\n' |
    grep -Eq '"odexis@odexis"[[:space:]]*:[[:space:]]*true' &&
    say "odexis: this project turns the odexis plugin on but is not set up yet. Setup is started only by the user, with $SETUP."
  exit 0
fi

# Header fields, between the first two --- lines of the status file.
# A carriage return or a byte-order mark must not hide the header.
read_head() { head_block="$(tr -d '\r' < "$status" | awk 'NR==1{sub(/^\357\273\277/,"")} NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} NR>1{print}')"; }
head_block=""; restored=""
nl=$'\n'; cr=$'\r'   # in a variable: an old bash does not read $'...' inside a quoted ${...}
# A status file that lost its header block (a write of the whole file before the guard existed, a
# change outside the tool) gets it back here, before the conversation's baselines are taken, so
# that the restore is no change of this conversation: the block as the steps last saw it, else as
# the last commit that had one holds it. Looked for once for a project's copy (the note is
# written before the search, so a search that runs out of time is not made again, and a block
# that goes again between two conversations is not put back here), never where the start file no longer has its odexis
# section (a removal takes the fields out on purpose), and only where the file begins with a
# heading or with text (another block, a byte-order mark or an empty first line: left alone) and
# has no field of odexis further down (a block that text was written above). Only a whole block,
# closed by its --- line, is put back.
# One start at a time (the lock of keep_history). The file keeps the time of its last change.
# Costs nothing while the block is there.
# A whole block: a --- line, then only lines of fields, then a --- line. A header that lost its
# closing line would otherwise reach down to the next --- of the text (a rule between sections).
whole() {
  local b="$1" l
  case "$b" in ---"$nl"*odexis_*"$nl"---) ;; *) return 1 ;; esac
  b="${b#---"$nl"}"; b="${b%---}"
  while [ -n "$b" ]; do
    l="${b%%"$nl"*}"; b="${b#*"$nl"}"
    case "$l" in [A-Za-z_]*:*) ;; *) return 1 ;; esac
  done
  return 0
}
if [ -f "$status" ]; then
  read_head
  case "$head_block" in
    *odexis_*) ;;
    *)
      status_store
      IFS= read -r first < "$status"
      case "$first" in [#A-Za-z0-9]*) plain=1 ;; *) plain="" ;; esac
      if [ -n "$store" ] && [ -n "$plain" ] && [ ! -f "$store.restored" ] && grep -q '^## odexis' "$proj/AGENTS.md" 2>/dev/null &&
         ! grep -q '^odexis_[a-z_]*:' "$status" 2>/dev/null && mkdir -p "${store%/*}" 2>/dev/null && mkdir "$store.lock" 2>/dev/null; then
        if [ ! -f "$store.restored" ] && : > "$store.restored"; then
          block=""
          [ -f "$store.head" ] && block="$(cat "$store.head")"
          if [ -z "$block" ] && [ -n "$gd" ]; then
            c="$(git -C "$proj" log -n 1 --format=%H -G'^odexis_[a-z_]*:' -- odexis/status.md 2>/dev/null)"
            for r in "$c" "$c^"; do
              [ -n "$c" ] || break
              block="$(git -C "$proj" show "$r:./odexis/status.md" 2>/dev/null | tr -d '\r' | awk 'NR==1 { sub(/^\357\273\277/, ""); if ($0 != "---") exit; print; next } { print } $0 == "---" { exit }')"
              whole "$block" && break
              block=""
            done
          fi
          whole "$block" || block=""
          if [ -n "$block" ]; then
            new="$store.new.$$"
            touch -r "$status" "$new.time" 2>/dev/null
            if tr -d '\r' < "$status" | cmp -s - "$status"; then printf '%s\n\n' "$block"; else printf '%s\n\n' "$block" | awk '{ printf "%s\r\n", $0 }'; fi > "$new" 2>/dev/null
            cat "$status" >> "$new" 2>/dev/null && cat "$new" > "$status" && restored=1
            touch -r "$new.time" "$status" 2>/dev/null
            rm -f "$new" "$new.time" 2>/dev/null
            [ -n "$restored" ] && read_head
          fi
        fi
        rmdir "$store.lock" 2>/dev/null
      fi
      ;;
  esac
fi

# Baselines for the stop step. The Corrections section as it was when this conversation began:
if [ -n "$sid" ] && [ -n "$data" ] && [ -f "$status" ]; then
  mkdir -p "$data/sessions" 2>/dev/null
  section="$(awk '/^## /{on=($0 ~ /^## Corrections/)} on' "$status")"
  [ -f "$data/sessions/$sid.base" ] || printf '%s\n' "$section" | cksum > "$data/sessions/$sid.base" 2>/dev/null
  # The thread: the project's files and the status file as they are now.
  w="$(work_sig)"
  [ -n "$w" ] && [ ! -f "$data/sessions/$sid.work" ] && printf '%s\n%s\n' "$w" "$(cksum < "$status")" > "$data/sessions/$sid.work" 2>/dev/null
  find "$data/sessions" -type f -mtime +30 -delete 2>/dev/null
fi

if [ ! -f "$status" ]; then
  say "odexis: odexis/status.md is missing; CLAUDE.md still loads it."
  exit 0
fi
keep_history   # what left the status file between two conversations (an edit by hand, another tool) is kept too

# A fact that is worth telling the user is given once in a conversation: a session that is
# resumed or compacted starts again and would bring the same sentence back, and the model told
# it again. What was given is kept without its numbers, which change as the work moves.
fact() {
  local k
  given=""
  k="$(printf '%s' "$1" | tr -d '0-9')"
  if [ -n "$sid" ] && [ -n "$data" ]; then
    grep -qxF "$k" "$data/sessions/$sid.told" 2>/dev/null && return 0
    mkdir -p "$data/sessions" 2>/dev/null
    { printf '%s\n' "$k" >> "$data/sessions/$sid.told"; } 2>/dev/null
  fi
  out="$out $1"; given=1
}
# The two facts that only a prune settles (an old prune, a changed model) are given again only
# after thirty days: said in every new conversation they would be told to the user every day of a
# project that is never pruned. The day they were last given is kept beside the step's copy of
# the status file, with what the fact was about (the model's name), so that another model within
# the thirty days is still told; where the step has no such place they are given as before. The
# day is that of the start that gave the fact to the model, whether or not it reached the user.
# In Grok Build the line waits for a tool call (common.sh, say), so the day is written beside its
# place and moved there by the step that gives the line.
due() {   # $1: the fact's name, $2: what it is about, $3: "look" = only ask, note nothing yet
  [ -n "$mark" ] || return 0
  local f="${mark%.mark}.told-$1" now last="" about=""
  now=$(( $(date +%s) / 86400 ))
  [ -f "$f" ] && { IFS= read -r last; IFS= read -r about; } < "$f"
  last="${last//[^0-9]/}"
  [ -n "$last" ] && [ $((now - last)) -lt 30 ] && [ "$about" = "$2" ] && return 1
  [ "$3" = look ] && return 0
  if [ "$tool" = grok ] && [ -n "$data" ] && [ -n "$sid" ]; then
    mkdir -p "$data/sessions" 2>/dev/null; printf '%s\n' "$f" >> "$data/sessions/$sid.due" 2>/dev/null; f="$f.new"
  fi
  printf '%s
%s
' "$now" "$2" > "$f" 2>/dev/null
  return 0
}
out="odexis: odexis/status.md was last changed on $(date -r "$status" +%Y-%m-%d 2>/dev/null || stat -f %Sm -t %Y-%m-%d "$status" 2>/dev/null)."

[ -n "$restored" ] && fact "The header block of odexis/status.md was gone and odexis put it back as it last was (the file shows as changed for that)."
# The fields are read in one pass by the shell itself: a pipeline of four programs for each field
# was a second of every start on Windows, where starting a program is slow. The first line of a
# field counts; its value loses the blanks around it and one quote mark at each end.
unset pruned files pmodel installed folders
rest="$head_block$nl"
while [ -n "$rest" ]; do
  l="${rest%%"$nl"*}"; rest="${rest#*"$nl"}"
  case "$l" in odexis_pruned:* | odexis_files:* | odexis_model:* | odexis_installed:* | odexis_tool_folders:*) ;; *) continue ;; esac
  v="${l#*:}"; v="${v#"${v%%[![:space:]]*}"}"; v="${v%"${v##*[![:space:]]}"}"
  case "$v" in \"* | \'*) v="${v:1}" ;; esac
  case "$v" in *\" | *\') v="${v%?}" ;; esac
  case "$l" in
    odexis_pruned:*) : "${pruned=$v}" ;;
    odexis_files:*) : "${files=$v}" ;;
    odexis_model:*) : "${pmodel=$v}" ;;
    odexis_installed:*) : "${installed=$v}" ;;
    odexis_tool_folders:*) : "${folders=$v}" ;;
  esac
done
if [ -z "$pruned$files$pmodel$installed" ]; then
  # For the model alone: nothing here is the user's to act on.
  fact "The status file has no header fields of odexis, so its fields could not be looked at."
else
  missing=""
  old_ifs="$IFS"; IFS=','
  for f in $files; do
    f="$(printf '%s' "$f" | sed "s/^[[:space:]]*//; s/[[:space:]]*\$//; s/^[\"']//; s/[\"']\$//")"
    [ -n "$f" ] && [ ! -e "$proj/$f" ] && missing="$missing $f"
  done
  IFS="$old_ifs"
  [ -n "$missing" ] && fact "Setup files that are missing:$missing. This is worth telling the user once: $SETUP (started by the user) adds what is missing."
  case "$pruned" in
    [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9])
      d="$(date +%Y-%m-%d)"; y="${d%%-*}"; m="${d#*-}"; m="${m%-*}"; d="${d##*-}"
      ty=$((10#$y)); tm=$((10#$m - 3))
      [ "$tm" -le 0 ] && { tm=$((tm + 12)); ty=$((ty - 1)); }
      limit="$(printf '%04d-%02d-%s' "$ty" "$tm" "$d")"
      [[ "$pruned" < "$limit" ]] && due prune && fact "The last prune was on $pruned, more than three months ago. This is worth telling the user once: $PRUNE is started by the user."
      ;;
  esac
  # The tool does not always give the model name; a suffix such as [1m] is not part of it.
  model="$(field1 model)"; [ -n "$model" ] || model="$(field1 modelName)"; model="${model%%\[*}"
  [ "$model" = auto ] && model=""   # Antigravity's name for "the tool chooses": not a model
  # Without this session's model nothing can be compared here, and nothing is said: a sentence that
  # left the comparison to the model was passed on to the user although nothing had changed.
  if [ -n "$pmodel" ] && [ -n "$model" ] && [ "$model" != "$pmodel" ] && due model "$model"; then
    fact "This session's model is $model; the model at the last prune was $pmodel. This is worth telling the user once: $PRUNE is started by the user."
  fi
fi
# What waits: the lines under "Waiting" of the status file (what only time or the user brings).
# Their count is given when the lines are new or changed, and again after thirty days: said at
# every start, a line nobody answers would be raised with the user in every conversation.
# Read by the shell itself; a status file without the heading costs one pass over its lines.
# Not in a project odexis was removed from (the start file's odexis section is the measure), and
# not where the step has no place for its notes: there it could not tell whether it was said.
waits=""; nwait=0; on=""
while IFS= read -r l || [ -n "$l" ]; do
  l="${l%$cr}"
  case "$l" in
    '## Waiting'*) on=1 ;;
    '## '*) on="" ;;
    '- '* | '* '*) [ -n "$on" ] && { nwait=$((nwait + 1)); waits="$waits | $l"; } ;;
  esac
done < "$status"
# Noted as given only when the sentence went out: in a resumed conversation that already had
# it, changed lines are told at the next conversation's start.
if [ "$nwait" -gt 0 ] && [ -n "$mark" ] && grep -q '^## odexis' "$proj/AGENTS.md" 2>/dev/null && due waiting "$waits" look; then
  fact "Lines under \"Waiting\" in odexis/status.md: $nwait (what only the user or a date brings). This is worth telling the user once: say what waits for them."
  [ -n "$given" ] && due waiting "$waits"
fi
say "$out"

# The tools' own folders out of sight. Windows shows names that begin with a dot (the other
# systems' file managers hide them by themselves), so where the header says so the system's
# hidden mark is set on those folders: at the project's top, and one level down, where a work
# folder keeps its own skills. A folder is marked once (the list lies beside the step's copy of
# the status file, never among the project's files), so the start of a conversation costs nothing
# after the first; a clone gets the mark again, since the list does not travel with it, and a
# folder made later gets it at the next start (one that was deleted and made again under the
# same name does not). A file is never marked (a marked file cannot be written again), and a
# link is left alone. Where a header that is still there no longer has the line, or has it with
# another value (the user's choice, or a removal), the mark is taken off the listed folders and the
# list goes; a header block that a write dropped for a moment changes nothing. Nothing is said of it.
case "$OSTYPE" in
  msys* | cygwin* | win32*)
    if [ -n "$mark" ]; then
      list="${mark%.mark}.hidden"
      if [ "$folders" = hidden ]; then
        listed=""; [ -f "$list" ] && listed="$(<"$list")"
        for d in "$proj"/.claude "$proj"/.agents "$proj"/.codex "$proj"/.cursor "$proj"/.grok "$proj"/*/.claude "$proj"/*/.agents; do
          [ -d "$d" ] && [ ! -L "$d" ] || continue
          rel="${d#"$proj"/}"
          case "
$listed
" in *"
$rel
"*) continue ;; esac
          attrib +h "$d" >/dev/null 2>&1 && printf '%s\n' "$rel" >> "$list" 2>/dev/null
        done
      elif [ -f "$list" ] && [ -n "$head_block" ]; then
        while IFS= read -r rel; do
          [ -n "$rel" ] && [ -d "$proj/$rel" ] && attrib -h "$proj/$rel" </dev/null >/dev/null 2>&1
        done < "$list"
        rm -f "$list" 2>/dev/null
      fi
    fi
    ;;
esac
exit 0
