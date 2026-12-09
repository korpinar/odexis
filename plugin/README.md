# odexis (plugin)

Six skills and a few automatic steps that keep a project's thread, safety, forms and growth steady while the model does the work.

- `skills/setup`: `/odexis:setup` writes the project's first files after saying what it will add; `/odexis:setup remove` takes odexis's lines out.
- `skills/plan`: an interview that starts with what the thing is for, and one approved plan for large or unclear work, kept as a file in `odexis/plans/` with its closing.
- `skills/grow`: where a new lasting rule, form or skill of the project belongs (a skill of one work folder inside that folder).
- `skills/prune`: `/odexis:prune` proposes what the project no longer needs.
- `skills/backup`: on the user's words, one zip of the whole project folder in a folder the user named once, made and checked by `scripts/backup.py` (Python, standard library); the last five are kept.
- `skills/report`: prepares a report to odexis's makers about something that did not work, shows it and hands over a filled link; it sends nothing.
- `hooks/`: one line of facts at session start; at the end of a reply, the status file brought up to date when work was done without it and cut down when it passed its measure, one fact when a correction or a helper's job may have come twice, and a finished plan whose file was left open closed; whenever lines leave the status file they are kept, as they were, in `odexis/history/`, and a write of the whole status file that would drop its header block is refused (Claude Code, Antigravity and Grok Build; Codex changes a file by patches); before a shell command, the project's own rules on files that are not to be read (in Antigravity and Codex also its rules on asking before sending; Grok Build reads those itself. In Antigravity and Grok Build also its block on writing outside the folder; in Codex that is the work of Codex's own sandbox). The history is the one file they write into the project, apart from a lost header block of the status file, which the start step puts back once; on Windows, where the project's status header says so, they also set the system's hidden mark on the tools' own folders. `hooks.json` and `hooks/run.cmd` are how Antigravity starts them, `hooks/codex.json` how Codex does, `hooks/grok.json` how Grok Build does. In Grok Build the line of facts for the start of a conversation is given to the model with the first command, write or helper, since that tool passes nothing on from a step at the start.

Installation and use are described in the README of the repository.
