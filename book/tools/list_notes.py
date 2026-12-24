"""The reading order of the book, from its contents, and the page that lists the early access pages.

    python3 book/tools/list_notes.py web                  # the pages of the site, one path per line
    python3 book/tools/list_notes.py pdf [markers-folder] # the files of the PDF, in reading order
    python3 book/tools/list_notes.py placement            # the reading order
    python3 book/tools/list_notes.py placement --tsv      # the same for the build scripts
    python3 book/tools/list_notes.py index                # print book/notes/README.md
    python3 book/tools/list_notes.py index --write        # write book/notes/README.md
    python3 book/tools/list_notes.py index --check        # exit 1 when it is out of date, or when a
                                                          # page is missing from the contents

The contents in book/README.md is the one place that says which pages are in the book and in what
order. The book is a set of parts. Each part is a folder of book/, and each page of a part is a
folder with a README.md in it; the figures, the notebooks and the Lean files of the page sit next to
it. A page with a number in chapters.py is a chapter. Every other page is early access (not yet
edited to the standard of the chapters). The housekeeping pages of book/notes/ (a hand-off and the
release notes) are not pages of the book.

Every page folder must be listed in the contents, once, and every page in the contents must exist:
every command fails and names what is wrong. The theorem index is not in the contents: on the web
it is back matter after the glossary, and it is not in the PDF. The Rules of thumb part is on the
web and not in the PDF. book/notes/README.md, the list of the early access pages, is not in the PDF
and not in the reading order.

Only the standard library is needed.
"""
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from chapters import CHAPTERS, NUMBER_OF  # noqa: E402

BOOK = pathlib.Path(__file__).resolve().parent.parent
NOTES = BOOK / "notes"
INDEX = NOTES / "README.md"
BOOK_README = BOOK / "README.md"

THEOREM_INDEX = "theorem-index.md"   # back matter, web only
BACK_MATTER = ["front-and-back-matter/glossary/README.md", "front-and-back-matter/original-contributions/README.md", "front-and-back-matter/references/README.md", "front-and-back-matter/how-to-cite/README.md", "front-and-back-matter/license/README.md"]
HOUSEKEEPING = re.compile(r"^(handoff-.*|release-notes-v.*|review-.*)\.md$")
# The answer keys to the exercises are kept out of the public repository (.gitignore), so they are
# on the author's disk and not in CI. They are never pages of the book.
PRIVATE_FOLDERS = ("answer-keys",)

INTRO = """\
These are the working notes behind the chapters of the book. They are longer and less edited than the
chapters, and each one gives the predictions and the stop rules of its experiments before the numbers.
They are not held to the standard of the chapters, which is why they are marked early access. The
names of theorems in them are checked against the Lean sources by CI. Each note sits at its place in
the reading order of the book, on the web and in the PDF, after the chapter it follows; this page
lists them in that order."""

HEADER = """\
<!-- This page is written by `python3 book/tools/list_notes.py index --write`. Do not edit it by
hand. `python3 book/tools/list_notes.py index --check` fails when it is out of date. -->
"""


PART_HEADING = re.compile(r"^### Part [IVXLC]+\.\s*(.*)$")
ROW_LINK = re.compile(r"^\|\s*\[[^\]]*\]\(([^)#\s]+/README\.md)\)")


def title_of(path):
    """The first `# ` heading of a Markdown page, outside code blocks."""
    in_code = False
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("```"):
            in_code = not in_code
        elif not in_code and line.startswith("# "):
            return line[2:].strip()
    return path.stem


def contents():
    """[(part title, [page path relative to book/])] from the contents in book/README.md."""
    parts = []
    for line in BOOK_README.read_text(encoding="utf-8").splitlines():
        heading = PART_HEADING.match(line)
        if heading:
            parts.append((heading.group(1).strip(), []))
        elif line.startswith("## "):
            if parts and parts[-1][0] is not None:
                parts.append((None, []))
        elif parts and parts[-1][0] is not None:
            row = ROW_LINK.match(line)
            if row:
                parts[-1][1].append(row.group(1))
    return [(title, pages) for title, pages in parts if title is not None]


def page_folders():
    """Every folder of book/ that holds a page: <part>/<page>/README.md."""
    return sorted(
        path.relative_to(BOOK).as_posix()
        for path in BOOK.glob("*/*/README.md")
        if path.parts[len(BOOK.parts)] not in ("notes", "tools", "html", "pdf", "build", "figures", "proposals")
    )


def listed_pages():
    """The pages of the contents plus the front and back matter, as paths relative to book/."""
    pages = [page for _, group in contents() for page in group]
    return pages


def check_contents():
    """The problems with the contents, as a list of sentences."""
    problems = []
    listed = listed_pages()
    seen = set()
    for page in listed:
        if page in seen:
            problems.append(f"the contents lists {page} twice")
        seen.add(page)
        if not (BOOK / page).exists():
            problems.append(f"the contents lists {page}, which does not exist")
        if any(folder in PRIVATE_FOLDERS for folder in page.split("/")):
            problems.append(f"the contents lists {page}, which is in a private folder and is never a page of the book")
    front = {file for number, file in CHAPTERS if number == 0} | set(BACK_MATTER)
    front.add("front-and-back-matter/preliminaries/README.md")
    for folder in page_folders():
        if folder not in seen and folder not in front:
            problems.append(f"{folder} is a page that the contents does not list")
    titles = {}
    for page in listed:
        if (BOOK / page).exists():
            title = title_of(BOOK / page)
            if title in titles:
                problems.append(f"the pages {titles[title]} and {page} have the same title")
            titles[title] = page
    return problems


def chapter_files():
    """Chapter files, preface included, as (number, file name, title as written)."""
    return [(number, name, title_of(BOOK / name)) for number, name in CHAPTERS]


def reading_order():
    """(path relative to book/, title, is_early_access_page) for every page of the reading order."""
    order = []
    preface = [file for number, file in CHAPTERS if number == 0][0]
    order.append((preface, title_of(BOOK / preface), False))
    preliminaries = "front-and-back-matter/preliminaries/README.md"
    order.append((preliminaries, title_of(BOOK / preliminaries), False))
    for _, pages in contents():
        for page in pages:
            order.append((page, title_of(BOOK / page), page not in NUMBER_OF))
    return order


def back_matter(with_theorem_index):
    pages = [(page, title_of(BOOK / page), False) for page in BACK_MATTER]
    if with_theorem_index:
        pages.insert(1, (f"notes/{THEOREM_INDEX}", title_of(NOTES / THEOREM_INDEX), False))
    return pages


def web_order():
    return reading_order() + back_matter(with_theorem_index=True)


def web_pages():
    return ["README.md"] + [path for path, _, _ in web_order()] + ["notes/README.md"]


def pdf_files(markers):
    """The files of the PDF. A marker file before each early access page makes the filter put the
    line "Early access: ..." under the page's title, which the filter cannot find out by itself."""
    files = []
    count = 0
    for path, _, early in reading_order() + back_matter(with_theorem_index=False):
        if early and markers is not None:
            count += 1
            marker = markers / f"note-{count:03d}.md"
            marker.write_text("<!--early-access-page-->\n", encoding="utf-8", newline="\n")
            files.append(marker.relative_to(BOOK).as_posix())
        files.append(path)
    return files


def index_page():
    lines = [HEADER, "# Early access pages", "", INTRO, ""]
    for title, pages in contents():
        early = [page for page in pages if page not in NUMBER_OF]
        if not early:
            continue
        lines += [f"## {title}", ""]
        for page in early:
            lines.append(f"- [{title_of(BOOK / page)}](../{page})")
        lines.append("")
    lines += ["## Back matter", "", f"- [{title_of(NOTES / THEOREM_INDEX)}]({THEOREM_INDEX})", ""]
    return "\n".join(lines).rstrip("\n") + "\n"


def check_text(path, expected, name):
    current = path.read_text(encoding="utf-8") if path.exists() else ""
    if current.replace("\r\n", "\n") == expected.replace("\r\n", "\n"):
        return True
    print(f"{name} is out of date: run python3 book/tools/list_notes.py index --write")
    return False


def print_lines(lines):
    sys.stdout.write("".join(line + "\n" for line in lines))


def main(arguments):
    command = arguments[0] if arguments else ""
    rest = arguments[1:]
    problems = check_contents()
    if problems:
        for problem in problems:
            print(f"list_notes.py: {problem}", file=sys.stderr)
        return 1
    if command == "web" and not rest:
        print_lines(web_pages())
        return 0
    if command == "pdf" and len(rest) <= 1:
        markers = None
        if rest:
            markers = (BOOK / rest[0]).resolve()
            markers.mkdir(parents=True, exist_ok=True)
        print_lines(pdf_files(markers))
        return 0
    if command == "placement" and rest in ([], ["--tsv"]):
        if rest:
            print_lines(f"{path}\t{title}\t{int(early)}" for path, title, early in web_order())
            return 0
        for path, title, early in web_order():
            print(f"{'    ' if early else ''}{path}   {title}")
        return 0
    if command == "index" and len(rest) <= 1:
        mode = rest[0] if rest else None
        page = index_page()
        if mode is None:
            sys.stdout.write(page)
            return 0
        if mode == "--write":
            INDEX.write_text(page, encoding="utf-8", newline="\n")
            print("wrote book/notes/README.md")
            return 0
        if mode == "--check":
            if check_text(INDEX, page, "book/notes/README.md"):
                print("book/notes/README.md is up to date, and every page is in the contents")
                return 0
            return 1
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
