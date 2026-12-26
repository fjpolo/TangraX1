// Wishbone B4 Pipelined Address Decoder
// Routes arbitrated master to mapped slaves; asserts wb_err for unmapped / >= 0xA000_0000.
`include "soc_config.vh"

module wb_decoder #(
    parameter NUM_SLAVES = 16
) (
    input  wire                         clk_sys,
    input  wire                         rst_sys_n,

    // Arbitrated master input
    input  wire                         i_m_cyc,
    input  wire                         i_m_stb,
    input  wire                         i_m_we,
    input  wire [31:0]                  i_m_adr,
    input  wire [31:0]                  i_m_dat_w,
    input  wire [3:0]                   i_m_sel,
    output reg                          o_m_stall,
    output reg                          o_m_ack,
    output reg  [31:0]                  o_m_dat_r,
    output reg                          o_m_err,

    // Slave interfaces
    output reg  [NUM_SLAVES-1:0]        o_s_cyc,
    output reg  [NUM_SLAVES-1:0]        o_s_stb,
    output wire                         o_s_we,
    output wire [31:0]                  o_s_adr,
    output wire [31:0]                  o_s_dat_w,
    output wire [3:0]                   o_s_sel,
    input  wire [NUM_SLAVES-1:0]        i_s_stall,
    input  wire [NUM_SLAVES-1:0]        i_s_ack,
    input  wire [NUM_SLAVES*32-1:0]     i_s_dat_r,
    input  wire [NUM_SLAVES-1:0]        i_s_err
);

    // Slave IDs
    localparam SLV_BPMP_ROM   = 4'd0;  // 0x0000_0000 - 0x0000_1FFF (8 KiB)
    localparam SLV_BPMP_SRAM  = 4'd1;  // 0x0001_0000 - 0x0001_1FFF (8 KiB)
    localparam SLV_APE_SRAM   = 4'd2;  // 0x0010_0000 - 0x0010_3FFF (16 KiB)
    localparam SLV_CRCR       = 4'd3;  // 0x4000_0000 - 0x4000_00FF
    localparam SLV_BUS_MON    = 4'd4;  // 0x4000_0100 - 0x4000_01FF
    localparam SLV_UART0      = 4'd5;  // 0x4001_0000 - 0x4001_0FFF
    localparam SLV_I2S        = 4'd6;  // 0x4002_0000 - 0x4002_0FFF
    localparam SLV_HDMI       = 4'd7;  // 0x4003_0000 - 0x4003_0FFF
    localparam SLV_CDMA       = 4'd8;  // 0x4004_0000 - 0x4004_0FFF
    localparam SLV_GPU        = 4'd9;  // 0x4005_0000 - 0x4005_0FFF
    localparam SLV_SPI_IO     = 4'd10; // 0x4006_0000 - 0x4006_0FFF
    localparam SLV_IPC        = 4'd11; // 0x4007_0000 - 0x4007_0FFF
    localparam SLV_SNES_REGS  = 4'd12; // 0x4010_0000 - 0x4010_2FFF
    localparam SLV_SNES_VRAM  = 4'd13; // 0x4011_0000 - 0x4011_FFFF
    localparam SLV_SNES_OAM   = 4'd14; // 0x4012_0000 - 0x4012_0FFF
    localparam SLV_DDR3       = 4'd15; // 0x8000_0000 - 0x9FFF_FFFF (512 MiB)

    reg [3:0] sel_slave;
    reg       sel_valid;
    reg [3:0] active_slave;
    reg       unmapped_err_r;

    assign o_s_we    = i_m_we;
    assign o_s_adr   = i_m_adr;
    assign o_s_dat_w = i_m_dat_w;
    assign o_s_sel   = i_m_sel;

    // Address decode
    always @(*) begin
        sel_slave = 4'd0;
        sel_valid = 1'b0;

        if (i_m_adr[31:13] == 19'h00000) begin
            sel_slave = SLV_BPMP_ROM;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:13] == 19'h00008) begin
            sel_slave = SLV_BPMP_SRAM;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:14] == 18'h00040) begin
            sel_slave = SLV_APE_SRAM;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:8] == 24'h4000_00) begin
            sel_slave = SLV_CRCR;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:8] == 24'h4000_01) begin
            sel_slave = SLV_BUS_MON;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4001_0) begin
            sel_slave = SLV_UART0;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4002_0) begin
            sel_slave = SLV_I2S;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4003_0) begin
            sel_slave = SLV_HDMI;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4004_0) begin
            sel_slave = SLV_CDMA;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4005_0) begin
            sel_slave = SLV_GPU;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4006_0) begin
            sel_slave = SLV_SPI_IO;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4007_0) begin
            sel_slave = SLV_IPC;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4010_0 ||
                     i_m_adr[31:12] == 20'h4010_1 ||
                     i_m_adr[31:12] == 20'h4010_2) begin
            sel_slave = SLV_SNES_REGS;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:16] == 16'h4011) begin
            sel_slave = SLV_SNES_VRAM;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:12] == 20'h4012_0) begin
            sel_slave = SLV_SNES_OAM;
            sel_valid = 1'b1;
        end else if (i_m_adr[31:29] == 3'b100) begin
            sel_slave = SLV_DDR3;
            sel_valid = 1'b1;
        end
    end

    // Track active slave for pipelined response & generate unmapped error
    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) begin
            active_slave   <= 4'd0;
            unmapped_err_r <= 1'b0;
        end else begin
            unmapped_err_r <= 1'b0;
            if (i_m_cyc && i_m_stb && !o_m_stall) begin
                if (sel_valid) begin
                    active_slave <= sel_slave;
                end else begin
                    unmapped_err_r <= 1'b1;
                end
            end
        end
    end

    // Drive slave cyc/stb and mux responses back to arbiter
    always @(*) begin
        o_s_cyc = {NUM_SLAVES{1'b0}};
        o_s_stb = {NUM_SLAVES{1'b0}};

        if (i_m_cyc && sel_valid) begin
            o_s_cyc[sel_slave] = 1'b1;
            o_s_stb[sel_slave] = i_m_stb;
        end

        o_m_stall = (i_m_cyc && sel_valid) ? i_s_stall[sel_slave] : 1'b0;

        if (unmapped_err_r) begin
            o_m_ack   = 1'b0;
            o_m_err   = 1'b1;
            o_m_dat_r = 32'hDEAD_BEEF;
        end else begin
            o_m_ack   = i_s_ack[active_slave];
            o_m_err   = i_s_err[active_slave];
            o_m_dat_r = i_s_dat_r[active_slave*32 +: 32];
        end
    end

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
endmodule

