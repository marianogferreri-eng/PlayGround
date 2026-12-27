#!/usr/bin/env bash
set -euo pipefail

run() { /usr/bin/time -p "$@"; }
SCRIPT_PATH="${BASH_SOURCE[0]}"
[[ "$SCRIPT_PATH" == */* ]] || SCRIPT_PATH="./$SCRIPT_PATH"
PROJECT_DIR="$(cd "$(run dirname -- "$SCRIPT_PATH")" && pwd -P)"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory.}"
export RUNTIME_DIR CAPTURE_URL CAPTURE_DIR

cd "$PROJECT_DIR"

if [[ ! -f "$RUNTIME_DIR/scripts/default-capture.mjs" ]]; then
  echo "Capture runtime is unavailable at $RUNTIME_DIR/scripts/default-capture.mjs" >&2
  exit 75
fi
PLAYWRIGHT_DIR="$HOME/.local/share/omgithub-playwright"
if [[ ! -d "$PLAYWRIGHT_DIR/node_modules/playwright" ]] || [[ ! -f "$PLAYWRIGHT_DIR/linux.json" && "$OSTYPE" == linux* ]]; then
  echo "Playwright browser infrastructure is not installed under $PLAYWRIGHT_DIR" >&2
  exit 75
fi

run mkdir -p "$CAPTURE_DIR"
# Strict mode makes browser-visible JavaScript/rendering failures a script defect (exit 1).
export CAPTURE_STRICT=1
run node "$RUNTIME_DIR/scripts/default-capture.mjs"
for view in desktop mobile; do
  if [[ ! -s "$CAPTURE_DIR/final-$view.png" ]]; then
    echo "Capture did not produce final-$view.png in $CAPTURE_DIR" >&2
    exit 1
  fi
done
