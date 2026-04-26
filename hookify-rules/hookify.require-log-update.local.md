---
name: require-log-update
enabled: true
event: stop
action: block
conditions:
  - field: transcript
    operator: not_contains
    pattern: memory/log.md
---

**Session log not updated!** Read and update the session log before ending the session.
