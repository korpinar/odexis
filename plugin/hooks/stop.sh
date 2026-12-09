#!/bin/bash
# odexis, end of a reply: six facts, each said at most once for what it is about (5 and 6 once in a conversation): 1 the thread (project files changed, the status file not); 2 two or more corrections; 3 two or more helpers; 4 the status file over its measure;
# 5 the header block gone; 6 a plan's closing open while "Open work" no longer names it. Only 5 and 6 are said from a reply a note already continued. First it keeps what left the status file (common.sh), ages shell-read.sh's list; notes in the data folder or .git.
IFS= read -r -d '' input; input="${input%$'\n'}"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "${0%[/\\]*}/common.sh" || . "$(dirname "$0")/common.sh"
status="$proj/odexis/status.md"
[ -f "$status" ] || exit 0
# Grok Build starts this step again when the session closes: nothing said then reaches a model.
if [ "$tool" = grok ]; then case "$input" in *'"reason":"end_turn"'* | *'"reason": "end_turn"'*) ;; *) exit 0 ;; esac; fi
keep_history
# Kept only after the status file was committed: the month's file would stay behind that commit.
late=""
if [ "${kept:-0}" -gt 0 ] && [ -n "$added" ] && git -C "$proj" ls-files --error-unmatch odexis/status.md >/dev/null 2>&1 &&
   [ -z "$(git -C "$proj" status --porcelain -- odexis/status.md 2>/dev/null)" ]; then
  late=1
fi
# The size of the status file: $size is the sentence to say, empty when there is nothing to say.
size=""
words=$(wc -w < "$status"); words="${words//[^0-9]/}"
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
[ -d "$data/sessions" ] || mkdir -p "$data/sessions" 2>/dev/null
if ! going_on; then
  [ -f "$data/sessions/$sid.asked.old" ] && rm -f "$data/sessions/$sid.asked.old" 2>/dev/null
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
    bwork=""; bst=""; { IFS= read -r bwork; IFS= read -r bst; } < "$wfile"
    if [ "$work" != "$bwork" ]; then
      if [ "$st" != "$bst" ] || [ "$(cat "$nfile" 2>/dev/null)" = "$work" ] || going_on; then
        printf '%s\n%s\n' "$work" "$st" > "$wfile" 2>/dev/null   # settled: brought up to date, asked once already, or this reply was itself sent on by a note
        [ -f "$nfile.held" ] && rm -f "$nfile.held" 2>/dev/null
      # While helpers run in the background nothing is said, for six ends of a reply at most.
      elif case "$input" in *'"type":"subagent"'* | *'"type": "subagent"'*) hn="$(cat "$nfile.held" 2>/dev/null)"; hn=$((${hn//[^0-9]/} + 1)); [ "$hn" -le 6 ] ;; *) false ;; esac; then
        echo "$hn" > "$nfile.held" 2>/dev/null; exit 0
      else
        [ -f "$nfile.held" ] && rm -f "$nfile.held" 2>/dev/null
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

# --- 5. the header block is gone
latetxt=""; [ -n "$late" ] && latetxt=", together with this month's file under odexis/history/, which is added to Git and not yet committed"
if [ -n "$lost" ] && [ ! -f "$data/sessions/$sid.headsaid" ] && : > "$data/sessions/$sid.headsaid"; then
  go_on "odexis: the header block at the very top of odexis/status.md is gone (the import does not show it, so a rewrite of the file drops it). Put these lines back at its very top, as they are, with an empty line after them, and commit the file if the project commits its work$latetxt:
$lost
Your reply to the user stands as it is: repeat none of it, and say nothing of this note."
  exit 0
fi

# --- 6. a plan's file whose closing is still open, while "Open work" no longer names the plan
# Also from a continued reply, once in a conversation. Only the twenty plan files changed last are looked at, in one search; a plan is named by its whole path.
# The search is made only when the status file or the number of plan files changed since the last one: a reply that changed neither starts no program.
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
