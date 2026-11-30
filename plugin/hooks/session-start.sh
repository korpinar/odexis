#!/bin/bash
# odexis, session start: reports facts about the project's odexis files and gives no orders. The one
# file it writes: what left the status file since the last look is kept in odexis/history/. On
# Windows, where the status header says so, it also sets the system's hidden mark on the tools' own
# folders (the block at the end). Silent in a project that has nothing to do with odexis.
input="$(cat)"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "$(dirname "$0")/common.sh"
status="$proj/odexis/status.md"
# The two commands only the user starts, the way this tool starts them.
case "$tool" in cursor) SETUP=/setup; PRUNE=/prune ;; codex) SETUP='$odexis:setup'; PRUNE='$odexis:prune' ;; *) SETUP=/odexis:setup; PRUNE=/odexis:prune ;; esac
loads=0
[ -f "$proj/CLAUDE.md" ] && grep -q '@odexis/status\.md' "$proj/CLAUDE.md" 2>/dev/null && loads=1
if [ ! -f "$status" ] && [ "$loads" = 0 ]; then
  # Not set up. Say one fact only where the project itself turns odexis on.
  cat "$proj/.claude/settings.json" "$proj/.claude/settings.local.json" 2>/dev/null | tr -d '\r\n' |
    grep -Eq '"odexis@odexis"[[:space:]]*:[[:space:]]*true' &&
    say "odexis: this project turns the odexis plugin on but is not set up yet. Setup is started only by the user, with $SETUP."
  exit 0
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
  k="$(printf '%s' "$1" | tr -d '0-9')"
  if [ -n "$sid" ] && [ -n "$data" ]; then
    grep -qxF "$k" "$data/sessions/$sid.told" 2>/dev/null && return 0
    mkdir -p "$data/sessions" 2>/dev/null
    { printf '%s\n' "$k" >> "$data/sessions/$sid.told"; } 2>/dev/null
  fi
  out="$out $1"
}
# The two facts that only a prune settles (an old prune, a changed model) are given again only
# after thirty days: said in every new conversation they would be told to the user every day of a
# project that is never pruned. The day they were last given is kept beside the step's copy of
# the status file, with what the fact was about (the model's name), so that another model within
# the thirty days is still told; where the step has no such place they are given as before. The
# day is that of the start that gave the fact to the model, whether or not it reached the user.
due() {   # $1: the fact's name, $2: what it is about
  [ -n "$mark" ] || return 0
  local f="${mark%.mark}.told-$1" now last about
  now=$(( $(date +%s) / 86400 ))
  last="$(sed -n 1p "$f" 2>/dev/null)"; last="${last//[^0-9]/}"
  about="$(sed -n 2p "$f" 2>/dev/null)"
  [ -n "$last" ] && [ $((now - last)) -lt 30 ] && [ "$about" = "$2" ] && return 1
  printf '%s
%s
' "$now" "$2" > "$f" 2>/dev/null
  return 0
}
out="odexis: odexis/status.md was last changed on $(date -r "$status" +%Y-%m-%d 2>/dev/null || stat -f %Sm -t %Y-%m-%d "$status" 2>/dev/null)."

# Header fields, between the first two --- lines of the status file.
# A carriage return or a byte-order mark must not hide the header.
head_block="$(tr -d '\r' < "$status" | awk 'NR==1{sub(/^\357\273\277/,"")} NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} NR>1{print}')"
# The fields are read in one pass by the shell itself: a pipeline of four programs for each field
# was a second of every start on Windows, where starting a program is slow. The first line of a
# field counts; its value loses the blanks around it and one quote mark at each end.
unset pruned files pmodel installed folders
nl=$'\n'   # in a variable: an old bash does not read $'...' inside a quoted ${...}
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
  fact "The status header has no odexis fields, so only the date could be told; $SETUP (started by the user) adds them."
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
      y=$(date +%Y); m=$(date +%m); d=$(date +%d)
      ty=$((10#$y)); tm=$((10#$m - 3))
      [ "$tm" -le 0 ] && { tm=$((tm + 12)); ty=$((ty - 1)); }
      limit="$(printf '%04d-%02d-%s' "$ty" "$tm" "$d")"
      [[ "$pruned" < "$limit" ]] && due prune && fact "The last prune was on $pruned, more than three months ago. This is worth telling the user once: $PRUNE is started by the user."
      ;;
  esac
  # The tool does not always give the model name; a suffix such as [1m] is not part of it.
  model="$(printf '%s' "$input" | sed -n -E 's/.*"(model|modelName)"[[:space:]]*:[[:space:]]*"([^"]*)".*/\2/p' | head -n 1 | sed 's/\[.*$//')"
  [ "$model" = auto ] && model=""   # Antigravity's name for "the tool chooses": not a model
  # Without this session's model nothing can be compared here, and nothing is said: a sentence that
  # left the comparison to the model was passed on to the user although nothing had changed.
  if [ -n "$pmodel" ] && [ -n "$model" ] && [ "$model" != "$pmodel" ] && due model "$model"; then
    fact "This session's model is $model; the model at the last prune was $pmodel. This is worth telling the user once: $PRUNE is started by the user."
  fi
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
        for d in "$proj"/.claude "$proj"/.agents "$proj"/.codex "$proj"/.cursor "$proj"/*/.claude "$proj"/*/.agents; do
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
