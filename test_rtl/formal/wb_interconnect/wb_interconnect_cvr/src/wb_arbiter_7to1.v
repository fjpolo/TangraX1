// 7->1 Fixed-Priority Wishbone B4 Pipelined Arbiter
// Priority: 0 (Highest) -> 6 (Lowest), locked per wb_cyc.
`include "soc_config.vh"

module wb_arbiter_7to1 #(
    parameter NUM_MASTERS = 7
) (
    input  wire                         clk_sys,
    input  wire                         rst_sys_n,

    // Master interfaces (packed arrays, index 0 = highest priority)
    input  wire [NUM_MASTERS-1:0]       i_m_cyc,
    input  wire [NUM_MASTERS-1:0]       i_m_stb,
    input  wire [NUM_MASTERS-1:0]       i_m_we,
    input  wire [NUM_MASTERS*32-1:0]    i_m_adr,
    input  wire [NUM_MASTERS*32-1:0]    i_m_dat_w,
    input  wire [NUM_MASTERS*4-1:0]     i_m_sel,
    output reg  [NUM_MASTERS-1:0]       o_m_stall,
    output reg  [NUM_MASTERS-1:0]       o_m_ack,
    output wire [31:0]                  o_m_dat_r,
    output reg  [NUM_MASTERS-1:0]       o_m_err,

    // Arbitrated master output to decoder/slaves
    output reg                          o_s_cyc,
    output reg                          o_s_stb,
    output reg                          o_s_we,
    output reg  [31:0]                  o_s_adr,
    output reg  [31:0]                  o_s_dat_w,
    output reg  [3:0]                   o_s_sel,
    input  wire                         i_s_stall,
    input  wire                         i_s_ack,
    input  wire [31:0]                  i_s_dat_r,
    input  wire                         i_s_err,

    // Bus Health Monitor / Auto-Abort interface
    input  wire                         i_abort,
    output wire                         o_grant_valid,
    output wire [2:0]                   o_grant_id
);

    reg        grant_active;
    reg  [2:0] grant_id;
    reg        abort_cooldown;

    reg        next_grant_valid;
    reg  [2:0] next_grant_id;

    integer k;

    // Priority encoder: lowest index wins (0 > 1 > ... > 6)
    always @(*) begin
        next_grant_valid = 1'b0;
        next_grant_id    = 3'd0;
        for (k = NUM_MASTERS - 1; k >= 0; k = k - 1) begin
            if (i_m_cyc[k]) begin
                next_grant_valid = 1'b1;
                next_grant_id    = k[2:0];
            end
        end
    end

    // Grant state machine (locked per wb_cyc, no mid-burst preemption)
    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) begin
            grant_active   <= 1'b0;
            grant_id       <= 3'd0;
            abort_cooldown <= 1'b0;
        end else begin
            abort_cooldown <= 1'b0;
            if (i_abort && grant_active) begin
                grant_active   <= 1'b0;
                abort_cooldown <= 1'b1;
            end else if (!grant_active || !i_m_cyc[grant_id]) begin
                if (!abort_cooldown && next_grant_valid) begin
                    grant_active <= 1'b1;
                    grant_id     <= next_grant_id;
                end else begin
                    grant_active <= 1'b0;
                end
            end
        end
    end

    assign o_grant_valid = grant_active && i_m_cyc[grant_id];
    assign o_grant_id    = grant_id;
    assign o_m_dat_r     = i_s_dat_r;

    // Combinational muxing for granted master
    always @(*) begin
        o_s_cyc   = 1'b0;
        o_s_stb   = 1'b0;
        o_s_we    = 1'b0;
        o_s_adr   = 32'd0;
        o_s_dat_w = 32'd0;
        o_s_sel   = 4'd0;

        o_m_stall = {NUM_MASTERS{1'b1}};
        o_m_ack   = {NUM_MASTERS{1'b0}};
        o_m_err   = {NUM_MASTERS{1'b0}};

        if (grant_active && i_m_cyc[grant_id]) begin
            o_s_cyc   = 1'b1;
            o_s_stb   = i_m_stb[grant_id];
            o_s_we    = i_m_we[grant_id];
            o_s_adr   = i_m_adr[grant_id*32 +: 32];
            o_s_dat_w = i_m_dat_w[grant_id*32 +: 32];
            o_s_sel   = i_m_sel[grant_id*4 +: 4];

            o_m_stall[grant_id] = i_s_stall;
            o_m_ack[grant_id]   = i_s_ack;
            o_m_err[grant_id]   = i_s_err | i_abort;
        end
    end

endmodule

