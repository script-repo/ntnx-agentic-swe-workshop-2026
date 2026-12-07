# Spec: Partner Deal-Intake Tracker

> Skeleton with an example filled in. **Edit it.** Max 5 stories. Every story needs at least one runnable check. The agent builds from this file, so say what you mean.

**Service shape:** one HTTP service, JSON in and out, port from the `PORT` environment variable (default 8080), `GET /health` returns 200. One simple data store (file or small database); data may reset on restart in the MVP.

## User stories and acceptance checks

### Story 1: Submit a deal
As a partner manager, I want to submit a deal with partner, title and value so that it is tracked and I can see its status.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story1_*`
- [ ] `POST /deals` with valid fields returns 201 and a JSON body with an `id` and `status` equal to `submitted`.
- [ ] The same deal is returned by `GET /deals`.

### Story 2: List and filter deals
As a reviewer, I want to list deals and filter them by status so that I can see what needs my attention.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story2_*`
- [ ] `GET /deals?status=submitted` returns only deals whose status is `submitted`.
- [ ] A deal moved to `in_review` no longer appears in the `submitted` filter.

### Story 3: Move a deal through review
As a reviewer, I want to move a deal from submitted to in_review to approved or rejected so that everyone knows the decision.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story3_*`
- [ ] `PATCH /deals/{id}` with `in_review` on a submitted deal returns 200.
- [ ] Moving a `submitted` deal directly to `approved` returns 409.
- [ ] Patching an unknown id returns 404.

### Story 4: Reject bad input
As a partner manager, I want to get a clear error when my submission is invalid so that I can fix it.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story4_*`
- [ ] Missing `partner`, empty `title`, or negative `value` returns 400.
- [ ] Nothing is stored for a rejected submission.

### Story 5: See counts per status
As a reviewer, I want to see how many deals are in each status so that I can spot the backlog.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story5_*`
- [ ] `GET /deals/summary` returns all four status keys with integer counts.
- [ ] Submitting one deal increases `submitted` by exactly 1.

## Data model sketch
```
Deal
  id            integer or string, server-assigned
  partner       string, required, non-empty
  title         string, required, non-empty
  value         integer >= 0, required
  status        one of: submitted | in_review | approved | rejected   (default: submitted)
  created_at    timestamp, server-assigned
```
Allowed status moves: `submitted -> in_review`, `in_review -> approved`, `in_review -> rejected`. Anything else is a conflict.

## API / UI outline
| Method + path | Purpose | Success | Errors |
|---|---|---|---|
| `GET /health` | liveness/readiness | 200 | |
| `POST /deals` | submit a deal | 201 + deal JSON | 400 invalid input |
| `GET /deals?status=<s>` | list (optionally filtered) | 200 + JSON array | 400 unknown status |
| `PATCH /deals/{id}` body `{"status": "..."}` | move along the review path | 200 + deal JSON | 404 unknown id, 400 unknown status, 409 illegal move |
| `GET /deals/summary` | counts per status | 200 `{"submitted":n,"in_review":n,"approved":n,"rejected":n}` | |

UI (optional for MVP): one page with a submit form, a status filter, and the summary counts.

## Non-goals
- Real login or SSO (use a single shared lab user, if any).
- Email notifications.
- File attachments.
- Real partner or customer data (fake data only).
- Reporting beyond the summary counts.

## Done means
- Every check above passes: `BASE_URL=<url> pytest acceptance -q`
- `acceptance/smoke.sh` passes against Dev, QA and Prod.
- `python evals/eval_spec_coverage.py` passes (every story has a test).
