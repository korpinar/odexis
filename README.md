<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.svg">
    <img src="assets/banner-light.svg" width="600" alt="odexis. A new conversation continues where the last one stopped.">
  </picture>
</p>

**With odexis a new conversation continues where the last one stopped, a format you approved stays the same, and with your permission every change is saved, so one you regret can be brought back.** You say what you want, look at the result and decide. The model does the work. You do not have to be a developer, and the project does not have to be code.

odexis is a plugin for Claude Code, Antigravity, Codex and Grok Build. A project set up in one of them works in the others: see [The four tools](#the-four-tools).

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/conversation-dark.svg">
    <img src="assets/conversation-light.svg" width="600" alt="A new conversation with odexis. The question and the reply are written out below.">
  </picture>
</p>

## Before and after

Someone works on a cafe's menu. In one conversation they ask for a description under every dessert and say what comes next: a seasonal drinks section, with the pumpkin latte at 6.50. Later they open a new conversation and ask: "Where did we leave off?"

**Without odexis**, in a copy of the same files where odexis was never set up, the reply begins:

> I don't have memory of an earlier session, so this comes from the repo.

**With odexis**, the whole reply:

> Last session (2026-11-25) every dessert in `menu/desserts.md` got a one-line description.
>
> Open work: add `menu/seasonal-drinks.md` with the pumpkin latte at 6.50. It's done when the file exists and lists the pumpkin latte at 6.50. Nothing has been started on it yet.
>
> There are no corrections on file.

These are the words of real sessions in an example project, not edited. In your project the reply will be about your own work.

## What it keeps steady

- **The thread.** A new conversation continues where the last one stopped: what was talked about, what was done, what is open, what waits for you or for a date, and what you corrected are on record. When work was done and the record was not brought up to date, odexis sends the model back to do it before the reply ends. The record stays short by itself: what leaves it is kept, as it was, in a history beside it, where a search finds it when a task needs the past. You are not told to clean up and have no command to run for it. A large job gets a plan that you approve before anything changes: it starts from what the thing is for, says what the work will need from you while it runs, and names where the work can go on in a new conversation. The plan is kept as a file of its own, and when the job ends the file says how it ended.
- **Safety.** You are asked before work goes where others can see it (sending, publishing), secret files are not read, the file tools cannot write outside the project, and with your permission every change is saved in Git and can be brought back.
- **Form.** A format you approved stays the same, on the first page and on the ninety-ninth.
- **Growth.** The project gains its own rules, skills and agents as the need shows, and what no longer helps is pruned when you start `/odexis:prune`. A second kind of job in the same project gets its rules and its skills in its own folder, read only when work is done there, so the project can gain many kinds of job without every conversation carrying all of them. You only say what you want: which of these the work needs is odexis's thought, and you see one line before anything lasting is written.

The project can be a thesis, a menu, a site, an exam or a workbook. Setup speaks in plain words and asks three short questions.

## Quick start

You need Claude Code 2.1.323 or later, and Git. Git is a free program that runs on your computer; it is not GitHub and needs no account. If it is missing, setup writes nothing and offers to install it.

Give Claude Code the address of this repository and say "install this". With your approval it runs two commands for this project:

```text
claude plugin marketplace add https://github.com/korpinar/odexis --scope project
claude plugin install odexis@odexis --scope project
```

Then type `/odexis:setup`. If the command is not recognized yet, type `/reload-plugins`, or restart Claude Code.

Setup asks its three short questions, then tells you what it understood and what it will add, and writes only after your yes. Its reply names the folder to open from now on: the one you set it up in. After that you can simply say:

- "undo" to bring back the earlier state,
- "where did we leave off" in a new conversation,
- "always do it this way" to make a lasting rule,
- "update odexis" to get the newest odexis,
- "take a backup" to get one zip file of the whole project folder in a place you name once,
- "report this to odexis" when something of odexis did not work.

`/odexis:prune` proposes what can be cleaned up. `/plan`, the tool's own plan mode, is for talking something through before anything changes.

Like every plugin, odexis runs with your own permissions on your computer, and what it does can change when you update it. Read it before you install it: six skills in plain text, the automatic steps in shell script and one Python script that makes the backup.

## What it is

odexis is six skills (`setup`, `plan`, `grow`, `prune`, `report`, `backup`) and a few small automatic steps. Setup writes a first form of a few files (`AGENTS.md`, two lines in `CLAUDE.md`, `odexis/status.md`, `odexis/decisions.md`, `.claude/settings.json`, and lines for secret files in `.gitignore`), with the exact lines shown when you ask for the details, and from then on they are yours. As the work goes on, odexis's steps write the history (`odexis/history/`, what left the record of where things stand), which they also add to the project's next saved state. They touch one more file in one case: if `odexis/status.md` has lost the block of odexis's fields at its top, the step at the start of a conversation puts it back as it last was, once. An approved plan is written by the model into `odexis/plans/`. On Windows, where a file manager shows names that begin with a dot, the steps also set the system's hidden mark on the folders the tools keep for themselves (`.claude` and the like; never on a file), so that the top of the project shows your work; the mark changes nothing in the folders, and it is taken off when its line (`odexis_tool_folders`) at the top of `odexis/status.md` is deleted or its value changed to `shown`, or when `/odexis:setup remove` is run. Updating odexis never touches your project's files.

| Part | Who starts it |
|---|---|
| `/odexis:setup` | You |
| `/odexis:prune` | You |
| Planning a large or unclear job | The model, when the work calls for it |
| Growing a rule, a form, a skill or an agent | The model, when a correction, a format or a side job repeats |
| Preparing a report to odexis's makers | The model, when you ask for it |
| Making a backup of the project as one zip file | The model, when you ask for it |
| One line of facts at the start of a session | The tool |
| The record brought up to date when work was done without it, and shortened when it has grown too long | The tool |
| Every line that leaves the record kept in the history (`odexis/history/`); a rewrite of the record that would drop the lines odexis reads at its top stopped | The tool |
| One fact when a correction, or a job given to a helper, may have come twice | The tool |
| A finished plan closed in its own file when the model left it open | The tool |
| The project's rules on secret files applied to shell commands too | The tool |
| In Antigravity, Codex and Grok Build: the project's rules on asking before sending and on writing outside the project (in Codex the second is the work of Codex's own sandbox; Grok Build reads the first itself) | The tool |

## Stop or remove

Stopping and removing are in your hands. `/odexis:setup remove` shows what would go, and after your yes takes odexis's lines out of the project; your rules, records, settings and Git history stay and work without odexis. Then the plugin itself is removed:

- In the desktop app: on the plugins page (in the sidebar, "Customize" or "Plugins"), open the menu at the end of odexis's row and choose remove, not the entry that only turns it off.
- In the terminal: `/plugin uninstall odexis@odexis`. "Uninstall for everyone" removes it for the project; "Disable for me" leaves it installed.
- In Antigravity: `agy plugin uninstall odexis`. In Codex: `codex plugin remove odexis@odexis`. In Grok Build: `grok plugin uninstall odexis`.

## The four tools

odexis does the same jobs in Claude Code, Antigravity, Codex and Grok Build: the same setup and the same thread. The protections have the same aim and reach as far as each tool lets a step reach; what differs is said below and in [SECURITY.md](SECURITY.md). What the project gains in one of them (a rule, a skill, an agent) is written where all four find it, so the project can be opened in another tool the next day.

| Tool | Install | Then |
|---|---|---|
| Claude Code | [Quick start](#quick-start) | `/odexis:setup` |
| Antigravity | `agy plugin install https://github.com/korpinar/odexis/tree/main/plugin` | `/odexis:setup` |
| Codex | `codex plugin marketplace add korpinar/odexis`, then `codex plugin add odexis@odexis` | `$odexis:setup`; Codex skips odexis's steps until you have reviewed and trusted them: when it is next started it warns that hooks need review, so open `/hooks` and trust them |
| Grok Build | `grok plugin marketplace add korpinar/odexis`, then `grok plugin install odexis --trust` | `/setup`; Grok Build asks once whether to trust the project's folder: say yes |

On Windows the automatic steps need Git Bash, which comes with Git.

Grok Build (the command `grok`) is what Cursor's terminal program became. Since release 1.5.0 odexis is made for Grok Build, and its package for the earlier Cursor program (`cursor-agent`) is gone: a copy installed there stays at 1.4.0. If something there does not work, say "report this to odexis". Three things are different in Grok Build:

- Grok Build passes nothing on to the model from a step at the start of a conversation, so odexis's line of facts reaches the model with the first command, write or helper of the conversation. A conversation that only reads does not get it.
- At every start Grok Build prints one warning for each rule of the project that is written for Claude Code's PowerShell tool (ten lines that begin with "warning: Ask rule `PowerShell(`"). The warnings do no harm. The rules are needed when the project is opened in Claude Code on Windows; in a project that is only ever opened in Grok Build you can delete those lines from `.claude/settings.json`.
- A project set up with an earlier release has a file `.cursor/hooks.json` that nothing reads any more and that Grok Build reports as errors in its hooks list. Run `/setup` once: it shows that it will take odexis's entries out, and does so after your yes.

To update odexis in the other three: in Antigravity run the install command again; Codex updates odexis by itself when its interactive program is started and a new release is out (if a copy stays old, run `codex plugin marketplace upgrade odexis`), and after an update that changes one of odexis's steps Codex skips them again, with the same warning at start, until you review them in `/hooks`; in Grok Build run `grok plugin marketplace update` and then `grok plugin update odexis`. Then start a new conversation. A project set up there with release 1.0.4 or later has this in its page of rules, so you can say "update odexis" and the model takes you through it.

## Good to know

- The rules that ask before sending and that keep secret files unread catch the usual ways, not every possible one.
- odexis keeps earlier states on your computer only. That is not a backup: say "take a backup" for one. The zip file holds the whole project folder as it is, with its history and with files Git ignores, secret files such as `.env` included and not encrypted, so name a place you trust; a place on another disk or in a synced folder also survives the loss of this disk. The last five are kept, a line at the start of a conversation tells you when the last one is more than a week old, and a backup is opened by hand like any zip file. It needs Python on the computer.

## Feedback

Something did not work, or read oddly? Say "report this to odexis" in the conversation where it happened. The model writes the report, takes out names, e-mail addresses, phone numbers, folder paths and keys, shows you the exact text, and after your yes gives you a link that opens the filled form; it sends nothing itself, and nothing is sent until you press the button on that page. Or open an issue yourself at [https://github.com/korpinar/odexis/issues](https://github.com/korpinar/odexis/issues) and say which tool you use, what you asked for, and what happened. See [CONTRIBUTING.md](CONTRIBUTING.md) for changes, [SECURITY.md](SECURITY.md) for a security problem, and [CHANGELOG.md](CHANGELOG.md) for what changed between releases.

## License

[MIT](LICENSE).
