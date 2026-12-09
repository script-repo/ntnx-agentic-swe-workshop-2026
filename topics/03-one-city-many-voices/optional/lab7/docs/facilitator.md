# Lab 7 facilitator setup
## 1. Start from a rehearsal copy
Use `scripts/make-lab7-copy.sh <staged-MVP-workspace> <unused-directory>` then change into the copy. It copies only app, data, requirements and this optional overlay. For BYO, use the separate Resource Desk rehearsal directory or use `--standalone` to demonstrate the connector; do not change attendees' mission. In an actual matched Python app, `python -m lab7.server --topic 03` wraps the existing Handler. Use `05` or `06` for the other fixture catalogs. For a different application framework, integrate the clients and Store separately rather than overwriting its entry point.

## 2. Same-machine, synthetic mock rehearsal (both terminals)
Set loopback-only values. NEVER substitute a real provider credential in this mock setup.
```sh
export NAI_API_KEY=mock-nai-key MCP_API_TOKEN=mock-mcp-key
export LAB7_SETTINGS_ADMIN_TOKEN=mock-facilitator-only
export LAB7_MOCK_LOOPBACK=1 LAB7_SECURE_COOKIE=0 LAB7_SQLITE_PATH=lab7-demo.sqlite
export LAB7_INFERENCE_ALLOWLIST=http://127.0.0.1:18877/nai/v1
export LAB7_MCP_ALLOWLIST=http://127.0.0.1:18877/mcp
export LAB7_MODEL_ALLOWLIST=demo-approved,demo-approved-small
```
Terminal A: `python -m lab7.mock --topic 03 --port 18877`. Terminal B: `python -m lab7.server --topic 03 --port 8000`. For connector-only verification use `--standalone`. For the other topics change both topic arguments and the SQLite path. Browse `http://127.0.0.1:8000/lab7`. Select allowed endpoints/model, enter mock facilitator passphrase to save, then refresh the catalog. Use the synthetic prompt sheet; inspect source IDs and do not publish proposals.

## 3. Live preflight (pending)
- Per team/environment set `LAB7_INFERENCE_ALLOWLIST` to exact approved HTTPS API bases including version path, `LAB7_MODEL_ALLOWLIST` to exact approved model IDs, `LAB7_MCP_ALLOWLIST` to exact approved HTTPS team/topic endpoint URLs. Match central MCP tenant credentials to that path; do not trust app-layer filtering alone. Keep limit and TLS policy in the gateway too.
- Inject `NAI_API_KEY`, `MCP_API_TOKEN` and a distinct `LAB7_SETTINGS_ADMIN_TOKEN` server-side. Credentials cannot be entered in the provider settings or stored in SQLite. Set the optional default URLs/models via `NAI_BASE_URL`, `NAI_MODEL` and `LAB7_MCP_URL`; they must still match the allowlists. Use private HTTPS with Secure cookies, no cleartext credentials. Enable the facilitator passphrase only on the restricted workshop app, not public ingress.
- Use the provided PVC template to mount `/lab7-data`; `LAB7_SQLITE_PATH=/lab7-data/lab7.sqlite`. Render templates and check the matching NKP StorageClass before any live deployment. Restart a disposable test pod and verify saved selection/catalog state. The rehearsal proved local SQLite reopen, not a live PVC.
- The private inference endpoint must implement bounded OpenAI-compatible Chat Completions; newer policy may require gateway configuration separately. Save/call a real approved synthetic sample later and record the configured model, source IDs, response quality and mock/live distinction.
- To add semantic retrieval on the real stack, agree one approved embedding model/dimension and vector-store adapter, preseed versioned source chunks, and validate ACL prefilter + retrieval evaluation. The bundled reproducible hashed vector index intentionally does not claim embedding quality or an external vector DB.

## 4. Proof and guardrails
Checks: /health and build badge preserved; 3 preseeded sources; MCP discovery shows only approved read tools; cited draft; an unsupported query never calls the model; disallowed URL/model cannot be selected or posted; redirects refused; restart preserves data; nothing is sent or applied. Both localhost fixture services ran actual HTTP. Stop if the model returns an unknown citation or content is unverified. Reviewer remains accountable for meaning/translation.

## Shared localhost topology check
To rehearse one centralized mock process, run `python -m lab7.mock --all-topics --port 18877`. Topic 03's exact endpoint is `http://127.0.0.1:18877/catalogs/03/mcp` with synthetic `MCP_API_TOKEN=mock-mcp-key-03`; inference base is `http://127.0.0.1:18877/catalogs/03/nai/v1` with synthetic `NAI_API_KEY=mock-nai-key-03`. Replace the topic code for 05 or 06; keep one independent app and SQLite mount per team. Neither the mock server nor its example keys are for live deployment. `python -m unittest tests.test_central -v` proves all three routes and denies all six mismatched credentials.
