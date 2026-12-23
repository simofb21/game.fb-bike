#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

version="4.7-stable"
base_url="https://github.com/godotengine/godot-builds/releases/download/${version}"
work_dir="${TMPDIR:-/tmp}/fb-bike-godot-${version}"
mkdir -p .localdev "$work_dir"

curl --fail --location --retry 3 "${base_url}/Godot_v${version}_linux.x86_64.zip" -o "$work_dir/godot.zip"
unzip -o "$work_dir/godot.zip" -d "$work_dir/godot"
install -m 755 "$work_dir/godot/Godot_v${version}_linux.x86_64" .localdev/godot

curl --fail --location --retry 3 "${base_url}/Godot_v${version}_export_templates.tpz" -o "$work_dir/templates.tpz"
TEMPLATE_ARCHIVE="$work_dir/templates.tpz" bash tools/build-site.sh
