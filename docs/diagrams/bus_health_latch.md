# `bus_health_latch` Block Diagram

- **Source:** `rtl/periph/bus_health_latch.v`
- **Inputs:** 17 | **Outputs:** 6 | **Submodules:** 0

## Block Diagram

```mermaid
flowchart LR
    subgraph IN["Inputs"]
        in_clk_sys["clk_sys (1b)"]
        in_rst_sys_n["rst_sys_n (1b)"]
        in_i_wb_cyc["i_wb_cyc (1b)"]
        in_i_wb_stb["i_wb_stb (1b)"]
        in_i_wb_we["i_wb_we (1b)"]
        in_i_wb_adr["i_wb_adr ([31:0])"]
        in_i_wb_dat_w["i_wb_dat_w ([31:0])"]
        in_i_wb_sel["i_wb_sel ([3:0])"]
        in_i_mon_cyc["i_mon_cyc (1b)"]
        in_i_mon_stb["i_mon_stb (1b)"]
        in_i_mon_we["i_mon_we (1b)"]
        in_i_mon_adr["i_mon_adr ([31:0])"]
        in_i_mon_stall["i_mon_stall (1b)"]
        in_i_mon_ack["i_mon_ack (1b)"]
        in_i_mon_err["i_mon_err (1b)"]
        in_i_mon_grant_valid["i_mon_grant_valid (1b)"]
        in_i_mon_grant_id["i_mon_grant_id ([2:0])"]
    end
    subgraph CORE["bus_health_latch"]
        mod_bus_health_latch["bus_health_latch RTL Logic"]
    end
    subgraph OUT["Outputs"]
        out_o_wb_stall["o_wb_stall (1b)"]
        out_o_wb_ack["o_wb_ack (1b)"]
        out_o_wb_dat_r["o_wb_dat_r ([31:0])"]
        out_o_wb_err["o_wb_err (1b)"]
        out_o_bus_abort["o_bus_abort (1b)"]
        out_o_irq["o_irq (1b)"]
    end
    in_clk_sys --> mod_bus_health_latch
    in_rst_sys_n --> mod_bus_health_latch
    in_i_wb_cyc --> mod_bus_health_latch
    in_i_wb_stb --> mod_bus_health_latch
    in_i_wb_we --> mod_bus_health_latch
    in_i_wb_adr --> mod_bus_health_latch
    in_i_wb_dat_w --> mod_bus_health_latch
    in_i_wb_sel --> mod_bus_health_latch
    in_i_mon_cyc --> mod_bus_health_latch
    in_i_mon_stb --> mod_bus_health_latch
    in_i_mon_we --> mod_bus_health_latch
    in_i_mon_adr --> mod_bus_health_latch
    in_i_mon_stall --> mod_bus_health_latch
    in_i_mon_ack --> mod_bus_health_latch
    in_i_mon_err --> mod_bus_health_latch
    in_i_mon_grant_valid --> mod_bus_health_latch
    in_i_mon_grant_id --> mod_bus_health_latch
    mod_bus_health_latch --> out_o_wb_stall
    mod_bus_health_latch --> out_o_wb_ack
    mod_bus_health_latch --> out_o_wb_dat_r
    mod_bus_health_latch --> out_o_wb_err
    mod_bus_health_latch --> out_o_bus_abort
    mod_bus_health_latch --> out_o_irq
```

## Yosys Schematic

![bus_health_latch schematic](svg/bus_health_latch.svg)
