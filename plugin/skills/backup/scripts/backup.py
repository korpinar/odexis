#!/usr/bin/env python3
"""odexis backup: zips a whole project folder into a folder the user named.

  backup.py make <project folder> <target folder>
  backup.py last <project folder>

Python 3.8 or later, standard library only. Exit codes of `make`: 0 done; 2 wrong use; 3 the
project folder is missing or not a folder; 4 the target is the project folder or inside it; 5 the
target folder cannot be created or written; 6 a file could not be read or the zip could not be
written; 7 the zip does not match the folder. `last` ends with 1 when no backup was made yet.
"""
import datetime
import os
import re
import stat
import sys
import time
import zipfile

KEEP = 5
STATE = os.path.join("odexis", "backup.txt")


class Fail(Exception):
    def __init__(self, code, message):
        Exception.__init__(self, message)
        self.code = code
        self.message = message


def readable_size(n):
    size = float(n)
    for unit in ("B", "KB", "MB", "GB"):
        if size < 1024 or unit == "GB":
            return "%d B" % n if unit == "B" else "%.1f %s" % (size, unit)
        size /= 1024


def is_link(path):
    """True for a link and for a folder junction (read from the entry itself, so no Python version is needed for it)."""
    try:
        st = os.lstat(path)
    except OSError:
        return False
    return stat.S_ISLNK(st.st_mode) or getattr(st, "st_reparse_tag", 0) == 0xA0000003


def inside(path, folder):
    """True when path is folder or lies inside it (real paths, case as the system sees it)."""
    a = os.path.normcase(os.path.realpath(path))
    b = os.path.normcase(os.path.realpath(folder))
    try:
        return os.path.commonpath([a, b]) == b
    except ValueError:  # another drive
        return False


def take_list(project, root):
    """The list of the folder, taken once: files, empty folders (both as (path, name in the zip)); folder links and what is no file are counted, not taken."""
    files, folders, skipped, errors = [], [], 0, []
    for here, dirnames, filenames in os.walk(project, onerror=errors.append):
        rel = os.path.relpath(here, project)
        arc = root if rel == "." else root + "/" + rel.replace(os.sep, "/")
        kept = []
        for d in dirnames:
            if is_link(os.path.join(here, d)):
                skipped += 1
            else:
                kept.append(d)
        dirnames[:] = kept
        for f in filenames:
            if os.path.isfile(os.path.join(here, f)):
                files.append((os.path.join(here, f), arc + "/" + f))
            else:  # a pipe, a socket, a link that leads nowhere: reading one can wait for ever
                skipped += 1
        if not kept and not filenames:
            folders.append((here, arc + "/"))
    if errors:
        raise Fail(6, "a folder could not be read: %s" % errors[0])
    return files, folders, skipped


def prune(target, name, keep):
    """Deletes that project's zips beyond the newest `keep`; returns the error text or ''."""
    pattern = re.compile(re.escape(name) + r"-\d{8}-\d{6}\.zip\Z")
    try:
        zips = sorted(f for f in os.listdir(target) if pattern.match(f))
        for old in (zips[:-keep] if len(zips) > keep else []):
            os.remove(os.path.join(target, old))
    except OSError as e:
        return "the backup is done, but older zips could not be deleted: %s" % e
    return ""


def write_state(project, target):
    folder = os.path.join(project, "odexis")
    now = datetime.datetime.now()
    text = "place=%s\ndate=%s\nepoch=%d\n" % (os.path.abspath(target), now.strftime("%Y-%m-%d %H:%M"), int(time.time()))
    tmp = os.path.join(folder, "backup.txt.tmp")
    try:
        os.makedirs(folder, exist_ok=True)
        with open(tmp, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
        os.replace(tmp, os.path.join(project, STATE))
    except OSError as e:
        try:
            os.remove(tmp)
        except OSError:
            pass
        raise Fail(6, "the zip is made but the state file could not be written: %s" % e)


def make(project, target):
    if not os.path.isdir(project):
        raise Fail(3, "the project folder is missing or not a folder: %s" % project)
    if inside(target, project):
        raise Fail(4, "the target folder is the project folder or inside it: %s" % target)
    try:
        os.makedirs(target, exist_ok=True)
    except OSError as e:
        raise Fail(5, "the target folder cannot be created: %s" % e)
    if not os.path.isdir(target):
        raise Fail(5, "the target is not a folder: %s" % target)
    name = os.path.basename(os.path.realpath(project)) or "project"
    files, folders, skipped = take_list(project, name)
    expected = set(a for _, a in files) | set(a for _, a in folders)

    while True:
        stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
        final = os.path.join(target, "%s-%s.zip" % (name, stamp))
        if not os.path.exists(final):
            break
        time.sleep(0.2)  # the same second as an earlier backup: wait for the next one
    part = final + ".part"

    try:
        try:
            zf = zipfile.ZipFile(part, "w", zipfile.ZIP_DEFLATED, strict_timestamps=False)
        except OSError as e:
            raise Fail(5, "the target folder cannot be written: %s" % e)
        try:
            with zf:
                for path, arc in folders:
                    zf.write(path, arc)
                for path, arc in files:
                    zf.write(path, arc)
        except (OSError, zipfile.BadZipFile, ValueError) as e:
            raise Fail(6, "a file could not be read or the zip could not be written: %s" % e)
        try:
            with zipfile.ZipFile(part) as zf:
                bad = zf.testzip()
                names = set(zf.namelist())
        except (OSError, zipfile.BadZipFile) as e:
            raise Fail(7, "the zip could not be opened again: %s" % e)
        if bad is not None:
            raise Fail(7, "the zip does not pass its own test, first bad file: %s" % bad)
        if names != expected:
            raise Fail(7, "the zip does not match the folder: %d names in the zip, %d in the folder" % (len(names), len(expected)))
        size = os.path.getsize(part)
        os.replace(part, final)
    except BaseException:
        try:
            os.remove(part)
        except OSError:
            pass
        raise

    write_state(project, target)
    warning = prune(target, name, KEEP)
    extra = ", %d links or special files left out" % skipped if skipped else ""
    return "%s (%s, %d files%s)" % (final, readable_size(size), len(files), extra), warning


def last(project):
    try:
        with open(os.path.join(project, STATE), encoding="utf-8") as f:
            fields = dict(l.rstrip("\r\n").split("=", 1) for l in f if "=" in l)
        return "last backup %s, in %s" % (fields["date"], fields["place"])
    except (OSError, KeyError, ValueError):
        return None


def main(argv):
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8")
    if len(argv) == 3 and argv[0] == "make":
        try:
            line, warning = make(argv[1], argv[2])
        except Fail as e:
            print(e.message, file=sys.stderr)
            return e.code
        print(line)
        if warning:
            print(warning, file=sys.stderr)
        return 0
    if len(argv) == 2 and argv[0] == "last":
        text = last(argv[1])
        print(text or "no backup yet")
        return 0 if text else 1
    print("usage: backup.py make <project folder> <target folder> | backup.py last <project folder>", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
