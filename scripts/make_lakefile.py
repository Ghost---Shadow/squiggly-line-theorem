"""Keep the list of part folders in book/lakefile.lean in step with the folders that hold a .lean file.

    python scripts/make_lakefile.py           # print the list the lakefile should have
    python scripts/make_lakefile.py --check   # exit 1 when book/lakefile.lean has another list
    python scripts/make_lakefile.py --write   # rewrite the list in book/lakefile.lean

A Lake glob cannot hold a hyphen in a TOML file, so the project is a lakefile.lean and each part
folder is a `.submodules` glob in guillemets.
"""

import argparse
import re
import sys
from pathlib import Path

BOOK = Path(__file__).resolve().parent.parent / "book"
LAKEFILE = BOOK / "lakefile.lean"
GLOBS = re.compile(r"globs := #\[(.*?)\]", re.DOTALL)


def part_folders() -> list[str]:
    return sorted({
        path.relative_to(BOOK).parts[0] for path in BOOK.rglob("*.lean")
        if ".lake" not in path.parts and path.relative_to(BOOK).parts[0] != "tools" and len(path.relative_to(BOOK).parts) > 1
    })


def wanted_globs() -> str:
    entries = [".one `SquigglyLine"] + [f".submodules `«{name}»" for name in part_folders()]
    return "\n    " + ",\n    ".join(entries) + "\n  "


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    text = LAKEFILE.read_text(encoding="utf-8")
    new = GLOBS.sub(lambda match: "globs := #[" + wanted_globs() + "]", text, count=1)
    if args.write:
        LAKEFILE.write_text(new, encoding="utf-8", newline="\n")
        print("wrote", LAKEFILE)
    elif args.check:
        if new != text:
            print("book/lakefile.lean lists other part folders: run python scripts/make_lakefile.py --write")
            return 1
        print("book/lakefile.lean lists every part folder")
    else:
        print(wanted_globs())
    return 0


if __name__ == "__main__":
    sys.exit(main())
