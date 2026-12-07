#!/usr/bin/env bash
# Facilitator only, before the event. Attendees never run this.
# Usage: tools/fetch-vendor.sh verify | refresh | clone-optional <dir>
#   verify          offline check of vendor/ against vendor/MANIFEST.sha256
#   refresh         fetch every pinned commit from GitHub and compare it with vendor/ (read-only)
#   clone-optional  shallow-clone the optional reference repos at their pinned commits into <dir>
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
[ $# -ge 1 ] || { sed -n '2,7p' "$0"; exit 2; }
exec python3 "$here/vendor.py" "$@"
