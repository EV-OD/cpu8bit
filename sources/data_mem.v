module data_mem (
  input        clk,
  input  [7:0] addr,
  input  [7:0] write_data,
  input        write_enable,
  output [7:0] read_data
);

  reg [7:0] memory [0:255];

  assign read_data = memory[addr];

  always @(posedge clk) begin
    if (write_enable)
      memory[addr] <= write_data;
  end

endmodule
