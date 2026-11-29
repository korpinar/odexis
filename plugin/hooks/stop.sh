#!/bin/bash
# odexis, end of a reply. Three facts, each said at most once for what it is about:
# 1. The thread: files of the project changed since the conversation's last settled state and
#    odexis/status.md did not. The model goes on once and brings the status file up to date
#    (a sentence in the start file asked for the same and was forgotten after small work).
# 2. The "Corrections" section of odexis/status.md changed since the conversation began and now
#    holds two or more corrections (the only case in which one may have come twice).
# 3. Two or more helpers were started in the conversation (the only case in which the same side
#    job may have been handed to a helper twice).
# It also ages the list of commands the user was asked about (shell-read.sh), so that a yes is
# good for the reply it was given in or the next one.
# It writes nothing into the project's files; its own notes live in the plugin's data folder, or
# in the project's .git folder where the tool gives the plugin none.
input="$(cat)"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "$(dirname "$0")/common.sh"
status="$proj/odexis/status.md"
[ -f "$status" ] || exit 0
[ -n "$data" ] || exit 0
[ -n "$sid" ] || exit 0
mkdir -p "$data/sessions" 2>/dev/null
# A command the user was asked about passes in this reply or the next one, not later.
if ! going_on; then
  rm -f "$data/sessions/$sid.asked.old" 2>/dev/null
  [ -f "$data/sessions/$sid.asked" ] && mv -f "$data/sessions/$sid.asked" "$data/sessions/$sid.asked.old" 2>/dev/null
fi

# --- 1. the thread
work="$(work_sig)"
if [ -n "$work" ]; then
  st="$(cksum < "$status")"
  wfile="$data/sessions/$sid.work"
  nfile="$data/sessions/$sid.nudged"
  if [ ! -f "$wfile" ]; then
    printf '%s\n%s\n' "$work" "$st" > "$wfile" 2>/dev/null
  else
    bwork="$(sed -n 1p "$wfile")"; bst="$(sed -n 2p "$wfile")"
    if [ "$work" != "$bwork" ]; then
      if [ "$st" != "$bst" ] || [ "$(cat "$nfile" 2>/dev/null)" = "$work" ] || going_on; then
        printf '%s\n%s\n' "$work" "$st" > "$wfile" 2>/dev/null   # settled: brought up to date, asked once already, or this reply was itself sent on by a note
      else
        printf '%s\n' "$work" > "$nfile" 2>/dev/null
        go_on "odexis: files of this project changed in this conversation and odexis/status.md did not. Bring odexis/status.md up to date now, with the file tools: \"Where we left off\" says in a line or two where things stand (replace what is stale), \"Open work\" loses what is finished and gains what still waits, a step only the user can do included. If the project commits at the end of each piece of work, commit the status file too. Your reply to the user stands as it is: repeat none of it, and say nothing of this note."
        exit 0
      fi
    elif [ "$st" != "$bst" ]; then
      printf '%s\n%s\n' "$work" "$st" > "$wfile" 2>/dev/null
    fi
  fi
fi

# --- 2 and 3. a helper's job, or a correction, that may have come twice
going_on && exit 0
hfile="$data/sessions/$sid.helpers"
hsaid="$data/sessions/$sid.hsaid"
if [ -f "$hfile" ] && [ ! -f "$hsaid" ]; then
  hn=$(grep -c . "$hfile" 2>/dev/null)
  if [ "${hn:-0}" -ge 2 ] && : > "$hsaid"; then
    go_on "odexis: helpers were started $hn times in this conversation. When two of them did the same job, the odexis:grow skill makes that job a project agent, shown to the user in one line first; otherwise nothing more is needed."
    exit 0
  fi
fi

base="$data/sessions/$sid.base"
said="$data/sessions/$sid.said"
[ -f "$base" ] || exit 0
[ -f "$said" ] && exit 0
section="$(awk '/^## /{on=($0 ~ /^## Corrections/)} on' "$status")"
[ "$(printf '%s\n' "$section" | cksum)" = "$(cat "$base")" ] && exit 0
count=$(printf '%s\n' "$section" | sed '1d' | grep -v '^[[:space:]]*$' | grep -v -c '^[[:space:]]*(none')
[ "$count" -ge 2 ] || exit 0
: > "$said" || exit 0
go_on "odexis: the Corrections section of odexis/status.md changed in this conversation and now holds $count corrections. When two of them say the same thing, the odexis:grow skill turns them into a rule; otherwise nothing more is needed."
exit 0
