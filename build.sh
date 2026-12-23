#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
args=()
target=web
run=false
platform=web
for opt in "$@"; do
  case "$opt" in
    --windows|--linux|--android|--all)
      if [[ "$platform" != web ]]; then echo "Scegli una sola piattaforma oppure --all" >&2; exit 2; fi
      platform=${opt#--} ;;
    --dev-demo) args=(--dev-demo); target=demo ;;
    --run) run=true ;;
    -h|--help) echo "Uso: ./build.sh [--dev-demo] [--run] oppure ./build.sh --windows|--linux|--android|--all"; exit 0 ;;
    *) echo "Opzione sconosciuta: $opt (vedi --help)" >&2; exit 2 ;;
  esac
done
if [[ "$platform" != web && ("$run" == true || "$target" == demo) ]]; then
  echo "--run e --dev-demo sono opzioni della build Web" >&2
  exit 2
fi
case "$platform" in
  windows|linux) exec tools/build-site.sh "$platform" ;;
  android) exec tools/build-android.sh ;;
  all) tools/build-site.sh; tools/build-android.sh ;;
esac
if [[ ! -x "${GODOT_BIN:-.localdev/godot}" || ! -f .localdev/web_nothreads_release.zip ]]; then
  echo "Mancano Godot 4.7 eseguibile o il template Web in .localdev. Segui docs/DEVELOPMENT.md." >&2
  exit 1
fi
tools/package-web.sh "${args[@]}"
if "$run"; then
  exec tools/serve-web.sh "$target" --open
fi
