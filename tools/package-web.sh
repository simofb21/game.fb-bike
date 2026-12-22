#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
tools/build-web.sh "$@"
python3 tools/package.py "$@"
