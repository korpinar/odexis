#!/bin/bash
# odexis, before a shell command (on Antigravity also before a file is read, and there and on
# Grok Build before a file is written): applies the project's own Read(...) deny rules to the whole
# command text. The tool applies them to the file commands it can analyze; a loop or a script
# that names the file elsewhere in the command is not covered there. A rule the user takes out
# of the project's settings is gone here too. Silent when no rule names anything in the command.
IFS= read -r -d '' input; input="${input%$'\n'}"
exec 2>/dev/null   # the step's own errors (a notes folder that cannot be written) are nobody's to read
. "${0%[/\\]*}/common.sh" || . "$(dirname "$0")/common.sh"
[ -f "$proj/.claude/settings.json" ] || [ -f "$proj/.claude/settings.local.json" ] || exit 0
set_=""; for sf in "$proj/.claude/settings.json" "$proj/.claude/settings.local.json"; do sx=""; [ -f "$sf" ] && IFS= read -r -d '' sx < "$sf"; set_="$set_$sx"; done; set_="${set_//$'\r'/}"; set_="${set_//$'\n'/}"
rules=""; case "$set_" in *'"Read('*) rules="$(printf '%s' "$set_" |
  grep -o -E '"deny"[[:space:]]*:[[:space:]]*\[([[:space:]]*"(\\.|[^"\\])*"[[:space:]]*,?)*' | grep -o '"Read([^"]*)"')" ;; esac
[ "$tool" = claude ] && [ -z "$rules" ] && exit 0   # Claude Code applies the other settings itself
flat="$(printf '%s' "$input" | tr -d '\r\n')"
case "$tool" in
  agy)   # the tool call's arguments (a command line, or the path of a file to read)
    cmd="$(printf '%s' "$flat" | sed -n -E 's/.*"toolCall"[[:space:]]*:[[:space:]]*\{.*"args"[[:space:]]*:[[:space:]]*\{(("(\\.|[^"\\])*"|[^{}"])*)\}.*/\1/p')"
    # Arguments in a form not foreseen: the tool call whole, up to the input's next field.
    [ -z "$cmd" ] && case "$input" in *'"toolCall"'*) cmd="${input#*\"toolCall\"}"; cmd="${cmd%%,\"transcriptPath\"*}" ;; esac ;;
  *)     # a command line
    cmd="$(printf '%s' "$flat" | sed -n -E 's/.*"command"[[:space:]]*:[[:space:]]*"((\\.|[^"\\])*)".*/\1/p')"
    # A command given as a list of words (Codex): the tool's input whole.
    [ -z "$cmd" ] && case "$flat" in *'"tool_input"'*) cmd="${flat#*\"tool_input\"}" ;; esac ;;
esac
[ -n "$cmd" ] || exit 0

# Two more of the project's settings, in the tools other than Claude Code (which applies them
# itself): writing outside the project's folder, and asking the user before a command (Grok Build
# reads the rules on asking itself, so there only the first).
if [ "$tool" != claude ]; then
  norm() { # a path as one spelling: slashes, a drive as c:, small letters, and ".." taken out
    local p="${1//\\\\//}" o="" s; p="${p//\\//}"
    case "$p" in /[A-Za-z]/*) p="${p:1:1}:${p:2}" ;; esac
    p="$(printf '%s' "$p" | tr 'A-Z' 'a-z' | sed 's#//*#/#g')"; p="${p%/}"
    if [ "${BASH_VERSINFO[0]:-3}" -ge 4 ]; then local LC_ALL=C.UTF-8; eval 'p="${p,,}"'; fi   # letters outside English too, where this shell and its locale can
    local IFS=/
    for s in $p; do
      case "$s" in .) ;; ..) o="${o%/*}" ;; *) o="$o/$s" ;; esac
    done
    printf '%s' "${o#/}"
  }
  filetool=""
  case "$flat" in *'"write_file"'* | *'"edit_file"'* | *'"write_to_file"'* | *'"replace_file_content"'* | *'"multi_replace_file_content"'* | *'"tool_name":"Write"'* | *'"tool_name": "Write"'* | *'"tool_name":"Edit"'* | *'"tool_name": "Edit"'*) filetool=1 ;; esac
  # Grok Build: this step is started before a command and before a write; what is no command is a write.
  [ "$tool" = grok ] && case "$flat" in *'"tool_name":"run_terminal_c'* | *'"tool_name": "run_terminal_c'* | *'"tool_name":"Shell"'* | *'"tool_name": "Shell"'* | *'"tool_name":"Bash"'* | *'"tool_name": "Bash"'*) ;; *) filetool=1 ;; esac
  case "$filetool" in 1)
    # A file tool that writes: only where it writes is looked at, never what it writes (a line
    # that names a secret file, as in .gitignore, is not a read of that file).
    if printf '%s' "$set_" | grep -Eq '"blockWritesOutsideWorkingDirectories"[[:space:]]*:[[:space:]]*true'; then
      tp="$(printf '%s' "$flat" | sed -n -E 's/.*"(Path|TargetFile|AbsolutePath|file_path|filePath|target_file|path)"[[:space:]]*:[[:space:]]*"((\\.|[^"\\])*)".*/\2/p')"
      tp="${tp//\\\"/}"; tp="${tp//\"/}"   # a path given as text inside text loses its inner quotes
      tp="${tp//\\\\//}"; tp="${tp//\\//}"
      shopt -s nocasematch
      case "$tp" in file:///*) tp="${tp:7}" ;; esac
      case "$tp" in /[A-Za-z]:/*) tp="${tp#/}" ;; esac
      case "$tp" in   # the home folder by its usual names; a path without a root starts at the project
        '~/'* | '$HOME/'* | '${HOME}/'* | '%USERPROFILE%/'* | '$env:USERPROFILE/'*) tp="${HOME:-/nonexistent}/${tp#*/}" ;;
        '$'[A-Za-z_{\(]*/* | '%'[A-Za-z_]*'%'* | [A-Za-z][A-Za-z0-9+.-]*'://'*) tp="/unresolved/$tp" ;;   # another variable, or an address: where it leads is not known here
        /* | [A-Za-z]:*) ;;
        ?*) tp="$proj/$tp" ;;
      esac
      shopt -u nocasematch
      case "$tp" in ?*)
        np="$(norm "$tp")"; nj="$(norm "$proj")"; nh="$(norm "${HOME:-/nonexistent}")"
        case "$np" in
          "$nj" | "$nj"/*) ;;
          "$nh"/.gemini/*/brain/* | "$nh"/.grok/sessions/*) ;;   # the tool's own notes and plans for this conversation
          *) refuse "odexis: this project's settings block writing outside its folder, and ${tp//[\"\\]//} is outside it. Write inside the project, or tell the user where the file would have to go: that step is theirs." ;;
        esac ;;
      esac
    fi
    exit 0 ;;
  esac
  if [ -n "$cmd" ] && [ "$tool" != grok ]; then
    c2="$cmd"
    [ "$tool" = agy ] && { c3="$(printf '%s' "$flat" | sed -n -E 's/.*"CommandLine"[[:space:]]*:[[:space:]]*"((\\.|[^"\\])*)".*/\1/p')"; [ -n "$c3" ] && c2="$c3"; }
    c2="${c2//\\\\//}"; c2="${c2//\\n/;}"; c2="${c2//\\t/ }"; c2="${c2//\\r/ }"; c2="${c2//\\\"/\"}"
    asks="$(printf '%s' "$set_" | grep -o -E '"ask"[[:space:]]*:[[:space:]]*\[([[:space:]]*"(\\.|[^"\\])*"[[:space:]]*,?)*' | grep -o '"Bash([^"]*)"')"
    while IFS= read -r rule; do
      a="${rule#\"Bash(}"; a="${a%)\"}"; a="${a% \*}"; a="${a%:\*}"
      case "$a" in '' | *[!A-Za-z0-9\ ._-]*) continue ;; esac
      re="${a//./[.]}"; re="${re// /[[:space:]]+}"
      # The rule's words anywhere a command may start. A text that only names them (a commit
      # message) is asked about too: one question too many, never one too few.
      if [[ "$c2" =~ (^|[\;\&\|\(\"\'\`]|[[:space:]])$re([[:space:]]|[\;\&\|\)\"\'\`]|$) ]]; then
        key="$(printf '%s' "$c2" | cksum)"
        if [ -n "$data" ] && [ -n "$sid" ] && mkdir -p "$data/sessions" 2>/dev/null; then
          af="$data/sessions/$sid.asked"
          # Asked in this reply or the one before: it passes now, once. (The end-of-reply step
          # ages the list, so a question the user answered with no does not open the way later.)
          for f in "$af" "$af.old"; do
            if grep -qxF "$key" "$f" 2>/dev/null; then
              grep -vxF "$key" "$f" > "$f.new" 2>/dev/null; mv -f "$f.new" "$f" 2>/dev/null
              break 2
            fi
          done
          if printf '%s\n' "$key" >> "$af" 2>/dev/null; then
            refuse "odexis: this project asks the user before this command ($a): it is in the list of commands that send work where others can see it or that the user wants to be asked about. Ask the user now, in plain words, whether to go on. After their yes run the same command again: it will pass. Without their yes, do not run it."
            exit 0
          fi
        fi
        refuse "odexis: this project asks the user before this command ($a). Ask the user in plain words whether to go on; this step cannot let the command through here, so after their yes give them the command to run themselves."
        exit 0
      fi
    done <<< "$asks"
  fi
fi
[ -n "$rules" ] || exit 0
# The command as typed, near enough: a backslash becomes a slash (Windows paths), escapes become text.
cmd="${cmd//\\\\//}"; cmd="${cmd//\\n/ }"; cmd="${cmd//\\t/ }"; cmd="${cmd//\\\"/\"}"

W='[^[:space:]/"'\'';|&<>()]'   # one character of a file name
N='[^A-Za-z0-9_.-]'             # a character that cannot continue a file name
shopt -s nocasematch
lit() { # text -> the same text as a regular expression
  local t="$1" o="" ch k=0
  while [ "$k" -lt "${#t}" ]; do
    ch="${t:k:1}"
    case "$ch" in '.' | '+' | '*' | '?' | '(' | ')' | '[' | ']' | '{' | '}' | '^' | '$' | '|') o="$o[$ch]" ;; '\') ;; *) o="$o$ch" ;; esac
    k=$((k + 1))
  done
  o="${o//\[^\]/\\^}"; printf '%s' "$o"
}
while IFS= read -r rule; do
  pat="${rule#\"Read(}"; pat="${pat%)\"}"; pat="${pat//\\\\//}"   # a backslash in a rule is a slash
  pre=""
  case "$pat" in
    '~/'*)   # from the home folder: as typed, or the folder's own path
      p="${pat#\~/}"; pre="~|[$]HOME|[$][{]HOME[}]|[$]env:USERPROFILE|[$]USERPROFILE|%USERPROFILE%"
      if [ -n "$HOME" ]; then h="$(lit "${HOME//\\//}")"; pre="$pre|$h|[A-Za-z]:${h#/[A-Za-z]}"; fi
      pre="($pre)/" ;;
    '~' | '//' | '//'[A-Za-z]) continue ;;
    '//'[A-Za-z]'/'*)   # from a drive: /c/... or C:/...
      p="${pat#//?/}"; d="${pat:2:1}"; pre="(/$d|$d:)/" ;;
    './'*) p="${pat#./}" ;;
    *) p="$pat" ;;
  esac
  while [ "${p#/}" != "$p" ]; do p="${p#/}"; done
  case "$p" in *[A-Za-z0-9]*) ;; *) continue ;; esac   # a rule for everything names no file
  end="(\$|$N)"
  case "$p" in *'/**') p="${p%\*\*}"; end="" ;; esac   # everything under a folder
  re=""; i=0
  while [ "$i" -lt "${#p}" ]; do
    c="${p:i:1}"
    case "$c" in
      '*')
        if [ "${p:i:3}" = '**/' ]; then re="$re([^[:space:]]*/)?"; i=$((i + 2))
        elif [ "${p:i:2}" = '**' ]; then re="$re[^[:space:]]*"; i=$((i + 1))
        else re="$re$W*"; fi ;;
      '?') re="$re$W" ;;
      '[')   # a character class stays one; a lone bracket is text
        rest="${p:i+1}"; cls="${rest%%]*}"
        if [ "$cls" != "$rest" ] && [ -n "$cls" ]; then re="$re[${cls/#!/^}]"; i=$((i + ${#cls} + 1)); else re="$re\\["; fi ;;
      '.' | '+' | '(' | ')' | ']' | '{' | '}' | '^' | '$' | '|') re="$re\\$c" ;;
      '\') ;;
      *) re="$re$c" ;;
    esac
    i=$((i + 1))
  done
  re="(^|$N)($pre$re)$end"
  # A rule that does not make a valid expression is passed over, without a message.
  if [[ "$cmd" =~ $re ]] 2>/dev/null; then
    name="${BASH_REMATCH[2]}"; name="${name//[\"\\]/}"; pat="${pat//[\"\\]/}"
    msg="odexis: this command names $name, which this project's settings keep from being read (the rule Read($pat)); the rule holds here too. Leave that file's content out and tell the user it was left out. If the command does not read the file and only has the name in a text (a commit message, a line for another file), write that text with the file tools or without the name; any other step with that file is the user's to run."
    refuse "$msg"
    exit 0
  fi
done <<< "$rules"
exit 0
