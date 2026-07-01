## Instruction Format

```
bits:  [23:16]  [15:12]  [11:9]  [8:6]  [5:3]  [2:0]
        IMM     OPCODE    RS1     RS2    RD     unused
```

## Field Usage by Instruction

| # | Mnemonic | Syntax | IMM [23:16] | RS1 [11:9] | RS2 [8:6] | RD [5:3] |
|---|----------|--------|-------------|------------|-----------|----------|
| 0 | ADD | `ADD rd, rs1, rs2` | 0 | rs2 | rs1 | rd |
| 1 | SUB | `SUB rd, rs1, rs2` | 0 | rs2 | rs1 | rd |
| 2 | AND | `AND rd, rs1, rs2` | 0 | rs2 | rs1 | rd |
| 3 | OR | `OR rd, rs1, rs2` | 0 | rs2 | rs1 | rd |
| 4 | XOR | `XOR rd, rs1, rs2` | 0 | rs2 | rs1 | rd |
| 5 | NAND | `NAND rd, rs1, rs2` | 0 | rs2 | rs1 | rd |
| 6 | NOR | `NOR rd, rs1, rs2` | 0 | rs2 | rs1 | rd |
| 7 | XNOR | `XNOR rd, rs1, rs2` | 0 | rs2 | rs1 | rd |
| 8 | PASSA | `PASSA rd, rs1` | 0 | 0 | rs1 | rd |
| 9 | PASSB | `PASSB rd, rs2` | 0 | 0 | rs2 | rd |
| 10 | NOTA | `NOTA rd, rs1` | 0 | 0 | rs1 | rd |
| 11 | NOTB | `NOTB rd, rs2` | 0 | 0 | rs2 | rd |
| 12 | SLL | `SLL rd, rs1` | 0 | 0 | rs1 | rd |
| 13 | LW | `LW rd, [rs1]` | 0 | rs1 | 0 | rd |
| 14 | SW | `SW rs1, [rs2]` | 0 | rs1 | rs2 | 0 |
| 15 | LOADI | `LOADI rd, imm` | imm | 0 | rd | rd |

**Note:** RS1 [11:9] maps to CU `readreg1`, RS2 [8:6] maps to `readreg2`. The ALU computes `regout1 op regout2`, so `ADD r3, r0, r1` gives r3 = r0 + r1.
