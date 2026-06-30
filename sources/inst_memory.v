module inst_memory (
  input  [7:0] addr,
  output [23:0] inst
);

  reg [23:0] mem [0:255];

  // inst = {IMM[7:0], ALUOP[2:0], RR1[2:0], RR2[2:0], WR[2:0], WE, M2S, M1S, X}
  // M2S=1 -> MUX2 = IMM, M2S=0 -> MUX2 = MUX1; M1S=1 -> MUX1 = 2's comp, M1S=0 -> MUX1 = REGOUT2

  integer i;
  initial begin
    for (i = 0; i < 256; i = i + 1) mem[i] = 24'd0;

    // load immediate 10 into r0: ALU = 10 + regs[0](0) = 10
    mem[0] = {8'd10, 3'd0, 3'd0, 3'd0, 3'd0, 1'b1, 1'b1, 1'b0, 1'b0};
    // load immediate 15 into r1: ALU = 15 + regs[1](0) = 15
    mem[1] = {8'd15, 3'd0, 3'd1, 3'd1, 3'd1, 1'b1, 1'b1, 1'b0, 1'b0};
    // r0 + r1 -> r2: MUX2 = REGOUT2 = regs[1](15), ALU = 15 + regs[0](10) = 25
    mem[2] = {8'd0,  3'd0, 3'd0, 3'd1, 3'd2, 1'b1, 1'b0, 1'b0, 1'b0};
    // r1 - r0 -> r3: ALU = regs[1](15) - regs[0](10) = 5
    mem[3] = {8'd0,  3'd1, 3'd0, 3'd1, 3'd3, 1'b1, 1'b0, 1'b0, 1'b0};
    // r1 & r0 -> r4: ALU = regs[1](15) & regs[0](10) = 10
    mem[4] = {8'd0,  3'd2, 3'd0, 3'd1, 3'd4, 1'b1, 1'b0, 1'b0, 1'b0};
    // r1 | r0 -> r5: ALU = regs[1](15) | regs[0](10) = 15
    mem[5] = {8'd0,  3'd3, 3'd0, 3'd1, 3'd5, 1'b1, 1'b0, 1'b0, 1'b0};
  end

  assign inst = mem[addr];

endmodule
