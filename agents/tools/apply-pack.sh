#!/usr/bin/env bash
# Facilitator only: copy the lab agent pack into one topic package.
# Usage: tools/apply-pack.sh <topic-package-dir> [--dry-run]
# Needs: python3 with PyYAML. Backs up the topic's agents and AGENTS.md first (to a backups/ folder outside the topic package); never deletes topic skills.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
[ $# -ge 1 ] || { echo "Usage: $0 <topic-package-dir> [--dry-run]"; exit 2; }
[ -f "$1/pack-config/topic-skills.map" ] || { echo "Missing $1/pack-config/topic-skills.map (see README.md)"; exit 2; }
exec python3 "$here/pack.py" apply "$@"
