# 2 · Build and verify the synthetic planner MVP
**01 OpenCode chat**
> Build the five approved Vegetation Triage stories one change at a time. Use Python, SQLite and the supplied synthetic CSV. Keep health and the build badge. Parse only the controlled labels; rank in code; expose no dispatch, safety advice or real asset data. An override requires a reason and resets approval. Only approvals made by a person can enter the stamped draft export. Add tests; do not push or deploy. Summarize the diff.

Expected: working intake, ranks/filter, durable audit, approval and export, with evidence. Cloud mock is deterministic and not NAI.

**02 VS Code terminal**
```bash
python -m unittest discover -s tests -v
INFERENCE_MODE=mock python -m app.main
```
If catching up with facilitator approval, stop the server, commit your current work and verify a clean status before running `scripts/catch-up.sh cp2-mvp APPLY`.

**03 VS Code terminal, second window**
```bash
curl -fsS --data-urlencode batch@data/patrol-notes.csv http://127.0.0.1:8000/intake
curl -fsS 'http://127.0.0.1:8000/?hazard=danger+tree'
```
Expected: three danger-tree rows, 20 total unfiltered. Browser: move a low-ranked row with reason, reload, approve one row and download the draft. Verify only that row and its stamp appear. No application auth: isolated synthetic lab only.
