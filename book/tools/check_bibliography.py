"""Check the citations of the book against references.bib.

    python book/tools/check_bibliography.py             # every chapter
    python book/tools/check_bibliography.py 36 37       # only these chapter numbers
    python book/tools/check_bibliography.py --strict    # also the Bibliography sections

`book/tools/check_book.py` calls this module, so the book check runs it too.

The one bibliography is `references.bib` at the root of the repository (the
paper and the book both read it). This script does not rebuild it. It reads it.

Citation syntax (Pandoc's, so a later `pandoc --citeproc` reads it as it is):

    [@key]                       one source
    [@key1; @key2]               several sources
    [@key, section 7.8]          a source with a place in it (text after the key)

A citation goes next to the claim it supports, usually inside the mark that
the notes already use: `(**recollected**: Frankle and Carbin 2019 [@frankle2019lottery])`.
The words "Author year" stay: a reader of the plain text still sees who is
meant. Inside a fenced block or a backtick span nothing is read as a citation,
so this syntax can be written about.

Checks, always:

1. `references.bib` parses, and no key is used by two entries (a problem);
2. every `[@key]` in a chapter is an entry of `references.bib` (a problem);
3. an entry with no `x-metadata-checked` field, or with a `note` that says
   "unchecked", is reported as a warning: its authors, title and year were not
   checked against the source. An entry without `x-claim-checked` is only
   counted in one summary line: what the book says about it stays **recollected**.

With `--strict` (a warning for now, until every chapter has the section):

4. a chapter has a section `## Bibliography` that lists, one per line as
   `- [@key]`, exactly the keys the chapter cites in its text;
5. an entry of `references.bib` that no chapter cites;
6. a `(**recollected**: Author year)` mark that carries no `[@key]` (the paper may
   be missing from `references.bib`: add it only after checking it).
"""
import pathlib
import re
import sys

from chapters import CHAPTERS

BOOK = pathlib.Path(__file__).resolve().parent.parent
ROOT = BOOK.parent
BIB = ROOT / "references.bib"

KEY = r"[A-Za-z][A-Za-z0-9_:-]*"
GROUP = re.compile(r"\[(@[^\[\]]*)\]")
RECALLED = re.compile(r"\(\*\*recollected\*\*:[^()]*(?:\([^()]*\)[^()]*)*\)")


def parse_bib(path=BIB):
    """Return (entries, problems). entries maps key -> {field: value} (fields lower-case)."""
    entries, problems = {}, []
    text = path.read_text(encoding="utf-8")
    body = "\n".join(line for line in text.split("\n") if not line.lstrip().startswith("%"))
    for block in re.split(r"(?m)^(?=@)", body):
        if not block.startswith("@"):
            continue
        head = re.match(r"@(\w+)\s*\{\s*([^,\s]+)\s*,", block)
        if not head:
            problems.append(("references.bib: entry without a key", block[:40].strip()))
            continue
        kind, key = head.group(1).lower(), head.group(2)
        if key in entries:
            problems.append(("references.bib: key used twice", key))
        fields = {"@type": kind}
        for name, value in re.findall(r"(?m)^\s*([A-Za-z][\w-]*)\s*=\s*\{(.*)\}\s*,?\s*$", block):
            fields[name.lower()] = value
        entries[key] = fields
    return entries, problems


def prose_of(text):
    """The chapter text without fenced blocks and backtick spans."""
    text = re.sub(r"```.*?```", "", text, flags=re.S)
    return re.sub(r"`[^`\n]*`", "", text)


def citations(text):
    """Every key cited in `text`, in order, with repeats; and the malformed groups."""
    keys, bad = [], []
    for group in GROUP.findall(prose_of(text)):
        for item in group.split(";"):
            match = re.match(r"\s*-?@(" + KEY + r")\s*(?:,.*)?$", item, flags=re.S)
            if match:
                keys.append(match.group(1))
            else:
                bad.append(group[:60])
    return keys, bad


def split_bibliography(text):
    """(text before the Bibliography section, its lines or None). The section ends at the navigation line."""
    match = re.search(r"(?m)^## Bibliography\s*$", text)
    if not match:
        return text, None
    after = text[match.end():]
    lines = []
    for line in after.split("\n"):
        if line.startswith(("Previous:", "Next:")) or line.startswith("## "):
            break
        lines.append(line)
    return text[:match.start()], lines


def check_chapter(chapter, entries, strict=False):
    """Return (problems, warnings, cited_keys) for one chapter file."""
    problems, warnings = [], []
    text = chapter.read_text(encoding="utf-8")
    main_text, section = split_bibliography(text)
    keys, bad = citations(main_text)
    for group in bad:
        problems.append(("citation not of the form [@key]", "[" + group + "]"))
    for key in sorted(set(keys)):
        if key not in entries:
            problems.append(("citation has no entry in references.bib", "@" + key))
    if strict:
        if section is None:
            warnings.append(("no '## Bibliography' section", ""))
        else:
            listed, listed_bad = citations("\n".join(section))
            for group in listed_bad:
                warnings.append(("Bibliography line not of the form '- [@key]'", "[" + group + "]"))
            for key in sorted(set(listed) - set(keys)):
                warnings.append(("in the Bibliography but not cited in the text", "@" + key))
            for key in sorted(set(keys) - set(listed)):
                warnings.append(("cited in the text but not in the Bibliography", "@" + key))
            for key in sorted(set(listed) - set(entries)):
                problems.append(("Bibliography lists a key not in references.bib", "@" + key))
        for mark in RECALLED.findall(main_text):
            if "@" not in mark:
                warnings.append(("recollected mark without [@key]", mark[:70]))
    return problems, warnings, set(keys) | (set(citations("\n".join(section))[0]) if section else set())


def check_entries(entries):
    """Warnings about how far each entry has been checked."""
    warnings = []
    for key, fields in sorted(entries.items()):
        if "x-metadata-checked" not in fields or re.search(r"\bunchecked\b", fields.get("note", ""), flags=re.I):
            warnings.append(("references.bib: entry not checked against its source", key))
        for name in ("title", "author", "year"):
            if name not in fields:
                warnings.append(("references.bib: entry has no " + name, key))
    return warnings


def chapter_files(wanted=()):
    wanted = {number.zfill(2) for number in wanted}
    return [
        BOOK / name for number, name in CHAPTERS
        if number != 0 and (not wanted or str(number).zfill(2) in wanted)
    ]


def run(wanted=(), strict=False, out=print):
    """Print the findings, return the number of problems."""
    entries, total_problems = parse_bib()
    problems = list(total_problems)
    for kind, detail in problems:
        out(f"PROBLEM  references.bib: {kind}: {detail}")
    for kind, detail in check_entries(entries):
        out(f"warning  {kind}: {detail}")
    claims = sorted(key for key, fields in entries.items() if "x-claim-checked" not in fields)
    out(f"info     references.bib: {len(entries)} entries, {len(claims)} without x-claim-checked "
        "(what the book says about them stays recollected)")
    cited, count = set(), len(problems)
    chapters = chapter_files(wanted)
    for chapter in chapters:
        chapter_problems, warnings, keys = check_chapter(chapter, entries, strict)
        cited |= keys
        count += len(chapter_problems)
        for kind, detail in chapter_problems:
            out(f"PROBLEM  {chapter.relative_to(BOOK).as_posix()}: {kind}: {detail}")
        for kind, detail in warnings:
            out(f"warning  {chapter.relative_to(BOOK).as_posix()}: {kind}" + (f": {detail}" if detail else ""))
    if strict and not wanted:
        for key in sorted(set(entries) - cited):
            out(f"warning  references.bib: entry cited by no chapter: {key}")
    return count


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    args = sys.argv[1:]
    strict = "--strict" in args
    count = run([arg for arg in args if arg != "--strict"], strict)
    print("bibliography problems:", count)
    sys.exit(1 if count else 0)


if __name__ == "__main__":
    main()
