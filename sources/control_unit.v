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

  localparam ADD   = 4'd0;
  localparam SUB   = 4'd1;
  localparam AND   = 4'd2;
  localparam OR    = 4'd3;
  localparam XOR   = 4'd4;
  localparam NAND  = 4'd5;
  localparam NOR   = 4'd6;
  localparam XNOR  = 4'd7;
  localparam PASSA = 4'd8;
  localparam PASSB = 4'd9;
  localparam NOTA  = 4'd10;
  localparam NOTB  = 4'd11;
  localparam SLL   = 4'd12;
  localparam SRL   = 4'd13;
  localparam MUL   = 4'd14;
  localparam LOADI = 4'd15;

  reg [7:0] pc_reg;
  assign pc = pc_reg;

  wire [3:0] opcode = inst[15:12];
  wire [2:0] rs1    = inst[11:9];
  wire [2:0] rs2    = inst[8:6];
  wire [2:0] rd     = inst[5:3];
  wire [7:0] imm    = inst[23:16];

  reg [2:0] dec_rr1;
  reg [2:0] dec_rr2;
  reg [2:0] dec_wr;
  reg       dec_we;
  reg [3:0] dec_aluop;
  reg       dec_m2s;
  reg       dec_m1s;

  always @(*) begin
    if (opcode == LOADI) begin
      dec_rr1   = 3'd0;    // read from r0 (always 0)
      dec_rr2   = rs2;     // (unused, m2s=1 bypasses reg)
      dec_wr    = rd;      // write destination
      dec_we    = 1;       // enable write
      dec_aluop = ADD;     // ALU does ADD for pass-through
      dec_m2s   = 1;       // mux2 selects immediate
      dec_m1s   = 0;       // mux1 selects raw regout2
    end else begin
      dec_rr1   = rs1;     // read rs1 → ALU b input
      dec_rr2   = rs2;     // read rs2 → ALU a input
      dec_wr    = rd;      // write destination
      dec_we    = 1;       // enable write
      dec_aluop = opcode;  // ALU op = instruction opcode
      dec_m2s   = 0;       // mux2 selects mux1 output
      dec_m1s   = 0;       // mux1 selects raw regout2
    end
  end

  assign readreg1 = dec_rr1;
  assign readreg2 = dec_rr2;
  assign writereg = dec_wr;
  assign write_en = dec_we;
  assign aluop    = dec_aluop;
  assign mux2_sel = dec_m2s;
  assign mux1_sel = dec_m1s;
  assign immediate = imm;

  always @(negedge clk or posedge rst) begin
    if (rst)
      pc_reg <= 8'd0;
    else
      pc_reg <= pc_reg + 8'd1;
  end

endmodule
