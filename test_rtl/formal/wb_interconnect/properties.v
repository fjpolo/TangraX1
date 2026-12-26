`ifdef FORMAL
`define ASSERT assert
`ifdef WB_INTERCONNECT
`define ASSUME assume
`else
`define ASSUME assert
`endif

    reg f_past_valid;
    initial f_past_valid = 1'b0;
    always @(posedge clk_sys)
        f_past_valid <= 1'b1;

    // Reset assumption
    always @(posedge clk_sys) begin
        if (!f_past_valid)
            `ASSUME(!rst_sys_n);
    end

    // Contract & Induction
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            `ASSERT(o_mon_grant_id < NUM_MASTERS);
            `ASSERT($onehot0(o_s_cyc));
            `ASSERT($onehot0(o_s_stb));
            `ASSERT($onehot0(o_m_ack));
            `ASSERT($onehot0(o_m_err));
        end
    end

    // Cover
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            cover(o_s_cyc[15]);
            cover(|o_m_err);
        end
    end

`endif
