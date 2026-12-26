`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  reg [0:0] PI_i_m_stb;
  reg [0:0] PI_i_m_we;
  reg [15:0] PI_i_s_err;
  reg [15:0] PI_i_s_ack;
  reg [15:0] PI_i_s_stall;
  reg [511:0] PI_i_s_dat_r;
  reg [31:0] PI_i_m_dat_w;
  reg [3:0] PI_i_m_sel;
  reg [0:0] PI_i_m_cyc;
  reg [0:0] PI_clk_sys;
  reg [0:0] PI_rst_sys_n;
  reg [31:0] PI_i_m_adr;
  wb_decoder UUT (
    .i_m_stb(PI_i_m_stb),
    .i_m_we(PI_i_m_we),
    .i_s_err(PI_i_s_err),
    .i_s_ack(PI_i_s_ack),
    .i_s_stall(PI_i_s_stall),
    .i_s_dat_r(PI_i_s_dat_r),
    .i_m_dat_w(PI_i_m_dat_w),
    .i_m_sel(PI_i_m_sel),
    .i_m_cyc(PI_i_m_cyc),
    .clk_sys(PI_clk_sys),
    .rst_sys_n(PI_rst_sys_n),
    .i_m_adr(PI_i_m_adr)
  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$auto$async2sync.\cc:101:execute$1144  = 1'b0;
    // UUT.$auto$async2sync.\cc:101:execute$1162  = 1'b0;
    // UUT.$auto$async2sync.\cc:101:execute$1180  = 1'b0;
    // UUT.$auto$async2sync.\cc:110:execute$1148  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$1154  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$1166  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$1172  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$1184  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$1190  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$1196  = 1'b1;
    UUT._witness_.anyinit_procdff_1094 = 1'b0;
    UUT._witness_.anyinit_procdff_1095 = 1'b0;
    UUT._witness_.anyinit_procdff_1096 = 32'b00000000000000010000000000000000;
    UUT._witness_.anyinit_procdff_1102 = 4'b0000;
    UUT._witness_.anyinit_procdff_1107 = 1'b0;
    UUT.f_past_valid = 1'b0;

    // state 0
    PI_i_m_stb = 1'b0;
    PI_i_m_we = 1'b0;
    PI_i_s_err = 16'b0000000000000000;
    PI_i_s_ack = 16'b0000000000000001;
    PI_i_s_stall = 16'b0000000000000011;
    PI_i_s_dat_r = 512'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
    PI_i_m_dat_w = 32'b00000000000000000000000000000000;
    PI_i_m_sel = 4'b0000;
    PI_i_m_cyc = 1'b1;
    PI_clk_sys = 1'b0;
    PI_rst_sys_n = 1'b0;
    PI_i_m_adr = 32'b00000000000000010000000000000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_i_m_stb <= 1'b0;
      PI_i_m_we <= 1'b0;
      PI_i_s_err <= 16'b0000000000000000;
      PI_i_s_ack <= 16'b0000000000000001;
      PI_i_s_stall <= 16'b1000000000000000;
      PI_i_s_dat_r <= 512'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_i_m_dat_w <= 32'b00000000000000000000000000000000;
      PI_i_m_sel <= 4'b0000;
      PI_i_m_cyc <= 1'b1;
      PI_clk_sys <= 1'b0;
      PI_rst_sys_n <= 1'b1;
      PI_i_m_adr <= 32'b10000000000000000001001000000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_i_m_stb <= 1'b0;
      PI_i_m_we <= 1'b0;
      PI_i_s_err <= 16'b0000000000000000;
      PI_i_s_ack <= 16'b0000000000000001;
      PI_i_s_stall <= 16'b0000000000000011;
      PI_i_s_dat_r <= 512'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_i_m_dat_w <= 32'b00000000000000000000000000000000;
      PI_i_m_sel <= 4'b0000;
      PI_i_m_cyc <= 1'b1;
      PI_clk_sys <= 1'b0;
      PI_rst_sys_n <= 1'b0;
      PI_i_m_adr <= 32'b00000000000000010000000000000000;
    end

    genclock <= cycle < 2;
    cycle <= cycle + 1;
  end
endmodule
