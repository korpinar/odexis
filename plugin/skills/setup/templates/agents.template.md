# {{PROJECT_NAME}}

{{PROJECT_DESCRIPTION}}

## Map

Where each kind of output goes. A folder that fits is used without asking; for a new purpose, propose the place once and add its line here.

{{MAP_LINES}}

## How we work

- Language: talk to the user and write the project's outputs in {{LANGUAGE}}.
- The records (`odexis/`, this file, skills) are written in English, also when the conversation is in another language; the user's own words go in as said, in quotes. Folders and record files you create get names in plain English letters.
- Check: `{{CHECK_COMMAND}}`.
- Commits: at the end of each piece of work, commit the changes to Git: {{COMMIT_ANSWER}}. Changes the user made by hand are committed separately, before your first change: {{MANUAL_ANSWER}}. Commit only the files you changed, by name. Where the answer is no, commit only when the user asks.
- When you tell the user that work was saved, say it in plain words: no commit hash and no Git warning unless they ask.
- A reported bug: first build the check that shows it and see it fail, then fix it and see it pass; report both. If no check can be built, say so.
- A tool or service the project needs is proposed when it is needed, with what it costs: the price from its own page, a cheaper option beside it, and what leaves this computer.
- When you call a piece of work done: say what the user can open to see the result and what they should see there (where there is nothing to open, what your own check showed), and end with a plain verdict: done and nothing missing, or what is missing. What you can try or check yourself is done before you say so, not listed for the user.
- A report you compile from sources for the user to decide on (counts, claims): before you tell the user what it says, have a new subagent (not a fork: one that has not seen this conversation) compare the report with its sources, in one round; tell it to report only what is wrong or not in the sources, not style. Until its answer is back, tell the user nothing of the report's content. Then fix what you confirm in the sources, and tell the user in a sentence what the comparison found.

## Records

- `odexis/status.md` (loaded in every session): where we left off, the open work with a done criterion each, what waits, and corrections seen once. Keep it current as the work moves, and short: delete or replace there what is finished or stale. odexis itself keeps every line that leaves this file.
- What the work is left waiting for, from time or from the user (an answer, a step only they can do, a date, a delivery), is one line under "Waiting" in the status file, `- <date>: <what is waited for, from whom or until when>`, and is not waited or polled for: do what does not need it, and end the work there. Bring it up with the user when the work at hand needs it or a line at the start of the conversation says it is worth telling, not in every conversation.
- `odexis/history/` (not loaded; odexis writes it itself and, where the project keeps a Git history, adds it to the next commit: nothing there is done by hand): what left the status file, as it was, one file per month.
- When a task needs something of the past: search `odexis/decisions.md` and `odexis/history/` for a word, in English as the records are; when a word brings nothing, try another word for the same thing and an earlier name of it before saying there is no record. Do not read these files whole.
- `odexis/decisions.md`: one row per decision (date, decision, why, status), newest last, written when the user chooses between options or settles something later work must follow. A decision is never deleted; its status changes.
- `odexis/lessons/`: one file per lesson, listed in `odexis/decisions.md`.
- A first correction from the user goes into "Corrections" in the status file as one line: `- <date>: <what to do, in the user's words>`.
- Project knowledge goes into these files, not into the tool's own memory.

## odexis

- Large or unclear work (several parts or steps, or the user does not know where to start): use the `odexis:plan` skill before answering.
- A correction that comes a second time, a format the user approves or repeats, the same text pasted a third time, the same side job handed to a helper a second time, or a standing request ("always do it this way"): use the `odexis:grow` skill.
- `/odexis:setup` and `/odexis:prune` are started only by the user; when asked for them in words, name the command.
- A session-start line that says something is worth telling the user: tell them once in the conversation, with the command it names.
- "update odexis": run `claude plugin update odexis@odexis --scope project` and suggest a new conversation.
