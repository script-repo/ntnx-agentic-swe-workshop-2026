# Spec: Customer Onboarding Checklist Portal

> Skeleton with an example filled in. **Edit it.** Max 5 stories. Every story needs at least one runnable check. The agent builds from this file, so say what you mean.

**Service shape:** one HTTP service, JSON in and out, port from the `PORT` environment variable (default 8080), `GET /health` returns 200. One simple data store (file or small database); data may reset on restart in the MVP.

## User stories and acceptance checks

### Story 1: Start an onboarding with the default checklist
As a customer success manager, I want to start an onboarding for a customer so that the steps are visible from day one.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story1_*`
- [ ] `POST /onboardings` returns 201, 5 steps in the default order, none done, `progress` 0 and `status` `in_progress`.
- [ ] An empty customer returns 400.

### Story 2: Mark a step done
As a customer success manager, I want to mark a step done so that we know where we are.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story2_*`
- [ ] `PATCH /onboardings/{id}/steps/1` with `done: true` returns 200 and step 1 is done.

### Story 3: See progress as a percentage
As a customer success manager, I want to see progress as a percentage so that I can report status at a glance.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story3_*`
- [ ] With 2 of 5 steps done, `progress` is 40.

### Story 4: Complete when all steps are done
As a customer success manager, I want to have the onboarding marked complete automatically so that nothing is closed early.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story4_*`
- [ ] With all 5 steps done, `status` is `complete` and `progress` is 100.
- [ ] Setting a step back to `done: false` returns `status` to `in_progress`.

### Story 5: Reject unknown steps and bad input
As a customer success manager, I want to get a clear error for bad requests so that I can fix them.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story5_*`
- [ ] Step number 99 returns 404.
- [ ] `done` set to a string returns 400.
- [ ] Unknown onboarding id returns 404.

## Data model sketch
```
Onboarding
  id         server-assigned
  customer   string, required, non-empty
  steps      array of Step (default 5, below)
  progress   integer 0-100 = round(100 * done_steps / total_steps)
  status     in_progress | complete   (complete when every step is done)

Step
  n          integer, 1-based
  name       string
  done       boolean (default false)
```
Default steps in order: `Kickoff call`, `Accounts created`, `Environment ready`, `Training delivered`, `Sign-off`.

## API / UI outline
| Method + path | Purpose | Success | Errors |
|---|---|---|---|
| `GET /health` | liveness/readiness | 200 | |
| `POST /onboardings` `{"customer": "..."}` | start with default steps | 201 + onboarding JSON | 400 empty customer |
| `GET /onboardings` | list | 200 + array | |
| `GET /onboardings/{id}` | one onboarding | 200 | 404 |
| `PATCH /onboardings/{id}/steps/{n}` `{"done": true\|false}` | mark/unmark a step | 200 + onboarding JSON (progress and status recomputed) | 400 `done` not a boolean, 404 unknown onboarding or step |

UI (optional): a checklist page per customer with checkboxes and a progress bar.

## Non-goals
- Customer logins or portals.
- Custom checklists per customer.
- Notifications.
- Real customer data (fake data only).
- Document uploads.

## Done means
- Every check above passes: `BASE_URL=<url> pytest acceptance -q`
- `acceptance/smoke.sh` passes against Dev, QA and Prod.
- `python evals/eval_spec_coverage.py` passes (every story has a test).
