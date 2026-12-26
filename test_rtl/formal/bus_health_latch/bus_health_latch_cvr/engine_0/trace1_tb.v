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
  reg [0:0] PI_i_mon_we;
  reg [2:0] PI_i_mon_grant_id;
  reg [0:0] PI_i_mon_err;
  reg [31:0] PI_i_mon_adr;
  reg [31:0] PI_i_wb_adr;
  reg [0:0] PI_i_mon_grant_valid;
  reg [3:0] PI_i_wb_sel;
  reg [0:0] PI_i_wb_cyc;
  reg [0:0] PI_i_mon_stall;
  reg [0:0] PI_i_mon_stb;
  reg [31:0] PI_i_wb_dat_w;
  reg [0:0] PI_i_wb_we;
  reg [0:0] PI_i_mon_cyc;
  reg [0:0] PI_clk_sys;
  reg [0:0] PI_i_mon_ack;
  reg [0:0] PI_rst_sys_n;
  reg [0:0] PI_i_wb_stb;
  bus_health_latch UUT (
    .i_mon_we(PI_i_mon_we),
    .i_mon_grant_id(PI_i_mon_grant_id),
    .i_mon_err(PI_i_mon_err),
    .i_mon_adr(PI_i_mon_adr),
    .i_wb_adr(PI_i_wb_adr),
    .i_mon_grant_valid(PI_i_mon_grant_valid),
    .i_wb_sel(PI_i_wb_sel),
    .i_wb_cyc(PI_i_wb_cyc),
    .i_mon_stall(PI_i_mon_stall),
    .i_mon_stb(PI_i_mon_stb),
    .i_wb_dat_w(PI_i_wb_dat_w),
    .i_wb_we(PI_i_wb_we),
    .i_mon_cyc(PI_i_mon_cyc),
    .clk_sys(PI_clk_sys),
    .i_mon_ack(PI_i_mon_ack),
    .rst_sys_n(PI_rst_sys_n),
    .i_wb_stb(PI_i_wb_stb)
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
    // UUT.$auto$async2sync.\cc:101:execute$436  = 1'b0;
    // UUT.$auto$async2sync.\cc:101:execute$454  = 1'b0;
    // UUT.$auto$async2sync.\cc:110:execute$440  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$446  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$458  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$464  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$470  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$476  = 1'b1;
    UUT._witness_.anyinit_procdff_334 = 1'b1;
    UUT._witness_.anyinit_procdff_340 = 1'b1;
    UUT._witness_.anyinit_procdff_345 = 32'b00000000000000000000000000000000;
    UUT._witness_.anyinit_procdff_350 = 1'b0;
    UUT._witness_.anyinit_procdff_355 = 1'b1;
    UUT._witness_.anyinit_procdff_360 = 1'b1;
    UUT._witness_.anyinit_procdff_365 = 1'b1;
    UUT._witness_.anyinit_procdff_370 = 1'b1;
    UUT._witness_.anyinit_procdff_375 = 1'b0;
    UUT._witness_.anyinit_procdff_380 = 1'b0;
    UUT._witness_.anyinit_procdff_385 = 8'b00000000;
    UUT._witness_.anyinit_procdff_390 = 16'b0000000000000010;
    UUT._witness_.anyinit_procdff_395 = 32'b00000000000000000000000000000000;
    UUT._witness_.anyinit_procdff_400 = 4'b0000;
    UUT._witness_.anyinit_procdff_405 = 32'b00000000000000000000000000000000;
    UUT._witness_.anyinit_procdff_410 = 7'b0000000;
    UUT._witness_.anyinit_procdff_415 = 4'b0000;
    UUT._witness_.anyinit_procdff_420 = 16'b0000000000000000;
    UUT._witness_.anyinit_procdff_425 = 32'b00000000000000000000000000000000;
    UUT._witness_.anyinit_procdff_430 = 1'b0;
    UUT._witness_.anyinit_procdff_435 = 3'b000;
    UUT.f_past_valid = 1'b0;

    // state 0
    PI_i_mon_we = 1'b0;
    PI_i_mon_grant_id = 3'b000;
    PI_i_mon_err = 1'b0;
    PI_i_mon_adr = 32'b00000000000000000000000000000001;
    PI_i_wb_adr = 32'b00000000000000000000000000000000;
    PI_i_mon_grant_valid = 1'b1;
    PI_i_wb_sel = 4'b0001;
    PI_i_wb_cyc = 1'b1;
    PI_i_mon_stall = 1'b0;
    PI_i_mon_stb = 1'b1;
    PI_i_wb_dat_w = 32'b00000000000000000000000000000010;
    PI_i_wb_we = 1'b1;
    PI_i_mon_cyc = 1'b1;
    PI_clk_sys = 1'b0;
    PI_i_mon_ack = 1'b0;
    PI_rst_sys_n = 1'b0;
    PI_i_wb_stb = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_i_mon_we <= 1'b0;
      PI_i_mon_grant_id <= 3'b000;
      PI_i_mon_err <= 1'b0;
      PI_i_mon_adr <= 32'b00000000000000000000000000000001;
      PI_i_wb_adr <= 32'b00000000000000000000000000000000;
      PI_i_mon_grant_valid <= 1'b1;
      PI_i_wb_sel <= 4'b0001;
      PI_i_wb_cyc <= 1'b1;
      PI_i_mon_stall <= 1'b0;
      PI_i_mon_stb <= 1'b1;
      PI_i_wb_dat_w <= 32'b00000000000000000000000000001111;
      PI_i_wb_we <= 1'b1;
      PI_i_mon_cyc <= 1'b1;
      PI_clk_sys <= 1'b0;
      PI_i_mon_ack <= 1'b1;
      PI_rst_sys_n <= 1'b1;
      PI_i_wb_stb <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_i_mon_we <= 1'b0;
      PI_i_mon_grant_id <= 3'b000;
      PI_i_mon_err <= 1'b0;
      PI_i_mon_adr <= 32'b00000000000000000000000000000000;
      PI_i_wb_adr <= 32'b00000000000000000000000000001000;
      PI_i_mon_grant_valid <= 1'b1;
      PI_i_wb_sel <= 4'b0011;
      PI_i_wb_cyc <= 1'b1;
      PI_i_mon_stall <= 1'b0;
      PI_i_mon_stb <= 1'b1;
      PI_i_wb_dat_w <= 32'b00000000000000000000000000000010;
      PI_i_wb_we <= 1'b1;
      PI_i_mon_cyc <= 1'b1;
      PI_clk_sys <= 1'b0;
      PI_i_mon_ack <= 1'b0;
      PI_rst_sys_n <= 1'b1;
      PI_i_wb_stb <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_i_mon_we <= 1'b1;
      PI_i_mon_grant_id <= 3'b001;
      PI_i_mon_err <= 1'b0;
      PI_i_mon_adr <= 32'b00000000000000000000000000000001;
      PI_i_wb_adr <= 32'b00000000000000000000000000011100;
      PI_i_mon_grant_valid <= 1'b0;
      PI_i_wb_sel <= 4'b0000;
      PI_i_wb_cyc <= 1'b0;
      PI_i_mon_stall <= 1'b0;
      PI_i_mon_stb <= 1'b0;
      PI_i_wb_dat_w <= 32'b00000000000000000000000000000010;
      PI_i_wb_we <= 1'b0;
      PI_i_mon_cyc <= 1'b1;
      PI_clk_sys <= 1'b0;
      PI_i_mon_ack <= 1'b0;
      PI_rst_sys_n <= 1'b1;
      PI_i_wb_stb <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_i_mon_we <= 1'b1;
      PI_i_mon_grant_id <= 3'b001;
      PI_i_mon_err <= 1'b0;
      PI_i_mon_adr <= 32'b00000000000000000000000000000001;
      PI_i_wb_adr <= 32'b00000000000000000000000000000000;
      PI_i_mon_grant_valid <= 1'b0;
      PI_i_wb_sel <= 4'b0001;
      PI_i_wb_cyc <= 1'b1;
      PI_i_mon_stall <= 1'b1;
      PI_i_mon_stb <= 1'b0;
      PI_i_wb_dat_w <= 32'b00000000000000000000000000000000;
      PI_i_wb_we <= 1'b1;
      PI_i_mon_cyc <= 1'b0;
      PI_clk_sys <= 1'b0;
      PI_i_mon_ack <= 1'b0;
      PI_rst_sys_n <= 1'b1;
      PI_i_wb_stb <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      PI_i_mon_we <= 1'b0;
      PI_i_mon_grant_id <= 3'b000;
      PI_i_mon_err <= 1'b0;
      PI_i_mon_adr <= 32'b00000000000000000000000000000001;
      PI_i_wb_adr <= 32'b00000000000000000000000000000000;
      PI_i_mon_grant_valid <= 1'b1;
      PI_i_wb_sel <= 4'b0001;
      PI_i_wb_cyc <= 1'b1;
      PI_i_mon_stall <= 1'b0;
      PI_i_mon_stb <= 1'b1;
      PI_i_wb_dat_w <= 32'b00000000000000000000000000000010;
      PI_i_wb_we <= 1'b1;
      PI_i_mon_cyc <= 1'b1;
      PI_clk_sys <= 1'b0;
      PI_i_mon_ack <= 1'b0;
      PI_rst_sys_n <= 1'b1;
      PI_i_wb_stb <= 1'b1;
    end

    genclock <= cycle < 5;
    cycle <= cycle + 1;
  end
endmodule
