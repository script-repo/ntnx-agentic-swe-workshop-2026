---
id: T1
status: queued
priority: 1
---
# Show a "possible systemic issue" hint
## Why
If several complaints share the same product and issue type, the team should notice a pattern early.
## Done when
- [ ] The complaint page shows "Possible systemic issue: N similar complaints in the last 30 days" when N >= 3 complaints (including this one) share product and issue_type within 30 days of received_date.
- [ ] No hint when N < 3.
- [ ] A pytest test covers both cases in mock mode.
## Allowed paths
app/, tests/
## Result
