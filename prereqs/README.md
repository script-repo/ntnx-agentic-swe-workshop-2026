# prereqs/ - team VM setup

| Script | Who | What |
|---|---|---|
| `check.sh` | everyone | The single read-only check: base tools, PyYAML, OpenCode version, endpoint env vars (values never printed), vendor integrity, scanners. `--endpoint` also calls `GET $NAI_BASE_URL/models` once. Exit 1 only if a *required* item is missing. |
| `install-opencode.sh` | facilitator / attendee (no sudo) | Pinned, checksum-verified, idempotent OpenCode install into `~/.opencode/bin` + symlink in `~/.local/bin`. |
| `install-all.sh` | facilitator | base-tool check -> `install-opencode.sh` -> `agents/tools/install-vm-tools.sh` (scanners + offline caches, needs root) -> `check.sh`. |

## OpenCode: version, source, checksums
Upstream repo: `github.com/anomalyco/opencode` (formerly `sst/opencode`; GitHub redirects). Asset names for Linux: `opencode-linux-{x64,arm64}[-baseline][-musl].tar.gz` (the tarball holds one file, `opencode`). The official installer (`curl -fsSL https://opencode.ai/install | bash`) puts the binary in `~/.opencode/bin` and uses exactly these assets, but it only installs 1.x and does no checksum verification, so this repo downloads the asset itself and verifies a pinned SHA-256.

| Version | Role | Linux x64 SHA-256 | Where the hash comes from |
|---|---|---|---|
| **1.18.29** (default) | V1 line; same as the lab-hp reference machine | `ea800b7f...1194` | GitHub's recorded asset digest for the release; re-verified by downloading the asset |
| 2.4.5 | V2 option (`--v2`) | `51a439e5...fdff` | upstream `SHA256SUMS` in the release (the script re-checks it live) and the GitHub digest |

All other Linux variants (arm64, musl, baseline) are pinned in `install-opencode.sh`. The script picks `-baseline` when the CPU lacks AVX2 and `-musl` on musl libc, like the official installer. Offline VM: download the asset on another machine and run `install-opencode.sh --archive FILE`.

`opencode --version` prints `1.18.29` for 1.x and `opencode v2.4.5` for 2.x; the scripts handle both. Config format differs: topic folders ship V2 (`opencode.jsonc`, `.opencode/agents`) and V1 (`opencode.json`, `compat/opencode-v1/`). `start.sh` detects the installed major version and switches the staged folder to V1 automatically (`--format v1|v2` to force).

## Inference endpoint settings
Placeholders only, in `.env.example`: `NAI_BASE_URL`, `NAI_API_KEY`, `NAI_MODEL`. Topic configs reference them as `{env:NAI_BASE_URL}` / `{env:NAI_API_KEY}`; the model name is written into the staged config by `start.sh --model`. No real endpoint or key is stored in this repo.

## Scanners (optional for attendees)
`agents/tools/install-vm-tools.sh` installs gitleaks 8.30.1, trivy 0.77.0, kubeconform 0.8.0, shellcheck 0.12.0, semgrep 1.188.0, ruff 0.17.6 (SHA-256-pinned, cross-checked against upstream checksum files where published) and warms offline caches under `/opt/lab-tools`. See `agents/tools/vm-tools.md`.
