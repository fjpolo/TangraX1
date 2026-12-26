# Tang Console 60K — Tegra X1-Inspired RISC-V SoC
**Architecture Specification & Implementation Plan (Rev 1.2 — Frozen Baseline)**

## 0. Architecture Directives & Project Constraints
- **Target Device:** Sipeed Tang Console 60K (`GW5AT-LV60PG484A`)
  - Resources: ~59,904 LUT4s | 118 DSP slices | 118 BSRAM blocks (~2.124 Mbit / ~236 KiB practical 32-bit byte-addressed) | 512 MiB DDR3 | HDMI TX | Onboard USB-JTAG + BL616 MCU.
- **Bus Architecture:** **Single shared 32-bit Wishbone B4 Pipelined bus** (do NOT split into multiple buses unless timing/contention measurements later require it).
- **Mutually Exclusive App CPU:** Select via Verilog synthesis `` `define `` (`CPU_BIG` for `CVA6`/`VexRiscv` MMU **OR** `CPU_LITTLE` for `Ibex`/`VexRiscv` Lite).
- **Optional Synthesis Toggles:**
  - `` `define ENABLE_DEBUG `` — Enables RISC-V Debug Module (DM), JTAG DTM, and Wishbone Master `6` (SBA).
  - `` `define ENABLE_SNES_SUBSYSTEM `` — Enables SNES PPU + SuperFX (GSU) + VRAM + HDMI Video Mux + Render-to-Texture capture.
- **Verification Convention:** Self-checking testbenches must sample outputs **only when `o_ce` is high** and properly handle toggling `o_ce`.

---

## 1. Bus Protocol & 7→1 Fixed-Priority Arbiter

### Signals (Wishbone B4 Pipelined, Synchronous to `clk_sys`, Active-Low `rst_sys_n`)
`wb_cyc` (1b), `wb_stb` (1b), `wb_we` (1b), `wb_adr` (32b byte-aligned), `wb_dat_w` (32b), `wb_sel` (4b), `wb_stall` (1b), `wb_ack` (1b), `wb_dat_r` (32b), `wb_err` (1b).

### Rules
1. Beat accepted on rising edge where `wb_cyc && wb_stb && !wb_stall`.
2. Masters maintain `inflight_cnt` (increment on accept, decrement on `wb_ack || wb_err`) and hold `wb_cyc` until `inflight_cnt == 0`.
3. **Burst Cap:** High-bandwidth masters (HDMI DMA, GPU, Central DMA) cap bursts at **8–16 beats** per `wb_cyc` and drop `wb_cyc` for ≥1 cycle between bursts.
4. **Grants locked per `wb_cyc`** (no mid-burst preemption). Losing masters see `wb_stall = 1`, `wb_ack = 0`.
5. **Unmapped Region (`>= 0xA000_0000`):** Decoder asserts `wb_err = 1` (or returns `0xDEAD_BEEF`).

### Strict Fixed-Priority Master Order (`0` = Highest → `6` = Lowest)
| Priority | Master | Notes |
| :---: | :--- | :--- |
| `0` | **HDMI Scanout DMA (RO)** | Hard real-time; 16-beat read bursts into 2×8 KiB ping-pong line buffers. |
| `1` | **APE / Audio (`PicoRV32` RV32IM)** | Real-time audio mix & I2S TX feed. |
| `2` | **GPU (`tiny-gpu` 2×4 + GPFIFO)** | Internal 3-way mux: `0. KICK_CLEAR` > `1. Core LSUs/I-Cache` > `2. GPFIFO Parser`. |
| `3` | **Central DMA (4-Ch SG)** | Internal priority: `Ch0` (audio) > `Ch1` (SD/SPI) > `Ch2` (GPU/memcpy) > `Ch3` (bg/BPMP). |
| `4` | **App CPU (`BIG` or `LITTLE`)** | Main OS/game code & MMIO control. |
| `5` | **BPMP (`PicoRV32` RV32I)** | Boot ROM, flash/UART loader, CRCR reset control. |
| `6` | **Debug Module SBA** *(optional)* | Single-beat only; active only when `` `define ENABLE_DEBUG `` is set. |

---

## 2. Global 32-Bit Memory Map

| Address Range | Size | Block | Access | Key Details |
| :--- | :---: | :--- | :---: | :--- |
| `0x0000_0000 – 0x0000_1FFF` | 8 KiB | BPMP Boot ROM | RO | Immutable stub baked in BSRAM (`$readmemh` / `.mi`). |
| `0x0001_0000 – 0x0001_1FFF` | 8 KiB | BPMP Scratchpad SRAM | R/W | Stack, early buffers, flash FW runtime target. |
| `0x0010_0000 – 0x0010_3FFF` | 16 KiB | APE Audio SRAM | R/W | Audio FW & local mixing buffers. |
| `0x4000_0000 – 0x4000_0FFF` | 4 KiB | **CRCR & Bus Health Latch** | R/W | `0x4000_0000`: Resets (`[0]` app, `[2]` ape, `[3]` gpu, `[31]` BIG/LITTLE RO). `0x4000_0100–0x4000_011F`: Bus Health / Deadlock Latch. |
| `0x4001_0000 – 0x4001_0FFF` | 4 KiB | **UART0** | R/W | Debug console & recovery UART flasher (`115,200` / `921,600` 8N1). |
| `0x4002_0000 – 0x4002_0FFF` | 4 KiB | **APE I2S Audio TX** | R/W | `0x4002_0000–0x4002_002F`: 16b stereo PCM (`{L,R}`), 256×32b async FIFO, DMA `Ch0` target (`+0x08`). |
| `0x4003_0000 – 0x4003_0FFF` | 4 KiB | **HDMI Display Engine** | R/W | `DISP_CTRL`, `DISP_STATUS`, `FB_BASE_NEXT`/`CURR`, `FB_STRIDE`, `FB_FLIP_CTRL`, `LINE_BUF_LEVEL`, `BG_COLOR`. |
| `0x4004_0000 – 0x4004_0FFF` | 4 KiB | **Central DMA (4-Ch SG)** | R/W | Global regs at `+0x00`, per-channel stride `0x20` at `0x4004_0020 + ch*0x20`. |
| `0x4005_0000 – 0x4005_0FFF` | 4 KiB | **GPU GPFIFO Regs** | R/W | `BASE`, `SIZE`, `PUT`, `GET`, `CTRL/STATUS`. |
| `0x4006_0000 – 0x4006_0FFF` | 4 KiB | **SPI / SD / GPIO / BL616** | R/W | Split into 4×64B sub-blocks (see Section 3). |
| `0x4007_0000 – 0x4007_0FFF` | 4 KiB | **IPC / PLIC-lite / CLINT-lite** | R/W | `+0x000` Mailboxes, `+0x100` PLIC-lite (16 IRQs), `+0x200` CLINT-lite (`MTIME`/`MTIMECMP`). |
| `0x4010_0000 – 0x4010_0FFF` | 4 KiB | **SNES PPU Regs** | R/W | `$2100–$213F` Mode 0–7, BG/OBJ, scroll. |
| `0x4010_1000 – 0x4010_1FFF` | 4 KiB | **SuperFX (GSU) Regs** | R/W | `$3000–$303F` `R0–R15`, `SFR`, `PBR`, `CBR`. |
| `0x4010_2000 – 0x4010_2FFF` | 4 KiB | **Video Mux & Capture** | R/W | `+0x00` `VMUX_CTRL`/`BORDER`/`STATUS`, `+0x10` `SNES_CAP_CTRL`/`ADDR_A`/`ADDR_B`/`STATUS`. |
| `0x4011_0000 – 0x4011_FFFF` | 64 KiB | **SNES VRAM** (BSRAM) | R/W | Shared CPU, DMA, PPU, SuperFX. |
| `0x4012_0000 – 0x4012_0FFF` | 4 KiB | **SNES OAM + CGRAM** | R/W | Sprite table (544 B) + palette (512 B). |
| `0x8000_0000 – 0x9FFF_FFFF` | 512 MiB | **Main DDR3 SDRAM** | R/W | External Tang Console 60K memory. |
| `0xA000_0000 – 0xFFFF_FFFF` | — | Unmapped | — | Returns `wb_err`. |

### DDR3 Software Partitioning
- `0x8000_0000 – 0x81FF_FFFF` (32 MiB): Active App CPU code/data *(cacheable)*
- `0x8200_0000 – 0x83FF_FFFF` (32 MiB): **Uncached** DMA descriptors, GPU GPFIFO ring, pushbuffers, IPC structs
- `0x8400_0000 – 0x85FF_FFFF` (32 MiB): **Uncached** Dual Framebuffers (Front/Back) + SNES Capture ping-pong textures (`0x8420_0000` / `0x8422_0000`)
- `0x8600_0000 – 0x9FFF_FFFF` (~416 MiB): Heap, assets, audio PCM buffers, textures

---

## 3. Peripheral Sub-Block Register Maps

### `0x4006_0000` — SPI / SD / GPIO / BL616 HID (4 × 64B)
- **`0x4006_0000` Onboard SPI Flash Master:** `SPIF_CTRL` (`GUARD_EN` resets to `1`, blocks erase/program `< 0x0040_0000`), `SPIF_STATUS` (`GUARD_FAULT` sticky), `SPIF_TXDATA`, `SPIF_RXDATA`, `SPIF_CMD_ADDR`.
- **`0x4006_0040` microSD SPI Controller:** `SD_CTRL` (`CLK_DIV` for 400 kHz init), `SD_STATUS`, `SD_TXDATA`, `SD_RXDATA` (DMA `Ch1` target, `SRC_INC=0`).
- **`0x4006_0080` GPIO & Buttons:** `GPIO_IN`, `GPIO_OUT`, `GPIO_DIR`, `GPIO_IRQ_EN`, `GPIO_IRQ_PEND` (W1C).
- **`0x4006_00C0` BL616 USB HID Gamepad Bridge (nand2mario TangCore, 2 Mbps fractional UART):**
  - `+0x00` `BL616_CTRL` (`[0]` EN, `[1]` IRQ_EN, `[2]` SNES_DIRECT_EN, `[3]` OVERLAY_EN)
  - `+0x04` `BL616_STATUS` (`LINK_ACTIVE`, `PAD1_CONN`, `PAD2_CONN`, `RX_ERR`, `STATE_CHG_PEND` W1C)
  - `+0x08` `BL616_PAD1`, `+0x0C` `BL616_PAD2` (`[11:0]` = SNES buttons: B, Y, Sel, Start, U, D, L, R, A, X, L, R)
  - `+0x10` `BL616_RAW_TX`, `+0x14` `BL616_RAW_RX`, `+0x18` `BL616_BAUD_INC`.

### `0x4000_0100` — Bus Health / Deadlock Latch
- `+0x00` `BUS_MON_CTRL` (`MON_EN`, `ERR_IRQ_EN`, `TIMEOUT_IRQ_EN`, `AUTO_ABORT_EN`)
- `+0x04` `BUS_MON_STATUS` (R/W1C: `ERR_PENDING`, `TIMEOUT_PENDING`, `ERR_COUNT[15:8]`)
- `+0x08` `BUS_TIMEOUT_LIM` (default `16'd1024` cycles)
- `+0x0C` `ERR_ADR`, `+0x10` `ERR_INFO` (`grant_id[2:0]`, `wb_we`)
- `+0x14` `TIMEOUT_ADR`, `+0x18` `TIMEOUT_INFO` (`grant_id`, `wb_we`, `wb_cyc`, `wb_stb`, `wb_stall`)
- `+0x1C` `LAST_GRANT`.

### `0x4007_0100` — PLIC-lite (16 Sources) & `0x4007_0200` — CLINT-lite Timers
- **IRQs:** `0` GPU_FENCE, `1` DMA_DONE, `2` DMA_ERR, `3` HDMI_VSYNC, `4` UART0, `5` SPI_SD, `6` GPIO_BTN, `7–10` IPC Doorbells, `11` I2S_WATERMARK, `12` BUS_MON_FAULT, `13` SUPERFX_DONE.
- **PLIC-lite:** `+0x00` `IRQ_PENDING`, `+0x04/+0x08/+0x0C` `IRQ_EN_APP/BPMP/APE`, `+0x10/+0x14/+0x18` `IRQ_CLAIM_APP/BPMP/APE`.
- **CLINT-lite:** 1 MHz prescaled 64-bit `MTIME` (`+0x00/+0x04`), per-core `MTIMECMP` for APP (`+0x08/+0x0C`), BPMP (`+0x10/+0x14`), APE (`+0x18/+0x1C`), `TIMER_PRESCALER` (`+0x20`).

---

## 4. Clocks, CDC & Reset Isolation
- **`clk_sys` (50–80 MHz, PLL0):** Wishbone bus, CPUs, GPU, DMA, peripherals, SNES.
- **`clk_ddr_mem / ui` (~400 / ~100 MHz, PLL1/DDR3 IP):** Async command & read-data FIFOs to `clk_sys`.
- **`clk_pix` (25.175 MHz 480p60 / 74.25 MHz 720p60, PLL2):** Ping-pong BSRAM line buffers + 2-FF VSync toggle back to `clk_sys`.
- **`clk_i2s_mclk` (12.288 MHz, PLL3 or divider):** 256×32b async sample FIFO + 2-FF watermark sync.
- **Reset Isolation:** JTAG DTM & Debug Module reset **only** on `por_n` / `jtag_trst_n` (never on `ndmreset` or CRCR core resets). `Bus Health Latch` resets only on `rst_sys_n`.

---

## 5. SPI Flash Partitions & Boot Flow
| Flash Offset | Size | Contents |
| :--- | :---: | :--- |
| `0x0000_0000 – 0x003F_FFFF` | 4 MiB | Gowin FPGA Bitstream (`.fs`) — **Hardware Write-Protected** |
| `0x0040_0000 – 0x0040_FFFF` | 64 KiB | BPMP Main Firmware (32B `"SW60"` header + payload + CRC32) |
| `0x0041_0000 – 0x0041_FFFF` | 64 KiB | APE Audio Firmware |
| `0x0042_0000 – 0x007F_FFFF` | ~3.875 MiB | App CPU Firmware / OS Image |
| `0x0080_0000 – 0x00FF_FFFF` | 8 MiB | Optional Assets / Shaders Pool |

- **UART0 Flasher Frames:** `[0xAA 0x55][CMD][LEN_LE16][PAYLOAD][CRC16_LE16]` — Commands: `0x01` `PING`, `0x02` `ERASE_SECTOR`, `0x03` `WRITE_PAGE`, `0x04` `READ_CRC32`, `0x05` `REBOOT`.

---

## 6. Phased Implementation Plan
1. **Repository Skeleton & Linker Scripts (`fw/`):** Create `rtl/`, `sim/`, `fw/{bpmp,ape,app}/`, `constraints/` and `.ld` scripts matching Section 2.
2. **Phase A — Wishbone B4 Interconnect & Bus Health Latch:** Implement 7→1 fixed-priority arbiter, address decoder (`wb_err >= 0xA000_0000`), `0x4000_0100` Bus Health Latch, and self-checking testbench (verify `wb_stall`, burst capping, priority order, timeout latch).
3. **Phase B — BPMP + Boot ROM + UART0 + SPI Flash:** Bring up `PicoRV32` RV32I, 8 KiB BSRAM Boot ROM, `UART0`, SPI Flash Master with `< 0x0040_0000` guard, and `"SW60"` flash header/UART flasher protocol.
4. **Phase C — DDR3 Bridge + App CPU (`LITTLE` first, then `BIG`):** Wrap Gowin DDR3 IP with async FIFOs, verify read/write bursts, boot App CPU at `0x8000_0000`.
5. **Phase D — APE Audio + Central DMA + IPC / PLIC-lite / CLINT-lite + BL616 HID:** Bring up second `PicoRV32`, I2S TX FIFO, 4-channel SG DMA, mailboxes, timers, and 2 Mbps BL616 gamepad receiver.
6. **Phase E — HDMI Display Engine + `tiny-gpu` (2×4) + SNES PPU/SuperFX + Video Mux/RTT:** Start with color bars / solid framebuffer scanout, integrate GPFIFO + 2×4 GPU, then add SNES PPU/SuperFX and Render-to-Texture capture.