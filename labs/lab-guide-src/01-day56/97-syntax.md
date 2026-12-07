
## Appendix L · OpenCode and pipeline syntax: what's confirmed and what isn't

Researched December 6, 2026. OpenCode's website documents the **V2** configuration. The project repository (now `github.com/anomalyco/opencode`) still carries the **V1** docs at tag `v1.18.21`. The package ships V2 files, plus V1 copies in `compat/opencode-v1/`.

| Feature | What this package uses | Status |
|---|---|---|
| Project rules | `AGENTS.md` in the project root (also global `~/.config/opencode/AGENTS.md`; `/init` generates one; `CLAUDE.md` fallback) | **Confirmed** (rules docs) |
| Config file | `opencode.jsonc` in the project root, `$schema: https://opencode.ai/config.json`, `{env:VAR}` substitution | **Confirmed** (config docs). `{env:…}` inside `providers.*.settings` [VERIFY] in dry run |
| Custom agents | `.opencode/agents/<id>.md`, frontmatter `description`, `mode`, `steps`, `color`, `permissions` (ordered list of `{action, resource, effect}`, last match wins); body = system prompt | **Confirmed** (V2 agents and permissions docs). V1 uses a `permission:` map with `bash`/`task` keys (copies in `compat/`) |
| Permission actions | `shell`, `edit`, `read`, `skill`, `subagent`, `webfetch`, `websearch`, `question`, `external_directory`; `*` matches any characters including `/` | **Confirmed** (V2 permissions docs) |
| Skills | `.opencode/skills/<id>/SKILL.md` with `name` and `description`; loaded through the `skill` tool; per-agent `skill` permission; `@skill-id` loads one manually | **Confirmed** in V1 and V2. V1 requires `name` = directory name (lowercase kebab); V2 takes the ID from the path. This package satisfies both |
| Commands | `.opencode/commands/<name>.md` → `/name`; frontmatter `description`, `agent`; `$ARGUMENTS`, `$1`; `` !`cmd` `` shell injection | **Confirmed** (commands docs). Note: the highest `$N` swallows the rest of the arguments, so `/build-task` uses `$ARGUMENTS` only |
| Non-interactive runs | `opencode run --agent queue-runner --title "…" "<message>"` | `--agent` and `--title` **confirmed** in V1 CLI docs and source. The V2 CLI page documents `opencode run` but not its flags, so run `opencode run --help` [VERIFY]. `--auto` (auto-approve non-denied permissions) exists in the source [VERIFY], and isn't used by default |
| Agent switching | V2 keybinds `agent.cycle` = `shift+tab`, `agent.list` = leader + `a` (leader `ctrl+x`). V1: `Tab` cycles primary agents, `@name` invokes a subagent | **Confirmed** per version docs. Installed keybinds may differ [VERIFY] |
| Subagents | V2: ask the primary agent to "use the X subagent" (`subagent` tool, background child session). V1: `@name` | **Confirmed**. This guide uses primary agents and switching, which is simpler for non-coders |
| OpenAI-compatible provider | V2: `providers.<id>.package: "@opencode/ai/providers/openai-compatible"`, `settings.baseURL`, `env: ["NAI_API_KEY"]`, `models.<alias>.modelID`. V1: `provider.<id>.npm: "@ai-sdk/openai-compatible"`, `options.baseURL`, `options.apiKey` | **Confirmed** (V2 providers docs; V1 providers docs) |
| "Memory" | No dedicated memory feature is documented. This package uses `AGENTS.md` (with a Decisions log), `spec.md` and the repo history as the shared memory | **Not a documented OpenCode feature.** Closest supported mechanism used |
| Install command | V2 docs show `npm install --global @opencode/cli`; older releases used `opencode-ai` | [VERIFY] Facilitator pre-installs it (Appendix K item 3) |
| GHCR workflow | `permissions: packages: write`; `docker/login-action` (`registry: ghcr.io`, `github.actor`, `GITHUB_TOKEN`); `docker/build-push-action`; lowercase image name | **Confirmed** (GitHub docs). Majors `checkout@v6`, `login-action@v4`, `build-push-action@v7` were current at research time; `setup-python@v6` [VERIFY]. Pin to SHAs for production |
| Flux image automation | `image.toolkit.fluxcd.io/v1` (ImageRepository, ImagePolicy, ImageUpdateAutomation); `source.toolkit.fluxcd.io/v1` GitRepository; `kustomize.toolkit.fluxcd.io/v1` Kustomization; setter markers `{"$imagepolicy": "<ns>:<policy>:tag"}` / `:name`; `{{ .Changed.Summary }}` | **Confirmed** (Flux docs). Controller versions on NKP [VERIFY] |
| MetalLB | `type: LoadBalancer`; annotation `metallb.io/address-pool` | **Confirmed** (MetalLB docs). Pool name [FACILITATOR SETUP] |
| Kustomize builds | All three overlays build with kustomize v5.4.3 (tested on the box after personalization) | **Tested** |
