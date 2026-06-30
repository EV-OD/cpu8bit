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
  output [2:0]  aluop,
  output        mux1_sel,
  output        mux2_sel
);

  reg [7:0] pc_reg;

  assign pc = pc_reg;

  assign readreg1  = inst[12:10];
  assign readreg2  = inst[9:7];
  assign writereg  = inst[6:4];
  assign write_en  = inst[3];
  assign mux2_sel  = inst[2];
  assign mux1_sel  = inst[1];
  assign immediate = inst[23:16];
  assign aluop     = inst[15:13];

  always @(negedge clk or posedge rst) begin
    if (rst)
      pc_reg <= 8'd0;
    else
      pc_reg <= pc_reg + 8'd1;
  end

endmodule
