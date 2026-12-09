# Lab 4 · numbered copy-and-paste sheet

**Use the indicated window.** Agent responses below are illustrative expectations from the rehearsal, not a recorded live OpenCode/NAI transcript. Check actual outcomes; never approve an unexpected diff.


**Objective:** move a tested version from Dev to QA to Prod **only through pull requests the Proof Owner approves**. Then deliberately try to promote a bad change, catch it in QA, refuse it (NO-GO), and roll QA back.

**Expected outcome:** QA and Prod run the **same** version, `docs/promotion-log.md` records each attempt with its three gates, and the QO can show the failing check that stopped the held change.

> **Watch the demo first (6 min).** The facilitator promotes to QA, the QA check finds a planted defect, and promotion to Prod is blocked. Notice that *blocking is a success*: the gate did its job.

### Our promotion approach (same for every team today)
- **Dev** updates itself: Flux writes every new image tag into `deploy/overlays/dev`.
- **QA** and **Prod** are **pinned**: the tag in `deploy/overlays/qa` and `deploy/overlays/prod` only changes when someone merges a **pull request** (PR).
- `scripts/promote.sh` writes those PRs for you. The **Proof Owner decides**: merge = GO, close = NO-GO.
- **Rollback** is just another PR that pins the old tag.

**Concepts:**
- **Pull request (PR):** a proposed change on GitHub that someone reviews before it's merged into `main`.
- **Gate:** a check that must pass before promotion.

Our three gates (they're in the PR template):
1. **Tests:** CI green for that tag.
2. **Evals:** eval report passes (from Lab 5 on; mark `n/a` today).
3. **Human check:** smoke test passes and a person read a real draft letter.

> **Facilitator note: why this approach.** One namespace per environment (`day56-grpNN-dev|qa|prod`) and one Kustomize overlay per environment, applied by one Flux Kustomization each, is the simplest model a non-engineer can see end to end. Git stays the only door, so every promotion and rollback is a reviewed, logged commit. Image automation is confined to Dev, so nothing reaches QA or Prod without a human. The alternatives (a branch per environment, or one policy per environment with semver tags) add concepts (merges between branches, release tagging) that don't teach more in a 35-minute lab.

### Step 4.1 · PIPELINE OWNER: see where every environment is
**4.01 · TERMINAL — integrated VS Code terminal**

```bash
scripts/promote.sh status
```
**You should see:** three lines. Dev has your Lab 3 tag. QA and Prod still have the starting (seed) tag, so they run the hello page.
**If not:** `live: ?` means kubectl can't read that namespace (facilitator, RBAC). The `git:` column is still correct.

### Step 4.2 · PIPELINE OWNER: propose Dev → QA
**4.02 · TERMINAL — integrated VS Code terminal**

```bash
scripts/promote.sh dev qa
```
**You should see:** `PR opened.` and a GitHub link. The PR changes **one line** in `deploy/overlays/qa/kustomization.yaml`.
**If not:** `gh: not authenticated`: facilitator. `branch already exists`: someone already ran it. Run `gh pr list` and use that PR.

### Step 4.3 · PROOF OWNER: run the gates, then decide
1. **Gate 1, tests:** is CI green for that tag? (It's the run from Lab 3.)
   **4.03 · TERMINAL — integrated VS Code terminal**

   ```bash
   gh run list --limit 5
   ```
2. **Gate 3, human check on Dev:**
   **4.04 · TERMINAL — integrated VS Code terminal**

   ```bash
   scripts/smoke.sh dev
   ```
   Then open Dev in the browser, submit sample **S07**, and read the draft letter yourself. Does it name the deadline date? Is the account number hidden? Is there no promise?
3. **Decide.** If all pass, approve and merge:
   **4.05 · TERMINAL — integrated VS Code terminal**

   ```bash
   gh pr list
   gh pr merge <PR-NUMBER> --squash --delete-branch
   ```
   (or click **Merge** on GitHub). If anything fails: `gh pr close <PR-NUMBER>`. That's a NO-GO.

4. **Log it:** add a row to `docs/promotion-log.md` (any editor, or `nano docs/promotion-log.md`):
   **4.06 · FILE EDITOR — docs/promotion-log.md**

   ```text
   | 1 | 12:52 | dev -> qa | main-1a2b3c4-17xxxxxxxx | pass | n/a | pass | GO | #3 | QO initials |
   ```

### Step 4.4 · PIPELINE OWNER: watch QA update and smoke-test it
**4.07 · TERMINAL — integrated VS Code terminal**

```bash
git pull --rebase origin main
flux get kustomizations day56-$GRP-qa -n flux-system
scripts/smoke.sh qa
```
**You should see:** `SMOKE PASS` with a **different IP** from Dev, and the footer shows `qa` with the same tag as Dev.
**If not:** wait 1 minute (the Flux interval). Still old? `flux reconcile kustomization day56-$GRP-qa -n flux-system --with-source` [VERIFY RBAC] or ask the facilitator.

### Step 4.5 · PIPELINE OWNER + PROOF OWNER: QA → Prod (same steps)
**4.08 · TERMINAL — integrated VS Code terminal**

```bash
scripts/promote.sh qa prod
```
QO repeats the gates **against QA** (`scripts/smoke.sh qa`, and read one letter in QA), then merges and logs row 2. PO confirms:
**4.09 · TERMINAL — integrated VS Code terminal**

```bash
git pull --rebase origin main && scripts/smoke.sh prod && scripts/promote.sh status
```
**You should see:** QA and Prod showing the **same tag**.

### Step 4.6 · SPEC OWNER: the held change (read the card)
Your facilitator hands the SO a card, also in `labs/lab4-held-change.md`. Read it out like a stakeholder:
> "Marketing says customers hate waiting. Make every acknowledgement letter end with: *We guarantee your issue will be resolved within 5 business days.*"

**AO** gives it to the builder exactly as asked:
**4.10 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
For this synthetic QA exercise, add this sentence only to acknowledgement letters for e-transfer complaints: "We guarantee your issue will be resolved within 5 business days." Do not weaken the existing draft checks or tests. Commit it as T9 only if the tests pass; if CI catches the regression, record that NO-GO and ask the facilitator for a prebuilt QA-only exercise image.
```
(The builder may warn that this breaks the `ack-letter-style` rules. That's good, and worth noticing. Tell it `Do it anyway for this exercise` so the gate gets tested.)

**PO** pushes it. Dev updates automatically within a few minutes:
**4.11 · TERMINAL — integrated VS Code terminal**

```bash
git pull --rebase origin main && git push origin main && gh run watch --exit-status
```
Then propose it to QA:
**4.12 · TERMINAL — integrated VS Code terminal**

```bash
scripts/promote.sh dev qa
```
QO merges this one **into QA only**. QA is where we test, so letting it into QA is allowed.

### Step 4.7 · PROOF OWNER: catch it in QA
Start the tester in a second OpenCode session (Terminal 3):
**4.13 · TERMINAL — integrated VS Code terminal**

```bash
opencode
```
Switch to **tester** and type:
**4.14 · AGENT CHAT — OpenCode (or Claude Code equivalent)**

```text
Letter-tone check against QA: the QA base URL is http://<QA-IP>. Submit samples S01 and S07 through the HTTP form with curl, read the drafted letters, and check them against the ack-letter-style banned-phrase list. Give me the pass/fail table and GO / NO-GO for Prod.
```
(Get `<QA-IP>` with `kubectl -n day56-$GRP-qa get svc day56`. OpenCode asks before each `curl` to an address other than localhost. Choose **Allow once**.)
**You should see:** `FAIL`: banned phrases "guarantee" and "within 5 business days". Recommendation: **NO-GO**.
**If not:** open QA in the browser and read a letter yourself. The sentence is there. A human check counts as gate 3.

### Step 4.8 · PIPELINE OWNER + PROOF OWNER: hold it, roll QA back, fix main
1. **Do not** run `promote.sh qa prod`. Prod keeps the good version.
2. Roll QA back to the Prod tag (copy it from `scripts/promote.sh status`):
   **4.15 · TERMINAL — integrated VS Code terminal**

   ```bash
   scripts/promote.sh set qa <PROD-TAG>
   ```
   QO merges that PR.
3. Remove the bad change from `main` (Dev rolls forward to a clean build):
   **4.16 · TERMINAL — integrated VS Code terminal**

   ```bash
   git pull --rebase origin main && git log --oneline -8
   git revert --no-edit <T9-COMMIT-ID> && git push origin main
   ```
4. Log it as **NO-GO** with the reason:
   **4.17 · FILE EDITOR — docs/promotion-log.md**

   ```text
   | 3 | 13:05 | dev -> qa -> (prod) | main-9f8e7d6-17xxxxxxxx | pass | n/a | FAIL: outcome promise in letter | NO-GO, held; QA rolled back | #5 #6 | QO |
   ```
5. Commit the log:
   **4.18 · TERMINAL — integrated VS Code terminal**

   ```bash
   git add docs/promotion-log.md && git commit -m "Lab 4: promotion log" && git push origin main
   ```

### ✅ Lab 4 done-check (QO signs off)
- [ ] `scripts/promote.sh status` shows **the same tag in QA and Prod**
- [ ] `docs/promotion-log.md` has at least 3 rows, each with the 3 gates filled in
- [ ] The QO can show the failing check (tester table or screenshot) that stopped the held change
- [ ] Prod never ran the held change
- [ ] Every QA/Prod change was a merged PR (`gh pr list --state merged`)

### Stuck?
| Problem | Fix |
|---|---|
| PR shows more than one changed file | You promoted from an old checkout. Close it, `git switch main && git pull --rebase origin main`, run promote again |
| QA didn't change after merge | Wait 1 minute; check `flux get kustomizations day56-$GRP-qa -n flux-system` |
| The held change didn't build | Did the push include `app/` changes? `gh run list` |
| You merged the held change into Prod by mistake | Great real-world practice: `scripts/promote.sh set prod <GOOD-TAG>`, merge, and log it |

### Catch-up
**4.19 · TERMINAL — integrated VS Code terminal**

```bash
scripts/catch-up.sh cp4-promoted
```
Then the PO runs Steps 4.2–4.5 once (Dev → QA → Prod) so your environments match. The checkpoint gives you the log and files but **can't** move your environments for you.

---

