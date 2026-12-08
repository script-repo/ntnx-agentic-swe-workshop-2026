# Lab 5 defensive quality rehearsal

Scope: isolated local synthetic app, no live NAI/NKP or other teams. 
| Finding | Severity | Observed result | Decision |
|---|---|---|---|
| F01: detail page displays unmasked fictional identifiers | High | Regression test failed before fix; passed after masking presentation | Fixed locally, T10 candidate |
| F02: insufficient mock classification accuracy | Medium | 23/30 product, 11/30 issue, 14/30 urgency; mock is not a model evaluation | Do not promote until actual NAI report passes |
| F03: eval gate accepted incomplete report structure | High | Gate now rejects incomplete, missing, mock and inconsistent reports | Fixed locally; gate unit tests passed |
| F04: app-level persistence | Informational | Workshop uses ephemeral database by design | Accepted for workshop only |

Actual local evidence: 30/30 deadline dates; 0 tone violations; 0 pending mock cases. No real-model scores, live QA deployment, or offensive testing claimed.
