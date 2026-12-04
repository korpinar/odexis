#!/bin/bash
# odexis, before a file is written in Grok Build, which has no way to start a step for one file
# only: one start for the two steps that look at a write. A write of the status file goes to the
# guard of its header block (header.sh); every other write, and a write of the status file that
# the guard lets through, to the project's block on writing outside its folder (shell-read.sh).
# The first of the two that says something is passed on. The guard runs without the carrier of
# the start line (ODEXIS_NO_CARRY): a start line it gave would count as its answer, and the second
# step would not run; the second step, when it has nothing to say, gives the line.
IFS= read -r -d '' input; input="${input%$'\n'}"
exec 2>/dev/null   # the step's own errors are nobody's to read
d="${0%[/\\]*}"; [ -f "$d/common.sh" ] || d="$(dirname "$0")"
out=""
case "$input" in *status.md*) out="$(printf '%s' "$input" | ODEXIS_NO_CARRY=1 bash "$d/header.sh")" ;; esac
[ -n "$out" ] || out="$(printf '%s' "$input" | bash "$d/shell-read.sh")"
[ -n "$out" ] && printf '%s\n' "$out"
exit 0
