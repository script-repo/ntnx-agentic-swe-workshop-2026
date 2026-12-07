# Starter kits: Agentic SE Workshop

Six topic kits for teams that do not bring their own problem, plus a template for teams that do. Companion to `workshop-design-v1.md` and `facilitator-run-of-show.md`.

Every kit is a small web service with a JSON API and `GET /health`, buildable in a day, fake data only. The kits are **stack-agnostic**: the acceptance checks are plain HTTP (`BASE_URL`), so the team (or OpenCode) picks the language.

## Index
| # | Kit | Problem | Stretch |
|---|---|---|---|
| 01 | [Partner Deal-Intake Tracker](01-partner-deal-intake-tracker/) | Partner deal requests arrive by email and spreadsheet, so nobody knows the status of any of them. | Add a role-based approval step: only a 'reviewer' header value can approve or reject. |
| 02 | [Lab Equipment Check-Out Board](02-lab-equipment-check-out-board/) | People double-book shared lab gear, and nobody knows who has what. | Add an overdue view: items checked out longer than N minutes appear in `GET /items?status=overdue` (use a short N so it is demo-able). |
| 03 | [Support-Ticket Triage Board](03-support-ticket-triage-board/) | Support tickets arrive unsorted, so the urgent ones wait behind the routine ones. | Add an eval that compares the app's rule-based priority to a hand-labelled set of 20 fake tickets and reports the agreement rate. |
| 04 | [Customer Onboarding Checklist Portal](04-customer-onboarding-checklist-portal/) | New customers miss onboarding steps because the checklist lives in a document nobody updates. | Allow a custom checklist on creation (`steps` array of names, 1-10 items) while keeping the default when omitted. |
| 05 | [Resource-Sizing Estimator](05-resource-sizing-estimator/) | Sales engineers hand-calculate CPU, RAM and storage estimates, and every spreadsheet gives a different answer. | Add `GET /estimates/compare?a=<id>&b=<id>` returning the difference in each total between two saved scenarios. |
| 06 | [Site-Visit Inspection Checklist](06-site-visit-inspection-checklist/) | Field checks are done on paper, so nobody can search or summarize them. | Add a printable plain-text report at `GET /visits/{id}/report?format=text`. |
| - | [Original problem template](original-problem-template/) | Your own problem, within the scope guardrails. | - |

## What is in each kit
`README.md` · `problem.md` · `spec.md` · `AGENTS.md` · `acceptance/` · `prompts/` · `deploy/` · `evals/`  (see each kit's README for the lab-by-lab path).

## Catch-up branches `cp1`-`cp6` mapped to the kits
The facilitator creates, for each kit, a reference repository with these branches **[prep task, see the run-of-show T-1 week checklist]**. A team can take the next checkpoint at any time, with no penalty.

| Branch | Lab it catches a team up to | What the branch contains for kit `NN-slug` |
|---|---|---|
| `cp1-spec` | End of Lab 1 | The kit's `problem.md`, `spec.md` and `acceptance/` (as supplied, or the team's own if they have them). |
| `cp2-mvp` | End of Lab 2 | `cp1-spec` plus a **reference MVP** (service code) that passes `acceptance/` locally, a filled-in `AGENTS.md`, and `tasks.md`. |
| `cp3-dev` | End of Lab 3 | `cp2-mvp` plus a working `Dockerfile`, `deploy/` with placeholders filled for the lab, and the Flux objects ready to apply; image reference prepared. |
| `cp4-promoted` | End of Lab 4 | `cp3-dev` plus QA and Prod overlays promoted to the same tag, and a sample promotion log. |
| `cp5-hardened` | End of Lab 5 | `cp4-promoted` plus extended `evals/`, the evals wired into the pipeline, a sample `findings.md` (canned, clearly labelled) and one applied fix. |
| `cp6-queue` | End of Lab 6 | `cp5-hardened` plus `queue/` with the three tickets from `prompts/` and a configured runner, with one pre-run result (labelled as pre-run). |

**Important:** these kits contain the specs, checks, prompts and deploy skeletons. They do **not** contain reference application code. The reference MVP for `cp2-mvp` onward must be built (ideally by running Lab 2 yourself with OpenCode) in prep. Teams with an original problem catch up on Labs 3-6 using a generic reference app (a small HTTP service with `/health`).

## Conventions every kit follows
- Placeholders in `deploy/`: `<TEAM>`, `<REGISTRY>/<IMAGE>:<TAG>`, `<REPO_URL>`, `<INGRESS_CLASS>`, `<INGRESS_HOST>`.
- **[VERIFY]** marks anything that depends on the lab's OpenCode, Flux or NKP version: OpenCode memory/instructions mechanics, non-interactive runs, Flux API versions and status commands, ingress, registry.
- Pen-test prompts are scoped to the team's **own QA namespace** only and need the facilitator's scope confirmation first.
- Acceptance checks run with: `BASE_URL=<url> pytest acceptance -q` or `BASE_URL=<url> ./acceptance/smoke.sh`.
