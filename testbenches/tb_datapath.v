`timescale 1ns / 1ps

module tb_datapath;

  reg clk, rst;

  datapath dut (.clk(clk), .rst(rst));

  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (~rst)
      $display("pc=%d  op=%d  state=%d  inst=%h  we=%d mw=%d rfs=%d  alu=%d  r1=%d r2=%d r3=%d",
        dut.program_counter, dut.instruction[15:12], dut.state, dut.instruction,
        dut.write_enable, dut.mem_write_enable, dut.rf_write_source,
        dut.alu.out, dut.rf.registers[1], dut.rf.registers[2], dut.rf.registers[3]);
  end

  initial begin
    $dumpfile("datapath.vcd");
    $dumpvars(0, tb_datapath);

    clk = 0; rst = 1;
    #10 rst = 0;

    #200;

    $display("");
    $display("=== Final register dump ===");
    $display("r0=%d  r1=%d  r2=%d  r3=%d", dut.rf.registers[0], dut.rf.registers[1], dut.rf.registers[2], dut.rf.registers[3]);
    $display("r4=%d  r5=%d  r6=%d  r7=%d", dut.rf.registers[4], dut.rf.registers[5], dut.rf.registers[6], dut.rf.registers[7]);
    $display("mem[5]=%d", dut.dmem.memory[5]);

    $finish;
  end

endmodule
