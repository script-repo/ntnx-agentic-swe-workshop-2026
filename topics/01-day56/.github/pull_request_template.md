## What is changing
<!-- Promotion PRs are filled in by scripts/promote.sh. Feature PRs: one line per change. -->

## Go / No-Go (Proof Owner completes before merging a QA or Prod promotion)
- [ ] Gate 1 - Tests: CI is green for this exact tag
- [ ] Gate 2 - Evals: `evals/reports/latest.json` passes `python evals/check_report.py` (Lab 5 onward)
- [ ] Gate 3 - Human check: smoke test passed in the source environment (`scripts/smoke.sh <env>`) and the acknowledgement letter was read by a person

Decision: GO / NO-GO   ·   Proof Owner: ______   ·   Time: ______
