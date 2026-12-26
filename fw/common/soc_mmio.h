#ifndef SOC_MMIO_H
#define SOC_MMIO_H

#include <stdint.h>

/* Memory Map Base Addresses */
#define BPMP_ROM_BASE       0x00000000u
#define BPMP_SRAM_BASE      0x00010000u
#define APE_SRAM_BASE       0x00100000u

#define CRCR_BASE           0x40000000u
#define BUS_MON_BASE        0x40000100u
#define UART0_BASE          0x40010000u
#define I2S_TX_BASE         0x40020000u
#define HDMI_DISP_BASE      0x40030000u
#define CDMA_BASE           0x40040000u
#define GPU_GPFIFO_BASE     0x40050000u

#define SPIF_BASE           0x40060000u
#define SD_SPI_BASE         0x40060040u
#define GPIO_BASE           0x40060080u
#define BL616_BASE          0x400600C0u

#define IPC_MBOX_BASE       0x40070000u
#define PLIC_LITE_BASE      0x40070100u
#define CLINT_LITE_BASE     0x40070200u

#define SNES_PPU_BASE       0x40100000u
#define SUPERFX_BASE        0x40101000u
#define VMUX_CAP_BASE       0x40102000u
#define SNES_VRAM_BASE      0x40110000u
#define SNES_OAM_CGRAM_BASE 0x40120000u

#define DDR3_BASE           0x80000000u
#define DDR3_UNCACHED_BASE  0x82000000u
#define DDR3_FB_BASE        0x84000000u
#define DDR3_HEAP_BASE      0x86000000u

/* Bus Health / Deadlock Latch (0x4000_0100) */
#define BUS_MON_CTRL        (*(volatile uint32_t *)(BUS_MON_BASE + 0x00u))
#define BUS_MON_STATUS      (*(volatile uint32_t *)(BUS_MON_BASE + 0x04u))
#define BUS_TIMEOUT_LIM     (*(volatile uint32_t *)(BUS_MON_BASE + 0x08u))
#define BUS_ERR_ADR         (*(volatile uint32_t *)(BUS_MON_BASE + 0x0Cu))
#define BUS_ERR_INFO        (*(volatile uint32_t *)(BUS_MON_BASE + 0x10u))
#define BUS_TIMEOUT_ADR     (*(volatile uint32_t *)(BUS_MON_BASE + 0x14u))
#define BUS_TIMEOUT_INFO    (*(volatile uint32_t *)(BUS_MON_BASE + 0x18u))
#define BUS_LAST_GRANT      (*(volatile uint32_t *)(BUS_MON_BASE + 0x1Cu))

#endif /* SOC_MMIO_H */
