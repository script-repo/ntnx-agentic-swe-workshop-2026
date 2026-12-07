# Ticket 02: Add a due date per step

- **Project:** Customer Onboarding Checklist Portal
- **Status:** queued
- **Branch:** `agent/ticket-02`
- **Budget:** 8 minutes, max 8 files changed
- **Approval rule:** may merge to the Dev path when the acceptance command and evals pass. Promotion to Prod needs a human.

## Goal
Add an optional `due` date (ISO date) per step settable via PATCH; return an `overdue` boolean on steps not done past their due date.

## Scope
Change only what is needed for this goal. Do not edit `acceptance/` or `evals/` unless this ticket says so. Do not change `deploy/`. Keep `spec.md` in sync: if the behaviour changes, add or update the relevant story and check in the same pull request.

## Acceptance (must pass before the pull request is opened)
A step with a due date in the past and `done: false` is `overdue: true`.

Also run: `BASE_URL=<dev url> pytest acceptance -q` and `python evals/eval_spec_coverage.py`.

## Stop rules
- Stop and mark `stopped` if the acceptance command fails twice, the budget is exceeded, or a diff touches files outside the scope.
- Write the reason in the pull request description.

## Result (the runner fills this in)
- Outcome: 
- Pull request: 
- Notes: 
