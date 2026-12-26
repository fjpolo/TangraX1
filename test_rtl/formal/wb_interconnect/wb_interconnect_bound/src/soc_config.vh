// NegraX1 SoC Global Configuration & Synthesis Toggles
`ifndef SOC_CONFIG_VH
`define SOC_CONFIG_VH

// Mutually exclusive App CPU selection (default: CPU_LITTLE)
`ifndef CPU_BIG
  `ifndef CPU_LITTLE
    `define CPU_LITTLE
  `endif
`endif

// Optional subsystems
// `define ENABLE_DEBUG
// `define ENABLE_SNES_SUBSYSTEM

// Master IDs (0 = Highest Priority -> 6 = Lowest Priority)
`define WB_MST_HDMI   3'd0
`define WB_MST_APE    3'd1
`define WB_MST_GPU    3'd2
`define WB_MST_CDMA   3'd3
`define WB_MST_APP    3'd4
`define WB_MST_BPMP   3'd5
`define WB_MST_SBA    3'd6

// Number of Wishbone Masters
`ifdef ENABLE_DEBUG
  `define WB_NUM_MASTERS 7
`else
  `define WB_NUM_MASTERS 6
`endif

`endif // SOC_CONFIG_VH

