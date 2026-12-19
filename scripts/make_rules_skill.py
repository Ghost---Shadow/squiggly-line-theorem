"""Check the Claude skill `training-rules-of-thumb`, which is the folder `book/rules-of-thumb/` itself, and
write the one generated file in it.

    python scripts/make_rules_skill.py --write                  # write scripts/formulas.py, and the version of SKILL.md
    python scripts/make_rules_skill.py --write --version 0.9.0  # the same, for a release that is about to be tagged
    python scripts/make_rules_skill.py --check                  # exit 1 when it is out of date, or the skill is incomplete

There is one copy of the rules. The folder `book/rules-of-thumb/` is a part of the book and a skill at the
same time:

    SKILL.md                      written by hand: how to work through the rules, and which page to read
    the-checklist/README.md       written by hand: the general rules, for any network
    <kind-of-model>/README.md     written by hand: the rules of one kind of model (attention, convolution, ...)
    formulas/README.md            written by hand: the formulas, with their Python
    scripts/calculate.py          written by hand: a command-line tool around the formulas
    scripts/formulas.py           made by this script: the Python blocks of the formulas page, joined in order
    inverted-index/README.md      made by scripts/rules_of_thumb.py

To use the skill, copy the folder to `.claude/skills/training-rules-of-thumb/` (README.md says how).

The check fails when
- `scripts/formulas.py` is not what `--write` would write;
- `SKILL.md` is missing, or its frontmatter has no `name` or no `description`;
- a rule page is not listed in the table of `SKILL.md`, or the table lists a page that does not exist;
- a rule is on a page that `SKILL.md` does not say it is on (the "Rules" column);
- the `.claude/skills/` folder holds a second copy of the skill;
- the version in the frontmatter of `SKILL.md` (`metadata: version`) is missing, or is older than the latest
  git tag. `--write` sets it to the latest tag (`git describe --tags --abbrev=0`, without the `v`). To release,
  run `--write --version <next>` and commit before tagging: a version newer than the latest tag is allowed, so
  the commit that is tagged passes. The check needs the tags: CI checks out with `fetch-depth: 0`.

Run `--write` after a change to the formulas page, and commit the file with it. Only the standard
library is needed.
"""

import argparse
import posixpath
import re
import subprocess
import sys
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parent.parent
SKILL = REPOSITORY / "book" / "rules-of-thumb"
SKILL_PAGE = SKILL / "SKILL.md"
FORMULAS = SKILL / "formulas" / "README.md"
CODE = SKILL / "scripts" / "formulas.py"
NOT_RULE_PAGES = ("formulas", "inverted-index", "widget")

CODE_BLOCK = re.compile(r"^```python\n(.*?)^```", re.DOTALL | re.MULTILINE)
RULE_LINE = re.compile(r"^- \[ \] \*\*([A-Z]+)([0-9]+)\.", re.MULTILINE)
TABLE_ROW = re.compile(r"^\| `([a-z-]+)/README\.md` \|[^|]*\| ([^|]*) \|$", re.MULTILINE)


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8").replace("\r\n", "\n")


def get_python_code(text: str) -> str:
    blocks = [block.rstrip("\n") for block in CODE_BLOCK.findall(text)]
    return "\n\n".join(blocks) + "\n"


def get_frontmatter(text: str) -> dict[str, str]:
    """The keys of the frontmatter of SKILL.md, each with its text (a folded or literal block is joined)."""
    match = re.match(r"^---\n(.*?)\n---\n", text, re.DOTALL)
    if not match:
        return {}
    keys: dict[str, str] = {}
    key = None
    for line in match.group(1).split("\n"):
        header = re.match(r"^([A-Za-z_-]+):\s*(.*)$", line)
        if header and not line.startswith(" "):
            key = header.group(1)
            keys[key] = header.group(2).strip()
        elif key and line.strip():
            keys[key] = (keys[key] + " " + line.strip()).strip()
    return {name: re.sub(r"^[>|][+-]?\s*", "", value) for name, value in keys.items()}


VERSION_LINE = re.compile(r'^  version: "?([0-9]+(?:\.[0-9]+)*)"?[ \t]*$', re.MULTILINE)


def get_latest_tag() -> str | None:
    """The latest git tag reachable from HEAD, without a leading `v` (`v0.8.0` -> `0.8.0`), or None."""
    result = subprocess.run(["git", "describe", "--tags", "--abbrev=0"], cwd=REPOSITORY, capture_output=True, text=True)
    if result.returncode != 0:
        return None
    return result.stdout.strip().removeprefix("v")


def get_version_of_skill(text: str) -> str | None:
    match = re.match(r"^---\n(.*?)\n---\n", text, re.DOTALL)
    found = VERSION_LINE.search(match.group(1)) if match else None
    return found.group(1) if found else None


def get_numbers(version: str) -> tuple[int, ...]:
    return tuple(int(part) for part in version.split("."))


def set_version_of_skill(text: str, version: str) -> str:
    """Put `metadata: version: "<version>"` into the frontmatter, replacing the old line."""
    if VERSION_LINE.search(text.split("\n---\n", 1)[0]):
        return VERSION_LINE.sub(f'  version: "{version}"', text, count=1)
    return text.replace("\n---\n", f'\nmetadata:\n  version: "{version}"\n---\n', 1)


def expand(rules_text: str) -> set[str]:
    """`A6, A8, A9, X1 to X8` or `D, S, O` -> the labels it names; a bare letter names the whole group."""
    labels = set()
    for first, last in re.findall(r"([A-Z]+[0-9]*)(?: to ([A-Z]+[0-9]+))?", rules_text):
        if last:
            letter = re.match(r"[A-Z]+", first).group(0)
            start = int(first[len(letter):])
            labels |= {f"{letter}{n}" for n in range(start, int(last[len(letter):]) + 1)}
        else:
            labels.add(first)
    return labels


def get_rules_of_page(path: Path) -> set[str]:
    return {letters + number for letters, number in RULE_LINE.findall(read_text(path))}


def get_problems() -> list[str]:
    problems = []
    if not CODE.exists():
        problems.append("book/rules-of-thumb/scripts/formulas.py: missing; run --write")
    elif read_text(CODE) != get_python_code(read_text(FORMULAS)):
        problems.append("book/rules-of-thumb/scripts/formulas.py: out of date; run --write")
    if not SKILL_PAGE.exists():
        problems.append("book/rules-of-thumb/SKILL.md: missing (it is written by hand)")
        return problems
    skill_text = read_text(SKILL_PAGE)
    frontmatter = get_frontmatter(skill_text)
    for key in ("name", "description"):
        if not frontmatter.get(key):
            problems.append(f"SKILL.md: the frontmatter has no `{key}`")
    pages = sorted(path.parent.name for path in SKILL.glob("*/README.md") if path.parent.name not in NOT_RULE_PAGES)
    table = {name: expand(rules) for name, rules in TABLE_ROW.findall(skill_text)}
    for name in pages:
        if name not in table:
            problems.append(f"SKILL.md: the table does not list the rule page {name}/README.md")
    for name in table:
        if name not in pages and name not in NOT_RULE_PAGES:
            problems.append(f"SKILL.md: the table lists {name}/README.md, which is not a rule page")
    for name in pages:
        named = table.get(name, set())
        for label in sorted(get_rules_of_page(SKILL / name / "README.md")):
            letters = re.match(r"[A-Z]+", label).group(0)
            if label not in named and letters not in named:
                problems.append(f"SKILL.md: the rule {label} is on {name}/README.md, which the table does not say")
    version, latest = get_version_of_skill(skill_text), get_latest_tag()
    if latest is None:
        problems.append("no git tag found: fetch the tags (CI: actions/checkout with fetch-depth: 0)")
    elif version is None:
        problems.append(f"SKILL.md: the frontmatter has no `metadata: version`; run --write (the latest tag is v{latest})")
    elif get_numbers(version) < get_numbers(latest):
        problems.append(f"SKILL.md: the version is {version}, the latest git tag is v{latest}; run --write")
    if (REPOSITORY / ".claude" / "skills" / "training-rules-of-thumb").exists():
        problems.append(".claude/skills/training-rules-of-thumb exists: a second copy of the skill; delete it")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true", help="write scripts/formulas.py and the version of SKILL.md")
    mode.add_argument("--check", action="store_true", help="exit 1 when it is out of date or the skill is incomplete")
    parser.add_argument("--version", help="with --write: the version for SKILL.md (default: the latest git tag), e.g. 0.9.0")
    arguments = parser.parse_args()
    if arguments.version and not arguments.write:
        parser.error("--version goes with --write")
    if arguments.write:
        version = (arguments.version or get_latest_tag() or "").removeprefix("v")
        if not re.fullmatch(r"[0-9]+(\.[0-9]+)*", version):
            parser.error("no version: there is no git tag, and --version was not given")
        skill_text = read_text(SKILL_PAGE)
        written = set_version_of_skill(skill_text, version)
        if written != skill_text:
            SKILL_PAGE.write_text(written, encoding="utf-8", newline="\n")
        print(f"book/rules-of-thumb/SKILL.md: version {version}")
        CODE.parent.mkdir(parents=True, exist_ok=True)
        CODE.write_text(get_python_code(read_text(FORMULAS)), encoding="utf-8", newline="\n")
        print("wrote", CODE.relative_to(REPOSITORY).as_posix())
        return 0
    problems = get_problems()
    for problem in problems:
        print(problem)
    if problems:
        return 1
    print("the skill book/rules-of-thumb is up to date")
    return 0


if __name__ == "__main__":
    sys.exit(main())
