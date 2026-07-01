module control_unit (
  input         clk,
  input         rst,
  input  [23:0] instruction,  // full 24-bit instruction word
  output [7:0]  program_counter,
  output [2:0]  read_addr_1,
  output [2:0]  read_addr_2,
  output [2:0]  write_addr,
  output        write_enable,
  output [7:0]  immediate,
  output [3:0]  alu_op,
  output        mux1_select,
  output        mux2_select,
  output        mem_write_enable,
  output        rf_write_source,
  output        mem_addr_select,
  output        state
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

  reg  [7:0] program_counter_reg;  // 0-255, address of current instruction
  assign program_counter = program_counter_reg;

  // instruction[23:16]  [15:12]  [11:9]  [8:6]  [5:3]  [2:0]
  //              IMM   OPCODE    RS1    RS2    RD   unused
  wire [3:0] opcode = instruction[15:12];  // 0-15, selects instruction type
  wire [2:0] rs1    = instruction[11:9];   // 0-7, first source register
  wire [2:0] rs2    = instruction[8:6];    // 0-7, second source register
  wire [2:0] rd     = instruction[5:3];    // 0-7, destination register
  wire [7:0] imm    = instruction[23:16];  // 0-255, immediate operand

  reg        current_state;  // 0=IDLE, 1=MEM
  reg        next_state;     // 0=IDLE, 1=MEM
  assign state = current_state;

  always @(posedge clk or posedge rst) begin
    if (rst) current_state <= IDLE;
    else     current_state <= next_state;
  end

  always @(negedge clk or posedge rst) begin
    if (rst)
      program_counter_reg <= 8'd0;
    else if (current_state == IDLE)
      program_counter_reg <= program_counter_reg + 8'd1;
  end

  reg [2:0] d_read_addr_1;        // 0-7, register file read port 1
  reg [2:0] d_read_addr_2;        // 0-7, register file read port 2
  reg [2:0] d_write_addr;         // 0-7, register file write address
  reg       d_write_enable;       // 0/1, write to register file
  reg [3:0] d_alu_op;            // 0-15, ALU function select
  reg       d_mux2_select;        // 0=ALU, 1=immediate
  reg       d_mux1_select;        // 0=reg, 1=twos complement
  reg       d_mem_write_enable;   // 0/1, write to data memory
  reg       d_rf_write_source;    // 0=ALU, 1=data memory
  reg       d_mem_addr_select;    // 0=reg1_addr, 1=reg2_addr

  always @(*) begin
    d_read_addr_1   = rs1;
    d_read_addr_2   = rs2;
    d_write_addr    = rd;
    d_write_enable  = 0;
    d_alu_op        = opcode;
    d_mux2_select   = 0;
    d_mux1_select   = 0;
    d_mem_write_enable = 0;
    d_rf_write_source   = 0;
    d_mem_addr_select    = 0;
    next_state            = IDLE;

    case (current_state)
      IDLE: begin
        case (opcode)
          LW: begin
            d_mem_addr_select = 0;
            d_read_addr_1 = rs1;
            d_write_addr  = rd;
            d_rf_write_source = 1;
            next_state = MEM;
          end
          SW: begin
            d_mem_addr_select = 1;
            d_read_addr_1 = rs1;
            d_read_addr_2 = rs2;
            next_state = MEM;
          end
          LOADI: begin
            d_read_addr_1 = 3'd0;
            d_write_addr  = rd;
            d_write_enable = 1;
            d_alu_op = PASSA;
            d_mux2_select  = 1;
          end
          default: begin
            d_read_addr_1 = rs1;
            d_read_addr_2 = rs2;
            d_write_addr  = rd;
            d_write_enable = 1;
            d_alu_op = opcode;
          end
        endcase
      end

      MEM: begin
        case (opcode)
          LW: begin
            d_mem_addr_select = 0;
            d_read_addr_1 = rs1;
            d_write_addr  = rd;
            d_write_enable = 1;
            d_rf_write_source = 1;
            next_state = IDLE;
          end
          SW: begin
            d_mem_addr_select = 1;
            d_read_addr_1 = rs1;
            d_read_addr_2 = rs2;
            d_mem_write_enable = 1;
            next_state = IDLE;
          end
          default: begin
            next_state = IDLE;
          end
        endcase
      end
    endcase
  end

  assign read_addr_1       = d_read_addr_1;
  assign read_addr_2       = d_read_addr_2;
  assign write_addr        = d_write_addr;
  assign write_enable      = d_write_enable;
  assign alu_op            = d_alu_op;
  assign mux2_select       = d_mux2_select;
  assign mux1_select       = d_mux1_select;
  assign immediate         = imm;
  assign mem_write_enable  = d_mem_write_enable;
  assign rf_write_source   = d_rf_write_source;
  assign mem_addr_select   = d_mem_addr_select;

endmodule
