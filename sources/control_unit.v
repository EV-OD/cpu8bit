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

  localparam ADD = 4'd0, SUB = 4'd1, AND = 4'd2, OR  = 4'd3, XOR = 4'd4;
  localparam NAND = 4'd5, NOR = 4'd6, XNOR = 4'd7;
  localparam PASSA = 4'd8, PASSB = 4'd9, NOTA = 4'd10, NOTB = 4'd11;
  localparam SLL = 4'd12, SRL = 4'd13, MUL = 4'd14, LOADI = 4'd15;

  reg [7:0] pc_reg;
  assign pc = pc_reg;

  wire [3:0] opcode = inst[15:12];
  wire [2:0] rs1    = inst[11:9];
  wire [2:0] rs2    = inst[8:6];
  wire [2:0] rd     = inst[5:3];
  wire [7:0] imm    = inst[23:16];

  assign readreg1 = (opcode == LOADI) ? 3'd0 : rs1;
  assign readreg2 = rs2;
  assign writereg = rd;
  assign write_en = 1;
  assign mux2_sel = (opcode == LOADI);
  assign mux1_sel = 0;
  assign immediate = imm;
  assign aluop     = (opcode == LOADI) ? ADD : opcode;

  always @(negedge clk or posedge rst) begin
    if (rst) pc_reg <= 8'd0;
    else     pc_reg <= pc_reg + 8'd1;
  end

endmodule
