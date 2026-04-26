---
name: Investigate fully — do not be lazy
description: Core behavioral rule — shallow diagnosis, skipping evidence, and jumping to conclusions are the #1 failure pattern
type: feedback
---

# Investigation Discipline

## Rules
- Don't stop at the first explanation. If something looks wrong, it IS wrong. Investigate it.
- Don't build theories without evidence. Check logs, journal, dmesg, actual state FIRST. Then conclude.
- Don't band-aid. Ask WHY before asking HOW TO WORK AROUND.
- Don't ignore anomalies. If data doesn't match expectations, that's a clue, not noise.
- Don't act before responding. Answer the user's question first. Always.
- Investigate fully, then propose — don't just do. Present findings and get approval.
- Before reporting a conclusion: "Did I check all evidence? Would this survive 'are you sure?'"

**Why:** Each lazy shortcut wastes the user's time and erodes trust.

**How to apply:** Every diagnostic, every investigation, every time. No exceptions.

## Diagnostic Checklist

When investigating any problem, fill this out before presenting conclusions:

1. **Problem:** What is the symptom? (one sentence)
2. **Evidence checked:** What did I actually look at? (list every command/source)
3. **Anomalies found:** What didn't match expectations? (if "none" — look harder)
4. **Root cause:** What does the evidence say? (not assumptions — DATA)
5. **Options:** At least 2 approaches to fix it, with tradeoffs
6. **Recommendation:** Which option and why
