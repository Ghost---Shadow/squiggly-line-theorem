"""The rules of thumb, turned round: from each page of the book to the rules collected from it.

    python scripts/rules_of_thumb.py index             # print book/rules-of-thumb/inverted-index/README.md
    python scripts/rules_of_thumb.py index --write     # write it
    python scripts/rules_of_thumb.py index --check     # exit 1 when it is out of date or a page is missed
    python scripts/rules_of_thumb.py stale             # the pages changed since their rules were collected
    python scripts/rules_of_thumb.py mark-read PAGE... # say that these pages were read again (paths from book/)
    python scripts/rules_of_thumb.py mark-read --all   # the same for every page (only after reading them all)

What is written by hand, and what is made from it:

- `book/rules-of-thumb/the-checklist/README.md` and the pages of the other kinds of model next to it
  (`attention-and-transformers/`, `convolutional-networks/` and so on: every folder of the part that is
  not `formulas`, `inverted-index` or `widget`) are written by hand. They are the checklist, sharded by
  the kind of model. A rule is a line `- [ ] **O1. The rule.**` followed by indented lines, and the
  links to pages of the book in those lines say where the rule comes from.
- `book/rules-of-thumb/pages-read.tsv` is the record of the reading: one row for each page of the
  book, with a fingerprint of the page's text when its rules were collected, and, for a page that
  no rule comes from, the reason. `mark-read` writes the fingerprints; the reasons are written by
  hand.
- `book/rules-of-thumb/inverted-index/README.md` is made by this script from the two. Do not edit it.

The check fails when
- the index is not what `index --write` would write (the checklist changed, or a page did);
- a page of the book changed after its rules were collected: its hash is no longer the one in
  `pages-read.tsv` (the hash is of the text without the navigation line, the Bibliography and the
  citation keys). The rules that come from it may need to change. Run `index --write` first: the
  index then lists the page with the old and the new hash. Then read the page again, change the
  rules, run `mark-read PAGE` and `index --write` again, and commit all three. CI fails until then;
- a page of the book has no row in `pages-read.tsv` (a new page: read it first);
- a page has no rule and no reason;
- a rule has no link to a page of the book, or links to a file that is not one;
- two rules have the same label.

The pages of the book are the ones `book/tools/list_notes.py web` lists. Only the standard library
is needed.
"""

import hashlib
import re
import subprocess
import sys
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parent.parent
BOOK = REPOSITORY / "book"
FOLDER = BOOK / "rules-of-thumb"
CHECKLIST = FOLDER / "the-checklist" / "README.md"
NOT_RULE_PAGES = ("formulas", "inverted-index", "widget")
PAGES_READ = FOLDER / "pages-read.tsv"
INDEX = FOLDER / "inverted-index" / "README.md"
LIST_NOTES = BOOK / "tools" / "list_notes.py"

NOT_TRACKED = "-"   # the fingerprint of a page a script writes: it changes too often to follow
RULE_LINE = re.compile(r"^- \[ \] \*\*([A-Z]+[0-9]+)\. (.+?)\*\*")
PAGE_LINK = re.compile(r"\]\((\.\./[^)#\s]+\.md)(?:#[^)]*)?\)")
HEADING = re.compile(r"^## (.+)$")


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8").replace("\r\n", "\n")


def list_book_pages() -> list[str]:
    """The pages of the book in reading order, as paths from book/."""
    result = subprocess.run([sys.executable, str(LIST_NOTES), "web"], capture_output=True, text=True, check=True)
    pages = [line.strip() for line in result.stdout.splitlines() if line.strip()]
    return [page for page in pages if not page.startswith("rules-of-thumb/")]   # the part about the rules is not one of the pages they come from


def get_rule_text(text: str) -> str:
    """The text of a page that its rules can come from: without the parts a script or a citation changes.

    Left out: the `Previous: ... Next: ...` line (made by make_navigation.py), the number in front of the title (`# 6. Title`), the counts between `reuse:begin` and
    `reuse:end` (made by sync_reuse_claims.py), the `## Bibliography`
    section, the `## Our contributions` section, the citation keys `[@key]` (made from references.bib) and the targets of links and the file paths in code spans, which
    change when a page moves. A change to these cannot change a rule; the words of a link still count."""
    text = re.sub(r"^## Bibliography\n.*?(?=^## |^Previous:|^Next:|\Z)", "", text, flags=re.S | re.M)
    text = re.sub(r"^## Our contributions\n.*?(?=^## |^Previous:|^Next:|\Z)", "", text, flags=re.S | re.M)   # says what is new, not what to do (made into a page by make_contributions_page.py)
    text = re.sub(r"^(Previous|Next):.*$", "", text, flags=re.M)
    text = re.sub(r"\A# \d+\. ", "# ", text)   # the number of a title is the place in the reading order, not the text
    text = re.sub(r"<!-- reuse:begin \w+ -->.*?<!-- reuse:end -->", "", text, flags=re.S)
    text = re.sub(r" ?\[@[^\]]*\]", "", text)
    text = re.sub(r"\]\([^)]*\)", "]()", text)
    text = re.sub(r"`[^`\n]*/[^`\n]*`", "``", text)
    text = re.sub(r"(?<=[\s(])(?:\.\./)+[\w./#-]+", "", text)
    return re.sub(r"\n{3,}", "\n\n", text).strip() + "\n"


def get_fingerprint_of_text(text: str) -> str:
    """Twelve hex digits of the rule text of a page, with line endings made the same on every system."""
    return hashlib.sha256(get_rule_text(text.replace("\r\n", "\n")).encode("utf-8")).hexdigest()[:12]


def get_fingerprint(page: str) -> str:
    return get_fingerprint_of_text(read_text(BOOK / page))


def get_title(page: str) -> str:
    for line in read_text(BOOK / page).split("\n"):
        if line.startswith("# "):
            return line[2:].strip()
    return page


def rule_pages() -> list[Path]:
    """The pages that hold rules: the general checklist first, then one page for each kind of model."""
    others = sorted(path for path in FOLDER.glob("*/README.md")
                    if path.parent.name not in NOT_RULE_PAGES and path != CHECKLIST)
    return [CHECKLIST] + others


def read_rules() -> tuple[list[dict], list[str]]:
    """The rules of the checklist pages, each with its section, its page and the pages it links to."""
    rules, problems = [], []
    for page_path in rule_pages():
        read_rules_of_page(page_path, rules)
    return finish_rules(rules, problems)


def read_rules_of_page(page_path: Path, rules: list[dict]) -> None:
    section, rule = "", None
    for line in read_text(page_path).split("\n"):
        heading = HEADING.match(line)
        if heading:
            section, rule = heading.group(1), None
            continue
        start = RULE_LINE.match(line)
        if start:
            rule = {"label": start.group(1), "title": start.group(2).rstrip("."), "section": section, "pages": [],
                    "source": page_path}
            rules.append(rule)
        elif rule is not None and line and not line.startswith(" "):
            rule = None
        if rule is not None:
            for link in PAGE_LINK.findall(line):
                page = (page_path.parent / link).resolve().relative_to(BOOK.resolve()).as_posix()
                if page not in rule["pages"] and not page.startswith("rules-of-thumb/"):
                    rule["pages"].append(page)


def finish_rules(rules: list[dict], problems: list[str]) -> tuple[list[dict], list[str]]:
    labels = [rule["label"] for rule in rules]
    for label in sorted(set(labels)):
        if labels.count(label) > 1:
            problems.append(f"the label {label} is used by {labels.count(label)} rules")
    for rule in rules:
        if not rule["pages"]:
            problems.append(f"rule {rule['label']} links to no page of the book")
    return rules, problems


def read_pages_read() -> dict[str, dict]:
    rows = {}
    if not PAGES_READ.exists():
        return rows
    for line in read_text(PAGES_READ).split("\n"):
        if not line.strip() or line.startswith("#"):
            continue
        cells = line.split("\t") + ["", ""]
        rows[cells[0]] = {"fingerprint": cells[1], "reason": cells[2].strip()}
    return rows


def write_pages_read(rows: dict[str, dict], order: list[str]) -> None:
    lines = ["# page (from book/)\tfingerprint when its rules were collected\twhy no rule comes from it (if none does)"]
    for page in order:
        if page in rows:
            lines.append(f"{page}\t{rows[page]['fingerprint']}\t{rows[page]['reason']}")
    PAGES_READ.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")


def make_index() -> tuple[str, list[str]]:
    """The text of the index page, and the problems that make the check fail."""
    pages = list_book_pages()
    rules, problems = read_rules()
    rows = read_pages_read()

    rules_of_page: dict[str, list[dict]] = {page: [] for page in pages}
    for rule in rules:
        for page in rule["pages"]:
            if page in rules_of_page:
                rules_of_page[page].append(rule)
            else:
                problems.append(f"rule {rule['label']} links to {page}, which is not a page of the book")

    changed = []
    for page in pages:
        if page not in rows:
            problems.append(f"{page} has no row in {PAGES_READ.name}: a new page. Read it, add its rules or a reason, "
                            f"then run mark-read")
            continue
        if not rules_of_page[page] and not rows[page]["reason"]:
            problems.append(f"{page} has no rule and no reason in {PAGES_READ.name}")
        if rows[page]["fingerprint"] != NOT_TRACKED and rows[page]["fingerprint"] != get_fingerprint(page):
            changed.append(page)
    if changed:
        problems.append(
            f"{len(changed)} page(s) changed since their rules were collected ({', '.join(changed[:3])}"
            f"{', ...' if len(changed) > 3 else ''}). Update the inverted index first "
            f"(python scripts/rules_of_thumb.py index --write), which lists them with their old and new hash. "
            f"Then read each page again, change the rules of thumb it feeds, run "
            f"python scripts/rules_of_thumb.py mark-read PAGE, and run index --write again")
    for page in rows:
        if page not in rules_of_page:
            problems.append(f"{PAGES_READ.name} has a row for {page}, which is not a page of the book")

    def link(page: str) -> str:
        return f"[{get_title(page)}](../../{page})"

    def hash_cell(page: str) -> str:
        """The fingerprint when the rules were collected; for a page that changed, also the one now."""
        recorded = rows.get(page, {}).get("fingerprint", "")
        if recorded == NOT_TRACKED:
            return "not followed"
        if page in changed:
            return f"`{recorded or 'none'}` now `{get_fingerprint(page)}`"
        return f"`{recorded}`"

    with_rules = [page for page in pages if rules_of_page[page]]
    without = [page for page in pages if not rules_of_page[page]]
    lines = [
        "<!-- This page is written by `python scripts/rules_of_thumb.py index --write`. Do not edit it by hand.",
        "`python scripts/rules_of_thumb.py index --check` fails when it is out of date. -->",
        "",
        "# Inverted index: from each page of the book to its rules of thumb",
        "",
        "> **Why it matters.** A reader of a page should be able to find the advice that came out of it.",
        ">",
        "> **Where it fits.** A generated reference: from each page back to its rules.",
        "",
        "The [checklist](../the-checklist/README.md), and the pages of the rules for each kind of model next to it,",
        "go from a rule to the pages it comes from. This page goes the other",
        "way: every page of the book, in reading order, with the rules collected from it. It answers two",
        "questions. Has every page been read for rules? And has a page changed since it was read?",
        "",
        f"- **Pages of the book:** {len(pages)}.",
        f"- **Pages a rule comes from:** {len(with_rules)}.",
        f"- **Pages with no rule, and the reason given:** {len(without)}.",
        f"- **Rules:** {len(rules)}.",
        f"- **Pages changed since their rules were collected:** {len(changed)}.",
        "- **Page hash:** twelve hex digits of the page's text, recorded in `pages-read.tsv` when its rules were",
        "  collected. A page whose text no longer has that hash is marked \"changed since read\"; its rules may need to change.",
        "",
        "## Pages changed since their rules were collected",
        "",
    ]
    if changed:
        lines += ["Read these again, change the checklist if their rules changed, and then run",
                  "`python scripts/rules_of_thumb.py mark-read` on them.", ""]
        lines += [f"- {link(page)}: {hash_cell(page)}" for page in changed]
    else:
        lines.append("None.")
    lines += ["", "## Page by page", "",
              "| Page | Rules of thumb collected from it | Read | Page hash when read |", "|---|---|---|---|"]
    for page in pages:
        if not rules_of_page[page]:
            continue
        cell = "; ".join(f"**{rule['label']}** {rule['title']}" for rule in rules_of_page[page])
        status = "changed since read" if page in changed else "current"
        lines.append(f"| {link(page)} | {cell.replace('|', '/')} | {status} | {hash_cell(page)} |")
    lines += ["", "## Pages with no rule of thumb", "",
              "A page is here on purpose, with the reason. A page with neither a rule nor a reason fails the check.",
              "", "| Page | Why no rule comes from it | Read | Page hash when read |", "|---|---|---|---|"]
    for page in without:
        row = rows.get(page, {"reason": "", "fingerprint": ""})
        status = "not followed" if row["fingerprint"] == NOT_TRACKED else (
            "changed since read" if page in changed else "current")
        lines.append(f"| {link(page)} | {row['reason'] or '**no reason given**'} | {status} | {hash_cell(page)} |")
    lines += ["", "## Run it yourself", "", "```bash",
              "python scripts/rules_of_thumb.py index --check   # is this page up to date, and is every page covered?",
              "python scripts/rules_of_thumb.py stale           # which pages changed since they were read?",
              "```", ""]
    return "\n".join(lines), problems


def mark_read(arguments: list[str]) -> int:
    pages = list_book_pages()
    rows = read_pages_read()
    chosen = pages if arguments == ["--all"] else [argument.replace("\\", "/").removeprefix("book/") for argument in arguments]
    for page in chosen:
        if page not in pages:
            print(f"not a page of the book: {page}")
            return 1
        row = rows.setdefault(page, {"fingerprint": "", "reason": ""})
        if row["fingerprint"] != NOT_TRACKED:
            row["fingerprint"] = get_fingerprint(page)
    write_pages_read(rows, pages)
    print(f"marked {len(chosen)} page(s) as read; now run: python scripts/rules_of_thumb.py index --write")
    return 0


def main(arguments: list[str]) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    if arguments[:1] == ["mark-read"] and len(arguments) > 1:
        return mark_read(arguments[1:])
    if arguments == ["stale"]:
        rows = read_pages_read()
        changed = [page for page in list_book_pages()
                   if page in rows and rows[page]["fingerprint"] not in (NOT_TRACKED, get_fingerprint(page))]
        print("\n".join(changed) if changed else "no page changed since its rules were collected")
        return 1 if changed else 0
    if arguments[:1] == ["index"] and arguments[1:] in ([], ["--write"], ["--check"]):
        text, problems = make_index()
        if arguments[1:] == []:
            print(text)
            return 0
        if arguments[1:] == ["--write"]:
            INDEX.write_text(text, encoding="utf-8", newline="\n")
            print(f"wrote {INDEX.relative_to(REPOSITORY).as_posix()}")
        elif not INDEX.exists() or read_text(INDEX) != text:
            problems.append(f"{INDEX.relative_to(REPOSITORY).as_posix()} is out of date: "
                            f"run python scripts/rules_of_thumb.py index --write")
        for problem in problems:
            print(f"problem: {problem}")
        print(f"problems: {len(problems)}")
        return 1 if problems else 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
