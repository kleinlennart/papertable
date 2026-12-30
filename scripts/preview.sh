#!/usr/bin/env bash
# Shows the articles in the browser and reloads them after each save:
#   survey-data              http://localhost:4848
#   categorical-variables    http://localhost:4849
#
#   bash scripts/preview.sh    Ctrl+C stops it
#
# The articles use the package as it is now, not the installed version. After a
# change in R/, start the script again.
set -euo pipefail
cd "$(dirname "$0")/.."

library=$(mktemp -d)
stop() {
  trap - EXIT
  # quarto runs its server in a child process, which has to stop too
  for job in $(jobs -p); do
    pkill -P "$job" || true
    kill "$job" 2>/dev/null || true
  done
  wait
  rm -rf "$library"
}
trap stop EXIT
trap 'exit 0' INT TERM

R CMD INSTALL --no-docs --no-test-load --library="$library" . >"$library/log.txt" 2>&1 ||
  { cat "$library/log.txt"; exit 1; }
export R_LIBS="$library${R_LIBS:+:$R_LIBS}"

port=4848
for article in survey-data categorical-variables; do
  if lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null; then
    echo "Port $port is in use. Is the preview already running?" >&2
    exit 1
  fi
  quarto preview "vignettes/articles/$article.qmd" --port "$port" --no-browser &
  port=$((port + 1))
done
wait
