#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

echo "=== [DIAGRAMS] Generating Verilog Block Diagrams ==="
python3 "$ROOT_DIR/scripts/gen_diagrams.py" --svg
echo "=== [DIAGRAMS] Output: docs/diagrams/README.md ==="
