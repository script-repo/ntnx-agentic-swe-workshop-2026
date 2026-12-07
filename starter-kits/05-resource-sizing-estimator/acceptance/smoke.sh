#!/usr/bin/env bash
# Smoke test: is the service up and does its main resource answer?
# Usage: BASE_URL=http://localhost:8080 ./acceptance/smoke.sh
set -u
: "${BASE_URL:?Set BASE_URL, e.g. BASE_URL=http://localhost:8080}"
BASE_URL="${BASE_URL%/}"
fail=0
check() {  # check <name> <expected_status> <actual_status>
  if [ "$2" = "$3" ]; then echo "PASS  $1 ($3)"; else echo "FAIL  $1 (expected $2, got $3)"; fail=1; fi
}
code=$(curl -s -o /dev/null -w '%{http_code}' "$BASE_URL/health")
check "GET /health" 200 "$code"
code=$(curl -s -o /dev/null -w '%{http_code}' -X POST -H 'Content-Type: application/json' \
  -d '{"name":"Smoke","vms":2,"vcpu_per_vm":2,"ram_gb_per_vm":4,"storage_gb_per_vm":50}' "$BASE_URL/estimates")
check "POST /estimates" 201 "$code"
code=$(curl -s -o /dev/null -w '%{http_code}' "$BASE_URL/estimates")
check "GET /estimates" 200 "$code"
if [ "$fail" -eq 0 ]; then echo "SMOKE OK"; else echo "SMOKE FAILED"; fi
exit "$fail"
