"""The reading order of the book with its notes in it, and the pages that list them.

    python3 book/tools/list_notes.py web                  # the pages of the site, one path per line
    python3 book/tools/list_notes.py pdf [markers-folder] # the files of the PDF, in reading order
    python3 book/tools/list_notes.py placement            # the reading order, notes in place
    python3 book/tools/list_notes.py placement --tsv      # the same for the build scripts
    python3 book/tools/list_notes.py index                # print book/notes/README.md
    python3 book/tools/list_notes.py index --write        # write book/notes/README.md and the rows
                                                          # of the notes in the tables of book/README.md
    python3 book/tools/list_notes.py index --check        # exit 1 when either is out of date

This is the one place that says which notes are in the book and where. Every Markdown page under
book/notes/ is a page of the book (early access, not yet edited to the standard of the chapters),
except the housekeeping pages (a hand-off and the release notes). A page follows a chapter:

1. if it is in AFTER_CHAPTER below, the chapter given there;
2. otherwise the lowest-numbered chapter that links to it;
3. a page with neither is an error, so that a new note is either linked from a chapter or placed in
   AFTER_CHAPTER. Every command fails and names it.

The pages after one chapter go in the order of AFTER_CHAPTER, then the others by the place of their
first link in the chapter, then by path. The theorem index is not placed: on the web it is back
matter after the glossary, and it is not in the PDF. book/notes/README.md, the list of all the
notes, is not in the PDF either, and not in the reading order.

Only the standard library is needed.
"""
import pathlib
import re
import sys

BOOK = pathlib.Path(__file__).resolve().parent.parent
NOTES = BOOK / "notes"
INDEX = NOTES / "README.md"
BOOK_README = BOOK / "README.md"

# The chapter number -> the notes that follow it, in order.
AFTER_CHAPTER = {
    2: ["lean-axioms.md"],
    6: ["theorem/phase-matching.md"],
    7: ["theorem/general-theorem.md"],
    8: ["RESOLUTION.md", "EXPERIMENT_LOG.md"],
    9: ["networks/fourier-parameters.md", "networks/travel-loss.md"],
    10: ["networks/chain-of-markov-chains.md", "networks/fourier-and-relu-bridge.md",
         "networks/double-descent.md", "networks/noise-on-double-descent.md",
         "networks/double-descent-sides.md",
         "networks/denoising-with-double-descent.md", "networks/relu-tent-families.md",
         "networks/relu-rank.md"],
    11: ["networks/kernel-trick.md", "networks/fourier-lift.md", "networks/radial-basis.md",
         "networks/position-embeddings.md"],
    12: ["networks/three-polarizers.md", "networks/wind-tunnel-and-polarizers.md",
         "networks/polarizer-classifier.md", "networks/rubber-discs.md",
         "networks/rubber-disc-plate.md", "networks/packed-discs.md"],
    16: ["insights.md"],
    20: ["supporting/training/weight-decay.md", "supporting/training/when-to-stop.md"],
    30: ["supporting/network-shape/vanishing-gradients.md", "supporting/network-shape/gain.md"],
    32: ["supporting/network-shape/depth-separation.md",
         "supporting/network-shape/universal-approximation.md",
         "connections/squiggles-per-parameter.md"],
    45: ["supporting/new-inputs/forgetting.md",
         "supporting/new-inputs/stubborn-and-steadfast.md"],
    47: ["supporting-proofs.md", "wishlist.md", "literature-survey.md"],
    49: ["connections/p-versus-np.md", "connections/amplification.md",
         "connections/looped-transformers.md", "connections/test-time-compute.md"],
    50: ["connections/egg-carton.md", "connections/double-descent-egg-carton.md",
         "connections/hyper-egg-carton-reach.md"],
    51: ["connections/fourier-series.md", "connections/fourier-fractal.md"],
    53: ["connections/swiglu.md", "connections/swiglu-trade.md"],
    54: ["connections/long-context-positions.md"],
    55: ["connections/long-context-bounds.md"],
    56: ["connections/long-context.md"],
    57: ["connections/long-context-state.md"],
    59: ["connections/long-context-sources.md"],
    60: ["connections/egg-carton-transformer.md", "connections/position-score-transformer.md",
         "connections/thinned-keys.md", "connections/README.md"],
}

THEOREM_INDEX = "theorem-index.md"   # back matter, web only
BACK_MATTER = ["glossary.md", "references.md", "how-to-cite.md", "license.md"]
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

ROW_TEXT = "Early access."
LINK = re.compile(r"\]\((?:\./)?notes/([^)#\s]+\.md)")


def title_of(path):
    """The first `# ` heading of a Markdown page, outside code blocks."""
    in_code = False
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("```"):
            in_code = not in_code
        elif not in_code and line.startswith("# "):
            return line[2:].strip()
    return path.stem


def chapter_files():
    """Chapter files, preface included, as (number, file name, title as written)."""
    return [(int(path.name[:2]), path.name, title_of(path)) for path in sorted(BOOK.glob("[0-9][0-9]-*.md"))]


def note_paths():
    """Every note except the index page, the housekeeping pages and the theorem index."""
    result = []
    for path in sorted(NOTES.rglob("*.md")):
        relative = path.relative_to(NOTES).as_posix()
        if path == INDEX or HOUSEKEEPING.match(path.name) or relative == THEOREM_INDEX:
            continue
        if relative.split("/")[0] in PRIVATE_FOLDERS:
            continue
        result.append(relative)
    return result


def placement():
    """{chapter number: [note paths under book/notes/]} in reading order. Exits on a lost note."""
    notes = note_paths()
    listed = {}
    for number, paths in AFTER_CHAPTER.items():
        for note in paths:
            if note not in notes:
                sys.exit(f"list_notes.py: AFTER_CHAPTER names a note that does not exist: {note}")
            if note in listed:
                sys.exit(f"list_notes.py: AFTER_CHAPTER lists {note} twice")
            listed[note] = (number, paths.index(note))

    first_link = {}   # (chapter number, note) -> place of the first link
    for number, file, _ in chapter_files():
        if number == 0:
            continue
        text = (BOOK / file).read_text(encoding="utf-8")
        for match in LINK.finditer(text):
            first_link.setdefault((number, match.group(1)), match.start())
    lowest = {}
    for (number, note), _ in first_link.items():
        lowest[note] = min(number, lowest.get(note, number))

    entries = {}
    lost = []
    for note in notes:
        if note in listed:
            number, rank = listed[note]
            key = (0, rank, 0, note)
        elif note in lowest:
            number = lowest[note]
            key = (1, 0, first_link[(number, note)], note)
        else:
            lost.append(note)
            continue
        entries.setdefault(number, []).append((key, note))
    if lost:
        sys.exit("list_notes.py: these notes have no place in the book: no chapter links to them and they "
                 "are not in AFTER_CHAPTER: " + ", ".join(lost))
    result = {number: [note for _, note in sorted(items)] for number, items in entries.items()}

    numbers = {number for number, _, _ in chapter_files()}
    missing = [number for number in result if number not in numbers]
    if missing:
        sys.exit(f"list_notes.py: no chapter file for chapter number(s) {missing}")

    titles = {}
    for items in result.values():
        for note in items:
            title = title_of(NOTES / note)
            if title in titles:
                sys.exit(f"list_notes.py: the notes {titles[title]} and {note} have the same title")
            titles[title] = note
    return result


def reading_order():
    """(path relative to book/, title, is_early_access_page) for every page of the reading order."""
    by_number = placement()
    order = []
    for number, file, title in chapter_files():
        order.append((file, title, False))
        if number == 0:
            order.append(("preliminaries.md", title_of(BOOK / "preliminaries.md"), False))
        for note in by_number.get(number, []):
            order.append((f"notes/{note}", title_of(NOTES / note), True))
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
    """The files of the PDF. A marker file before each note makes the filter put the line "Early
    access: ..." under the note's title, which the filter cannot find out by itself."""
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
    by_number = placement()
    titles = {number: re.sub(r"^\d+\.\s*", "", title) for number, _, title in chapter_files()}
    lines = [HEADER, "# Notes (early access)", "", INTRO, ""]
    for number in sorted(by_number):
        lines += [f"## After chapter {number}, {titles[number]}", ""]
        for note in by_number[number]:
            lines.append(f"- [{title_of(NOTES / note)}]({note})")
        lines.append("")
    lines += ["## Back matter", "", f"- [{title_of(NOTES / THEOREM_INDEX)}]({THEOREM_INDEX})", ""]
    return "\n".join(lines).rstrip("\n") + "\n"


def book_readme():
    """book/README.md with one row under each chapter row for each page that follows the chapter."""
    raw = BOOK_README.read_bytes().decode("utf-8")
    newline = "\r\n" if "\r\n" in raw else "\n"
    by_number = placement()
    result = []
    in_chapter_table = False
    for line in raw.split(newline):
        if not line.startswith("|"):
            in_chapter_table = False
            result.append(line)
            continue
        cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
        if cells[0] == "Chapter":
            in_chapter_table = True
        if in_chapter_table:
            if cells[0].startswith("[") and "](notes/" in cells[0]:
                continue   # a generated row: written again below
            if len(cells) > 2:   # the third column of an earlier version of this tool
                line = "|---|---|" if cells[0].startswith("-") else "| " + " | ".join(cells[:2]) + " |"
        result.append(line)
        chapter = re.match(r"\[[^\]]*\]\((\d\d)-[^)]*\.md\)$", cells[0])
        if in_chapter_table and chapter:
            for note in by_number.get(int(chapter.group(1)), []):
                result.append(f"| [{title_of(NOTES / note)}](notes/{note}) | {ROW_TEXT} |")
    return newline.join(result)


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
        page, readme = index_page(), book_readme()
        if mode is None:
            sys.stdout.write(page)
            return 0
        if mode == "--write":
            INDEX.write_text(page, encoding="utf-8", newline="\n")
            BOOK_README.write_bytes(readme.encode("utf-8"))
            print("wrote book/notes/README.md and the rows of the notes in book/README.md")
            return 0
        if mode == "--check":
            good = check_text(INDEX, page, "book/notes/README.md")
            good = check_text(BOOK_README, readme, "book/README.md") and good
            if good:
                print("book/notes/README.md and the rows of the notes in book/README.md are up to date")
            return 0 if good else 1
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
