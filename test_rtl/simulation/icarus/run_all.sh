#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

if ! command -v iverilog >/dev/null 2>&1 || ! command -v vvp >/dev/null 2>&1; then
    echo "[SIMULATION][ICARUS] ERROR: iverilog/vvp not found in PATH."
    exit 1
fi

FAIL=0
for dir in "$SCRIPT_DIR"/*/; do
    [ -d "$dir" ] || continue
    name="$(basename "$dir")"
    if [ -f "$dir/run.sh" ]; then
        echo "[SIMULATION][ICARUS] Running $name..."
        if (cd "$dir" && bash ./run.sh > "${name}_log.txt" 2>&1); then
            echo "[SIMULATION][ICARUS] PASS: $name"
        else
            echo "[SIMULATION][ICARUS] FAIL: $name (see $dir/${name}_log.txt)"
            cat "$dir/${name}_log.txt"
            FAIL=1
        fi
    fi
done

exit $FAIL
