"""Make the copies inside the Claude skill `training-rules-of-thumb` from the two pages of the rules of thumb.

    python scripts/make_rules_skill.py --write   # write the three copies
    python scripts/make_rules_skill.py --check   # exit 1 when a copy is out of date, or the skill is incomplete

What is written by hand, and what is made from it:

- `book/rules-of-thumb/the-checklist/README.md` (the checklist of 93 rules) and `book/rules-of-thumb/formulas/README.md`
  (the formulas, with their Python) are written by hand. They are the source.
- `.claude/skills/training-rules-of-thumb/SKILL.md` and `scripts/calculate.py` in that folder are also
  written by hand. This script does not touch them.
- This script writes the rest of the skill folder:
    references/checklist.md   a copy of the checklist
    references/formulas.md    a copy of the formulas page
    scripts/formulas.py       the Python blocks of the formulas page, joined in order, unchanged

The skill is meant to be copied into another repository, so a link in a copy that would break there is
rewritten. A relative link (`../one-factor.md`, `../notes/...`, `../../scripts/...`, `widget/`,
`inverted-index.md`) becomes the page on GitHub, `blob/main/...` for a file and `tree/main/...` for a
folder. The address comes from `git remote get-url origin` (only `origin`). A link between the two pages
(`README.md`, `formulas.md`) points at the other copy in `references/`. Links inside code blocks are left
alone.

The check fails when
- a copy is not what `--write` would write (the message names the file);
- `SKILL.md` is missing, or its frontmatter has no `name` or no `description`, or the name is not the
  name of the folder;
- the number of groups listed in `SKILL.md` (lines that start with `- **N. `) is not the number of
  `## N.` sections of the checklist.

Run `--write` after a change to either page, and commit the copies with it. Only the standard library
is needed.
"""

import argparse
import posixpath
import re
import subprocess
import sys
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parent.parent
SOURCE_FOLDER = REPOSITORY / "book" / "rules-of-thumb"
CHECKLIST = SOURCE_FOLDER / "the-checklist" / "README.md"
FORMULAS = SOURCE_FOLDER / "formulas" / "README.md"

SKILL_NAME = "training-rules-of-thumb"
SKILL = REPOSITORY / ".claude" / "skills" / SKILL_NAME
SKILL_PAGE = SKILL / "SKILL.md"
CHECKLIST_COPY = SKILL / "references" / "checklist.md"
FORMULAS_COPY = SKILL / "references" / "formulas.md"
CODE_COPY = SKILL / "scripts" / "formulas.py"

BRANCH = "main"
SOURCE_PREFIX = "book/rules-of-thumb"   # the part folder; each page is in a folder of its own, and its links start there
OTHER_COPY = {"../the-checklist/README.md": "checklist.md", "../formulas/README.md": "formulas.md"}

LINK = re.compile(r"\]\(([^)\s]+)\)")
FENCE = re.compile(r"^```")
CODE_BLOCK = re.compile(r"^```python\n(.*?)^```", re.DOTALL | re.MULTILINE)
GROUP_SECTION = re.compile(r"^## \d+\. ", re.MULTILINE)
GROUP_LINE = re.compile(r"^- \*\*\d+\. ", re.MULTILINE)


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8").replace("\r\n", "\n")


def get_github_address() -> str:
    """The address of the repository on GitHub, from the `origin` remote."""
    result = subprocess.run(["git", "remote", "get-url", "origin"], cwd=REPOSITORY,
                            capture_output=True, text=True)
    if result.returncode != 0:
        raise SystemExit("make_rules_skill: cannot read the `origin` remote: " + result.stderr.strip())
    remote = result.stdout.strip()
    match = (re.match(r"^[\w.-]+@([^:]+):(.+)$", remote)                # git@github.com:owner/name.git
             or re.match(r"^(?:ssh|https?|git)://(?:[^@/]+@)?([^/]+)/(.+)$", remote))
    if not match:
        raise SystemExit("make_rules_skill: cannot read the address of the `origin` remote: " + remote)
    host, path = match.groups()
    return "https://" + host + "/" + re.sub(r"\.git$", "", path).strip("/")


def rewrite_target(target: str, github: str) -> str:
    """One link target of a page in `book/rules-of-thumb/`, as it should read in the copy."""
    if re.match(r"^([a-z]+:|#)", target):
        return target
    path, anchor = (target.split("#", 1) + [""])[:2]
    anchor = "#" + anchor if anchor else ""
    if path in OTHER_COPY:
        return OTHER_COPY[path] + anchor
    resolved = posixpath.normpath(posixpath.join(SOURCE_PREFIX, "the-checklist", path))
    kind = "tree" if path.endswith("/") or (REPOSITORY / resolved).is_dir() else "blob"
    return f"{github}/{kind}/{BRANCH}/{resolved}{anchor}"


def rewrite_links(text: str, github: str) -> str:
    """Rewrite the links outside fenced code blocks."""
    lines = []
    in_code = False
    for line in text.split("\n"):
        if FENCE.match(line):
            in_code = not in_code
        elif not in_code:
            line = LINK.sub(lambda match: "](" + rewrite_target(match.group(1), github) + ")", line)
        lines.append(line)
    return "\n".join(lines)


def get_python_code(text: str) -> str:
    blocks = [block.rstrip("\n") for block in CODE_BLOCK.findall(text)]
    return "\n\n".join(blocks) + "\n"


def get_copies() -> dict[Path, str]:
    """Each file this script writes, and what its text is."""
    github = get_github_address()
    formulas = read_text(FORMULAS)
    return {
        CHECKLIST_COPY: rewrite_links(read_text(CHECKLIST), github),
        FORMULAS_COPY: rewrite_links(formulas, github),
        CODE_COPY: get_python_code(formulas),
    }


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


def get_problems() -> list[str]:
    problems = []
    for path, text in get_copies().items():
        name = path.relative_to(REPOSITORY).as_posix()
        if not path.exists():
            problems.append(f"{name}: missing; run --write")
        elif read_text(path) != text:
            problems.append(f"{name}: out of date; run --write")
    skill_name = SKILL_PAGE.relative_to(REPOSITORY).as_posix()
    if not SKILL_PAGE.exists():
        problems.append(f"{skill_name}: missing (it is written by hand)")
        return problems
    skill_text = read_text(SKILL_PAGE)
    frontmatter = get_frontmatter(skill_text)
    for key in ("name", "description"):
        if not frontmatter.get(key):
            problems.append(f"{skill_name}: the frontmatter has no `{key}`")
    if frontmatter.get("name") and frontmatter["name"] != SKILL_NAME:
        problems.append(f"{skill_name}: the name is `{frontmatter['name']}`, the folder is `{SKILL_NAME}`")
    listed = len(GROUP_LINE.findall(skill_text))
    sections = len(GROUP_SECTION.findall(read_text(CHECKLIST)))
    if listed != sections:
        problems.append(f"{skill_name}: lists {listed} groups, the checklist has {sections} (`## N.` sections)")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--write", action="store_true", help="write the three copies")
    mode.add_argument("--check", action="store_true", help="exit 1 when a copy is out of date or the skill is incomplete")
    arguments = parser.parse_args()
    if arguments.write:
        for path, text in get_copies().items():
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8", newline="\n")
            print("wrote", path.relative_to(REPOSITORY).as_posix())
        return 0
    problems = get_problems()
    for problem in problems:
        print(problem)
    if problems:
        return 1
    print("the skill training-rules-of-thumb is up to date")
    return 0


if __name__ == "__main__":
    sys.exit(main())
