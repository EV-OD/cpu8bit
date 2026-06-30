`timescale 1ns / 1ps

module tb_datapath;

  reg clk, rst;

  datapath dut (.clk(clk), .rst(rst));

  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (~rst)
      $display("pc=%d  opcode=%d  state=%d  inst=%h  we=%d mem_we=%d rf_src=%d  alu_out=%d",
        dut.pc, dut.inst[15:12], dut.state_debug, dut.inst,
        dut.write_en, dut.mem_we, dut.rf_wr_src, dut.alu.out);
  end

  initial begin
    $dumpfile("datapath.vcd");
    $dumpvars(0, tb_datapath);

    clk = 0; rst = 1;
    #10 rst = 0;

    #100;

    $display("r1=%d  r2=%d  r3=%d  r4=%d",
      dut.rf.regs[1], dut.rf.regs[2],
      dut.rf.regs[3], dut.rf.regs[4]);
    $display("mem[5]=%d", dut.dmem.mem[5]);

    $finish;
  end

endmodule
