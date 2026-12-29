# TangraX1

Tegra X1-inspired RISC-V SoC targeting the **Sipeed Tang Console 60K (`GW5AT-LV60PG484A`)**.

## Overview
- **Bus Architecture:** Single shared 32-bit Wishbone B4 Pipelined bus with a 7→1 fixed-priority arbiter (`0` HDMI → `1` APE → `2` GPU → `3` Central DMA → `4` App CPU → `5` BPMP → `6` Debug SBA) and a hardware Bus Health / Deadlock Latch (`0x4000_0100`).
- **Build & Verification:** Self-checking Icarus Verilog testbenches, SymbiYosys (`.sby`) formal verification (`bound`, `prf`, `cvr`), Verilator linting, Yosys `synth_gowin -family gw5a` synthesis, and containerized Linux `x86_64` Gowin EDA (`gw_sh`) P&R + `.fs` bitstream generation.

See [Planning.md](Planning.md) for the full architecture specification and phased implementation plan, [CHANGELOG.md](CHANGELOG.md) for release notes, [TODO.md](TODO.md) for upcoming tasks, and [CHECKLIST.md](CHECKLIST.md) for bring-up status.

## Repository Structure
- `rtl/` — Verilog RTL (`bus/`, `periph/`, `cpu/`, `soc/`)
- `sim/` — System-level testbenches (`sim/tb/tb_wb_interconnect.v`)
- `test_rtl/` — Per-module Icarus simulations (`simulation/`) and SymbiYosys formal specs (`formal/`)
- `fw/` — RISC-V linker scripts (`bpmp/`, `ape/`, `app/`) and common MMIO definitions (`common/soc_mmio.h`)
- `constraints/` — Tang Console 60K physical (`.cst`) and timing (`.sdc`) constraints
- `docker/gowin/` — Linux `x86_64` Gowin EDA (`gw_sh` / `gw_ide`) Docker setup
- `docs/diagrams/` — Generated Mermaid block diagrams and Yosys SVG schematics ([index](docs/diagrams/README.md))
- `scripts/` — Module template generator (`new_module.py`) and block diagram generator (`gen_diagrams.py`)

## Scripts & Usage
All workflows can be run from the repository root (or via `Makefile`):

```bash
# Lint RTL (iverilog + Verilator) and compile RISC-V firmware
./build.sh

# Run system-level testbench, module testbenches, and SymbiYosys formal proofs
./test.sh

# Fast native synthesis + resource report (Yosys synth_gowin -family gw5a)
./synthesize_yosys.sh

# Full Gowin synthesis + P&R + .fs bitstream via Docker (see docker/gowin/README.md)
./synthesize_GOWIN.sh

# Generate Mermaid & Yosys SVG block diagrams in docs/diagrams/
./diagrams.sh

# Flash bitstream to Tang Console 60K via openFPGALoader (add --flash for SPI flash)
./flash.sh
```
