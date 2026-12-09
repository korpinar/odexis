---
name: backup
description: Backs up the whole project folder as one zip. Use only when the user asks for a backup or a spare copy of the project ("take a backup") or asks when it was last backed up; not for a commit, a push or a copy of single files.
---

# Backing up the project

A backup is one zip of the whole project folder (the one that holds `odexis/`), made by a script that checks the zip against the folder before it says done. Run the script, do not read it: in Claude Code `"${CLAUDE_SKILL_DIR}/scripts/backup.py"`, in another tool `scripts/backup.py` in the folder of this file. Python's name differs by computer: take the first of `python3`, `python`, `py` for which `<name> -c ""` ends with code 0, and use that one name for every command below. If none does, say that a backup needs Python and that none was made.

1. **Find the place.** `backup.py last <project folder>` prints the place and the date of the last backup, or `no backup yet`. If the user only asked when the last one was made, answer and stop.
2. **With no place yet, ask once** which folder the backups go to, and say with the question, in plain words:
   - the zip holds every file of the project, the secret files and the whole history included, with no password on it, so the folder should be one only they reach;
   - a folder on another disk, or one that is synced elsewhere, survives the loss of this disk;
   - the folder must be outside the project.

   A place named in the user's message is used without asking, also instead of the kept one.
3. **Make it.** `backup.py make <project folder> <place>` writes the zip, keeps the project's last five there and deletes older ones.
4. **Tell the result** from the script's line and its exit code, in plain words. Code 0: where the zip is, its size, how many files it holds, and any further line the script printed. Any other code: the backup failed, with what the line says; never call a backup made that was not. One exception: a line saying the zip is made but the state file could not be written means the copy exists but its place is not kept: the user names it again next time.
5. **After a first backup** in a project that uses Git, add the line `odexis/backup.txt` to `.gitignore` if it is missing: that file names a folder of this computer.

A backup is opened by hand, like any zip; nothing here puts one back.
