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
# Both presets share the same generated input. Serialize exports and replace
# any incomplete cache left by an interrupted build.
exec 9>builds/audio-export.lock
flock 9
audio=assets/web-audio.bin
if [[ -L "$audio" || -d "$audio" ]]; then
  echo "Percorso audio non valido: $audio" >&2
  exit 1
fi
"$godot_bin" --headless -s tools/bake-audio.gd
if [[ ! -s "$audio" ]]; then
  echo "Generazione audio Web non riuscita" >&2
  exit 1
fi
"$godot_bin" --headless --import
"$godot_bin" --headless --export-release "$preset" "builds/$target/index.html"
"$godot_bin" --headless -s tools/credits.gd -- "$target"
