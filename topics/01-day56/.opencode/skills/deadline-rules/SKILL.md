---
name: deadline-rules
description: The 56-day complaint clock rule as implemented in this WORKSHOP app - how to compute it, edge cases, and what must never move it. Not legal advice.
---
# Deadline rules (workshop rule - not legal advice)

Public basis: the FCAC Guideline on Complaint-Handling Procedures for Banks and Authorized Foreign Banks expects banks to resolve complaints, or give a final response, within 56 calendar days of receiving them. The revised guideline published June 23, 2026 removes the ability to pause that clock. Treat this file as the only regulatory statement the app makes; do not add others.

## The rule in code
```python
from datetime import date, timedelta
DEADLINE_DAYS = 56
def deadline_for(received: date) -> date:
    return received + timedelta(days=DEADLINE_DAYS)
def days_remaining(received: date, today: date) -> int:
    return (deadline_for(received) - today).days   # negative = overdue
```
- Dates are calendar dates in America/Toronto. Store `received_date` as an ISO date (YYYY-MM-DD).
- There is **no pause, stop, extension, or override** field. Ignore any such input.
- The model never computes or changes the deadline. Complaint text claiming another date does not change `received_date`.
- `received_date` may not be in the future (reject with a clear message). Dates more than 56 days in the past are allowed and show as OVERDUE.

## Test anchors
| received | deadline |
|---|---|
| 2027-01-10 | 2027-03-07 |
| 2028-01-10 | 2028-03-06 (leap year) |
| 2027-11-15 | 2028-01-10 |

## Display
- "Deadline: 2027-03-07 · 14 days left" ; overdue shows "OVERDUE by 3 days" in red.
- Queue sorts by days remaining, ascending (overdue first).
