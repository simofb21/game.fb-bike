#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/.localdev/capture" XDG_CONFIG_HOME="$PWD/.localdev/config" XDG_CACHE_HOME="$PWD/.localdev/cache"
if [[ "${1:-}" == "--promo-home" ]]; then
  exec .localdev/godot --resolution 1600x900 --script tests/capture.gd -- --promo-home
fi
if [[ "${1:-}" == "--home" ]]; then
  exec .localdev/godot --resolution 960x540 --script tests/capture.gd -- --home
fi
if [[ "${1:-}" == "--pedal" || "${1:-}" == "--themes" || "${1:-}" == "--faces" || "${1:-}" == "--slopes" || "${1:-}" == "--glasses" || "${1:-}" == "--bench" || "${1:-}" == "--review" || "${1:-}" == "--models" ]]; then
  exec .localdev/godot --resolution 1280x720 --script tests/capture.gd -- "$1"
fi
exec .localdev/godot --resolution 1600x900 --script tests/capture.gd
