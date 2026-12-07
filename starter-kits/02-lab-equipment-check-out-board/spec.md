# Spec: Lab Equipment Check-Out Board

> Skeleton with an example filled in. **Edit it.** Max 5 stories. Every story needs at least one runnable check. The agent builds from this file, so say what you mean.

**Service shape:** one HTTP service, JSON in and out, port from the `PORT` environment variable (default 8080), `GET /health` returns 200. One simple data store (file or small database); data may reset on restart in the MVP.

## User stories and acceptance checks

### Story 1: Add an item
As a lab owner, I want to add an item to the inventory so that it can be borrowed.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story1_*`
- [ ] `POST /items` with a name returns 201 and `status` equal to `available`.
- [ ] An empty name returns 400.

### Story 2: Check an item out
As a borrower, I want to check an item out under my name so that everyone knows who has it.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story2_*`
- [ ] `POST /items/{id}/checkout` with a borrower returns 200, `status` is `checked_out` and `borrower` is set.
- [ ] A missing borrower returns 400.

### Story 3: Block double-booking
As a lab owner, I want to stop a second person checking out an item already out so that two people never think they have the same item.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story3_*`
- [ ] A second checkout of the same item returns 409.
- [ ] The item's borrower is unchanged after the rejected checkout.

### Story 4: Return an item
As a borrower, I want to return an item so that others can borrow it.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story4_*`
- [ ] `POST /items/{id}/return` returns 200 and `status` is `available`.
- [ ] Returning an item that is not checked out returns 409.

### Story 5: See an item's history
As a lab owner, I want to see who took an item and when so that I can follow up on missing gear.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story5_*`
- [ ] `GET /items/{id}/history` lists events oldest first with `action` and `who`.
- [ ] After one checkout and one return it lists exactly two events.

## Data model sketch
```
Item
  id        server-assigned
  name      string, required, non-empty
  status    available | checked_out   (default: available)
  borrower  string or null (set while checked_out)

Event (history)
  item_id, action (checkout | return), who (string), at (timestamp)
```

## API / UI outline
| Method + path | Purpose | Success | Errors |
|---|---|---|---|
| `GET /health` | liveness/readiness | 200 | |
| `POST /items` `{"name": "..."}` | add an item | 201 + item JSON (`status: available`) | 400 empty name |
| `GET /items?status=<s>` | list (optionally filtered) | 200 + array | |
| `POST /items/{id}/checkout` `{"borrower": "..."}` | check out | 200 + item (`status: checked_out`) | 400 missing borrower, 404 unknown id, 409 already checked out |
| `POST /items/{id}/return` | return | 200 + item (`status: available`) | 404 unknown id, 409 not checked out |
| `GET /items/{id}/history` | events oldest first | 200 + array of `{action, who, at}` | 404 unknown id |

UI (optional): one table of items with status and a check-out / return button per row.

## Non-goals
- Barcode or RFID scanning.
- Reservations for future dates.
- Login or SSO.
- Real asset records (fake data only).
- Reminder emails.

## Done means
- Every check above passes: `BASE_URL=<url> pytest acceptance -q`
- `acceptance/smoke.sh` passes against Dev, QA and Prod.
- `python evals/eval_spec_coverage.py` passes (every story has a test).
