// Tang Console 60K (GW5AT-LV60PG484A) Board Top Wrapper (Phase A Baseline)
`include "soc_config.vh"

module tang_console_60k_top (
    input  wire clk_sys,
    input  wire rst_sys_n,
    output wire o_bus_mon_irq
);

    localparam NUM_MASTERS = 7;
    localparam NUM_SLAVES  = 16;

    // Tie off internal Wishbone buses until Phase B-E masters/slaves are added
    wire [NUM_MASTERS-1:0]    m_cyc   = {NUM_MASTERS{1'b0}};
    wire [NUM_MASTERS-1:0]    m_stb   = {NUM_MASTERS{1'b0}};
    wire [NUM_MASTERS-1:0]    m_we    = {NUM_MASTERS{1'b0}};
    wire [NUM_MASTERS*32-1:0] m_adr   = {(NUM_MASTERS*32){1'b0}};
    wire [NUM_MASTERS*32-1:0] m_dat_w = {(NUM_MASTERS*32){1'b0}};
    wire [NUM_MASTERS*4-1:0]  m_sel   = {(NUM_MASTERS*4){1'b0}};

    wire [NUM_SLAVES-1:0]     s_stall = {NUM_SLAVES{1'b0}};
    wire [NUM_SLAVES-1:0]     s_ack   = {NUM_SLAVES{1'b0}};
    wire [NUM_SLAVES*32-1:0]  s_dat_r = {(NUM_SLAVES*32){1'b0}};
    wire [NUM_SLAVES-1:0]     s_err   = {NUM_SLAVES{1'b0}};

    /* verilator lint_off UNUSED */
    wire [NUM_MASTERS-1:0]    m_stall, m_ack, m_err;
    wire [31:0]               m_dat_r;
    wire [NUM_SLAVES-1:0]     s_cyc, s_stb;
    wire                      s_we;
    wire [31:0]               s_adr, s_dat_w;
    wire [3:0]                s_sel;
    /* verilator lint_on UNUSED */

    top #(
        .NUM_MASTERS(NUM_MASTERS),
        .NUM_SLAVES (NUM_SLAVES)
    ) u_soc_top (
        .clk_sys       (clk_sys),
        .rst_sys_n     (rst_sys_n),
        .i_m_cyc       (m_cyc),
        .i_m_stb       (m_stb),
        .i_m_we        (m_we),
        .i_m_adr       (m_adr),
        .i_m_dat_w     (m_dat_w),
        .i_m_sel       (m_sel),
        .o_m_stall     (m_stall),
        .o_m_ack       (m_ack),
        .o_m_dat_r     (m_dat_r),
        .o_m_err       (m_err),
        .o_s_cyc       (s_cyc),
        .o_s_stb       (s_stb),
        .o_s_we        (s_we),
        .o_s_adr       (s_adr),
        .o_s_dat_w     (s_dat_w),
        .o_s_sel       (s_sel),
        .i_s_stall     (s_stall),
        .i_s_ack       (s_ack),
        .i_s_dat_r     (s_dat_r),
        .i_s_err       (s_err),
        .o_bus_mon_irq (o_bus_mon_irq)
    );

endmodule

