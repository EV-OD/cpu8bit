# Lab 2: 8-bit Datapath with ALU

**Name:** Rabin Lamichhane  
**Roll No:** 079BCT065  

## Architecture

- **Control Unit**: PC (program counter) + Decode logic. Reads opcode from instruction, generates control signals (write enable, mux selects, ALU op).
- **Inst Memory**: 256 × 24-bit, loaded from `program.hex` via `$readmemh`.
- **Register File**: 8 × 8-bit, two read ports, one write port. r0 is zero register.
- **2's Complementer**: Computes `~data + 1`.
- **MUX1**: Selects between REGOUT2 and its 2's complement.
- **MUX2**: Selects between MUX1 output and immediate value.
- **ALU**: 8-bit ALU with 16 operations (ADD, SUB, AND, OR, XOR, NAND, NOR, XNOR, PASSA, PASSB, NOTA, NOTB, SLL, SRL, MUL, EQ).

## Data Flow

```
PC → Inst Memory → Control Unit (opcode decode)
                   → readreg1, readreg2, writereg → Register File
                   → ALUOP → ALU
                   → MUX1 sel, MUX2 sel
Reg File → REGOUT1 → ALU (operand B)
Reg File → REGOUT2 → MUX1 → MUX2 → ALU (operand A)
ALU → ALURESULT → Reg File (write data)
```

## Simulation Result

```
r1=10  r2=15  r3=150  r4=240  r5=250  r6=20  r7=7
```

![Datapath Waveform](datapath_waveform.png)

## Files

- `assembler.py` — assembles `.s` → `.hex`
- `program.s` — assembly source
- `program.hex` — assembled output
- `sources/` — control_unit.v, inst_memory.v, reg_file.v, twos_comp.v, mux_2x1.v, alu_8bit.v, datapath.v
- `testbenches/tb_datapath.v`

## How to Run

```bash
cd lab2
python3 assembler.py program.s
iverilog -o tb sources/*.v testbenches/tb_datapath.v
vvp tb
gtkwave datapath.vcd
```
