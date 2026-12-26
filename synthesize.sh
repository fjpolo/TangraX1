#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

USE_DOCKER=0
TOP_MODULE="top"

for arg in "$@"; do
    case "$arg" in
        --docker) USE_DOCKER=1 ;;
        *) TOP_MODULE="$arg" ;;
    esac
done

SYNTH_DIR="$ROOT_DIR/build/synth"
mkdir -p "$SYNTH_DIR"

RTL_INC="-I$ROOT_DIR/rtl/soc"
RTL_SRCS=$(find "$ROOT_DIR/rtl" -name "*.v" | sort | tr '\n' ' ')
RTL_REL_SRCS=$(find rtl -name "*.v" | sort | tr '\n' ' ')

echo "=== [SYNTH] NegraX1 SoC (Target: GW5AT-LV60PG484A, Top: $TOP_MODULE) ==="

if [ "$USE_DOCKER" -eq 1 ]; then
    if ! docker info >/dev/null 2>&1; then
        echo "[SYNTH] ERROR: Docker daemon is not running. Start Docker Desktop first (open -a Docker)."
        exit 1
    fi
    if ! docker image inspect negrax1-gowin:latest >/dev/null 2>&1; then
        echo "[SYNTH] Building negrax1-gowin:latest..."
        "$ROOT_DIR/docker/gowin/build_image.sh"
    fi

    TCL_SCRIPT="$SYNTH_DIR/${TOP_MODULE}_docker.tcl"
    {
        echo "set_device -name GW5AT-60B GW5AT-LV60PG484AC1/I0"
        for f in $RTL_REL_SRCS; do
            echo "add_file /workspace/$f"
        done
        echo "add_file /workspace/constraints/tang_console_60k.cst"
        echo "add_file /workspace/constraints/tang_console_60k.sdc"
        echo "set_option -top_module $TOP_MODULE"
        echo "set_option -include_path /workspace/rtl/soc"
        echo "set_option -output_base_name $TOP_MODULE"
        echo "run all"
    } > "$TCL_SCRIPT"

    echo "[SYNTH] Running Gowin gw_sh inside Docker (synth + P&R + .fs)..."
    docker run --rm --platform linux/amd64 \
        -e QT_QPA_PLATFORM=offscreen \
        -e LD_PRELOAD=/usr/lib/x86_64-linux-gnu/libfreetype.so.6 \
        -v "$ROOT_DIR:/workspace" \
        -w /workspace/build/synth \
        negrax1-gowin:latest \
        gw_sh "/workspace/build/synth/${TOP_MODULE}_docker.tcl"
    echo "[SYNTH] Docker Gowin build complete. Check $SYNTH_DIR/impl/pnr/"
elif command -v yosys >/dev/null 2>&1; then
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
        echo "set_device -name GW5AT-60B GW5AT-LV60PG484AC1/I0"
        for f in $RTL_SRCS; do
            echo "add_file $f"
        done
        echo "add_file $ROOT_DIR/constraints/tang_console_60k.cst"
        echo "add_file $ROOT_DIR/constraints/tang_console_60k.sdc"
        echo "set_option -top_module $TOP_MODULE"
        echo "set_option -include_path $ROOT_DIR/rtl/soc"
        echo "run all"
    } > "$TCL_SCRIPT"
    gw_sh "$TCL_SCRIPT"
else
    echo "[SYNTH] WARNING: Neither yosys nor gw_sh found in PATH (use --docker for containerized gw_sh)."
    exit 0
fi

echo "=== [SYNTH] Done ==="
