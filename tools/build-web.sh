#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/.localdev/data" XDG_CONFIG_HOME="$PWD/.localdev/config" XDG_CACHE_HOME="$PWD/.localdev/cache"
target=web
preset=Web
if [[ "${1:-}" == --dev-demo ]]; then
  target=demo
  preset=WebDemo
fi
mkdir -p "builds/$target"
touch builds/.gdignore
.localdev/godot --headless --import
.localdev/godot --headless --export-release "$preset" "builds/$target/index.html"
.localdev/godot --headless -s tools/credits.gd -- "$target"
