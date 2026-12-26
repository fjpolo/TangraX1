// 0x4000_0100 — Bus Health / Deadlock Latch
// Resets ONLY on rst_sys_n (isolated from CRCR core resets & ndmreset).
`include "soc_config.vh"

module bus_health_latch (
    input  wire        clk_sys,
    input  wire        rst_sys_n,

    // Wishbone B4 Pipelined Slave Interface (0x4000_0100 - 0x4000_01FF)
    input  wire        i_wb_cyc,
    input  wire        i_wb_stb,
    input  wire        i_wb_we,
    input  wire [31:0] i_wb_adr,
    input  wire [31:0] i_wb_dat_w,
    input  wire [3:0]  i_wb_sel,
    output wire        o_wb_stall,
    output reg         o_wb_ack,
    output reg  [31:0] o_wb_dat_r,
    output wire        o_wb_err,

    // Bus Monitor tap from wb_interconnect
    input  wire        i_mon_cyc,
    input  wire        i_mon_stb,
    input  wire        i_mon_we,
    input  wire [31:0] i_mon_adr,
    input  wire        i_mon_stall,
    input  wire        i_mon_ack,
    input  wire        i_mon_err,
    input  wire        i_mon_grant_valid,
    input  wire [2:0]  i_mon_grant_id,

    // Auto-abort & IRQ outputs
    output reg         o_bus_abort,
    output wire        o_irq
);

    assign o_wb_stall = 1'b0;
    assign o_wb_err   = 1'b0;

    // Control register bits
    reg        mon_en;
    reg        err_irq_en;
    reg        timeout_irq_en;
    reg        auto_abort_en;

    // Status registers
    reg        err_pending;
    reg        timeout_pending;
    reg [7:0]  err_count;

    // Config & Latched Info
    reg [15:0] timeout_lim;
    reg [31:0] err_adr;
    reg [3:0]  err_info;      // [3]=wb_we, [2:0]=grant_id
    reg [31:0] timeout_adr;
    reg [6:0]  timeout_info;  // [6]=stall,[5]=stb,[4]=cyc,[3]=we,[2:0]=grant_id
    reg [3:0]  last_grant;    // [3]=grant_valid, [2:0]=grant_id

    // Internal tracking for pipelined bus transactions
    reg [15:0] timeout_cnt;
    reg [31:0] lat_adr;
    reg        lat_we;
    reg [2:0]  lat_grant_id;

    assign o_irq = (err_pending & err_irq_en) | (timeout_pending & timeout_irq_en);

    wire wb_req = i_wb_cyc && i_wb_stb && !o_wb_stall;

    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) begin
            mon_en          <= 1'b1;
            err_irq_en      <= 1'b0;
            timeout_irq_en  <= 1'b0;
            auto_abort_en   <= 1'b0;

            err_pending     <= 1'b0;
            timeout_pending <= 1'b0;
            err_count       <= 8'd0;

            timeout_lim     <= 16'd1024;
            err_adr         <= 32'd0;
            err_info        <= 4'd0;
            timeout_adr     <= 32'd0;
            timeout_info    <= 7'd0;
            last_grant      <= 4'd0;

            timeout_cnt     <= 16'd0;
            lat_adr         <= 32'd0;
            lat_we          <= 1'b0;
            lat_grant_id    <= 3'd0;

            o_bus_abort     <= 1'b0;
            o_wb_ack        <= 1'b0;
            o_wb_dat_r      <= 32'd0;
        end else begin
            o_bus_abort <= 1'b0;
            o_wb_ack    <= 1'b0;

            // Track last active grant
            if (i_mon_grant_valid) begin
                last_grant <= {1'b1, i_mon_grant_id};
            end else begin
                last_grant[3] <= 1'b0;
            end

            // Track active transaction address/direction
            if (i_mon_cyc && i_mon_stb) begin
                lat_adr      <= i_mon_adr;
                lat_we       <= i_mon_we;
                lat_grant_id <= i_mon_grant_id;
            end

            // Bus Monitor logic
            if (mon_en) begin
                // Error capture
                if (i_mon_err) begin
                    err_pending <= 1'b1;
                    err_adr     <= lat_adr;
                    err_info    <= {lat_we, lat_grant_id};
                    if (err_count != 8'hFF) begin
                        err_count <= err_count + 8'd1;
                    end
                end

                // Timeout / deadlock detection
                if (!i_mon_cyc || i_mon_ack || i_mon_err) begin
                    timeout_cnt <= 16'd0;
                end else if (timeout_lim != 16'd0) begin
                    if (timeout_cnt >= timeout_lim - 16'd1) begin
                        timeout_pending <= 1'b1;
                        timeout_adr     <= (i_mon_stb) ? i_mon_adr : lat_adr;
                        timeout_info    <= {i_mon_stall, i_mon_stb, i_mon_cyc,
                                            (i_mon_stb ? i_mon_we : lat_we), i_mon_grant_id};
                        timeout_cnt     <= 16'd0;
                        if (auto_abort_en) begin
                            o_bus_abort <= 1'b1;
                        end
                    end else begin
                        timeout_cnt <= timeout_cnt + 16'd1;
                    end
                end
            end else begin
                timeout_cnt <= 16'd0;
            end

            // Wishbone Register Access (overrides monitor status on W1C)
            if (wb_req) begin
                o_wb_ack <= 1'b1;
                case (i_wb_adr[4:2])
                    3'd0: begin // +0x00 BUS_MON_CTRL
                        if (i_wb_we) begin
                            if (i_wb_sel[0]) begin
                                mon_en         <= i_wb_dat_w[0];
                                err_irq_en     <= i_wb_dat_w[1];
                                timeout_irq_en <= i_wb_dat_w[2];
                                auto_abort_en  <= i_wb_dat_w[3];
                            end
                        end else begin
                            o_wb_dat_r <= {28'd0, auto_abort_en, timeout_irq_en, err_irq_en, mon_en};
                        end
                    end
                    3'd1: begin // +0x04 BUS_MON_STATUS (R/W1C)
                        if (i_wb_we) begin
                            if (i_wb_sel[0]) begin
                                if (i_wb_dat_w[0]) err_pending     <= 1'b0;
                                if (i_wb_dat_w[1]) timeout_pending <= 1'b0;
                            end
                        end else begin
                            o_wb_dat_r <= {16'd0, err_count, 6'd0, timeout_pending, err_pending};
                        end
                    end
                    3'd2: begin // +0x08 BUS_TIMEOUT_LIM
                        if (i_wb_we) begin
                            if (i_wb_sel[0]) timeout_lim[7:0]  <= i_wb_dat_w[7:0];
                            if (i_wb_sel[1]) timeout_lim[15:8] <= i_wb_dat_w[15:8];
                        end else begin
                            o_wb_dat_r <= {16'd0, timeout_lim};
                        end
                    end
                    3'd3: begin // +0x0C ERR_ADR
                        if (!i_wb_we) o_wb_dat_r <= err_adr;
                    end
                    3'd4: begin // +0x10 ERR_INFO
                        if (!i_wb_we) o_wb_dat_r <= {28'd0, err_info};
                    end
                    3'd5: begin // +0x14 TIMEOUT_ADR
                        if (!i_wb_we) o_wb_dat_r <= timeout_adr;
                    end
                    3'd6: begin // +0x18 TIMEOUT_INFO
                        if (!i_wb_we) o_wb_dat_r <= {25'd0, timeout_info};
                    end
                    3'd7: begin // +0x1C LAST_GRANT
                        if (!i_wb_we) o_wb_dat_r <= {28'd0, last_grant};
                    end
                    default: o_wb_dat_r <= 32'd0;
                endcase
            end
        end
    end

`ifdef FORMAL
`define ASSERT assert
`ifdef BUS_HEALTH_LATCH
`define ASSUME assume
`else
`define ASSUME assert
`endif

    reg f_past_valid;
    initial f_past_valid = 1'b0;
    always @(posedge clk_sys)
        f_past_valid <= 1'b1;

    // Reset
    always @(posedge clk_sys) begin
        if (!f_past_valid)
            `ASSUME(!rst_sys_n);
    end

    // Contract & Induction
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            `ASSERT(!o_wb_stall);
            `ASSERT(!o_wb_err);
            `ASSERT(o_irq == ((err_pending & err_irq_en) | (timeout_pending & timeout_irq_en)));

            // Reset defaults
            if (f_past_valid && !$past(rst_sys_n)) begin
                `ASSERT(timeout_lim == 16'd1024);
                `ASSERT(!err_pending);
                `ASSERT(!timeout_pending);
                `ASSERT(!o_irq);
            end
        end
    end

    // Cover
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            cover(o_bus_abort);
            cover(o_irq);
        end
    end

`endif
endmodule

