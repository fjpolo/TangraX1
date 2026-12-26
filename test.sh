#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

echo "=== [TEST] NegraX1 Full Verification Suite ==="

# 1. System-level Wishbone B4 Interconnect & Bus Health Latch testbench
echo "[TEST] 1/3 Running system-level Wishbone testbench..."
make sim-wb

# 2. Module-level self-checking Icarus testbenches
echo "[TEST] 2/3 Running module-level Icarus testbenches..."
./test_rtl/simulation/run_all.sh

# 3. Formal verification (SymbiYosys)
echo "[TEST] 3/3 Running formal verification (sby)..."
./test_rtl/formal/run_all.sh

echo "=== [TEST] ALL CHECKS PASSED ==="
