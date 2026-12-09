#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ "${2:-}" = APPLY ] || { echo "Review the files, then append APPLY. Nothing changed."; exit 2; }
[ -z "$(git status --porcelain)" ] || { echo "Working tree is not clean."; exit 3; }
case "${1:-}" in
  cp1-spec)
    [ ! -e problem.md ] && [ ! -e spec.md ] || { echo "Both destination docs must be absent."; exit 4; }
    cp checkpoints/cp1-spec/{problem,spec}.md . ;;
  cp2-mvp)
    greeting="$(grep '^GREETING = ' app/main.py)"
    [ -n "$greeting" ] || { echo "Cannot recover current team heading."; exit 4; }
    python - "$greeting" <<'PY'
import ast,sys
from pathlib import Path
line = sys.argv[1]
value=ast.literal_eval(ast.parse(line).body[0].value)
p=Path("checkpoints/cp2-mvp/app/main.py").read_text()
Path("app/main.py").write_text(p.replace('GREETING = "Vegetation Triage"','GREETING = '+repr(value),1))
PY
    rm tests/test_starter.py
    cp checkpoints/cp2-mvp/tests/test_mvp.py tests/ ;;
  *) echo "Supported: cp1-spec or cp2-mvp"; exit 2 ;;
esac
echo "Copied locally; inspect git diff, run tests, then open a PR yourself."
