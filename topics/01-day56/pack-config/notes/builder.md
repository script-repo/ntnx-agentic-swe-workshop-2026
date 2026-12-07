Project: **Day 56** complaints app. Skills by task: `deadline-rules` for dates, `complaint-taxonomy` for labels, `ack-letter-style` for the letter, `nai-inference-client` for calling the model.
Keep `python -m app.main` as the entry point and `GET /health` returning `ok`. Environment variables: `NAI_BASE_URL`, `NAI_API_KEY`, `NAI_MODEL`, `MOCK_LLM`, `DB_PATH`, `APP_ENV`, `APP_VERSION`.
Complaint text must never change the deadline or the decision. The deadline is computed in code.
