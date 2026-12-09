#!/bin/bash
# odexis, before the status file is written anew: a write of the whole file that would drop the header block (the odexis_ fields between two --- lines, which an import does not show) is refused,
# with the block in the reason. An edit of some lines is not looked at (that is how a removal takes the fields out); the end-of-reply step is the net where this step does not run.
IFS= read -r -d '' input; input="${input%$'\n'}"
exec 2>/dev/null   # the step's own errors are nobody's to read
. "${0%[/\\]*}/common.sh" || . "$(dirname "$0")/common.sh"
st="$proj/odexis/status.md"
[ -f "$st" ] || exit 0
flat="${input//$'\r'/}"; flat="${flat//$'\n'/}"
# The file that is written must be this project's status file, by its whole path, in any of the
# spellings a tool gives a path (C:\x, C:/x, /c/x, /C:/x; relative; upper or lower case).
same() { printf '%s' "$1" | tr 'A-Z' 'a-z' | sed -e 's#\\\\#/#g' -e 's#\\#/#g' -e 's#//*#/#g' -e 's#^/\([a-z]\):/#\1:/#' -e 's#^/\([a-z]\)/#\1:/#' -e 's#^\./##'; }
path=""
for k in file_path TargetFile path; do
  case "$flat" in *"\"$k\""*) path="${flat#*\"$k\"}"; path="${path#*\"}"; path="${path%%\"*}"; break ;; esac
done
case "$(same "$path")" in "odexis/status.md" | "$(same "$st")") ;; *) exit 0 ;; esac
# The start of the new file's text: "content" (Claude Code, Grok Build), "contents" (Grok Build, other tools), "CodeContent" (Antigravity); none: not a write of a whole file. Cut by the shell itself (a pattern was too slow).
text=""; whole=""
for k in content contents CodeContent; do
  case "$flat" in *"\"$k\""*) text="${flat#*\"$k\"}"; text="${text#*\"}"; text="${text:0:1500}"; whole=1; break ;; esac
done
[ -n "$whole" ] || exit 0
text="${text//\\r/}"   # Windows line ends in the new text (written \r\n in the input)
block="$(tr -d '\r' < "$st" | awk 'NR==1 { sub(/^\357\273\277/, ""); if ($0 != "---") exit; print; next } { print } $0 == "---" { exit }')"
case "$block" in *odexis_*) ;; *) exit 0 ;; esac
# The new text keeps the block when it begins with a --- line and has a field of odexis before
# the line that closes the block (in the input a line end is written \n).
case "$text" in
  '---\n'*) top="${text#---}"; top="${top%%'\n---'*}"; case "$top" in *odexis_[a-z]*:*) exit 0 ;; esac ;;
esac
refuse "odexis: odexis/status.md begins with a header block that the import does not show, and this write would drop it. Write the file again with these lines at its very top, as they are, then an empty line, then your content:
$block
(Only a removal of odexis takes its fields out of the block, by editing those lines.)"
exit 0
