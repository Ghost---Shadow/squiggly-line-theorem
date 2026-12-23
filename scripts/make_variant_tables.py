"""Make the two tables of the variants of the theorem from one data file, so that they cannot drift apart.

    python scripts/make_variant_tables.py --write    # rewrite the tables between the markers
    python scripts/make_variant_tables.py --check    # fail when a table is stale or the data is wrong (CI)

The data is `scripts/variants.tsv`: one row per page (its title, and the heading where its claims are written), the features of its model (learnable, inputs, layers) and the
status of each claim of the theorem for sines on that page. The tables go between the comment lines
`<!-- variants:begin features -->` / `<!-- variants:begin claims -->` and `<!-- variants:end -->` in
`book/the-squiggly-line-theorem/the-sine/README.md` and in `README.md`. The links are made relative to the file
that holds the table. The check also fails when a page is missing or a status is not in the list below.
Every column header links to the page, and the anchor, that explains it (`FEATURE_COLUMNS`, `CLAIM_COLUMNS`). The data
file is the source of truth and is kept by hand: nothing is read from the Markdown pages, and the site build's link
check catches an anchor that no longer exists. The check here only fails when a file is gone. A status says what the page does, and it is the author's reading of the page: change the data file in the same
commit as the page. `proved` means proved to hold and is drawn with a check; `proved-false` means proved not to hold and is drawn with a
cross. A cell may hold two statuses joined by `+` (`proved+proved-false`, `proved+refuted`) when the claim holds for one variant of the model of the page and fails for
another: both marks are then drawn, so neither half is forgotten. `n/a` means the question cannot be asked of the model of the page, or is asked of its trained form in another row; `-` means the page does not state it ("not stated"). Every cell links to where it is written: the page of its row, at the heading of the third column, or at `status@anchor` when
the cell is written elsewhere on the page. Every row is in both tables, in the same order (the fewest yes first). Standard library only.
"""
import os
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

DATA = ROOT / "scripts" / "variants.tsv"
TARGETS = [ROOT / "book/the-squiggly-line-theorem/the-sine/README.md", ROOT / "README.md"]
STATUSES = {"proved", "proved-false", "measured", "argued", "open", "refuted", "n/a", "-"}
# What a cell may join with `+`: the claim holds for one variant of the model of the page and fails for another.
JOINABLE = {"proved", "proved-false", "measured", "argued", "refuted"}
# A colour for each cell, as a square, because a table in Markdown has no background colour.
COLOURS = {"yes": "🟩", "no": "🟥", "proved": "✅", "proved-false": "❌", "measured": "🟨", "argued": "🟧", "open": "🟦", "refuted": "🟥", "n/a": "⬜", "-": "⬜"}
FEATURE_VALUES = {"yes", "no"}
SINE = "the-squiggly-line-theorem/the-sine/README.md"
LEARNS = "the-squiggly-line-theorem/a-model-that-learns/README.md"
EGG = "connection-to-egg-cartons/the-egg-carton/README.md"
FOLDS = "connection-to-the-wind-tunnel/folds/README.md"
# The header of each column, and the page (and the anchor in the page) where the column is explained. A column
# whose page does not exist yet gets a placeholder page and a line in PROGRESS.md before it is added here.
FEATURE_COLUMNS = [("Learnable", LEARNS, None), ("2 inputs", EGG, None),
                   ("More than 2 inputs", EGG, "more-than-two-inputs"), ("Multiple layers", FOLDS, "depth-is-the-logarithm-of-frequency"),
                   ("Uses ReLU", FOLDS, None),
                   ("Whole-number inputs", "connection-to-egg-cartons/the-egg-carton-transformer/README.md", None),
                   ("Lean instance", "the-squiggly-line-theorem/any-function/README.md", None)]
# The first columns say what the model has, and the rows are sorted by them. The last column says whether a Lean
# theorem shows that the model meets the three conditions of the theorem for any function (or is a draw of a model
# that does); it is not a feature of the model, so it does not count for the order of the rows.
SORTING_FEATURES = 6
CLAIM_COLUMNS = [("Squeezed", SINE, "claim-1-the-distance-is-squeezed-between-two-bounds"),
                 ("Vanishes", SINE, "claim-2-the-average-nearest-distance-goes-to-zero"),
                 ("Flat", SINE, "claim-3-the-average-loss-is-the-same-at-every-frequency"),
                 ("Warp", SINE, "claim-4-a-small-shift-of-the-input-fits-any-target-in-the-band"),
                 ("Learns faster", LEARNS, "does-it-learn-faster"),
                 ("Double descent", "connection-to-double-descent/double-descent/README.md", None),
                 ("Robustness", "connection-to-generalisation-and-robustness/the-dimpled-manifold/README.md", None),
                 ("Spectral bias", "fundamentals-strong-directions-first/spectral-bias/README.md", None),
                 ("Benign overfitting", "connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md", None),
                 ("Depth separation", "fundamentals-depth-against-width/depth-against-width/README.md", None),
                 ("Skip and norm", "fundamentals-skips-and-normalisation/skip-and-norm/README.md", None),
                 ("Weight decay", "fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md", None),
                 ("Flat minima", "connection-to-regularisation-losses-and-games/flat-minima/README.md", None),
                 ("Pruning", "connection-to-generalisation-and-robustness/lottery-ticket/README.md", None),
                 ("Forgetting", "connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md", None),
                 ("Edge of stability", "connection-to-how-training-works/edge-of-stability/README.md", None),
                 ("Same kernel", "connection-to-similarity-and-counting/same-kernel-early-access/README.md", None)]


def check_columns():
    return [f"column '{header}': no page {page}" for header, page, _ in FEATURE_COLUMNS + CLAIM_COLUMNS
            if not (ROOT / "book" / page).exists()]


def get_slugs(path):
    """The anchors GitHub gives to the headings of a page."""
    if not path.exists():
        return set()
    slugs = set()
    for line in path.read_text(encoding="utf-8").split("\n"):
        match = re.match(r"#{1,6}\s+(.*?)\s*$", line)
        if match:
            text = re.sub(r"[`*]", "", match.group(1)).lower()
            slugs.add(re.sub(r"\s", "-", re.sub(r"[^\w\s-]", "", text)))
    return slugs


def read_rows():
    rows, problems = [], []
    for number, line in enumerate(DATA.read_text(encoding="utf-8").split("\n"), 1):
        if not line.strip() or line.startswith("#"):
            continue
        cells = [cell.strip() for cell in line.split("\t")]
        wanted = 3 + len(FEATURE_COLUMNS) + len(CLAIM_COLUMNS)
        if len(cells) != wanted:
            problems.append(f"variants.tsv:{number}: {len(cells)} columns, not {wanted}")
            continue
        nf = len(FEATURE_COLUMNS)
        page, title, section = cells[0], cells[1], cells[2]
        # A cell is `status` or `status@anchor`: the anchor in the page of the row where the cell is written.
        pairs = [tuple(cell.partition("@")[::2]) for cell in cells[3:]]
        features, claims = pairs[:nf], pairs[nf:]
        if not (ROOT / "book" / page).exists():
            problems.append(f"variants.tsv:{number}: no page {page}")
        problems += [f"variants.tsv:{number}: feature '{c}' is not one of {sorted(FEATURE_VALUES)}" for c, _ in features if c not in FEATURE_VALUES]
        problems += [f"variants.tsv:{number}: status '{c}' is not one of {sorted(STATUSES)}, or two of {sorted(JOINABLE)} joined by +"
                     for c, _ in claims if not is_status(c)]
        # Every cell must point at a heading of the page of its row.
        slugs = get_slugs(ROOT / "book" / page)
        for column, (status, anchor) in zip(FEATURE_COLUMNS + CLAIM_COLUMNS, features + claims):
            if not (anchor or (section if (status, anchor) in claims else "")):
                problems.append(f"variants.tsv:{number}: {column[0]}: no anchor (a cell is written status@heading)")
            elif anchor and anchor not in slugs:
                problems.append(f"variants.tsv:{number}: {column[0]}: no heading '{anchor}' in {page}")
        rows.append((page, title, section, features, claims))
    # From the fewest yes to the most. The order of the file breaks ties.
    rows.sort(key=lambda row: sum(cell == "yes" for cell, _ in row[3][:SORTING_FEATURES]))
    return rows, problems


def is_status(cell):
    """One status, or two different ones joined by `+` that can stand together."""
    parts = cell.split("+")
    return cell in STATUSES or (len(parts) == 2 and parts[0] != parts[1] and all(part in JOINABLE for part in parts))


def get_status_text(cell):
    """The text of a claims cell: a mark and a word for each status, as `✅ proved, ❌ proved false`."""
    words = {"-": "not stated", "proved-false": "proved false"}
    return ", ".join(f"{COLOURS[part]} {words.get(part, part)}" for part in (cell.split("+") if cell not in STATUSES else [cell]))


def get_table(kind, rows, target):
    def link(page, title):
        path = os.path.relpath(ROOT / "book" / page, target.parent).replace(os.sep, "/")
        return f"[{title}]({path})"
    def head(column):
        header, page, heading = column
        path = os.path.relpath(ROOT / "book" / page, target.parent).replace(os.sep, "/")
        return f"[{header}]({path}" + (f"#{heading}" if heading else "") + ")"
    def cell(page, text, anchor):
        path = os.path.relpath(ROOT / "book" / page, target.parent).replace(os.sep, "/")
        return f"[{text}]({path}" + (f"#{anchor}" if anchor else "") + ")"
    if kind == "features":
        lines = ["| Page | " + " | ".join(head(c) for c in FEATURE_COLUMNS) + " |", "|---|" + "---|" * len(FEATURE_COLUMNS)]
        lines += [f"| {link(page, title)} | " + " | ".join(cell(page, f"{COLOURS[c]} {c}", anchor) for c, anchor in features) + " |"
                  for page, title, _, features, _ in rows]
    else:
        lines = ["| Page | " + " | ".join(head(c) for c in CLAIM_COLUMNS) + " |", "|---|" + "---|" * len(CLAIM_COLUMNS)]
        lines += [f"| {link(page, title)} | " + " | ".join(
                      cell(page, get_status_text(c), anchor or section) for c, anchor in claims) + " |"
                  for page, title, section, _, claims in rows]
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
