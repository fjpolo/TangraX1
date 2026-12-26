`ifdef FORMAL
`define ASSERT assert
`ifdef WB_ARBITER_7TO1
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

    reg prev_grant_held;
    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n)
            prev_grant_held <= 1'b0;
        else
            prev_grant_held <= grant_active && i_m_cyc[grant_id] && !i_abort;
    end

    // Contract & Induction
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            // Grant ID within range
            `ASSERT(o_grant_id < NUM_MASTERS);

            // At most one master receives ack or err
            `ASSERT($onehot0(o_m_ack));
            `ASSERT($onehot0(o_m_err));

            // When not granted, o_s_cyc must be 0 and all masters stalled
            if (!o_grant_valid) begin
                `ASSERT(!o_s_cyc);
                `ASSERT(&o_m_stall);
            end

            // No mid-burst preemption while granted master holds wb_cyc (and no abort)
            if (f_past_valid && $past(rst_sys_n) && prev_grant_held) begin
                `ASSERT(grant_active);
                `ASSERT(grant_id == $past(grant_id));
            end

            // Highest priority master 0 wins from idle when requesting
            if (f_past_valid && $past(rst_sys_n) &&
                !$past(grant_active) && !$past(abort_cooldown) && $past(i_m_cyc[0])) begin
                `ASSERT(grant_active);
                `ASSERT(grant_id == 3'd0);
            end
        end
    end

    // Cover
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            cover(o_grant_valid && (o_grant_id == 3'd0));
            cover(o_grant_valid && (o_grant_id == 3'd4));
            cover(i_abort && (|o_m_err));
        end
    end

`endif
