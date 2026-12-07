#!/usr/bin/env python3
"""Lab agent pack helper (facilitator use only; attendees never run this).

  python3 tools/pack.py build-v1                 regenerate compat/opencode-v1/agents/ from .opencode/agents/
  python3 tools/pack.py apply <topic-dir> [--dry-run] [--backup-dir DIR]
                                                 copy the pack into a topic package (see README.md).
                                                 Backups go OUTSIDE the topic package (default: a 'backups' folder
                                                 beside the 'topic-packages' folder) so they never ship to attendees.

Needs Python 3.8+ and PyYAML (python3 -m pip install pyyaml, or apt install python3-yaml).
"""
import datetime, os, re, shutil, sys

try:
    import yaml
except ImportError:
    sys.exit("PyYAML is required: python3 -m pip install pyyaml (or apt install python3-yaml)")

PACK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AGENTS = ["spec-writer", "data-forger", "builder", "tester", "red-teamer", "queue-runner"]
SKILL_MARKER = "  # TOPIC-SKILLS"
NOTES_MARKER = "<!-- TOPIC-NOTES -->"
AGENTS_BEGIN = "<!-- LAB-AGENT-PACK:BEGIN"
AGENTS_END = "<!-- LAB-AGENT-PACK:END -->"
V1_ACTION = {"shell": "bash", "subagent": "task"}   # all other action names are the same in V1


def split_md(text):
    m = re.match(r"^---\n(.*?)\n---\n(.*)$", text, re.S)
    if not m:
        raise ValueError("no YAML frontmatter")
    return m.group(1), m.group(2)


def to_v1(v2_text, source_name):
    """Convert one V2 agent file (permissions list, last match wins) to the V1 format (permission map)."""
    fm_text, body = split_md(v2_text)
    fm = yaml.safe_load(fm_text)
    perm = {}
    for rule in fm.pop("permissions", []):
        action = V1_ACTION.get(rule["action"], rule["action"])
        perm.setdefault(action, {})
        perm[action].pop(rule["resource"], None)   # keep V2 order semantics: a later rule moves to the end
        perm[action][rule["resource"]] = rule["effect"]
    out = {}
    for k in ("description", "mode", "model", "color", "steps", "temperature"):
        if k in fm:
            out[k] = fm[k]
    for action, rules in perm.items():
        perm[action] = rules["*"] if list(rules) == ["*"] else rules
    out["permission"] = perm
    dumped = yaml.safe_dump(out, sort_keys=False, allow_unicode=True, width=1000)
    # keep the topic-skill marker inside the V1 skill map so apply can insert topic skills there too
    if "skill" in perm and isinstance(perm["skill"], dict):
        lines = dumped.splitlines()
        idx = lines.index("  skill:")
        j = idx + 1
        while j < len(lines) and lines[j].startswith("    "):
            j += 1
        lines.insert(j, "    # TOPIC-SKILLS")
        dumped = "\n".join(lines) + "\n"
    header = "# OpenCode V1 format (permission map; bash/task keys). Generated from .opencode/agents/%s by tools/pack.py\n" % source_name
    return "---\n" + header + dumped + "---\n" + body


def check_v2(text, name):
    fm_text, body = split_md(text)
    fm = yaml.safe_load(fm_text)
    assert fm.get("description"), name + ": description missing"
    for r in fm.get("permissions", []):
        assert set(r) == {"action", "resource", "effect"}, (name, r)
        assert r["effect"] in ("allow", "ask", "deny"), (name, r)
    return fm


def build_v1(src_dir, dst_dir):
    os.makedirs(dst_dir, exist_ok=True)
    for a in AGENTS:
        text = open(os.path.join(src_dir, a + ".md"), encoding="utf-8").read()
        check_v2(text, a)
        with open(os.path.join(dst_dir, a + ".md"), "w", encoding="utf-8") as f:
            f.write(to_v1(text, a + ".md"))
    print("V1 compat agents written to", dst_dir)


def read_map(path):
    cfg = {}
    for line in open(path, encoding="utf-8"):
        line = line.split("#", 1)[0].strip()
        if not line:
            continue
        key, _, val = line.partition(":")
        cfg[key.strip()] = val.split()
    return cfg


def insert_skills_v2(text, skills):
    rules = "".join('  - { action: skill, resource: "%s", effect: allow }\n' % s for s in skills)
    assert SKILL_MARKER + "\n" in text, "TOPIC-SKILLS marker missing"
    return text.replace(SKILL_MARKER + "\n", SKILL_MARKER + "\n" + rules, 1)


def insert_notes(text, notes):
    assert NOTES_MARKER in text, "TOPIC-NOTES marker missing"
    block = "## Topic notes\n" + notes.strip() + "\n" if notes.strip() else ""
    return text.replace(NOTES_MARKER, NOTES_MARKER + "\n" + block, 1)


def apply(topic, dry, backup_dir=None):
    topic = os.path.abspath(topic)
    cfg_dir = os.path.join(topic, "pack-config")
    cfg = read_map(os.path.join(cfg_dir, "topic-skills.map"))
    topic_skills_dir = os.path.join(topic, ".opencode", "skills")
    problems = []
    for a in AGENTS:
        for s in cfg.get(a, []):
            if not os.path.isfile(os.path.join(topic_skills_dir, s, "SKILL.md")):
                problems.append("%s: topic skill '%s' not found in .opencode/skills/" % (a, s))
    if problems:
        sys.exit("\n".join(problems))
    stamp = datetime.date.today().isoformat()
    if backup_dir:
        backup = os.path.abspath(backup_dir)
    else:
        root = os.path.dirname(os.path.dirname(topic))   # folder that holds topic-packages/
        backup = os.path.join(root, "backups", os.path.basename(topic) + "-pre-lab-agent-pack-" + stamp)
    plan = []
    for rel in [".opencode/agents", "compat/opencode-v1/agents", "AGENTS.md", "vendor"]:
        if os.path.exists(os.path.join(topic, rel)):
            plan.append(("backup", rel))
    print("Topic:", topic)
    print("Backup folder:", backup, "(existing backups are never overwritten)")
    for _, rel in plan:
        print("  back up", rel)
    print("  copy pack skills:", ", ".join(sorted(d for d in os.listdir(os.path.join(PACK, ".opencode", "skills")))))
    print("  copy vendor/ (read-only reference material with licences):", ", ".join(sorted(d for d in os.listdir(os.path.join(PACK, "vendor")) if os.path.isdir(os.path.join(PACK, "vendor", d)))))
    print("  write 6 agents (V2) + 6 V1 compat agents; update the LAB-AGENT-PACK block in AGENTS.md")
    if dry:
        print("Dry run: nothing written.")
        return
    if os.path.exists(backup):
        n = 2
        while os.path.exists("%s-%d" % (backup, n)):
            n += 1
        backup = "%s-%d" % (backup, n)
    for _, rel in plan:
        src, dst = os.path.join(topic, rel), os.path.join(backup, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        (shutil.copytree if os.path.isdir(src) else shutil.copy2)(src, dst)
    # skills: pack skills are lab-* and never replace topic skills
    for d in os.listdir(os.path.join(PACK, ".opencode", "skills")):
        dst = os.path.join(topic_skills_dir, d)
        if os.path.exists(dst):
            shutil.rmtree(dst)
        shutil.copytree(os.path.join(PACK, ".opencode", "skills", d), dst)
    # vendor: pack-owned reference copies; same replace-by-folder rule as the pack skills
    for d in os.listdir(os.path.join(PACK, "vendor")):
        src = os.path.join(PACK, "vendor", d)
        dst = os.path.join(topic, "vendor", d)
        os.makedirs(os.path.join(topic, "vendor"), exist_ok=True)
        if os.path.isdir(src):
            if os.path.exists(dst):
                shutil.rmtree(dst)
            shutil.copytree(src, dst)
        else:
            shutil.copy2(src, dst)
    v2_dir = os.path.join(topic, ".opencode", "agents")
    v1_dir = os.path.join(topic, "compat", "opencode-v1", "agents")
    os.makedirs(v2_dir, exist_ok=True)
    os.makedirs(v1_dir, exist_ok=True)
    for a in AGENTS:
        text = open(os.path.join(PACK, ".opencode", "agents", a + ".md"), encoding="utf-8").read()
        text = insert_skills_v2(text, cfg.get(a, []))
        notes_path = os.path.join(cfg_dir, "notes", a + ".md")
        notes = open(notes_path, encoding="utf-8").read() if os.path.isfile(notes_path) else ""
        text = insert_notes(text, notes)
        check_v2(text, a)
        open(os.path.join(v2_dir, a + ".md"), "w", encoding="utf-8").write(text)
        open(os.path.join(v1_dir, a + ".md"), "w", encoding="utf-8").write(to_v1(text, a + ".md"))
    # AGENTS.md block: placed before the Decisions log so that log stays last
    snippet = open(os.path.join(PACK, "AGENTS.snippet.md"), encoding="utf-8").read().strip() + "\n"
    agents_md = os.path.join(topic, "AGENTS.md")
    cur = open(agents_md, encoding="utf-8").read() if os.path.exists(agents_md) else ""
    if AGENTS_BEGIN in cur:
        cur = re.sub(re.escape(AGENTS_BEGIN) + r".*?" + re.escape(AGENTS_END) + r"\n?", snippet, cur, flags=re.S)
    elif "\n## Decisions log" in cur:
        cur = cur.replace("\n## Decisions log", "\n" + snippet + "\n## Decisions log", 1)
    else:
        cur = cur.rstrip("\n") + "\n\n" + snippet
    open(agents_md, "w", encoding="utf-8").write(cur)
    with open(os.path.join(cfg_dir, "APPLIED.txt"), "a", encoding="utf-8") as f:
        f.write("%s applied lab-agent-pack %s; backup: %s\n" % (stamp, open(os.path.join(PACK, "VERSION")).read().strip(), os.path.basename(backup)))
    print("Applied. Backup in", backup)


if __name__ == "__main__":
    if len(sys.argv) >= 2 and sys.argv[1] == "build-v1":
        build_v1(os.path.join(PACK, ".opencode", "agents"), os.path.join(PACK, "compat", "opencode-v1", "agents"))
    elif len(sys.argv) >= 3 and sys.argv[1] == "apply":
        extra = sys.argv[3:]
        bdir = extra[extra.index("--backup-dir") + 1] if "--backup-dir" in extra else None
        apply(sys.argv[2], "--dry-run" in extra, bdir)
    else:
        sys.exit(__doc__)
