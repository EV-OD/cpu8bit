set sig_list [list \
  "TOP.clk" \
  "TOP.rst" \
  "TOP.dut.program_counter" \
  "TOP.dut.state" \
  "TOP.dut.instruction" \
  "TOP.dut.cu.opcode" \
  "TOP.dut.write_enable" \
  "TOP.dut.mem_write_enable" \
  "TOP.dut.rf_write_source" \
  "TOP.dut.mem_addr_select" \
  "TOP.dut.read_data_1" \
  "TOP.dut.read_data_2" \
  "TOP.dut.alu.a" \
  "TOP.dut.alu.out" \
  "TOP.dut.mem_addr" \
  "TOP.dut.mem_read_data" \
  "TOP.dut.rf_write_data" \
]

gtkwave::addSignalsFromList $sig_list
gtkwave::/Time/Zoom/Zoom_Full
