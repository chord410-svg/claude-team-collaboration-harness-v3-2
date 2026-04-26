#!/bin/bash
# Stop the local watcher for this harness.
set -euo pipefail

TEAM_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PID_FILE="$TEAM_DIR/shared/watcher.pid"

if [ ! -f "$PID_FILE" ]; then
  echo "watcher not running: no pid file"
  exit 0
fi

pid="$(cat "$PID_FILE" 2>/dev/null || true)"
if [ -z "$pid" ] || ! kill -0 "$pid" 2>/dev/null; then
  rm -f "$PID_FILE"
  echo "watcher not running: stale pid cleared"
  exit 0
fi

kill "$pid"
echo "watcher stopped: pid $pid"
