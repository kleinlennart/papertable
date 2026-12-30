#!/usr/bin/env bash
# Shows an article in the browser and reloads it after each save:
#
#   bash scripts/preview.sh know-your-sample    Ctrl+C stops it
#
# The article uses the package as it is now, not the installed version. After a
# change in R/, start the script again.
set -euo pipefail
cd "$(dirname "$0")/.."

folder=vignettes/articles
article=${1:-}
if [ ! -f "$folder/$article.qmd" ]; then
  echo "Which article? Write one of these after the name of the script:" >&2
  for file in "$folder"/*.qmd; do echo "  $(basename "$file" .qmd)" >&2; done
  exit 1
fi

Rscript -e '
  needs <- read.dcf("DESCRIPTION", "Config/Needs/website")
  needs <- trimws(strsplit(needs, ",")[[1]])
  missing <- needs[!needs %in% rownames(installed.packages())]
  if (length(missing) > 0) {
    code <- paste(deparse(missing), collapse = "")
    message("The articles need more packages. In R:\n  install.packages(", code, ")")
    quit(status = 1)
  }
'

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

# The first free port, so that two articles can be open at the same time
port=4848
while lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null; do port=$((port + 1)); done

quarto preview "$folder/$article.qmd" --port "$port" &
wait
