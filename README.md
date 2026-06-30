# Lab 2: 8-bit Datapath with ALU

**Name:** Rabin Lamichhane  
**Roll No:** 079BCT065  

## Architecture

- **Control Unit**: PC (program counter) + Decode logic. Extracts control signals from 24-bit instruction.
- **Inst Memory**: Stores 24-bit instructions, addressed by PC.
- **Register File**: 8 × 8-bit registers with two read ports, one write port.
- **2's Complementer**: Computes two's complement of 8-bit value.
- **MUX1**: Selects between register output and its 2's complement.
- **MUX2**: Selects between MUX1 output and immediate value.
- **ALU**: 8-bit ALU with 8 operations (ADD, SUB, AND, OR, XOR, SLL, SRL, NOT).

## Data Flow

```
PC → Inst Memory → Control Unit → Reg File (read addresses, write enable)
                                 → MUX2 sel, MUX1 sel, ALU op, Immediate
Reg File → REGOUT1 → ALU (operand B)
Reg File → REGOUT2 → MUX1 (raw or 2's complement) → MUX2 (or immediate) → ALU (operand A)
ALU → ALURESULT → Reg File (write data)
```

## Simulation Result

```
r0=10  r1=15  r2=25  r3=5  r4=10  r5=15
```

![Datapath Waveform](datapath_waveform.png)

## Files

- `sources/control_unit.v`, `inst_memory.v`, `reg_file.v`, `twos_comp.v`, `mux_2x1.v`, `alu_8bit.v`, `datapath.v`
- `testbenches/tb_datapath.v`

## How to Run

```bash
cd lab1
iverilog -o tb sources/*.v testbenches/tb_datapath.v
vvp tb
gtkwave datapath.vcd
```
