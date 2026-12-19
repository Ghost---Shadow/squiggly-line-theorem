"""List the pages of the reading order that have no "Why it matters / Where it fits" box.

    python scripts/check_big_picture.py            # list the pages without the box; exit 0
    python scripts/check_big_picture.py --strict   # exit 1 when a page has no box

Every page of the reading order (`book/README.md`) should open, after the `**You need:**` line, with

    > **Why it matters.** ...
    >
    > **Where it fits.** ...

`book/WRITING.md` says what the two lines hold. The box is being added part by part (19 Dec 2026, Part I
first), so the default exit status is 0 and CI does not run this yet; `--strict` is for the day every page
has one. Only the standard library is needed.
"""

import argparse
import re
import subprocess
import sys
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parent.parent
BOX = re.compile(r"^> \*\*Why it matters\.\*\*.*\n>\n> \*\*Where it fits\.\*\*", re.MULTILINE)
EXEMPT_PREFIXES = ("front-and-back-matter/",)   # the preface, the license and so on are not chapters


def get_pages() -> list[str]:
    result = subprocess.run([sys.executable, str(REPOSITORY / "book" / "tools" / "list_notes.py"), "placement", "--tsv"],
                            capture_output=True, text=True, check=True)
    pages = []
    for line in result.stdout.splitlines():
        fields = line.split("\t")
        path = next((field for field in fields if field.endswith("README.md")), None)
        if path and not path.startswith(EXEMPT_PREFIXES) and "notes/" not in path and path not in pages:
            pages.append(path)
    return pages


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--strict", action="store_true", help="exit 1 when a page has no box")
    arguments = parser.parse_args()
    pages = get_pages()
    missing = [page for page in pages if not BOX.search((REPOSITORY / "book" / page).read_text(encoding="utf-8").replace("\r\n", "\n"))]
    for page in missing:
        print(page)
    print(f"{len(pages) - len(missing)} of {len(pages)} pages have the box, {len(missing)} do not")
    return 1 if (missing and arguments.strict) else 0


if __name__ == "__main__":
    sys.exit(main())
