#!/usr/bin/env bash
# Launcher for the code-server (browser VS Code) service. Reads ~/.config/workshop/seed.conf (+ service.env for the
# optional password). Default is --auth none (isolated lab network); set CODE_SERVER_PASSWORD in service.env
# (seed-vm.sh --code-server-password) to switch to password auth.
set -euo pipefail
CONF="${WORKSHOP_CONFIG_DIR:-$HOME/.config/workshop}"
set -a
# shellcheck source=/dev/null
. "$CONF/seed.conf"
# shellcheck source=/dev/null
[ -f "$CONF/endpoint.env" ] && . "$CONF/endpoint.env"
# shellcheck source=/dev/null
[ -f "$CONF/service.env" ] && . "$CONF/service.env"
set +a
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"
# GitHub Copilot Chat is bundled with this VS Code build; it is switched off by the user settings that install-code-server.sh
# writes (chat.disableAIFeatures, github.copilot.enable). The lab uses the OpenCode extension (sst-dev.opencode) instead.
args=(--bind-addr "$CS_HOST:$CS_PORT" --user-data-dir "${CODE_SERVER_DATA_DIR:-$HOME/.local/share/code-server}" --disable-telemetry --disable-update-check --disable-workspace-trust)
if [ -n "${CODE_SERVER_PASSWORD:-}" ]; then
  args+=(--auth password); export PASSWORD="$CODE_SERVER_PASSWORD"
else
  args+=(--auth none); unset PASSWORD HASHED_PASSWORD 2>/dev/null || true
fi
exec code-server "${args[@]}" "$WORKSPACE_ROOT"
