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

    #170;

    $display("r1=%d  r2=%d  r3=%d  r4=%d  r5=%d  r6=%d  r7=%d",
      dut.rf.regs[1], dut.rf.regs[2], dut.rf.regs[3],
      dut.rf.regs[4], dut.rf.regs[5], dut.rf.regs[6],
      dut.rf.regs[7]);

    $finish;
  end

endmodule
