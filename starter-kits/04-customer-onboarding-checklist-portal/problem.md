# Problem: Customer Onboarding Checklist Portal (filled-in example)

> This is an **example** to edit, not a rule. Replace anything that is not true for your team.

**Problem (one sentence):** Customers fall through the cracks during onboarding because the checklist is a document and nobody knows which steps are done.

**Who has it / who is the user:** Customer success manager running the onboarding.

**How they cope today:** A copied document per customer; progress is asked about in chat.

**Path to resolve it (smallest useful fix, the MVP):** A web service where each onboarding has a fixed 5-step checklist, with progress and a complete status.

**User stories (max 5):**
1. Start an onboarding with the default checklist.
2. Mark a step done.
3. See progress as a percentage.
4. Complete when all steps are done.
5. Reject unknown steps and bad input.

**Data we need (fake data only):** Fake customers ('Example Customer A').

**Out of scope (at least 3):**
- Customer logins
- Custom checklists
- Notifications

**How we will know it works (3 checks):**
- New onboarding has 5 steps, none done.
- 2 of 5 done is 40 percent.
- Status becomes complete only when all 5 are done.

**Two-minute test:** can the Spec Owner explain this out loud in two minutes? If not, cut scope.
