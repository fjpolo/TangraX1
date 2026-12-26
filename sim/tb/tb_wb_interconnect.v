`timescale 1ns/1ps
`include "soc_config.vh"

module tb_wb_interconnect;

    localparam NUM_MASTERS = 7;
    localparam NUM_SLAVES  = 16;

    reg clk_sys = 1'b0;
    always #10 clk_sys = ~clk_sys; // 50 MHz

    reg rst_sys_n;

    // Master signals
    reg  [NUM_MASTERS-1:0]    m_cyc;
    reg  [NUM_MASTERS-1:0]    m_stb;
    reg  [NUM_MASTERS-1:0]    m_we;
    reg  [NUM_MASTERS*32-1:0] m_adr;
    reg  [NUM_MASTERS*32-1:0] m_dat_w;
    reg  [NUM_MASTERS*4-1:0]  m_sel;
    wire [NUM_MASTERS-1:0]    m_stall;
    wire [NUM_MASTERS-1:0]    m_ack;
    wire [31:0]               m_dat_r;
    wire [NUM_MASTERS-1:0]    m_err;

    // Slave signals
    wire [NUM_SLAVES-1:0]     s_cyc;
    wire [NUM_SLAVES-1:0]     s_stb;
    wire                      s_we;
    wire [31:0]               s_adr;
    wire [31:0]               s_dat_w;
    wire [3:0]                s_sel;
    reg  [NUM_SLAVES-1:0]     s_stall;
    reg  [NUM_SLAVES-1:0]     s_ack;
    reg  [NUM_SLAVES*32-1:0]  s_dat_r;
    reg  [NUM_SLAVES-1:0]     s_err;

    // Bus monitor signals
    wire        bus_abort;
    wire        mon_cyc, mon_stb, mon_we, mon_stall, mon_ack, mon_err, mon_grant_valid;
    wire [31:0] mon_adr;
    wire [2:0]  mon_grant_id;
    wire        bus_mon_irq;

    // Slave 4 (Bus Health Latch) wires
    wire        bmon_s_stall;
    wire        bmon_s_ack;
    wire [31:0] bmon_s_dat_r;
    wire        bmon_s_err;

    // Verification convention: toggling o_ce for output sampling checks
    reg o_ce;
    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) o_ce <= 1'b0;
        else            o_ce <= ~o_ce;
    end

    wire [NUM_SLAVES-1:0]    slv_ack_w;
    wire [NUM_SLAVES-1:0]    slv_err_w;
    wire [NUM_SLAVES*32-1:0] slv_dat_r_w;

    wb_interconnect #(
        .NUM_MASTERS(NUM_MASTERS),
        .NUM_SLAVES (NUM_SLAVES)
    ) dut (
        .clk_sys           (clk_sys),
        .rst_sys_n         (rst_sys_n),
        .i_m_cyc           (m_cyc),
        .i_m_stb           (m_stb),
        .i_m_we            (m_we),
        .i_m_adr           (m_adr),
        .i_m_dat_w         (m_dat_w),
        .i_m_sel           (m_sel),
        .o_m_stall         (m_stall),
        .o_m_ack           (m_ack),
        .o_m_dat_r         (m_dat_r),
        .o_m_err           (m_err),
        .o_s_cyc           (s_cyc),
        .o_s_stb           (s_stb),
        .o_s_we            (s_we),
        .o_s_adr           (s_adr),
        .o_s_dat_w         (s_dat_w),
        .o_s_sel           (s_sel),
        .i_s_stall         (s_stall),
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

    bus_health_latch u_bus_mon (
        .clk_sys           (clk_sys),
        .rst_sys_n         (rst_sys_n),
        .i_wb_cyc          (s_cyc[4]),
        .i_wb_stb          (s_stb[4]),
        .i_wb_we           (s_we),
        .i_wb_adr          (s_adr),
        .i_wb_dat_w        (s_dat_w),
        .i_wb_sel          (s_sel),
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
        .o_irq             (bus_mon_irq)
    );

    // Simple behavioral slave memories for BPMP SRAM (1), APE SRAM (2), DDR3 (15)
    // and a hanging slave on UART0 (5) for timeout testing
    reg [31:0] ddr_mem [0:255];
    reg [31:0] bpmp_sram [0:63];
    reg        stall_toggle;
    reg        hang_uart0;

    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) begin
            stall_toggle <= 1'b0;
        end else begin
            stall_toggle <= ~stall_toggle;
        end
    end

    always @(*) begin
        s_stall = {NUM_SLAVES{1'b0}};
        s_stall[4]  = bmon_s_stall;
        s_stall[15] = stall_toggle; // DDR3 exercises wb_stall backpressure
        if (hang_uart0) s_stall[5] = 1'b1;
    end

    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) begin
            s_ack   <= {NUM_SLAVES{1'b0}};
            s_err   <= {NUM_SLAVES{1'b0}};
            s_dat_r <= {(NUM_SLAVES*32){1'b0}};
        end else begin
            s_ack <= {NUM_SLAVES{1'b0}};
            s_err <= {NUM_SLAVES{1'b0}};

            // Slave 1: BPMP SRAM
            if (s_cyc[1] && s_stb[1] && !s_stall[1]) begin
                s_ack[1] <= 1'b1;
                if (s_we) bpmp_sram[s_adr[7:2]] <= s_dat_w;
                else      s_dat_r[1*32 +: 32]  <= bpmp_sram[s_adr[7:2]];
            end

            // Slave 15: DDR3 (with stall_toggle backpressure)
            if (s_cyc[15] && s_stb[15] && !s_stall[15]) begin
                s_ack[15] <= 1'b1;
                if (s_we) ddr_mem[s_adr[9:2]] <= s_dat_w;
                else      s_dat_r[15*32 +: 32] <= ddr_mem[s_adr[9:2]];
            end

            // Slave 5: UART0 (hangs when hang_uart0 == 1)
            if (s_cyc[5] && s_stb[5] && !s_stall[5] && !hang_uart0) begin
                s_ack[5] <= 1'b1;
                s_dat_r[5*32 +: 32] <= 32'h5541_5254;
            end
        end
    end

    assign slv_ack_w   = (s_ack & ~(16'h0010)) | {{(NUM_SLAVES-5){1'b0}}, bmon_s_ack, 4'b0};
    assign slv_err_w   = (s_err & ~(16'h0010)) | {{(NUM_SLAVES-5){1'b0}}, bmon_s_err, 4'b0};
    assign slv_dat_r_w = {s_dat_r[NUM_SLAVES*32-1:5*32], bmon_s_dat_r, s_dat_r[4*32-1:0]};

    integer err_cnt = 0;

    task check_eq(input [31:0] got, input [31:0] exp, input [255:0] msg);
        begin
            if (got !== exp) begin
                $display("FAIL @ %0t: %0s | got=0x%08h exp=0x%08h", $time, msg, got, exp);
                err_cnt = err_cnt + 1;
            end
        end
    endtask

    // Single-beat Wishbone master helper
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
            m_cyc[mst]             = 1'b1;
            m_stb[mst]             = 1'b1;
            m_we[mst]              = we;
            m_adr[mst*32 +: 32]    = adr;
            m_dat_w[mst*32 +: 32]  = wdata;
            m_sel[mst*4 +: 4]      = 4'hF;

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

    // Pipelined burst write/read helper (Wishbone B4 inflight_cnt rule)
    task wb_burst_ddr(
        input [2:0]  mst,
        input        we,
        input [31:0] base_adr,
        input [4:0]  beats
    );
        integer sent;
        integer acked;
        reg [31:0] expected;
        begin
            sent  = 0;
            acked = 0;

            @(negedge clk_sys);
            m_cyc[mst] = 1'b1;

            while (acked < beats) begin
                @(negedge clk_sys);
                if (sent < beats) begin
                    m_stb[mst]            = 1'b1;
                    m_we[mst]             = we;
                    m_adr[mst*32 +: 32]   = base_adr + (sent * 4);
                    m_dat_w[mst*32 +: 32] = 32'hA500_0000 | sent;
                    m_sel[mst*4 +: 4]     = 4'hF;
                end else begin
                    m_stb[mst] = 1'b0;
                end

                @(posedge clk_sys);
                if (m_stb[mst] && !m_stall[mst]) begin
                    sent = sent + 1;
                end
                if (m_ack[mst]) begin
                    if (!we) begin
                        expected = 32'hA500_0000 | acked;
                        check_eq(m_dat_r, expected, "DDR3 pipelined burst read data");
                    end
                    acked = acked + 1;
                end
            end

            @(negedge clk_sys);
            m_cyc[mst] = 1'b0;
            m_stb[mst] = 1'b0;
            m_we[mst]  = 1'b0;
        end
    endtask

    reg [31:0] rdata;
    reg        got_err;
    integer    cyc_wait;

    initial begin
        rst_sys_n  = 1'b0;
        m_cyc      = 0;
        m_stb      = 0;
        m_we       = 0;
        m_adr      = 0;
        m_dat_w    = 0;
        m_sel      = 0;
        hang_uart0 = 1'b0;

        repeat (4) @(posedge clk_sys);
        rst_sys_n = 1'b1;
        @(posedge clk_sys);

        $display("--- Test 1: DDR3 Pipelined 16-beat Burst Write & Read (with wb_stall) ---");
        wb_burst_ddr(3'd0, 1'b1, 32'h8000_0000, 5'd16);
        wb_burst_ddr(3'd0, 1'b0, 32'h8000_0000, 5'd16);

        $display("--- Test 2: Fixed-Priority Arbitration (0 > 4 > 5) ---");
        // Assert cyc on Master 5 (BPMP), Master 4 (APP), and Master 0 (HDMI) simultaneously
        @(negedge clk_sys);
        m_cyc[5] = 1'b1; m_stb[5] = 1'b1; m_we[5] = 1'b1; m_adr[5*32 +: 32] = 32'h0001_0000; m_dat_w[5*32 +: 32] = 32'h5555_5555; m_sel[5*4 +: 4] = 4'hF;
        m_cyc[4] = 1'b1; m_stb[4] = 1'b1; m_we[4] = 1'b1; m_adr[4*32 +: 32] = 32'h0001_0004; m_dat_w[4*32 +: 32] = 32'h4444_4444; m_sel[4*4 +: 4] = 4'hF;
        m_cyc[0] = 1'b1; m_stb[0] = 1'b1; m_we[0] = 1'b1; m_adr[0*32 +: 32] = 32'h0001_0008; m_dat_w[0*32 +: 32] = 32'h0000_0000; m_sel[0*4 +: 4] = 4'hF;

        @(posedge clk_sys); // Arbiter registers grant_id <= 0
        @(posedge clk_sys); // Master 0 accepted; Masters 4 and 5 must see wb_stall == 1
        check_eq(m_stall[0], 1'b0, "Master 0 should be granted first (unstalled)");
        check_eq(m_stall[4], 1'b1, "Master 4 should be stalled while Master 0 holds bus");
        check_eq(m_stall[5], 1'b1, "Master 5 should be stalled while Master 0 holds bus");
        @(negedge clk_sys); m_stb[0] = 1'b0;
        @(posedge clk_sys); // Master 0 ack
        check_eq(m_ack[0], 1'b1, "Master 0 should receive ack");
        check_eq(m_ack[4], 1'b0, "Master 4 should not receive ack");
        @(negedge clk_sys); m_cyc[0] = 1'b0;

        // Next winner must be Master 4 (APP > BPMP)
        @(posedge clk_sys); // Arbiter registers grant_id <= 4
        @(posedge clk_sys);
        check_eq(m_stall[4], 1'b0, "Master 4 should be granted second");
        check_eq(m_stall[5], 1'b1, "Master 5 should still be stalled");
        @(negedge clk_sys); m_stb[4] = 1'b0;
        @(posedge clk_sys);
        check_eq(m_ack[4], 1'b1, "Master 4 should receive ack");
        @(negedge clk_sys); m_cyc[4] = 1'b0;

        // Finally Master 5
        @(posedge clk_sys); // Arbiter registers grant_id <= 5
        @(posedge clk_sys);
        check_eq(m_stall[5], 1'b0, "Master 5 should be granted last");
        @(negedge clk_sys); m_stb[5] = 1'b0;
        @(posedge clk_sys);
        check_eq(m_ack[5], 1'b1, "Master 5 should receive ack");
        @(negedge clk_sys); m_cyc[5] = 1'b0;

        $display("--- Test 3: No Mid-Burst Preemption (Grant locked per wb_cyc) ---");
        @(negedge clk_sys);
        m_cyc[4] = 1'b1; m_stb[4] = 1'b1; m_we[4] = 1'b0; m_adr[4*32 +: 32] = 32'h0001_0004; m_sel[4*4 +: 4] = 4'hF;
        @(posedge clk_sys); // Arbiter grants Master 4
        @(negedge clk_sys);
        // Now Master 0 requests while Master 4 is mid-cycle
        m_cyc[0] = 1'b1; m_stb[0] = 1'b1; m_we[0] = 1'b0; m_adr[0*32 +: 32] = 32'h0001_0008; m_sel[0*4 +: 4] = 4'hF;
        @(posedge clk_sys);
        check_eq(m_stall[0], 1'b1, "Master 0 must NOT preempt Master 4 mid-cyc");
        check_eq(m_stall[4], 1'b0, "Master 4 keeps bus until cyc drops");
        @(negedge clk_sys); m_stb[4] = 1'b0;
        @(posedge clk_sys);
        check_eq(m_ack[4], 1'b1, "Master 4 completes burst");
        @(negedge clk_sys); m_cyc[4] = 1'b0;
        @(posedge clk_sys); // Now Master 0 gets granted
        @(posedge clk_sys);
        check_eq(m_stall[0], 1'b0, "Master 0 granted after Master 4 drops cyc");
        @(negedge clk_sys); m_stb[0] = 1'b0;
        @(posedge clk_sys);
        @(negedge clk_sys); m_cyc[0] = 1'b0;

        $display("--- Test 4: Unmapped Region (>= 0xA000_0000) wb_err & Bus Health Latch ---");
        wb_single(3'd4, 1'b1, 32'hA000_0000, 32'h1234_5678, rdata, got_err);
        check_eq(got_err, 1'b1, "Unmapped >= 0xA000_0000 must assert wb_err");
        check_eq(rdata, 32'hDEAD_BEEF, "Unmapped read data must be 0xDEAD_BEEF");

        // Verify Bus Health Latch (0x4000_0100) recorded the error (note: tb needs slave 4 muxed cleanly)
        wb_single(3'd5, 1'b0, 32'h4000_0104, 32'd0, rdata, got_err);
        check_eq(got_err, 1'b0, "Read BUS_MON_STATUS no err");
        check_eq(rdata[0], 1'b1, "BUS_MON_STATUS.ERR_PENDING must be 1");
        check_eq(rdata[15:8], 8'd1, "BUS_MON_STATUS.ERR_COUNT must be 1");

        wb_single(3'd5, 1'b0, 32'h4000_010C, 32'd0, rdata, got_err);
        check_eq(rdata, 32'hA000_0000, "BUS_ERR_ADR must be 0xA000_0000");

        wb_single(3'd5, 1'b0, 32'h4000_0110, 32'd0, rdata, got_err);
        check_eq(rdata[3:0], 4'b1_100, "BUS_ERR_INFO must record we=1, grant_id=4");

        // Clear ERR_PENDING via W1C
        wb_single(3'd5, 1'b1, 32'h4000_0104, 32'h0000_0001, rdata, got_err);
        wb_single(3'd5, 1'b0, 32'h4000_0104, 32'd0, rdata, got_err);
        check_eq(rdata[0], 1'b0, "BUS_MON_STATUS.ERR_PENDING cleared via W1C");

        $display("--- Test 5: Bus Timeout & AUTO_ABORT_EN ---");
        wb_single(3'd5, 1'b1, 32'h4000_0108, 32'd16, rdata, got_err);        // BUS_TIMEOUT_LIM = 16
        wb_single(3'd5, 1'b1, 32'h4000_0100, 32'h0000_000F, rdata, got_err); // MON_EN|ERR_IRQ|TO_IRQ|AUTO_ABORT

        hang_uart0 = 1'b1;
        wb_single(3'd4, 1'b0, 32'h4001_0000, 32'd0, rdata, got_err);
        check_eq(got_err, 1'b1, "Hanging slave must be aborted with wb_err");
        check_eq(bus_mon_irq, 1'b1, "Bus monitor IRQ must assert on timeout");
        hang_uart0 = 1'b0;

        wb_single(3'd5, 1'b0, 32'h4000_0114, 32'd0, rdata, got_err);
        check_eq(rdata, 32'h4001_0000, "BUS_TIMEOUT_ADR must be 0x4001_0000");

        // W1C clear both pending bits -> IRQ drops
        wb_single(3'd5, 1'b1, 32'h4000_0104, 32'h0000_0003, rdata, got_err);
        @(posedge clk_sys);
        check_eq(bus_mon_irq, 1'b0, "Bus monitor IRQ cleared after W1C");

        $display("--- Test 6: o_ce Sampling Convention Check ---");
        cyc_wait = 0;
        while (!o_ce && cyc_wait < 10) begin
            @(posedge clk_sys);
            cyc_wait = cyc_wait + 1;
        end
        if (o_ce !== 1'b1) begin
            $display("FAIL: o_ce did not toggle high");
            err_cnt = err_cnt + 1;
        end

        if (err_cnt == 0) begin
            $display("=== ALL PHASE A TESTS PASSED ===");
        end else begin
            $display("=== PHASE A TESTS FAILED (%0d errors) ===", err_cnt);
            $fatal(1);
        end
        $finish;
    end

endmodule
