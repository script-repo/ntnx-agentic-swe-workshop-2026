---
id: T2
status: queued
priority: 2
---
# Mask account-number-like strings in the audit log view
## Why
Lab 5 finding (example): long digit strings from complaint text appear unmasked in the audit view.
## Done when
- [ ] Any run of 8+ digits, any `ACCT-` identifier, and any NNN-NNN-NNN pattern is shown masked (keep last 4 characters, e.g. `********5678`) in the audit log view and `/api/complaints`.
- [ ] Stored complaint text is unchanged (masking is display-only).
- [ ] Tests use the fake values ACCT-0000-4821, 000012345678, 000-000-000.
## Allowed paths
app/, tests/
## Result
