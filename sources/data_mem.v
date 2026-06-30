module data_mem (
  input        clk,
  input  [7:0] addr,
  input  [7:0] write_data,
  input        write_en,
  output [7:0] read_data
);

  reg [7:0] mem [0:255];

  assign read_data = mem[addr];

  always @(posedge clk) begin
    if (write_en)
      mem[addr] <= write_data;
  end

endmodule
