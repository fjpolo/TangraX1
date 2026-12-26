# `top` Block Diagram

- **Source:** `rtl/soc/top.v`
- **Inputs:** 12 | **Outputs:** 11 | **Submodules:** 2

## Block Diagram

```mermaid
flowchart LR
    subgraph IN["Inputs"]
        in_clk_sys["clk_sys (1b)"]
        in_rst_sys_n["rst_sys_n (1b)"]
        in_i_m_cyc["i_m_cyc ([NUM_MASTERS-1:0])"]
        in_i_m_stb["i_m_stb ([NUM_MASTERS-1:0])"]
        in_i_m_we["i_m_we ([NUM_MASTERS-1:0])"]
        in_i_m_adr["i_m_adr ([NUM_MASTERS*32-1:0])"]
        in_i_m_dat_w["i_m_dat_w ([NUM_MASTERS*32-1:0])"]
        in_i_m_sel["i_m_sel ([NUM_MASTERS*4-1:0])"]
        in_i_s_stall["i_s_stall ([NUM_SLAVES-1:0])"]
        in_i_s_ack["i_s_ack ([NUM_SLAVES-1:0])"]
        in_i_s_dat_r["i_s_dat_r ([NUM_SLAVES*32-1:0])"]
        in_i_s_err["i_s_err ([NUM_SLAVES-1:0])"]
    end
    subgraph CORE["top"]
        inst_u_wb_interconnect["u_wb_interconnect : wb_interconnect"]
        inst_u_bus_health_latch["u_bus_health_latch : bus_health_latch"]
        inst_u_wb_interconnect <--> inst_u_bus_health_latch
    end
    subgraph OUT["Outputs"]
        out_o_m_stall["o_m_stall ([NUM_MASTERS-1:0])"]
        out_o_m_ack["o_m_ack ([NUM_MASTERS-1:0])"]
        out_o_m_dat_r["o_m_dat_r ([31:0])"]
        out_o_m_err["o_m_err ([NUM_MASTERS-1:0])"]
        out_o_s_cyc["o_s_cyc ([NUM_SLAVES-1:0])"]
        out_o_s_stb["o_s_stb ([NUM_SLAVES-1:0])"]
        out_o_s_we["o_s_we (1b)"]
        out_o_s_adr["o_s_adr ([31:0])"]
        out_o_s_dat_w["o_s_dat_w ([31:0])"]
        out_o_s_sel["o_s_sel ([3:0])"]
        out_o_bus_mon_irq["o_bus_mon_irq (1b)"]
    end
    in_clk_sys --> inst_u_wb_interconnect
    in_rst_sys_n --> inst_u_wb_interconnect
    in_i_m_cyc --> inst_u_wb_interconnect
    in_i_m_stb --> inst_u_wb_interconnect
    in_i_m_we --> inst_u_wb_interconnect
    in_i_m_adr --> inst_u_wb_interconnect
    in_i_m_dat_w --> inst_u_wb_interconnect
    in_i_m_sel --> inst_u_wb_interconnect
    in_i_s_stall --> inst_u_wb_interconnect
    in_i_s_ack --> inst_u_wb_interconnect
    in_i_s_dat_r --> inst_u_wb_interconnect
    in_i_s_err --> inst_u_wb_interconnect
    inst_u_bus_health_latch --> out_o_m_stall
    inst_u_bus_health_latch --> out_o_m_ack
    inst_u_bus_health_latch --> out_o_m_dat_r
    inst_u_bus_health_latch --> out_o_m_err
    inst_u_bus_health_latch --> out_o_s_cyc
    inst_u_bus_health_latch --> out_o_s_stb
    inst_u_bus_health_latch --> out_o_s_we
    inst_u_bus_health_latch --> out_o_s_adr
    inst_u_bus_health_latch --> out_o_s_dat_w
    inst_u_bus_health_latch --> out_o_s_sel
    inst_u_bus_health_latch --> out_o_bus_mon_irq
```

## Module Hierarchy

```mermaid
flowchart TD
    top["top"] --> wb_interconnect["u_wb_interconnect : wb_interconnect"]
    wb_interconnect["wb_interconnect"] --> wb_arbiter_7to1["u_arbiter : wb_arbiter_7to1"]
    wb_interconnect["wb_interconnect"] --> wb_decoder["u_decoder : wb_decoder"]
    top["top"] --> bus_health_latch["u_bus_health_latch : bus_health_latch"]
```

## Yosys Schematic

![top schematic](svg/top.svg)
