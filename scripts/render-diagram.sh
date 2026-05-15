#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v dot >/dev/null 2>&1; then
  echo "Missing graphviz. Install:"
  echo "  macOS:  brew install graphviz"
  echo "  Ubuntu: sudo apt-get install graphviz"
  exit 1
fi

if ! command -v envsubst >/dev/null 2>&1; then
  echo "Missing envsubst (from gettext). Install:"
  echo "  macOS:  brew install gettext"
  echo "  Ubuntu: sudo apt-get install gettext-base"
  exit 1
fi

vars='${EDGE_COLOR} ${UNTAGGED_BORDER} ${UNTAGGED_TEXT}'

render() {
  case "$1" in
    light)
      export EDGE_COLOR="#6b7280" \
             UNTAGGED_BORDER="#d1d5db" \
             UNTAGGED_TEXT="#111827"
      ;;
    dark)
      export EDGE_COLOR="#d1d5db" \
             UNTAGGED_BORDER="#ffffff26" \
             UNTAGGED_TEXT="#ffffff"
      ;;
    *)
      echo "Unknown theme: $1"; exit 1 ;;
  esac

  envsubst "$vars" < graph.dot | dot -Tsvg -o "graph-$1.svg"
  echo "Rendered graph-$1.svg"
}

render light
render dark
