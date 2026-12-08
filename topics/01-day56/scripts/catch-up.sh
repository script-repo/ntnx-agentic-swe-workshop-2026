#!/usr/bin/env bash
# Catch up to a facilitator checkpoint without breaking the pipeline.
# Usage: scripts/catch-up.sh cp1-spec|cp2-mvp|cp3-dev|cp4-promoted|cp5-hardened|cp6-queue
# Copies the checkpoint's files onto main EXCEPT deploy/ (so live image tags are untouched), commits, pushes.
set -euo pipefail
cd "$(dirname "$0")/.."
cp="${1:?checkpoint name, e.g. cp2-mvp}"
if [ "$cp" = cp1-spec ]; then
  for f in problem.md spec.md; do
    if [ -e "$f" ]; then
      echo "$f already exists; review checkpoints/cp1-spec/$f manually. No files changed." >&2
      exit 1
    fi
  done
  cp checkpoints/cp1-spec/problem.md checkpoints/cp1-spec/spec.md .
  echo "Checkpoint draft copied. Spec Owner reviews both files and signs off; Pipeline Owner then commits and pushes as in Lab 1."
  exit 0
fi
git switch -q main
git pull -q --rebase origin main
git fetch -q origin "$cp"
git stash push -q -u -m "before-catch-up-$cp" || true
git checkout "origin/$cp" -- . ':(exclude)deploy'
git add -A
git commit -q -m "catch-up: copy $cp (deploy/ unchanged)" || { echo "Already at $cp"; exit 0; }
git push -q origin main
echo "Now at $cp content. Your previous uncommitted work (if any) is in: git stash list"
