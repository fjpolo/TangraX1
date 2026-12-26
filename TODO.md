# TODO

Tracked work items aligned with `Planning.md` (Rev 1.2).

## Immediate
- [x] Verify full Gowin P&R + `.fs` bitstream generation via `./synthesize.sh --docker`
- [x] Fill verified Tang Console 60K (`GW5AT-LV60PG484A`) pinout into `constraints/tang_console_60k.cst`
- [x] Add `top.v` self-checking testbench (`test_rtl/simulation/icarus/top/`) and formal properties (`test_rtl/formal/top/`)

## Phase B — BPMP + Boot ROM + UART0 + SPI Flash
- [ ] Integrate `PicoRV32` RV32I as BPMP (Wishbone Master `5`)
- [ ] Implement 8 KiB BSRAM Boot ROM (`0x0000_0000`) and 8 KiB Scratchpad SRAM (`0x0001_0000`)
- [ ] Implement `CRCR` (`0x4000_0000`) reset controller
- [ ] Implement `UART0` (`0x4001_0000`, 115200/921600 8N1)
- [ ] Implement Onboard SPI Flash Master (`0x4006_0000`) with `< 0x0040_0000` `GUARD_EN` write-protect
- [ ] Write BPMP Boot ROM firmware (`fw/bpmp/`) for `"SW60"` header & UART0 flasher protocol

## Phase C — DDR3 Bridge + App CPU (`LITTLE` -> `BIG`)
- [ ] Wrap Gowin DDR3 IP with async FIFOs (`clk_sys` <-> `clk_ddr_ui`)
- [ ] Bring up App CPU `CPU_LITTLE` (`Ibex`/`VexRiscv` Lite) at `0x8000_0000`
- [ ] Add `CPU_BIG` (`CVA6`/`VexRiscv` MMU) mutually exclusive `` `define `` option
- [ ] Optional `ENABLE_DEBUG` RISC-V Debug Module + JTAG DTM + Master `6` SBA

## Phase D — APE Audio + Central DMA + IPC / PLIC-lite / CLINT-lite + BL616 HID
- [ ] Integrate `PicoRV32` RV32IM as APE Audio processor (`0x0010_0000` 16 KiB SRAM, Master `1`)
- [ ] Implement `I2S Audio TX` (`0x4002_0000`, 256×32b async FIFO)
- [ ] Implement 4-Channel Scatter-Gather Central DMA (`0x4004_0000`, Master `3`)
- [ ] Implement `microSD` SPI (`0x4006_0040`), `GPIO` (`0x4006_0080`), `BL616 HID` (`0x4006_00C0`)
- [ ] Implement `IPC Mailboxes`, `PLIC-lite` (16 IRQs), and `CLINT-lite` timers (`0x4007_0000`)

## Phase E — HDMI + `tiny-gpu` (2×4) + SNES PPU/SuperFX + Video Mux/RTT
- [ ] Implement HDMI Display Engine (`0x4003_0000`, Master `0`, ping-pong line buffers)
- [ ] Integrate `tiny-gpu` (2×4 + GPFIFO at `0x4005_0000`, Master `2`)
- [ ] Implement optional `ENABLE_SNES_SUBSYSTEM` (PPU, SuperFX, VRAM/OAM/CGRAM, Video Mux & RTT capture)

