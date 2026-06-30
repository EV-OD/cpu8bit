`timescale 1ns / 1ps

module tb_datapath;

  reg clk, rst;

  datapath dut (.clk(clk), .rst(rst));

  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (~rst)
      $display("pc=%d  opcode=%d  state=%d  inst=%h  we=%d mem_we=%d rf_src=%d  alu_out=%d",
        dut.program_counter, dut.instruction[15:12], dut.state, dut.instruction,
        dut.write_enable, dut.mem_write_enable, dut.rf_write_source, dut.alu.out);
  end

  initial begin
    $dumpfile("datapath.vcd");
    $dumpvars(0, tb_datapath);

    clk = 0; rst = 1;
    #10 rst = 0;

    #100;

    $display("r1=%d  r2=%d  r3=%d  r4=%d",
      dut.rf.registers[1], dut.rf.registers[2],
      dut.rf.registers[3], dut.rf.registers[4]);
    $display("mem[5]=%d", dut.dmem.memory[5]);

    $finish;
  end

endmodule
