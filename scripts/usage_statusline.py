#!/usr/bin/env python3
"""Status line: show the weekly usage and save it where the Stop hook can read it.

The Stop hook's input has no usage figure, but the status line's input has `rate_limits.seven_day`.
This prints "weekly N%" and writes the figure to /tmp/claude_weekly_usage.json, which
`scripts/keep_going_hook.py` reads (when it is less than 30 minutes old) to stop at 95%.
"""
import json
import sys
import tempfile
import time
from pathlib import Path

try:
    payload = json.load(sys.stdin)
    seven_day = payload.get("rate_limits", {}).get("seven_day", {})
    percent = seven_day.get("used_percentage")
except Exception:
    percent = None
if isinstance(percent, (int, float)):
    (Path(tempfile.gettempdir()) / "claude_weekly_usage.json").write_text(
        json.dumps({"percent": float(percent), "time": time.time()}))
    print(f"weekly {percent:.0f}%")
else:
    print("weekly ?")
