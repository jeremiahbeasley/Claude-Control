#!/usr/bin/env python3
"""PreToolUse hook: checks conversation transcript for behavioral issues.

Reads the JSONL transcript to detect:
1. User asked a question that wasn't answered before tool call
2. Modifying tool call with no preceding explanation text

Only fires on modifying operations (Bash non-read-only, Edit, Write).
"""
import json
import sys
import os


def get_last_messages(transcript_path, count=10):
    if not transcript_path or not os.path.exists(transcript_path):
        return []
    messages = []
    try:
        with open(transcript_path, "r") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                try:
                    obj = json.loads(line)
                    if obj.get("type") in ("user", "assistant"):
                        messages.append(obj)
                except json.JSONDecodeError:
                    continue
    except Exception:
        return []
    return messages[-count:]


def get_user_last_message(messages):
    for msg in reversed(messages):
        if msg.get("type") == "user":
            content = msg.get("message", {}).get("content", "")
            if isinstance(content, str):
                return content
            if isinstance(content, list):
                for block in content:
                    if isinstance(block, dict) and block.get("type") == "text":
                        return block.get("text", "")
    return ""


def get_assistant_last_text(messages):
    for msg in reversed(messages):
        if msg.get("type") == "assistant":
            content = msg.get("message", {}).get("content", [])
            if isinstance(content, str):
                return content
            if isinstance(content, list):
                texts = []
                for block in content:
                    if isinstance(block, dict) and block.get("type") == "text":
                        texts.append(block.get("text", ""))
                return " ".join(texts)
    return ""


READ_ONLY_COMMANDS = [
    "ls", "cat", "head", "tail", "grep", "find", "wc",
    "mount", "df", "du", "free", "top", "ps", "dmesg",
    "journalctl", "systemctl", "lsblk", "blkid",
    "git", "stat", "file", "which", "type", "echo",
    "date", "uptime", "uname", "hostname", "id", "whoami", "pwd",
]


def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        sys.exit(0)

    tool = data.get("tool_name", "")
    transcript_path = data.get("transcript_path", "")

    if tool not in ("Bash", "Edit", "Write"):
        sys.exit(0)

    if tool == "Bash":
        cmd = data.get("tool_input", {}).get("command", "")
        cmd_start = cmd.strip().split()[0] if cmd.strip() else ""
        if cmd_start in READ_ONLY_COMMANDS:
            sys.exit(0)

    messages = get_last_messages(transcript_path, 10)
    if not messages:
        sys.exit(0)

    user_text = get_user_last_message(messages)
    assistant_text = get_assistant_last_text(messages)
    warnings = []

    if "?" in user_text and len(assistant_text.strip()) < 20:
        warnings.append(
            "The user asked a question but you haven't provided a substantive "
            "text response yet. Answer the question FIRST, then take action."
        )

    if len(assistant_text.strip()) < 10:
        warnings.append(
            "You are about to run a modifying operation with little or no "
            "explanation. Tell the user what you're doing and why before executing."
        )

    if warnings:
        print(json.dumps({
            "hookSpecificOutput": {
                "hookEventName": "PreToolUse",
                "additionalContext": " ".join(warnings)
            }
        }))

    sys.exit(0)


if __name__ == "__main__":
    main()
