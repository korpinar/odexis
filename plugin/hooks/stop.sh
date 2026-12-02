#!/bin/bash
# odexis, end of a reply. Seven facts, each said at most once for what it is about (the sixth and the seventh once in a conversation):
# 1. The thread: files of the project changed since the conversation's last settled state and
#    odexis/status.md did not. The model goes on once and brings the status file up to date
#    (a sentence in the start file asked for the same and was forgotten after small work).
# 2. The "Corrections" section of odexis/status.md changed since the conversation began and now
#    holds two or more corrections (the only case in which one may have come twice).
# 3. Two or more helpers were started in the conversation (the only case in which the same side
#    job may have been handed to a helper twice).
# 4. The status file holds more words than its measure, and a tenth more than when this was last
#    said (so a file that the model cut down as far as the work allows is not spoken of again
#    until it has grown further). Said together with fact 1 when both hold.
# 5. Lines left the status file and the file was committed in the same shell command, so they
#    could be kept only now: the model commits the month's history file (already added to Git).
# 6. The header block of the status file is gone while the start file still has its odexis
#    section (a write of the whole file dropped it and the guard before the write did not run:
#    a change through the shell, a step that ran out of time): the model puts it back.
# 7. A plan's file (odexis/plans/) whose closing is still open while "Open work" no longer names
#    the plan (the conversation that finishes a plan has not read the plan skill; the file's own
#    last section says how it is closed, and this is the net under it): the model closes it.
# No fact but the fifth, the sixth and the seventh is said from a reply that a note already
# continued (the thread's note is often followed by a change of the status file through the shell
# and its commit, and the history written then must not stay behind, nor a block that such a
# change dropped, nor a plan that the same reply finished): a reply is continued once, in those
# cases up to four times (the thread's or the size note, the sixth, the fifth, the seventh). The
# fifth has no mark of its own and comes again if a continued reply once more changes and commits
# the status file in one command; the tool's own cap bounds that and anything beyond.
# Before all of them it keeps what left the status file (common.sh, keep_history): the one file
# it writes into the project, in odexis/history/.
# It also ages the list of commands the user was asked about (shell-read.sh), so that a yes is
# good for the reply it was given in or the next one.
# Its own notes live in the plugin's data folder, or in the project's .git folder where the tool
# gives the plugin none.
input="$(cat)"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "$(dirname "$0")/common.sh"
status="$proj/odexis/status.md"
[ -f "$status" ] || exit 0
# Grok Build starts this step once more when the session closes: nothing said then would reach a
# model, and what it noted as said would be missing when the conversation is opened again.
if [ "$tool" = grok ]; then case "$input" in *'"reason":"end_turn"'* | *'"reason": "end_turn"'*) ;; *) exit 0 ;; esac; fi
keep_history
# Kept only now, and the status file is already committed (it was changed and committed in one
# shell command, where no step runs in between): the month's file would stay behind the commit.
late=""
if [ "${kept:-0}" -gt 0 ] && [ -n "$added" ] && git -C "$proj" ls-files --error-unmatch odexis/status.md >/dev/null 2>&1 &&
   [ -z "$(git -C "$proj" status --porcelain -- odexis/status.md 2>/dev/null)" ]; then
  late=1
fi
# The size of the status file: $size is the sentence to say, empty when there is nothing to say.
size=""
words=$(wc -w < "$status" | tr -d ' ')
if [ -n "$mark" ]; then
  if [ "${words:-0}" -le "$MEASURE" ]; then
    rm -f "$mark" 2>/dev/null
  elif m="$(cat "$mark" 2>/dev/null)"; m="${m//[^0-9]/}"; m="${m:-0}"; [ "$words" -lt "$m" ]; then
    echo "$words" > "$mark" 2>/dev/null   # cut down but still over: from here it is measured again
  elif ! going_on && [ "$words" -gt $((m + m / 10)) ]; then
    size="odexis/status.md holds $words words; its measure is $MEASURE. Cut it down now, with the file tools, to what the next conversation needs: under \"Where we left off\" a line or two on where things stand, under \"Open work\" what is still open, each in as few words as it takes (a plan's line keeps the path of its file); the lines under \"Corrections\", and under \"Waiting\" where the file has it, stay. Delete the rest there and copy nothing by hand: odexis itself keeps every line that leaves this file, as it was, in odexis/history/."
  fi
fi
say_size() { echo "$words" > "$mark" 2>/dev/null; }
END=" If the project commits at the end of each piece of work, commit the status file too (a history file that odexis has added to Git goes with that commit). Your reply to the user stands as it is: repeat none of it, and say nothing of this note."
[ -n "$late" ] && END=" The month's file under odexis/history/ is added to Git and not yet committed: commit it too.$END"
if [ -z "$data" ] || [ -z "$sid" ]; then
  [ -n "$size" ] && { say_size; go_on "odexis: $size$END"; }
  exit 0
fi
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
        [ -n "$size" ] && say_size
        go_on "odexis: files of this project changed in this conversation and odexis/status.md did not. Bring odexis/status.md up to date now, with the file tools: \"Where we left off\" says in a line or two where things stand (replace what is stale), \"Open work\" loses what is finished and gains what is still to do; what only time or the user brings is a line under \"Waiting\" where the file has that heading, otherwise under \"Open work\".${size:+ Also: $size}$END"
        exit 0
      fi
    elif [ "$st" != "$bst" ]; then
      printf '%s\n%s\n' "$work" "$st" > "$wfile" 2>/dev/null
    fi
  fi
fi

# --- 4. the size of the status file
if [ -n "$size" ]; then
  say_size
  go_on "odexis: $size$END"
  exit 0
fi

# --- 6. the header block is gone
latetxt=""; [ -n "$late" ] && latetxt=", together with this month's file under odexis/history/, which is added to Git and not yet committed"
if [ -n "$lost" ] && [ ! -f "$data/sessions/$sid.headsaid" ] && : > "$data/sessions/$sid.headsaid"; then
  go_on "odexis: the header block at the very top of odexis/status.md is gone (the import does not show it, so a rewrite of the file drops it). Put these lines back at its very top, as they are, with an empty line after them, and commit the file if the project commits its work$latetxt:
$lost
Your reply to the user stands as it is: repeat none of it, and say nothing of this note."
  exit 0
fi

# --- 5. the history written after the commit
if [ -n "$late" ]; then   # also from a continued reply: it does not come again when the model only commits, since nothing leaves the file then
  go_on "odexis: lines left odexis/status.md in this reply and the file was committed before odexis could keep them. They are now in odexis/history/, and that file is added to Git: commit it now, by itself. Your reply to the user stands as it is: repeat none of it, and say nothing of this note."
  exit 0
fi

# --- 7. a plan's file whose closing is still open, while "Open work" no longer names the plan
# Also from a continued reply (the reply that finishes a plan is mostly one the thread's note
# continued), once in a conversation. Only where a plan exists, and only the twenty files changed
# last are looked at, in one search, so the cost does not grow with the years' plans (a plan left
# open behind twenty newer ones is not spoken of). A plan is named by its file's whole path.
# Like the second and the third fact it needs the conversation's name and a place for the step's
# notes, and is not said where the tool gives neither. The search is made only when the status
# file or the number of plan files is another than at the last search of this conversation, so a
# reply that changed neither starts no program here (one, for the status file's checksum, in a
# folder without a Git history, where the thread's part has not taken it).
psaid="$data/sessions/$sid.plansaid"
plook="$data/sessions/$sid.planlook"
pkey=""; pold=""
if [ -d "$proj/odexis/plans" ] && [ ! -f "$psaid" ]; then
  set -- "$proj"/odexis/plans/*.md
  [ -e "$1" ] || set --   # no plan file: the pattern itself is not a file
  pkey="${st:-$(cksum < "$status")} $#"
  [ -f "$plook" ] && IFS= read -r pold < "$plook"
fi
if [ -n "$pkey" ] && [ "$pkey" != "$pold" ]; then
  printf '%s\n' "$pkey" > "$plook" 2>/dev/null
  open_work="$(awk '/^## /{on=($0 ~ /^## Open work/)} on' "$status")"
  # The list is taken first and walked outside the $( ): an old bash (3.2, as macOS ships it)
  # reads the ")" of a case pattern inside a command substitution as its end.
  open_list="$(cd "$proj/odexis/plans" 2>/dev/null && ls -t -- *.md 2>/dev/null | head -n 20 | tr '\n' '\0' | xargs -0 grep -l '^[[:space:]]*(open)' -- 2>/dev/null)"
  open_plan=""; nl=$'\n'; rest="$open_list$nl"
  while [ -n "$rest" ]; do
    f="${rest%%"$nl"*}"; rest="${rest#*"$nl"}"
    [ -n "$f" ] || continue
    case "$open_work" in *"odexis/plans/$f"*) ;; *) open_plan="$f"; break ;; esac
  done
  if [ -n "$open_plan" ] && : > "$psaid"; then
    go_on "odexis: the closing of odexis/plans/$open_plan is still open, and \"Open work\" in odexis/status.md no longer names that file. If the plan has ended, finished or given up, close it now as the last section of its file says; if it has not, put its line back into \"Open work\", with the file's path in it. If the project commits its work, commit what you change. Your reply to the user stands as it is: repeat none of it, and say nothing of this note."
    exit 0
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
