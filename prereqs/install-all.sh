#!/usr/bin/env bash
# One command to prepare a team VM (APP-GRP-01..04, Linux x86_64 or aarch64):
#   1. checks the base tools and PyYAML (needed by the pack's apply-pack.sh at staging time)
#   2. installs the pinned OpenCode for the current user       (prereqs/install-opencode.sh, no sudo)
#   3. installs the pinned scanners the agents use + offline caches (agents/tools/install-vm-tools.sh, needs root; x86_64 only)
#   4. runs prereqs/check.sh
#
# Usage:  prereqs/install-all.sh [--v2] [--dry-run] [--skip-opencode] [--skip-tools] [--archive FILE]
#   --v2             install OpenCode 2.4.5 instead of the default 1.18.29
#   --archive FILE   offline OpenCode archive passed to install-opencode.sh
#   --skip-tools     do not run install-vm-tools.sh (scanners are optional; agents report SKIPPED without them)
# Facilitators normally run this once per VM before the day; it is safe to re-run (every step is idempotent).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$here")"
oc_args=(); DRY=0; SKIP_OC=0; SKIP_TOOLS=0
while [ $# -gt 0 ]; do
  case "$1" in
    --v2) oc_args+=(--v2); shift ;;
    --dry-run) DRY=1; oc_args+=(--dry-run); shift ;;
    --skip-opencode) SKIP_OC=1; shift ;;
    --skip-tools) SKIP_TOOLS=1; shift ;;
    --archive) oc_args+=(--archive "${2:?--archive needs a file}"); shift 2 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
say() { echo; echo "######## $*"; }

say "1/4 base tools"
miss=0
for c in git curl tar sha256sum python3; do
  if command -v "$c" >/dev/null 2>&1; then echo "ok       $c"; else echo "MISSING  $c"; miss=1; fi
done
[ "$miss" = 0 ] || { echo "Install the missing tools with your package manager (for example: sudo apt install git curl tar coreutils python3), then re-run."; exit 1; }
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' || { echo "python3 >= 3.10 is required."; exit 1; }
if python3 -c 'import yaml' 2>/dev/null; then echo "ok       PyYAML"
else
  echo "MISSING  PyYAML (needed to stage topics)"
  if [ "$DRY" = 1 ]; then echo "+ python3 -m pip install --user pyyaml   (or: sudo apt install python3-yaml)"
  elif python3 -m pip install --user --quiet pyyaml 2>/dev/null; then echo "installed PyYAML for this user"
  else echo "Could not pip install it. Run: sudo apt install python3-yaml"; exit 1; fi
fi

say "2/4 OpenCode (user-level)"
if [ "$SKIP_OC" = 1 ]; then echo "skipped"; else "$here/install-opencode.sh" "${oc_args[@]}"; fi

say "3/4 scanners + offline caches (root)"
if [ "$SKIP_TOOLS" = 1 ]; then echo "skipped (agents will report scans as SKIPPED)"
else
  tool_args=(); [ "$DRY" = 1 ] && tool_args+=(--dry-run)
  tools="$repo/agents/tools/install-vm-tools.sh"
  if [ "$(id -u)" = 0 ] || [ "$DRY" = 1 ]; then "$tools" "${tool_args[@]}"
  elif command -v sudo >/dev/null 2>&1; then echo "+ sudo $tools"; sudo "$tools" "${tool_args[@]}"
  else echo "Need root for $tools (writes /usr/local/bin and /opt/lab-tools). Re-run as root or with --skip-tools."; exit 1; fi
fi

say "4/4 check"
if [ "$DRY" = 1 ]; then echo "dry run: skipping check"; else "$here/check.sh" || true; fi
