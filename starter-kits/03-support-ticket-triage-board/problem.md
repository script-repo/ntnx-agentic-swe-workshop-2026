# Problem: Support-Ticket Triage Board (filled-in example)

> This is an **example** to edit, not a rule. Replace anything that is not true for your team.

**Problem (one sentence):** Support tickets land in one queue in arrival order. Outage reports wait behind routine questions.

**Who has it / who is the user:** Support staff working the queue.

**How they cope today:** A shared inbox sorted by arrival time; urgency is judged by eye.

**Path to resolve it (smallest useful fix, the MVP):** A web service that creates tickets, sets a priority from whole-word keyword rules, and lists the most urgent first.

**User stories (max 5):**
1. Create a ticket with an automatic priority.
2. Apply the P2 rule and the P3 default.
3. List tickets most urgent first.
4. Override a priority manually.
5. Reject invalid tickets.

**Data we need (fake data only):** Fake tickets such as 'Service is down' or 'Cannot download report'.

**Out of scope (at least 3):**
- ML classification
- Email ingestion
- SLA timers

**How we will know it works (3 checks):**
- 'Service is down' becomes P1.
- 'Cannot download report' is P3 (whole words only).
- List order is P1, then P2, then P3.

**Two-minute test:** can the Spec Owner explain this out loud in two minutes? If not, cut scope.
