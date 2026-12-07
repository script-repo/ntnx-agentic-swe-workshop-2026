# AGENTS.md: project instructions for OpenCode (Resource-Sizing Estimator)

> **[VERIFY]** This file is a starter for the project instructions/memory the coding agent reads. Confirm the exact file name, where OpenCode looks for it, and how any memory feature persists information against the OpenCode version used in the lab before relying on it. If OpenCode does not pick this file up automatically, paste it at the start of each session.

## What this project is
Sales engineers hand-calculate CPU, RAM and storage estimates, and every spreadsheet gives a different answer. Source of truth: `spec.md`. If code and spec disagree, stop and ask a human; do not silently change the spec.

## How to work
- Work on **one task at a time** from the task list. Make **one commit per task** with a clear message.
- Read `spec.md` and `acceptance/` before you write code. After every task, run the acceptance checks and the evals (commands below) and report the result honestly.
- Prefer the simplest thing that satisfies the spec. No extra features, no new dependencies without saying why.
- Never edit `acceptance/` or `evals/` to make a failing check pass. If a check looks wrong, say so and propose a spec change for a human to approve.
- Never commit secrets, tokens or real data. Use fake data only.
- Work on a branch and open a pull request. **Do not push directly to `main`.**

## Service conventions
- One HTTP service, JSON in and out, listens on `PORT` (default 8080).
- `GET /health` returns 200 when ready.
- Errors return a JSON body with an `error` message and the status codes listed in `spec.md`.
- Keep the data store simple (file or small database). No external services.
- Stack: **[team decides, record it here]**. Keep it small and boring.

## Commands
- Run the service: **[fill in once the stack is chosen]**
- Acceptance checks: `BASE_URL=http://localhost:8080 pytest acceptance -q`
- Smoke test: `BASE_URL=http://localhost:8080 ./acceptance/smoke.sh`
- Evals: `python evals/eval_spec_coverage.py` and `BASE_URL=http://localhost:8080 python evals/run_cases.py`

## Decisions log (agent: append one line per decision, humans review)
- (empty)

## Known issues / notes for the next session
- (empty)

## Safety
- Security testing is allowed **only** against the team's own namespace and URLs written in `prompts/lab5-eval-and-pentest.md`. If a task would touch anything else, stop and ask.
