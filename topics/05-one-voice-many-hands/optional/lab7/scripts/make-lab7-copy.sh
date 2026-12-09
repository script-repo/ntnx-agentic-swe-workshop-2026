#!/usr/bin/env bash
# Local additive lab only. No Git actions or credential files are copied.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
src="${1:?Path to already staged Python rehearsal workspace with app, data and requirements.txt}"
dest="${2:?Unused destination directory}"
[ -f "$src/app/main.py" ] && [ -f "$src/requirements.txt" ] && [ -d "$src/data" ] || { printf '%s\n' 'Expected a staged reusable Python workspace'; exit 2; }
mkdir "$dest" # refuses existing destination
cp -r "$src/app" "$src/data" "$src/requirements.txt" "$root/lab7" "$root/Dockerfile.lab7" "$dest/"
printf 'Copied to %s only. Verify the baseline; no code was pushed.\n' "$dest"
