// NegraX1 SoC Top-Level (Phase A Baseline: Wishbone B4 Interconnect + Bus Health Latch)
`include "soc_config.vh"

module top #(
    parameter NUM_MASTERS = 7,
    parameter NUM_SLAVES  = 16
) (
    input  wire                         clk_sys,
    input  wire                         rst_sys_n,

    // Master ports (0=HDMI, 1=APE, 2=GPU, 3=CDMA, 4=APP, 5=BPMP, 6=SBA)
    input  wire [NUM_MASTERS-1:0]       i_m_cyc,
    input  wire [NUM_MASTERS-1:0]       i_m_stb,
    input  wire [NUM_MASTERS-1:0]       i_m_we,
    input  wire [NUM_MASTERS*32-1:0]    i_m_adr,
    input  wire [NUM_MASTERS*32-1:0]    i_m_dat_w,
    input  wire [NUM_MASTERS*4-1:0]     i_m_sel,
    output wire [NUM_MASTERS-1:0]       o_m_stall,
    output wire [NUM_MASTERS-1:0]       o_m_ack,
    output wire [31:0]                  o_m_dat_r,
    output wire [NUM_MASTERS-1:0]       o_m_err,

    // External Slave ports (Slave 4 = internal Bus Health Latch)
    output wire [NUM_SLAVES-1:0]        o_s_cyc,
    output wire [NUM_SLAVES-1:0]        o_s_stb,
    output wire                         o_s_we,
    output wire [31:0]                  o_s_adr,
    output wire [31:0]                  o_s_dat_w,
    output wire [3:0]                   o_s_sel,
    input  wire [NUM_SLAVES-1:0]        i_s_stall,
    input  wire [NUM_SLAVES-1:0]        i_s_ack,
    input  wire [NUM_SLAVES*32-1:0]     i_s_dat_r,
    input  wire [NUM_SLAVES-1:0]        i_s_err,

    // Interrupts
    output wire                         o_bus_mon_irq
);

    wire        bus_abort;
    wire        mon_cyc, mon_stb, mon_we, mon_stall, mon_ack, mon_err, mon_grant_valid;
    wire [31:0] mon_adr;
    wire [2:0]  mon_grant_id;

    wire        bmon_s_stall;
    wire        bmon_s_ack;
    wire [31:0] bmon_s_dat_r;
    wire        bmon_s_err;

    wire [NUM_SLAVES-1:0]    slv_stall_w;
    wire [NUM_SLAVES-1:0]    slv_ack_w;
    wire [NUM_SLAVES*32-1:0] slv_dat_r_w;
    wire [NUM_SLAVES-1:0]    slv_err_w;

    assign slv_stall_w = {i_s_stall[NUM_SLAVES-1:5], bmon_s_stall, i_s_stall[3:0]};
    assign slv_ack_w   = {i_s_ack[NUM_SLAVES-1:5],   bmon_s_ack,   i_s_ack[3:0]};
    assign slv_err_w   = {i_s_err[NUM_SLAVES-1:5],   bmon_s_err,   i_s_err[3:0]};
    assign slv_dat_r_w = {i_s_dat_r[NUM_SLAVES*32-1:5*32], bmon_s_dat_r, i_s_dat_r[4*32-1:0]};

    wb_interconnect #(
        .NUM_MASTERS(NUM_MASTERS),
        .NUM_SLAVES (NUM_SLAVES)
    ) u_wb_interconnect (
        .clk_sys           (clk_sys),
        .rst_sys_n         (rst_sys_n),
        .i_m_cyc           (i_m_cyc),
        .i_m_stb           (i_m_stb),
        .i_m_we            (i_m_we),
        .i_m_adr           (i_m_adr),
        .i_m_dat_w         (i_m_dat_w),
        .i_m_sel           (i_m_sel),
        .o_m_stall         (o_m_stall),
        .o_m_ack           (o_m_ack),
        .o_m_dat_r         (o_m_dat_r),
        .o_m_err           (o_m_err),
        .o_s_cyc           (o_s_cyc),
        .o_s_stb           (o_s_stb),
        .o_s_we            (o_s_we),
        .o_s_adr           (o_s_adr),
        .o_s_dat_w         (o_s_dat_w),
        .o_s_sel           (o_s_sel),
        .i_s_stall         (slv_stall_w),
        .i_s_ack           (slv_ack_w),
        .i_s_dat_r         (slv_dat_r_w),
        .i_s_err           (slv_err_w),
        .i_bus_abort       (bus_abort),
        .o_mon_cyc         (mon_cyc),
        .o_mon_stb         (mon_stb),
        .o_mon_we          (mon_we),
        .o_mon_adr         (mon_adr),
        .o_mon_stall       (mon_stall),
        .o_mon_ack         (mon_ack),
        .o_mon_err         (mon_err),
        .o_mon_grant_valid (mon_grant_valid),
        .o_mon_grant_id    (mon_grant_id)
    );

    bus_health_latch u_bus_health_latch (
        .clk_sys           (clk_sys),
        .rst_sys_n         (rst_sys_n),
        .i_wb_cyc          (o_s_cyc[4]),
        .i_wb_stb          (o_s_stb[4]),
        .i_wb_we           (o_s_we),
        .i_wb_adr          (o_s_adr),
        .i_wb_dat_w        (o_s_dat_w),
        .i_wb_sel          (o_s_sel),
        .o_wb_stall        (bmon_s_stall),
        .o_wb_ack          (bmon_s_ack),
        .o_wb_dat_r        (bmon_s_dat_r),
        .o_wb_err          (bmon_s_err),
        .i_mon_cyc         (mon_cyc),
        .i_mon_stb         (mon_stb),
        .i_mon_we          (mon_we),
        .i_mon_adr         (mon_adr),
        .i_mon_stall       (mon_stall),
        .i_mon_ack         (mon_ack),
        .i_mon_err         (mon_err),
        .i_mon_grant_valid (mon_grant_valid),
        .i_mon_grant_id    (mon_grant_id),
        .o_bus_abort       (bus_abort),
        .o_irq             (o_bus_mon_irq)
    );

endmodule

