`timescale 1ns/1ps
`include "soc_config.vh"

module testbench;
    localparam NUM_MASTERS = 7;

    reg clk_sys = 1'b0;
    always #10 clk_sys = ~clk_sys;

    reg rst_sys_n;
    reg o_ce;

    // Verification convention: sample outputs only when o_ce is high
    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) o_ce <= 1'b0;
        else            o_ce <= ~o_ce;
    end

    reg  [NUM_MASTERS-1:0]    m_cyc, m_stb, m_we;
    reg  [NUM_MASTERS*32-1:0] m_adr, m_dat_w;
    reg  [NUM_MASTERS*4-1:0]  m_sel;
    wire [NUM_MASTERS-1:0]    m_stall, m_ack, m_err;
    wire [31:0]               m_dat_r;

    wire        s_cyc, s_stb, s_we;
    wire [31:0] s_adr, s_dat_w;
    wire [3:0]  s_sel;
    reg         s_stall, s_ack, s_err;
    reg  [31:0] s_dat_r;

    reg         i_abort;
    wire        o_grant_valid;
    wire [2:0]  o_grant_id;

    wb_arbiter_7to1 #(.NUM_MASTERS(NUM_MASTERS)) dut (
        .clk_sys(clk_sys), .rst_sys_n(rst_sys_n),
        .i_m_cyc(m_cyc), .i_m_stb(m_stb), .i_m_we(m_we),
        .i_m_adr(m_adr), .i_m_dat_w(m_dat_w), .i_m_sel(m_sel),
        .o_m_stall(m_stall), .o_m_ack(m_ack), .o_m_dat_r(m_dat_r), .o_m_err(m_err),
        .o_s_cyc(s_cyc), .o_s_stb(s_stb), .o_s_we(s_we),
        .o_s_adr(s_adr), .o_s_dat_w(s_dat_w), .o_s_sel(s_sel),
        .i_s_stall(s_stall), .i_s_ack(s_ack), .i_s_dat_r(s_dat_r), .i_s_err(s_err),
        .i_abort(i_abort), .o_grant_valid(o_grant_valid), .o_grant_id(o_grant_id)
    );

    integer err_cnt = 0;

    task check_eq(input [31:0] got, input [31:0] exp, input [255:0] msg);
        begin
            if (got !== exp) begin
                $display("FAIL @ %0t: %0s | got=0x%08h exp=0x%08h", $time, msg, got, exp);
                err_cnt = err_cnt + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        rst_sys_n = 1'b0;
        m_cyc = 0; m_stb = 0; m_we = 0; m_adr = 0; m_dat_w = 0; m_sel = 0;
        s_stall = 0; s_ack = 0; s_err = 0; s_dat_r = 32'hCAFE_BABE;
        i_abort = 0;

        repeat (4) @(posedge clk_sys);
        rst_sys_n = 1'b1;
        @(posedge clk_sys);

        // 1. Priority test: Master 6 and Master 2 request together -> Master 2 wins
        @(negedge clk_sys);
        m_cyc[6] = 1'b1; m_stb[6] = 1'b1; m_adr[6*32 +: 32] = 32'h0000_0060;
        m_cyc[2] = 1'b1; m_stb[2] = 1'b1; m_adr[2*32 +: 32] = 32'h0000_0020;
        @(posedge clk_sys); // Grant registered
        @(posedge clk_sys);
        check_eq(o_grant_valid, 1'b1, "grant_valid high");
        check_eq(o_grant_id, 3'd2, "Master 2 wins over Master 6");
        check_eq(m_stall[2], 1'b0, "Master 2 unstalled");
        check_eq(m_stall[6], 1'b1, "Master 6 stalled");

        // 2. No preemption: Master 0 requests while Master 2 holds cyc
        @(negedge clk_sys);
        m_cyc[0] = 1'b1; m_stb[0] = 1'b1; m_adr[0*32 +: 32] = 32'h0000_0000;
        @(posedge clk_sys);
        check_eq(o_grant_id, 3'd2, "Master 0 cannot preempt Master 2");
        check_eq(m_stall[0], 1'b1, "Master 0 stalled");

        // Release Master 2 -> Master 0 wins next
        @(negedge clk_sys);
        m_cyc[2] = 1'b0; m_stb[2] = 1'b0;
        @(posedge clk_sys);
        @(posedge clk_sys);
        check_eq(o_grant_id, 3'd0, "Master 0 wins after Master 2 drops cyc");

        // 3. Abort test
        @(negedge clk_sys);
        i_abort = 1'b1;
        #1;
        check_eq(m_err[0], 1'b1, "i_abort asserts m_err on granted master");
        @(posedge clk_sys);
        @(negedge clk_sys);
        i_abort = 1'b0;
        m_cyc[0] = 1'b0; m_stb[0] = 1'b0;
        m_cyc[6] = 1'b0; m_stb[6] = 1'b0;

        // Wait for o_ce high check
        while (!o_ce) @(posedge clk_sys);
        check_eq(o_ce, 1'b1, "o_ce sampling convention");

        if (err_cnt == 0) begin
            $display("=== wb_arbiter_7to1: PASS ===");
        end else begin
            $display("=== wb_arbiter_7to1: FAIL (%0d errors) ===", err_cnt);
            $fatal(1);
        end
        $finish;
    end
endmodule
