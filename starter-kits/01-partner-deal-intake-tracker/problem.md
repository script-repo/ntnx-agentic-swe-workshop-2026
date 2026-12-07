# Problem: Partner Deal-Intake Tracker (filled-in example)

> This is an **example** to edit, not a rule. Replace anything that is not true for your team.

**Problem (one sentence):** Partner managers send deal requests by email and spreadsheet. Reviewers cannot tell which requests are new, in review, or decided.

**Who has it / who is the user:** Partner manager (submits) and deal reviewer (decides).

**How they cope today:** A shared spreadsheet and an email thread per deal. Statuses are typed by hand and often stale.

**Path to resolve it (smallest useful fix, the MVP):** A small web service where a partner manager submits a deal and a reviewer moves it through review. A summary page shows counts per status.

**User stories (max 5):**
1. Submit a deal.
2. List and filter deals by status.
3. Move a deal through the review path.
4. Reject invalid submissions.
5. See counts per status.

**Data we need (fake data only):** Fake partners ('Example Partner A'), fake deal titles, values between 1 and 100000.

**Out of scope (at least 3):**
- Login/SSO
- Email notifications
- File attachments

**How we will know it works (3 checks):**
- POST /deals returns 201 with status 'submitted'.
- Illegal status moves return 409.
- GET /deals/summary counts match the data.

**Two-minute test:** can the Spec Owner explain this out loud in two minutes? If not, cut scope.
