#!/usr/bin/env bash
# Manage the two workshop services (OpenCode web, code-server) on this VM.
#   vm-seed/services.sh install|uninstall|start|stop|restart|status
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
    pkill -TERM -P "$p" 2>/dev/null || true; kill -TERM "$p" 2>/dev/null || true
    for _ in 1 2 3 4 5 6 7 8 9 10; do kill -0 "$p" 2>/dev/null || break; sleep 0.5; done
    kill -KILL "$p" 2>/dev/null || true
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
        systemd-*) sctl "$cmd" "$s.service" ;;
        *) case "$cmd" in start) proc_start "$s" ;; stop) proc_stop "$s" ;; restart) proc_stop "$s"; proc_start "$s" ;; esac ;;
      esac
    done ;;
  status)
    rc=0
    for s in "${SVC[@]}"; do
      case "$MODE" in
        systemd-*) if sctl is-active --quiet "$s.service"; then echo "$s: active"; else echo "$s: NOT active"; rc=1; fi ;;
        *) if is_running "$s"; then echo "$s: running (pid $(cat "$(pidfile "$s")"))"; else echo "$s: NOT running"; rc=1; fi ;;
      esac
    done; exit $rc ;;
  *) sed -n '2,8p' "$0"; exit 2 ;;
esac
