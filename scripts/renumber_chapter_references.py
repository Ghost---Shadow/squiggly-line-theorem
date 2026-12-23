"""Renumber the "chapter N" references in the repository after chapters are moved in book/tools/chapters.py.

    python scripts/renumber_chapter_references.py --map 6=1,1=2,2=3,3=4,4=5,5=6          # dry run: counts per file
    python scripts/renumber_chapter_references.py --map 6=1,1=2,2=3,3=4,4=5,5=6 --write  # rewrite the files

`--map OLD=NEW,...` lists the chapters whose number changes (the others keep theirs). It rewrites lists and ranges
("chapters 3, 4 and 5", "chapters 1 to 3": a range whose new numbers are not in a row becomes a list) in Markdown,
notebooks, Lean comments and scripts. It leaves PROGRESS.md, the dated proposals other than the current one and
the hand-off notes alone: they record what was true on their day. Afterwards: `python scripts/make_navigation.py --write`,
`python book/tools/list_notes.py index --write`, and the rules-of-thumb hashes (pages whose only change is a
renumbered reference can be marked read again; every other page must be read). Written on 19 Dec 2026, when the
theorem for sines became chapter 1. Standard library only.
"""
import re
PERM = {}   # filled from --map on the command line
LIST = re.compile(r"(?i)\b(chapters?)(\s+)(\d+(?:\s*(?:,\s*and|,|and|or|to|â€“|-)\s*\d+)*)(?![\d.]*\d)")
TOKEN = re.compile(r"(\d+)|(\s*(?:,\s*and|,|and|or|to|â€“|-)\s*)")
def conv(m):
    word, sp, body = m.group(1), m.group(2), m.group(3)
    toks = [(a, b) for a, b in TOKEN.findall(body)]
    nums = [int(a) for a, b in toks if a]
    seps = [b for a, b in toks if b]
    if not any(n in PERM for n in nums):
        return m.group(0)
    # expand ranges
    items = []   # list of (kind, value)
    i = 0
    values = []
    ranges = []
    while i < len(nums):
        if i < len(seps) and seps[i].strip() in ("to", "â€“", "-") and i+1 < len(nums):
            ranges.append((nums[i], nums[i+1])); i += 2
            if i-1 < len(seps) and False: pass
            # skip the separator after the range handled by seps index shift
        else:
            ranges.append((nums[i], None)); i += 1
    # rebuild separators between the items: seps for item boundaries
    boundary = []
    si = 0
    for k, (a, b) in enumerate(ranges):
        si += 1 if b is not None else 0
        if k < len(ranges)-1:
            boundary.append(seps[si]); si += 1
    out_items = []
    plain = all(b is None for a, b in ranges)
    for a, b in ranges:
        if b is None:
            out_items.append(str(PERM.get(a, a)))
        else:
            s = sorted({PERM.get(n, n) for n in range(a, b+1)})
            if s == list(range(s[0], s[-1]+1)):
                out_items.append(f"{s[0]} to {s[-1]}" if len(s) > 1 else str(s[0]))
            else:
                out_items.append(", ".join(map(str, s[:-1])) + " and " + str(s[-1]))
    asc = all(int(x) >= 0 for x in [] ) 
    if plain and nums == sorted(nums):
        out_items = sorted(out_items, key=int)
    res = out_items[0]
    for sep, it in zip(boundary, out_items[1:]):
        res += sep + it
    return f"{word}{sp}{res}"
def convert(text):
    return LIST.sub(conv, text)

import argparse
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
EXTENSIONS = {".md", ".ipynb", ".lean", ".py", ".sh", ".yml", ".tsv", ".txt", ".json"}


def is_left_alone(name: str) -> bool:
    return (name in ("PROGRESS.md", "progress/PROGRESS.md") or name.startswith("progress/progress-") or (name.startswith("book/proposals/") and "20261222" not in name)
            or name.startswith("book/notes/handoff-") or name in ("book/notes/theorem-index.md", "book/notes/axioms.txt"))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("--map", required=True, help="OLD=NEW,OLD=NEW,...")
    parser.add_argument("--write", action="store_true")
    arguments = parser.parse_args()
    PERM.update({int(a): int(b) for a, b in (pair.split("=") for pair in arguments.map.split(","))})
    names = subprocess.run(["git", "ls-files", "-co", "--exclude-standard"], capture_output=True, text=True,
                           cwd=ROOT).stdout.split("\n")
    answer_keys = ROOT / "book" / "notes" / "answer-keys"   # ignored by git, kept in step
    names += [path.relative_to(ROOT).as_posix() for path in answer_keys.rglob("*") if path.is_file()] if answer_keys.exists() else []
    changed = 0
    for name in sorted({n for n in names if n}):
        path = ROOT / name
        if path.suffix not in EXTENSIONS or not path.is_file() or is_left_alone(name):
            continue
        try:
            text = path.read_bytes().decode("utf-8")
        except UnicodeDecodeError:
            continue
        new = convert(text)
        if new != text:
            changed += 1
            print(("rewrote " if arguments.write else "would rewrite ") + name)
            if arguments.write:
                path.write_bytes(new.encode("utf-8"))
    print(f"{changed} file(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
