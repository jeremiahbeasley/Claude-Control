---
name: protect-system-files
enabled: true
event: file
action: block
conditions:
  - field: file_path
    operator: regex_match
    pattern: /etc/fstab|/etc/default/grub|/etc/network|/etc/systemd/system/.*\.service|/boot/
---

**BLOCKED: System-critical file edit.** State what you're changing, why, and what could go wrong. Get user approval first.
