#!/usr/bin/env bash
set -euo pipefail
ALLOWED_GATES=(1-path-verify 2a-baseline 2b-route 3-grade 4-same-flow 5-symptom 6-skip-architect 7-kanban-sync codex-review uf-judge)
ALLOWED_RESULTS=(fire skip error reject)

usage() { echo "usage: $0 [--test] <gate-id> <card-id> <result> [extras-json]" >&2; exit 2; }

TEST_MODE=0
[[ "${1:-}" == "--test" ]] && { TEST_MODE=1; shift; }
[[ $# -ge 3 ]] || usage
GATE="$1"; CARD="$2"; RESULT="$3"
if [[ $# -ge 4 ]]; then EXTRAS="$4"; else EXTRAS='{}'; fi

# Validate gate-id
[[ " ${ALLOWED_GATES[*]} " == *" $GATE "* ]] || { echo "[error] unknown gate: $GATE" >&2; exit 3; }
[[ " ${ALLOWED_RESULTS[*]} " == *" $RESULT "* ]] || { echo "[error] unknown result: $RESULT" >&2; exit 3; }

TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [[ $TEST_MODE -eq 1 ]]; then
  LOG="/tmp/gates-trigger-test.jsonl"
else
  LOG="$SCRIPT_DIR/../shared/.gates-trigger.log"
fi
mkdir -p "$(dirname "$LOG")"

# JSONL: one line per event
printf '{"ts":"%s","gate":"%s","card":"%s","result":"%s","extras":%s}\n' \
  "$TS" "$GATE" "$CARD" "$RESULT" "$EXTRAS" >> "$LOG"
