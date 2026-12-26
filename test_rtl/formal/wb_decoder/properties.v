`ifdef FORMAL
`define ASSERT assert
`ifdef WB_DECODER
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
            // One-hot0 slave cyc/stb
            `ASSERT($onehot0(o_s_cyc));
            `ASSERT($onehot0(o_s_stb));

            // Unmapped >= 0xA000_0000 never selects a slave
            if (i_m_cyc && (i_m_adr >= 32'hA000_0000)) begin
                `ASSERT(o_s_cyc == {NUM_SLAVES{1'b0}});
            end

            // Pipelined wb_err and 0xDEAD_BEEF on unmapped >= 0xA000_0000
            if (f_past_valid && $past(rst_sys_n) &&
                $past(i_m_cyc && i_m_stb && !o_m_stall) &&
                ($past(i_m_adr) >= 32'hA000_0000)) begin
                `ASSERT(o_m_err);
                `ASSERT(!o_m_ack);
                `ASSERT(o_m_dat_r == 32'hDEAD_BEEF);
            end
        end
    end

    // Cover
    always @(posedge clk_sys) begin
        if (rst_sys_n) begin
            cover(o_s_cyc[15]);
            cover(o_m_err);
        end
    end

`endif
