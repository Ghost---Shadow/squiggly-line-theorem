#!/usr/bin/env python3
"""Stop hook: do not stop while PROGRESS.md has unticked items.

Claude Code runs this when the agent is about to stop. It reads the hook JSON on stdin. If
`PROGRESS.md` still has `- [ ]` items it prints a "block" decision whose reason tells the agent to carry
on with the next item, and the agent continues. It lets the agent stop once the weekly
usage limit is at LIMIT_PERCENT (95) or more. The hook input is searched for a weekly figure (a key containing
"seven_day" or "weekly" that holds a "used_percentage"); every input is also logged, keys only, to
/tmp/keep_going_payload_keys.log so the real field name can be checked. The status line script (scripts/usage_statusline.py) saves the figure to a file the hook reads. If no figure is found the hook cannot
see the limit, so it falls back to MAX_BLOCKS_WITHOUT_USAGE blocks per session as a safety stop.
It does not fire while any agent is alive: the hook input lists background tasks, or an output file in the
tasks folder beside the scratchpad changed in the last 7 minutes.
Set KEEP_GOING_OFF=1, or create /tmp/keep_going_off, to switch it off; at the weekly limit the hook creates that file itself.

Configured in `.claude/settings.json`.
"""
import json
import os
import re
import sys
import tempfile
import time
from pathlib import Path

LIMIT_PERCENT = 95
MAX_BLOCKS_WITHOUT_USAGE = 200
ROOT = Path(__file__).resolve().parents[1]


def find_weekly_percent(node, inside_weekly=False):
    """The weekly usage percentage in the hook input, or None if it is not there."""
    if isinstance(node, dict):
        for key, value in node.items():
            weekly = inside_weekly or any(word in str(key).lower() for word in ("seven_day", "weekly", "week"))
            if weekly and str(key).lower() in ("used_percentage", "used_percent", "percent_used", "utilization") \
                    and isinstance(value, (int, float)):
                return float(value)
            found = find_weekly_percent(value, weekly)
            if found is not None:
                return found
    elif isinstance(node, list):
        for item in node:
            found = find_weekly_percent(item, inside_weekly)
            if found is not None:
                return found
    return None


def all_keys(node, prefix=""):
    if isinstance(node, dict):
        for key, value in node.items():
            yield prefix + str(key)
            yield from all_keys(value, prefix + str(key) + ".")


def agents_are_alive(payload, seconds=420):
    """True if a subagent or background task wrote its output within the last `seconds`.

    The harness keeps one output file per agent or background command in `tasks/`, next to the scratchpad
    directory (the symlinks of agents point to their transcripts, which grow while they run). This does not
    depend on the `background_tasks` field, whose content for agents has not been confirmed.
    """
    scratchpad = payload.get("scratchpad_dir")
    if not scratchpad:
        return False
    tasks = Path(scratchpad).parent / "tasks"
    try:
        newest = max((p.stat().st_mtime for p in tasks.glob("*.output")), default=0.0)  # stat follows the symlinks
    except OSError:
        return False
    return time.time() - newest < seconds


def main() -> int:
    if os.environ.get("KEEP_GOING_OFF") or (Path(tempfile.gettempdir()) / "keep_going_off").exists():
        return 0  # switched off: by the environment, or by the wrap-up (the marker file)
    try:
        payload = json.load(sys.stdin)
    except Exception:
        payload = {}
    try:
        with open(Path(tempfile.gettempdir()) / "keep_going_payload_keys.log", "a") as log:
            log.write(" ".join(sorted(set(all_keys(payload)))) + "\n")
    except Exception:
        pass
    try:  # what the input really holds for background tasks, to check the field
        with open(Path(tempfile.gettempdir()) / "keep_going_background_tasks.log", "a") as log:
            log.write(json.dumps(payload.get("background_tasks"))[:2000] + "\n")
    except Exception:
        pass
    if payload.get("background_tasks") or agents_are_alive(payload):
        return 0  # agents are running: waiting for their notifications is working, not stopping
    weekly = find_weekly_percent(payload)
    if weekly is None:  # not in the hook input: the status line may have saved it
        try:
            saved = json.loads((Path(tempfile.gettempdir()) / "claude_weekly_usage.json").read_text())
            if time.time() - saved["time"] < 1800:
                weekly = float(saved["percent"])
        except Exception:
            pass
    if weekly is not None and weekly >= LIMIT_PERCENT:
        # Once per session: tell the agent to run the wrap-up protocol; then let it stop.
        marker = Path(tempfile.gettempdir()) / f"keep_going_wrapup_{re.sub(r'[^A-Za-z0-9_-]', '', str(payload.get('session_id', 'session')))[:60]}"
        (Path(tempfile.gettempdir()) / "keep_going_off").write_text("weekly limit reached")  # off for good
        if not marker.exists():
            marker.write_text("1")
            print(json.dumps({"decision": "block", "reason": (
                f"The weekly usage limit is at {weekly:.0f}%, the target is {LIMIT_PERCENT}%. Do not start any new "
                "work. Run the protocol 'The weekly limit: wrap up at 95%' in CLAUDE.md now: ask each running agent "
                "to finish if it is close or to drop its work and stop if it is not, integrate what finished, write "
                "the pick-up list in PROGRESS.md, push everything and release a tag.")}))
        return 0
    progress = ROOT / "progress" / "PROGRESS.md"
    if not progress.exists():
        return 0
    open_items = [line[6:].strip() for line in progress.read_text().splitlines() if line.startswith("- [ ] ")]
    if not open_items:
        return 0
    session = re.sub(r"[^A-Za-z0-9_-]", "", str(payload.get("session_id", "session")))[:60] or "session"
    counter = Path(tempfile.gettempdir()) / f"keep_going_{session}.count"
    try:
        blocks = int(counter.read_text())
    except Exception:
        blocks = 0
    if weekly is None and blocks >= MAX_BLOCKS_WITHOUT_USAGE:
        return 0
    counter.write_text(str(blocks + 1))
    nxt = "\n".join(f"  - {item}" for item in open_items[:3])
    reason = (
        f"Do not stop: PROGRESS.md still has {len(open_items)} unticked items. Take the next one under the "
        f"highest priority, following 'How a new result is made' in CLAUDE.md, and keep going. The next items are:\n"
        f"{nxt}\n"
        "If an item needs the author (a decision, a graphics-card clearance), say so in one line, skip it, and "
        "work on the next independent item. If you are waiting for background agents, use that time on an "
        "independent item. Report only when there is a result to report."
    )
    print(json.dumps({"decision": "block", "reason": reason}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
