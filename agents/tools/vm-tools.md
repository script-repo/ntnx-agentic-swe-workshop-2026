# VM tools for the lab agents

**Who runs this:** the facilitator, once per team VM (APP-GRP-01 to 04), before the workshop. **Attendees never type any of this.** If a tool is missing on the day, the agents report that gate as `SKIPPED (not installed)` and carry on.

```bash
tools/install-vm-tools.sh --dry-run   # shows every download and command, changes nothing
sudo tools/install-vm-tools.sh        # installs to /usr/local/bin, venv + caches in /opt/lab-tools
tools/check-vm-tools.sh               # read-only check; exit 0 = all present
```
Override locations with `PREFIX=...` and `LAB_TOOLS_DIR=...` (the skills expect caches in `/opt/lab-tools/cache`; change `lab-security-scan` if you move them).

## What gets installed
| Tool | Version | Official source | Integrity check | Why | Used by |
|---|---|---|---|---|---|
| gitleaks | 8.30.1 | GitHub release `gitleaks/gitleaks` | pinned SHA-256, also matched against the release's `checksums.txt` | secrets in files, history and the staged change | tester, red-teamer, builder (self-check), `scripts/run-queue.sh` secret gate |
| trivy | 0.77.0 | GitHub release `aquasecurity/trivy` | pinned SHA-256 + release `checksums.txt` | vulnerable dependencies, secrets, Dockerfile and Kubernetes misconfiguration | tester, builder (new dependency check) |
| kubeconform | 0.8.0 | GitHub release `yannh/kubeconform` | pinned SHA-256 + release `CHECKSUMS` | Kubernetes YAML that will not apply (rendered overlays) | tester |
| shellcheck | 0.12.0 | GitHub release `koalaman/shellcheck` (.tar.gz) | pinned SHA-256 computed from the official asset (upstream publishes no checksum file) | bugs in `scripts/*.sh` | tester |
| semgrep (CE) | 1.188.0 | PyPI `semgrep`, in a venv | pip from PyPI over HTTPS | risky code patterns, using the pack's local rules (`--metrics=off`, no registry) | tester, red-teamer |
| ruff | 0.17.6 | PyPI `ruff`, same venv | pip from PyPI over HTTPS | Python lint | builder, tester, queue-runner |

Expected already on the VM image (not installed here): git, python3 (3.10+; semgrep needs it), curl, jq, kubectl (used only for `kubectl kustomize`, which renders files locally), opencode.

## Offline caches (filled by the install script)
- `/opt/lab-tools/cache/trivy` - vulnerability database plus the misconfiguration check bundle. Agents run trivy with `--skip-db-update --skip-check-update`, so nothing downloads during the day. Made world-writable because trivy writes scan results there.
- `/opt/lab-tools/cache/kubeconform` - JSON schemas for common Kubernetes kinds (from `tools/kubeconform-prewarm.yaml`). Flux kinds are skipped by the agents.
The trivy database ages. Re-run the install script within a few days of the workshop.

## Tested
On a Linux x86_64 test box (2026-12-07): full install into a temporary prefix, `check-vm-tools.sh` all ok, and every agent command run with networking disabled (`unshare -rn`) against the Day 56 package: trivy, semgrep, gitleaks, ruff, shellcheck and kubeconform all worked from the caches. **Not tested on the actual APP-GRP VM image** (OS version, sudo policy and proxy settings unknown). If the VMs need an HTTP proxy, export `HTTPS_PROXY` before running the install script.

## Vetting rules followed (and to follow for any tool you add)
Adapted from the internal "hardware-repo-safety" checklist: official release assets or PyPI only; pinned versions; checksums verified; no `curl | sh`; licence checked; nothing runs at install time except the tool itself.

## Deliberately not installed
| Tool | Reason |
|---|---|
| nmap, nuclei, sqlmap, other network scanners | the pen test is HTTP-only against the team's own app; network scanning is out of scope and denied in the red-teamer's permissions |
| radare2, ghidra, jadx, frida | reverse-engineering tools; nothing to reverse in a team's own Python app |
| promptfoo, garak | useful LLM test harnesses, but they add configuration, need model access setup, and would call the inference endpoint at volume; the red-teamer's manual, gated method fits a one-day lab better |
| trufflehog | overlaps gitleaks; one secret scanner is enough |
| Codex / Claude Code CLIs | other harnesses and external model keys; the lab uses OpenCode with private inference only |
| Alibaba Open Code Review CLI | its review method is adopted in `lab-code-review`; the CLI adds an npm install and Git 2.41 requirement for little gain here |

## Helper scripts that need no install
`ui-check.py` (page markup checks and a contrast calculator) and `svg-check.py` (SVG safety checks) are standard-library Python scripts inside the pack's skills. They need only the `python3` the VM already has, and they make no network calls except `ui-check.py url` to localhost.
