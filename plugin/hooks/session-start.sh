#!/bin/bash
# odexis, session start: reports facts about the project's odexis files. It gives no orders and
# changes no file of the project. Silent in a project that has nothing to do with odexis.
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
out="odexis: odexis/status.md was last changed on $(date -r "$status" +%Y-%m-%d 2>/dev/null || stat -f %Sm -t %Y-%m-%d "$status" 2>/dev/null)."

lines=$(cat "$proj/AGENTS.md" "$status" 2>/dev/null | wc -l | tr -d ' ')
[ "${lines:-0}" -ge 200 ] && fact "AGENTS.md and odexis/status.md together have $lines lines; the measure is under 200. This is worth telling the user once: $PRUNE (started by the user) brings it down."

# Header fields, between the first two --- lines of the status file.
# A carriage return or a byte-order mark must not hide the header.
head_block="$(tr -d '\r' < "$status" | awk 'NR==1{sub(/^\357\273\277/,"")} NR==1 && $0!="---"{exit} NR>1 && $0=="---"{exit} NR>1{print}')"
field() { printf '%s\n' "$head_block" | sed -n "s/^$1:[[:space:]]*//p" | head -n 1 | sed "s/[[:space:]]*\$//; s/^[\"']//; s/[\"']\$//"; }
pruned="$(field odexis_pruned)"
files="$(field odexis_files)"
pmodel="$(field odexis_model)"
if [ -z "$pruned$files$pmodel$(field odexis_installed)" ]; then
  fact "The status header has no odexis fields, so only the date and the length could be measured; $SETUP (started by the user) adds them."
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
      [[ "$pruned" < "$limit" ]] && fact "The last prune was on $pruned, more than three months ago. This is worth telling the user once: $PRUNE is started by the user."
      ;;
  esac
  # The tool does not always give the model name; a suffix such as [1m] is not part of it.
  model="$(printf '%s' "$input" | sed -n -E 's/.*"(model|modelName)"[[:space:]]*:[[:space:]]*"([^"]*)".*/\2/p' | head -n 1 | sed 's/\[.*$//')"
  [ "$model" = auto ] && model=""   # Antigravity's name for "the tool chooses": not a model
  # Without this session's model nothing can be compared here, and nothing is said: a sentence that
  # left the comparison to the model was passed on to the user although nothing had changed.
  if [ -n "$pmodel" ] && [ -n "$model" ] && [ "$model" != "$pmodel" ]; then
    fact "This session's model is $model; the model at the last prune was $pmodel. This is worth telling the user once: $PRUNE is started by the user."
  fi
fi
say "$out"
exit 0
