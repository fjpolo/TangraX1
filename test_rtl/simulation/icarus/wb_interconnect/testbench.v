`timescale 1ns/1ps
`include "soc_config.vh"

module testbench;
    localparam NUM_MASTERS = 7;
    localparam NUM_SLAVES  = 16;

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

    wire [NUM_SLAVES-1:0]     s_cyc, s_stb;
    wire                      s_we;
    wire [31:0]               s_adr, s_dat_w;
    wire [3:0]                s_sel;
    reg  [NUM_SLAVES-1:0]     s_stall, s_ack, s_err;
    reg  [NUM_SLAVES*32-1:0]  s_dat_r;

    reg                       bus_abort;
    wire                      mon_cyc, mon_stb, mon_we, mon_stall, mon_ack, mon_err, mon_grant_valid;
    wire [31:0]               mon_adr;
    wire [2:0]                mon_grant_id;

    wb_interconnect #(
        .NUM_MASTERS(NUM_MASTERS),
        .NUM_SLAVES (NUM_SLAVES)
    ) dut (
        .clk_sys(clk_sys), .rst_sys_n(rst_sys_n),
        .i_m_cyc(m_cyc), .i_m_stb(m_stb), .i_m_we(m_we),
        .i_m_adr(m_adr), .i_m_dat_w(m_dat_w), .i_m_sel(m_sel),
        .o_m_stall(m_stall), .o_m_ack(m_ack), .o_m_dat_r(m_dat_r), .o_m_err(m_err),
        .o_s_cyc(s_cyc), .o_s_stb(s_stb), .o_s_we(s_we),
        .o_s_adr(s_adr), .o_s_dat_w(s_dat_w), .o_s_sel(s_sel),
        .i_s_stall(s_stall), .i_s_ack(s_ack), .i_s_dat_r(s_dat_r), .i_s_err(s_err),
        .i_bus_abort(bus_abort),
        .o_mon_cyc(mon_cyc), .o_mon_stb(mon_stb), .o_mon_we(mon_we), .o_mon_adr(mon_adr),
        .o_mon_stall(mon_stall), .o_mon_ack(mon_ack), .o_mon_err(mon_err),
        .o_mon_grant_valid(mon_grant_valid), .o_mon_grant_id(mon_grant_id)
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
        s_stall = 0; s_ack = 0; s_err = 0; s_dat_r = 0;
        bus_abort = 0;

        repeat (4) @(posedge clk_sys);
        rst_sys_n = 1'b1;

        // 1. Master 4 writes to DDR3 (slave 15) while Master 5 also requests
        @(negedge clk_sys);
        m_cyc[5] = 1'b1; m_stb[5] = 1'b1; m_adr[5*32 +: 32] = 32'h0001_0000; m_sel[5*4 +: 4] = 4'hF;
        m_cyc[4] = 1'b1; m_stb[4] = 1'b1; m_we[4] = 1'b1; m_adr[4*32 +: 32] = 32'h8000_0000;
        m_dat_w[4*32 +: 32] = 32'h1234_5678; m_sel[4*4 +: 4] = 4'hF;

        @(posedge clk_sys); // Arbiter registers grant_id <= 4
        #1;
        check_eq(mon_grant_valid, 1'b1, "Master 4 granted");
        check_eq(mon_grant_id, 3'd4, "Master 4 wins over Master 5");
        check_eq(s_cyc, 16'h8000, "DDR3 slave 15 selected");
        check_eq(s_adr, 32'h8000_0000, "s_adr forwarded");

        @(posedge clk_sys); // Decoder accepts beat & registers active_slave <= 15
        @(negedge clk_sys);
        m_stb[4] = 1'b0;
        s_ack[15] = 1'b1;
        #1;
        check_eq(m_ack[4], 1'b1, "Ack routed to Master 4");
        check_eq(m_ack[5], 1'b0, "Master 5 does not see ack");

        @(negedge clk_sys);
        s_ack[15] = 1'b0;
        m_cyc[4] = 1'b0;
        m_cyc[5] = 1'b0; m_stb[5] = 1'b0;

        // 2. Unmapped >= 0xA000_0000 returns wb_err + 0xDEAD_BEEF
        @(negedge clk_sys);
        m_cyc[0] = 1'b1; m_stb[0] = 1'b1; m_adr[0*32 +: 32] = 32'hB000_0000; m_sel[0*4 +: 4] = 4'hF;
        @(posedge clk_sys); // Grant registered
        @(posedge clk_sys); // Beat accepted -> unmapped_err_r <= 1
        #1;
        check_eq(m_err[0], 1'b1, "Unmapped address asserts m_err");
        check_eq(m_dat_r, 32'hDEAD_BEEF, "Unmapped address returns 0xDEAD_BEEF");
        @(negedge clk_sys); m_stb[0] = 1'b0;

        @(negedge clk_sys); m_cyc[0] = 1'b0;
        while (!o_ce) @(posedge clk_sys);

        if (err_cnt == 0) begin
            $display("=== wb_interconnect: PASS ===");
        end else begin
            $display("=== wb_interconnect: FAIL (%0d errors) ===", err_cnt);
            $fatal(1);
        end
        $finish;
    end
endmodule
