"""Write book/front-and-back-matter/original-contributions/README.md from the section
"Our contributions" at the end of every page of the book.

    python scripts/make_contributions_page.py --write   # rewrite the page
    python scripts/make_contributions_page.py --check   # fail if it is out of date, or a page has no section
    python scripts/make_contributions_page.py pages     # the pages that must have the section

Every page of the reading order (but the contents, the rules of thumb, the generated notes, the
glossary, the references, how to cite, the license and the layout of the repository) ends with

    ## Our contributions

    One sentence: how many things on the page are new, or that nothing is.

    - **New result.** A statement that was not found elsewhere. **proved**. Looked for: the words searched, and what came back.
    - **Known.** The standard name of what the page restates, and where it is from.

before its `## Bibliography` and its navigation line. The kinds are fixed (KINDS below), so that
this script can group them. `book/WRITING.md` says what each kind means.
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BOOK = ROOT / "book"
LIST_NOTES = BOOK / "tools" / "list_notes.py"
PAGE = "front-and-back-matter/original-contributions/README.md"
HEADING = "## Our contributions"

# kind -> (heading on the aggregate page, one line on what it means)
KINDS = {
    "New result": ("New results", "A statement, proved or measured, that a search did not find stated elsewhere."),
    "New model": ("New models", "A model or a construction made for this book."),
    "Negative result": ("Negative results", "A prediction written before a run that failed, or a claim proved false."),
    "New link": ("New links", "Two known things tied together here: a known result read as a case of the squiggly line."),
    "New measurement": ("New measurements", "A known effect measured here, with the number."),
    "New proof in Lean": ("New proofs in Lean", "A known result whose proof is checked by Lean here."),
    "Known": ("Known", "What the page restates, under its standard name."),
}
NOTHING = "Nothing new"
STATUSES = ["proved", "measured", "argued", "failed", "open"]
SKIPPED_PREFIXES = ("rules-of-thumb/", "notes/")
SKIPPED_PAGES = {
    "README.md", PAGE,
    "front-and-back-matter/glossary/README.md", "front-and-back-matter/references/README.md",
    "front-and-back-matter/how-to-cite/README.md", "front-and-back-matter/license/README.md",
    "what-is-not-here/repository-layout/README.md",
}


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8").replace("\r\n", "\n")


def list_pages() -> list[str]:
    """The pages that must have the section, in reading order, as paths from book/."""
    result = subprocess.run([sys.executable, str(LIST_NOTES), "web"], capture_output=True, text=True, check=True)
    pages = [line.strip() for line in result.stdout.splitlines() if line.strip()]
    return [page for page in pages if page not in SKIPPED_PAGES and not page.startswith(SKIPPED_PREFIXES)]


def get_title(text: str) -> str:
    match = re.search(r"^# (?:\d+\. )?(.+)$", text, flags=re.M)
    return match.group(1).strip() if match else "(no title)"


def get_section(text: str) -> str | None:
    """The text of the section "Our contributions", without its heading; None if the page has none."""
    match = re.search(r"^" + re.escape(HEADING) + r"\n(.*?)(?=^## |^Previous:|^Next:|\Z)", text, flags=re.S | re.M)
    return match.group(1).strip() if match else None


def read_items(section: str) -> tuple[list[tuple[str, str]], list[str]]:
    """The items of a section as (kind, text), and what is wrong with it."""
    problems = []
    items = []
    for block in re.split(r"\n(?=- )", "\n" + section):
        block = block.strip()
        if not block.startswith("- "):
            continue
        body = " ".join(line.strip() for line in block[2:].splitlines())
        match = re.match(r"\*\*([^*]+?)\.\*\* (.+)$", body)
        if match is None:
            problems.append(f"an item does not start with a kind in bold: {body[:60]!r}")
            continue
        kind, text = match.group(1), match.group(2).strip()
        if kind not in KINDS:
            problems.append(f"unknown kind {kind!r} (the kinds: {', '.join(KINDS)})")
            continue
        if kind in ("New result", "New model") and "Looked for:" not in text:
            problems.append(f"a {kind!r} item does not say what was looked for: {text[:60]!r}")
        items.append((kind, text))
    if not items and NOTHING.lower() not in section.lower():
        problems.append(f"the section has no item and does not say {NOTHING!r}")
    if section.lower().startswith(NOTHING.lower()) and any(kind != "Known" for kind, _ in items):
        problems.append(f"the section starts with {NOTHING!r} and has an item that is not Known")
    return items, problems


def get_status(text: str) -> str:
    """The first status label in bold in an item, or ''."""
    found = [(text.find(f"**{status}**"), status) for status in STATUSES if f"**{status}**" in text]
    return min(found)[1] if found else ""


def fix_links(text: str, page: str) -> str:
    """Relative links of a page, rewritten to work from the aggregate page."""
    here = (BOOK / page).parent
    target_folder = (BOOK / PAGE).parent

    def replace(match: re.Match) -> str:
        target = match.group(2)
        if re.match(r"[a-z]+:|#", target):
            return match.group(0)
        path, _, anchor = target.partition("#")
        resolved = (here / path).resolve()
        try:
            relative = Path(*([".."] * len(target_folder.relative_to(BOOK).parts))) / resolved.relative_to(BOOK.resolve())
        except ValueError:
            relative = Path(*([".."] * (len(target_folder.relative_to(BOOK).parts) + 1))) / resolved.relative_to(ROOT.resolve())
        return f"{match.group(1)}({relative.as_posix()}{'#' + anchor if anchor else ''})"

    return re.sub(r"(\[[^\]]*\])\(([^)\s]+)\)", replace, text)


def make_page() -> tuple[str, list[str]]:
    problems = []
    rows = []          # (kind, status, order, title, link, text)
    nothing = []       # (title, link)
    pages = list_pages()
    for order, page in enumerate(pages):
        path = BOOK / page
        if not path.exists():
            problems.append(f"{page}: the page is in the reading order and not on disk")
            continue
        text = read_text(path)
        title = get_title(text)
        link = "../../" + page
        section = get_section(text)
        if section is None:
            problems.append(f"{page}: no section {HEADING!r}")
            continue
        items, wrong = read_items(section)
        problems += [f"{page}: {problem}" for problem in wrong]
        new_items = [(kind, item) for kind, item in items if kind != "Known"]
        if not new_items:
            nothing.append((title, link))
        for kind, item in new_items:
            rows.append((kind, get_status(item), order, title, link, fix_links(item, page)))

    lines = [
        "# Our contributions",
        "",
        "> This page is made by `python scripts/make_contributions_page.py --write` from the section",
        "> \"Our contributions\" at the end of every page. Do not edit it by hand.",
        "",
        "Most of this book restates known results in one picture. This page lists what the book adds,",
        "grouped by kind and, inside a kind, by status and then in reading order.",
        "",
        "Read \"new\" with care. A result or a model is called new only when a search did not find it",
        "stated elsewhere. The searches were short, and a search is not a literature review. Each such",
        "item says what was looked for. If you know an earlier source for an item, the item is wrong",
        "and should be changed to \"known\". A source that a page names under \"Known\" without a",
        "citation is **recollected**: it was not read again for this page.",
        "",
        "| Kind | What it means | Items |",
        "|---|---|---|",
    ]
    order_of_status = {status: index for index, status in enumerate(STATUSES)}
    for kind, (heading, meaning) in KINDS.items():
        if kind == "Known":
            continue
        count = sum(1 for row in rows if row[0] == kind)
        lines.append(f"| [{heading}](#{heading.lower().replace(' ', '-')}) | {meaning} | {count} |")
    lines += ["", f"{len(pages)} pages were read. {len(pages) - len(nothing)} have at least one item, and {len(nothing)} have none.", ""]
    if not any(row[0] == "New result" for row in rows):
        lines += ["No page claims a new result: no statement in the book was judged to be both more than a known",
                  "theorem in other words and absent from a search. What the book adds is of the other kinds.", ""]
    for kind, (heading, meaning) in KINDS.items():
        if kind == "Known":
            continue
        of_kind = sorted((row for row in rows if row[0] == kind), key=lambda row: (order_of_status.get(row[1], len(STATUSES)), row[2]))
        lines += [f"## {heading}", "", meaning, ""]
        if not of_kind:
            lines += ["None.", ""]
            continue
        previous_status, previous_page = None, None
        for _, status, order, title, link, text in of_kind:
            if status != previous_status:
                lines += ([""] if previous_status is not None else []) + [f"### {heading}: {status or 'no status given'}", ""]
                previous_status, previous_page = status, None
            if order != previous_page:   # one bullet for a page, its items under it
                lines.append(f"- [{title}]({link})")
                previous_page = order
            lines.append(f"  - {text}")
        lines.append("")
    lines += ["## Pages with nothing new", "", "These pages restate known results or organise the book.", ""]
    lines += [f"- [{title}]({link})" for title, link in nothing]
    lines.append("")
    return "\n".join(lines), problems


def main(arguments: list[str]) -> int:
    if arguments == ["pages"]:
        print("\n".join(list_pages()))
        return 0
    if arguments not in (["--write"], ["--check"]):
        print(__doc__)
        return 2
    text, problems = make_page()
    path = BOOK / PAGE
    if arguments == ["--write"]:
        path.parent.mkdir(parents=True, exist_ok=True)
        old = read_text(path) if path.exists() else ""
        navigation = re.search(r"\n(Previous:.*|Next:.*)\n?\Z", old)   # keep the line make_navigation.py wrote
        path.write_text(text + (navigation.group(0).lstrip("\n") if navigation else ""), encoding="utf-8", newline="\n")
        print(f"wrote book/{PAGE}")
    else:
        old = read_text(path) if path.exists() else ""
        old = re.sub(r"\n(Previous:.*|Next:.*)\n?\Z", "\n", old)
        if old.rstrip("\n") != text.rstrip("\n"):
            problems.append(f"book/{PAGE} is out of date: run python scripts/make_contributions_page.py --write")
    for problem in problems:
        print("problem:", problem)
    print(f"problems: {len(problems)}")
    return 1 if problems and arguments == ["--check"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
