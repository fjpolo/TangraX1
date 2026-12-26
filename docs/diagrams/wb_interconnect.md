# `wb_interconnect` Block Diagram

- **Source:** `rtl/bus/wb_interconnect.v`
- **Inputs:** 13 | **Outputs:** 19 | **Submodules:** 2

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
        in_i_bus_abort["i_bus_abort (1b)"]
    end
    subgraph CORE["wb_interconnect"]
        inst_u_arbiter["u_arbiter : wb_arbiter_7to1"]
        inst_u_decoder["u_decoder : wb_decoder"]
        inst_u_arbiter <--> inst_u_decoder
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
        out_o_mon_cyc["o_mon_cyc (1b)"]
        out_o_mon_stb["o_mon_stb (1b)"]
        out_o_mon_we["o_mon_we (1b)"]
        out_o_mon_adr["o_mon_adr ([31:0])"]
        out_o_mon_stall["o_mon_stall (1b)"]
        out_o_mon_ack["o_mon_ack (1b)"]
        out_o_mon_err["o_mon_err (1b)"]
        out_o_mon_grant_valid["o_mon_grant_valid (1b)"]
        out_o_mon_grant_id["o_mon_grant_id ([2:0])"]
    end
    in_clk_sys --> inst_u_arbiter
    in_rst_sys_n --> inst_u_arbiter
    in_i_m_cyc --> inst_u_arbiter
    in_i_m_stb --> inst_u_arbiter
    in_i_m_we --> inst_u_arbiter
    in_i_m_adr --> inst_u_arbiter
    in_i_m_dat_w --> inst_u_arbiter
    in_i_m_sel --> inst_u_arbiter
    in_i_s_stall --> inst_u_arbiter
    in_i_s_ack --> inst_u_arbiter
    in_i_s_dat_r --> inst_u_arbiter
    in_i_s_err --> inst_u_arbiter
    in_i_bus_abort --> inst_u_arbiter
    inst_u_decoder --> out_o_m_stall
    inst_u_decoder --> out_o_m_ack
    inst_u_decoder --> out_o_m_dat_r
    inst_u_decoder --> out_o_m_err
    inst_u_decoder --> out_o_s_cyc
    inst_u_decoder --> out_o_s_stb
    inst_u_decoder --> out_o_s_we
    inst_u_decoder --> out_o_s_adr
    inst_u_decoder --> out_o_s_dat_w
    inst_u_decoder --> out_o_s_sel
    inst_u_decoder --> out_o_mon_cyc
    inst_u_decoder --> out_o_mon_stb
    inst_u_decoder --> out_o_mon_we
    inst_u_decoder --> out_o_mon_adr
    inst_u_decoder --> out_o_mon_stall
    inst_u_decoder --> out_o_mon_ack
    inst_u_decoder --> out_o_mon_err
    inst_u_decoder --> out_o_mon_grant_valid
    inst_u_decoder --> out_o_mon_grant_id
```

## Module Hierarchy

```mermaid
flowchart TD
    wb_interconnect["wb_interconnect"] --> wb_arbiter_7to1["u_arbiter : wb_arbiter_7to1"]
    wb_interconnect["wb_interconnect"] --> wb_decoder["u_decoder : wb_decoder"]
```

## Yosys Schematic

![wb_interconnect schematic](svg/wb_interconnect.svg)
