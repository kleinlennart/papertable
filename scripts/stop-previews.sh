#!/usr/bin/env bash
# Stops every preview of the articles, also one that was left behind when its
# terminal closed. Previews of other projects keep running.
#
#   bash scripts/stop-previews.sh
set -uo pipefail

# The ports of scripts/preview.sh, from 4848 on
pattern='preview vignettes/articles/.*\.qmd --port 48[4-9][0-9]'
running() { pgrep -f "$pattern" >/dev/null; }

if ! running; then
  echo "No preview is running."
  exit 0
fi

pkill -f "$pattern"
for _ in 1 2 3 4 5 6 7 8 9 10; do
  running || break
  sleep 0.5
done
if running; then
  pkill -KILL -f "$pattern"
  sleep 0.5
fi

if running; then
  echo "A preview is still running:" >&2
  pgrep -fl "$pattern" >&2
  exit 1
fi
echo "All previews are stopped."
