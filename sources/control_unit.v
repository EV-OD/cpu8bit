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

  wire [3:0] opcode = inst[15:12];
  wire [2:0] rs1    = inst[11:9];
  wire [2:0] rs2    = inst[8:6];
  wire [2:0] rd     = inst[5:3];
  wire [7:0] imm    = inst[23:16];

  reg [2:0] dec_rr1, dec_rr2, dec_wr;
  reg       dec_we, dec_m2s, dec_m1s;
  reg [3:0] dec_aluop;

  always @(*) begin
    dec_rr1 = rs1;
    dec_rr2 = rs2;
    dec_wr  = rd;
    dec_we  = 0;
    dec_m2s = 0;
    dec_m1s = 0;
    dec_aluop = opcode;

    case (opcode)
      4'd0:  begin dec_we = 1; end
      4'd1:  begin dec_we = 1; end
      4'd2:  begin dec_we = 1; end
      4'd3:  begin dec_we = 1; end
      4'd4:  begin dec_we = 1; end
      4'd5:  begin dec_we = 1; end
      4'd6:  begin dec_we = 1; end
      4'd7:  begin dec_we = 1; end
      4'd8:  begin dec_we = 1; end
      4'd9:  begin dec_we = 1; end
      4'd10: begin dec_we = 1; end
      4'd11: begin dec_we = 1; end
      4'd12: begin dec_we = 1; end
      4'd13: begin dec_we = 1; end
      4'd14: begin dec_we = 1; end
      4'd15: begin                                                          // LOADI
               dec_we = 1;  dec_m2s = 1;  dec_rr1 = 3'd0;  dec_aluop = 4'd0;
             end
    endcase
  end

  assign readreg1 = dec_rr1;
  assign readreg2 = dec_rr2;
  assign writereg = dec_wr;
  assign write_en = dec_we;
  assign mux2_sel = dec_m2s;
  assign mux1_sel = dec_m1s;
  assign immediate = imm;
  assign aluop     = dec_aluop;

  always @(negedge clk or posedge rst) begin
    if (rst)
      pc_reg <= 8'd0;
    else
      pc_reg <= pc_reg + 8'd1;
  end

endmodule
