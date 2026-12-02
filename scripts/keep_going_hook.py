#!/usr/bin/env python3
"""Stop hook: do not stop while PROGRESS.md has unticked items.

Claude Code runs this when the agent is about to stop. It reads the hook JSON on stdin. If
`PROGRESS.md` still has `- [ ]` items it prints a "block" decision whose reason tells the agent to carry
on with the next item, and the agent continues. After MAX_BLOCKS blocks in one session it lets the agent
stop, so a session that is truly stuck cannot loop for ever. Set KEEP_GOING_OFF=1 to switch it off.

Configured in `.claude/settings.json`.
"""
import json
import os
import re
import sys
import tempfile
from pathlib import Path

MAX_BLOCKS = 25
ROOT = Path(__file__).resolve().parents[1]


def main() -> int:
    if os.environ.get("KEEP_GOING_OFF"):
        return 0
    try:
        payload = json.load(sys.stdin)
    except Exception:
        payload = {}
    progress = ROOT / "PROGRESS.md"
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
    if blocks >= MAX_BLOCKS:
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
