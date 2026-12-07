#!/usr/bin/env bash
# Lab 6 / Unattended Hour: work queued tickets with the queue-runner agent, inside stop rules.
# Each finished ticket becomes a PR to main (-> Dev after a human merges). Never touches QA/Prod.
# Usage: scripts/run-queue.sh [max_tickets]
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
MAX_TICKETS="${1:-3}"            # stop rule 1
TIMEOUT_PER_TICKET="${TIMEOUT_PER_TICKET:-900}"   # 15 min
FORBIDDEN='^(deploy/|\.github/|\.opencode/|compat/|scripts/|opencode\.jsonc?|AGENTS\.md)'
RUNS=queue/runs; mkdir -p "$RUNS"   # untracked (see .gitignore); Pipeline Owner commits it after the run
LOG="$RUNS/queue-log.md"
done_count=0; blocked_in_a_row=0
ts() { date '+%Y-%m-%d %H:%M %Z'; }
log() { echo "- $(ts) $*" | tee -a "$LOG"; }
set_status() { sed -i -E "0,/^status:/s/^status:.*/status: $2/" "$1"; }

git switch -q main && git pull -q --rebase origin main
log "queue start (max ${MAX_TICKETS} tickets, ${TIMEOUT_PER_TICKET}s each)"

for t in $(grep -l '^status: queued' queue/T*.md 2>/dev/null | sort); do
  [ "$done_count" -ge "$MAX_TICKETS" ] && { log "STOP: ticket budget reached"; break; }
  [ "$blocked_in_a_row" -ge 2 ] && { log "STOP: two blocked tickets in a row"; break; }
  id="$(basename "$t" .md)"; branch="queue/${id}"
  log "${id}: start"
  git switch -q -c "$branch" main
  set_status "$t" running
  timeout "$TIMEOUT_PER_TICKET" opencode run --agent queue-runner --title "queue ${id}" \
    "Work the ticket in ${t}. Follow the queue-protocol skill. Stop when done or blocked." \
    > "$RUNS/${id}.run.log" 2>&1
  rc=$?
  [ $rc -eq 124 ] && echo "BLOCKED: timeout after ${TIMEOUT_PER_TICKET}s" >> "$t"

  bad="$(git status --porcelain | awk '{print $2}' | grep -E "$FORBIDDEN" || true)"
  if [ -n "$bad" ]; then
    log "${id}: BLOCKED - touched forbidden paths: ${bad//$'\n'/ }"
    git checkout -q -- . && git clean -qfd -- app tests evals data
    set_status "$t" blocked; blocked_in_a_row=$((blocked_in_a_row+1))
    git add "$t" && git commit -q -m "${id}: blocked (forbidden paths)"; git switch -q main; continue
  fi
  if ! MOCK_LLM=1 python -m pytest -q > "$RUNS/${id}.test.log" 2>&1 || grep -q '^Status: \(BLOCKED\|PARTIAL\)\|^\(BLOCKED\|PARTIAL\)' "$t"; then
    log "${id}: BLOCKED - tests failing or agent reported BLOCKED/PARTIAL (see $RUNS/${id}.test.log)"
    set_status "$t" blocked; blocked_in_a_row=$((blocked_in_a_row+1))
    git add -A && git commit -q -m "${id}: blocked"; git push -q -u origin "$branch"
    git switch -q main; continue
  fi
  # Secret gate (lab agent pack): only if the facilitator pre-installed gitleaks. Never prints secret values.
  if command -v gitleaks >/dev/null 2>&1; then
    git add -A
    if ! gitleaks git --staged --no-banner --redact . > "$RUNS/${id}.secrets.log" 2>&1; then
      log "${id}: BLOCKED - possible secret in the change (see $RUNS/${id}.secrets.log, values redacted)"
      cp "$t" "$RUNS/${id}.ticket.md"   # keep the agent's Result section
      git reset -q && git checkout -q -- . && git clean -qfd -- app tests evals data
      cp "$RUNS/${id}.ticket.md" "$t"
      set_status "$t" blocked; blocked_in_a_row=$((blocked_in_a_row+1))
      git add "$t" && git commit -q -m "${id}: blocked (possible secret)"; git switch -q main; continue
    fi
  fi
  set_status "$t" in-review
  git add -A && git commit -q -m "${id}: $(grep -m1 '^# ' "$t" | sed 's/^# //')"
  git push -q -u origin "$branch"
  url="$(gh pr create --base main --head "$branch" --title "${id}: $(grep -m1 '^# ' "$t" | sed 's/^# //')" \
        --body "Opened by scripts/run-queue.sh (queue-runner agent). Tests passed in mock mode. Human review required before merge. Merge -> Dev only.")"
  log "${id}: PR ${url}"
  done_count=$((done_count+1)); blocked_in_a_row=0
  git switch -q main
done
log "queue end: ${done_count} PR(s) opened"
echo "Run log: $LOG  (copy it to docs/ and commit it for the showcase)"
