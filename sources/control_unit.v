module control_unit (
  input        clk,
  input        rst,
  input  [23:0] inst,
  output [7:0]  pc,
  output [2:0]  readreg1,
  output [2:0]  readreg2,
  output [2:0]  writereg,
  output        write_en,
  output [7:0]  immediate,
  output [3:0]  aluop,
  output        mux1_sel,
  output        mux2_sel
);

  reg [7:0] pc_reg;

  assign pc = pc_reg;

  // inst = {IMM[7:0], ALUOP[3:0], RR1[2:0], RR2[2:0], WR[2:0], WE, M2S, M1S}
  assign readreg1  = inst[11:9];
  assign readreg2  = inst[8:6];
  assign writereg  = inst[5:3];
  assign write_en  = inst[2];
  assign mux2_sel  = inst[1];
  assign mux1_sel  = inst[0];
  assign immediate = inst[23:16];
  assign aluop     = inst[15:12];

  always @(negedge clk or posedge rst) begin
    if (rst)
      pc_reg <= 8'd0;
    else
      pc_reg <= pc_reg + 8'd1;
  end

endmodule
