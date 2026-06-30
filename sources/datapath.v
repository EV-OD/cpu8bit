module datapath (
  input       clk,
  input       rst
);

  wire [7:0]  pc;
  wire [23:0] inst;
  wire [2:0]  readreg1, readreg2, writereg;
  wire        write_en;
  wire [7:0]  immediate;
  wire [2:0]  aluop;
  wire        mux1_sel, mux2_sel;
  wire [7:0]  regout1, regout2;
  wire [7:0]  twos_out;
  wire [7:0]  mux1_out, mux2_out;
  wire [7:0]  alu_result;

  control_unit cu (
    .clk(clk), .rst(rst), .inst(inst),
    .pc(pc), .readreg1(readreg1), .readreg2(readreg2),
    .writereg(writereg), .write_en(write_en),
    .immediate(immediate), .aluop(aluop),
    .mux1_sel(mux1_sel), .mux2_sel(mux2_sel)
  );

  inst_memory imem (
    .addr(pc), .inst(inst)
  );

  reg_file rf (
    .clk(clk), .write_en(write_en),
    .read_addr1(readreg1), .read_addr2(readreg2),
    .write_addr(writereg), .write_data(alu_result),
    .read_data1(regout1), .read_data2(regout2)
  );

  twos_comp tc (
    .data(regout2), .result(twos_out)
  );

  mux_2x1 mux1 (
    .sel(mux1_sel), .in0(regout2), .in1(twos_out), .out(mux1_out)
  );

  mux_2x1 mux2 (
    .sel(mux2_sel), .in0(mux1_out), .in1(immediate), .out(mux2_out)
  );

  alu_8bit alu (
    .a(mux2_out), .b(regout1), .op(aluop), .out(alu_result)
  );

endmodule
