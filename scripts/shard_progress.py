"""Move the ticked items of progress/PROGRESS.md to weekly files, so that it lists what is left to do.

`progress/progress-YYYYMMDD.md` holds the items that were ticked in the week that starts on that date. A week
starts on a Tuesday, the day the weekly proposals are dated (`book/proposals/`). In a weekly file the items
stand under the headings they had in PROGRESS.md. They still count for the progress bar and the burn-down
chart: `scripts/readme_progress.py` reads PROGRESS.md and the weekly files together.

A section of PROGRESS.md that has no open item left is moved whole, with its text, to the weekly file of the
day it was emptied. The checklist and the weekly files are in one folder, so a moved line keeps its links.

    python scripts/shard_progress.py --write                  # after ticking items: move them to this week's file
    python scripts/shard_progress.py --check                  # fail when PROGRESS.md holds a ticked item
    python scripts/shard_progress.py --write --from-history   # date each item by the commit that first ticked it

`--from-history` was used once, on 23 Dec 2026, to split the list as it stood. A line that was reworded after
it was ticked gets the date of the rewording.
"""

import re
import subprocess
import sys
from datetime import date, datetime, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DONE_FOLDER = ROOT / "progress"
CHECKLIST = DONE_FOLDER / "PROGRESS.md"
TICKED = re.compile(r"^- \[x\] ")
OPEN = re.compile(r"^- \[ \] ")
HEADING = re.compile(r"^(#{2,3}) (.*)$")
# Sections that are about the list itself and stay in PROGRESS.md whatever they hold.
KEPT_SECTIONS = {"What every chapter has", "Burn-down", "Done"}
DONE_BLOCK = re.compile(r"(<!-- done:start -->\n).*?(<!-- done:end -->)", re.S)
WEEK_STARTS_ON = 1  # Tuesday (Monday is 0)
# A link relative to the root of the repository, as PROGRESS.md writes it.
RELATIVE_LINK = re.compile(r"\]\((?!https?:|mailto:|#|/|\.\./|progress-\d|PROGRESS\.md)([^)\s]+)\)")


def relink(line: str) -> str:
    """A line of the checklist for a weekly file. Both are in the folder `progress/` since 23 Dec 2026, so the
    line is kept as it is. With `--from-history` a line may come from a commit in which the checklist was
    at the root; such a line has no `../` in its links, and gets it here."""
    return RELATIVE_LINK.sub(lambda match: f"](../{match.group(1)})", line)


def get_week_start(day: date) -> date:
    return day - timedelta(days=(day.weekday() - WEEK_STARTS_ON) % 7)


def run_git(*arguments: str) -> str:
    done = subprocess.run(["git", *arguments], cwd=ROOT, capture_output=True, encoding="utf-8", check=False)
    return done.stdout if done.returncode == 0 else ""


def read_first_ticked_dates() -> dict[str, date]:
    """For every line that was ever a ticked item, the date of the first commit in which it was ticked."""
    first_ticked: dict[str, date] = {}
    log = run_git("log", "--reverse", "--format=%H %aI", "--", "progress/PROGRESS.md", "PROGRESS.md", "README.md")
    for line in log.splitlines():
        commit, moment = line.split()
        text = (run_git("show", f"{commit}:progress/PROGRESS.md") or run_git("show", f"{commit}:PROGRESS.md")
                or run_git("show", f"{commit}:README.md"))
        day = datetime.fromisoformat(moment).date()
        for item in text.splitlines():
            if TICKED.match(item):
                first_ticked.setdefault(item.rstrip(), day)
    return first_ticked


def split_sections(lines: list[str]):
    """The lines before the first heading, then one (h2, h3, heading line, body lines) per heading."""
    preamble, sections, h2 = [], [], None
    for line in lines:
        heading = HEADING.match(line)
        if heading is None:
            (sections[-1][3] if sections else preamble).append(line)
            continue
        if heading.group(1) == "##":
            h2 = heading.group(2).strip()
            sections.append([h2, None, line, []])
        else:
            sections.append([h2, heading.group(2).strip(), line, []])
    return preamble, sections


def split_items(body: list[str]):
    """Blocks of a section body: ("ticked" | "open" | "text", lines). An item takes its indented lines."""
    blocks = []
    for line in body:
        if TICKED.match(line):
            blocks.append(["ticked", [line]])
        elif OPEN.match(line):
            blocks.append(["open", [line]])
        elif line.startswith("  ") and blocks and blocks[-1][0] in ("ticked", "open"):
            blocks[-1][1].append(line)
        else:
            blocks.append(["text", [line]])
    return blocks


def has_open_item(sections, index) -> bool:
    """Whether a section, or for a `##` section any of its `###` sections, still holds an open item."""
    h2, h3, _, body = sections[index]
    if any(OPEN.match(line) for line in body):
        return True
    if h3 is not None:
        return False
    return any(OPEN.match(line) for other in sections[index + 1:] if other[0] == h2 and other[1] is not None
               for line in other[3])


def read_weekly_file(path: Path):
    """A weekly file as an ordered list of [(h2, h3), lines]."""
    groups = []
    if not path.exists():
        return groups
    h2 = None
    for line in path.read_text(encoding="utf-8").split("\n"):
        heading = HEADING.match(line)
        if heading and heading.group(1) == "##":
            h2 = heading.group(2).strip()
            groups.append([(h2, None), []])
        elif heading:
            groups.append([(h2, heading.group(2).strip()), []])
        elif groups:
            groups[-1][1].append(line)
    for group in groups:
        while group[1] and not group[1][-1].strip():
            group[1].pop()
        while group[1] and not group[1][0].strip():
            group[1].pop(0)
    return groups


def write_weekly_file(path: Path, week: date, groups) -> None:
    last = week + timedelta(days=6)
    out = [f"# Done in the week of {week.day} {week:%b %Y}", "",
           f"Items of [PROGRESS.md](PROGRESS.md) that were ticked from {week.day} {week:%b} to {last.day} "
           f"{last:%b %Y}, under the headings they had there. `scripts/shard_progress.py` moved them here, and "
           "they still count for the progress bar.", ""]
    written_h2 = None
    for (h2, h3), lines in groups:
        if not lines and h3 is not None:
            continue
        if h2 != written_h2:
            out += [f"## {h2}", ""]
            written_h2 = h2
        if h3 is not None:
            out += [f"### {h3}", ""]
        if lines:
            out += lines + [""]
    path.write_text("\n".join(out).rstrip("\n") + "\n", encoding="utf-8", newline="\n")


def add_to_group(groups, key, lines) -> None:
    for group in groups:
        if group[0] == key:
            group[1] += lines
            return
    h2, h3 = key
    if h3 is not None and not any(group[0] == (h2, None) for group in groups):
        groups.append([(h2, None), []])
    # Keep the `###` groups of one `##` together.
    position = max((i for i, group in enumerate(groups) if group[0][0] == h2), default=len(groups) - 1) + 1
    groups.insert(position, [key, list(lines)])


def draw_done_table() -> str:
    """The table of the weekly files for the section "Done" of PROGRESS.md, newest first."""
    rows = ["| Week of | Items done |", "|---|---|"]
    for path in sorted(DONE_FOLDER.glob("progress-*.md"), reverse=True):
        week = datetime.strptime(path.stem.split("-")[1], "%Y%m%d").date()
        count = sum(1 for line in path.read_text(encoding="utf-8").split("\n") if TICKED.match(line))
        rows.append(f"| [{week.day} {week:%b %Y}]({path.name}) | {count} |")
    return "\n".join(rows) + "\n"


def main(arguments) -> int:
    text = CHECKLIST.read_text(encoding="utf-8")
    lines = text.split("\n")
    ticked_count = sum(1 for line in lines if TICKED.match(line))
    if "--check" in arguments:
        if ticked_count:
            print(f"PROGRESS.md holds {ticked_count} ticked item(s): run python scripts/shard_progress.py --write")
            return 1
        print("PROGRESS.md holds open items only")
        return 0
    if "--write" not in arguments:
        print(__doc__)
        return 0
    today = date.today()
    first_ticked = read_first_ticked_dates() if "--from-history" in arguments else {}
    preamble, sections = split_sections(lines)
    weekly: dict[date, list] = {}

    def get_groups(week: date):
        if week not in weekly:
            weekly[week] = read_weekly_file(DONE_FOLDER / f"progress-{week:%Y%m%d}.md")
        return weekly[week]

    kept = list(preamble)
    moved_items = moved_sections = 0
    for index, (h2, h3, heading_line, body) in enumerate(sections):
        key = (h2, h3)
        blocks = split_items(body)
        name = h3 if h3 is not None else h2
        section_is_done = name not in KEPT_SECTIONS and h2 not in KEPT_SECTIONS and not has_open_item(sections, index)
        latest_week = None
        for kind, block in blocks:
            if kind != "ticked":
                continue
            week = get_week_start(first_ticked.get(block[0].rstrip(), today))
            add_to_group(get_groups(week), key, [relink(line) for line in block])
            latest_week = week if latest_week is None else max(latest_week, week)
            moved_items += 1
        if section_is_done:
            # The text of an emptied section goes with its last items (or to this week's file).
            prose = [relink(line) for kind, block in blocks if kind == "text" for line in block]
            while prose and not prose[-1].strip():
                prose.pop()
            while prose and not prose[0].strip():
                prose.pop(0)
            if prose:
                if latest_week is None and h3 is None:
                    # A `##` section whose items are all in its `###` sections: go with the latest of those.
                    weeks = [get_week_start(first_ticked.get(line.rstrip(), today))
                             for other in sections[index + 1:] if other[0] == h2 and other[1] is not None
                             for line in other[3] if TICKED.match(line)]
                    latest_week = max(weeks, default=None)
                groups = get_groups(latest_week or get_week_start(today))
                add_to_group(groups, key, [])
                group = next(group for group in groups if group[0] == key)
                group[1][:0] = prose + [""]
            moved_sections += 1
            continue
        kept.append(heading_line)
        kept_body = [line for kind, block in blocks if kind != "ticked" for line in block]
        # No run of blank lines where items were taken out.
        tidy = []
        for line in kept_body:
            if not line.strip() and tidy and not tidy[-1].strip():
                continue
            tidy.append(line)
        kept += tidy
    DONE_FOLDER.mkdir(exist_ok=True)
    for week, groups in sorted(weekly.items()):
        write_weekly_file(DONE_FOLDER / f"progress-{week:%Y%m%d}.md", week, groups)
    kept_text = "\n".join(kept)
    if DONE_BLOCK.search(kept_text):
        kept_text = DONE_BLOCK.sub(lambda match: match.group(1) + draw_done_table() + match.group(2), kept_text)
    CHECKLIST.write_text(kept_text, encoding="utf-8", newline="\n")
    print(f"moved {moved_items} ticked item(s) and {moved_sections} finished section(s) to {len(weekly)} weekly file(s)")
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main(sys.argv[1:]))
