# Kit 05: Resource-Sizing Estimator

**Problem:** Sales engineers hand-calculate CPU, RAM and storage estimates, and every spreadsheet gives a different answer.
**Who it is for:** Sales engineers and architects who need a quick, consistent first-pass estimate.

## MVP scope (buildable in a day)
- Compute total vCPU, RAM and storage from per-VM inputs.
- Apply a headroom percentage (default 20) with rounding up.
- Reject invalid inputs.
- Save an estimate and fetch it later.
- List saved estimates.

One service, one simple data store (file or small database), a `/health` endpoint. Fake data only.

## Non-goals
- Any product-specific sizing guidance (this is generic arithmetic only; it is not a sizing recommendation).
- Pricing or licensing.
- Login or SSO.
- Importing from spreadsheets.
- Real customer data.

## Stretch goal (after Lab 4)
Add `GET /estimates/compare?a=<id>&b=<id>` returning the difference in each total between two saved scenarios.

## What is in this kit
| Path | Use |
|---|---|
| `problem.md` | A filled-in example problem statement. Edit it to be yours. |
| `spec.md` | Spec with 5 stories and runnable checks. Edit, cut or add (max 5 stories). |
| `acceptance/` | `smoke.sh` and `test_acceptance.py`, run against `BASE_URL`. |
| `AGENTS.md` | Project instructions/memory starter for OpenCode **[VERIFY mechanics]**. |
| `prompts/` | Lab 2 plan/task prompts, Lab 5 eval and pen-test prompt, Lab 6 queue tickets. |
| `deploy/` | Dockerfile note, k8s skeleton, Flux example with placeholders **[VERIFY]**. |
| `evals/` | Small eval examples. |

## Lab-by-lab path
| Lab | Seat who leads | What you do with this kit | Checkpoint you should have | Catch-up branch |
|---|---|---|---|---|
| 0 Setup | Agent Operator | Start OpenCode in the repo; read this README. | A hello page in Dev | pre-seeded hello app |
| 1 Problem to spec | Spec Owner | Edit `problem.md` and `spec.md`; Proof Owner confirms each check in `acceptance/` matches. | `problem.md` and `spec.md` on a feature branch | `cp1-spec` |
| 2 Spec to MVP | Agent Operator | Paste the prompts in `prompts/lab2-spec-to-plan-to-tasks.md`; run tasks one by one; run `acceptance/` after each. | MVP passes the checks locally; `AGENTS.md` updated | `cp2-mvp` |
| 3 Git to Flux to Dev | Pipeline Owner | Fill in `deploy/` placeholders; PR; Flux reconciles into Dev. | Dev URL passes `smoke.sh` | `cp3-dev` |
| 4 Promotion and QA | Proof Owner + Pipeline Owner | Promote Dev to QA to Prod; run `acceptance/` at each gate; keep a promotion log. | Same version in QA and Prod; promotion log | `cp4-promoted` |
| 5 Evals + security | Proof Owner | Extend `evals/`; run the pen-test prompt in your **own namespace only**; triage and fix. | Evals in the pipeline; findings list; one fix promoted to QA | `cp5-hardened` |
| 6 Agent queue | Spec Owner + Agent Operator | Use the three tickets in `prompts/lab6-ticket-*.md` (plus your own cards from lunch). | One ticket queued to deployed in Dev, no human code edits | `cp6-queue` |
