module reg_file (
  input        clk,
  input        write_enable,
  input  [2:0] read_addr_1,
  input  [2:0] read_addr_2,
  input  [2:0] write_addr,
  input  [7:0] write_data,
  output [7:0] read_data_1,
  output [7:0] read_data_2
);

  reg [7:0] registers [0:7];

  integer i;
  initial for (i = 0; i < 8; i = i + 1) registers[i] = 8'd0;

  assign read_data_1 = registers[read_addr_1];
  assign read_data_2 = registers[read_addr_2];

  always @(posedge clk) begin
    if (write_enable)
      registers[write_addr] <= write_data;
  end

endmodule
