# Problem: Site-Visit Inspection Checklist (filled-in example)

> This is an **example** to edit, not a rule. Replace anything that is not true for your team.

**Problem (one sentence):** Inspections are done on paper forms. Results can't be searched, and failed items get lost.

**Who has it / who is the user:** Inspector doing the walk-through; manager reading the outcome.

**How they cope today:** Paper forms scanned later, or typed into a spreadsheet.

**Path to resolve it (smallest useful fix, the MVP):** A web service with a six-item checklist per visit, pass/fail/na answers, completion rules, and a report.

**User stories (max 5):**
1. Start a visit.
2. Answer an item.
3. Require a note on a fail.
4. Block completion until all are answered.
5. Get a report.

**Data we need (fake data only):** Fake sites ('Example Site 1'), inspector first names.

**Out of scope (at least 3):**
- Photos
- Offline mode
- PDF export

**How we will know it works (3 checks):**
- Fail without a note returns 400.
- Completing with an unanswered item returns 409.
- Report counts add up to 6.

**Two-minute test:** can the Spec Owner explain this out loud in two minutes? If not, cut scope.
