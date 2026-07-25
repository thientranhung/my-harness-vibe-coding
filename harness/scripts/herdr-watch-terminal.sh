#!/bin/bash
# herdr-watch-terminal.sh <pane_id> [debounce_s] [max_s] [start_max_s]
#
# Herdr 0.7.5 watcher for a newly submitted turn. Exit contract:
#   0 + TERMINAL:<done|blocked|idle>
#   1 + TIMEOUT
#   2 + NO_START
#
# Native `herdr agent wait` supports repeated --until values with OR semantics. The
# watcher still keeps the proven safety floors:
# - stale-task start guard: a previous idle/done cannot complete a new dispatch;
# - terminal flicker debounce: require the same settled state twice;
# - blocked is a wake-up state for Thomas, not a failure;
# - status is a bell, never proof that the artifact is correct.
set -u

PANE="${1:?usage: herdr-watch-terminal.sh <pane_id> [debounce_s] [max_s] [start_max_s]}"
DEBOUNCE="${2:-3}"
MAX="${3:-3600}"
START_MAX="${4:-120}"

status_from_json() {
  python3 -c "import json,sys; print(json.load(sys.stdin)['result']['agent']['agent_status'])" 2>/dev/null
}

read_status() {
  herdr agent get "$PANE" 2>/dev/null | status_from_json || echo unknown
}

# Start guard: require an observed working state for this turn. If a very fast task
# completes before Herdr exposes working, return NO_START rather than falsely blessing a
# stale terminal state; Thomas then reads the pane and judges the artifact.
if ! herdr agent wait "$PANE" --until working --timeout "$((START_MAX * 1000))" >/dev/null 2>&1; then
  echo "NO_START"
  exit 2
fi

started_at="$(date +%s)"
while :; do
  now="$(date +%s)"
  elapsed=$((now - started_at))
  remaining=$((MAX - elapsed))
  if [ "$remaining" -le 0 ]; then
    echo "TIMEOUT after ${MAX}s (last=$(read_status))"
    exit 1
  fi

  wait_json="$(
    herdr agent wait "$PANE" \
      --until done --until blocked --until idle \
      --timeout "$((remaining * 1000))" 2>/dev/null
  )" || {
    echo "TIMEOUT after ${MAX}s (last=$(read_status))"
    exit 1
  }
  first="$(printf '%s' "$wait_json" | status_from_json || echo unknown)"

  case "$first" in
    done|blocked|idle)
      sleep "$DEBOUNCE"
      second="$(read_status)"
      if [ "$second" = "$first" ]; then
        echo "TERMINAL:$first"
        exit 0
      fi
      ;;
    *) ;;
  esac
done
