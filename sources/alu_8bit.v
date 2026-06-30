module alu_8bit (
  input  [7:0] a,
  input  [7:0] b,
  input  [3:0] op,
  output [7:0] out
);

  assign out = (op == 4'd0)  ? a + b :
               (op == 4'd1)  ? a - b :
               (op == 4'd2)  ? a & b :
               (op == 4'd3)  ? a | b :
               (op == 4'd4)  ? a ^ b :
               (op == 4'd5)  ? ~(a & b) :
               (op == 4'd6)  ? ~(a | b) :
               (op == 4'd7)  ? ~(a ^ b) :
               (op == 4'd8)  ? a :
               (op == 4'd9)  ? b :
               (op == 4'd10) ? ~a :
               (op == 4'd11) ? ~b :
               (op == 4'd12) ? a << 1 :
               (op == 4'd13) ? a >> 1 :
               (op == 4'd14) ? a * b :
               (op == 4'd15) ? (a == b ? 8'd1 : 8'd0) : 8'd0;

endmodule
