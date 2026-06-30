module alu_8bit (
  input  [7:0] a,
  input  [7:0] b,
  input  [2:0] op,
  output [7:0] out
);

  assign out = (op == 3'd0) ? a + b :
               (op == 3'd1) ? a - b :
               (op == 3'd2) ? a & b :
               (op == 3'd3) ? a | b :
               (op == 3'd4) ? a ^ b :
               (op == 3'd5) ? a << 1 :
               (op == 3'd6) ? a >> 1 :
               (op == 3'd7) ? ~a : 8'd0;

endmodule
