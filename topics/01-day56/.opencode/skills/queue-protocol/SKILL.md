---
name: queue-protocol
description: The protocol and stop rules for working Day 56 queue tickets unattended (Lab 6 / Unattended Hour) - ticket format, allowed paths, test gate, when to write BLOCKED.
---
# Queue protocol

## Ticket format (queue/T<n>-<slug>.md)
```
---
id: T1
status: queued        # queued | running | in-review | blocked | done  (the script changes this, not you)
priority: 1
---
# Title
## Why
## Done when
- [ ] observable check 1
## Allowed paths
app/, tests/
## Result
(queue-runner writes here)
```

## Stop rules (the script enforces these too)
1. Max 3 tickets per run. Max 40 agent steps per ticket. 15-minute timeout per ticket.
2. Only change files under the ticket's "Allowed paths" (never `deploy/`, `.github/`, `.opencode/`, `scripts/`).
3. Tests must pass with `MOCK_LLM=1 python -m pytest -q`. One fix attempt, then BLOCKED.
4. If the ticket is ambiguous, write `BLOCKED: unclear - <question>` and stop. Never guess on deadline or letter rules.
5. Two BLOCKED tickets in a row stop the whole queue.
6. Nothing reaches QA or Prod without a human: the script opens a PR to main (-> Dev only); promotion to QA/Prod is a separate human PR.

## Result section format
```
Status: DONE | BLOCKED: <reason>
Files changed: ...
Tests: <N passed / failed>
Look at: <anything a reviewer should check>
```
