# Security

## What odexis runs on your computer

odexis is text for the model (five skills) and a few short Bash scripts in `plugin/hooks/`, with a small launcher beside them that only finds Bash and starts one of them. The scripts read the project's own files and the input the tool hands them, write and tidy small notes of their own (in the tool's data folder for the plugin, or inside the project's `.git` folder), ask Git for the state of the project's files, and make no network connection. Into the project itself they write one file: the history (`odexis/history/`, one file a month), where every line that leaves the project's record of where things stand is kept as it was; they add that one file to Git's index, so that your next commit takes it, and they make no commit themselves. One more file is changed in one case: when `odexis/status.md` has lost the block of `odexis_` fields at its top, the step at the start of a conversation puts that block back as it last was (from its own note, or from the last commit that had it), once for a copy of the project; the text below the block stays as it is. On Windows, where the project's record says so (`odexis_tool_folders: hidden`, which setup writes after telling you), they also set the system's hidden mark on the folders the tools keep for themselves (`.claude`, `.agents`, `.codex`, `.cursor`, `.grok`, and the first two inside a folder directly under the project), never on a file and never on a link; the mark changes nothing inside them. Nothing else of odexis is copied into your project except the files setup writes after your yes.

Like every plugin, odexis runs with your own permissions. Read it before you install it: five skills in plain text and the automatic steps in shell script.

## What its protections are, and are not

The rules setup writes (being asked before work is sent, secret files kept unread, the block on writing outside the project) catch the usual ways of doing these things. They are not a security boundary: a command that reaches a secret file without naming it is not caught. In Antigravity, Codex and Grok Build the rules are applied by odexis's own scripts to the commands and file calls those tools show them (in Codex the block on writing outside the project is the work of Codex's own sandbox, in its default mode; Grok Build reads the rules on secret files and on asking itself, and odexis's scripts add the first for commands the tool does not look into, and the block on writing outside the project).

## Reporting a problem

If you find a way in which odexis itself exposes a secret, runs something it should not, or writes where it should not, please report it privately: on the repository's page open "Security", then "Report a vulnerability". Say which tool and version you use and how to see the problem. Please do not open a public issue for it.

Only the newest release is fixed.
