module reg_file (
  input        clk,
  input        write_en,
  input  [2:0] read_addr1,
  input  [2:0] read_addr2,
  input  [2:0] write_addr,
  input  [7:0] write_data,
  output [7:0] read_data1,
  output [7:0] read_data2
);

  reg [7:0] regs [0:7];

  integer i;
  initial for (i = 0; i < 8; i = i + 1) regs[i] = 8'd0;

  assign read_data1 = regs[read_addr1];
  assign read_data2 = regs[read_addr2];

  always @(posedge clk) begin
    if (write_en)
      regs[write_addr] <= write_data;
  end

endmodule
