#!/usr/bin/env python3
"""Rename the mod: python tools/rename.py <newprefix> "<New Display Name>" [--apply]

Rewrites the prefix "axr" (also "AXR", "Axr") in file names and file contents, and the display name
"Arsenal Extended Rework". Without --apply it only lists what would change. The aceax_* names (the names of
ACE3 Arsenal Extended, kept for compatibility) and everything under reference/, local/, .git/, .hemttout/ are
never touched. Run it on a clean work tree and build afterwards; profile variables and CBA settings saved
under the old prefix are not migrated.
"""
import os
import re
import sys

SKIP_DIRS = {".git", ".hemttout", "local", "reference", "releases", "__pycache__"}
TEXT_EXT = {".cpp", ".hpp", ".sqf", ".xml", ".toml", ".md", ".py", ".txt", ".ext", ""}
OLD_NAME = "Arsenal Extended Rework"


def main(argv):
    args = [a for a in argv if a != "--apply"]
    apply = "--apply" in argv
    if len(args) != 2 or not re.fullmatch(r"[a-z][a-z0-9]{1,11}", args[0]):
        print(__doc__)
        return 2
    new, new_name = args
    if new == "aceax":
        print("the prefix aceax belongs to ACE3 Arsenal Extended")
        return 2
    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    # axr as a whole word part: start of an identifier or after a non-letter, followed by _ . / \\ or a capital / end
    pat = re.compile(r"(?<![A-Za-z0-9])(axr|AXR|Axr)(?![a-z0-9])")

    def repl(m):
        t = m.group(1)
        return new.upper() if t.isupper() else (new.capitalize() if t[0].isupper() else new)

    changed, renames = 0, []
    for base, dirs, files in os.walk(repo):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for f in files:
            path = os.path.join(base, f)
            if os.path.abspath(path) == os.path.abspath(__file__):
                continue
            if os.path.splitext(f)[1].lower() in TEXT_EXT or f == "$PBOPREFIX$":
                try:
                    with open(path, encoding="utf-8") as fh:
                        text = fh.read()
                except (UnicodeDecodeError, OSError):
                    continue
                out = pat.sub(repl, text).replace(OLD_NAME, new_name)
                if out != text:
                    changed += 1
                    print("content  " + os.path.relpath(path, repo))
                    if apply:
                        with open(path, "w", encoding="utf-8", newline="\n") as fh:
                            fh.write(out)
            nf = pat.sub(repl, f)
            if nf != f:
                renames.append((path, os.path.join(base, nf)))
    for a, b in renames:
        print("rename   %s -> %s" % (os.path.relpath(a, repo), os.path.basename(b)))
        if apply:
            os.rename(a, b)
    print("%d files changed, %d renamed%s" % (changed, len(renames), "" if apply else "  (dry run, add --apply)"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
