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
