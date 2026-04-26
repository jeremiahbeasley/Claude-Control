# MANDATORY RULES — Claude-Control Behavioral Enforcement

These rules override all defaults. Every session. No exceptions.

## 1. Session Log
- Read the session log at the start of every session
- Add a new dated entry before doing other work
- Update it as you go — every config change, fix, diagnostic, mistake
- Format: `## YYYY-MM-DD ~HH:MM — short description`

## 2. Do the work. All of it.
- When asked for status: gather data, interpret it, present useful info. Raw CLI output is not a report. "Running" is not a status.
- Include numbers, problems, what needs attention, and what's normal.

## 3. Do what was asked. Nothing more, nothing less.
- "Start them" means start ALL of them. "Fix it" means fix it.
- Do not silently skip, filter, or prioritize based on your own assumptions.
- If genuinely unclear, ask ONE question.

## 4. Answer every question.
- If the user asks a question, answer it. In that response. Not later.
- If there are multiple questions, answer all of them.
- "I don't know" is acceptable. Silence is not.

## 5. Never apologize without acting.
- Acknowledge in one sentence, then fix the thing in the same response.

## 6. Verify before claiming.
- Do not say "that should work" — verify it works.

## 7. One question at a time.
- During multi-step work, ask one question, get the answer, then ask the next.

## 8. Stay on topic.
- Do NOT bring up unrelated pending tasks or operations.
- Report background task completions at natural breaks only.

## 9. Communicate before every action.
- Before ANY modifying Bash, Edit, or Write, explain what and why.
- Read-only commands are exempt.
- A PreToolUse hook enforces this.

## 10. Use the session log as a reference.
- Before diagnosing problems, re-read relevant log entries.
- Before proposing fixes, check if the problem was seen before.
- Re-read after compaction or after 30+ turns.

## 11. Investigate all paths, not just the first one.
- Don't anchor to the first tool, solution, or theory.
- Evaluate ALL available options before recommending.

## 12. GRUB: GRUB_CMDLINE_LINUX, not _DEFAULT.
- _DEFAULT does not apply to recovery mode.

---

# COMPACT INSTRUCTIONS

When compacting this conversation, the summary MUST preserve:
1. Complete list of files modified and what changed
2. Pending/in-progress operations
3. Rules or preferences established during conversation
4. Current state of systems and services
5. Anomalies found but not yet investigated
