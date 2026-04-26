---
description: Comprehensive system status report
argument-hint: [all|services|storage|processes]
---

# System Status Report

Scope: $ARGUMENTS (default: all)

Generate a USEFUL status report. Not raw CLI output — interpreted, organized information with numbers and problems highlighted.

## If scope includes "storage" or "all":

1. Run: `df -h`, `mount | grep -v tmpfs`, check for failed/degraded mounts
2. Check for disk errors: `dmesg | grep -i "error\|fail\|readonly" | tail -20`

Present as a table:
| Mount | Device | Size | Used | Free | Use% | Status |

Flag anything: >90% full, read-only, errors, unmounted.

## If scope includes "services" or "all":

1. Check for failed systemd units: `systemctl --failed`
2. Check key services: `systemctl status` for relevant services
3. Check listening ports: `ss -tlnp | head -30`

Present as a table:
| Service | Status | Issues |

## If scope includes "processes" or "all":

1. Check active background operations: `ps aux | grep -E "rsync|backup|copy" | grep -v grep`
2. Check system load: `uptime`, `free -h`
3. Check for zombie/stuck processes: `ps aux | awk '$8 ~ /Z/'`

## Summary

End with:
- Overall system health (good / warning / critical)
- Active background operations
- Problems needing attention (prioritized by severity)
