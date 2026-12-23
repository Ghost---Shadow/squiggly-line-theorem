"""The list of theorems not yet checked by Fable, and the mark itself.

A theorem written in the Sonnet pass over `progress/PROGRESS.md` is read a second time by a Fable
session: does the Lean statement say what the plain-English claim says, is the proof free of tricks,
and do the page and the glossary use it as it is.

    python scripts/fable_check.py list                 # the theorems not yet checked, file by file
    python scripts/fable_check.py list --count         # only how many
    python scripts/fable_check.py record NAME passed
    python scripts/fable_check.py record NAME rejected --reason "the hypothesis is never satisfied"

**How the list is made.** A theorem is new when the working tree has it and the commit before the pass
(`BASELINE`, or `--since`) has no theorem of the same qualified name. It is not yet checked when it is
new and `scripts/fable_checked.tsv` has no row for it with the statement it has now.

**Where the mark is kept.** The mark is not written anywhere: it is the absence of a row in
`scripts/fable_checked.tsv`. A row holds the name, a hash of the statement, the verdict, the date and the
reason. A statement that changes after its row was written is unchecked again. The Lean sources are not
touched, so restyling a proof keeps its row. A rejected theorem stays in the file as `rejected`: the item
of `progress/PROGRESS.md` it came from goes back to unticked, with the reason.

Only the standard library and git are needed.
"""

import argparse
import datetime
import hashlib
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import find_theorem  # noqa: E402

BASELINE = "20c52bd"   # the last commit before the first wave of the Sonnet pass
CHECKED_FILE = find_theorem.ROOT / "scripts" / "fable_checked.tsv"
COLUMNS = "name\tstatement_hash\tverdict\tdate\treason"


class Snapshot:
    """A Lean file as it was at a commit, with the parts of `Path` that the parser reads."""

    def __init__(self, path: Path, text: str):
        self.path, self.text = path, text
        self.parent, self.parents = path.parent, path.parents

    def relative_to(self, other: Path):
        return self.path.relative_to(other)

    def read_text(self, encoding: str = "utf-8") -> str:
        return self.text


def run_git(*arguments: str) -> str:
    return subprocess.run(["git", "-C", str(find_theorem.ROOT), *arguments], capture_output=True,
                          check=True, encoding="utf-8").stdout


def theorem_names_at(commit: str) -> set[str]:
    names = set()
    for relative in run_git("ls-tree", "-r", "--name-only", commit, "--", "book").splitlines():
        if relative.endswith(".lean"):
            path = find_theorem.ROOT / relative
            source = find_theorem.parse_source_file(Snapshot(path, run_git("show", f"{commit}:{relative}")))
            names.update(d.display for d in source.declarations if d.is_theorem)
    return names


def current_theorems() -> dict:
    theorems = {}
    for path in find_theorem.lean_paths(False):
        for declaration in find_theorem.parse_source_file(path).declarations:
            if declaration.is_theorem:
                theorems[declaration.display] = declaration
    return theorems


def statement_hash(declaration) -> str:
    return hashlib.sha256(" ".join(declaration.statement.split()).encode("utf-8")).hexdigest()[:12]


def read_rows() -> dict[str, list[str]]:
    if not CHECKED_FILE.exists():
        return {}
    rows = [line.split("\t") for line in CHECKED_FILE.read_text(encoding="utf-8").splitlines()[1:] if line]
    return {row[0]: row for row in rows}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    commands = parser.add_subparsers(dest="command", required=True)
    listing = commands.add_parser("list", help="the new theorems with no verdict")
    listing.add_argument("--since", default=BASELINE, help="the commit before the pass")
    listing.add_argument("--count", action="store_true", help="print only the number")
    record = commands.add_parser("record", help="write the verdict on one theorem")
    record.add_argument("name")
    record.add_argument("verdict", choices=("passed", "rejected"))
    record.add_argument("--reason", default="")
    arguments = parser.parse_args()
    theorems = current_theorems()
    rows = read_rows()

    if arguments.command == "record":
        if arguments.name not in theorems:
            parser.error(f"no theorem named {arguments.name}")
        if arguments.verdict == "rejected" and not arguments.reason:
            parser.error("a rejected theorem needs --reason")
        rows[arguments.name] = [arguments.name, statement_hash(theorems[arguments.name]), arguments.verdict,
                                datetime.date.today().isoformat(), " ".join(arguments.reason.split())]
        body = "".join("\t".join(rows[name]) + "\n" for name in sorted(rows))
        CHECKED_FILE.write_text(COLUMNS + "\n" + body, encoding="utf-8", newline="\n")
        return 0

    old = theorem_names_at(arguments.since)
    unchecked = [d for name, d in theorems.items()
                 if name not in old and (name not in rows or rows[name][1] != statement_hash(d))]
    if not arguments.count:
        for declaration in sorted(unchecked, key=lambda d: (d.path, d.line)):
            print(f"{declaration.path}:{declaration.line}\t{declaration.display}")
    print(f"{len(unchecked)} theorems not yet checked by Fable (new since {arguments.since})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
