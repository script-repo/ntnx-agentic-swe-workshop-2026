#!/usr/bin/env bash
# Launcher for the OpenCode web service (used by systemd and by services.sh). Reads settings at start time from
#   $WORKSHOP_CONFIG_DIR (default ~/.config/workshop): seed.conf (non-secret), endpoint.env + service.env (secrets, mode 0600).
#
# OpenCode 2.x (default): ONE shared server, `opencode serve --service`, the same process OpenCode's own background
#   service runs, so terminals in code-server (`opencode`, `opencode run`) attach to it instead of starting a second
#   server. Its listen address and password come from OpenCode's service config (~/.config/opencode/service.json, 0600),
#   which this script refreshes from seed.conf / service.env on every start. 2.x has NO supported no-auth mode: the
#   server always requires HTTP Basic auth (user "opencode"); the password is OPENCODE_PASSWORD in service.env.
# OpenCode 1.x (opt-in, seed-vm.sh --v1): `opencode web`, no authentication unless OPENCODE_SERVER_PASSWORD is set.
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
cd "$PRIMARY_DIR" 2>/dev/null || cd "$WORKSPACE_ROOT"
if [ "$OC_FLAVOR" = v1 ]; then
  [ -n "${OPENCODE_SERVER_PASSWORD:-}" ] || unset OPENCODE_SERVER_PASSWORD
  exec opencode web --hostname "$OC_HOST" --port "$OC_PORT"
fi
pw="${OPENCODE_PASSWORD:-${OPENCODE_SERVER_PASSWORD:-}}"
[ -n "$pw" ] || { echo "run-opencode.sh: no OPENCODE_PASSWORD in $CONF/service.env (OpenCode 2.x requires one). Re-run vm-seed/seed-vm.sh." >&2; exit 1; }
# These settings are stored by OpenCode in service.json (mode 0600). `service set` also stops a managed server that is
# already running with the old settings, so a stray background service is replaced, never duplicated.
opencode service set hostname "$OC_HOST" >/dev/null
opencode service set port "$OC_PORT" >/dev/null
opencode service set password "$pw" >/dev/null
# Keep the password out of the server's environment (agent shell commands inherit it).
unset OPENCODE_PASSWORD OPENCODE_SERVER_PASSWORD pw
exec opencode serve --service
