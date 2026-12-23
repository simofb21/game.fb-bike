#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

version="4.7-stable"
base_url="https://github.com/godotengine/godot-builds/releases/download/${version}"
work_dir="${TMPDIR:-/tmp}/fb-bike-godot-${version}"
template_dir=".localdev/data/godot/export_templates/4.7.stable"
mkdir -p .localdev "$work_dir" "$template_dir"

curl --fail --location --retry 3 "${base_url}/Godot_v${version}_linux.x86_64.zip" -o "$work_dir/godot.zip"
unzip -o "$work_dir/godot.zip" -d "$work_dir/godot"
install -m 755 "$work_dir/godot/Godot_v${version}_linux.x86_64" .localdev/godot

curl --fail --location --retry 3 "${base_url}/Godot_v${version}_export_templates.tpz" -o "$work_dir/templates.tpz"
unzip -o "$work_dir/templates.tpz" 'templates/web_nothreads_debug.zip' 'templates/web_nothreads_release.zip' -d "$work_dir/templates"
install -m 644 "$work_dir/templates/templates/web_nothreads_debug.zip" "$template_dir/web_nothreads_debug.zip"
install -m 644 "$work_dir/templates/templates/web_nothreads_release.zip" "$template_dir/web_nothreads_release.zip"
install -m 644 "$work_dir/templates/templates/web_nothreads_release.zip" .localdev/web_nothreads_release.zip

bash tools/package-web.sh

# Only the deployment uses Content-Encoding. Keep the portable ZIP unchanged.
gzip -9 -n -c builds/web/index.wasm > "$work_dir/index.wasm.gz"
gzip -t "$work_dir/index.wasm.gz"
mv "$work_dir/index.wasm.gz" builds/web/index.wasm
