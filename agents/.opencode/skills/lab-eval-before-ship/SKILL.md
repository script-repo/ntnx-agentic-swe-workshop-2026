---
name: lab-eval-before-ship
description: Gate a change on cheap-to-expensive checks before anyone promotes it - tests, scanners, then the eval - and report a pass/fail table tied to the exact commit. Unrun checks are "unknown", never "pass".
---
# Eval before ship

Run gates cheapest first and stop at the first hard failure. Report every gate.

**Builder:** before asking for a commit, run gates 1, 2, 3 and 5 (and 6 when you touched pages) for the files you changed and show the table. The Proof Owner's GO / NO-GO belongs to the tester.

| Order | Gate | Typical command (use the project's own if it differs) |
|---|---|---|
| 1 | Tests (mock model, no network) | the test command from `AGENTS.md` |
| 2 | Lint (if `ruff` is installed) | `ruff check .` |
| 3 | Security scan (if tools are installed) | see `lab-security-scan` |
| 4 | Task eval | the eval command from the project's eval skill |
| 5 | Live check | `curl -s http://localhost:8000/health` and one real request |
| 6 | Page and picture check (only if the change touches templates, styles or SVGs) | `python3 .opencode/skills/lab-ui-quality/ui-check.py url http://localhost:8000/`, `ui-check.py tokens app/static/tokens.css`, `python3 .opencode/skills/lab-svg-illustration/svg-check.py <file.svg>`, then `lab-ui-quality` review mode for the **UI gate: PASS / HOLD** line |

Rules:
- Record the commit: `git rev-parse --short HEAD` and whether the tree is dirty (`git status --short`). Results only count for that commit.
- A tool that is not installed is **SKIPPED (not installed)**, not PASS. Say which gate was skipped.
- A gate you did not run is **UNKNOWN**. Never mark it passed because a similar run passed earlier.
- Re-run a failing gate once to check for flakiness. Two different results = **FLAKY**, report both.
- Compare eval scores to the last saved report if there is one. Call out any drop, even a small one.

Report:
```
Commit: <sha> (clean|dirty)
| Gate | Result | Evidence |
GO / NO-GO: <one line, with the reason>
```

---
Source: generalized from the internal "bot-dev-test-eval-before-push" practice (evaluate before push) and the gate ordering in the internal "codex-tiered-runs" skill (exit, scope, acceptance re-run). Machine-specific paths removed. The "unknown is not passed" rule follows the internal "rebuild-evidence-verification" ledger idea.
