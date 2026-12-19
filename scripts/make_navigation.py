"""Write the "Previous: ... Next: ..." line at the end of every page of the main reading order.

The order is the one of `book/README.md` (`python book/tools/list_notes.py placement --tsv`, the
pages that are not early access). A page of that order ends with one line, in the form

    Previous: [title](relative/path/README.md) · Next: [title](relative/path/README.md)

with only the half that exists on the first and the last page. The early access pages and the
generated theorem index are not part of the chain and get no line. The site build
(`book/html/site.lua`) replaces this line by one that also walks the early access pages.

    python scripts/make_navigation.py            # list the pages whose line is wrong
    python scripts/make_navigation.py --write    # rewrite them
    python scripts/make_navigation.py --check    # exit 1 when a line is wrong (CI)
"""
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOK = ROOT / "book"
GENERATED = {"notes/theorem-index.md"}


def reading_order():
    out = subprocess.run(
        [sys.executable, str(BOOK / "tools" / "list_notes.py"), "placement", "--tsv"],
        capture_output=True, text=True, check=True, cwd=ROOT,
    ).stdout
    pages = []
    for line in out.splitlines():
        path, title, early = line.split("\t")
        if early == "0" and path not in GENERATED:
            pages.append((path, title))
    return pages


def link(title, target, page):
    relative = os.path.relpath(BOOK / target, (BOOK / page).parent).replace("\\", "/")
    return f"[{title}]({relative})"


def navigation_line(order, index):
    page = order[index][0]
    parts = []
    if index > 0:
        parts.append("Previous: " + link(order[index - 1][1], order[index - 1][0], page))
    if index < len(order) - 1:
        parts.append("Next: " + link(order[index + 1][1], order[index + 1][0], page))
    return " · ".join(parts)


def new_text(text, line):
    nl = "\r\n" if "\r\n" in text else "\n"
    lines = text.rstrip("\r\n").replace("\r\n", "\n").split("\n")
    if lines and lines[-1].startswith(("Previous:", "Next:")):
        lines[-1] = line
    else:
        lines += ["", line]
    return nl.join(lines) + nl


def main(arguments):
    write = "--write" in arguments
    order = reading_order()
    wrong = []
    for index, (page, _) in enumerate(order):
        path = BOOK / page
        text = path.read_text(encoding="utf-8")
        fixed = new_text(text, navigation_line(order, index))
        if fixed != text:
            wrong.append(page)
            if write:
                path.write_text(fixed, encoding="utf-8", newline="")
    for page in wrong:
        print(("wrote " if write else "wrong navigation line: ") + page)
    print(f"{len(order)} pages in the chain, {len(wrong)} {'written' if write else 'wrong'}")
    return 1 if wrong and "--check" in arguments else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
