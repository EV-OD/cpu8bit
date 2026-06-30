module inst_memory (
  input  [7:0] addr,
  output [23:0] inst
);

  reg [23:0] mem [0:255];

  integer i;
  initial begin
    for (i = 0; i < 256; i = i + 1) mem[i] = 24'd0;

    mem[0] = {8'd10, 3'd0, 3'd0, 3'd0, 3'd0, 1'b1, 1'b1, 1'b0, 1'b0};
    mem[1] = {8'd15, 3'd0, 3'd1, 3'd1, 3'd1, 1'b1, 1'b1, 1'b0, 1'b0};
    mem[2] = {8'd0,  3'd0, 3'd0, 3'd1, 3'd2, 1'b1, 1'b0, 1'b0, 1'b0};
    mem[3] = {8'd0,  3'd1, 3'd0, 3'd1, 3'd3, 1'b1, 1'b0, 1'b0, 1'b0};
    mem[4] = {8'd0,  3'd2, 3'd0, 3'd1, 3'd4, 1'b1, 1'b0, 1'b0, 1'b0};
    mem[5] = {8'd0,  3'd3, 3'd0, 3'd1, 3'd5, 1'b1, 1'b0, 1'b0, 1'b0};
  end

  assign inst = mem[addr];

endmodule
