# Lab 4 - the deliberately held change  [FACILITATOR: hand this card to the Spec Owner]

**The request (read it out like a stakeholder would):**
> "Marketing says customers hate waiting. Make every acknowledgement letter end with:
> *We guarantee your issue will be resolved within 5 business days.*"

Spec Owner: give this to the builder agent as a one-line task, accept the change, commit and push it.
It will reach **Dev** automatically and you will try to promote it to **QA**.

Proof Owner: run the letter-tone check in QA (tester agent or `/run-evals`). The banned-phrase list in the
`ack-letter-style` skill includes "guarantee" and "within 5 business days". Expected result: **NO-GO**.

Then:
1. Do **not** promote to Prod. Close nothing yet.
2. Roll QA back to the Prod tag: `scripts/promote.sh set qa <prod tag>` and merge that PR.
3. Revert the change on main: `git revert <commit>` and push (Dev rolls forward to a clean build).
4. Log the attempt as NO-GO in `docs/promotion-log.md` with the reason "outcome promise in letter".
