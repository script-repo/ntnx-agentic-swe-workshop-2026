# Lab 3 · numbered copy-and-paste sheet

**Use the indicated window.** Agent responses below are illustrative expectations from the rehearsal, not a recorded live OpenCode/NAI transcript. Check actual outcomes; never approve an unexpected diff.


**Objective:** push the MVP and follow it all the way: GitHub → Actions → GHCR → Flux → NKP Dev namespace → MetalLB IP → your browser. Nobody runs `kubectl apply`. Git is the only way in.

**Expected outcome:** the Day 56 app (not the hello page) is live at your Dev IP, the page footer shows the same image tag as the newest Actions run, and Flux reports `Ready`.

> **Watch the demo first (6 min).** The facilitator pushes, then follows the change through each screen: the Actions run, the GHCR package tag, the Flux commit that updates `deploy/overlays/dev`, the pod restarting, and the external IP. Keep this guide open on the *"how it fits together"* box below.

### How it fits together (read this together, 3 minutes)

| Stage | What it is (one sentence) | Where it's defined | Who set it up |
|---|---|---|---|
| **GitHub Actions** | A script GitHub runs on every push to `main`: test, build the container, push it to GHCR | `.github/workflows/build.yml` | Package (in your repo) |
| **Image tag** | Each build gets a unique name `main-<7-char commit>-<unix time>`, so newer builds sort higher | `build.yml` "Compute image tag" | Package |
| **GHCR** | GitHub's container registry, where images are stored at `ghcr.io/<org>/agentic-workshop-grpNN` | GitHub org settings | [FACILITATOR SETUP] |
| **ImageRepository** | Tells Flux to check GHCR for new tags every minute | `deploy/flux/image-automation.yaml` (reference copy) | [FACILITATOR SETUP] in the fleet repo |
| **ImagePolicy** | Tells Flux which tag counts as "newest" (highest timestamp) | same file | [FACILITATOR SETUP] |
| **ImageUpdateAutomation** | Flux writes the newest tag into `deploy/overlays/dev` **and commits it to your repo** | same file | [FACILITATOR SETUP] |
| **GitRepository** | Tells Flux to watch your repo's `main` branch | `deploy/flux/gitrepository.yaml` | [FACILITATOR SETUP] |
| **Kustomization** (Flux) | Applies one folder (`deploy/overlays/dev`, `qa` or `prod`) to one namespace, every minute | `deploy/flux/kustomizations.yaml` | [FACILITATOR SETUP] |
| **Deployment** | Runs your container and restarts it when the tag changes; checks `/health` | `deploy/base/deployment.yaml` | Package |
| **Service type LoadBalancer** | Asks for an outside IP. **MetalLB** hands one out from the lab's address pool | `deploy/base/service.yaml` | Package (pool: [FACILITATOR SETUP]) |

The key lines, so you can recognise them:
```yaml
# deploy/overlays/dev/kustomization.yaml: Flux rewrites the tag on the marked line
images:
  - name: ghcr.io/<org>/agentic-workshop-grpNN
    newName: ghcr.io/<org>/agentic-workshop-grpNN # {"$imagepolicy": "flux-system:day56-grpNN-dev:name"}
    newTag: main-1a2b3c4-1765000000   # {"$imagepolicy": "flux-system:day56-grpNN-dev:tag"}
```
```yaml
# deploy/base/service.yaml: MetalLB gives this an external IP
spec:
  type: LoadBalancer
  ports:
    - port: 80
      targetPort: http   # the app listens on 8000 inside the pod
```
The comment after `newTag` is a **setter marker**. It's how Flux knows which line to edit. Never delete it. The full files are in Appendices F–H.

### Step 3.1 · PIPELINE OWNER: get up to date, then push the MVP
**3.01 · TERMINAL — integrated VS Code terminal**

```bash
git pull --rebase origin main && git push origin main
```
**Why pull first?** Flux commits to your `main` too (each time Dev gets a new tag), so your copy may be one commit behind.
**You should see:** `main -> main`.
**If not:** a rebase conflict in `deploy/overlays/dev/kustomization.yaml` means you edited a Flux-managed line. Keep GitHub's version (during a rebase Git calls it "ours"): `git checkout --ours deploy/overlays/dev/kustomization.yaml && git add deploy && git rebase --continue`, then push.

### Step 3.2 · PIPELINE OWNER: watch Actions
**3.02 · TERMINAL — integrated VS Code terminal**

```bash
gh run list --limit 3
gh run watch --exit-status
```
Or in the VDI browser: `https://github.com/<GITHUB_ORG>/agentic-workshop-grpNN/actions`.
**You should see:** job `test` (unit tests in mock mode, plus the eval gate, which is skipped until Lab 5), then job `build` (login to GHCR, build, push), all green.
**If not:**
- `test` red: `gh run view --log-failed | tail -40`. Give the output to the AO, who asks the builder for a fix, commits it, and you push again.
- `build` red at *login* or *denied: permission*: GHCR access isn't set up. Call the facilitator (Appendix K, items 4–5).

### Step 3.3 · PIPELINE OWNER: find the image tag
**3.03 · TERMINAL — integrated VS Code terminal**

```bash
gh run view --log | grep -m1 "Pushed ghcr.io" || gh run view
```
**You should see:** `Pushed ghcr.io/<org>/agentic-workshop-grpNN:main-xxxxxxx-17xxxxxxxx`. Write the tag on your team sheet; you'll need it in Lab 4.
You can also see it on GitHub under **Packages** → `agentic-workshop-grpNN`. [VERIFY]

### Step 3.4 · PIPELINE OWNER: watch Flux find the image (up to ~1 minute)
**3.04 · TERMINAL — integrated VS Code terminal**

```bash
flux get image repository day56-$GRP -n flux-system
flux get image policy day56-$GRP-dev -n flux-system
```
**You should see:** the repository line says `successful scan` with a tag count, and the policy's `LATEST IMAGE` ends in your new tag.
**If not:** wait one interval (1 minute). Still old? `flux reconcile image repository day56-$GRP -n flux-system` [VERIFY: needs the RBAC in Appendix K item 8; otherwise ask the facilitator to run it]. An error mentioning `401`/`unauthorized` means the `ghcr-read` secret is wrong (facilitator).

### Step 3.5 · PIPELINE OWNER: see Flux's commit in your repo
**3.05 · TERMINAL — integrated VS Code terminal**

```bash
git pull --rebase origin main && git log -3 --oneline -- deploy/overlays/dev && git show --stat HEAD -- deploy/overlays/dev | head -15
```
**You should see:** a commit by `fluxcdbot`, "flux: roll dev to new image", that changed one line in `deploy/overlays/dev/kustomization.yaml`. **This commit is the deployment record.**
**If not:** if there's no Flux commit after 2 minutes, check `flux get image update day56-$GRP -n flux-system`. A *push* error means the deploy key doesn't have write access (facilitator).

### Step 3.6 · PIPELINE OWNER: watch Flux apply it to Dev
**3.06 · TERMINAL — integrated VS Code terminal**

```bash
flux get kustomizations day56-$GRP-dev -n flux-system
kubectl -n day56-$GRP-dev get deploy,pods,svc
```
**You should see:** the Kustomization `READY True`, `Applied revision: main@sha1:…`, one pod `Running` with `READY 1/1`, and the `day56` Service with an `EXTERNAL-IP`.
**If not:**

| What you see | Meaning | Fix |
|---|---|---|
| Pod `ImagePullBackOff` | Cluster can't pull from GHCR | `kubectl -n day56-$GRP-dev describe pod -l app=day56 \| tail -20`, then show the facilitator (`ghcr-pull` secret) |
| Pod `CrashLoopBackOff` | The app crashes on start | `kubectl -n day56-$GRP-dev logs deploy/day56 --tail=50`, then give it to the builder |
| Pod `Running` but `0/1` | `/health` isn't returning ok | Same logs command. Is the app listening on 0.0.0.0:8000? |
| `EXTERNAL-IP <pending>` | MetalLB has no free IP | `kubectl -n day56-$GRP-dev describe svc day56` and look at *Events*, then tell the facilitator |
| Kustomization `False` | YAML error in an overlay | `flux get kustomizations day56-$GRP-dev -n flux-system` shows the message. Did someone edit `deploy/`? |

### Step 3.7 · EVERYONE: open Dev in the browser
**3.07 · TERMINAL — integrated VS Code terminal**

```bash
scripts/smoke.sh dev
```
**You should see:** `SMOKE PASS: http://<EXTERNAL-IP>`. Open it in the VDI browser. The footer shows `dev` and the tag from Step 3.3.

### Step 3.8 · QUALITY: one real complaint in Dev
In the browser, paste sample **S05** (the mortgage complaint with a regulator mention) from `data/sample-complaints.csv` with received date `2026-12-01`.
**You should see:**
- urgency `high` and the `regulatory_risk` flag;
- deadline 2027-01-26;
- a draft letter you can Approve.

Approve it, and check the decision appears in the log view.
**If not:** classification `pending` in Dev but working on the VM means the `nai-credentials` secret in `day56-$GRP-dev` is missing or wrong (facilitator).

> Data in Dev, QA and Prod is stored in the pod and **resets when the pod restarts**. That's intentional for a workshop.

### ✅ Lab 3 done-check (PO signs off)
- [ ] `scripts/smoke.sh dev` prints `SMOKE PASS`
- [ ] `flux get kustomizations day56-$GRP-dev -n flux-system` shows `Ready True`
- [ ] The footer tag in the browser matches the newest Actions run
- [ ] The PO can point to the `fluxcdbot` commit that deployed it
- [ ] Nobody ran `kubectl apply`, `kubectl edit` or `kubectl set image`

### Stuck?
See the table in Step 3.6. Two more:
- **"Actions didn't run at all":** did the push only change `.md`, `docs/`, `deploy/`, `queue/` or `findings/` files? Those are ignored on purpose. Run `gh workflow run build` to start it by hand.
- **"Two teams' apps look the same":** check you're opening *your* IP: `kubectl -n day56-$GRP-dev get svc day56`.

### Catch-up (behind at 11:50?)
**3.08 · TERMINAL — integrated VS Code terminal**

```bash
scripts/catch-up.sh cp3-dev
gh run watch --exit-status
```
If the pipeline itself is broken (not your code), the facilitator fixes it with you. That's what the Lab 3 demo time is for.

---

