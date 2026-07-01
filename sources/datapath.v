module datapath (
  input       clk,
  input       rst
);

  wire [7:0]  program_counter;
  wire [23:0] instruction;
  wire [2:0]  read_addr_1, read_addr_2, write_addr;
  wire        write_enable;
  wire [7:0]  immediate;
  wire [3:0]  alu_op;
  wire        mux1_select, mux2_select;
  wire [7:0]  read_data_1, read_data_2;
  wire [7:0]  twos_result;
  wire [7:0]  alu_result;
  wire        mem_write_enable, rf_write_source, mem_addr_select;
  wire [7:0]  mem_read_data;
  wire [7:0]  mem_addr;
  wire [7:0]  rf_write_data;
  wire        state;

  assign mem_addr      = mem_addr_select ? read_data_2     : read_data_1;
  assign rf_write_data = rf_write_source ? mem_read_data   : alu_result;

  control_unit cu (
    .clk(clk), .rst(rst), .instruction(instruction),
    .program_counter(program_counter),
    .read_addr_1(read_addr_1), .read_addr_2(read_addr_2),
    .write_addr(write_addr), .write_enable(write_enable),
    .immediate(immediate), .alu_op(alu_op),
    .mux1_select(mux1_select), .mux2_select(mux2_select),
    .mem_write_enable(mem_write_enable),
    .rf_write_source(rf_write_source),
    .mem_addr_select(mem_addr_select),
    .state(state)
  );

  inst_memory imem (
    .addr(program_counter), .inst(instruction)
  );

  reg_file rf (
    .clk(clk), .write_enable(write_enable),
    .read_addr_1(read_addr_1), .read_addr_2(read_addr_2),
    .write_addr(write_addr), .write_data(rf_write_data),
    .read_data_1(read_data_1), .read_data_2(read_data_2)
  );

  twos_comp tc (
    .data(read_data_2), .result(twos_result)
  );

  alu_8bit alu (
    .a(mux2_select ? immediate : (mux1_select ? twos_result : read_data_2)),
    .b(read_data_1), .op(alu_op), .out(alu_result)
  );

  data_mem dmem (
    .clk(clk), .addr(mem_addr),
    .write_data(read_data_1), .write_enable(mem_write_enable),
    .read_data(mem_read_data)
  );

endmodule
