// Top-level Wishbone B4 Pipelined Interconnect (7->1 Arbiter + Decoder)
`include "soc_config.vh"

module wb_interconnect #(
    parameter NUM_MASTERS = 7,
    parameter NUM_SLAVES  = 16
) (
    input  wire                         clk_sys,
    input  wire                         rst_sys_n,

    // Master ports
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

    // Slave ports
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

    // Bus Health Monitor tap & abort
    input  wire                         i_bus_abort,
    output wire                         o_mon_cyc,
    output wire                         o_mon_stb,
    output wire                         o_mon_we,
    output wire [31:0]                  o_mon_adr,
    output wire                         o_mon_stall,
    output wire                         o_mon_ack,
    output wire                         o_mon_err,
    output wire                         o_mon_grant_valid,
    output wire [2:0]                   o_mon_grant_id
);

    wire        arb_cyc;
    wire        arb_stb;
    wire        arb_we;
    wire [31:0] arb_adr;
    wire [31:0] arb_dat_w;
    wire [3:0]  arb_sel;
    wire        arb_stall;
    wire        arb_ack;
    wire [31:0] arb_dat_r;
    wire        arb_err;

    wb_arbiter_7to1 #(
        .NUM_MASTERS(NUM_MASTERS)
    ) u_arbiter (
        .clk_sys       (clk_sys),
        .rst_sys_n     (rst_sys_n),
        .i_m_cyc       (i_m_cyc),
        .i_m_stb       (i_m_stb),
        .i_m_we        (i_m_we),
        .i_m_adr       (i_m_adr),
        .i_m_dat_w     (i_m_dat_w),
        .i_m_sel       (i_m_sel),
        .o_m_stall     (o_m_stall),
        .o_m_ack       (o_m_ack),
        .o_m_dat_r     (o_m_dat_r),
        .o_m_err       (o_m_err),
        .o_s_cyc       (arb_cyc),
        .o_s_stb       (arb_stb),
        .o_s_we        (arb_we),
        .o_s_adr       (arb_adr),
        .o_s_dat_w     (arb_dat_w),
        .o_s_sel       (arb_sel),
        .i_s_stall     (arb_stall),
        .i_s_ack       (arb_ack),
        .i_s_dat_r     (arb_dat_r),
        .i_s_err       (arb_err),
        .i_abort       (i_bus_abort),
        .o_grant_valid (o_mon_grant_valid),
        .o_grant_id    (o_mon_grant_id)
    );

    wb_decoder #(
        .NUM_SLAVES(NUM_SLAVES)
    ) u_decoder (
        .clk_sys   (clk_sys),
        .rst_sys_n (rst_sys_n),
        .i_m_cyc   (arb_cyc),
        .i_m_stb   (arb_stb),
        .i_m_we    (arb_we),
        .i_m_adr   (arb_adr),
        .i_m_dat_w (arb_dat_w),
        .i_m_sel   (arb_sel),
        .o_m_stall (arb_stall),
        .o_m_ack   (arb_ack),
        .o_m_dat_r (arb_dat_r),
        .o_m_err   (arb_err),
        .o_s_cyc   (o_s_cyc),
        .o_s_stb   (o_s_stb),
        .o_s_we    (o_s_we),
        .o_s_adr   (o_s_adr),
        .o_s_dat_w (o_s_dat_w),
        .o_s_sel   (o_s_sel),
        .i_s_stall (i_s_stall),
        .i_s_ack   (i_s_ack),
        .i_s_dat_r (i_s_dat_r),
        .i_s_err   (i_s_err)
    );

    assign o_mon_cyc   = arb_cyc;
    assign o_mon_stb   = arb_stb;
    assign o_mon_we    = arb_we;
    assign o_mon_adr   = arb_adr;
    assign o_mon_stall = arb_stall;
    assign o_mon_ack   = arb_ack;
    assign o_mon_err   = arb_err;

`ifdef FORMAL
`define ASSERT assert
`ifdef WB_INTERCONNECT
`define ASSUME assume
`else
`define ASSUME assert
`endif

    reg f_past_valid;
    initial f_past_valid = 1'b0;
    always @(posedge clk_sys)
        f_past_valid <= 1'b1;

    // Reset assumption
    always @(posedge clk_sys) begin
        if (!f_past_valid)
            `ASSUME(!rst_sys_n);
    end

    // Contract & Induction
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            `ASSERT(o_mon_grant_id < NUM_MASTERS);
            `ASSERT($onehot0(o_s_cyc));
            `ASSERT($onehot0(o_s_stb));
            `ASSERT($onehot0(o_m_ack));
            `ASSERT($onehot0(o_m_err));
        end
    end

    // Cover
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            cover(o_s_cyc[15]);
            cover(|o_m_err);
        end
    end

`endif
endmodule

