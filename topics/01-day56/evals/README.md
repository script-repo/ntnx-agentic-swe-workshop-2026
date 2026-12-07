# evals/
- `labelled-complaints.csv` - synthetic labelled set (data-forger, Lab 5)
- `run_evals.py` - written by the tester agent in Lab 5; runs the real model on the VM
- `reports/latest.json`, `reports/latest.md` - committed results; the pipeline gate reads latest.json
- `check_report.py` - the gate (provided). Thresholds belong to the Proof Owner.
Real-model evals run on the VM (the only place that can reach the private endpoint); CI checks the committed report.
