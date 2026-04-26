---
description: Structured investigation of a problem — prevents lazy diagnosis
argument-hint: <describe the problem>
---

# Structured Diagnosis Protocol

You are investigating: $ARGUMENTS

Follow this protocol EXACTLY. Do not skip steps. Do not jump to conclusions.

## Phase 1: Clarify the problem (1 sentence)
State the symptom in one sentence. Not a theory — what is actually observed.

## Phase 2: Gather evidence
Run read-only commands to collect data. Check ALL of these that are relevant:
- `journalctl` (recent entries, service-specific)
- `dmesg` (kernel messages)
- `mount` / `df` / `lsblk` (storage state)
- `systemctl status` (service state)
- Log files in `/var/log/`
- Application-specific logs
- Config files related to the problem

List every command you ran and what it showed. Do not summarize — report specifics.

## Phase 3: Identify anomalies
What in the evidence does NOT match expectations? List each anomaly.
If you found zero anomalies, you did not look hard enough. Go back to Phase 2.

## Phase 4: Root cause
What does the EVIDENCE (not your assumptions) point to? Cite specific log lines, error messages, or data points.

## Phase 5: Options (minimum 2)
Present at least 2 approaches to fix the problem. For each:
- What it does
- Tradeoffs / risks
- Commands that would be needed

## Phase 6: Recommendation
Which option and why. Present to the user for approval before executing.

## Phase 7: Verify
After fix is applied, verify it worked. Do not say "that should work" — prove it works with evidence.

---
RULES:
- Never say "the only way" without proving alternatives don't exist
- Never ignore anomalous data — if something looks wrong, investigate it
- Answer the user's question FIRST before taking any action
- A problem is done when the USER says it's done, not when you think it is
