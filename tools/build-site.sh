#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/.localdev/data" XDG_CONFIG_HOME="$PWD/.localdev/config" XDG_CACHE_HOME="$PWD/.localdev/cache"
templates="$XDG_DATA_HOME/godot/export_templates/4.7.stable"
mkdir -p "$templates" builds/{windows,linux,site,web}
touch builds/.gdignore
unzip -jo "${TEMPLATE_ARCHIVE:-.localdev/templates.zip}" 'templates/windows_*_x86_64.exe' 'templates/linux_*.x86_64' -d "$templates"
godot="${GODOT_BIN:-.localdev/godot}"
"$godot" --headless --import
if [[ "${1:-}" != linux ]]; then
  "$godot" --headless --export-release Windows builds/windows/FB-Bike.exe
fi
if [[ "${1:-}" != windows ]]; then
  "$godot" --headless --export-release Linux builds/linux/FB-Bike.x86_64
fi
"$godot" --headless -s tools/credits.gd -- web
python3 tools/package-site.py "$@"
