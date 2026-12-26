`timescale 1ns/1ps
`include "soc_config.vh"

module testbench;
    reg clk_sys = 1'b0;
    always #10 clk_sys = ~clk_sys;

    reg rst_sys_n;
    reg o_ce;

    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) o_ce <= 1'b0;
        else            o_ce <= ~o_ce;
    end

    reg         wb_cyc, wb_stb, wb_we;
    reg  [31:0] wb_adr, wb_dat_w;
    reg  [3:0]  wb_sel;
    wire        wb_stall, wb_ack, wb_err;
    wire [31:0] wb_dat_r;

    reg         mon_cyc, mon_stb, mon_we, mon_stall, mon_ack, mon_err, mon_grant_valid;
    reg  [31:0] mon_adr;
    reg  [2:0]  mon_grant_id;

    wire        bus_abort, irq;

    bus_health_latch dut (
        .clk_sys(clk_sys), .rst_sys_n(rst_sys_n),
        .i_wb_cyc(wb_cyc), .i_wb_stb(wb_stb), .i_wb_we(wb_we),
        .i_wb_adr(wb_adr), .i_wb_dat_w(wb_dat_w), .i_wb_sel(wb_sel),
        .o_wb_stall(wb_stall), .o_wb_ack(wb_ack), .o_wb_dat_r(wb_dat_r), .o_wb_err(wb_err),
        .i_mon_cyc(mon_cyc), .i_mon_stb(mon_stb), .i_mon_we(mon_we),
        .i_mon_adr(mon_adr), .i_mon_stall(mon_stall), .i_mon_ack(mon_ack),
        .i_mon_err(mon_err), .i_mon_grant_valid(mon_grant_valid), .i_mon_grant_id(mon_grant_id),
        .o_bus_abort(bus_abort), .o_irq(irq)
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

    task reg_rw(input we, input [31:0] adr, input [31:0] wdat, output [31:0] rdat);
        begin
            @(negedge clk_sys);
            wb_cyc = 1'b1; wb_stb = 1'b1; wb_we = we; wb_adr = adr; wb_dat_w = wdat; wb_sel = 4'hF;
            @(posedge clk_sys);
            @(negedge clk_sys);
            wb_cyc = 1'b0; wb_stb = 1'b0; wb_we = 1'b0;
            rdat = wb_dat_r;
        end
    endtask

    reg [31:0] rdat;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        rst_sys_n = 1'b0;
        wb_cyc = 0; wb_stb = 0; wb_we = 0; wb_adr = 0; wb_dat_w = 0; wb_sel = 0;
        mon_cyc = 0; mon_stb = 0; mon_we = 0; mon_adr = 0;
        mon_stall = 0; mon_ack = 0; mon_err = 0; mon_grant_valid = 0; mon_grant_id = 0;

        repeat (4) @(posedge clk_sys);
        rst_sys_n = 1'b1;

        // Check default BUS_TIMEOUT_LIM == 1024
        reg_rw(1'b0, 32'h4000_0108, 32'd0, rdat);
        check_eq(rdat, 32'd1024, "Default BUS_TIMEOUT_LIM == 1024");

        // Set timeout = 8, enable IRQs + AUTO_ABORT_EN
        reg_rw(1'b1, 32'h4000_0108, 32'd8, rdat);
        reg_rw(1'b1, 32'h4000_0100, 32'h0F, rdat);

        // Simulate hanging bus transaction from grant_id=3
        @(negedge clk_sys);
        mon_cyc = 1'b1; mon_stb = 1'b1; mon_we = 1'b1;
        mon_adr = 32'h4001_0000; mon_grant_valid = 1'b1; mon_grant_id = 3'd3;
        repeat (8) @(posedge clk_sys);
        #1;
        check_eq(irq, 1'b1, "IRQ asserted after timeout");
        check_eq(bus_abort, 1'b1, "o_bus_abort pulsed after timeout");

        @(negedge clk_sys);
        mon_cyc = 1'b0; mon_stb = 1'b0; mon_grant_valid = 1'b0;

        // Read TIMEOUT_ADR and W1C clear
        reg_rw(1'b0, 32'h4000_0114, 32'd0, rdat);
        check_eq(rdat, 32'h4001_0000, "TIMEOUT_ADR latched");

        reg_rw(1'b1, 32'h4000_0104, 32'h02, rdat);
        @(posedge clk_sys);
        check_eq(irq, 1'b0, "IRQ cleared after W1C");

        while (!o_ce) @(posedge clk_sys);

        if (err_cnt == 0) begin
            $display("=== bus_health_latch: PASS ===");
        end else begin
            $display("=== bus_health_latch: FAIL (%0d errors) ===", err_cnt);
            $fatal(1);
        end
        $finish;
    end
endmodule
