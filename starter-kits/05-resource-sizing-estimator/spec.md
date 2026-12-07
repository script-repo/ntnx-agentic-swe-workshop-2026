# Spec: Resource-Sizing Estimator

> Skeleton with an example filled in. **Edit it.** Max 5 stories. Every story needs at least one runnable check. The agent builds from this file, so say what you mean.

**Service shape:** one HTTP service, JSON in and out, port from the `PORT` environment variable (default 8080), `GET /health` returns 200. One simple data store (file or small database); data may reset on restart in the MVP.

## User stories and acceptance checks

### Story 1: Compute totals
As a sales engineer, I want to enter VM counts and per-VM resources so that I get totals instantly.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story1_*`
- [ ] `POST /estimates` with 10 VMs, 4 vCPU, 16 GB RAM, 100 GB storage and `headroom_percent` 0 returns totals 40, 160, 1000.

### Story 2: Apply headroom with rounding up
As a sales engineer, I want to add headroom to the totals so that the estimate is not tight.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story2_*`
- [ ] The same inputs with `headroom_percent` 20 return totals 48, 192, 1200.
- [ ] 1 VM, 1 vCPU and 10 percent headroom returns vCPU 2 (rounded up).

### Story 3: Default the headroom
As a sales engineer, I want to omit the headroom and get a sensible default so that I do less typing.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story3_*`
- [ ] When `headroom_percent` is omitted the response shows 20 and totals match the 20 percent case.

### Story 4: Reject invalid inputs
As a sales engineer, I want to get a clear error when my numbers are not valid so that I fix them.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story4_*`
- [ ] `vms` of 0, a negative `vcpu_per_vm`, a missing field, or `headroom_percent` of 101 returns 400.

### Story 5: Save and fetch scenarios
As a sales engineer, I want to save a scenario and open it later so that I can compare options.

Acceptance (runnable): `acceptance/test_acceptance.py::test_story5_*`
- [ ] `GET /estimates/{id}` returns the same totals that `POST` returned.
- [ ] `GET /estimates` includes the saved estimate.
- [ ] Unknown id returns 404.

## Data model sketch
```
Estimate
  id                 server-assigned
  name               string, required
  vms                integer >= 1
  vcpu_per_vm        integer >= 1
  ram_gb_per_vm      integer >= 1
  storage_gb_per_vm  integer >= 1
  headroom_percent   integer 0-100  (default 20)
  totals             { vcpu, ram_gb, storage_gb }
```
**Formula (illustrative arithmetic only, not a sizing recommendation):**
`total_X = ceil( vms * X_per_vm * (100 + headroom_percent) / 100 )` for each of vCPU, RAM GB and storage GB.
Worked example: 10 VMs, 4 vCPU, 16 GB RAM, 100 GB storage, 20 percent headroom gives vCPU 48, RAM 192 GB, storage 1200 GB.

## API / UI outline
| Method + path | Purpose | Success | Errors |
|---|---|---|---|
| `GET /health` | liveness/readiness | 200 | |
| `POST /estimates` | compute + save | 201 + estimate JSON | 400 invalid input |
| `GET /estimates/{id}` | fetch one | 200 | 404 |
| `GET /estimates` | list | 200 + array | |

UI (optional): one form with the inputs and a results panel that shows the totals.

## Non-goals
- Any product-specific sizing guidance (this is generic arithmetic only; it is not a sizing recommendation).
- Pricing or licensing.
- Login or SSO.
- Importing from spreadsheets.
- Real customer data.

## Done means
- Every check above passes: `BASE_URL=<url> pytest acceptance -q`
- `acceptance/smoke.sh` passes against Dev, QA and Prod.
- `python evals/eval_spec_coverage.py` passes (every story has a test).
