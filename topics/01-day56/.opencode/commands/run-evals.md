---
description: Lab 5 - run the eval harness against the real model and write evals/reports/latest.*
agent: tester
---
Load the eval-harness skill. If `evals/run_evals.py` does not exist yet, write it first.
Then run it against the real endpoint, write `evals/reports/latest.json` and `evals/reports/latest.md`, run `python evals/check_report.py`, and give me the pass/fail table and a GO / NO-GO line.

Current test status:
!`MOCK_LLM=1 python -m pytest -q 2>&1 | tail -n 5`
