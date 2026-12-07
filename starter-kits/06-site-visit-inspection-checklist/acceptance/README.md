# Acceptance checks

Two simple, stack-agnostic ways to check the running service. Both take the service address in `BASE_URL`.

| File | What it does | Run |
|---|---|---|
| `smoke.sh` | curl: health, create, list. 10 seconds. | `BASE_URL=http://localhost:8080 ./acceptance/smoke.sh` |
| `test_acceptance.py` | pytest, one test per user story in `spec.md` (`test_story1_...` to `test_story5_...`). Standard library plus pytest. | `BASE_URL=http://localhost:8080 pytest acceptance -q` |

- Run against local, Dev, QA and Prod by changing `BASE_URL`. That is the promotion evidence for Lab 4.
- The tests create their own data with unique names, so they are safe to re-run on shared data.
- `GET /health` must return 200. The deploy skeleton uses it for readiness.
- If a check disagrees with your spec, fix the spec and the check **together**, and say why in the commit message.
