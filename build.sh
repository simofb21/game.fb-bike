#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
args=()
target=web
run=false
for opt in "$@"; do
  case "$opt" in
    --dev-demo) args=(--dev-demo); target=demo ;;
    --run) run=true ;;
    -h|--help) echo "Uso: ./build.sh [--dev-demo] [--run]"; exit 0 ;;
    *) echo "Opzione sconosciuta: $opt (vedi --help)" >&2; exit 2 ;;
  esac
done
if [[ ! -x .localdev/godot || ! -f .localdev/web_nothreads_release.zip ]]; then
  echo "Mancano Godot 4.7 eseguibile o il template Web in .localdev. Segui docs/DEVELOPMENT.md." >&2
  exit 1
fi
tools/package-web.sh "${args[@]}"
if "$run"; then
  exec tools/serve-web.sh "$target" --open
fi
