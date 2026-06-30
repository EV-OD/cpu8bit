`timescale 1ns / 1ps

module tb_datapath;

  reg clk, rst;

  datapath dut (.clk(clk), .rst(rst));

  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (~rst)
      $display("pc=%d  opcode=%d  inst=%h  rr1=%d rr2=%d wr=%d we=%d aluop=%d m2s=%d m1s=%d  alu_a=%d alu_b=%d alu_out=%d",
        dut.pc, dut.inst[15:12], dut.inst,
        dut.readreg1, dut.readreg2, dut.writereg,
        dut.write_en, dut.aluop, dut.mux2_sel, dut.mux1_sel,
        dut.alu.a, dut.alu.b, dut.alu.out);
  end

  initial begin
    $dumpfile("datapath.vcd");
    $dumpvars(0, tb_datapath);

    clk = 0; rst = 1;
    #10 rst = 0;

    #170;

    $display("r1=%d  r2=%d  r3=%d  r4=%d  r5=%d  r6=%d  r7=%d",
      dut.rf.regs[1], dut.rf.regs[2], dut.rf.regs[3],
      dut.rf.regs[4], dut.rf.regs[5], dut.rf.regs[6],
      dut.rf.regs[7]);

    $finish;
  end

endmodule
