#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

SYNTH_DIR="$ROOT_DIR/build/synth"
mkdir -p "$SYNTH_DIR"

TOP_MODULE="${1:-top}"
RTL_INC="-I$ROOT_DIR/rtl/soc"
RTL_SRCS=$(find "$ROOT_DIR/rtl" -name "*.v" | sort | tr '\n' ' ')

echo "=== [SYNTH] NegraX1 SoC (Target: GW5AT-LV60PG484A, Top: $TOP_MODULE) ==="

if command -v yosys >/dev/null 2>&1; then
    echo "[SYNTH] Running Yosys synthesis (synth_gowin -family gw5a)..."
    YS_SCRIPT="$SYNTH_DIR/${TOP_MODULE}.ys"
    {
        echo "read_verilog -sv $RTL_INC $RTL_SRCS"
        echo "hierarchy -check -top $TOP_MODULE"
        echo "synth_gowin -family gw5a -top $TOP_MODULE -json $SYNTH_DIR/${TOP_MODULE}.json"
        echo "stat"
    } > "$YS_SCRIPT"

    yosys -q -l "$SYNTH_DIR/${TOP_MODULE}_yosys.log" "$YS_SCRIPT"
    echo "[SYNTH] Yosys synthesis complete. Netlist: $SYNTH_DIR/${TOP_MODULE}.json"
    echo "[SYNTH] Resource summary:"
    grep -A 30 "=== ${TOP_MODULE} ===" "$SYNTH_DIR/${TOP_MODULE}_yosys.log" | sed -n '/Number of cells:/,$p' || true
    echo "[SYNTH] Log: $SYNTH_DIR/${TOP_MODULE}_yosys.log"
elif command -v gw_sh >/dev/null 2>&1; then
    echo "[SYNTH] Running Gowin CLI synthesis (gw_sh)..."
    TCL_SCRIPT="$SYNTH_DIR/${TOP_MODULE}.tcl"
    {
        echo "set_device -name GW5AT-LV60PG484A GW5AT-60B"
        for f in $RTL_SRCS; do
            echo "add_file $f"
        done
        echo "add_file $ROOT_DIR/constraints/tang_console_60k.cst"
        echo "add_file $ROOT_DIR/constraints/tang_console_60k.sdc"
        echo "set_option -top_module $TOP_MODULE"
        echo "set_option -include_path $ROOT_DIR/rtl/soc"
        echo "run syn"
    } > "$TCL_SCRIPT"
    gw_sh "$TCL_SCRIPT"
else
    echo "[SYNTH] WARNING: Neither yosys nor gw_sh found in PATH."
    echo "[SYNTH] Install OSS CAD Suite (yosys) or Gowin EDA (gw_sh) to run synthesis."
    exit 0
fi

echo "=== [SYNTH] Done ==="

