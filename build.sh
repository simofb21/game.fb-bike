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
tools/package-web.sh "${args[@]}"
if "$run"; then
  echo "Apri http://127.0.0.1:8080/$target/ (Ctrl+C per fermare il server)"
  exec tools/serve-web.sh
fi
