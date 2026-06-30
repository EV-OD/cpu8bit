module inst_memory (
  input  [7:0] addr,
  output [23:0] inst
);

  reg [23:0] mem [0:255];

  integer i;
  initial begin
    for (i = 0; i < 256; i = i + 1) mem[i] = 24'd0;
    $readmemh("program.hex", mem);
  end

  assign inst = mem[addr];

endmodule
