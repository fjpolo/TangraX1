# `wb_arbiter_7to1` Block Diagram

- **Source:** `rtl/bus/wb_arbiter_7to1.v`
- **Inputs:** 13 | **Outputs:** 12 | **Submodules:** 0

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
        in_i_s_stall["i_s_stall (1b)"]
        in_i_s_ack["i_s_ack (1b)"]
        in_i_s_dat_r["i_s_dat_r ([31:0])"]
        in_i_s_err["i_s_err (1b)"]
        in_i_abort["i_abort (1b)"]
    end
    subgraph CORE["wb_arbiter_7to1"]
        mod_wb_arbiter_7to1["wb_arbiter_7to1 RTL Logic"]
    end
    subgraph OUT["Outputs"]
        out_o_m_stall["o_m_stall ([NUM_MASTERS-1:0])"]
        out_o_m_ack["o_m_ack ([NUM_MASTERS-1:0])"]
        out_o_m_dat_r["o_m_dat_r ([31:0])"]
        out_o_m_err["o_m_err ([NUM_MASTERS-1:0])"]
        out_o_s_cyc["o_s_cyc (1b)"]
        out_o_s_stb["o_s_stb (1b)"]
        out_o_s_we["o_s_we (1b)"]
        out_o_s_adr["o_s_adr ([31:0])"]
        out_o_s_dat_w["o_s_dat_w ([31:0])"]
        out_o_s_sel["o_s_sel ([3:0])"]
        out_o_grant_valid["o_grant_valid (1b)"]
        out_o_grant_id["o_grant_id ([2:0])"]
    end
    in_clk_sys --> mod_wb_arbiter_7to1
    in_rst_sys_n --> mod_wb_arbiter_7to1
    in_i_m_cyc --> mod_wb_arbiter_7to1
    in_i_m_stb --> mod_wb_arbiter_7to1
    in_i_m_we --> mod_wb_arbiter_7to1
    in_i_m_adr --> mod_wb_arbiter_7to1
    in_i_m_dat_w --> mod_wb_arbiter_7to1
    in_i_m_sel --> mod_wb_arbiter_7to1
    in_i_s_stall --> mod_wb_arbiter_7to1
    in_i_s_ack --> mod_wb_arbiter_7to1
    in_i_s_dat_r --> mod_wb_arbiter_7to1
    in_i_s_err --> mod_wb_arbiter_7to1
    in_i_abort --> mod_wb_arbiter_7to1
    mod_wb_arbiter_7to1 --> out_o_m_stall
    mod_wb_arbiter_7to1 --> out_o_m_ack
    mod_wb_arbiter_7to1 --> out_o_m_dat_r
    mod_wb_arbiter_7to1 --> out_o_m_err
    mod_wb_arbiter_7to1 --> out_o_s_cyc
    mod_wb_arbiter_7to1 --> out_o_s_stb
    mod_wb_arbiter_7to1 --> out_o_s_we
    mod_wb_arbiter_7to1 --> out_o_s_adr
    mod_wb_arbiter_7to1 --> out_o_s_dat_w
    mod_wb_arbiter_7to1 --> out_o_s_sel
    mod_wb_arbiter_7to1 --> out_o_grant_valid
    mod_wb_arbiter_7to1 --> out_o_grant_id
```

## Yosys Schematic

![wb_arbiter_7to1 schematic](svg/wb_arbiter_7to1.svg)
