#!/bin/bash
set -e
if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

ROOT_DIR="$(cd "../../../.." && pwd)"
ORIGINAL_FILE="$ROOT_DIR/rtl/periph/bus_health_latch.v"
FORMAL_FILE="properties.v"
CONFIG_FILE="bus_health_latch.sby"
TEMP_FILE="bus_health_latch_formal.v"

if [ ! -f "$ORIGINAL_FILE" ]; then
    echo "[SBY] ERROR: $ORIGINAL_FILE not found."
    exit 1
fi

awk -v f_file="$FORMAL_FILE" '/endmodule/{system("cat " f_file); print; next}1' "$ORIGINAL_FILE" > "$TEMP_FILE"

sby -f "$CONFIG_FILE"
STATUS=$?
rm -f "$TEMP_FILE"
exit $STATUS
