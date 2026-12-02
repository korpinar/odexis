---
name: prune
description: Proposes in one list, with reasons, what the project no longer needs (rules, skills, lessons, files, records grown too large) and removes it after one yes. Started only by the user.
disable-model-invocation: true
---

# Pruning

Rules must not pile up. Nothing is removed before the user's yes, and a decision is never deleted. Write every message to the user in the conversation language (the "Language" line of the start file), also when their message is only this command.

1. **Look.** In Claude Code, if you can start its own audits (`/doctor`, `/doctor prompt-audit`, `/skill-doctor`), use them; if not, name them for the user to run. In every tool, read the files yourself: `AGENTS.md`, the `AGENTS.md` of each folder that the map names as having rules of its own, `odexis/` (but not `odexis/history/` and `odexis/plans/`, which are only searched and never pruned), and the project's own skills, agents, rule files, automatic steps and ask and deny rules in each of the folders `.claude/`, `.agents/`, `.codex/` and `.cursor/` that exists, at the top and inside each folder of the map.
2. **Collect the candidates**, each with its reason:
   - a line in `AGENTS.md` that points to something that no longer exists, repeats what the project itself shows, was written for a weakness of an earlier model, or is no longer followed by the work;
   - a project skill whose job is gone. After a model change: a skill written to make up for a model's weakness is a candidate; a skill that carries a preference or a form stays;
   - a lesson or a file that is out of date;
   - an automatic step that only holds a preference, or a check that stops the work without need;
   - a project skill, rule file or agent that lies only where one tool reads it (such as Claude Code's `.claude/skills/` alone, Cursor's `.cursor/rules/` or Antigravity's `.agents/rules/`): propose it in the place every tool finds (step 3 of the `grow` skill beside this one names it); the original stays;
   - a project skill at the top that serves the work of one folder of the map: propose its move into that folder, with its line (steps 3 and 5 of the `grow` skill name the place and the line; a folder without a file of its own becomes a piece with it); every skill at the top costs each conversation its name and description;
   - a line in "Corrections" that never came back;
   - a status file without the heading "Waiting" (a project set up before it existed): propose the heading after "Open work", with the lines of "Open work" that only time or the user brings moved under it as they are, and in the start file the line on the status file replaced by the template's two (that line, and the one on what waits);
   - a record grown too large: once `odexis/decisions.md` passes about 200 rows, propose moving the rows of each earlier year, as they are, to `odexis/decisions/<year>.md`, and naming `odexis/decisions/` in the two lines of the start file's "Records" that say where a decision is kept and searched;
   - on Windows, a header of `odexis/status.md` without `odexis_tool_folders`: propose the line `odexis_tool_folders: hidden` there, in plain words (the tools' own folders stay out of sight in the file manager; odexis sets the system's hidden mark on them at the start of a conversation, never on a file); after a no, write `odexis_tool_folders: shown` there instead, so that it is not proposed again.

   Compare the start file's lines with setup's current lines, the template `agents.template.md` of the setup skill (in Claude Code `${CLAUDE_PLUGIN_ROOT}/skills/setup/templates/agents.template.md`, in another tool `../setup/templates/agents.template.md` from the folder of this file), and propose the differences worth taking; never overwrite the project's lines (the one line the entry on "Waiting" replaces after the yes is the exception). In a tool other than Claude Code, a line that setup's own text (the `SKILL.md` in the folder that holds `templates/`) gives for this tool counts in place of the template's.
3. **Show one list**: what, why, and what will happen to it (delete, shorten, split, change status). Leave no choice open inside the list: decide each entry yourself, so that one yes settles the whole list. A line that tells to use something that is not there and that no work will create, such as a script that does not exist, is not kept as it is: it is deleted, or reworded to what exists. A place that later work fills, such as a folder of the map or `odexis/lessons/`, is not such a line. The tool's own memory is not touched; say that old instructions may also remain there. Only when the tool is Claude Code, add that `/memory` shows them; in another tool name no command for it.
4. **If the project does not commit at the end of each piece of work**, ask for one Git commit before deleting. If the user declines, say that what is deleted cannot be brought back.
5. **After the yes**, apply the whole list. A decision's row stays and its status changes. What must leave a file of settings, rules or automatic steps (an ask or deny rule, an automatic step) is prepared for the user to remove: the exact lines and the file.
6. **Close.** Read `odexis/status.md`. Its header is the block between the two `---` lines at the very top; an import does not show it. There, replace the value of `odexis_pruned` with today's date and the value of `odexis_model` with your exact model ID as the tool gives it (the full ID, not a display name). Add no second copy of a field. Commit if the project's commit answer is yes. Report in one line what was removed.
