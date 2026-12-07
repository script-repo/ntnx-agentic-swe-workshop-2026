---
name: lab-unattended-run
description: Rules for working with nobody watching (queue tickets, scripted opencode run) - stay inside scope, gate on tests, retry at most once, check the diff only touches allowed paths, and stop with a clear BLOCKED instead of guessing.
---
# Unattended run discipline

Nobody can answer questions during an unattended run. Every rule below exists so a human can trust what they find later.

## Before starting
- Restate the ticket's "Done when" to yourself. If it is unclear, or needs files outside the paths the ticket and the project's queue protocol allow, write `BLOCKED: <reason>` and stop.
- Never ask questions, never wait for input, never open a browser or fetch from the web.

## Gates, in order (stop at the first hard failure)
1. **Scope gate** - `git status --short` and `git diff --name-only` list only allowed paths. If a file outside them changed, undo your own edit to it with the edit tool. If you cannot, write `BLOCKED: out-of-scope change in <file>` and stop.
2. **Test gate** - the project's test command with the mock model passes.
3. **Lint gate (if installed)** - `ruff check .` has no new errors in files you touched.
4. **Acceptance gate** - re-read "Done when" and check each line against observed output. Something you could not check is listed as "not verified".

## Retry and stop rules
- At most **one** fix attempt after a failing gate. If it still fails: `BLOCKED: <gate> failing` plus the last 20 lines of output.
- Stop before your step budget runs out. If about 80% is used, stop and write a handoff (`lab-handoff-brief`).
- Never commit, push, merge, promote or touch deploy, pipeline, agent, or script files. The wrapper script and a human do that.

## Result section
Use the Result format from the topic's queue protocol if it has one. The status is always one of `DONE`, `PARTIAL` or `BLOCKED` (for example `Status: BLOCKED: tests failing`). Then: files changed, gate results (PASS / FAIL / SKIPPED), anything a human should look at, under a line `Needs attention:`.

---
Source: generic gate and retry rules adapted from the internal "codex-tiered-runs" skill (exit, scope via `git diff --name-only`, acceptance re-run, bounded retries) and the internal "harness-handoff-verify" skill. Machine-specific paths, tiers and tools were removed.
