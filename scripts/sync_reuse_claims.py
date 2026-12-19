"""Check, and update, the claims in the book about how often a theorem is used.

    python scripts/sync_reuse_claims.py --check   # exit 1 when a claim is stale
    python scripts/sync_reuse_claims.py --write   # rewrite the stale claims

A page marks a claim with two comment lines around it:

    <!-- reuse:begin theorem_name -->
    This is the most reused theorem in the repository. ...
    <!-- reuse:end -->

The text between them is made here, from the index of scripts/find_theorem.py (which parses the Lean sources
and needs no build): how many places use the theorem, in how many files other than its own, and how it ranks
among the theorems by the number of other files that use it. Nobody edits that text by hand; a stale one is
reported as stale, and `--write` puts the current one. The sentences around the markers are written by hand.

CI runs `--check`. The text between the markers does not count for the page hash of
scripts/rules_of_thumb.py, since a count changes without a rule changing. Only the standard library is needed.
"""

import argparse
import re
import sys
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

import find_theorem  # noqa: E402

CLAIM = re.compile(r"(<!-- reuse:begin (\w+) -->\n)(.*?)(\n<!-- reuse:end -->)", re.DOTALL)
WORDS = ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve",
         "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen", "twenty"]


def get_number(count: int, capital: bool = False) -> str:
    word = WORDS[count] if count < len(WORDS) else str(count)
    return word.capitalize() if capital else word


def get_counts(index: "find_theorem.Index") -> dict[str, tuple[int, int, int]]:
    """For each theorem: (places that use it, files other than its own that use it, rank by those files)."""
    declarations = index.declarations
    counts = {}
    for declaration in declarations:
        if not declaration.is_theorem:
            continue
        users = [declarations[i] for i in declaration.used_by]
        other_files = {user.file.path for user in users} - {declaration.file.path}
        counts[declaration.name] = (len(users), len(other_files))
    files = sorted((other for _, other in counts.values()), reverse=True)
    return {name: (users, other, 1 + sum(1 for value in files if value > other)) for name, (users, other) in counts.items()}


def get_claim(name: str, counts: dict[str, tuple[int, int, int]]) -> str:
    users, other, rank = counts[name]
    most_other_than_this = max((u for n, (u, o, r) in counts.items() if n != name and r == 1), default=0)
    plural_files = "file" if other == 1 else "files"
    plural_places = "place" if users == 1 else "places"
    if users == 0:
        return "No other theorem uses it."
    called = f"{get_number(other, True)} other {plural_files} call it, in {users} {plural_places}"
    if rank == 1 and sum(1 for _, o, r in counts.values() if r == 1) == 1:
        runner_up = max(u for n, (u, o, r) in counts.items() if n != name)
        return f"This is the most reused theorem in the repository. {called}, and the next most used theorem is called in {runner_up}."
    return f"{called}."


def get_pages() -> list[Path]:
    return sorted(path for path in (REPOSITORY / "book").rglob("*.md") if "build" not in path.parts)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true", help="exit 1 when a claim is stale")
    mode.add_argument("--write", action="store_true", help="rewrite the stale claims")
    arguments = parser.parse_args()
    counts = get_counts(find_theorem.build_index())
    stale = 0
    claims = 0
    for path in get_pages():
        raw = path.read_bytes().decode("utf-8")
        newline = "\r\n" if "\r\n" in raw else "\n"
        text = raw.replace("\r\n", "\n")
        if "reuse:begin" not in text:
            continue

        def replace(match: re.Match) -> str:
            nonlocal stale, claims
            claims += 1
            name = match.group(2)
            if name not in counts:
                print(f"{path.relative_to(REPOSITORY).as_posix()}: no theorem named {name}")
                stale += 1
                return match.group(0)
            current = get_claim(name, counts)
            if match.group(3) != current:
                stale += 1
                print(f"{path.relative_to(REPOSITORY).as_posix()}: stale claim about {name}\n  now:  {current}\n  page: {match.group(3)}")
            return match.group(1) + current + match.group(4)

        written = CLAIM.sub(replace, text)
        if arguments.write and written != text:
            path.write_bytes(written.replace("\n", newline).encode("utf-8"))
    if arguments.check:
        print(f"{claims} reuse claim(s), {stale} stale")
        return 1 if stale else 0
    print(f"{claims} reuse claim(s) checked, {stale} rewritten")
    return 0


if __name__ == "__main__":
    sys.exit(main())
