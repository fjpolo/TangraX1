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

    wire                      bus_mon_irq;

    top #(
        .NUM_MASTERS(NUM_MASTERS),
        .NUM_SLAVES (NUM_SLAVES)
    ) dut (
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
        .o_bus_mon_irq (bus_mon_irq)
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

    task wb_single(
        input  [2:0]  mst,
        input         we,
        input  [31:0] adr,
        input  [31:0] wdata,
        output [31:0] rdata,
        output        got_err
    );
        reg done;
        reg accepted;
        begin
            done     = 1'b0;
            accepted = 1'b0;
            rdata    = 32'd0;
            got_err  = 1'b0;

            @(negedge clk_sys);
            m_cyc[mst]            = 1'b1;
            m_stb[mst]            = 1'b1;
            m_we[mst]             = we;
            m_adr[mst*32 +: 32]   = adr;
            m_dat_w[mst*32 +: 32] = wdata;
            m_sel[mst*4 +: 4]     = 4'hF;

            while (!done) begin
                @(posedge clk_sys);
                if (m_cyc[mst] && m_stb[mst] && !m_stall[mst] && !accepted) begin
                    accepted = 1'b1;
                    @(negedge clk_sys);
                    m_stb[mst] = 1'b0;
                end else if (m_ack[mst] || m_err[mst]) begin
                    rdata   = m_dat_r;
                    got_err = m_err[mst];
                    done    = 1'b1;
                end
            end

            @(negedge clk_sys);
            m_cyc[mst] = 1'b0;
            m_stb[mst] = 1'b0;
            m_we[mst]  = 1'b0;
        end
    endtask

    // Behavioral DDR3 slave (slave 15)
    reg [31:0] ddr_word;
    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) begin
            s_ack   <= {NUM_SLAVES{1'b0}};
            s_err   <= {NUM_SLAVES{1'b0}};
            s_dat_r <= {(NUM_SLAVES*32){1'b0}};
            ddr_word <= 32'd0;
        end else begin
            s_ack <= {NUM_SLAVES{1'b0}};
            s_err <= {NUM_SLAVES{1'b0}};
            if (s_cyc[15] && s_stb[15] && !s_stall[15]) begin
                s_ack[15] <= 1'b1;
                if (s_we) ddr_word <= s_dat_w;
                else      s_dat_r[15*32 +: 32] <= ddr_word;
            end
        end
    end

    reg [31:0] rdata;
    reg        got_err;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        rst_sys_n = 1'b0;
        m_cyc = 0; m_stb = 0; m_we = 0; m_adr = 0; m_dat_w = 0; m_sel = 0;
        s_stall = 0;

        repeat (4) @(posedge clk_sys);
        rst_sys_n = 1'b1;

        // 1. DDR3 write & read through top
        wb_single(3'd4, 1'b1, 32'h8000_0000, 32'hCAFE_1234, rdata, got_err);
        check_eq(got_err, 1'b0, "DDR3 write no err");
        wb_single(3'd4, 1'b0, 32'h8000_0000, 32'd0, rdata, got_err);
        check_eq(got_err, 1'b0, "DDR3 read no err");
        check_eq(rdata, 32'hCAFE_1234, "DDR3 readback match");

        // 2. Unmapped >= 0xA000_0000 -> wb_err + internal bus_health_latch capture
        wb_single(3'd5, 1'b0, 32'hA000_0004, 32'd0, rdata, got_err);
        check_eq(got_err, 1'b1, "Unmapped triggers wb_err");
        check_eq(rdata, 32'hDEAD_BEEF, "Unmapped returns 0xDEAD_BEEF");

        wb_single(3'd5, 1'b0, 32'h4000_010C, 32'd0, rdata, got_err);
        check_eq(rdata, 32'hA000_0004, "Internal Bus Health Latch captured ERR_ADR");

        // 3. Timeout + AUTO_ABORT_EN -> o_bus_mon_irq
        wb_single(3'd5, 1'b1, 32'h4000_0108, 32'd8, rdata, got_err);
        wb_single(3'd5, 1'b1, 32'h4000_0100, 32'h0F, rdata, got_err);
        s_stall[5] = 1'b1; // Hang UART0
        wb_single(3'd4, 1'b0, 32'h4001_0000, 32'd0, rdata, got_err);
        check_eq(got_err, 1'b1, "Timeout auto-aborts hanging slave");
        check_eq(bus_mon_irq, 1'b1, "o_bus_mon_irq asserted");
        s_stall[5] = 1'b0;

        wb_single(3'd5, 1'b1, 32'h4000_0104, 32'h03, rdata, got_err);
        @(posedge clk_sys);
        check_eq(bus_mon_irq, 1'b0, "o_bus_mon_irq cleared after W1C");

        while (!o_ce) @(posedge clk_sys);

        if (err_cnt == 0) begin
            $display("=== top: PASS ===");
        end else begin
            $display("=== top: FAIL (%0d errors) ===", err_cnt);
            $fatal(1);
        end
        $finish;
    end
endmodule
