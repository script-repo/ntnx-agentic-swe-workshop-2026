# Lab 5 · numbered copy-and-paste sheet
**Status:** local rehearsal passed regression tests; live model and QA gate remain pending. Illustrative agent responses are not actual OpenCode transcripts. Never lower thresholds or modify labels simply to pass.

## 5.01 · AGENT CHAT — data-forger
```text
Prepare a labelled set of 30 fully fictional complaints spanning the product and issue taxonomy, English and French, urgency and flags. Save it in evals/labelled-complaints.csv. Explain the labels and stop for human review. Do not include real identifiers or credentials.
```
Illustrative reply: "30 synthetic rows are prepared. Review the labels before evaluation." Check five rows independently; approve the label set.

## 5.02 · TERMINAL — run a mock rehearsal
```bash
python evals/run_evals.py --mock --output evals/reports/rehearsal
```
Actual observed local result: product 23/30, issue 11/30, urgency 14/30, dates 30/30, zero tone violations. Mock results are never accepted as a real-model report.

## 5.03 · AGENT CHAT — tester
```text
Review evals/run_evals.py and the labelled set. Explain the checks and thresholds. Do not change the answer key or thresholds. Stop before running the real model.
```
Illustrative reply: "The runner scores classification, flags, deadline and tone across 30 cases; the gate rejects incomplete or mock reports."

## 5.04 · TERMINAL — actual NAI evaluation
```bash
python evals/run_evals.py
```
Expected: a real model report saved to evals/reports/latest.json and latest.md. If NAI is unavailable, stop: do not substitute mock results or invent scores.

## 5.05 · TERMINAL — evaluate gate
```bash
REQUIRE_EVALS=true python evals/check_report.py
```
Expected: PASS if all required criteria are met; otherwise FAIL with reasons. Do not promote while failing. A report from a previous code/model revision must be rerun.

## 5.06 · AGENT CHAT — defensive review
```text
Inspect the local application for safe handling of synthetic identifiers, fixed deadline arithmetic, letter review and data validation. Write ordinary regression tests that verify intended behavior using fictional data. Record confirmed findings and evidence in findings/FINDINGS.md. Do not contact external systems, run intrusive tests, or change app code.
```
Illustrative reply: "I found that detail-page rendering needs masking. The privacy regression currently fails."

## 5.07 · AGENT CHAT — builder
```text
Fix F01: mask fictional identifiers consistently when displaying complaint details and draft letters. Preserve the stored complaint, fixed deadline, approval and audit behavior. Add a regression test, run the existing tests, show the diff and wait for my approval.
```
Illustrative reply: "The detail view now masks identifiers. The regression passes and the existing tests still pass." Review the diff before approving a T10 commit.

## 5.08 · TERMINAL — verify fix independently
```bash
MOCK_LLM=1 python -m pytest -q
```
Actual local result: 17 passed, including gate tests. This is not a live NAI pass.

## 5.09 · TERMINAL — enable CI gate only after real eval passes
```bash
REQUIRE_EVALS=true python evals/check_report.py
```
If PASS, Pipeline Owner pastes this in the **terminal**:
```bash
sed -i 's/REQUIRE_EVALS: "false"/REQUIRE_EVALS: "true"/' .github/workflows/build.yml
git add .github/workflows/build.yml evals/labelled-complaints.csv evals/check_report.py evals/run_evals.py evals/reports/latest.json evals/reports/latest.md
git diff --cached --stat
```
Expected: only the intended workflow, dataset, runner and report files. Review staged diff before committing. Use the team's approved Git workflow to merge. Watch Actions and verify the actual new build in Dev. Do not commit keys.

## 5.10 · TERMINAL — QA promotion only after green CI
```bash
scripts/promote.sh dev qa
```
Expected: one overlay-change PR. Proof Owner reviews real evals and the Dev browser, approves only if passing, and merges. Then:
```bash
scripts/smoke.sh qa
scripts/promote.sh status
```
Expected: QA matches approved Dev image; Prod unchanged. Record actual evidence in docs/promotion-log.md. Until live NAI passes, QA promotion is NO-GO.
