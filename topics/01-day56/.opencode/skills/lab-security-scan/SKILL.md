---
name: lab-security-scan
description: Run the pre-installed offline scanners (semgrep with the bundled lab rules, gitleaks, trivy, ruff, kubeconform, shellcheck) against the team's own repo, read the results, drop false positives with a reason, and report without ever pasting a secret.
---
# Security scan (offline, own repo only)

The facilitator pre-installs these tools on the team VM. Attendees never type these commands; you run them when your task calls for a scan. First check what is installed:

```
command -v semgrep gitleaks trivy ruff kubeconform shellcheck
```
Any tool that is missing is reported as **SKIPPED (not installed)**. Do not try to install it.

## Commands (run from the repo root, against this repo only)
| Tool | What it finds | Command |
|---|---|---|
| semgrep | risky code patterns in the app (hard-coded keys, SQL built from strings, `shell=True`, unescaped model output, TLS off, logging user text) | `semgrep scan --config .opencode/skills/lab-security-scan/semgrep-rules.yml --config .opencode/skills/lab-security-scan/jinja-safe-filter.yml --metrics=off --error .` |
| gitleaks | secrets in files and in git history | `gitleaks dir . --no-banner --redact` and `gitleaks git . --no-banner --redact` |
| trivy | known-vulnerable dependencies, secrets, Dockerfile and Kubernetes misconfiguration | `trivy fs --cache-dir /opt/lab-tools/cache/trivy --scanners vuln,secret,misconfig --severity HIGH,CRITICAL --skip-db-update --skip-check-update .` |
| ruff | Python bugs and lint | `ruff check .` |
| kubeconform | Kubernetes YAML that will not apply | for each overlay: `kubectl kustomize deploy/overlays/<env> \| kubeconform -cache /opt/lab-tools/cache/kubeconform -summary -ignore-missing-schemas -skip Kustomization,GitRepository,OCIRepository,HelmRelease,HelmRepository,ImageRepository,ImagePolicy,ImageUpdateAutomation -` |
| shellcheck | shell script bugs | `shellcheck scripts/*.sh` |

Notes:
- `--metrics=off` keeps semgrep from sending usage data. The bundled rules are local files, so semgrep needs no registry access.
- trivy and kubeconform use caches the facilitator filled in advance under `/opt/lab-tools/cache/`. If trivy says the database is missing, or kubeconform cannot load schemas, report SKIPPED for that gate; do not remove `--skip-db-update` or try to download anything.
- Validate the rendered overlays (`kubectl kustomize` only renders files locally; it does not contact a cluster). Flux objects are skipped on purpose because their schemas are not cached; report them as skipped, not as passed.
- Always pass `--redact` to gitleaks. Never print, copy or quote a secret value, even a fake one. Refer to it by file, line and rule id.

## Reading results
For each finding decide: **real**, **false positive** (say why in one line, for example "test fixture with a fake key that is labelled SYNTHETIC"), or **needs a human**. Do not hide findings by editing rules or adding ignore comments unless the task explicitly says so.

## Report
| Tool | Result (PASS / FINDINGS n / SKIPPED) | Real findings (file:line, rule) | False positives (why) |

Scanners find patterns, not proof. A scanner hit is a lead for `lab-finding-validation`, not a finding by itself.

---
Source: original to this pack. Semgrep rules in this folder are original. Tools: Semgrep CE (LGPL-2.1), Gitleaks (MIT), Trivy (Apache-2.0), Ruff (MIT), kubeconform (Apache-2.0), ShellCheck (GPL-3.0); none are bundled in the pack.
