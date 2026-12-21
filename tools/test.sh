#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/.localdev/test-data" XDG_CONFIG_HOME="$PWD/.localdev/config" XDG_CACHE_HOME="$PWD/.localdev/cache"
.localdev/godot --headless -s tests/check.gd 2>&1 | tee .localdev/check.log
! grep -E 'ERROR:|FAIL ' .localdev/check.log && grep -q 'checks, 0 failures' .localdev/check.log
