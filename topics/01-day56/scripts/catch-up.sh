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
if [ "$cp" = cp2-mvp ]; then
  if [ -n "$(git status --porcelain)" ]; then
    echo "Save or commit your work first; no files changed." >&2
    exit 1
  fi
  echo "This replaces Lab 2 app and test files with the facilitator MVP. Existing team commits remain in Git."
  read -r -p "Type APPLY to continue: " answer
  [ "$answer" = APPLY ] || exit 1
  python3 - <<'CHECKPOINT'
import ast
from pathlib import Path
p=Path("app/main.py")
greeting=None
for node in ast.parse(p.read_text()).body:
    if isinstance(node,ast.Assign) and any(isinstance(t,ast.Name) and t.id=="GREETING" for t in node.targets):
        if isinstance(node.value,ast.Constant) and isinstance(node.value.value,str): greeting=node.value.value
Path(".git/checkpoint-greeting").write_text(repr(greeting))
CHECKPOINT
  cp -r checkpoints/cp2-mvp/app/. app/
  cp -r checkpoints/cp2-mvp/tests/. tests/
  cp checkpoints/cp2-mvp/requirements.txt .
  python3 - <<'CHECKPOINT'
import ast
from pathlib import Path
p=Path("app/main.py")
saved=Path(".git/checkpoint-greeting")
greeting=ast.literal_eval(saved.read_text()); saved.unlink()
if greeting is not None:
    s=p.read_text(); s=s.replace('GREETING = "Hello from Day 56"', "GREETING = "+repr(greeting),1); p.write_text(s)
CHECKPOINT
  echo "MVP copied locally. Review git diff, install requirements, run mock tests, then commit only approved files. No push performed."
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
