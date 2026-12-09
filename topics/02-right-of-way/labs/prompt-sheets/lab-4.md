# 4 · Promote the same container and practice rollback
**01 OpenCode chat**
> Compare Dev, QA and Prod image references. Prepare a QA-only change to copy the accepted Dev tag; show the diff. Do not self-approve or merge.

**02 Facilitator terminal**
```bash
scripts/promote.sh status
scripts/promote.sh dev qa
```
Expected: QA-only PR; human explicitly reviews it. After QA roll-out, open QA and Dev; both show the same exact image tag. Prod still pinned. Verify 20 rows, urgent ranking, audit and approved-only draft export in QA.

**03 Facilitator terminal after QA GO**
```bash
scripts/promote.sh qa prod
```
Expected: separate Prod-only PR; human checks evidence and merges. Do not rebuild the promoted image.

**04 QA test in disposable rehearsal only**
A deliberately defective scratch image omits the mandatory draft stamp. QA verification must fail, return NO-GO and leave Prod unchanged. Roll QA back with `scripts/promote.sh set qa APPROVED_GOOD_TAG` and human approval. The actual NKP environment and live NAI are not part of this K3s rehearsal.
