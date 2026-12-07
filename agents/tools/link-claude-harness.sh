#!/usr/bin/env bash
# Mirror a staged workspace's OpenCode agents and skills into .claude/ so Claude Code
# loads the same pack. Skills are a relative symlink; agents are copies with the name
# and description frontmatter Claude Code requires (OpenCode permission rules stay in
# .opencode/agents and are not enforced by Claude Code).
#
# Usage: agents/tools/link-claude-harness.sh <workspace>
set -euo pipefail
work="${1:?workspace directory}"
[ -d "$work/.opencode/agents" ] || { echo "link-claude-harness: no $work/.opencode/agents; skipped"; exit 0; }
mkdir -p "$work/.claude/agents"
python3 - "$work/.opencode/agents" "$work/.claude/agents" <<'PY'
import json, pathlib, sys
src = pathlib.Path(sys.argv[1])
dst = pathlib.Path(sys.argv[2])
n = 0
for p in sorted(src.glob("*.md")):
    text = p.read_text()
    if not text.startswith("---"):
        print("link-claude-harness: skip %s (no frontmatter)" % p.name)
        continue
    parts = text.split("---", 2)
    if len(parts) < 3:
        print("link-claude-harness: skip %s (unclosed frontmatter)" % p.name)
        continue
    head, body = parts[1], parts[2]
    desc = ""
    for line in head.splitlines():
        if line.startswith("description:"):
            desc = line.split(":", 1)[1].strip()
            break
    out = "---\nname: %s\ndescription: %s\n---\n%s" % (p.stem, json.dumps(desc), body.lstrip("\n"))
    (dst / p.name).write_text(out)
    n += 1
    print("agent %s" % p.stem)
print("wrote %d Claude agent files" % n)
PY
if [ -d "$work/.opencode/skills" ]; then
  rm -rf "$work/.claude/skills"
  ln -sfn ../.opencode/skills "$work/.claude/skills"
  echo "skills -> .opencode/skills"
fi
