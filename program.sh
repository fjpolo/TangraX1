#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

FLASH_MODE=0
BITSTREAM=""

for arg in "$@"; do
    case "$arg" in
        --flash|-f) FLASH_MODE=1 ;;
        *) BITSTREAM="$arg" ;;
    esac
done

if [ -z "$BITSTREAM" ]; then
    BITSTREAM="$ROOT_DIR/build/synth/top.fs"
fi

if [ ! -f "$BITSTREAM" ]; then
    echo "[PROGRAM] ERROR: Bitstream not found: $BITSTREAM"
    echo "Usage: ./program.sh [--flash] [path/to/bitstream.fs]"
    exit 1
fi

if ! command -v openFPGALoader >/dev/null 2>&1; then
    echo "[PROGRAM] ERROR: openFPGALoader not found in PATH."
    exit 1
fi

echo "=== [PROGRAM] Tang Console 60K (GW5AT-LV60PG484A) ==="
if [ "$FLASH_MODE" -eq 1 ]; then
    echo "[PROGRAM] Writing to external SPI flash: $BITSTREAM"
    openFPGALoader -b tangprimer25k -f "$BITSTREAM" || openFPGALoader -c ft2232 -f "$BITSTREAM"
else
    echo "[PROGRAM] Loading to FPGA SRAM: $BITSTREAM"
    openFPGALoader -b tangprimer25k "$BITSTREAM" || openFPGALoader -c ft2232 "$BITSTREAM"
fi
echo "=== [PROGRAM] Done ==="

