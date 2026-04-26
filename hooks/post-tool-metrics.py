#!/usr/bin/env python3
"""PostToolUse hook: tracks tool usage metrics for behavioral analysis.

Writes JSONL to /tmp/claude-tool-metrics.jsonl.
Tracks: tool name, timestamp, file paths, command prefixes.
Use to monitor Read:Edit ratio (healthy >= 3:1, degraded < 2:1).
"""
import json
import sys
import time

METRICS_FILE = "/tmp/claude-tool-metrics.jsonl"


def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        sys.exit(0)

    tool = data.get("tool_name", "")
    inp = data.get("tool_input", {})

    metric = {
        "t": time.time(),
        "tool": tool,
    }

    if tool == "Read":
        metric["file"] = inp.get("file_path", "")
    elif tool in ("Edit", "Write"):
        metric["file"] = inp.get("file_path", "")
    elif tool == "Bash":
        metric["cmd"] = inp.get("command", "")[:100]

    try:
        with open(METRICS_FILE, "a") as f:
            f.write(json.dumps(metric) + "\n")
    except Exception:
        pass

    sys.exit(0)


if __name__ == "__main__":
    main()
