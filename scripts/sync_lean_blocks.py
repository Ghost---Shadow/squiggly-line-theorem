"""Check, and update, the Lean statements quoted in the Markdown files.

    python scripts/sync_lean_blocks.py                 # report; exit 1 when a quote is out of date
    python scripts/sync_lean_blocks.py --write         # rewrite the quotes that are out of date
    python scripts/sync_lean_blocks.py book/notes --write --complete   # also fill in partial quotes
    python scripts/sync_lean_blocks.py book/notes/networks --write   # only files under a path
    python scripts/sync_lean_blocks.py --list          # every quote found, with its verdict

A quote is a declaration inside a ```lean block: it starts at a line such as
`theorem name` or `def NAME` and runs to the next declaration, the next
`/--` comment or the end of the block. The tool looks the name up in the Lean
sources (an old name is followed through book/notes/lean/RENAMES-theorems.txt) and
compares the quote with the source, line by line.

What scripts/check_docs_lean.py and book/tools/check_book.py already check is
weaker: that every quoted line is a whole line of *some* Lean file. A quote
that dropped a hypothesis, or that kept a line which now belongs to another
theorem, passes there. Here the quote must be the current text of the one
declaration it names, in one of three forms:

    statement   up to the `:=` that starts the proof or body, when that `:=`
                is on a line of its own
    opener      through the end of the line that holds that `:=` (`:= by`);
                the usual form, because a quote is made of whole source lines
    whole       the whole declaration, proof or body included

`--write` keeps the form the quote had. book/WRITING.md lets a chapter quote
a run of whole lines of a long statement and say in words what it left out, so
a partial quote is reported and left alone: it does not fail the check, and
`--write` fills it in only with `--complete`. The verdicts:

    current     the quote is the source
    stale       a quoted line is not a line of the declaration any more
    partial     every quoted line is in the declaration, in order, but lines are
                left out (allowed when the text says so; not a failure)
    renamed     the name is an old one; `--write` puts the new name and text
    unknown     no declaration of that name (a problem; never rewritten)
    skipped     the quote has an elision (`...`) or is in a file nobody edits
                (book/proposals/, book/notes/theorem-index.md)

This is tooling: it reads the sources each run and needs no Lean build.
"""
import argparse
import dataclasses
import importlib.util
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

spec = importlib.util.spec_from_file_location("find_theorem", ROOT / "scripts" / "find_theorem.py")
find_theorem = importlib.util.module_from_spec(spec)
sys.modules["find_theorem"] = find_theorem
spec.loader.exec_module(find_theorem)

KEYWORDS = "theorem|lemma|def|abbrev|structure|class|instance|inductive"
QUOTE_START = re.compile(
    r"^\s*(?:@\[[^\]]*\]\s*)?(?:(?:private|protected|noncomputable|nonrec|unsafe|partial)\s+)*"
    rf"(?P<keyword>{KEYWORDS})\s+(?P<name>[^\s:({{\[⦃]+)"
)
ATTRIBUTE_LINE = re.compile(r"^\s*@\[[^\]]*\]\s*$")
ELISION = re.compile(r"^\s*(\.\.\.|…|⋯|-- \.\.\.|-- …)\s*$")
NEVER_WRITTEN = ("book/proposals/", "book/notes/theorem-index.md")
FENCE = re.compile(r"^(?P<indent>[ \t>]*)```(?P<language>\w*)\s*$")


@dataclasses.dataclass
class Quote:
    path: str
    first_line: int  # zero-based index into the file's lines
    last_line: int  # inclusive
    indent: str
    keyword: str
    name: str
    lines: list[str]  # without the block's indent, right-stripped
    verdict: str = ""
    detail: str = ""
    replacement: list[str] | None = None


def markdown_paths(wanted: list[pathlib.Path]) -> list[pathlib.Path]:
    """Every tracked Markdown file, or those under the wanted paths."""
    listed = subprocess.run(
        ["git", "ls-files", "-co", "--exclude-standard", "*.md"],
        cwd=ROOT, capture_output=True, text=True, encoding="utf-8", check=True,
    ).stdout.split("\n")
    paths = [ROOT / name for name in listed if name and (ROOT / name).is_file()]
    if wanted:
        paths = [
            path for path in paths
            if any(folder == path or folder in path.parents for folder in wanted)
        ]
    return sorted(paths)


def find_quotes(relative: str, lines: list[str]) -> list[Quote]:
    """The declarations quoted in the ```lean blocks of one file."""
    quotes: list[Quote] = []
    index = 0
    while index < len(lines):
        opening = FENCE.match(lines[index])
        if not opening or opening.group("language") != "lean":
            index += 1
            continue
        indent = opening.group("indent")
        closing = index + 1
        while closing < len(lines) and lines[closing].strip(" \t>") != "```":
            closing += 1
        body = range(index + 1, closing)
        starts = []
        for line_index in body:
            text = lines[line_index][len(indent):] if lines[line_index].startswith(indent) else lines[line_index]
            match = QUOTE_START.match(text)
            if match and not text[:1].isspace():
                starts.append((line_index, match))
        for position, (line_index, match) in enumerate(starts):
            first = line_index
            if first - 1 in body and ATTRIBUTE_LINE.match(lines[first - 1][len(indent):]):
                first -= 1
            stop = starts[position + 1][0] if position + 1 < len(starts) else closing
            last = first
            for candidate in range(first, stop):
                text = lines[candidate][len(indent):] if lines[candidate].startswith(indent) else lines[candidate]
                if candidate > line_index and (text.startswith("/--") or text.startswith("/-!")):
                    break
                if candidate > line_index and ATTRIBUTE_LINE.match(text) and candidate + 1 == stop:
                    break
                if text.strip():
                    last = candidate
            quoted = [
                (lines[k][len(indent):] if lines[k].startswith(indent) else lines[k]).rstrip()
                for k in range(first, last + 1)
            ]
            quotes.append(Quote(relative, first, last, indent, match.group("keyword"),
                                match.group("name"), quoted))
        index = closing + 1
    return quotes


def source_forms(declaration, file_lines: dict[str, list[str]]) -> dict[str, list[str]]:
    """The three forms of a declaration's source text, as lists of lines."""
    lines = file_lines[declaration.path]
    whole = [line.rstrip() for line in lines[declaration.line - 1:declaration.end_line]]
    text = "\n".join(whole)
    start = text.find(declaration.statement)
    if start < 0:  # the statement was cut out of the same text, so this should not happen
        return {"whole": whole}
    statement_end = start + len(declaration.statement)
    statement = text[:statement_end].split("\n")
    rest = text[statement_end:]
    if not rest.strip():
        return {"statement": statement, "opener": statement, "whole": whole}
    opener_end = text.find("\n", statement_end + len(rest) - len(rest.lstrip()))
    opener = (text if opener_end < 0 else text[:opener_end]).split("\n")
    if not rest.startswith("\n"):
        # The `:=` is on the statement's last line. A quote must be made of whole
        # source lines (check_docs_lean.py), so the statement form is the opener.
        statement = opener
    return {"statement": statement, "opener": opener, "whole": whole}


def without_attribute_lines(lines: list[str]) -> list[str]:
    kept = list(lines)
    while kept and ATTRIBUTE_LINE.match(kept[0]):
        kept = kept[1:]
    return kept


def form_of(quote: Quote) -> str:
    """Which of the three forms a quote was written in."""
    text = "\n".join(quote.lines)
    masked, _spans = find_theorem.mask_comments_and_strings(text)
    statement_end, proof_start = find_theorem.split_declaration(masked, quote.keyword)
    if statement_end >= len(masked.rstrip()):
        return "statement"
    after = text[proof_start:]
    if "\n" not in after.strip("\n") or not after.strip():
        return "opener"
    return "whole"


def is_subsequence(short: list[str], long: list[str]) -> bool:
    position = 0
    for line in short:
        while position < len(long) and long[position].strip() != line.strip():
            position += 1
        if position == len(long):
            return False
        position += 1
    return True


def judge(quote: Quote, index, file_lines: dict[str, list[str]]) -> None:
    """Set the verdict of one quote, and its replacement when it has one."""
    if any(quote.path.startswith(prefix) or quote.path == prefix for prefix in NEVER_WRITTEN):
        quote.verdict, quote.detail = "skipped", "a file nobody edits"
        return
    if any(ELISION.match(line) for line in quote.lines):
        quote.verdict, quote.detail = "skipped", "the quote has an elision"
        return
    name = quote.name[len("_root_."):] if quote.name.startswith("_root_.") else quote.name
    candidates = [
        declaration for declaration in index.declarations
        if declaration.qualified == name or declaration.qualified.endswith("." + name)
    ]
    renamed = False
    if not candidates:
        candidates = find_theorem.follow_rename(index, name)
        renamed = bool(candidates)
    if not candidates:
        quote.verdict, quote.detail = "unknown", f"no declaration named {name}"
        return
    has_attribute = bool(ATTRIBUTE_LINE.match(quote.lines[0]))
    wanted_form = form_of(quote)
    best = None
    for declaration in candidates:
        forms = source_forms(declaration, file_lines)
        variants = {}
        for form, lines in forms.items():
            variants[form] = lines if has_attribute else without_attribute_lines(lines)
        if not renamed and any(quote.lines == lines for lines in variants.values()):
            quote.verdict = "current"
            return
        best = best or (declaration, variants)
    declaration, variants = best
    replacement = variants.get(wanted_form) or variants["whole"]
    quote.replacement = replacement
    where = f"{declaration.path}:{declaration.line}"
    if renamed:
        quote.verdict, quote.detail = "renamed", f"now {declaration.name} ({where})"
        return
    whole = variants["whole"]
    source_set = {line.strip() for line in whole}
    foreign = [line for line in quote.lines if line.strip() and line.strip() not in source_set]
    if foreign:
        quote.verdict = "stale"
        quote.detail = f"not in {where}: {foreign[0].strip()[:90]}"
    elif is_subsequence([line for line in quote.lines if line.strip()], whole):
        missing = [line for line in replacement if line.strip() and line.strip() not in
                   {quoted.strip() for quoted in quote.lines}]
        quote.verdict = "partial"
        quote.detail = (f"leaves out, from {where}: {missing[0].strip()[:90]}" if missing
                        else f"differs from {where} only in layout")
    else:
        quote.verdict, quote.detail = "stale", f"the lines are in another order than in {where}"


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")  # a Windows console may not be UTF-8
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("paths", nargs="*", help="only Markdown files under these paths")
    parser.add_argument("--write", action="store_true", help="rewrite the quotes that are out of date")
    parser.add_argument("--complete", action="store_true",
                        help="with --write: also fill in the partial quotes")
    parser.add_argument("--list", action="store_true", help="print every quote, current ones too")
    args = parser.parse_args()

    index = find_theorem.build_index()
    file_lines = {
        path: (ROOT / path).read_text(encoding="utf-8").replace("\r\n", "\n").split("\n")
        for path in index.files
    }
    counts: dict[str, int] = {}
    rewritten_files = 0
    for path in markdown_paths([(ROOT / argument).resolve() for argument in args.paths]):
        relative = path.relative_to(ROOT).as_posix()
        raw = path.read_bytes().decode("utf-8")
        newline = "\r\n" if "\r\n" in raw else "\n"
        lines = raw.replace("\r\n", "\n").split("\n")
        quotes = find_quotes(relative, lines)
        for quote in quotes:
            judge(quote, index, file_lines)
            counts[quote.verdict] = counts.get(quote.verdict, 0) + 1
            if args.list or quote.verdict not in ("current", "skipped"):
                detail = f": {quote.detail}" if quote.detail else ""
                print(f"{quote.verdict:8} {relative}:{quote.first_line + 1}: {quote.name}{detail}")
        if not args.write:
            continue
        changed = False
        for quote in sorted(quotes, key=lambda item: item.first_line, reverse=True):
            rewritable = ("stale", "renamed", "partial") if args.complete else ("stale", "renamed")
            if quote.verdict in rewritable and quote.replacement is not None:
                new_lines = [(quote.indent + line).rstrip() if line else quote.indent.rstrip()
                             for line in quote.replacement]
                lines[quote.first_line:quote.last_line + 1] = new_lines
                changed = True
        if changed:
            path.write_bytes("\n".join(lines).replace("\n", newline).encode("utf-8"))
            rewritten_files += 1
            print(f"rewrote  {relative}")

    summary = ", ".join(f"{count} {verdict}" for verdict, count in sorted(counts.items()))
    print(f"quotes: {summary or 'none'}")
    out_of_date = sum(counts.get(verdict, 0) for verdict in ("stale", "renamed", "unknown"))
    if args.write:
        print(f"files rewritten: {rewritten_files}")
        return 1 if counts.get("unknown") else 0
    return 1 if out_of_date else 0


if __name__ == "__main__":
    sys.exit(main())
