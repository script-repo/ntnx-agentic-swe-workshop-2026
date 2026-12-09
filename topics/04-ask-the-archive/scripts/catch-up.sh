#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ "${2:-}" = APPLY ] || { echo 'Review, then append APPLY'; exit 2; }
[ -z "$(git status --porcelain)" ] || { echo 'Working tree is not clean'; exit 3; }
case "${1:-}" in
cp1-spec) [ ! -e problem.md ] && [ ! -e spec.md ]; cp checkpoints/cp1-spec/{problem,spec}.md . ;;
cp2-mvp)
python - <<'PY'
import ast
from pathlib import Path
old=Path('app/main.py')
line=next(x for x in old.read_text().splitlines() if x.startswith('GREETING = '))
value=ast.literal_eval(ast.parse(line).body[0].value)
src=Path('checkpoints/cp2-mvp/app/main.py').read_text()
old.write_text(src.replace('GREETING = "Ask the Archive"','GREETING = '+repr(value),1))
PY
rm tests/test_starter.py
cp checkpoints/cp2-mvp/tests/test_archive.py tests/
;;
*) exit 2 ;;
esac
echo 'Copied locally; verify and commit yourself. No remote changes.'
