# Spec: Site-Visit Inspection Checklist

> Skeleton with an example filled in. **Edit it.** Max 5 stories. Every story needs at least one runnable check. The agent builds from this file, so say what you mean.

**Service shape:** one HTTP service, JSON in and out, port from the `PORT` environment variable (default 8080), `GET /health` returns 200. One simple data store (file or small database); data may reset on restart in the MVP.

## User stories and acceptance checks

### Story 1: Start a visit
As an inspector, I want to start a visit for a site so that I have the checklist ready.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story1_*`
- [ ] `POST /visits` returns 201 with 6 items, each with `result` null, and `status` `open`.
- [ ] An empty site or inspector returns 400.

### Story 2: Answer an item
As an inspector, I want to mark an item pass, fail or na so that the result is recorded.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story2_*`
- [ ] `PATCH /visits/{id}/items/1` with `pass` returns 200 and item 1 shows `pass`.
- [ ] An invalid result such as `maybe` returns 400.
- [ ] Item 99 returns 404.

### Story 3: Require a note on a fail
As an inspector, I want to be required to explain a failure so that the follow-up is clear.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story3_*`
- [ ] `result: fail` with an empty note returns 400.
- [ ] `result: fail` with a note returns 200.

### Story 4: Block completion until all items are answered
As a manager, I want to know a completed visit is complete so that no item is skipped.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story4_*`
- [ ] `POST /visits/{id}/complete` with unanswered items returns 409.
- [ ] After all 6 are answered it returns 200 and `status` is `complete`.

### Story 5: Get a report
As a manager, I want to see counts and the failed items so that I know what to act on.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story5_*`
- [ ] `GET /visits/{id}/report` returns counts that add up to the answered items.
- [ ] The failed items are listed with their notes.

## Data model sketch
```
Visit
  id          server-assigned
  site        string, required, non-empty
  inspector   string, required, non-empty
  status      open | complete
  items       array of Item (default 6, below)

Item
  n           integer, 1-based
  label       string
  result      null | pass | fail | na
  note        string (required and non-empty when result is fail)
```
Default items: `Entrance clear`, `Signage visible`, `Equipment labelled`, `Power connections tidy`, `Emergency exit unblocked`, `Housekeeping acceptable`.

## API / UI outline
| Method + path | Purpose | Success | Errors |
|---|---|---|---|
| `GET /health` | liveness/readiness | 200 | |
| `POST /visits` `{"site","inspector"}` | start a visit | 201 + visit JSON | 400 empty site or inspector |
| `GET /visits/{id}` | one visit | 200 | 404 |
| `PATCH /visits/{id}/items/{n}` `{"result","note"}` | answer an item | 200 + visit JSON | 400 invalid result or fail without note, 404 unknown visit or item |
| `POST /visits/{id}/complete` | finish the visit | 200 (`status: complete`) | 409 if any item unanswered, 404 |
| `GET /visits/{id}/report` | summary | 200 `{site, inspector, counts:{pass,fail,na}, failed:[{n,label,note}]}` | 404 |

UI (optional): a checklist form with pass/fail/na buttons and a report view.

## Non-goals
- Photos or attachments.
- Offline mode.
- Login or SSO.
- Real site or inspector data (fake data only).
- PDF export.

## Done means
- Every check above passes: `BASE_URL=<url> pytest acceptance -q`
- `acceptance/smoke.sh` passes against Dev, QA and Prod.
- `python evals/eval_spec_coverage.py` passes (every story has a test).
