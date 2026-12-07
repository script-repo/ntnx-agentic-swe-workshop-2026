#!/usr/bin/env bash
# Launcher for the OpenCode web service (used by systemd and by services.sh). Reads settings at start time from
#   $WORKSHOP_CONFIG_DIR (default ~/.config/workshop): seed.conf (non-secret), endpoint.env + service.env (secrets, mode 0600).
# No authentication by design on OpenCode 1.x (isolated lab network). OpenCode 2.x always enforces HTTP Basic auth
# (user "opencode"); its password comes from OPENCODE_SERVER_PASSWORD in service.env.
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
[ -n "${OPENCODE_SERVER_PASSWORD:-}" ] || unset OPENCODE_SERVER_PASSWORD
cd "$PRIMARY_DIR" 2>/dev/null || cd "$WORKSPACE_ROOT"
if [ "$OC_FLAVOR" = v1 ]; then
  exec opencode web --hostname "$OC_HOST" --port "$OC_PORT"
else
  exec opencode serve --hostname "$OC_HOST" --port "$OC_PORT"
fi
