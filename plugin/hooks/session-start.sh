#!/bin/bash
# odexis, session start: reports facts about the project's odexis files and gives no orders. It keeps what left the status file in odexis/history/, restores a lost header block
# once, and on Windows sets the hidden mark on the tools' own folders (the block at the end). Silent in a project that has nothing to do with odexis.
IFS= read -r -d '' input; input="${input%$'\n'}"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "${0%[/\\]*}/common.sh" || . "$(dirname "$0")/common.sh"
status="$proj/odexis/status.md"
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
read_head() { head_block="$(tr -d '\r' < "$status" | awk 'NR==1{sub(/^\357\273\277/,"")} NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} NR>1{print}')"; }
head_block=""; restored=""
nl=$'\n'; cr=$'\r'   # in a variable: an old bash does not read $'...' inside a quoted ${...}
# A status file that lost its header block gets it back once, before the baselines are taken: the block as the steps last saw it, else as the last commit that had one holds it.
# The note is written before the search (a search that runs out of time is not repeated). Not where the start file lost its odexis section (a removal), nor where the file begins with
# another block, a byte-order mark or an empty line, nor where fields of odexis stand further down. Only a whole block (a --- line, lines of fields, a --- line) is put back.
# One start at a time (the lock of keep_history); the file keeps the time of its last change.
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

# A fact worth telling the user is given once in a conversation (a resumed or compacted session starts again); what was given is kept without its numbers.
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
# The facts that only a prune settles, and the backup's, are given again only after thirty days: the day is kept beside the step's copy of the status file with what the fact was about
# (the model's name, the backup's date), so that another model or a newer backup is told. Without such a place they are given every time. In Grok Build the line waits for a tool call
# (common.sh, say), so the day is written beside its place and moved there by the step that gives the line.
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
# The fields are read in one pass by the shell itself (a program per field was a second on Windows); the first line of a field counts.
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
  model="$(field1 model)"; [ -n "$model" ] || model="$(field1 modelName)"; model="${model%%\[*}"
  [ "$model" = auto ] && model=""   # Antigravity's name for "the tool chooses": not a model
# Without this session's model nothing can be compared, and nothing is said.
  if [ -n "$pmodel" ] && [ -n "$model" ] && [ "$model" != "$pmodel" ] && due model "$model"; then
    fact "This session's model is $model; the model at the last prune was $pmodel. This is worth telling the user once: $PRUNE is started by the user."
  fi
fi
# What waits: the lines under "Waiting" of the status file. Their count is given when they are new or changed, and after thirty days; not where odexis was removed (no odexis section) or the step has no place for its notes.
waits=""; nwait=0; on=""
while IFS= read -r l || [ -n "$l" ]; do
  l="${l%$cr}"
  case "$l" in
    '## Waiting'*) on=1 ;;
    '## '*) on="" ;;
    '- '* | '* '*) [ -n "$on" ] && { nwait=$((nwait + 1)); waits="$waits | $l"; } ;;
  esac
done < "$status"
# Noted as given only when the sentence went out.
if [ "$nwait" -gt 0 ] && [ -n "$mark" ] && grep -q '^## odexis' "$proj/AGENTS.md" 2>/dev/null && due waiting "$waits" look; then
  fact "Lines under \"Waiting\" in odexis/status.md: $nwait (what only the user or a date brings). This is worth telling the user once: say what waits for them."
  [ -n "$given" ] && due waiting "$waits"
fi
# The last backup (odexis/backup.txt: place=, date=, epoch=), told when it is over seven days old.
bplace=""; bdate=""; bepoch=""
if [ -f "$proj/odexis/backup.txt" ]; then
  while IFS= read -r l || [ -n "$l" ]; do
    l="${l%$cr}"
    case "$l" in place=*) bplace="${l#place=}" ;; date=*) bdate="${l#date=}" ;; epoch=*) bepoch="${l#epoch=}" ;; esac
  done < "$proj/odexis/backup.txt"
fi
case "$bepoch" in '' | *[!0-9]*) bepoch="" ;; esac
if [ -n "$bplace" ] && [ -n "$bdate" ] && [ -n "$bepoch" ] && [ "${#bepoch}" -le 12 ] &&
   [ $(( ${EPOCHSECONDS:-$(date +%s)} - 10#$bepoch )) -gt 604800 ] &&
   grep -q '^## odexis' "$proj/AGENTS.md" 2>/dev/null && due backup "$bdate" look; then
  fact "The last backup of this project was made on $bdate, more than seven days ago. This is worth telling the user once: a new one is made when they ask for a backup."
  [ -n "$given" ] && due backup "$bdate"
fi
say "$out"

# The tools' own folders out of sight on Windows, where the header says so: the hidden mark is set once on each, at the project's top and one level down (the list lies beside the step's
# copy of the status file). A file is never marked (a marked file cannot be written again), a link is left alone. Where the header no longer has the line, or another value, the mark
# is taken off and the list goes; a header block that a write dropped for a moment changes nothing. Nothing is said of it.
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
