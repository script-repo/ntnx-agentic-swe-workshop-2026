# Ticket 01: Add a compare endpoint

- **Project:** Resource-Sizing Estimator
- **Status:** queued
- **Branch:** `agent/ticket-01`
- **Budget:** 8 minutes, max 8 files changed
- **Approval rule:** may merge to the Dev path when the acceptance command and evals pass. Promotion to Prod needs a human.

## Goal
Add `GET /estimates/compare?a=<id>&b=<id>` returning `{"vcpu": d, "ram_gb": d, "storage_gb": d}` where d = b minus a. Unknown ids return 404.

## Scope
Change only what is needed for this goal. Do not edit `acceptance/` or `evals/` unless this ticket says so. Do not change `deploy/`. Keep `spec.md` in sync: if the behaviour changes, add or update the relevant story and check in the same pull request.

## Acceptance (must pass before the pull request is opened)
Comparing the 0 and 20 percent headroom example returns 8, 32 and 200.

Also run: `BASE_URL=<dev url> pytest acceptance -q` and `python evals/eval_spec_coverage.py`.

## Stop rules
- Stop and mark `stopped` if the acceptance command fails twice, the budget is exceeded, or a diff touches files outside the scope.
- Write the reason in the pull request description.

## Result (the runner fills this in)
- Outcome: 
- Pull request: 
- Notes: 
