#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/.localdev/data" XDG_CONFIG_HOME="$PWD/.localdev/config" XDG_CACHE_HOME="$PWD/.localdev/cache"
mkdir -p builds/web
touch builds/.gdignore
.localdev/godot --headless --import
.localdev/godot --headless --export-release Web builds/web/index.html
.localdev/godot --headless -s tools/credits.gd
