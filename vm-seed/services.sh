#!/usr/bin/env bash
# Manage the two workshop services (OpenCode web, code-server) on this VM.
#   vm-seed/services.sh install|uninstall|start|stop|restart|status
#   vm-seed/services.sh password    print the OpenCode 2.x web password (user is always "opencode")
#   vm-seed/services.sh link        print a one-click sign-in URL for the OpenCode web UI (contains the password)
#   vm-seed/services.sh endpoint    set or rotate the inference endpoint / key (same as configure-endpoint.sh)
# Mode comes from ~/.config/workshop/seed.conf (SERVICE_MODE), written by seed-vm.sh:
#   systemd-user    units in ~/.config/systemd/user (needs loginctl enable-linger to survive logout/reboot)
#   systemd-system  units in /etc/systemd/system with User=<you> (needs root/sudo)
#   process         plain background processes (nohup, pid files in ~/.local/state/workshop); no auto-start on reboot
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
CONF="${WORKSHOP_CONFIG_DIR:-$HOME/.config/workshop}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/workshop"
# shellcheck source=/dev/null
[ -f "$CONF/seed.conf" ] && . "$CONF/seed.conf"
MODE="${SERVICE_MODE:-process}"
SVC=(workshop-opencode workshop-code-server)
OC_FLAVOR="${OC_FLAVOR:-v2}"; OC_PORT="${OC_PORT:-4096}"
export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"
getv() { [ -f "$1" ] || return 0; sed -n "s/^$2='\\(.*\\)'\$/\\1/p" "$1" 2>/dev/null | head -1 || true; }
oc_password() { local v; v="$(getv "$CONF/service.env" OPENCODE_PASSWORD)"; [ -n "$v" ] || v="$(getv "$CONF/service.env" OPENCODE_SERVER_PASSWORD)"; printf '%s' "$v"; }
# OpenCode 2.x servers of this user ("opencode serve ..."): there must be exactly one, ours.
oc_pids() { pgrep -u "$(id -u)" -f '^[^ ]*opencode serve( |$)' 2>/dev/null || true; }
# Stop every OpenCode 2.x server of this user (our service and any stray background `serve --service`).
reap_oc() {
  [ "$OC_FLAVOR" = v2 ] || return 0
  command -v opencode >/dev/null 2>&1 && timeout 10 opencode service stop >/dev/null 2>&1 || true
  local p; p="$(oc_pids)"
  if [ -n "$p" ]; then
    # shellcheck disable=SC2086
    kill -TERM $p 2>/dev/null || true
    for _ in 1 2 3 4 5 6 7 8 9 10; do [ -z "$(oc_pids)" ] && break; sleep 0.5; done
    p="$(oc_pids)"; # shellcheck disable=SC2086
    [ -z "$p" ] || kill -KILL $p 2>/dev/null || true
  fi
}
launcher() { case "$1" in workshop-opencode) echo "$here/run-opencode.sh" ;; workshop-code-server) echo "$here/run-code-server.sh" ;; esac; }
desc() { case "$1" in workshop-opencode) echo "Workshop: OpenCode web UI" ;; workshop-code-server) echo "Workshop: code-server (browser VS Code)" ;; esac; }
unit_text() {   # $1=service $2=user|system
  cat <<UNIT
[Unit]
Description=$(desc "$1")
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=$(launcher "$1")
Restart=on-failure
RestartSec=3
Environment=WORKSHOP_CONFIG_DIR=$CONF
$( if [ "$2" = system ]; then printf 'User=%s\nEnvironment=HOME=%s\n' "$(id -un)" "$HOME"; fi )

[Install]
WantedBy=$( [ "$2" = system ] && echo multi-user.target || echo default.target )
UNIT
}
sctl() { if [ "$MODE" = systemd-system ]; then if [ "$(id -u)" = 0 ]; then systemctl "$@"; else sudo -n systemctl "$@"; fi; else systemctl --user "$@"; fi; }
unit_dir() { if [ "$MODE" = systemd-system ]; then echo /etc/systemd/system; else echo "$HOME/.config/systemd/user"; fi; }
write_unit() {  # $1=service
  local d f kind=user; d="$(unit_dir)"; f="$d/$1.service"; [ "$MODE" = systemd-system ] && kind=system
  if [ "$kind" = system ] && [ "$(id -u)" != 0 ]; then unit_text "$1" system | sudo -n tee "$f" >/dev/null
  else mkdir -p "$d"; unit_text "$1" "$kind" > "$f"; fi
}
pidfile() { echo "$STATE/$1.pid"; }
is_running() { local p; p="$(cat "$(pidfile "$1")" 2>/dev/null || true)"; [ -n "$p" ] && kill -0 "$p" 2>/dev/null; }
proc_start() {
  mkdir -p "$STATE"
  if is_running "$1"; then echo "$1: already running (pid $(cat "$(pidfile "$1")"))"; return; fi
  WORKSHOP_CONFIG_DIR="$CONF" setsid nohup "$(launcher "$1")" >"$STATE/$1.log" 2>&1 </dev/null &
  echo $! > "$(pidfile "$1")"; echo "$1: started (pid $!, log $STATE/$1.log)"
}
proc_stop() {
  if is_running "$1"; then
    local p; p="$(cat "$(pidfile "$1")")"
    kill -TERM -- "-$p" 2>/dev/null || true; pkill -TERM -P "$p" 2>/dev/null || true; kill -TERM "$p" 2>/dev/null || true
    for _ in 1 2 3 4 5 6 7 8 9 10; do kill -0 "$p" 2>/dev/null || break; sleep 0.5; done
    kill -KILL -- "-$p" 2>/dev/null || true; kill -KILL "$p" 2>/dev/null || true
    echo "$1: stopped"
  else echo "$1: not running"; fi
  rm -f "$(pidfile "$1")"
}
cmd="${1:-status}"
case "$cmd" in
  install)
    case "$MODE" in
      systemd-user|systemd-system)
        for s in "${SVC[@]}"; do write_unit "$s"; done
        sctl daemon-reload; for s in "${SVC[@]}"; do sctl enable "$s.service" >/dev/null 2>&1 || true; done
        echo "Installed $MODE units in $(unit_dir)" ;;
      *) echo "Mode '$MODE': nothing to install (processes are started directly)." ;;
    esac ;;
  uninstall)
    for s in "${SVC[@]}"; do
      case "$MODE" in systemd-*) sctl disable --now "$s.service" >/dev/null 2>&1 || true; rm -f "$(unit_dir)/$s.service" 2>/dev/null || sudo -n rm -f "$(unit_dir)/$s.service" || true ;; *) proc_stop "$s" ;; esac
    done; [ "${MODE#systemd}" != "$MODE" ] && sctl daemon-reload || true ;;
  start|stop|restart)
    for s in "${SVC[@]}"; do
      case "$MODE" in
        systemd-*)
          case "$cmd" in
            stop) sctl stop "$s.service"; [ "$s" != workshop-opencode ] || reap_oc ;;
            restart) [ "$s" != workshop-opencode ] || { sctl stop "$s.service"; reap_oc; }; sctl "$([ "$s" = workshop-opencode ] && echo start || echo restart)" "$s.service" ;;
            start) [ "$s" != workshop-opencode ] || sctl is-active --quiet "$s.service" || reap_oc; sctl start "$s.service" ;;
          esac ;;
        *) case "$cmd" in
             start) [ "$s" != workshop-opencode ] || { is_running "$s" || reap_oc; }; proc_start "$s" ;;
             stop) proc_stop "$s"; [ "$s" != workshop-opencode ] || reap_oc ;;
             restart) proc_stop "$s"; [ "$s" != workshop-opencode ] || reap_oc; proc_start "$s" ;;
           esac ;;
      esac
    done ;;
  status)
    rc=0
    for s in "${SVC[@]}"; do
      case "$MODE" in
        systemd-*) if sctl is-active --quiet "$s.service"; then echo "$s: active"; else echo "$s: NOT active"; rc=1; fi ;;
        *) if is_running "$s"; then echo "$s: running (pid $(cat "$(pidfile "$s")"))"; else echo "$s: NOT running"; rc=1; fi ;;
      esac
    done
    if [ "$OC_FLAVOR" = v2 ]; then
      n="$(oc_pids | wc -l)"
      if [ "$n" -gt 1 ]; then echo "OpenCode servers: $n running (expected 1): run  vm-seed/services.sh restart"; rc=1; else echo "OpenCode servers: $n"; fi
    fi
    exit $rc ;;
  password)
    [ "$OC_FLAVOR" = v2 ] || { echo "OpenCode 1.x has no password unless OPENCODE_SERVER_PASSWORD is set in $CONF/service.env." >&2; exit 1; }
    pw="$(oc_password)"; [ -n "$pw" ] || { echo "No OpenCode password found in $CONF/service.env (seed this VM first)." >&2; exit 1; }
    echo "OpenCode web sign-in: user 'opencode', password:" >&2; printf '%s\n' "$pw" ;;
  link)
    pw="$(oc_password)"; [ -n "$pw" ] || { echo "No OpenCode password found in $CONF/service.env." >&2; exit 1; }
    host="${PUBLIC_HOST:-}"; [ -n "$host" ] || host="$(hostname -I 2>/dev/null | awk '{print $1}')"; [ -n "$host" ] || host="$(hostname -f 2>/dev/null || hostname)"
    tok="$(printf 'opencode:%s' "$pw" | base64 -w0 | python3 -c 'import sys,urllib.parse; print(urllib.parse.quote(sys.stdin.read().strip(), safe=""))')"
    echo "Open this in the browser (it signs in with the OpenCode password; do not share it outside the team):" >&2
    printf 'http://%s:%s/?auth_token=%s\n' "$host" "$OC_PORT" "$tok" ;;
  endpoint|configure-endpoint)
    shift
    exec "$here/configure-endpoint.sh" "$@" ;;
  *) sed -n '2,11p' "$0"; exit 2 ;;
esac
