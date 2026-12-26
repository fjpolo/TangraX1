`timescale 1ns/1ps
`include "soc_config.vh"

module testbench;
    localparam NUM_SLAVES = 16;

    reg clk_sys = 1'b0;
    always #10 clk_sys = ~clk_sys;

    reg rst_sys_n;
    reg o_ce;

    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) o_ce <= 1'b0;
        else            o_ce <= ~o_ce;
    end

    reg         m_cyc, m_stb, m_we;
    reg  [31:0] m_adr, m_dat_w;
    reg  [3:0]  m_sel;
    wire        m_stall, m_ack, m_err;
    wire [31:0] m_dat_r;

    wire [NUM_SLAVES-1:0]    s_cyc, s_stb;
    wire                     s_we;
    wire [31:0]              s_adr, s_dat_w;
    wire [3:0]               s_sel;
    reg  [NUM_SLAVES-1:0]    s_stall, s_ack, s_err;
    reg  [NUM_SLAVES*32-1:0] s_dat_r;

    wb_decoder #(.NUM_SLAVES(NUM_SLAVES)) dut (
        .clk_sys(clk_sys), .rst_sys_n(rst_sys_n),
        .i_m_cyc(m_cyc), .i_m_stb(m_stb), .i_m_we(m_we),
        .i_m_adr(m_adr), .i_m_dat_w(m_dat_w), .i_m_sel(m_sel),
        .o_m_stall(m_stall), .o_m_ack(m_ack), .o_m_dat_r(m_dat_r), .o_m_err(m_err),
        .o_s_cyc(s_cyc), .o_s_stb(s_stb), .o_s_we(s_we),
        .o_s_adr(s_adr), .o_s_dat_w(s_dat_w), .o_s_sel(s_sel),
        .i_s_stall(s_stall), .i_s_ack(s_ack), .i_s_dat_r(s_dat_r), .i_s_err(s_err)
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

    task test_decode(input [31:0] adr, input [3:0] exp_slv);
        begin
            @(negedge clk_sys);
            m_cyc = 1'b1; m_stb = 1'b1; m_adr = adr; m_sel = 4'hF;
            #1;
            check_eq(s_cyc, (16'h1 << exp_slv), "s_cyc one-hot slave select");
            check_eq(s_stb, (16'h1 << exp_slv), "s_stb one-hot slave select");
            @(posedge clk_sys);
            @(negedge clk_sys);
            m_cyc = 1'b0; m_stb = 1'b0;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        rst_sys_n = 1'b0;
        m_cyc = 0; m_stb = 0; m_we = 0; m_adr = 0; m_dat_w = 0; m_sel = 0;
        s_stall = 0; s_ack = 0; s_err = 0; s_dat_r = 0;

        repeat (4) @(posedge clk_sys);
        rst_sys_n = 1'b1;

        test_decode(32'h0000_0000, 4'd0);  // BPMP ROM
        test_decode(32'h0001_0000, 4'd1);  // BPMP SRAM
        test_decode(32'h0010_0000, 4'd2);  // APE SRAM
        test_decode(32'h4000_0000, 4'd3);  // CRCR
        test_decode(32'h4000_0100, 4'd4);  // BUS_MON
        test_decode(32'h4001_0000, 4'd5);  // UART0
        test_decode(32'h8000_0000, 4'd15); // DDR3
        test_decode(32'h9FFF_FFFC, 4'd15); // DDR3 top

        // Unmapped >= 0xA000_0000 must assert wb_err and return 0xDEAD_BEEF
        @(negedge clk_sys);
        m_cyc = 1'b1; m_stb = 1'b1; m_adr = 32'hA000_0000;
        #1;
        check_eq(s_cyc, 16'd0, "No slave selected for unmapped >= 0xA000_0000");
        @(posedge clk_sys);
        #1;
        check_eq(m_err, 1'b1, "wb_err asserted for unmapped");
        check_eq(m_dat_r, 32'hDEAD_BEEF, "0xDEAD_BEEF returned for unmapped");
        @(negedge clk_sys);
        m_cyc = 1'b0; m_stb = 1'b0;

        while (!o_ce) @(posedge clk_sys);

        if (err_cnt == 0) begin
            $display("=== wb_decoder: PASS ===");
        end else begin
            $display("=== wb_decoder: FAIL (%0d errors) ===", err_cnt);
            $fatal(1);
        end
        $finish;
    end
endmodule
