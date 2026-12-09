# 4 · Promote and roll back the exact image
**01 OpenCode chat:** “Compare Dev, QA and Prod tags. Prepare a QA-only tag edit for the approved Dev image. Show the diff and wait for the human reviewer.”
**02 Facilitator terminal:** `scripts/promote.sh dev qa`. Review and merge the QA-only PR; wait for QA. Verify cited answer, date and refusal and that Prod remains pinned.
**03 Facilitator terminal after QA GO:** `scripts/promote.sh qa prod`. Review a Prod-only PR pinning the exact same tag; don't rebuild.
**04 Disposable QA regression:** Publish a synthetic variant missing the displayed date, promote only to QA and record NO-GO. Prod remains good. `scripts/promote.sh set qa APPROVED_GOOD_TAG` (review and merge) rolls back QA.
