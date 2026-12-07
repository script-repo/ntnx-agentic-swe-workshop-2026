# Ticket 01: Add an optional note on checkout

- **Project:** Lab Equipment Check-Out Board
- **Status:** queued
- **Branch:** `agent/ticket-01`
- **Budget:** 8 minutes, max 8 files changed
- **Approval rule:** may merge to the Dev path when the acceptance command and evals pass. Promotion to Prod needs a human.

## Goal
Accept an optional `note` (max 100 chars) on `POST /items/{id}/checkout`; store it in the history event and return it. Longer notes return 400.

## Scope
Change only what is needed for this goal. Do not edit `acceptance/` or `evals/` unless this ticket says so. Do not change `deploy/`. Keep `spec.md` in sync: if the behaviour changes, add or update the relevant story and check in the same pull request.

## Acceptance (must pass before the pull request is opened)
A 101-char note returns 400; a 100-char note is visible in the history.

Also run: `BASE_URL=<dev url> pytest acceptance -q` and `python evals/eval_spec_coverage.py`.

## Stop rules
- Stop and mark `stopped` if the acceptance command fails twice, the budget is exceeded, or a diff touches files outside the scope.
- Write the reason in the pull request description.

## Result (the runner fills this in)
- Outcome: 
- Pull request: 
- Notes: 
