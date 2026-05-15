#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

usage() {
  cat <<EOF
Usage: $(basename "$0") [--input FILE] [--output PREFIX] [--preview]

Renders FILE (default: graph.dot) to PREFIX-light.svg and PREFIX-dark.svg.
PREFIX defaults to FILE's name without the .dot extension.

  --preview    also render PREFIX-preview-{light,dark}.svg with the page
               background baked in (white / #0d1117) for visual inspection.
EOF
}

preview=0
input="graph.dot"
output=""

while [ $# -gt 0 ]; do
  case "$1" in
    --preview) preview=1; shift ;;
    --input)   input="$2";  shift 2 ;;
    --output)  output="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *)         echo "Unknown arg: $1"; usage; exit 1 ;;
  esac
done

[ -z "$output" ] && output="${input%.dot}"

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

# ---------- Size atoms (visual hierarchy) ----------
SIZE_LG='penwidth=2.2, fontsize=17'  # root
SIZE_MD='penwidth=1.6, fontsize=15'  # mid-tier branches
# Leaves use the default node attrs (penwidth=1.0, fontsize=13).

# ---------- Color atoms ----------
# Tailwind <color>-400 used as: fill @ 10% alpha, border @ 20-30%, text full.
# https://tailwindcss.com/docs/colors
# Alpha hex: 1a=10%, 33=20%, 4d=30%, 99=60%.
BLUE_BADGE='color="#60a5fa4d", fillcolor="#60a5fa1a", fontcolor="#60a5fa"'
YELLOW_BADGE='color="#facc1533", fillcolor="#facc151a", fontcolor="#eab308"'
GREEN_BADGE='color="#4ade8033", fillcolor="#4ade801a", fontcolor="#4ade80"'
RED_BADGE='color="#f8717133", fillcolor="#f871711a", fontcolor="#f87171"'
GRAY_BADGE='color="#9ca3af33", fillcolor="#9ca3af1a", fontcolor="#9ca3af"'
INDIGO_BADGE='color="#818cf899", fillcolor="#818cf833", fontcolor="#818cf8"'

# ---------- Semantic mapping (role -> badge) ----------
ROOT_BADGE="$INDIGO_BADGE"
IDEA_BADGE="$BLUE_BADGE"
IN_PROGRESS_BADGE="$YELLOW_BADGE"
STABLE_BADGE="$GREEN_BADGE"
BLOCKED_BADGE="$RED_BADGE"
ARCHIVED_BADGE="$GRAY_BADGE"

export SIZE_LG SIZE_MD
export ROOT_BADGE IDEA_BADGE IN_PROGRESS_BADGE STABLE_BADGE BLOCKED_BADGE ARCHIVED_BADGE

vars='${EDGE_COLOR} ${DEFAULT_BORDER} ${DEFAULT_TEXT} ${SIZE_LG} ${SIZE_MD} ${ROOT_BADGE} ${IDEA_BADGE} ${IN_PROGRESS_BADGE} ${STABLE_BADGE} ${BLOCKED_BADGE} ${ARCHIVED_BADGE}'

render() {
  local theme="$1" bg="${2:-transparent}"

  case "$theme" in
    light)
      export EDGE_COLOR="#6b7280" \
             DEFAULT_BORDER="#4b5563" \
             DEFAULT_TEXT="#111827"
      ;;
    dark)
      export EDGE_COLOR="#d1d5db" \
             DEFAULT_BORDER="#e5e7eb" \
             DEFAULT_TEXT="#ffffff"
      ;;
    *)
      echo "Unknown theme: $theme"; exit 1 ;;
  esac

  local out="$output-$theme.svg"
  [ "$bg" != "transparent" ] && out="$output-preview-$theme.svg"

  sed "s|bgcolor=\"transparent\"|bgcolor=\"$bg\"|" "$input" \
    | envsubst "$vars" \
    | dot -Tsvg -o "$out"
  echo "Rendered $out"
}

render light
render dark

if [ "$preview" = 1 ]; then
  render light "#ffffff"
  render dark "#0d1117"
fi
