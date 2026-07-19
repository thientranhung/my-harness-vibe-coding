#!/bin/bash
# herdr-watch-terminal.sh <pane_id> [interval_s] [max_s] [start_max_s]
#
# Reviewed source lives here (<your-repo>/scripts/). Owner decision
# 2026-07-13: the canonical invocation everywhere is the machine path
# ~/.claude/scripts/herdr-watch-terminal.sh, called directly (no symlink
# indirection). Each repo keeps its own vendored reviewed-source copy; when you
# patch a copy, reinstall the machine file (`cp` this file over the machine
# path) in the SAME change so the two never drift.
#
# Watch a herdr agent pane until it reaches ANY terminal state (done|blocked|idle),
# then print "TERMINAL:<state>" and exit 0. Exits 1 with "TIMEOUT" after max_s, or
# 2 with "NO_START" if the task never visibly starts within start_max_s.
#
# Why not `herdr wait agent-status --status <one>`: that primitive accepts exactly ONE
# status, so waiting on `done` goes blind when the agent turns `blocked` (asking the
# orchestrator) — a real incident 2026-07-12. This loop covers every state at once.
#
# Flicker guard: the known working<->done oscillation while a worker runs sub-agents
# means a single terminal read can be a misfire — require 2 consecutive terminal reads
# (blocked included: it is stable while waiting for a reply, so this only adds one
# interval of latency). Final truth is still the ARTIFACT, not the status.

PANE="${1:?usage: herdr-watch-terminal.sh <pane_id> [interval_s] [max_s] [start_max_s]}"
INTERVAL="${2:-10}"
MAX="${3:-3600}"

read_status() {
  herdr agent get "$PANE" 2>/dev/null \
    | python3 -c "import json,sys; print(json.load(sys.stdin)['result']['agent']['agent_status'])" 2>/dev/null \
    || echo unknown
}

# Start guard (gate P1 2026-07-13): a pane can still expose the PREVIOUS task's
# terminal status when the watcher starts right after a dispatch — two stale
# reads would then report TERMINAL without the new task ever running. So
# terminal reads only count AFTER a non-terminal state (working/unknown-churn)
# has been observed once. If the task never visibly starts within START_MAX
# (default 120s), exit 2 with "NO_START" — distinct from TIMEOUT — so the
# caller inspects the pane (dispatch may have failed, or the task finished
# faster than one poll interval; the ARTIFACT decides).
#
# Known trade-off (gate round-5, explicit wontfix): a task that finishes within
# one poll interval is reported as NO_START after start_max_s, not TERMINAL —
# a 2-minute latency in the rare fast-task case, never a false completion (the
# failure direction is safe: exit 2 tells the caller to read the pane, where
# the finished artifact already sits). Distinguishing it properly needs a task/
# run identity from herdr itself, which the CLI does not expose; a bash watcher
# guessing identity from status strings would reintroduce the stale-read bug
# this guard exists to kill. Revisit only if herdr grows a run-id.
START_MAX="${4:-120}"
elapsed=0
streak=0
last=""
started=0
while [ "$elapsed" -lt "$MAX" ]; do
  st="$(read_status)"
  # Start deadline applies regardless of what the pane reports (incl. unknown/
  # failed reads — an invalid pane must fail fast, not after the full MAX).
  if [ "$started" -eq 0 ] && [ "$elapsed" -ge "$START_MAX" ]; then echo "NO_START"; exit 2; fi
  case "$st" in
    done|blocked|idle)
      if [ "$started" -eq 0 ]; then
        streak=0
      else
        if [ "$st" = "$last" ]; then streak=$((streak+1)); else streak=1; fi
        if [ "$streak" -ge 2 ]; then echo "TERMINAL:$st"; exit 0; fi
      fi
      ;;
    working) started=1; streak=0 ;;
    *) streak=0 ;;
  esac
  last="$st"
  sleep "$INTERVAL"
  elapsed=$((elapsed+INTERVAL))
done
echo "TIMEOUT after ${MAX}s (last=$last)"
exit 1
