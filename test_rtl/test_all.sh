#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "[TEST] Running all test_rtl suites..."

FAIL=0
for dir in simulation formal; do
    if [ -f "$SCRIPT_DIR/$dir/run_all.sh" ]; then
        echo "[TEST] Running $dir/run_all.sh..."
        if ! (cd "$SCRIPT_DIR/$dir" && ./run_all.sh); then
            FAIL=1
        fi
    fi
done

if [ $FAIL -ne 0 ]; then
    echo "[TEST] FAIL: One or more suites failed."
    exit 1
fi
echo "[TEST] PASS: All suites completed."
