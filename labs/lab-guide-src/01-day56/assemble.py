"""Assemble lab-guide-01-day56.md from the parts and the real package files (so the appendix never drifts)."""
from pathlib import Path
HERE = Path(__file__).parent
ROOT = HERE.parent.parent
PKG = ROOT.parent / "topics" / "01-day56"
OUT = ROOT / "lab-guide-01-day56.md"
LANG = {".md": "markdown", ".yaml": "yaml", ".yml": "yaml", ".sh": "bash", ".py": "python",
        ".jsonc": "jsonc", ".json": "json", ".csv": "csv", "": "text"}

def block(rel, title=None):
    p = PKG / rel
    body = p.read_text().rstrip("\n")
    fence = "````" if "```" in body else "```"
    lang = "dockerfile" if p.name == "Dockerfile" else LANG.get(p.suffix, "text")
    return f"\n### {title or rel}\n`topics/01-day56/{rel}`\n\n{fence}{lang}\n{body}\n{fence}\n"

parts = [HERE / f for f in ["00-cover.md", "10-lab0.md", "20-lab1.md", "30-lab2.md", "40-lab3.md",
                            "50-lab4.md", "60-lab5.md", "70-lab6.md", "80-showcase.md"]]
md = "".join(p.read_text() for p in parts)
md += """

---

# Appendices

Every file below is copied verbatim from the real topic package in `topics/01-day56/`. Tokens such as `__GRP__`, `__GITHUB_ORG__`, `__NAI_MODEL__`, `__METALLB_POOL__` and `__SEED_TAG__` are replaced for your team when the TUI stages the VM (`scripts/stage-personalize.sh`).

## Appendix A · Project rules and OpenCode config
"""
md += block("AGENTS.md") + block("opencode.jsonc", "opencode.jsonc (OpenCode V2)") + block("compat/opencode-v1/opencode.json", "opencode.json (OpenCode V1 compatibility)")
md += "\n## Appendix B · Agents (OpenCode V2 format)\n\nV1-format copies with the same prompts are in `compat/opencode-v1/agents/` (switch with `scripts/use-opencode-v1.sh`).\n"
for a in ["spec-writer", "data-forger", "builder", "tester", "red-teamer", "queue-runner"]:
    md += block(f".opencode/agents/{a}.md", f"Agent: {a}")
md += "\n## Appendix C · Skills\n\n| Skill | Used by |\n|---|---|\n| day56-spec-format | spec-writer |\n| complaint-taxonomy | spec-writer, data-forger, builder, tester, queue-runner |\n| deadline-rules | spec-writer, builder, tester, queue-runner |\n| ack-letter-style | builder, tester, queue-runner |\n| nai-inference-client | builder |\n| synthetic-data-rules | data-forger |\n| eval-harness | tester, queue-runner |\n| pentest-rules-of-engagement | red-teamer |\n| queue-protocol | queue-runner |\n"
for s in ["day56-spec-format", "complaint-taxonomy", "deadline-rules", "ack-letter-style", "nai-inference-client",
          "synthetic-data-rules", "eval-harness", "pentest-rules-of-engagement", "queue-protocol"]:
    md += block(f".opencode/skills/{s}/SKILL.md", f"Skill: {s}")
md += "\n## Appendix D · Commands\n"
for c in ["write-spec", "build-task", "run-evals", "pentest"]:
    md += block(f".opencode/commands/{c}.md", f"/{c}")
md += "\n## Appendix E · Synthetic sample data (10 rows, FICTIONAL)\n\n> **SYNTHETIC. Every row is fictional, written for this workshop.** \"Maple Ridge Bank\" doesn't exist. Identifiers use deliberately invalid formats (`ACCT-0000-…`, `0000…`, `000-000-000`). There is no real customer data here.\n"
md += block("data/sample-complaints.csv") + block("docs/build-tasks.md", "Lab 2 task list (docs/build-tasks.md)")
md += "\n## Appendix F · GitHub Actions workflow and PR template\n" + block(".github/workflows/build.yml") + block(".github/pull_request_template.md") + block("evals/check_report.py", "Eval gate (evals/check_report.py)")
md += "\n## Appendix G · Flux YAML\n\n**[FACILITATOR SETUP]** These objects live in the fleet repo, namespace `flux-system`. The team repo holds a reference copy only.\n" + block("deploy/flux/gitrepository.yaml") + block("deploy/flux/kustomizations.yaml") + block("deploy/flux/image-automation.yaml")
md += "\n## Appendix H · Kubernetes manifests (Kustomize base and overlays)\n" + block("deploy/base/deployment.yaml") + block("deploy/base/service.yaml") + block("deploy/base/kustomization.yaml") + block("deploy/overlays/dev/kustomization.yaml") + block("deploy/overlays/qa/kustomization.yaml") + block("deploy/overlays/prod/kustomization.yaml") + block("Dockerfile")
md += "\n## Appendix I · Scripts and lab materials\n"
for f in ["scripts/promote.sh", "scripts/smoke.sh", "scripts/run-queue.sh", "scripts/catch-up.sh", "scripts/stage-personalize.sh",
          "scripts/use-opencode-v1.sh", "queue/T1-systemic-hint.md", "queue/T2-mask-audit-log.md", "queue/T3-injection-evals.md",
          "labs/lab4-held-change.md", "findings/FINDINGS.md", "docs/promotion-log.md", "app/main.py"]:
    md += block(f)
for f in ["95-glossary.md", "96-facilitator.md", "97-syntax.md", "98-sources.md"]:
    md += (HERE / f).read_text()
OUT.write_text(md)
print(OUT, len(md.split()), "words")
