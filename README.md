# Lab 2: 8-bit CPU with ALU, Data Memory & FSM

**Name:** Rabin Lamichhane  
**Roll No:** 079BCT065  

## Architecture

- **Control Unit**: Decodes 24-bit instruction, generates control signals. Contains 2-state FSM (IDLE/MEM) for multi-cycle LW/SW.
- **Inst Memory**: 256 × 24-bit, loaded from `program.hex` via `$readmemh`.
- **Register File**: 8 × 8-bit, two async read ports, one sync write port (posedge). Initialised to 0.
- **Data Memory**: 256 × 8-bit, async read, sync write (posedge).
- **ALU**: 8-bit with 16 operations (ADD, SUB, AND, OR, XOR, NAND, NOR, XNOR, PASSA, PASSB, NOTA, NOTB, SLL, SRL, MUL, EQ).
- **2's Complement**: Computes `~data + 1`.

### Control Signals

| Signal | Width | Function |
|--------|-------|----------|
| `read_addr_1/2` | 3 | Register file read addresses |
| `write_addr` | 3 | Register file write address |
| `write_enable` | 1 | Write to register file |
| `alu_op` | 4 | ALU operation select |
| `mux1_select` | 1 | 0=reg, 1=twos complement |
| `mux2_select` | 1 | 0=ALU input, 1=immediate |
| `mem_write_enable` | 1 | Write to data memory |
| `rf_write_source` | 1 | 0=ALU result, 1=data memory |
| `mem_addr_select` | 1 | 0=regout1, 1=regout2 |

### FSM

| State | Behaviour |
|-------|-----------|
| IDLE | ALU/LOADI execute in 1 cycle. LW/SW: set up operands, goto MEM. PC increments on negedge. |
| MEM | PC stalled. LW: reg_file ← data_mem on posedge. SW: data_mem ← regout1 on posedge. Return to IDLE. |

## Instruction Format

```
bits:  [23:16]  [15:12]  [11:9]  [8:6]  [5:3]  [2:0]
        IMM     OPCODE    RS1     RS2    RD     unused
```

| Opc | Mnemonic | Syntax | Cycles |
|-----|----------|--------|--------|
| 0 | ADD | `ADD rd, rs1, rs2` | 1 |
| 1 | SUB | `SUB rd, rs1, rs2` | 1 |
| 2 | AND | `AND rd, rs1, rs2` | 1 |
| 3 | OR | `OR rd, rs1, rs2` | 1 |
| 4 | XOR | `XOR rd, rs1, rs2` | 1 |
| 5 | NAND | `NAND rd, rs1, rs2` | 1 |
| 6 | NOR | `NOR rd, rs1, rs2` | 1 |
| 7 | XNOR | `XNOR rd, rs1, rs2` | 1 |
| 8 | PASSA | `PASSA rd, rs1` | 1 |
| 9 | PASSB | `PASSB rd, rs2` | 1 |
| 10 | NOTA | `NOTA rd, rs1` | 1 |
| 11 | NOTB | `NOTB rd, rs2` | 1 |
| 12 | SLL | `SLL rd, rs1` | 1 |
| 13 | LW | `LW rd, [rs1]` | 2 |
| 14 | SW | `SW rs1, [rs2]` | 2 |
| 15 | LOADI | `LOADI rd, imm` | 1 |

## Data Flow

```
PC → Inst Memory → Control Unit (opcode + FSM decode)
                    │
                    ├→ readreg1/2 → Register File → read_data_1/2
                    ├→ alu_op
                    ├→ mux1/mux2_select
                    ├→ mem_addr_select → addr_mux
                    ├→ rf_write_source → write_data_mux
                    └→ mem_write_enable → Data Memory

ALU: a = mux2_select ? immediate : (mux1_select ? twos(regout2) : regout2)
     b = regout1
     out → write_data_mux → Register File write_data

Data Memory: addr = mem_addr_select ? regout2 : regout1
             write_data = regout1
```

## Simulation Result

```
r0=10  r1=13  r2= 3  r3=13
r4= 7  r5= 2  r6=11  r7= 9
mem[5]=13
```


![Datapath Waveform](datapath_waveform.png)

## Files

- `sources/control_unit.v` — instruction decode, FSM, PC logic, control signals
- `sources/datapath.v` — top-level datapath wiring
- `sources/alu_8bit.v` — 8-bit ALU with 16 operations
- `sources/reg_file.v` — 8 × 8 register file
- `sources/data_mem.v` — 256 × 8 data memory
- `sources/inst_memory.v` — 256 × 24 instruction ROM
- `sources/twos_comp.v` — 2's complement
- `assembler.py` — assembles `.s` → `.hex`
- `program.s` — assembly source
- `program.hex` — assembled output
- `testbenches/tb_datapath.v` — testbench with VCD dump
- `waves.tcl` — GTKWave signal list script
- `instruction.md` — instruction encoding table

## How to Run

```bash
cd lab2
python3 assembler.py program.s
iverilog -o tb sources/*.v testbenches/tb_datapath.v
vvp tb
gtkwave datapath.vcd
```
