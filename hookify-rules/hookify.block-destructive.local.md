---
name: block-destructive-ops
enabled: true
event: bash
pattern: rm\s+-rf\s+/|mkfs|dd\s+if=|>\s*/dev/sd|shutdown|reboot|init\s+[06]
action: block
---

**BLOCKED: Destructive operation detected.**

Explain what you're trying to do and why, get explicit user approval, then retry.
