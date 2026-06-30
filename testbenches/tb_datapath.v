// Instruction format: {IMM[7:0], ALUOP[2:0], RR1[2:0], RR2[2:0], WR[2:0], WE, M2S, M1S, X}
// M2S=1 -> MUX2 selects IMM, M2S=0 -> MUX2 selects MUX1 output
// M1S=1 -> MUX1 selects 2's complement, M1S=0 -> MUX1 selects REGOUT2

`timescale 1ns / 1ps

module tb_datapath;

  reg clk, rst;

  datapath dut (.clk(clk), .rst(rst));

  always #5 clk = ~clk;

  initial begin
    $dumpfile("datapath.vcd");
    $dumpvars(0, tb_datapath);

    clk = 0; rst = 1;
    #10 rst = 0;

    // Instruction 0: load immediate 10 into r0
    //   IMM=10, ALUOP=ADD, RR1=0, RR2=0, WR=0, WE=1, M2S=1, M1S=0
    //   ALU = IMM(10) + regs[0](0) = 10
    // Instruction 1: load immediate 15 into r1
    //   IMM=15, ALUOP=ADD, RR1=1, RR2=1, WR=1, WE=1, M2S=1, M1S=0
    //   ALU = IMM(15) + regs[1](0) = 15
    // Instruction 2: r0 + r1 -> r2
    //   IMM=0, ALUOP=ADD, RR1=0, RR2=1, WR=2, WE=1, M2S=0, M1S=0
    //   MUX2 = MUX1 = REGOUT2 = regs[1](15), ALU = 15 + regs[0](10) = 25
    // Instruction 3: r1 - r0 -> r3
    //   IMM=0, ALUOP=SUB, RR1=0, RR2=1, WR=3, WE=1, M2S=0, M1S=0
    //   ALU = regs[1](15) - regs[0](10) = 5
    // Instruction 4: r1 & r0 -> r4
    //   IMM=0, ALUOP=AND, RR1=0, RR2=1, WR=4, WE=1, M2S=0, M1S=0
    //   ALU = regs[1](15) & regs[0](10) = 10
    // Instruction 5: r1 | r0 -> r5
    //   IMM=0, ALUOP=OR, RR1=0, RR2=1, WR=5, WE=1, M2S=0, M1S=0
    //   ALU = regs[1](15) | regs[0](10) = 15

    #80;

    $display("r0=%d  r1=%d  r2=%d  r3=%d  r4=%d  r5=%d",
      dut.rf.regs[0], dut.rf.regs[1], dut.rf.regs[2],
      dut.rf.regs[3], dut.rf.regs[4], dut.rf.regs[5]);

    $finish;
  end

endmodule
