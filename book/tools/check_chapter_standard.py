"""Check that every chapter has what PROGRESS.md "What every chapter has" asks for.

    python book/tools/check_chapter_standard.py                      # every chapter
    python book/tools/check_chapter_standard.py 17 50                # only these numbers
    python book/tools/check_chapter_standard.py --require-diagrams   # a missing diagram is a problem

`book/tools/check_book.py` calls this module (it passes --require-diagrams on unless --allow-missing-diagrams is given), so
the book check runs it too. It applies to every chapter file `NN-name.md` with
NN of 01 or more; the preface `00-` is exempt from all four points, and chapter
02 ("How to read a proof here") has nothing to measure, so it needs only points
1 and 3.

The exact test, on the text of the chapter (fenced blocks other than the Lean
check of point 1 are ignored when looking for images):

1. LEAN. The chapter has a ```lean block, or a link or backticked path of the
   form `lean/SquigglyLine/....lean` (a leading `../` is fine). A path must name
   a file that exists. A problem if there is none.
2. EXPERIMENT. The chapter has a link or backticked path of the form
   `experiments/....ipynb` or `experiments/....py` (a leading `../` is fine),
   naming a file that exists (a path with a `*` glob is ignored). A problem if
   there is none.
3. DIAGRAM. At least one image `![alt](path)` whose alt text contains the word
   "diagram" or "schematic" (any case) AND which says it is drawn from the
   chapter's numbers or by a script: the alt text, or the caption (the paragraph
   right after the image), contains "drawn", "script", "from its numbers",
   "from the numbers", "from their numbers" or a `.py` file name. A warning
   by default, one line per chapter and then a summary line "N chapters without
   a diagram"; a problem with --require-diagrams.
4. GRAPH. At least one image that is not a diagram of point 3, and a heading
   "Run it yourself" (any level). A problem if either is missing.

Chapter 02 is checked for points 1 and 3 only.
"""
import pathlib
import re
import sys

from chapters import CHAPTERS, NUMBER_OF

BOOK = pathlib.Path(__file__).resolve().parent.parent
ROOT = BOOK.parent

LEAN_PATH = re.compile(r"\]\(([^)\s#]+\.lean)\)")
EXPERIMENT_PATH = re.compile(r"\]\(([^)\s#]+\.(?:ipynb|py))\)")
IMAGE = re.compile(r"!\[((?:[^\]\\]|\\.)*)\]\(([^)\s]+)[^)]*\)")
DIAGRAM_WORD = re.compile(r"diagram|schematic", re.I)
DRAWN = re.compile(r"drawn|script|from (?:its|the|their) numbers|\.py\b", re.I)
RUN_IT = re.compile(r"^#+\s+Run it yourself\s*$", re.M | re.I)


def images(text):
    """Return (alt, path, caption) for every image outside a fenced block."""
    prose = re.sub(r"```.*?```", "", text, flags=re.S)
    found = []
    for match in IMAGE.finditer(prose):
        after = prose[match.end():].lstrip("\n")
        caption = re.split(r"\n\s*\n", after, maxsplit=1)[0] if after.strip() else ""
        # An image straight after another image has no caption of its own.
        if caption.lstrip().startswith("!["):
            caption = ""
        found.append((match.group(1), match.group(2), caption))
    return found


def is_diagram(alt, caption):
    return bool(DIAGRAM_WORD.search(alt)) and bool(DRAWN.search(alt + " " + caption))


def key(chapter):
    return chapter.relative_to(BOOK).as_posix()


def existing(pattern, text, folder):
    """Return (found, missing): the distinct paths matched, split by whether the file exists."""
    paths = sorted({path for path in pattern.findall(text) if not re.search(r"[*?\[{]", path)})  # not a glob
    return ([p for p in paths if (folder / p).exists()], [p for p in paths if not (folder / p).exists()])


def check_chapter(chapter):
    """Return (problems, diagram_warnings) for one chapter file; each is a list of (kind, detail)."""
    number = NUMBER_OF[key(chapter)]
    text = chapter.read_text(encoding="utf-8")
    problems, diagram = [], []
    if number == 0:
        return problems, diagram
    measured = number != 2

    lean_found, lean_missing = existing(LEAN_PATH, text, chapter.parent)
    if not lean_found and not re.search(r"```lean\n", text):
        problems.append(("no Lean reference", "a ```lean block or a link to a .lean file in the page folder"))
    for path in lean_missing:
        problems.append(("Lean path does not exist", path))

    if measured:
        experiment_found, experiment_missing = existing(EXPERIMENT_PATH, text, chapter.parent)
        if not experiment_found:
            problems.append(("no experiment reference", "a link to a notebook (.ipynb) or script (.py) that exists"))
        for path in experiment_missing:
            problems.append(("experiment path does not exist", path))

    pictures = images(text)
    diagrams = [picture for picture in pictures if is_diagram(picture[0], picture[2])]
    graphs = [picture for picture in pictures if not is_diagram(picture[0], picture[2])]
    if not diagrams:
        diagram.append(("no diagram", "no image with 'diagram' or 'schematic' in its alt text that says it is drawn from the chapter's numbers or by a script"))
    if measured:
        if not graphs:
            problems.append(("no graph", "no image besides the diagrams"))
        if not RUN_IT.search(text):
            problems.append(("no 'Run it yourself' section", "a heading '## Run it yourself'"))
    return problems, diagram


def run(chapters, require_diagrams=False):
    """Print the findings for the chapter files given and return the number of problems."""
    total, without_diagram, checked = 0, 0, 0
    for chapter in chapters:
        if key(chapter) not in NUMBER_OF:
            continue
        checked += NUMBER_OF[key(chapter)] != 0
        problems, diagram = check_chapter(chapter)
        total += len(problems)
        for kind, detail in problems:
            print(f"PROBLEM  {key(chapter)}: standard: {kind}: {detail}")
        for kind, detail in diagram:
            without_diagram += 1
            if require_diagrams:
                total += 1
                print(f"PROBLEM  {key(chapter)}: standard: {kind}: {detail}")
            else:
                print(f"warning  {key(chapter)}: {kind} (a problem with --require-diagrams)")
    print(f"{without_diagram} chapters without a diagram (of {checked} checked)")
    return total


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    args = sys.argv[1:]
    wanted = {number.zfill(2) for number in args if not number.startswith("--")}
    chapters = [
        BOOK / name for number, name in CHAPTERS
        if not wanted or str(number).zfill(2) in wanted
    ]
    total = run(chapters, "--require-diagrams" in args)
    print("problems:", total)
    sys.exit(1 if total else 0)


if __name__ == "__main__":
    main()
