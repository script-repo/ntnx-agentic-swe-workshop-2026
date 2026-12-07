# Problem: Lab Equipment Check-Out Board (filled-in example)

> This is an **example** to edit, not a rule. Replace anything that is not true for your team.

**Problem (one sentence):** Shared lab equipment gets double-booked and goes missing because the sign-out sheet is a spreadsheet nobody trusts.

**Who has it / who is the user:** Lab users borrowing gear; the lab owner who needs to know who has what.

**How they cope today:** A shared spreadsheet and chat messages.

**Path to resolve it (smallest useful fix, the MVP):** A small web service listing items with status available or checked_out, with check-out, return and history.

**User stories (max 5):**
1. Add an item.
2. Check an item out.
3. Block double-booking.
4. Return an item.
5. See an item's history.

**Data we need (fake data only):** Fake items ('Example Scope 1', 'Example Cable Kit 2'); borrower first names only.

**Out of scope (at least 3):**
- Reservations
- Barcode scanning
- Login/SSO

**How we will know it works (3 checks):**
- Second checkout of the same item returns 409.
- Return of an available item returns 409.
- History lists events oldest first.

**Two-minute test:** can the Spec Owner explain this out loud in two minutes? If not, cut scope.
