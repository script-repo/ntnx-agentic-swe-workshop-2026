# Lab 7 · Topic 05 Chief of Staff
1. **Facilitator / Browser:** Use /lab7 to save the approved NAI base/model and isolated MCP URL; then Discover and refresh. Expect 3 sources and list_rehearsal_sources/get_rehearsal_source. No outbound/queue control exists.
2. **Browser:** Paste `Summarize the open tasks in the fictional drill.` Expect a draft citing DEMO-LIST-01, referencing two open and one done. Check evidence against the fictional register; nothing enters the mock outbox from Lab 7.
3. **Browser:** Ask `Neptune orbital mechanics quasars`. Expect no supported answer and no provider call. Real action, approval and tool scope remain in the baseline app, not in model output.
4. **Agent chat:** `Identify the evidence supporting the briefing, mark uncertain claims and leave the draft unapproved. Do not dispatch a message, modify a task, or select an MCP tool outside the approved read-only scope.` Expected: annotated review only.
5. **Terminal / facilitator:** `python -m unittest tests.test_lab7_http.ActualHTTP.test_topic05 -v`. Verify the local mock result and retained settings/corpus; actual private model and gateway remain distinct checks.
