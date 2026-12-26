# Changelog

All notable changes to **NegraX1** (Tang Console 60K — Tegra X1-Inspired RISC-V SoC) are documented in this file.

## [Unreleased]

### Added
- **Repository & Firmware Skeleton:**
  - Directory layout (`rtl/`, `sim/`, `fw/{bpmp,ape,app}/`, `constraints/`, `scripts/`, `test_rtl/`, `docs/diagrams/`, `docker/gowin/`).
  - Linker scripts matching `Planning.md` Section 2 memory map (`bpmp_rom.ld`, `bpmp_ram.ld`, `ape.ld`, `app.ld`) and `fw/common/soc_mmio.h`.
- **Phase A — Wishbone B4 Interconnect & Bus Health Latch:**
  - `rtl/bus/wb_arbiter_7to1.v`: 7→1 fixed-priority arbiter (`0` highest → `6` lowest), locked per `wb_cyc`, no mid-burst preemption, `i_abort` support.
  - `rtl/bus/wb_decoder.v`: 16-slave decoder with `wb_err = 1` and `0xDEAD_BEEF` on unmapped / `>= 0xA000_0000` accesses.
  - `rtl/bus/wb_interconnect.v`: Top-level interconnect combining arbiter, decoder, and monitor tap.
  - `rtl/periph/bus_health_latch.v`: `0x4000_0100` Bus Health / Deadlock Latch with W1C status, timeout counter, `AUTO_ABORT_EN`, and IRQ output.
  - `rtl/soc/top.v`: Phase A SoC top-level wiring `wb_interconnect` and `bus_health_latch`.
- **Verification & Tooling:**
  - Self-checking system testbench (`sim/tb/tb_wb_interconnect.v`) and module testbenches (`test_rtl/simulation/icarus/*`).
  - SymbiYosys formal verification specs (`test_rtl/formal/*` — `bound`, `prf`, `cvr`).
  - Root automation scripts: `build.sh`, `synthesize.sh`, `test.sh`, `diagrams.sh`, `flash.sh`, and `Makefile`.
  - Block diagram generator (`scripts/gen_diagrams.py`) producing Mermaid markdown + Yosys SVGs in `docs/diagrams/`.
  - Tang Console 60K (`GW5AT-LV60PG484A`) constraints (`constraints/tang_console_60k.cst`, `constraints/tang_console_60k.sdc`) and Linux `x86_64` Gowin EDA Docker runner (`docker/gowin/`).
  - SoC Datasheet & User Guide PDF.

