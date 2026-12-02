---
name: grow
description: Decides what the project should gain when a need has shown itself (a rule, a form, a skill, an agent or a setting), shows it and writes it after a yes. Use when a correction comes a second time, the user approves or repeats a format, the same text is pasted a third time, the same side job (a large read, a search, a review with fresh eyes) is handed to a helper a second time, or the user makes a standing request such as "always do it this way". Not for a correction seen for the first time.
---

# Growing the project's own rules

A project gains something lasting when the need has shown itself: a correction seen twice, a form repeated or approved, the same text a third time, the same side job given to a helper a second time, or the user's standing request. A correction seen once stays a line in the status file. Which kind it becomes is your decision: the user says what they want, never the kind, and is told the result in one plain line.

1. **Name what recurs** in one sentence. Write down only what could not be worked out from the project itself.
2. **For a recurring error**, try in this order: remove the step that causes it; make the error impossible or visible (a check, a script, a setting); a sentence that asks for care comes last.
3. **Choose what it becomes.**

   | What was seen | What it becomes |
   |---|---|
   | The same correction twice, or a standing request, that holds only for the work kept in one folder (a second kind of job beside the main work, or one part of it) | That folder's own instructions, not a line of `AGENTS.md`: the folder becomes a piece (below) |
   | The same correction twice, or a standing request, for the project as a whole | One line in `AGENTS.md`, under "How we work" |
   | A format of an output approved or repeated | A project skill, not a line: a folder of its own with `SKILL.md`, `template.md` and `examples/` (a line cannot hold the form) |
   | The same text or procedure a third time; a job always started with the same request | A project skill, with a script beside it for a mechanical step |
   | Answers always wanted in the same form | In Claude Code an output style for the project; in another tool one line in `AGENTS.md` |
   | A runnable check exists | A project skill named `verify` |
   | Something must hold without exception | An ask or deny rule in `.claude/settings.json`, or the tool's sandbox |
   | The same side job handed to a helper a second time (a large read or search whose output is not needed afterwards, a review that must not have seen the work) | A project agent |
   | Data is carried by hand from another system | That system's command-line tool first, otherwise a connection, with its cost |

   A job done once needs none of these: do it, with a helper where it keeps a large output out of the conversation or gives a reviewer that has not seen the work, and with none for a small job.

   The project may be opened in another tool tomorrow, so each thing is written once, where every tool finds it:

   - A line of `AGENTS.md` is read by every tool.
   - A skill: the skill itself in `.agents/skills/<name>/`. Claude Code does not read that folder, so `.claude/skills/<name>/SKILL.md` is written beside it with the same `name` and `description` and one line as its body: `Read \`.agents/skills/<name>/SKILL.md\` and follow it; its template and examples are in that folder.` A skill that serves the work of one folder of the map is written inside that folder instead, in the same two places (`<folder>/.agents/skills/<name>/` and `<folder>/.claude/skills/<name>/SKILL.md`, the path in the stub's line starting at the project's folder): a skill at the top costs every conversation its name and description, and one in its folder is listed only when work is done there.
   - An agent: its instructions in `.agents/agents/<name>.md` (`name` and `description` in the header, the instructions as the body; the description says when to use it). Beside it, with the same name and description and the one instruction `Read \`.agents/agents/<name>.md\` and follow it.`: `.claude/agents/<name>.md` (Claude Code and Grok Build) and `.codex/agents/<name>.toml` (Codex: the fields `name`, `description`, `developer_instructions`).
   - An ask or deny rule: `.claude/settings.json`. Claude Code applies every rule of that file; in the other tools odexis applies its rules on files that are not to be read (`Read(...)` under `deny`) and on commands to ask before (`Bash(...)` under `ask`; Grok Build reads those itself), and in Antigravity and Grok Build its block on writing outside the folder (in Codex the tool's own sandbox does that). For anything else that must hold in another tool, give the user the rule in that tool's own form.

   **A piece.** A rule that holds for one folder only does not go into the start file, which every conversation reads. The folder gets instructions of its own, read only when work is done there:

   - `<folder>/AGENTS.md`: first the three sentences `This folder is a piece of the project in the folder above. The project is opened at that folder: its rules, records and protections are loaded from there. If this conversation was started in this folder itself, tell the user so once.`, then one sentence on what the folder is for, what is kept where in it, and under `## How we work` its own rules, starting with what was just seen.
   - `<folder>/CLAUDE.md` with the single line `@AGENTS.md`: Claude Code loads it when a file of the folder is read or written.
   - In the map of the start file, the folder's line ends with `; its own rules are in \`<folder>/AGENTS.md\`: read it before work there`.

   The project stays one project: the status file, the history and the settings are the project's. A later rule of that folder is added to the piece's file; a skill, an agent or a setting that the table calls for is still made, and the piece's file names it. A skill written inside a folder that has no file of its own yet makes it a piece: the skill's line needs that file. A job done once is no piece.

4. **Show it before writing**, in one line: its name, what it prevents or saves, where it goes. If a rule of the user already says the opposite, say so and ask which one holds; never write a second line beside it. Then wait for a yes.

   Written without asking and reported in one line: the records (status, decisions, a new place's line in the map; a piece's line is written with the piece, after the yes) and an improvement to the procedure of an existing project skill. The approved template and examples of a skill are changed only by the user.
5. **Write it after the yes.**
   - A line in `AGENTS.md` says what to do, with the reason in a few words; a prohibition says what to do instead. Before adding it, look for a line there that it replaces or can be joined with, and change that line: the start file is read in every conversation, and nothing takes a line out of it again but pruning, or its move into a piece.
   - Before writing a skill, an agent, a setting or (in Claude Code) an output style, read the current page for it in the documentation of the tool you are running in (its page list: Claude Code `https://code.claude.com/docs/llms.txt`, Antigravity `https://antigravity.google/llms.txt`, Codex `https://learn.chatgpt.com/docs/llms.txt`, Grok Build `https://docs.grok.com/llms.txt`).
   - A piece: write its three things as given above, and take the rule out of the start file if it stood there.
   - A project skill: give it a `name` and a third-person `description` that says what it does and when to use it. Instructions in English; template and examples in the language of the output. The first approved output is the first example; keep three to five at most. The skill's steps add no part to the form (a section, a line, a field) that the approved output does not have. If a skill with that name exists, show it and ask instead of overwriting. Add `- <job>: use the \`<name>\` skill.` to `AGENTS.md`; for a skill inside a folder the line goes into `<folder>/AGENTS.md` instead and ends with the skill's path, `(\`<folder>/.agents/skills/<name>/SKILL.md\`)`, since not every tool lists a skill that lies there. Then try the skill once with the request that led to it.
   - A project agent: its instructions say what it is given, what it returns (the result in short, not the raw output) and what it must not change. Add `- <job>: give it to the \`<name>\` agent.` to `AGENTS.md`.
   - A setting or (in Claude Code) an output style: the file is the user's to edit. Give the exact lines and the file they go into. In Claude Code on Windows, a `Bash` deny rule also turns the PowerShell tool off unless a `PowerShell` rule is added with it; say so.
   - A lesson, meaning why something went wrong and how it is checked now: its own file `odexis/lessons/<date>-<topic>.md` (summary, why, the name of the check) and one line under "Lessons" in `odexis/decisions.md`, in place of a `(none)` line.
6. **Close.** Delete the line from "Corrections" in the status file once it has become a rule. Report in one line what was written and where.
