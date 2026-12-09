# Changelog

What changed for someone who uses odexis, newest first: what is new, then what was fixed, then anything you need to do. The numbers and dates are those of the releases on this repository's page.

## 1.7.0 (2026-12-10)

Say "take a backup" and get one zip file of the whole project folder in a place you name once.

### New

- A sixth skill, `backup`: say "take a backup" and the model makes one zip file of the whole project folder in a folder you name the first time (another disk or a synced folder also survives the loss of this disk). The zip holds every file as it is, with the history and the files Git ignores, secret files included and not encrypted. The script checks the zip against the folder before it says done and keeps the last five. It needs Python on the computer; a backup is opened by hand like any zip file. When the last backup is more than a week old, a line at the start of a conversation says so; nothing is said before a first backup.

### What you need to do

- Update odexis as you usually do; the new skill is there from the next conversation. In Codex: this update changes one of odexis's steps, so when Codex warns at start that hooks need review, open `/hooks` and trust odexis's steps again.

## 1.6.2 (2026-12-04)

After you approve a plan you are told its name, and the README says what Codex really does with odexis's steps.

### Fixed

- After you approve a plan, the model tells you the plan's name with its suggestion of a new conversation, so you can go on by that name without opening the records.
- The README's sentence on Codex and trust was wrong: Codex does not ask once. It skips odexis's steps until you have reviewed and trusted them in `/hooks`, and again after an update that changes a step, with a warning at start.
- The README now names the five skills and gives the command that removes the plugin in Antigravity, in Codex and in Grok Build.
- The description in the marketplace file named Claude Code alone; it now names the four tools.

### What you need to do

- In Codex: after an update that changes one of odexis's steps (this one changes none), if Codex warns at start that hooks need review, open `/hooks` and trust odexis's steps again. In the other tools: nothing.

## 1.6.1 (2026-12-04)

odexis asks for fewer extra turns while helpers work in the background.

### Changed

- In Claude Code, while helpers run in the background, odexis no longer sends the model on at the end of each reply to bring `odexis/status.md` up to date: it asks once, when all helpers are back (after six replies at the latest). The note about a second helper comes once, beside that helper's result, and is not repeated at the end of the reply.

### What you need to do

- Nothing. Update odexis as you usually do; the new steps are used from the next conversation.

## 1.6.0 (2026-12-04)

The automatic steps start fewer programs and are faster.

### Changed

- The automatic steps start fewer programs and are faster. Measured on Windows, median of 15 on a quiet machine: at the end of a reply 1.4 s to 0.9 s, before a shell command 0.7 s to 0.3 s, at the start of a conversation 1.9 s to 1.4 s.
- When lines left `odexis/status.md` and the file was committed in the same shell command, odexis no longer sends the model on for a turn of its own to commit the month's history file; the file is added to Git and goes with the project's next commit.

### Fixed

- When several helpers were started in one message, the note about the second helper could come several times; it comes once.
- Sentences of the README and `SECURITY.md` that said more than is true ("the same protections" in the four tools, "what no longer helps is pruned" without saying that you start it, "it is short") now say what is true.

### What you need to do

- Nothing. Update odexis as you usually do; the new steps are used from the next conversation.

## 1.5.1 (2026-12-03)

Setup was tried in Grok Build with Grok Build's own model. Nothing in what odexis does changes.

### New

- The README's part on the four tools now says what was tried in Grok Build: beside the automatic steps against a stand-in model, setup from its first message to its last in one conversation with Grok Build's own model (Grok 4.7, on Windows, in a folder of a user's files that was not yet set up). Release 1.5.0 had said that this was not yet tried.

### What you need to do

- Nothing. Updating is not needed for this release: the skills and the automatic steps are those of 1.5.0.

## 1.5.0 (2026-12-02)

odexis moves from Cursor to Grok Build, the program Cursor's terminal program became.

### New

- odexis works in Grok Build (the command `grok`): the same setup, the same thread across conversations, the same protections. Install it with `grok plugin marketplace add <owner>/<repository>` and `grok plugin install odexis --trust`; setup is `/setup` there. The automatic steps were tried with the real program on Windows and on Linux, against a stand-in model that sent it scripted work; setup from its first message to its last has not yet been tried with Grok Build's own model.
- In Grok Build the project's rules on secret files and on asking before work is sent are read by Grok Build itself. odexis's steps add the rule on secret files for commands the tool does not look into, the block on writing outside the project's folder, and the guard that keeps the top lines of the record of where things stand.

### Changed

- The package for the earlier Cursor program (`cursor-agent`) is gone, and setup no longer writes `.cursor/hooks.json`. A copy of odexis installed in the Cursor program stays at 1.4.0.
- In Grok Build the line of facts for the start of a conversation reaches the model with the first command, write or helper of the conversation, not before the first reply: Grok Build passes nothing on from a step at the start. A conversation that only reads does not get the line.
- On Windows the folder `.grok`, where a project has one, is kept out of sight in the file manager like the other tools' folders, in every tool.

### What you need to do

- Claude Code, Antigravity and Codex: update odexis; nothing else changes there. In Antigravity run the install command again. In Codex nothing new has to be approved.
- If you used odexis in Cursor: install it in Grok Build with the two commands above, and start `/setup` once in each project. It shows that it will take odexis's entries out of `.cursor/hooks.json`, and does so after your yes: Grok Build does not use them and reports them as errors in its hooks list.
- Grok Build prints a warning at every start for each of the project's rules written for Claude Code's PowerShell tool. They do no harm; the README's part on the four tools says when those lines can be deleted.

## 1.4.0 (2026-12-02)

What the first real project run with odexis showed, over five days and nine conversations.

### New

- A plan says what it will need from you. Before you approve it, one place of the plan lists every step only you can do and every approval the work will ask for, or says that it needs nothing from you until the result. You can hand a plan over and know beforehand what is yours.
- A plan is finished by what the model can check itself. A new plan is no longer asked to prove itself by a delivery, a date, an answer of yours or a real message to a customer: it names such a thing as waiting and is finished without it. Before, a plan whose last step only time could bring stayed open, and under the tool's goal command the model kept being sent back to it. A plan approved before this release keeps its items as they were written.
- A large plan says where a new conversation comes: at the end of each stage. By then the record of where things stand holds the next stage's items, so the next conversation goes on from the record alone.
- What waits has its own place. The record of where things stand has a heading "Waiting" for what only you or a date brings: an answer, a step only you can do, a delivery. It is not open work, nothing waits or checks in the background for it, and a new conversation tells you once what waits there, then again only when it changed or after thirty days.

### Fixed

- The plan's first question could fail to reach you. When you had not said what the thing is for, the model wrote what it understood and that question just before a window of choices, where the text is not shown; you saw only the choices, and the plan was built on a guess. Now the first reply is that text and the one question, and the choices come after your answer. Where the tool has no such window, the question is the first of the list.
- A status file that lost the few lines odexis keeps at its top (a rewrite of the whole file could do that in a project set up before 1.2.0) made every new conversation say that setup should be run again, which changed nothing. The first time the lines are found missing they are now put back by themselves at the start of a conversation, from the last copy odexis saw or from the project's Git history; this is the one case in which that step writes into the status file. It is done once for a project: lines that are taken out again afterwards stay out, and where no earlier copy exists nothing is put back and nothing is said.
- Setup run a second time no longer answers as if it were the first time: its reply says that what was missing is now added.
- The README now says that on Windows Cursor's terminal program is started from an ordinary terminal, not from inside Git Bash: started there, every automatic step failed and Cursor then blocked the model's commands and edits.

### What you need to do

- Update odexis. A project set up before this release needs nothing: its next plan is made the new way. To get the heading "Waiting" there, start `/odexis:prune` once: it proposes the heading and moves the lines that wait under it.
- In Antigravity run the install command again (the README's table of the four tools has it). In Cursor and Codex nothing new has to be approved: no step was added.
- Cursor: a new conversation opened inside the running program (`/clear`) does not start odexis's step for the start of a conversation, so what waits is told, and lost lines are put back, when the program is next started. Cursor's terminal program is becoming Grok Build; odexis was not tried there yet (the README's part on the four tools says what that means).

## 1.3.1 (2026-11-30)

### Fixed

- On macOS, with the Bash that comes with the system (an old one), the step at the end of a reply read the part that looks after an open plan wrongly. In a project that has the folder for plans it sent the model a broken note once in a conversation. It now reads the same in the old and the new Bash. Nothing else changed.

### What you need to do

- Update odexis. A project needs nothing.

## 1.3.0 (2026-11-30)

### New

- Every plan is kept as a file. When you approve a plan for a large job, it is written to a file of its own (`odexis/plans/`, named by its date and a short name), as you approved it. The record of where things stand, which every conversation reads, holds only the plan's name and what is still open. When the job ends, the file gets its closing: what the result was and what changed on the way. You can open a plan months later and see what was agreed and how it ended.
- A plan starts with what the thing is for. If you have not said why you want something, that is the first question, asked openly, before the choices. The answer settles many small things you would not think to mention.
- A project can gain many kinds of job and stay light. A way of working that belongs to one folder's job (a form for its outputs, a check) is now kept in that folder and comes into a conversation only when work is done there. Before, every such skill cost every conversation a little, whatever it was about.
- After setup you are told which folder to open from now on: the one odexis was set up in.
- On Windows the top of the project shows your work. The folders the tools keep for themselves (`.claude`, `.agents`, `.cursor`, `.codex`) are kept out of sight in the file manager. Nothing in them changes and the tools read them as before; on macOS and Linux a file manager already hides such names. Setup tells you this before it writes.

### Fixed

- The reminders that `/odexis:prune` was last run more than three months ago, or that the model is another one than at the last pruning, came in every new conversation until you pruned. Each now comes once and then again only after thirty days (the one about the model also when the model is yet another one).
- When the table of decisions is split by year at pruning, the earlier years now have a named place (`odexis/decisions/`), and the page of rules says to search there too. Before, the place was left to the moment.

### What you need to do

- A project set up before this release: nothing. It works as before. Its first plan made after the update gets a file. A skill that already lies at the top stays valid; the next time you run `/odexis:prune`, moving it into its job's folder is proposed, and so is keeping the tools' folders out of sight on Windows (running setup again offers that too).
- Antigravity: run the install command again (the README's table of the four tools has it). In Cursor and Codex nothing new has to be approved: no step was added.

## 1.2.0 (2026-11-30)

### New

- The record of where things stand stays short by itself. Before, it could grow for weeks until odexis told you to run the clean-up command. Now, when it has grown too long, the model shortens it at the end of a reply to what the next conversation needs. You get no message about it and have nothing to run.
- Nothing that leaves the record is lost. Every line taken out of it is kept, word for word, in a history beside it (`odexis/history/`, one file a month). odexis does this itself, so it does not depend on the model remembering. When a task needs something of the past ("why did we decide that?", "what was the first price?"), the model searches the history for a word instead of reading it.
- A second kind of job in the same project gets its own place. When the project gains a rule that holds only for the work kept in one folder, the rule goes into that folder and is read only when work is done there, so the page of rules that every conversation reads does not grow with every job. You see one line before it is written.
- A reply that calls work done ends with a plain verdict: done and nothing missing, or what is missing. What the model can try or check itself it does before saying so, instead of listing it for you.

### Fixed

- When the model rewrote the record of where things stand, it could drop the few lines at its top that odexis reads, and the next conversation then said the project was only half set up. Such a rewrite is now stopped and done again with those lines, and if they are lost all the same, the model puts them back at the end of the reply.
- You are no longer told at the start of a conversation that the project's notes have grown too long: they are kept short instead. The reminder that `/odexis:prune` was last run more than three months ago stays.

### What you need to do

- A project set up before this release: nothing. Its record is shortened in the first conversation after the update, and what leaves it is kept in the history. Its page of rules keeps the lines it has; the new ones (the plain verdict, the history, how to look back) are proposed the next time you run `/odexis:prune`.
- A project that you open in Cursor: run setup once more. It adds two entries to the small file through which Cursor runs odexis's steps; nothing that exists is changed.
- Antigravity: run the install command again. Codex asks once more whether to trust odexis's steps, because one step is new: say yes.
- Open a project at the folder odexis was set up in. If you open a folder inside it by itself, Claude Code does not load odexis there: the project's rules are still read, but odexis's steps and protections are off.

## 1.1.0 (2026-11-29)

### New

- One odexis in four tools. In Antigravity, Codex and Cursor odexis now does what it does in Claude Code: the same setup, the same thread, the same protections. The files for passwords and keys are not read, you are asked before work is sent where others can see it, and writing outside the project's folder is refused, in each of them (in Codex by Codex's own sandbox).
- The thread no longer rests on the model remembering. When files of the project changed in a conversation and the record of where things stand did not, odexis sends the model back once, before the reply ends, to bring it up to date: what was done, what is open, and a step that waits for you.
- What you talked about before setting odexis up is carried into the record by setup, so the next conversation knows it.
- What the project gains in one tool works in the others. A rule, a skill or an agent is written once, where all four tools find it.
- You only say what you want. Which of these the work needs (a rule, a skill, an agent) is odexis's thought. When the same side job is handed to a helper a second time, odexis proposes a project agent for it in one line; nothing lasting is written before your yes, and nothing is opened for a small job.
- Every question of a plan comes with the model's recommendation. The fixed "I don't know, you decide" option is gone: when you do not know, the recommendation is applied and named.

### What you need to do

- Codex: after the update Codex asks once, when it is next started, whether to trust odexis's steps. Say yes ("Trust all and continue").
- A project set up before this release that you want to open in Cursor: run setup once more. It adds the small file through which Cursor runs odexis's steps and any of odexis's lines that are missing; nothing that exists is changed.
- Antigravity: run the install command again.

## 1.0.7 (2026-11-25)

### New

- "Report this to odexis": say it when something of odexis did not work. The model writes the report from the conversation, takes out names, e-mail addresses, phone numbers, folder paths and keys, shows you the exact text, and after your yes gives a link that opens the filled report form. It sends nothing itself.
- A plan shows apart the larger choices the model made itself, one line each with its reason, so that they are not taken for something you decided.
- Codex updates odexis by itself when its interactive program is started and a new release is out. The README and the page of rules of a project set up there now say so; before, they gave a command to type.

### Fixed

- In Claude Code on Windows without Git Bash, odexis's three automatic steps no longer end in an error. There the tool runs a step in PowerShell, where it failed each time, and by the tool's own rule for such a computer a step that fails before a command can block that command. The steps now stay off there and the tool works as it does without them.
- In Antigravity on Windows the launcher of the steps takes `where` and `git` from the system's path only, never from the folder it is started in, and looks into a per-user folder only when Windows names one.

## 1.0.6 (2026-11-25)

### New

- This repository's page shows odexis at work: a picture and a before/after example, in the words of real sessions.

### Fixed

- In Claude Code a reply at the start of a conversation no longer ends with a needless note about pruning. Session start named the model at the last prune and left the comparison to the model, which passed it on in many replies although nothing had changed. The model at the last prune is now named only where the tool gives this session's model; a prune older than three months is still said.

## 1.0.5 (2026-11-24)

### New

- In Antigravity, Codex and Cursor, a rule, skill or helper the project gains ("always do it this way") is written where that tool reads it. Before, it went into Claude Code's folders, where the other tool might never read it.
- A yes to short answers at setup has an effect in those three tools too: it becomes a line in the page of rules. Before, it had none there.
- Pruning looks in each tool's folders and proposes a copy for what lies where your tool does not read it.

### Fixed

- Removal names each tool's own way of taking the plugin out, and says when the project still turns odexis on for Claude Code.

### What you need to do

- If your project gained a rule or skill in Antigravity, Codex or Cursor before this release, it went into Claude Code's folders. Start pruning once: it proposes the copy.

## 1.0.4 (2026-11-24)

### New

- "update odexis" works in Codex, Antigravity and Cursor: a project set up there gets that tool's own way of updating in its page of rules. Before, it got Claude Code's command.

### Fixed

- Pruning and removal in Antigravity, Codex or Cursor no longer suggest commands that only Claude Code has, such as `/doctor`.
- Setup's closing reply is short and ends with the card of what you can say from now on. With a small model the card was sometimes cut short or missing, behind a long account of the files written.

### What you need to do

- A project set up in one of those tools before this release keeps Claude Code's update command in its page of rules. The README's section on other tools has each tool's way.

## 1.0.3 (2026-11-23)

### Fixed

- Setup's closing card no longer keeps some of its phrases in English in a conversation in another language. This showed in Cursor.
- Setup's message has a line of its own for the list that keeps the usual files for passwords and keys out of what is saved, and no longer names such a file.

## 1.0.2 (2026-11-23)

### New

- In Antigravity the automatic steps, taken out in 1.0.1, are back and work on Windows in any terminal. They find the Git Bash that comes with Git themselves, and where they cannot they stay off without disturbing the tool.
- In Antigravity odexis's commands are listed by their short names.
- Setup and planning use the tool's own question window in the other tools too, where there is one.

### Fixed

- Setup's closing card is in your language throughout and names the commands the way your tool starts them.

### What you need to do

- In Antigravity the install address now ends in `/tree/main/plugin`. If you installed odexis there before, uninstall it and install it from that address.

## 1.0.1 (2026-11-23)

### Fixed

- In Antigravity on Windows the automatic steps could stop the tool's own work. They are no longer installed there; Antigravity gets the skills, as Codex and Cursor do.

## 1.0.0 (2026-11-23)

### New

- The project's rules on files that are not to be read hold for shell commands too.
- A report compiled from sources for you to decide on is checked against its sources before you are told what it says.
- odexis also runs in Antigravity, Codex and Cursor.
- A change log, pages on contributing and on security, and templates for issues and pull requests.

### Changed

- Setup asks its questions first and shows what it will add after, in plain words.
- Removal is told in plain words, with the desktop app's way beside the typed command.
- Saved and finished work is told in plain words, with what you can open to see the result.
- In a tool other than Claude Code, setup names that tool's own approvals in place of the protections that only Claude Code enforces.

## Before 1.0.0

- First version: four skills (setup, plan, grow, prune) and two automatic steps.
