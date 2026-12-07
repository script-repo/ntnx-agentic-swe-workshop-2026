# Problem: Resource-Sizing Estimator (filled-in example)

> This is an **example** to edit, not a rule. Replace anything that is not true for your team.

**Problem (one sentence):** Sales engineers each size a workload with their own spreadsheet. Two people give two different answers for the same inputs.

**Who has it / who is the user:** Sales engineer preparing a first-pass estimate.

**How they cope today:** Personal spreadsheets with slightly different formulas.

**Path to resolve it (smallest useful fix, the MVP):** A web service that applies one written formula to per-VM inputs, with a headroom percentage, and saves scenarios.

**User stories (max 5):**
1. Compute totals.
2. Apply headroom with rounding up.
3. Default the headroom to 20 percent.
4. Reject invalid inputs.
5. Save and fetch scenarios.

**Data we need (fake data only):** Fake scenarios ('Scenario A') with small round numbers.

**Out of scope (at least 3):**
- Product-specific sizing
- Pricing
- Spreadsheet import

**How we will know it works (3 checks):**
- 10 VMs x 4 vCPU at 0 percent headroom is 40 vCPU.
- 10 VMs x 4 vCPU at 20 percent headroom is 48.
- Fractions round up.

**Two-minute test:** can the Spec Owner explain this out loud in two minutes? If not, cut scope.
