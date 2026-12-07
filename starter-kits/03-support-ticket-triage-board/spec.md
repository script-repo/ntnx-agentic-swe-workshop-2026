# Spec: Support-Ticket Triage Board

> Skeleton with an example filled in. **Edit it.** Max 5 stories. Every story needs at least one runnable check. The agent builds from this file, so say what you mean.

**Service shape:** one HTTP service, JSON in and out, port from the `PORT` environment variable (default 8080), `GET /health` returns 200. One simple data store (file or small database); data may reset on restart in the MVP.

## User stories and acceptance checks

### Story 1: Create a ticket with an automatic priority
As a support agent, I want to create a ticket and have urgent ones flagged P1 automatically so that outages are never missed.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story1_*`
- [ ] `POST /tickets` with title `Service is down` returns 201 and `priority` equal to `P1`.
- [ ] `priority_source` is `rule`.

### Story 2: Apply the P2 rule and the P3 default
As a support agent, I want to have error reports marked P2 and everything else P3 so that the queue reflects urgency.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story2_*`
- [ ] A ticket mentioning `error` is `P2`.
- [ ] `Cannot download report` is `P3` (whole words only).
- [ ] A ticket with no keywords is `P3`.

### Story 3: List tickets most urgent first
As a support agent, I want to see the most urgent tickets at the top so that I work them in order.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story3_*`
- [ ] Given a P3, a P1 and a P2 created in that order, `GET /tickets` lists the P1 before the P2 before the P3.

### Story 4: Override a priority
As a support agent, I want to override the automatic priority so that judgment beats the rules when needed.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story4_*`
- [ ] `PATCH /tickets/{id}` with `P1` returns 200, `priority` is `P1` and `priority_source` is `manual`.
- [ ] An invalid priority returns 400.

### Story 5: Reject invalid tickets
As a support agent, I want to get a clear error for a ticket with no title so that bad data never enters the queue.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story5_*`
- [ ] `POST /tickets` with an empty or missing title returns 400.

## Data model sketch
```
Ticket
  id               server-assigned (increasing)
  title            string, required, non-empty
  body             string, optional
  priority         P1 | P2 | P3
  priority_source  rule | manual
  status           open
```
**Priority rules** (case-insensitive, **whole words** in title + body):
1. Contains `outage` or `down` -> **P1**
2. Else contains `error` or `fail` -> **P2**
3. Else -> **P3**

Whole words only: "download" does **not** match "down".

## API / UI outline
| Method + path | Purpose | Success | Errors |
|---|---|---|---|
| `GET /health` | liveness/readiness | 200 | |
| `POST /tickets` `{"title","body"}` | create + auto-priority | 201 + ticket JSON | 400 empty title |
| `GET /tickets` | list, P1 first, then P2, then P3, oldest first within a priority | 200 + array | |
| `PATCH /tickets/{id}` `{"priority":"P1\|P2\|P3"}` | manual override (`priority_source` becomes `manual`) | 200 + ticket JSON | 400 invalid priority, 404 unknown id |

UI (optional): a sorted table with a priority badge and a dropdown to override.

## Non-goals
- Machine-learning classification (rules only).
- Email ingestion.
- Assignment to agents or SLAs.
- Real customer data (fake data only).
- Login or SSO.

## Done means
- Every check above passes: `BASE_URL=<url> pytest acceptance -q`
- `acceptance/smoke.sh` passes against Dev, QA and Prod.
- `python evals/eval_spec_coverage.py` passes (every story has a test).
