#!/usr/bin/env bash
# Workshop topic picker: a FACILITATOR / ADVANCED tool (attendees use the browser and never run this).
# vm-seed/seed-vm.sh calls it non-interactively to pre-stage the team workspaces; run it by hand to stage another topic.
#   1. shows the topics (READY or WIP), 2. asks which team you are, 3. stages the chosen topic + the lab agent pack
#   into ~/workshop/<team>-<topic>  (a fresh git repo, personalized for your team).
# It never overwrites an existing folder, and re-running for the same team + topic changes nothing.
#
# Options (all optional; anything missing is asked interactively):
#   --topic N|slug    e.g. 1, 01, day56, archive        --team grp01..grp04
#   --org ORG         GitHub org/user for your team repo  --model NAME   unified endpoint name (the key is bound to it)
#   --dest-root DIR   where to stage (default ~/workshop)  --metallb-pool NAME   --flux-namespace NAME   --seed-tag TAG
#   --format auto|v1|v2   OpenCode config format (auto = follow `opencode --version`; default auto)
#   --yes             answer yes to the WIP confirmation (non-interactive use)
#   --dry-run         stage into a temp folder, show what would be created, then delete it
#   --list            print the topic list and exit
# Env/.env defaults: TEAM, GITHUB_ORG, NAI_MODEL (see .env.example).
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
for f in "$repo/.env" "$HOME/.workshop.env"; do
  # shellcheck source=/dev/null
  if [ -f "$f" ]; then set -a; . "$f"; set +a; fi
done

TOPIC=""; TEAM_SEL="${TEAM:-}"; ORG="${GITHUB_ORG:-}"; MODEL="${NAI_MODEL:-}"
DEST_ROOT="${WORKSHOP_DIR:-$HOME/workshop}"; POOL="default"; FLUX_NS="flux-system"; SEED="__SEED_TAG__"; FORMAT=auto
YES=0; DRY=0; LIST=0
while [ $# -gt 0 ]; do
  case "$1" in
    --topic) TOPIC="${2:?}"; shift 2 ;;
    --team) TEAM_SEL="${2:?}"; shift 2 ;;
    --org) ORG="${2:?}"; shift 2 ;;
    --model) MODEL="${2:?}"; shift 2 ;;
    --dest-root) DEST_ROOT="${2:?}"; shift 2 ;;
    --metallb-pool) POOL="${2:?}"; shift 2 ;;
    --flux-namespace) FLUX_NS="${2:?}"; shift 2 ;;
    --seed-tag) SEED="${2:?}"; shift 2 ;;
    --format) FORMAT="${2:?}"; shift 2 ;;
    --yes) YES=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --list) LIST=1; shift ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
[[ "$POOL" =~ ^[a-z0-9]([a-z0-9.-]*[a-z0-9])?$ && "$FLUX_NS" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || { echo "Invalid MetalLB pool or Flux namespace" >&2; exit 2; }
case "$FORMAT" in auto|v1|v2) ;; *) echo "--format must be auto, v1 or v2" >&2; exit 2 ;; esac
INTERACTIVE=0; [ -t 0 ] && [ -t 1 ] && INTERACTIVE=1

# ---- discover topics: topics/NN-name/TOPIC.txt (title=, status=ready|scaffold, slug=) ------------------------
tk() { sed -n "s/^$2=//p" "$1/TOPIC.txt" | head -1; }
dirs=(); titles=(); statuses=(); slugs=()
for d in "$repo"/topics/*/; do
  d="${d%/}"; [ -f "$d/TOPIC.txt" ] || continue
  dirs+=("$d"); titles+=("$(tk "$d" title)"); statuses+=("$(tk "$d" status)"); slugs+=("$(tk "$d" slug)")
done
[ "${#dirs[@]}" -gt 0 ] || { echo "No topics found under $repo/topics" >&2; exit 1; }
label() { if [ "${statuses[$1]}" = ready ]; then echo "READY"; else echo "WIP (scaffold)"; fi; }
print_list() { local i; for i in "${!dirs[@]}"; do printf '  %s  %-62s [%s]\n' "$(basename "${dirs[$i]}" | cut -c1-2)" "${titles[$i]}" "$(label "$i")"; done; }
if [ "$LIST" = 1 ]; then print_list; exit 0; fi

ask() {   # ask "prompt" default -> echoes answer
  local ans; read -r -p "$1${2:+ [$2]}: " ans </dev/tty; echo "${ans:-$2}"
}
menu_tool=""; command -v whiptail >/dev/null 2>&1 && menu_tool=whiptail
[ -z "$menu_tool" ] && command -v dialog >/dev/null 2>&1 && menu_tool=dialog

# ---- choose topic ------------------------------------------------------------------------------------------------
idx=-1
if [ -n "$TOPIC" ]; then
  for i in "${!dirs[@]}"; do
    b="$(basename "${dirs[$i]}")"
    if [ "$TOPIC" = "$b" ] || [ "$TOPIC" = "${slugs[$i]}" ] || [ "$TOPIC" = "${b%%-*}" ] || [ "$TOPIC" = "$((10#${b%%-*}))" ]; then idx=$i; fi
  done
  [ "$idx" -ge 0 ] || { echo "Unknown topic '$TOPIC'. Topics:" >&2; print_list >&2; exit 2; }
else
  [ "$INTERACTIVE" = 1 ] || { echo "No --topic given and no terminal. Topics:" >&2; print_list >&2; exit 2; }
  if [ -n "$menu_tool" ]; then
    items=(); for i in "${!dirs[@]}"; do items+=("$i" "${titles[$i]}  [$(label "$i")]"); done
    pick="$($menu_tool --title "Agentic SE Workshop" --menu "Pick your topic (WIP = scaffold only, not built yet)" 20 90 10 "${items[@]}" 3>&1 1>&2 2>&3)" || { echo "Cancelled."; exit 1; }
    idx="$pick"
  else
    echo "Pick your topic:"; PS3="Number: "
    opts=(); for i in "${!dirs[@]}"; do opts+=("${titles[$i]}  [$(label "$i")]"); done
    select _o in "${opts[@]}"; do [ -n "${_o:-}" ] && { idx=$((REPLY-1)); break; }; echo "Not a valid choice."; done
  fi
fi
topic_dir="${dirs[$idx]}"; topic_name="$(basename "$topic_dir")"; slug="${slugs[$idx]}"
echo "Topic: ${titles[$idx]}  [$(label "$idx")]"

if [ "${statuses[$idx]}" != ready ]; then
  echo
  echo "!! This topic is a SCAFFOLD / WIP: it has the folder structure and agents but no app, data, deploy files or lab steps yet."
  if [ "$YES" = 0 ]; then
    [ "$INTERACTIVE" = 1 ] || { echo "Refusing to stage a WIP topic non-interactively without --yes." >&2; exit 3; }
    answer="$(ask 'Stage it anyway? (y/N)' N)"
    case "$answer" in y|Y|yes|YES) ;; *) echo "Not staged."; exit 0 ;; esac
  fi
fi

# ---- team / org / model --------------------------------------------------------------------------------------------
if [ -z "$TEAM_SEL" ]; then
  [ "$INTERACTIVE" = 1 ] || { echo "Need --team (grp01..grp04)." >&2; exit 2; }
  TEAM_SEL="$(ask 'Your team (grp01..grp04)' grp01)"
fi
[[ "$TEAM_SEL" =~ ^grp[0-9]{2}$ ]] || { echo "Team must look like grp01 (got '$TEAM_SEL')." >&2; exit 2; }
if [ -z "$ORG" ]; then
  if [ "$INTERACTIVE" = 1 ]; then ORG="$(ask 'GitHub org/user that will own your team repo' '')"; fi
  if [ -z "$ORG" ] && [ "$DRY" = 1 ]; then ORG="example-org"; fi
  [ -n "$ORG" ] || { echo "Need --org (GitHub org/user for your team repo)." >&2; exit 2; }
fi
if [ -z "$MODEL" ]; then
  if [ "$INTERACTIVE" = 1 ]; then MODEL="$(ask 'Model name on the private endpoint (ask your facilitator)' '')"; fi
  if [ -z "$MODEL" ] && [ "$DRY" = 1 ]; then MODEL="example-model"; fi
  [ -n "$MODEL" ] || { echo "Need --model (the unified endpoint name the API key is bound to)." >&2; exit 2; }
fi
[[ "$ORG" =~ ^[A-Za-z0-9][A-Za-z0-9-]*$ ]] || { echo "Invalid GitHub owner" >&2; exit 2; }
ORG_LC="$(printf '%s' "$ORG" | tr '[:upper:]' '[:lower:]')"

# ---- destination: never overwrite --------------------------------------------------------------------------------------
dest="$DEST_ROOT/$TEAM_SEL-$slug"
marker=".workshop-staged"
if [ -e "$dest" ]; then
  if [ -f "$dest/$marker" ] && grep -q "^topic=$topic_name\$" "$dest/$marker"; then
    echo "Already staged: $dest (nothing changed). Your work there is untouched."
    echo "To start over, move or rename that folder yourself and run ./start.sh again."
    exit 0
  fi
  echo "$dest already exists and is not a staged copy of this topic. Not touching it."
  [ "$INTERACTIVE" = 1 ] || exit 3
  n=2; while [ -e "$DEST_ROOT/$TEAM_SEL-$slug-$n" ]; do n=$((n+1)); done
  answer="$(ask "Stage into $DEST_ROOT/$TEAM_SEL-$slug-$n instead? (y/N)" N)"
  case "$answer" in y|Y|yes|YES) ;; *) echo "Not staged."; exit 0 ;; esac
  dest="$DEST_ROOT/$TEAM_SEL-$slug-$n"
fi

# ---- OpenCode format ----------------------------------------------------------------------------------------------------
oc_major=""
if command -v opencode >/dev/null 2>&1; then oc_major="$(opencode --version 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)"; fi
use_v1=0
case "$FORMAT" in v1) use_v1=1 ;; v2) use_v1=0 ;; auto) [ "$oc_major" = 1 ] && use_v1=1 ;; esac
if [ "$FORMAT" = auto ] && [ -z "$oc_major" ]; then echo "Note: opencode not found, keeping the default (V2) config format. Run vm-seed/install-opencode.sh, then re-stage or run scripts/use-opencode-v1.sh in your folder if you installed 1.x."; fi

# ---- stage in a temp folder beside the destination, then move into place ------------------------------------------------------
if [ "$DRY" = 1 ]; then tmp="$(mktemp -d)"; else mkdir -p "$DEST_ROOT"; tmp="$(mktemp -d "$DEST_ROOT/.staging-XXXXXX")"; fi
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT
work="$tmp/$TEAM_SEL-$slug"
echo "Staging (this takes a few seconds)..."
cp -a "$topic_dir" "$work"
rm -f "$work/TOPIC.txt"

pack_ver="$(tr -d '[:space:]' < "$repo/agents/VERSION")"
last_applied=""; [ -f "$work/pack-config/APPLIED.txt" ] && last_applied="$(tail -1 "$work/pack-config/APPLIED.txt")"
if [[ "$last_applied" == *"lab-agent-pack $pack_ver;"* ]]; then
  echo "Agent pack $pack_ver already applied in this topic."
else
  echo "Applying lab agent pack $pack_ver (6 agents + skills + vendor reference)..."
  "$repo/agents/tools/apply-pack.sh" "$work" --backup-dir "$tmp/pack-backup" >"$tmp/apply.log" 2>&1 || { cat "$tmp/apply.log" >&2; echo "apply-pack.sh failed (is PyYAML installed? ask a facilitator to run vm-seed/seed-vm.sh)." >&2; exit 1; }
fi
if [ -x "$work/scripts/stage-personalize.sh" ]; then
  "$work/scripts/stage-personalize.sh" "$TEAM_SEL" "$ORG" "$MODEL" "$POOL" "$SEED" >"$tmp/personalize.log" 2>&1 || { cat "$tmp/personalize.log" >&2; exit 1; }
  head -1 "$tmp/personalize.log"
  if grep -q '__SEED_TAG__' -r "$work/deploy" 2>/dev/null; then echo "Note: the image seed tag is still __SEED_TAG__ (your facilitator provides it; re-run with --seed-tag TAG if you were given one)."; fi
fi
# All workshop Flux references must agree with NKP's actual controller namespace.
if [ "$FLUX_NS" != flux-system ] && [ -d "$work/deploy" ]; then
  find "$work/deploy" -type f \( -name '*.yaml' -o -name '*.yml' \) -exec sed -i "s/flux-system/$FLUX_NS/g" {} +
fi
if [ "$use_v1" = 1 ] && [ -x "$work/scripts/use-opencode-v1.sh" ]; then
  echo "OpenCode ${oc_major:-1}.x detected: switching the staged folder to the V1 config format."
  "$work/scripts/use-opencode-v1.sh" >/dev/null
fi
# Claude Code reads .claude/agents and .claude/skills, not .opencode/. Mirror the pack so both harnesses start with the same agents and skills.
if [ -f "$repo/agents/tools/link-claude-harness.sh" ]; then
  if [ "$DRY" = 1 ]; then echo "Would mirror .opencode agents and skills into .claude/ for Claude Code."
  else bash "$repo/agents/tools/link-claude-harness.sh" "$work"; fi
fi
{
  echo "topic=$topic_name"; echo "team=$TEAM_SEL"; echo "pack=$pack_ver"; echo "format=$([ "$use_v1" = 1 ] && echo v1 || echo v2)"
  echo "staged=$(date '+%Y-%m-%d %H:%M %Z')"
  echo "workshop_repo_commit=$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)"
} > "$work/$marker"
printf '%s\n' "$marker" >> "$work/.gitignore"

if [ "$DRY" = 1 ]; then
  echo
  echo "DRY RUN: would create $dest with $(find "$work" -type f | wc -l) files:"
  ( cd "$work" && find . -mindepth 1 -maxdepth 1 -printf '  %f\n' | sort )
  echo "Nothing was written to $DEST_ROOT (temp folder removed)."
  exit 0
fi

if [ "$slug" = day56 ]; then
  python3 "$work/scripts/check-build.py" --local
fi

( cd "$work"
  git init -q -b main
  git config user.name "${GIT_AUTHOR_NAME:-workshop}"
  git config user.email "${GIT_AUTHOR_EMAIL:-workshop@localhost}"
  git add -A
  git commit -q -m "stage $topic_name for $TEAM_SEL (pack $pack_ver)"
  git remote add origin "https://github.com/$ORG_LC/agentic-workshop-$TEAM_SEL.git" )
mv "$work" "$dest"
echo
echo "Staged: $dest"
echo "Git: origin -> https://github.com/$ORG_LC/agentic-workshop-$TEAM_SEL.git (not pushed). Publish only the selected scenario; never force-push."
echo
echo "Next:"
echo "  cd $dest"
echo "  export NAI_BASE_URL=... NAI_API_KEY=...      # from your facilitator; never commit them"
echo "  opencode                                       # then follow the lab guide in the workshop repo (labs/ folder)"
[ "${statuses[$idx]}" = ready ] || echo "  (WIP topic: ask your facilitator what is available.)"
