module control_unit (
  input         clk,
  input         rst,
  input  [23:0] instruction,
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

  reg [7:0] program_counter_reg;
  assign program_counter = program_counter_reg;

  wire [3:0] opcode = instruction[15:12];
  wire [2:0] rs1    = instruction[11:9];
  wire [2:0] rs2    = instruction[8:6];
  wire [2:0] rd     = instruction[5:3];
  wire [7:0] imm    = instruction[23:16];

  reg       current_state, next_state;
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

  reg [2:0] decoded_read_addr_1;
  reg [2:0] decoded_read_addr_2;
  reg [2:0] decoded_write_addr;
  reg       decoded_write_enable;
  reg [3:0] decoded_alu_op;
  reg       decoded_mux2_select;
  reg       decoded_mux1_select;
  reg       decoded_mem_write_enable;
  reg       decoded_rf_write_source;
  reg       decoded_mem_addr_select;

  always @(*) begin
    decoded_read_addr_1   = rs1;
    decoded_read_addr_2   = rs2;
    decoded_write_addr    = rd;
    decoded_write_enable  = 0;
    decoded_alu_op        = opcode;
    decoded_mux2_select   = 0;
    decoded_mux1_select   = 0;
    decoded_mem_write_enable = 0;
    decoded_rf_write_source   = 0;
    decoded_mem_addr_select    = 0;
    next_state            = IDLE;

    case (current_state)
      IDLE: begin
        case (opcode)
          LW: begin
            decoded_mem_addr_select = 0;
            decoded_read_addr_1 = rs1;
            decoded_write_addr  = rd;
            decoded_rf_write_source = 1;
            next_state = MEM;
          end
          SW: begin
            decoded_mem_addr_select = 1;
            decoded_read_addr_1 = rs1;
            decoded_read_addr_2 = rs2;
            next_state = MEM;
          end
          LOADI: begin
            decoded_read_addr_1 = 3'd0;
            decoded_write_addr  = rd;
            decoded_write_enable = 1;
            decoded_alu_op = ADD;
            decoded_mux2_select  = 1;
          end
          default: begin
            decoded_read_addr_1 = rs1;
            decoded_read_addr_2 = rs2;
            decoded_write_addr  = rd;
            decoded_write_enable = 1;
            decoded_alu_op = opcode;
          end
        endcase
      end

      MEM: begin
        case (opcode)
          LW: begin
            decoded_mem_addr_select = 0;
            decoded_read_addr_1 = rs1;
            decoded_write_addr  = rd;
            decoded_write_enable = 1;
            decoded_rf_write_source = 1;
            next_state = IDLE;
          end
          SW: begin
            decoded_mem_addr_select = 1;
            decoded_read_addr_1 = rs1;
            decoded_read_addr_2 = rs2;
            decoded_mem_write_enable = 1;
            next_state = IDLE;
          end
          default: begin
            next_state = IDLE;
          end
        endcase
      end
    endcase
  end

  assign read_addr_1       = decoded_read_addr_1;
  assign read_addr_2       = decoded_read_addr_2;
  assign write_addr        = decoded_write_addr;
  assign write_enable      = decoded_write_enable;
  assign alu_op            = decoded_alu_op;
  assign mux2_select       = decoded_mux2_select;
  assign mux1_select       = decoded_mux1_select;
  assign immediate         = imm;
  assign mem_write_enable  = decoded_mem_write_enable;
  assign rf_write_source   = decoded_rf_write_source;
  assign mem_addr_select   = decoded_mem_addr_select;

endmodule
