# `wb_decoder` Block Diagram

- **Source:** `rtl/bus/wb_decoder.v`
- **Inputs:** 12 | **Outputs:** 10 | **Submodules:** 0

## Block Diagram

```mermaid
flowchart LR
    subgraph IN["Inputs"]
        in_clk_sys["clk_sys (1b)"]
        in_rst_sys_n["rst_sys_n (1b)"]
        in_i_m_cyc["i_m_cyc (1b)"]
        in_i_m_stb["i_m_stb (1b)"]
        in_i_m_we["i_m_we (1b)"]
        in_i_m_adr["i_m_adr ([31:0])"]
        in_i_m_dat_w["i_m_dat_w ([31:0])"]
        in_i_m_sel["i_m_sel ([3:0])"]
        in_i_s_stall["i_s_stall ([NUM_SLAVES-1:0])"]
        in_i_s_ack["i_s_ack ([NUM_SLAVES-1:0])"]
        in_i_s_dat_r["i_s_dat_r ([NUM_SLAVES*32-1:0])"]
        in_i_s_err["i_s_err ([NUM_SLAVES-1:0])"]
    end
    subgraph CORE["wb_decoder"]
        mod_wb_decoder["wb_decoder RTL Logic"]
    end
    subgraph OUT["Outputs"]
        out_o_m_stall["o_m_stall (1b)"]
        out_o_m_ack["o_m_ack (1b)"]
        out_o_m_dat_r["o_m_dat_r ([31:0])"]
        out_o_m_err["o_m_err (1b)"]
        out_o_s_cyc["o_s_cyc ([NUM_SLAVES-1:0])"]
        out_o_s_stb["o_s_stb ([NUM_SLAVES-1:0])"]
        out_o_s_we["o_s_we (1b)"]
        out_o_s_adr["o_s_adr ([31:0])"]
        out_o_s_dat_w["o_s_dat_w ([31:0])"]
        out_o_s_sel["o_s_sel ([3:0])"]
    end
    in_clk_sys --> mod_wb_decoder
    in_rst_sys_n --> mod_wb_decoder
    in_i_m_cyc --> mod_wb_decoder
    in_i_m_stb --> mod_wb_decoder
    in_i_m_we --> mod_wb_decoder
    in_i_m_adr --> mod_wb_decoder
    in_i_m_dat_w --> mod_wb_decoder
    in_i_m_sel --> mod_wb_decoder
    in_i_s_stall --> mod_wb_decoder
    in_i_s_ack --> mod_wb_decoder
    in_i_s_dat_r --> mod_wb_decoder
    in_i_s_err --> mod_wb_decoder
    mod_wb_decoder --> out_o_m_stall
    mod_wb_decoder --> out_o_m_ack
    mod_wb_decoder --> out_o_m_dat_r
    mod_wb_decoder --> out_o_m_err
    mod_wb_decoder --> out_o_s_cyc
    mod_wb_decoder --> out_o_s_stb
    mod_wb_decoder --> out_o_s_we
    mod_wb_decoder --> out_o_s_adr
    mod_wb_decoder --> out_o_s_dat_w
    mod_wb_decoder --> out_o_s_sel
```

## Yosys Schematic

![wb_decoder schematic](svg/wb_decoder.svg)
