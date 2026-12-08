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
  | NAI_BASE_URL=https://<nai-host>/enterpriseai/gateway/v1 NAI_API_KEY=<team-key> NAI_MODEL=<model> \
    bash -s -- --team grp02 --topics 01 --oc-port 4096 --cs-port 8080
```
`NAI_MODEL` is the unified endpoint name. Add `NAI_INSECURE_TLS=1` on that same `bash` side when the gateway certificate is self-signed or does not match the host. To keep the key out of shell history, put the `NAI_*=` lines in a file (mode 0600) and add `--secrets-file /path/file`. Add `--dry-run` to preview everything without changing anything (it clones to a temporary folder).

It is idempotent: re-running updates the clone (fast-forward only; a dirty checkout is left alone), keeps existing settings, never overwrites staged work, and restarts the services only when their settings changed.

### Bootstrap options (`bootstrap.sh`; everything else is passed to `seed-vm.sh`)
`--dir DIR` (default `~/ntnx-agentic-swe-workshop-2026`, env `WORKSHOP_REPO_DIR`), `--ref REF` (branch/tag, default `main`), `--repo-url URL`, `--dry-run`.

### Seed options (`vm-seed/seed-vm.sh --help` has the full list)
| Option / env | Default | Meaning |
|---|---|---|
| `--team grpNN` | from hostname (`app-grp-02` -> `grp02`), else `$TEAM`, else `grp01` | team seat |
| `--org NAME` / `GITHUB_ORG` | `workshop-org` | written into the staged deploy files. The seed configures the neutral origin agentic-workshop-grpNN, without pushing |
| `--topics LIST` | `01` | `01`, `all`, `none`, or e.g. `01,04` (numbers or slugs). Topics 02-06 are scaffolds |
| `--default-topic N` | first topic | the folder OpenCode opens in |
| `--oc-host/--oc-port` | `0.0.0.0` / `4096` | OpenCode web bind |
| `--cs-host/--cs-port` | `0.0.0.0` / `8080` | code-server bind |
| `NAI_BASE_URL` `NAI_API_KEY` `NAI_MODEL`, `--secrets-file` | **required** for a working deploy; placeholders if omitted | inference endpoint (see below) |
| `--opencode-version V` / `--v1` | `2.4.5` | OpenCode version. 2.4.5 (V2) is the default; `--v1` selects 1.18.29 (`--v2` is accepted and does nothing) |
| `--oc-password PW` / `WORKSHOP_OC_PASSWORD` | lab default `opencode` | OpenCode web password (min 8 chars, no spaces or quotes); kept in `service.env`. A re-run with no flag keeps an existing password; it does not reset it to the default |
| `--vscode-extension-archive F` / `--no-vscode-extension` | download / installed | offline `.vsix` for the OpenCode extension, or skip it and the Copilot-off settings |
| `--no-claude` | Claude Code installed | skip Claude Code (CLI, VS Code extension and its settings) |
| `--claude-archive F`, `--claude-extension-archive F` | download | pre-downloaded Claude Code binary / `Anthropic.claude-code-2.1.337@linux-<x64\|arm64>.vsix` (offline VM); checksums are still verified |
| `NAI_CLAUDE_MODEL` | `NAI_MODEL` | name of the **Messages**-type unified endpoint Claude Code calls |
| `NAI_ANTHROPIC_BASE_URL` | `https://<host of NAI_BASE_URL>/enterpriseai/gateway` | gateway root for Claude Code (it adds `/v1/messages`) |
| `NAI_CLAUDE_API_KEY` | `NAI_API_KEY` | Bearer token for Claude Code |
| `NAI_INSECURE_TLS=1` / `--insecure-tls` | off | gateway certificate is self-signed or the name does not match; sets `NODE_TLS_REJECT_UNAUTHORIZED=0` for OpenCode and Claude Code |
| `NAI_MAX_OUTPUT_TOKENS` | `8192` | Claude Code output cap. The default 128000-token request does not fit a 131072-token model |
| `NAI_CONTEXT_TOKENS` | `131072` | context window Claude Code assumes for the endpoint name |
| `--code-server-password PW` | none (`--auth none`) | optional password for code-server |
| `--service-mode` | `auto` | `systemd-user` if a user systemd bus exists, else `process`; or `systemd-system` (root/sudo), `process`, `none` |
| `--vm-tools auto|yes|no` | `auto` | scanners, see "Sudo" below |
| `--restage` | off | move an existing staged folder aside (`<dir>.bak-<time>`) and stage again, for example after the real model name is known |
| `--seed-tag TAG` | none | image seed tag from your facilitator for the staged deploy files |
| `--opencode-archive F`, `--code-server-archive F` | download | install from pre-downloaded release archives (offline VM); checksums are still verified |
| `--public-host HOST` | auto-detected IP | name printed in the URLs |

## What `seed-vm.sh` does (in order)
1. Checks `git curl tar sha256sum python3>=3.10` and PyYAML (installs PyYAML with `pip --user`, or via `sudo -n` apt/dnf if that is possible).
2. Writes `~/.config/workshop/endpoint.env` (`NAI_*`) and `service.env` (the OpenCode web password, `OPENCODE_PASSWORD`, and the optional code-server password), both mode 0600 in a 0700 folder, **outside the repo**, by calling `configure-endpoint.sh --no-restart --allow-placeholders` (the same script you run later to rotate the key). Merge order: flags/environment/secrets file, then values already in the file, then placeholders. Adds a guarded block to `~/.bashrc` so terminals (including the one in code-server) get `NAI_*` and `~/.local/bin`.
3. Installs pinned **OpenCode** (`install-opencode.sh`), pinned **code-server** (`install-code-server.sh`) and pinned **Claude Code** (`install-claude.sh`: CLI plus VS Code extension), user-level, SHA-256 verified. `install-code-server.sh` also installs the official **OpenCode VS Code extension** and turns Copilot off (see "VS Code: OpenCode instead of Copilot").
4. Scanners (trivy, semgrep, kubeconform, gitleaks, shellcheck, ruff + offline caches) only if allowed, see "Sudo".
5. Writes the global OpenCode provider config (`~/.config/opencode/opencode.jsonc`, or `opencode.json` for 1.x, mode 600). It references `{env:NAI_BASE_URL}` / `{env:NAI_API_KEY}`; no key inside. An existing file that this script did not write is left alone.
6. Stages the topic workspaces under `~/workshop/<team>-<slug>` with `start.sh` (non-interactive): fresh git repo, agent pack, personalized for the team and model. Also mirrors that pack into `.claude/agents` and `.claude/skills` so Claude Code loads the same agents and skills. Never overwrites.
7. Records `~/.config/workshop/seed.conf` (no secrets), installs and starts the two services, prints the URLs.

Then run `vm-seed/verify-vm.sh` (add `--endpoint` to call `GET $NAI_BASE_URL/models` once). It checks settings and file modes, versions, services (and that exactly one OpenCode server runs), ports, OpenCode health (2.x: `GET /api/info` answers 401 without the password and reports the pinned version with it; 1.x: `/global/health`), code-server `/healthz`, that the running OpenCode server loaded the `nai` provider, the VS Code extension and Copilot-off settings, and the staged workspaces. It prints `RESULT: READY` or `NOT READY`; scanner gaps are warnings.

## Services
`vm-seed/services.sh install|start|stop|restart|status|uninstall` manages both. Each service runs a launcher (`run-opencode.sh`, `run-code-server.sh`) that reads `seed.conf` at start, so changing a port is: edit `seed.conf` (or re-run the seed with `--oc-port` / `--cs-port`), then `services.sh restart`.
- **OpenCode web (2.x)**: `opencode serve --service`, one shared server in the primary team folder with `endpoint.env` loaded. This is the same process OpenCode's own background service runs, so `opencode` and `opencode run` in a code-server terminal attach to it (using the password OpenCode keeps in `~/.config/opencode/service.json`, mode 0600) instead of starting a second server. The launcher refreshes the listen address, port and password in that file from `seed.conf` / `service.env` on every start. (1.x: `opencode web --hostname H --port P`.)
- **code-server**: `code-server --bind-addr H:P --auth none <workspace root>` (or `--auth password` with `CODE_SERVER_PASSWORD`).
- `systemd-user` units live in `~/.config/systemd/user`; the seed runs `loginctl enable-linger` so they survive logout/reboot (if that is refused, ask an admin for `sudo loginctl enable-linger <user>`). `process` mode uses `nohup` and pid files in `~/.local/state/workshop` and does not survive a reboot; re-run the one-liner after a reboot.

### Logins: what is protected and what is not
- **code-server has no login** (`--auth none`) by design: an isolated team lab network. Anyone who can reach the port gets files and a terminal. Do not expose it beyond the lab network.
- **OpenCode 2.x cannot run without a password.** Researched against 2.4.5 and the docs (`opencode.ai/docs/cli/web`, `/docs/migrate-v1`): the server always requires HTTP Basic auth (user is always `opencode`); there is no flag, environment variable or config key to turn it off (`OPENCODE_PASSWORD=""` counts as "unset" and a random password is generated; the upstream feature request for a no-auth flag, anomalyco/opencode#43039, is still open). The static web page loads without it, every `/api` call needs it. This repo does not patch or bypass that.
- So each VM gets **one password for the whole team**. The lab default, used on a fresh VM when you set no override, is **`opencode`** (8 characters, same as the username). It is a documented lab default, not a secret; the done banner prints it. Override it for a session or a whole class with `WORKSHOP_OC_PASSWORD` / `--oc-password` (min 8 chars, no spaces or quotes). A re-run of the seed or one-liner with no password flag **keeps** a password already in `service.env`; it does not reset it back to `opencode`. VMs seeded before this default (which used a generated password) therefore keep that generated password until you set `--oc-password opencode` (or another value) once. The password lives only in `~/.config/workshop/service.env` (mode 0600) and OpenCode's own `service.json` (0600), never in the repo.
  - Show it: `vm-seed/services.sh password`
  - One-click sign-in URL for the browser: `vm-seed/services.sh link` (it carries the password in an `auth_token` query parameter that the 2.4.5 web UI reads; treat a custom-password URL as a secret). Not tried in a real browser by the author of this repo; if it does not sign you in, type the password instead.
  - The browser remembers the sign-in. Changing the password signs everyone out.
- The provider config (`NAI_*`) is read by the **server**, so the web UI, terminals and the VS Code extension all use the lab model as soon as someone has signed in; there is nothing to configure in the UI.
- Stopping: `vm-seed/services.sh stop|restart` also stops any other `opencode serve` process of that user (for example a background service some client started on its own), so there is never a duplicate server. `services.sh status` prints `OpenCode servers: N` and fails if N > 1.

## VS Code: OpenCode instead of Copilot
- `install-code-server.sh` installs **`sst-dev.opencode` 1.0.1**, the official OpenCode extension (publisher SST, the OpenCode project; MIT; published on Open VSX, the registry code-server uses). It downloads the `.vsix` from Open VSX and checks the pinned SHA-256 `37206764...dec6` (the same value Open VSX serves in its `.sha256` file) before `code-server --install-extension`. Offline VM: `--extension-archive FILE` (seed: `--vscode-extension-archive FILE`). Skip: `--no-extension` (seed: `--no-vscode-extension`).
- What it does (1.0.1 is a small launcher): `Ctrl+Esc` or the OpenCode button at the top right of an editor opens a terminal beside the code and types `opencode`; `Ctrl+Shift+Esc` opens another; `Alt+Ctrl+K` inserts an `@file#lines` reference. That terminal gets `NAI_*` and `PATH` from the guarded `~/.bashrc` block, and `opencode` attaches to the shared 2.x server automatically (password from `service.json`), so there is nothing to configure and no second password prompt. It does not add a chat panel; for a graphical UI use the OpenCode web page.
- code-server 4.149 is VS Code 1.149 and **bundles GitHub Copilot Chat** (built-in extension `github.copilot-chat` 0.77.0). It cannot be uninstalled like a user extension, so the seed writes `~/.local/share/code-server/User/settings.json` with `chat.disableAIFeatures: true` (hides the Chat view and disables the bundled chat extension), `github.copilot.enable: {"*": false}`, `github.copilot.nextEditSuggestions.enabled: false`, `extensions.ignoreRecommendations: true` and no extension auto-update. Existing settings are kept (only these keys are set). `verify-vm.sh` checks that OpenCode is installed, that no Copilot extension is installed and that the settings are present. No Copilot extension from the marketplace is ever installed.

## Claude Code (CLI + VS Code extension)
**What is installed** (`install-claude.sh`, user-level, no sudo, no Node.js, no Anthropic login):
- The **Claude Code CLI 2.1.337** (`~/.local/lib/claude-code/2.1.337/claude`, symlink `~/.local/bin/claude`). Source: Anthropic's release host `downloads.claude.ai/claude-code-releases/2.1.337/<platform>/claude`, the same place Anthropic's official installer downloads from. The SHA-256 is pinned per platform (linux x64/arm64, glibc and musl) from Anthropic's `manifest.json` for that version (linux-x64 `e102f575...e282`, re-verified by downloading it). The official guide needs 2.1.285 or later. Auto-update is off, so the version stays pinned.
- The **Claude Code VS Code extension** `Anthropic.claude-code` 2.1.337 from Open VSX (platform build `linux-x64` or `linux-arm64`, pinned SHA-256 `313c482e...8dc3` / `4683d767...4f7a`, equal to what Open VSX serves), installed into code-server. It bundles its own copy of Claude Code and uses the same `~/.claude/settings.json`, so the panel and the terminal share one configuration. The seed also sets `claudeCode.disableLoginPrompt` so the panel never asks for an Anthropic sign-in, and `claudeCode.useTerminal` so the editor button opens `claude` in a terminal (the webview tab stays blank in this code-server build).

**How it reaches the lab model: natively, no translator.** Per the official Nutanix guide, [Configure Claude Code to use Nutanix Agent Gateway](https://www.nutanix.dev/2026/11/05/configure-anthropic-claude-code-to-use-nutanix-agent-gateway/), the NAI 2.8 Agent Gateway serves the Anthropic Messages API itself. Claude Code posts to `<gateway>/v1/messages` with `Authorization: Bearer <key>`. `configure-endpoint.sh` writes `~/.claude/settings.json` (mode 0600) in the guide's shape and `~/.claude.json` (`hasCompletedOnboarding`, so no first-run wizard):
```json
{ "env": { "ANTHROPIC_BASE_URL": "https://<NAI host>/enterpriseai/gateway", "ANTHROPIC_AUTH_TOKEN": "<key>",
           "DISABLE_TELEMETRY": "1", "DISABLE_AUTOUPDATER": "1", "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
           "CLAUDE_CODE_MAX_OUTPUT_TOKENS": "8192", "CLAUDE_CODE_MAX_CONTEXT_TOKENS": "131072" },
  "model": "<endpoint name>",
  "modelPicker": { "replaceBuiltInOptions": true, "options": [ { "model": "<endpoint name>", "label": "<endpoint name>" } ] },
  "modelOverrides": { "claude-opus-5-5": "<endpoint name>", "claude-sonnet-5-5": "<endpoint name>", "claude-haiku-5-5": "<endpoint name>" },
  "skipWebFetchPreflight": true }
```
- **Gateway URL**: `NAI_ANTHROPIC_BASE_URL` if set, else derived from `NAI_BASE_URL` as `<scheme>://<host>/enterpriseai/gateway` (a trailing `/v1` or `/v1/messages` is stripped). The derivation assumes the chat and Messages endpoints are on the same NAI host; set `NAI_ANTHROPIC_BASE_URL` if not.
- **Model**: the selected model and the `/model` picker are the unified endpoint name (`NAI_CLAUDE_MODEL`, default `NAI_MODEL`), so the status line shows that name. `modelOverrides` still rewrite the built-in Claude ids onto it. Set `NAI_CLAUDE_MODEL` only when the Messages endpoint name differs from the chat endpoint name. Optional per-tier names: `NAI_CLAUDE_OPUS_MODEL`, `NAI_CLAUDE_SONNET_MODEL`, `NAI_CLAUDE_HAIKU_MODEL`. The three IDs above are the ones Claude Code 2.1.337 uses by default; if a future version or a user picks another ID the gateway will not know it, so add that ID to `modelOverrides`. The API key is checked against this endpoint name. Sending the backing model id returns 401.
- **Output size**: `CLAUDE_CODE_MAX_OUTPUT_TOKENS` defaults to 8192 (`NAI_MAX_OUTPUT_TOKENS`) and `CLAUDE_CODE_MAX_CONTEXT_TOKENS` defaults to 131072 (`NAI_CONTEXT_TOKENS`). Claude Code's own default asks for about 128000 output tokens, which a 131072-token model rejects once the prompt is counted.
- **Certificate**: `NAI_INSECURE_TLS=1` or `--insecure-tls` writes `NODE_TLS_REJECT_UNAUTHORIZED=0` into `endpoint.env` (OpenCode's server and code-server source that file) and into Claude Code's `env`. Leave it unset when the VM trusts the certificate. A later run keeps a stored `1` unless you set `NAI_INSECURE_TLS=0`.
- **Fenced network**: the settings also carry `skipWebFetchPreflight` (from the guide) so the WebFetch tool does not check api.anthropic.com, and `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`; some Claude Code features may still need network access of their own.
- **Token**: `NAI_CLAUDE_API_KEY`, default `NAI_API_KEY` (the guide uses an NAI API client key; the gateway ignores `x-api-key`, so `ANTHROPIC_API_KEY` is removed from the settings).
- Rotate any of these without reseeding: `vm-seed/configure-endpoint.sh` (alias `services.sh endpoint`; also `--claude-base-url`, `--claude-model`, `--claude-api-key`, `--claude-reset` to drop the stored overrides, `--no-claude`). Claude Code reads its settings at launch, so a running session must be restarted.

**What the NAI side must provide** (from the guide; NAI 2.8 with the Agent Gateway): a unified endpoint of task type **Messages**, with an API client key. The guide limits task type Messages to providers or endpoints built on Anthropic models, and its setup is: Settings > Third Party Credentials (Platform Anthropic, an Anthropic API key scoped to a workspace) > Providers (Platform Anthropic) > API Client Keys (one per developer or team) > Unified Endpoints (Task Type Messages, Add Model from the Anthropic provider, one endpoint per Claude model). So prompts go from NAI out to Anthropic's API: internet access from NAI, Anthropic usage costs, and the traffic is **not private to the lab**, unlike the OpenAI-compatible endpoint OpenCode uses. The guide does not describe a local (on-NAI) model behind a Messages endpoint, so do not assume one works. If the gateway answers HTTP 400 to Claude Code, the guide suggests adding `"CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS": "1"` to `env` in `settings.json` (Claude Code sends `?beta=true`).

**Check it**: `verify-vm.sh` checks the CLI version, the settings file (mode, no placeholders, onboarding), and the extension. With `--endpoint` it also runs the guide's curl test (`POST <gateway>/v1/messages`, Bearer token, `anthropic-version: 2023-06-01`; only the HTTP status is printed) and one `claude -p` call. By hand: `claude -p "Say PONG"`, or run `claude`, open `/status` and check that the Anthropic base URL is the gateway and the auth token is `ANTHROPIC_AUTH_TOKEN` (a login method naming a claude.ai account means the settings were not picked up). Messages-endpoint errors from the guide: `API key is not provided` = the key was sent as `x-api-key` instead of Bearer; `401 failed to validate API Key against multi-endpoint types` = the model/endpoint name does not match a unified endpoint the key is attached to.

**Limits, stated plainly.**
- Tested against a **mock** gateway that implements `/enterpriseai/gateway/v1/messages` (streaming and not) and checks the Bearer token and the endpoint name, and against the real installed CLI and extension install. Not tested against a real NAI Agent Gateway, so real behaviour (which models the Messages endpoint serves, rate limits, the `?beta=true` query) is unverified.
- Agentic use (tool calls, file edits, streaming) depends on what the model behind the Messages endpoint supports. The Claude Code VS Code panel was installed and listed, but not opened in a browser here.
- There is **no OpenAI-to-Anthropic translator** (no LiteLLM, no claude-code-router). An endpoint that only speaks the OpenAI chat API is not usable by Claude Code in this setup; use OpenCode for that. A local-shim fallback was considered and left out on purpose: the maintained candidate (claude-code-router 3.x) is a 45 MB app with a native SQLite module and its own web UI.
- Claude Code's terms and licence are Anthropic's (<https://code.claude.com/docs/en/legal-and-compliance>); the binary is not redistributed by this repo, it is downloaded from Anthropic at seed time.

## Sudo: what needs it
Everything above runs as the normal user. Only the scanners need root: `agents/tools/install-vm-tools.sh` (system-wide under `/usr/local/bin` and `/opt/lab-tools`). With `--vm-tools auto` (default) the seed runs it only if you are root or `sudo -n` works without a password; otherwise it skips and prints the command for an admin (`sudo agents/tools/install-vm-tools.sh`). `--vm-tools yes` fails if it cannot run; `--vm-tools no` skips. Without scanners the agents report scan steps as SKIPPED; the workshop still runs. Missing base tools (`git curl tar python3`) are installed by `bootstrap.sh` with apt/dnf only when root or `sudo -n` is available; otherwise it prints what to ask an admin to install.

## Inference endpoint settings
`NAI_BASE_URL`, `NAI_API_KEY` and `NAI_MODEL` are **required for a working deploy**. The primary way to set them is on the one-liner (`NAI_*=` on the `bash` side of the pipe, never in the URL) or with `--secrets-file`. Real values only ever live in `~/.config/workshop/endpoint.env` (mode 0600). If the three values are not supplied, the seed still finishes but writes `CHANGE_ME_*` placeholders, warns loudly, and `verify-vm.sh` reports `NOT READY`.

To point a reused VM at a new endpoint or rotate the key **without reseeding**, run the same writer the seed uses:

```bash
NAI_BASE_URL=https://<nai-host>/enterpriseai/gateway/v1 NAI_API_KEY=<team-key> NAI_MODEL=<model> vm-seed/configure-endpoint.sh
# alias: vm-seed/services.sh endpoint
# or:    vm-seed/configure-endpoint.sh --secrets-file /path/file
# or run it on a terminal with no values: it prompts (the API key is hidden)
```

It rewrites `endpoint.env` and `service.env` (mode 0600; an existing OpenCode password is kept unless you also pass `--oc-password` / `WORKSHOP_OC_PASSWORD`) and restarts OpenCode. Add `--restage` on a later `seed-vm.sh` run if topics were staged with a placeholder model name. `configure-endpoint.sh --no-restart` writes the files only (the seed uses that, because it starts the services itself in step 7).

## Files
| File | What |
|---|---|
| `seed-vm.sh` | the seeding script above |
| `configure-endpoint.sh` | set or rotate `NAI_BASE_URL` / `NAI_API_KEY` / `NAI_MODEL` (and optionally the OpenCode password and the Claude Code gateway settings) without reseeding; restarts OpenCode |
| `verify-vm.sh` | read-only readiness check |
| `install-opencode.sh` | pinned, checksum-verified, idempotent OpenCode install (`~/.opencode/bin`, symlink in `~/.local/bin`) |
| `install-claude.sh` | pinned, checksum-verified Claude Code CLI (`~/.local/lib/claude-code`, symlink in `~/.local/bin`) and the `Anthropic.claude-code` VS Code extension; `--no-extension`, `--archive`, `--extension-archive` |
| `install-code-server.sh` | pinned, checksum-verified, idempotent code-server install (`~/.local/lib/code-server`, symlink in `~/.local/bin`), the OpenCode extension and the Copilot-off settings |
| `services.sh`, `run-opencode.sh`, `run-code-server.sh` | service management (`install|start|stop|restart|status|password|link|endpoint`) and launchers |

## OpenCode: version, source, checksums
Upstream repo: `github.com/anomalyco/opencode` (formerly `sst/opencode`; GitHub redirects). Asset names for Linux: `opencode-linux-{x64,arm64}[-baseline][-musl].tar.gz` (the tarball holds one file, `opencode`). The official installer (`curl -fsSL https://opencode.ai/install | bash`) puts the binary in `~/.opencode/bin` and uses exactly these assets, but it only installs 1.x and does no checksum verification, so this repo downloads the asset itself and verifies a pinned SHA-256.

| Version | Role | Linux x64 SHA-256 | Where the hash comes from |
|---|---|---|---|
| 1.18.29 | V1 line, opt-in (`--v1`); no password on its web UI unless you set one | `ea800b7f...1194` | GitHub's recorded asset digest for the release; re-verified by downloading the asset |
| **2.4.5** (default) | V2 line; latest 2.x release as of 2026-12-07 (v2.4.5, published 2026-12-02) | `51a439e5...fdff` | upstream `SHA256SUMS` in the release (the script re-checks it live) and the GitHub digest |

All other Linux variants (arm64, musl, baseline) are pinned in `install-opencode.sh`. The script picks `-baseline` when the CPU lacks AVX2 and `-musl` on musl libc, like the official installer. Offline VM: download the asset on another machine and run `install-opencode.sh --archive FILE`.

`opencode --version` prints `1.18.29` for 1.x and `opencode v2.4.5` for 2.x; the scripts handle both. Config format differs: topic folders ship V2 (`opencode.jsonc`, `.opencode/agents`) and V1 (`opencode.json`, `compat/opencode-v1/`). `seed-vm.sh` stages topic folders in the format matching the installed major version (V2 by default). The V2 provider block (`providers.nai` with `package: @opencode/ai/providers/openai-compatible`, `env: [NAI_API_KEY]`, `settings.baseURL: {env:NAI_BASE_URL}`, model alias `coder` -> `modelID` = your model) follows the `opencode.ai/docs/providers` custom-provider format and was exercised against 2.4.5 with a mock OpenAI-compatible endpoint (the web server listed the provider and a request reached the endpoint with the key and model name).

## code-server: version, source, checksums
Pinned **4.149.0** from `github.com/coder/code-server` releases, the self-contained `code-server-4.149.0-linux-{amd64,arm64}.tar.gz` (glibc Linux). Upstream publishes no checksum file for it, so the pinned SHA-256 is the digest GitHub records for the asset, re-verified by downloading it: amd64 `2a6afc16...10c1`, arm64 `f9b22c68...7067` (arm64 from the GitHub digest only). Offline VM: `install-code-server.sh --archive FILE`.

## Scanners (optional for attendees)
`agents/tools/install-vm-tools.sh` installs gitleaks 8.30.1, trivy 0.77.0, kubeconform 0.8.0, shellcheck 0.12.0, semgrep 1.188.0, ruff 0.17.6 (SHA-256-pinned, cross-checked against upstream checksum files where published) and warms offline caches under `/opt/lab-tools`. See `agents/tools/vm-tools.md`.

### Day 56 build check

New Day 56 workspaces automatically start the starter app on a temporary loopback
port and verify its bottom-left `Local build` badge before saving the workspace.
The seed does not push or deploy anything, and re-seeding does not change
an existing team workspace. A fresh team Actions run also verifies the badge
from the published container.

After the team Dev deployment is reachable, run the same check from its
staged workspace using the build number and exact image tag in Actions:

```bash
python3 scripts/check-build.py --url "$DEV_URL" --build 42 \
  --tag main-a1b2c3d-1796739515 --timeout 300
```

Use `42.2` for the second attempt at run 42. The check waits for the
expected badge and tag, so an older pod responding successfully does not pass.

### Scenario selection
Each team owns one neutral repository, `agentic-workshop-grpNN`. Any local topic may be staged, but only one selected scenario should be published to main per team. Do not force-push a different topic over an existing scenario. To switch after publishing, use a reviewed migration and retire the previous Flux resources before enabling the new namespace. Only topic 01 currently has a complete deployable starter; remaining topics are scaffolds.
