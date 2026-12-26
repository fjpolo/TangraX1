#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

if ! command -v sby >/dev/null 2>&1; then
    echo "[FORMAL] WARNING: sby (SymbiYosys) not found in PATH. Install OSS CAD Suite to run formal proofs."
    exit 0
fi

FAIL=0
for dir in "$SCRIPT_DIR"/*/; do
    [ -d "$dir" ] || continue
    name="$(basename "$dir")"
    if [ -f "$dir/run.sh" ]; then
        echo "[FORMAL] Running $name..."
        if (cd "$dir" && bash ./run.sh > "${name}_log.txt" 2>&1); then
            echo "[FORMAL] PASS: $name"
        else
            echo "[FORMAL] FAIL: $name (see $dir/${name}_log.txt)"
            cat "$dir/${name}_log.txt"
            FAIL=1
        fi
    fi
done

exit $FAIL

