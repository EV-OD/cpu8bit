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
  output        mux2_sel,
  output        mem_we,
  output        rf_wr_src,
  output        mem_addr_sel,
  output        state_debug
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
  localparam LW    = 4'd13;
  localparam SW    = 4'd14;
  localparam LOADI = 4'd15;

  localparam IDLE = 1'b0, MEM = 1'b1;

  reg [7:0] pc_reg;
  assign pc = pc_reg;

  wire [3:0] opcode = inst[15:12];
  wire [2:0] rs1    = inst[11:9];
  wire [2:0] rs2    = inst[8:6];
  wire [2:0] rd     = inst[5:3];
  wire [7:0] imm    = inst[23:16];

  reg       state, next_state;
  assign state_debug = state;

  always @(posedge clk or posedge rst) begin
    if (rst) state <= IDLE;
    else     state <= next_state;
  end

  always @(negedge clk or posedge rst) begin
    if (rst)
      pc_reg <= 8'd0;
    else if (state == IDLE)
      pc_reg <= pc_reg + 8'd1;
  end

  reg [2:0] dec_rr1;
  reg [2:0] dec_rr2;
  reg [2:0] dec_wr;
  reg       dec_we;
  reg [3:0] dec_aluop;
  reg       dec_m2s;
  reg       dec_m1s;
  reg       dec_mem_we;
  reg       dec_rf_wr_src;
  reg       dec_mem_addr_sel;

  always @(*) begin
    dec_rr1          = rs1;
    dec_rr2          = rs2;
    dec_wr           = rd;
    dec_we           = 0;
    dec_aluop        = opcode;
    dec_m2s          = 0;
    dec_m1s          = 0;
    dec_mem_we       = 0;
    dec_rf_wr_src    = 0;
    dec_mem_addr_sel = 0;
    next_state       = IDLE;

    case (state)
      IDLE: begin
        case (opcode)
          LW: begin
            dec_mem_addr_sel = 0;
            dec_rr1   = rs1;
            dec_wr    = rd;
            dec_rf_wr_src = 1;
            next_state = MEM;
          end
          SW: begin
            dec_mem_addr_sel = 1;
            dec_rr1   = rs1;
            dec_rr2   = rs2;
            next_state = MEM;
          end
          LOADI: begin
            dec_rr1   = 3'd0;
            dec_wr    = rd;
            dec_we    = 1;
            dec_aluop = ADD;
            dec_m2s   = 1;
          end
          default: begin
            dec_rr1   = rs1;
            dec_rr2   = rs2;
            dec_wr    = rd;
            dec_we    = 1;
            dec_aluop = opcode;
          end
        endcase
      end

      MEM: begin
        case (opcode)
          LW: begin
            dec_mem_addr_sel = 0;
            dec_rr1   = rs1;
            dec_wr    = rd;
            dec_we    = 1;
            dec_rf_wr_src = 1;
            next_state = IDLE;
          end
          SW: begin
            dec_mem_addr_sel = 1;
            dec_rr1   = rs1;
            dec_rr2   = rs2;
            dec_mem_we = 1;
            next_state = IDLE;
          end
          default: begin
            next_state = IDLE;
          end
        endcase
      end
    endcase
  end

  assign readreg1     = dec_rr1;
  assign readreg2     = dec_rr2;
  assign writereg     = dec_wr;
  assign write_en     = dec_we;
  assign aluop        = dec_aluop;
  assign mux2_sel     = dec_m2s;
  assign mux1_sel     = dec_m1s;
  assign immediate    = imm;
  assign mem_we       = dec_mem_we;
  assign rf_wr_src    = dec_rf_wr_src;
  assign mem_addr_sel = dec_mem_addr_sel;

endmodule
