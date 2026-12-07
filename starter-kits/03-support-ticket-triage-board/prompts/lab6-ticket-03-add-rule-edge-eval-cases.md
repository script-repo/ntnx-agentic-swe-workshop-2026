# Ticket 03: Add rule-edge eval cases

- **Project:** Support-Ticket Triage Board
- **Status:** queued
- **Branch:** `agent/ticket-03`
- **Budget:** 8 minutes, max 8 files changed
- **Approval rule:** may merge to the Dev path when the acceptance command and evals pass. Promotion to Prod needs a human.

## Goal
Extend `evals/eval_cases.json` with cases for case-insensitivity (`DOWN`), punctuation (`down.`) and whole-word edge cases (`countdown`, `failure`). State in the case name what you decided and why.

## Scope
Change only what is needed for this goal. Do not edit `acceptance/` or `evals/` unless this ticket says so. Do not change `deploy/`. Keep `spec.md` in sync: if the behaviour changes, add or update the relevant story and check in the same pull request.

## Acceptance (must pass before the pull request is opened)
`python evals/run_cases.py` passes; the spec rule text is updated if a decision changed it.

Also run: `BASE_URL=<dev url> pytest acceptance -q` and `python evals/eval_spec_coverage.py`.

## Stop rules
- Stop and mark `stopped` if the acceptance command fails twice, the budget is exceeded, or a diff touches files outside the scope.
- Write the reason in the pull request description.

## Result (the runner fills this in)
- Outcome: 
- Pull request: 
- Notes: 
