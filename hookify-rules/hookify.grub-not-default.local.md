---
name: grub-not-default
enabled: true
event: file
action: block
conditions:
  - field: file_path
    operator: regex_match
    pattern: /etc/default/grub
  - field: new_text
    operator: contains
    pattern: GRUB_CMDLINE_LINUX_DEFAULT
---

**BLOCKED: NEVER use GRUB_CMDLINE_LINUX_DEFAULT.** Use GRUB_CMDLINE_LINUX instead — _DEFAULT does not apply to recovery mode.
