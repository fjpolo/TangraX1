#!/bin/bash
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

BUILD_DIR="$ROOT_DIR/build"
mkdir -p "$BUILD_DIR/fw" "$BUILD_DIR/rtl"

echo "=== [BUILD] NegraX1 SoC ==="

# 1. RTL Lint / Elaboration Check
RTL_INC="-I$ROOT_DIR/rtl/soc"
RTL_SRCS=$(find "$ROOT_DIR/rtl" -name "*.v" | sort)

if command -v iverilog >/dev/null 2>&1; then
    echo "[BUILD] Checking RTL elaboration with iverilog..."
    iverilog -g2012 -Wall -t null $RTL_INC $RTL_SRCS
    echo "[BUILD] RTL elaboration OK."
else
    echo "[BUILD] WARNING: iverilog not found, skipping RTL elaboration."
fi

if command -v verilator >/dev/null 2>&1; then
    echo "[BUILD] Linting RTL with Verilator..."
    verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-MULTITOP -Wno-UNUSEDSIGNAL $RTL_INC \
        -y "$ROOT_DIR/rtl/bus" -y "$ROOT_DIR/rtl/periph" -y "$ROOT_DIR/rtl/soc" \
        $RTL_SRCS
    echo "[BUILD] Verilator lint OK."
fi

# 2. Firmware Build (when sources exist in fw/{bpmp,ape,app})
RISCV_CC=""
if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
    RISCV_CC="riscv32-unknown-elf-gcc"
    RISCV_OBJCOPY="riscv32-unknown-elf-objcopy"
elif command -v riscv64-unknown-elf-gcc >/dev/null 2>&1; then
    RISCV_CC="riscv64-unknown-elf-gcc"
    RISCV_OBJCOPY="riscv64-unknown-elf-objcopy"
fi

if [ -n "$RISCV_CC" ]; then
    for target in bpmp ape app; do
        FW_DIR="$ROOT_DIR/fw/$target"
        SRCS=$(find "$FW_DIR" -maxdepth 1 \( -name "*.c" -o -name "*.S" \) 2>/dev/null || true)
        if [ -n "$SRCS" ]; then
            echo "[BUILD] Building firmware: $target..."
            case "$target" in
                bpmp) MARCH="rv32i"; LD="$FW_DIR/bpmp_rom.ld" ;;
                ape)  MARCH="rv32im"; LD="$FW_DIR/ape.ld" ;;
                app)  MARCH="rv32imac"; LD="$FW_DIR/app.ld" ;;
            esac
            "$RISCV_CC" -march="$MARCH" -mabi=ilp32 -Os -ffreestanding -nostdlib \
                -I"$ROOT_DIR/fw/common" -T "$LD" $SRCS -o "$BUILD_DIR/fw/${target}.elf"
            "$RISCV_OBJCOPY" -O binary "$BUILD_DIR/fw/${target}.elf" "$BUILD_DIR/fw/${target}.bin"
            echo "[BUILD] Built $BUILD_DIR/fw/${target}.bin"
        else
            echo "[BUILD] No firmware sources in fw/$target yet (skipping)."
        fi
    done
else
    echo "[BUILD] WARNING: RISC-V GCC not found, skipping firmware build."
fi

echo "=== [BUILD] Done ==="
