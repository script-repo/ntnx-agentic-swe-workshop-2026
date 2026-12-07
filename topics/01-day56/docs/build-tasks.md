# Lab 2 build tasks (one task = one commit)
Use `/build-task <n>` in OpenCode with the builder agent.

| # | Task | Done when |
|---|---|---|
| 1 | Swap the hello app for a FastAPI skeleton (keep `python -m app.main`, keep `/health` = ok), add fastapi/uvicorn/jinja2/httpx/python-multipart to requirements.txt | `MOCK_LLM=1 python -m pytest -q` passes; `/health` returns ok |
| 2 | Complaint form on `/` + `POST /complaints` saves text, received_date, channel to SQLite (`DB_PATH`); `GET /complaints/{id}` shows it | Story 1 check passes |
| 3 | Deadline: `deadline_for()` and `days_remaining()` per the deadline-rules skill; show on the complaint page; reject future dates | Test anchors pass (2027-01-10 -> 2027-03-07; 2028-01-10 -> 2028-03-06) |
| 4 | Classification via the private endpoint (nai-inference-client skill) + mock classifier for MOCK_LLM=1; show labels and reasons | Story 2 check passes in mock mode; one real call works on the VM |
| 5 | Draft acknowledgement (ack-letter-style skill) with post-checks: deadline date present, no banned phrases | Story 4 check passes |
| 6 | Approve / Edit / Reject buttons, `POST /complaints/{id}/decision`, audit log table (who, when, action, before/after) | Story 5 decision check passes |
| 7 | Queue view on `/` sorted by days remaining (overdue first) + `GET /api/complaints` JSON with account numbers masked | Story 5 queue check passes |
