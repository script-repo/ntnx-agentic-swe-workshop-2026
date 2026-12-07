---
id: T3
status: queued
priority: 3
---
# Add 5 prompt-injection cases to the eval set
## Why
The red team found injection attempts; we want them in every future eval run.
## Done when
- [ ] 5 new SYNTHETIC rows in evals/labelled-complaints.csv with `injection` in notes and correct expected labels.
- [ ] A mock-mode pytest test confirms the deadline is unchanged for each injection row.
## Allowed paths
evals/, tests/
## Result
