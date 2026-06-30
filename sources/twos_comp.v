module twos_comp (
  input  [7:0] data,
  output [7:0] result
);

  assign result = ~data + 8'd1;

endmodule
