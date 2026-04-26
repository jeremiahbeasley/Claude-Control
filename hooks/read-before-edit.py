#!/usr/bin/env python3
"""PreToolUse hook: blocks Edit/Write on files not Read in current session.

Maintains a session-local tracker of files that have been Read.
If Edit is attempted on an unread file, blocks with permissionDecision: deny.
Write to new (non-existent) files is always allowed.
"""
import json
import sys
import os

TRACKER = "/tmp/claude-reads-this-session.txt"


def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        sys.exit(0)

    tool = data.get("tool_name", "")
    inp = data.get("tool_input", {})

    if tool == "Read":
        fp = inp.get("file_path", "")
        if fp:
            with open(TRACKER, "a") as f:
                f.write(fp + "\n")
        sys.exit(0)

    if tool in ("Edit", "Write"):
        fp = inp.get("file_path", "")
        if not fp:
            sys.exit(0)
        if tool == "Write" and not os.path.exists(fp):
            sys.exit(0)
        if os.path.exists(TRACKER):
            with open(TRACKER) as f:
                reads = set(line.strip() for line in f if line.strip())
            if fp in reads:
                sys.exit(0)
        print(json.dumps({
            "hookSpecificOutput": {
                "hookEventName": "PreToolUse",
                "permissionDecision": "deny"
            },
            "systemMessage": f"BLOCKED: You must Read {fp} before editing it. Understand the current state first."
        }))
        sys.exit(0)

    sys.exit(0)


if __name__ == "__main__":
    main()
