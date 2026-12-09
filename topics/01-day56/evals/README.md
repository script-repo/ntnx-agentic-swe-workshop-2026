# Evaluation workflow
- Review the 30 fictional rows in labelled-complaints.csv with the Proof Owner.
- Use python evals/run_evals.py --mock --output evals/reports/rehearsal for a local dry run (never a real-model pass).
- Run python evals/run_evals.py with the configured NAI endpoint/model and no MOCK_LLM=1. Save the real report as latest.json and latest.md.
- REQUIRE_EVALS=true python evals/check_report.py checks report shape, complete case evidence, expected dataset hash, threshold, zero pending cases and all deadline/tone checks.
- Re-run the real evaluation after source/model changes. The report is evidence, not an independent attestation of the model call.
- Defensive privacy regression and gate tests are included in cp5-hardened. This is not a penetration-test certification.
