# Verification & Bring-Up Checklist

## Phase A — Wishbone B4 Interconnect & Bus Health Latch
- [x] Repo skeleton, `.gitignore`, `Makefile`, and `fw/{bpmp,ape,app}/*.ld` linker scripts
- [x] `wb_arbiter_7to1`: 7→1 fixed-priority (`0 > 1 > ... > 6`), locked per `wb_cyc`, no mid-burst preemption
- [x] `wb_decoder`: Section 2 memory map routing + `wb_err` / `0xDEAD_BEEF` on `>= 0xA000_0000`
- [x] `bus_health_latch`: `0x4000_0100` error/timeout capture, W1C status, `AUTO_ABORT_EN`, `rst_sys_n` isolation
- [x] System testbench (`tb_wb_interconnect.v`) passing (including `o_ce` convention)
- [x] Module Icarus testbenches (`./test.sh`) passing
- [x] SymbiYosys formal proofs (`bound`, `prf`, `cvr`) passing for all Phase A modules
- [x] Block diagrams generated (`./diagrams.sh` -> `docs/diagrams/`)

## Tang Console 60K (`GW5AT-LV60PG484A`) Target Flow
- [x] Yosys `synth_gowin -family gw5a` synthesis passing (`./synthesize.sh`)
- [x] Linux `x86_64` Gowin EDA Docker setup (`docker/gowin/`, `./synthesize.sh --docker`)
- [x] Docker `gw_sh` P&R + `.fs` bitstream generation verified
- [x] Verified schematic pinout in `constraints/tang_console_60k.cst`
- [ ] Board flash test via `./flash.sh`

## Phase B — BPMP + Boot ROM + UART0 + SPI Flash
- [ ] `PicoRV32` RV32I BPMP boots from `0x0000_0000`
- [ ] `UART0` TX/RX verified at `115,200` / `921,600` 8N1
- [ ] `SPIF_CTRL` hardware guard blocks erase/program `< 0x0040_0000`
- [ ] `"SW60"` flash header & UART0 flasher frames verified

## Phase C — DDR3 + App CPU
- [ ] DDR3 async FIFO bridge passes burst read/write tests
- [ ] App CPU (`CPU_LITTLE`) boots from `0x8000_0000`
- [ ] App CPU (`CPU_BIG`) verified under `` `define CPU_BIG ``

## Phase D — APE + Central DMA + IPC/PLIC/CLINT + BL616
- [ ] APE `PicoRV32` RV32IM streams audio to `I2S TX` FIFO
- [ ] 4-channel SG DMA transfers verified (`Ch0 > Ch1 > Ch2 > Ch3`)
- [ ] `PLIC-lite` 16 IRQs, `CLINT-lite` 1 MHz `MTIME`/`MTIMECMP`, and `BL616` HID verified

## Phase E — HDMI + `tiny-gpu` + SNES Subsystem
- [ ] HDMI scanout test pattern & framebuffer flip verified
- [ ] `tiny-gpu` 2×4 + GPFIFO draw verified
- [ ] SNES PPU + SuperFX + Video Mux / RTT capture verified under `` `define ENABLE_SNES_SUBSYSTEM ``

