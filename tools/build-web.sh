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
godot_bin="${GODOT_BIN:-.localdev/godot}"
"$godot_bin" --headless --import
"$godot_bin" --headless --export-release "$preset" "builds/$target/index.html"
"$godot_bin" --headless -s tools/credits.gd -- "$target"
