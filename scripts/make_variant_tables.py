"""Make the two tables of the variants of the theorem from one data file, so that they cannot drift apart.

    python scripts/make_variant_tables.py --write    # rewrite the tables between the markers
    python scripts/make_variant_tables.py --check    # fail when a table is stale or the data is wrong (CI)

The data is `scripts/variants.tsv`: one row per page, the features of its model (learnable, inputs, layers) and the
status of each claim of the theorem for sines on that page. The tables go between the comment lines
`<!-- variants:begin features -->` / `<!-- variants:begin claims -->` and `<!-- variants:end -->` in
`book/the-squiggly-line-theorem/the-sine/README.md` and in `README.md`. The titles and the links come from the pages,
relative to the file that holds the table, so a page that moves or is renamed is followed. The check also fails when
a page is missing, is not in the reading order of `book/tools/chapters.py`, or a status is not in the list below.
Every column header links to the page, and the heading, that explains it (`FEATURE_COLUMNS`, `CLAIM_COLUMNS`); the check
fails when either is gone. A status says what the page does, and it is the author's reading of the page: change the data file in the same
commit as the page. `-` means the page does not state that claim. A row with no claim at all is left out of the
second table. Standard library only.
"""
import os
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "book" / "tools"))
from chapters import CHAPTERS  # noqa: E402

DATA = ROOT / "scripts" / "variants.tsv"
TARGETS = [ROOT / "book/the-squiggly-line-theorem/the-sine/README.md", ROOT / "README.md"]
STATUSES = {"proved", "measured", "argued", "open", "refuted", "-"}
FEATURE_VALUES = {"yes", "no", "any"}
SINE = "the-squiggly-line-theorem/the-sine/README.md"
LEARNS = "the-squiggly-line-theorem/a-model-that-learns/README.md"
EGG = "connection-to-egg-cartons/the-egg-carton/README.md"
FOLDS = "connection-to-the-wind-tunnel/folds/README.md"
# The header of each column, and the page (and the heading of the page) where the column is explained. A column
# whose page does not exist yet gets a placeholder page and a line in PROGRESS.md before it is added here.
FEATURE_COLUMNS = [("Learnable", LEARNS, None), ("2 inputs", EGG, None),
                   ("More than 2 inputs", EGG, "More than two inputs"), ("Multiple layers", FOLDS, "Depth is the logarithm of frequency"),
                   ("Uses ReLU", FOLDS, None)]
CLAIM_COLUMNS = [("Claim 1, squeezed", SINE, "Claim 1: the distance is squeezed between two bounds"),
                 ("Claim 2, vanishes", SINE, "Claim 2: the average nearest distance goes to zero"),
                 ("Claim 3, flat", SINE, "Claim 3: the average loss is the same at every frequency"),
                 ("Claim 4, warp", SINE, "Claim 4: a small shift of the input fits any target in the band"),
                 ("Learns faster", LEARNS, "Does it learn faster?")]


def get_slug(heading):
    return re.sub(r"\s", "-", re.sub(r"[^\w\s-]", "", heading.strip().lower().replace("`", "")))


def check_columns():
    problems = []
    for header, page, heading in FEATURE_COLUMNS + CLAIM_COLUMNS:
        path = ROOT / "book" / page
        if not path.exists():
            problems.append(f"column '{header}': no page {page}")
        elif heading and get_slug(heading) not in {get_slug(l.lstrip("# ")) for l in path.read_text(encoding="utf-8").split("\n") if l.startswith("#")}:
            problems.append(f"column '{header}': no heading '{heading}' in {page}")
    return problems


def read_rows():
    rows, problems = [], []
    in_reading_order = {file for _, file in CHAPTERS}
    for number, line in enumerate(DATA.read_text(encoding="utf-8").split("\n"), 1):
        if not line.strip() or line.startswith("#"):
            continue
        cells = [cell.strip() for cell in line.split("\t")]
        if len(cells) != 11:
            problems.append(f"variants.tsv:{number}: {len(cells)} columns, not 11")
            continue
        page, features, claims = cells[0], cells[1:6], cells[6:]
        if not (ROOT / "book" / page).exists():
            problems.append(f"variants.tsv:{number}: no page {page}")
        elif page not in in_reading_order:
            problems.append(f"variants.tsv:{number}: {page} is not in book/tools/chapters.py")
        problems += [f"variants.tsv:{number}: feature '{c}' is not one of {sorted(FEATURE_VALUES)}" for c in features if c not in FEATURE_VALUES]
        problems += [f"variants.tsv:{number}: status '{c}' is not one of {sorted(STATUSES)}" for c in claims if c not in STATUSES]
        rows.append((page, features, claims))
    return rows, problems


def get_title(page):
    for line in (ROOT / "book" / page).read_text(encoding="utf-8").split("\n"):
        if line.startswith("# "):
            return line[2:].strip()
    return page


def get_table(kind, rows, target):
    def link(page):
        path = os.path.relpath(ROOT / "book" / page, target.parent).replace(os.sep, "/")
        return f"[{get_title(page)}]({path})"
    def head(column):
        header, page, heading = column
        path = os.path.relpath(ROOT / "book" / page, target.parent).replace(os.sep, "/")
        return f"[{header}]({path}" + (f"#{get_slug(heading)}" if heading else "") + ")"
    if kind == "features":
        lines = ["| Page | " + " | ".join(head(c) for c in FEATURE_COLUMNS) + " |", "|---|" + "---|" * 5]
        lines += [f"| {link(page)} | " + " | ".join(features) + " |" for page, features, _ in rows]
    else:
        lines = ["| Page | " + " | ".join(head(c) for c in CLAIM_COLUMNS) + " |", "|---|" + "---|" * 5]
        lines += [f"| {link(page)} | " + " | ".join(c if c != "-" else "–" for c in claims) + " |"
                  for page, _, claims in rows if any(c != "-" for c in claims)]
    return "\n".join(lines)


def main(arguments):
    rows, problems = read_rows()
    problems += check_columns()
    write = "--write" in arguments
    for target in TARGETS:
        text = target.read_bytes().decode("utf-8")
        crlf = "\r\n" in text
        text = text.replace("\r\n", "\n")
        new = text
        for kind in ("features", "claims"):
            pattern = re.compile(r"(<!-- variants:begin " + kind + r" -->)\n((?:(?!<!-- variants:end).)*?)\n?(<!-- variants:end -->)", re.S)
            if not pattern.search(new):
                problems.append(f"{target.relative_to(ROOT)}: no markers for the {kind} table")
                continue
            new = pattern.sub(lambda m: m.group(1) + "\n" + get_table(kind, rows, target) + "\n" + m.group(3), new)
        if new != text:
            if write:
                target.write_bytes((new.replace("\n", "\r\n") if crlf else new).encode("utf-8"))
                print(f"wrote {target.relative_to(ROOT)}")
            else:
                problems.append(f"{target.relative_to(ROOT)}: the variant tables are stale: run python scripts/make_variant_tables.py --write")
    for problem in problems:
        print("problem:", problem)
    print(f"problems: {len(problems)}")
    return 1 if problems and not write else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
