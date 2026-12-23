"""Turn every "chapter N" in the prose into a link by title, so that a change of the reading order cannot break it.

    python scripts/link_chapter_references.py            # dry run: counts per file
    python scripts/link_chapter_references.py --write    # rewrite the files
    python scripts/link_chapter_references.py --check    # fail on a "chapter N" left in the prose (CI)

The reading order lives only in `book/tools/chapters.py`. A reference by number goes stale when that order changes
(it did on 19 and 20 Dec 2026), so prose names a chapter by its title and links to its page:
"the chapter [Slope](../slope/README.md)". The converter handles "chapter 5", "Chapter 5", "chapters 3, 4 and 5" and
"chapters 3 to 8" (the range becomes "the chapters [A](..) to [B](..)"), also inside an existing link
("[chapter 6](../nearness/README.md)"). It leaves fenced blocks, inline code, the folder progress/, release notes, hand-off
notes and dated proposals alone: they record what was true on their day. In notebooks it rewrites Markdown cells only
(the checks in code cells print their own text). In Lean files it rewrites comments, with the title in quotes and no link.
Standard library only.
"""
import json
import os
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "book" / "tools"))
from chapters import CHAPTERS  # noqa: E402

# "progress/" holds the checklist and its weekly files (progress-YYYYMMDD.md): dated records, like PROGRESS.md
SKIP_PARTS = ("PROGRESS", "progress/", "release-notes", "handoff", "proposals/", "answer-keys", "/build/", ".lake")
ALLOWED_PLAIN = {"scripts/link_chapter_references.py"}
SEP = r"(?:,\s*and|,|\band\b|\bor\b|\bto\b|–|-)"
REF = re.compile(r"(?i)\b(chapters?)(\s+)(\d+(?:\s*" + SEP + r"\s*\d+)*)(?![\d.]*\d)")
PIECE = re.compile(r"(\d+)|(\s*" + SEP + r"\s*)")
LINKED = re.compile(r"\[([^\]\n]*)\]\(([^)\s]+)\)")
CODE = re.compile(r"(```.*?```|~~~.*?~~~|`[^`\n]*`)", re.S)
START = re.compile(r"(^|[.!?:]\s+|\|\s*|^\s*[>*\-#]+\s*|^\s*\d+\.\s+|\*\*\s*)$")


def get_titles():
    titles = {}
    for number, file in CHAPTERS:
        for line in (ROOT / "book" / file).read_text(encoding="utf-8").split("\n"):
            if line.startswith("# "):
                titles[number] = line[2:].strip().strip("*")
                break
    return titles


TITLES = get_titles()
FILES = {number: file for number, file in CHAPTERS}


def get_target(number, from_file):
    path = (ROOT / "book" / FILES[number]).resolve()
    here = from_file.resolve().parent
    return pathlib.Path(os.path.relpath(path, here)).as_posix()


def parse(body):
    """The numbers and separators of "3, 4 and 5" or "3 to 8" as items: ints or (low, high) ranges, and separators."""
    pieces = PIECE.findall(body)
    nums = [int(a) for a, b in pieces if a]
    seps = [b for a, b in pieces if b]
    items, joins, i = [], [], 0
    while i < len(nums):
        if i < len(seps) and i + 1 < len(nums) and seps[i].strip() in ("to", "–", "-"):
            items.append((nums[i], nums[i + 1])); i += 2
        else:
            items.append((nums[i], None)); i += 1
    # separators between items: those not consumed as range markers
    k, joins = 0, []
    for index, (low, high) in enumerate(items):
        if high is not None:
            k += 1
        if index < len(items) - 1:
            joins.append(seps[k]); k += 1
    return items, joins


def render(item, mode, from_file):
    low, high = item
    def one(number):
        title = TITLES[number]
        if mode == "link" and (ROOT / "book" / FILES[number]).resolve() != from_file.resolve():
            return f"[{title}]({get_target(number, from_file)})"
        return f"“{title}”"
    return one(low) if high is None else f"{one(low)} to {one(high)}"


def get_new_prose(text, from_file, mode):
    """Rewrite the references in a text of Markdown (code and fences are kept)."""
    out = []
    for index, chunk in enumerate(CODE.split(text)):
        if index % 2 == 1:
            out.append(chunk); continue
        pos, result = 0, []
        for link in LINKED.finditer(chunk):
            result.append(rewrite_plain(chunk[pos:link.start()], from_file, mode, chunk, pos))
            label, target = link.group(1), link.group(2)
            whole = REF.fullmatch(label.strip())
            if whole and mode == "link" and not label.startswith("!"):
                items, _ = parse(whole.group(3))
                if len(items) == 1 and items[0][1] is None and items[0][0] in TITLES:
                    word = whole.group(1).lower()
                    lead = "The" if whole.group(1)[0] == "C" and START.search(chunk[:link.start()].split("\n")[-1]) else "the"
                    result.append(f"{lead} {word} [{TITLES[items[0][0]]}]({target})")
                    pos = link.end(); continue
            result.append("[" + REF.sub(lambda m: plain(m, label), label) + "](" + target + ")")
            pos = link.end()
        result.append(rewrite_plain(chunk[pos:], from_file, mode, chunk, pos))
        out.append("".join(result))
    return "".join(out)


def plain(match, context):
    items, joins = parse(match.group(3))
    numbers = [n for low, high in items for n in ([low] if high is None else [low, high])]
    if any(n not in TITLES for n in numbers):
        return match.group(0)
    parts = "".join((joins[i - 1] if i else "") + (f"“{TITLES[low]}”" if high is None else f"“{TITLES[low]}” to “{TITLES[high]}”")
                    for i, (low, high) in enumerate(items))
    return f"the {match.group(1).lower()} {parts}"


def rewrite_plain(segment, from_file, mode, chunk, offset):
    def sub(match):
        items, joins = parse(match.group(3))
        numbers = [n for low, high in items for n in ([low] if high is None else [low, high])]
        if any(n not in TITLES for n in numbers):
            return match.group(0)
        word = match.group(1)
        parts = render(items[0], mode, from_file)
        for join, item in zip(joins, items[1:]):
            parts += join + render(item, mode, from_file)
        before = segment[:match.start()].split("\n")[-1] if "\n" in segment[:match.start()] else (chunk[:offset] + segment[:match.start()]).split("\n")[-1]
        lead = "The" if word[0] == "C" and START.search(before) else "the"
        return f"{lead} {word.lower()} {parts}"
    return REF.sub(sub, segment)


def get_files():
    names = subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True, encoding="utf-8").stdout.split("\n")
    return [ROOT / n for n in names if n and n.endswith((".md", ".ipynb", ".lean")) and not any(s in n for s in SKIP_PARTS)]


def process(path):
    raw = path.read_bytes().decode("utf-8")
    crlf = "\r\n" in raw
    text = raw.replace("\r\n", "\n")
    if path.suffix == ".md":
        new = get_new_prose(text, path, "link")
    elif path.suffix == ".ipynb":
        notebook = json.loads(text)
        for cell in notebook["cells"]:
            if cell["cell_type"] == "markdown":
                source = "".join(cell["source"])
                changed = get_new_prose(source, path, "link")
                if changed != source:
                    cell["source"] = changed.splitlines(keepends=True)
        new = json.dumps(notebook, indent=1, ensure_ascii=False) + "\n"
    else:
        def sub(match):
            return REF.sub(lambda m: plain(m, ""), match.group(0))
        new = re.sub(r"/-.*?-/|--[^\n]*", sub, text, flags=re.S)
    if new == text:
        return None
    return new.replace("\n", "\r\n") if crlf else new


def main(arguments):
    write = "--write" in arguments
    check = "--check" in arguments
    changed = 0
    left = []
    for path in get_files():
        rel = path.relative_to(ROOT).as_posix()
        if check:
            text = path.read_bytes().decode("utf-8").replace("\r\n", "\n")
            if path.suffix == ".ipynb":
                text = "\n".join("".join(c["source"]) for c in json.loads(text)["cells"] if c["cell_type"] == "markdown")
            prose = "".join(chunk for i, chunk in enumerate(CODE.split(text)) if i % 2 == 0)
            if path.suffix == ".lean":
                prose = "\n".join(re.findall(r"/-.*?-/|--[^\n]*", text, flags=re.S))
            for m in REF.finditer(prose):
                left.append(f"{rel}: {m.group(0)}")
            continue
        new = process(path)
        if new is None:
            continue
        changed += 1
        if write:
            path.write_bytes(new.encode("utf-8"))
    if check:
        for line in left[:40]:
            print("chapter reference by number:", line)
        print(f"{len(left)} reference(s) by number left in the prose")
        return 1 if left else 0
    print(f"{changed} file(s) {'rewritten' if write else 'would change'}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
