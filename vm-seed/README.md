# vm-seed/ - seed one team VM so attendees only need a browser

Attendees never run any of this. A facilitator seeds each team VM once, before the event.

## The one-liner (recommended)
Run as the lab user on the Linux VM (outbound HTTPS to github.com is needed for the clone and the downloads):
```bash
curl -fsSL https://raw.githubusercontent.com/script-repo/ntnx-agentic-swe-workshop-2026/main/bootstrap.sh | bash
```
Options go after `bash -s --`; endpoint settings go in the environment on the `bash` side (never in the URL, never echoed):
```bash
curl -fsSL https://raw.githubusercontent.com/script-repo/ntnx-agentic-swe-workshop-2026/main/bootstrap.sh \
  | NAI_BASE_URL=https://<endpoint-host>/api/v1 NAI_API_KEY=<team-key> NAI_MODEL=<model> \
    bash -s -- --team grp02 --topics 01 --oc-port 4096 --cs-port 8080
```
To keep the key out of shell history, put `NAI_BASE_URL=...`, `NAI_API_KEY=...`, `NAI_MODEL=...` lines in a file (mode 0600) and add `--secrets-file /path/file`. Add `--dry-run` to preview everything without changing anything (it clones to a temporary folder).

It is idempotent: re-running updates the clone (fast-forward only; a dirty checkout is left alone), keeps existing settings, never overwrites staged work, and restarts the services only when their settings changed.

### Bootstrap options (`bootstrap.sh`; everything else is passed to `seed-vm.sh`)
`--dir DIR` (default `~/ntnx-agentic-swe-workshop-2026`, env `WORKSHOP_REPO_DIR`), `--ref REF` (branch/tag, default `main`), `--repo-url URL`, `--dry-run`.

### Seed options (`vm-seed/seed-vm.sh --help` has the full list)
| Option / env | Default | Meaning |
|---|---|---|
| `--team grpNN` | from hostname (`app-grp-02` -> `grp02`), else `$TEAM`, else `grp01` | team seat |
| `--org NAME` / `GITHUB_ORG` | `workshop-org` | owner used for the staged team repo's `origin` (nothing is pushed) |
| `--topics LIST` | `01` | `01`, `all`, `none`, or e.g. `01,04` (numbers or slugs). Topics 02-06 are scaffolds |
| `--default-topic N` | first topic | the folder OpenCode opens in |
| `--oc-host/--oc-port` | `0.0.0.0` / `4096` | OpenCode web bind |
| `--cs-host/--cs-port` | `0.0.0.0` / `8080` | code-server bind |
| `NAI_BASE_URL` `NAI_API_KEY` `NAI_MODEL`, `--secrets-file` | placeholders | inference endpoint (see below) |
| `--opencode-version` / `--v2` | `1.18.29` / `2.4.5` | OpenCode line |
| `--code-server-password PW` | none (`--auth none`) | optional password for code-server |
| `--service-mode` | `auto` | `systemd-user` if a user systemd bus exists, else `process`; or `systemd-system` (root/sudo), `process`, `none` |
| `--vm-tools auto|yes|no` | `auto` | scanners, see "Sudo" below |
| `--restage` | off | move an existing staged folder aside (`<dir>.bak-<time>`) and stage again, for example after the real model name is known |
| `--seed-tag TAG` | none | image seed tag from your facilitator for the staged deploy files |
| `--opencode-archive F`, `--code-server-archive F` | download | install from pre-downloaded release archives (offline VM); checksums are still verified |
| `--public-host HOST` | auto-detected IP | name printed in the URLs |

## What `seed-vm.sh` does (in order)
1. Checks `git curl tar sha256sum python3>=3.10` and PyYAML (installs PyYAML with `pip --user`, or via `sudo -n` apt/dnf if that is possible).
2. Writes `~/.config/workshop/endpoint.env` (`NAI_*`) and `service.env` (service passwords), both mode 0600 in a 0700 folder, **outside the repo**. Merge order: flags/environment/secrets file, then values already in the file, then placeholders. Adds a guarded block to `~/.bashrc` so terminals (including the one in code-server) get `NAI_*` and `~/.local/bin`.
3. Installs pinned **OpenCode** (`install-opencode.sh`) and pinned **code-server** (`install-code-server.sh`), user-level, SHA-256 verified.
4. Scanners (trivy, semgrep, kubeconform, gitleaks, shellcheck, ruff + offline caches) only if allowed, see "Sudo".
5. Writes the global OpenCode provider config (`~/.config/opencode/opencode.json`, or `.jsonc` for 2.x, mode 600). It references `{env:NAI_BASE_URL}` / `{env:NAI_API_KEY}`; no key inside. An existing file that this script did not write is left alone.
6. Stages the topic workspaces under `~/workshop/<team>-<slug>` with `start.sh` (non-interactive): fresh git repo, agent pack, personalized for the team and model. Never overwrites.
7. Records `~/.config/workshop/seed.conf` (no secrets), installs and starts the two services, prints the URLs.

Then run `vm-seed/verify-vm.sh` (add `--endpoint` to call `GET $NAI_BASE_URL/models` once). It checks settings and file modes, versions, services, ports, OpenCode health, code-server `/healthz`, that OpenCode loads its config and the `nai` provider, and the staged workspaces. It prints `RESULT: READY` or `NOT READY`; scanner gaps are warnings.

## Services
`vm-seed/services.sh install|start|stop|restart|status|uninstall` manages both. Each service runs a launcher (`run-opencode.sh`, `run-code-server.sh`) that reads `seed.conf` at start, so changing a port is: edit `seed.conf` (or re-run the seed with `--oc-port` / `--cs-port`), then `services.sh restart`.
- **OpenCode web**: `opencode web --hostname H --port P` (1.x) in the primary team folder, with `endpoint.env` loaded.
- **code-server**: `code-server --bind-addr H:P --auth none <workspace root>` (or `--auth password` with `CODE_SERVER_PASSWORD`).
- `systemd-user` units live in `~/.config/systemd/user`; the seed runs `loginctl enable-linger` so they survive logout/reboot (if that is refused, ask an admin for `sudo loginctl enable-linger <user>`). `process` mode uses `nohup` and pid files in `~/.local/state/workshop` and does not survive a reboot; re-run the one-liner after a reboot.

> **Services are unauthenticated by design** (an isolated team lab network): OpenCode web has no password and code-server uses `--auth none`. Anyone who can reach the VM ports can use the agents, the files and a terminal. Do not expose these ports beyond the lab network.
> **Exception:** OpenCode 2.x (`--v2`) cannot run without a password; its API requires HTTP Basic auth (user `opencode`). The seed generates one into `service.env` and prints where it is. Use the default 1.x line for a no-login lab.

## Sudo: what needs it
Everything above runs as the normal user. Only the scanners need root: `agents/tools/install-vm-tools.sh` (system-wide under `/usr/local/bin` and `/opt/lab-tools`). With `--vm-tools auto` (default) the seed runs it only if you are root or `sudo -n` works without a password; otherwise it skips and prints the command for an admin (`sudo agents/tools/install-vm-tools.sh`). `--vm-tools yes` fails if it cannot run; `--vm-tools no` skips. Without scanners the agents report scan steps as SKIPPED; the workshop still runs. Missing base tools (`git curl tar python3`) are installed by `bootstrap.sh` with apt/dnf only when root or `sudo -n` is available; otherwise it prints what to ask an admin to install.

## Inference endpoint settings
Real values only ever live in `~/.config/workshop/endpoint.env`. If the three values are not supplied, placeholders (`CHANGE_ME_*`) are written, the seed says so, and `verify-vm.sh` reports `NOT READY`. To fix: re-run the one-liner with the values (or `--secrets-file`), or edit `endpoint.env` (keep mode 0600) and run `services.sh restart`; add `--restage` if topics were staged with a placeholder model name.

## Files
| File | What |
|---|---|
| `seed-vm.sh` | the seeding script above |
| `verify-vm.sh` | read-only readiness check |
| `install-opencode.sh` | pinned, checksum-verified, idempotent OpenCode install (`~/.opencode/bin`, symlink in `~/.local/bin`) |
| `install-code-server.sh` | pinned, checksum-verified, idempotent code-server install (`~/.local/lib/code-server`, symlink in `~/.local/bin`) |
| `services.sh`, `run-opencode.sh`, `run-code-server.sh` | service management and launchers |

## OpenCode: version, source, checksums
Upstream repo: `github.com/anomalyco/opencode` (formerly `sst/opencode`; GitHub redirects). Asset names for Linux: `opencode-linux-{x64,arm64}[-baseline][-musl].tar.gz` (the tarball holds one file, `opencode`). The official installer (`curl -fsSL https://opencode.ai/install | bash`) puts the binary in `~/.opencode/bin` and uses exactly these assets, but it only installs 1.x and does no checksum verification, so this repo downloads the asset itself and verifies a pinned SHA-256.

| Version | Role | Linux x64 SHA-256 | Where the hash comes from |
|---|---|---|---|
| **1.18.29** (default) | V1 line (the reference version the lab was tested with) | `ea800b7f...1194` | GitHub's recorded asset digest for the release; re-verified by downloading the asset |
| 2.4.5 | V2 option (`--v2`) | `51a439e5...fdff` | upstream `SHA256SUMS` in the release (the script re-checks it live) and the GitHub digest |

All other Linux variants (arm64, musl, baseline) are pinned in `install-opencode.sh`. The script picks `-baseline` when the CPU lacks AVX2 and `-musl` on musl libc, like the official installer. Offline VM: download the asset on another machine and run `install-opencode.sh --archive FILE`.

`opencode --version` prints `1.18.29` for 1.x and `opencode v2.4.5` for 2.x; the scripts handle both. Config format differs: topic folders ship V2 (`opencode.jsonc`, `.opencode/agents`) and V1 (`opencode.json`, `compat/opencode-v1/`). `seed-vm.sh` stages topic folders in the format matching the installed major version (V1 by default).

## code-server: version, source, checksums
Pinned **4.149.0** from `github.com/coder/code-server` releases, the self-contained `code-server-4.149.0-linux-{amd64,arm64}.tar.gz` (glibc Linux). Upstream publishes no checksum file for it, so the pinned SHA-256 is the digest GitHub records for the asset, re-verified by downloading it: amd64 `2a6afc16...10c1`, arm64 `f9b22c68...7067` (arm64 from the GitHub digest only). Offline VM: `install-code-server.sh --archive FILE`.

## Scanners (optional for attendees)
`agents/tools/install-vm-tools.sh` installs gitleaks 8.30.1, trivy 0.77.0, kubeconform 0.8.0, shellcheck 0.12.0, semgrep 1.188.0, ruff 0.17.6 (SHA-256-pinned, cross-checked against upstream checksum files where published) and warms offline caches under `/opt/lab-tools`. See `agents/tools/vm-tools.md`.
