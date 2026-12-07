
## Appendix K · Facilitator setup checklist

Do all of this before the day, then dry-run one team end to end with a fresh VM. Each item lists what the guide assumes.

| # | Item | What the guide assumes | Done |
|---|---|---|---|
| 1 | **VDI** (Parallels RAS / DaaS) | `<VDI_URL>`, `<VDI_DESKTOP_NAME>`, attendee accounts; desktop has a terminal with `git` and `ssh` and a browser; it can reach GitHub, the team VMs and the MetalLB IP range | ☐ |
| 2 | **Workshop repo and TUI** | `git clone <WORKSHOP_REPO_URL>` then `./workshop`. The TUI lists groups APP-GRP-01…04 and the 6 topics. For topic 01 it copies `topics/01-day56` to `~/work/day56-grpNN` on the chosen VM (or clones the pre-seeded team repo), runs `scripts/stage-personalize.sh grpNN <github_org> <nai_model> <metallb_pool> <seed_tag>`, and sets `origin`. "Keep existing" is the default if already staged | ☐ |
| 3 | **Team VMs** APP-GRP-01…04 | Shared team user `<TEAM_USER>`; Python 3.12 with `venv`; `git`; `gh` authenticated with a token limited to the team repo (repo plus PR scope) [VERIFY token type]; `opencode` installed (record `opencode --version`: 1.x means teams run `scripts/use-opencode-v1.sh`); `kubectl` and `flux` CLIs with the team kubeconfig; PyPI or a mirror reachable; `~/.day56.env` exporting `GRP`, `NAI_BASE_URL`, `NAI_API_KEY`, `NAI_MODEL` (plus `NAI_CA_BUNDLE` if needed) and sourced from `~/.bashrc`; git `user.name`/`user.email` set; GitHub SSH host key known | ☐ |
| 4 | **GitHub org** `<GITHUB_ORG>` | Repos `day56-grp01…04` created and seeded with the personalized package; Actions enabled; org policy allows the workflow's `permissions: packages: write`; branch protection on `main` is **optional** (Flux and the queue push to `main`; if you protect it, allow the Flux deploy key and require PRs only for humans) [FACILITATOR CHOICE] | ☐ |
| 5 | **GHCR** | First workflow run creates `ghcr.io/<org>/day56-grpNN` (lowercase). If the package already exists, give the repo **write** access under Package settings → Manage Actions access. Keep it private; create a read-only pull credential for items 7 and 8 [VERIFY credential type: PAT with `read:packages` or GitHub App] | ☐ |
| 6 | **Seed images** | Run the workflow once per team repo (`gh workflow run build -R <org>/day56-grpNN`). Pass the resulting tag as `seed_tag` to staging so all three overlays start on a real image (QA/Prod show the hello page until Lab 4) | ☐ |
| 7 | **Flux with image automation** | Flux on the NKP workload cluster with `image-reflector-controller` and `image-automation-controller`. With the CLI: `flux bootstrap github --owner=<org> --repository=<fleet-repo> --path=clusters/<cluster> --components-extra=image-reflector-controller,image-automation-controller --read-write-key` [VERIFY whether NKP's bundled Flux already runs these controllers; if not, add them or bootstrap a dedicated Flux]. Per team: write-access deploy key secret `day56-grpNN-deploy-key` (`flux create secret git day56-grpNN-deploy-key --url=ssh://git@github.com/<org>/day56-grpNN.git -n flux-system`, then add the printed public key as a **write** deploy key on the repo); `ghcr-read` docker-registry secret in `flux-system`; commit the personalized `deploy/flux/*.yaml` for each team to the fleet repo | ☐ |
| 8 | **Namespaces, secrets and RBAC** | `day56-grpNN-{dev,qa,prod}` each with Secret `nai-credentials` (keys `NAI_BASE_URL`, `NAI_API_KEY`, `NAI_MODEL`) and docker-registry Secret `ghcr-pull`. Team kubeconfig: `view` plus `pods/log` on its own 3 namespaces; get/list/watch on Flux image, source and kustomize objects in `flux-system`; optional `patch` on *its own* Flux objects (resourceNames) so `flux reconcile` works. **No** create/update on Deployments, and **no** access to other teams' namespaces (this is the real pen-test scope control) | ☐ |
| 9 | **MetalLB** | An `IPAddressPool` (name = `<METALLB_POOL>`, or remove the annotation to use the default) with enough addresses for 4 teams × 3 environments plus demo and spare (≥ 16), and an `L2Advertisement` (or BGP) reachable from the VDI | ☐ |
| 10 | **Nutanix Enterprise AI** | `<NAI_ENDPOINT_URL>` OpenAI-compatible base URL (ending before `/chat/completions`), model `<NAI_MODEL>` that handles JSON output and tool calling well enough for OpenCode; one API key per team for the VM and one per team for the app namespaces, revocable after the day; capacity for about 16 interactive users plus 4 queues; CA bundle if the certificate is private | ☐ |
| 11 | **Optional self-hosted runner** | Only if you want real evals inside CI: a runner on the lab network that can reach NAI, with label `<RUNNER_LABEL>` and `runs-on` changed in `build.yml`. Otherwise CI enforces the committed report (default) | ☐ |
| 12 | **Checkpoint branches** | `cp1-spec`, `cp2-mvp`, `cp3-dev`, `cp4-promoted`, `cp5-hardened`, `cp6-queue` from a dry run, pushed to each team repo (personalized per team) | ☐ |
| 13 | **Printed materials** | Team cards (group, VM host, team user, VDI login, repo URL); the Lab 4 held-change card (`labs/lab4-held-change.md`); rules of engagement for Lab 5 | ☐ |
| 14 | **Dry-run checks** [VERIFY] | Agent switching keys on the installed OpenCode; `/write-spec` and the other commands appear; agents' `permissions` are enforced; `opencode run --agent queue-runner` completes **non-interactively** without hanging on `ask` (otherwise add `--auto` in `scripts/run-queue.sh`; deny rules still apply); `{env:NAI_BASE_URL}` substitution works in the provider block | ☐ |
| 15 | **Unattended Hour** | Facilitator queue started at 9:20 with the same `run-queue.sh` pattern; logs kept for the 14:53 reveal (real logs only) | ☐ |
| 16 | **Reset afterwards** | Revoke NAI keys and gh tokens; delete namespaces, Flux objects, deploy keys and GHCR packages; archive team repos | ☐ |

**Example secret commands** (per team namespace; values are placeholders):
```bash
for e in dev qa prod; do
  kubectl -n day56-grp01-$e create secret generic nai-credentials \
    --from-literal=NAI_BASE_URL='<NAI_ENDPOINT_URL>' --from-literal=NAI_API_KEY='<APP_KEY_GRP01>' --from-literal=NAI_MODEL='<NAI_MODEL>'
  kubectl -n day56-grp01-$e create secret docker-registry ghcr-pull \
    --docker-server=ghcr.io --docker-username='<PULL_USER>' --docker-password='<PULL_TOKEN>'
done
kubectl -n flux-system create secret docker-registry ghcr-read \
  --docker-server=ghcr.io --docker-username='<PULL_USER>' --docker-password='<PULL_TOKEN>'
```
