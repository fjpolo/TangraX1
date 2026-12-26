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
  reg [0:0] PI_i_abort;
  reg [0:0] PI_i_s_err;
  reg [27:0] PI_i_m_sel;
  reg [0:0] PI_i_s_stall;
  reg [6:0] PI_i_m_we;
  reg [223:0] PI_i_m_dat_w;
  reg [0:0] PI_i_s_ack;
  reg [0:0] PI_clk_sys;
  reg [31:0] PI_i_s_dat_r;
  reg [223:0] PI_i_m_adr;
  reg [6:0] PI_i_m_stb;
  reg [0:0] PI_rst_sys_n;
  reg [6:0] PI_i_m_cyc;
  wb_arbiter_7to1 UUT (
    .i_abort(PI_i_abort),
    .i_s_err(PI_i_s_err),
    .i_m_sel(PI_i_m_sel),
    .i_s_stall(PI_i_s_stall),
    .i_m_we(PI_i_m_we),
    .i_m_dat_w(PI_i_m_dat_w),
    .i_s_ack(PI_i_s_ack),
    .clk_sys(PI_clk_sys),
    .i_s_dat_r(PI_i_s_dat_r),
    .i_m_adr(PI_i_m_adr),
    .i_m_stb(PI_i_m_stb),
    .rst_sys_n(PI_rst_sys_n),
    .i_m_cyc(PI_i_m_cyc)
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
    // UUT.$auto$async2sync.\cc:101:execute$359  = 1'b0;
    // UUT.$auto$async2sync.\cc:101:execute$383  = 1'b0;
    // UUT.$auto$async2sync.\cc:101:execute$395  = 1'b0;
    // UUT.$auto$async2sync.\cc:101:execute$407  = 1'b0;
    // UUT.$auto$async2sync.\cc:110:execute$363  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$369  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$375  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$387  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$393  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$399  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$411  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$417  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$423  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$429  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$435  = 1'b1;
    UUT._witness_.anyinit_procdff_310 = 1'b1;
    UUT._witness_.anyinit_procdff_311 = 3'b001;
    UUT._witness_.anyinit_procdff_312 = 1'b1;
    UUT._witness_.anyinit_procdff_313 = 1'b0;
    UUT._witness_.anyinit_procdff_314 = 1'b0;
    UUT._witness_.anyinit_procdff_315 = 1'b1;
    UUT._witness_.anyinit_procdff_320 = 1'b0;
    UUT._witness_.anyinit_procdff_326 = 1'b0;
    UUT._witness_.anyinit_procdff_331 = 3'b000;
    UUT._witness_.anyinit_procdff_336 = 1'b0;
    UUT.f_past_valid = 1'b0;

    // state 0
    PI_i_abort = 1'b1;
    PI_i_s_err = 1'b0;
    PI_i_m_sel = 28'b0000000000000000000000000000;
    PI_i_s_stall = 1'b0;
    PI_i_m_we = 7'b0000000;
    PI_i_m_dat_w = 224'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
    PI_i_s_ack = 1'b0;
    PI_clk_sys = 1'b0;
    PI_i_s_dat_r = 32'b00000000000000000000000000000000;
    PI_i_m_adr = 224'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
    PI_i_m_stb = 7'b0000000;
    PI_rst_sys_n = 1'b0;
    PI_i_m_cyc = 7'b0000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_i_abort <= 1'b1;
      PI_i_s_err <= 1'b0;
      PI_i_m_sel <= 28'b0000000000000000000000000000;
      PI_i_s_stall <= 1'b0;
      PI_i_m_we <= 7'b0000000;
      PI_i_m_dat_w <= 224'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_i_s_ack <= 1'b0;
      PI_clk_sys <= 1'b0;
      PI_i_s_dat_r <= 32'b00000000000000000000000000000000;
      PI_i_m_adr <= 224'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_i_m_stb <= 7'b0000000;
      PI_rst_sys_n <= 1'b1;
      PI_i_m_cyc <= 7'b0000001;
    end

    // state 2
    if (cycle == 1) begin
      PI_i_abort <= 1'b1;
      PI_i_s_err <= 1'b0;
      PI_i_m_sel <= 28'b0000000000000000000000000000;
      PI_i_s_stall <= 1'b0;
      PI_i_m_we <= 7'b0000000;
      PI_i_m_dat_w <= 224'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_i_s_ack <= 1'b0;
      PI_clk_sys <= 1'b0;
      PI_i_s_dat_r <= 32'b00000000000000000000000000000000;
      PI_i_m_adr <= 224'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_i_m_stb <= 7'b0000000;
      PI_rst_sys_n <= 1'b1;
      PI_i_m_cyc <= 7'b1111111;
    end

    // state 3
    if (cycle == 2) begin
      PI_i_abort <= 1'b1;
      PI_i_s_err <= 1'b0;
      PI_i_m_sel <= 28'b0000000000000000000000000000;
      PI_i_s_stall <= 1'b0;
      PI_i_m_we <= 7'b0000000;
      PI_i_m_dat_w <= 224'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_i_s_ack <= 1'b0;
      PI_clk_sys <= 1'b0;
      PI_i_s_dat_r <= 32'b00000000000000000000000000000000;
      PI_i_m_adr <= 224'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000;
      PI_i_m_stb <= 7'b0000000;
      PI_rst_sys_n <= 1'b1;
      PI_i_m_cyc <= 7'b0000000;
    end

    genclock <= cycle < 3;
    cycle <= cycle + 1;
  end
endmodule
