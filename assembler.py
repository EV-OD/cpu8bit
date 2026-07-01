import sys

# ---------------------------------------------------------------------------
# Instruction format:  {IMM[7:0], OPCODE[3:0], RS1[2:0], RS2[2:0], RD[2:0], X, X, X}
#                      [23:16]   [15:12]     [11:9]   [8:6]     [5:3]    [2] [1] [0]
#
# Control unit decodes opcode and generates control signals:
#
#   Opcodes 0-12 (ALU ops):
#     readreg1 = RS1, readreg2 = RS2, writereg = RD
#     ALUOP = opcode,  WE = 1,  M2S = 0,  M1S = 0
#     ALU = regs[RS2] op regs[RS1]  →  RD
#
#   Opcode 13 (LW): load word from memory
#     Load mem[regs[RS1]] into RD  (2 cycles)
#
#   Opcode 14 (SW): store word to memory
#     Store regs[RS1] into mem[regs[RS2]]  (2 cycles)
#
#   Opcode 15 (LOADI):
#     readreg1 = 0 (force r0), writereg = RD
#     ALUOP = ADD,  WE = 1,  M2S = 1,  M1S = 0
#     ALU = IMM + regs[0]  →  RD
#
# Mnemonic  OPCODE  Assembly
# ---------------------------------------------------------------------------
# ADD       0       ADD   rd, rs1, rs2    rd = rs1 + rs2
# SUB       1       SUB   rd, rs1, rs2    rd = rs1 - rs2
# AND       2       AND   rd, rs1, rs2    rd = rs1 & rs2
# OR        3       OR    rd, rs1, rs2    rd = rs1 | rs2
# XOR       4       XOR   rd, rs1, rs2    rd = rs1 ^ rs2
# NAND      5       NAND  rd, rs1, rs2    rd = ~(rs1 & rs2)
# NOR       6       NOR   rd, rs1, rs2    rd = ~(rs1 | rs2)
# XNOR      7       XNOR  rd, rs1, rs2    rd = ~(rs1 ^ rs2)
# PASSA     8       PASSA rd, rs1         rd = rs1
# PASSB     9       PASSB rd, rs2         rd = rs2
# NOTA      10      NOTA  rd, rs1         rd = ~rs1
# NOTB      11      NOTB  rd, rs2         rd = ~rs2
# SLL       12      SLL   rd, rs1         rd = rs1 << 1
# LW        13      LW    rd, [rs1]       rd = mem[rs1]        (2 cycles)
# SW        14      SW    rs1, [rs2]      mem[rs2] = rs1       (2 cycles)
# LOADI     15      LOADI rd, imm         rd = imm
# ---------------------------------------------------------------------------

ALU_MAP = {
    "ADD": 0, "SUB": 1, "AND": 2, "OR": 3, "XOR": 4,
    "NAND": 5, "NOR": 6, "XNOR": 7,
    "PASSA": 8, "PASSB": 9, "NOTA": 10, "NOTB": 11,
    "SLL": 12,
}

MEM_MAP = {"LW": 13, "SW": 14}


def assemble_line(line):
    line = line.strip()
    if not line or line.startswith("#"):
        return None
    if "#" in line:
        line = line.split("#")[0].strip()
    if not line:
        return None

    parts = line.replace(",", " ").replace("[", " ").replace("]", " ").split()
    print(parts)
    mne = parts[0].upper()

    if mne == "LOADI":
        rd = int(parts[1][1:])
        imm = int(parts[2])
        return (imm << 16) | (15 << 12) | (0 << 9) | (rd << 6) | (rd << 3)

    if mne in ALU_MAP:
        op = ALU_MAP[mne]
        rd = int(parts[1][1:])
        if mne in ("PASSB", "NOTB"):
            rs2 = int(parts[2][1:])
            return (0 << 16) | (op << 12) | (rs2 << 9) | (0 << 6) | (rd << 3)
        rs1 = int(parts[2][1:])
        rs2 = int(parts[3][1:]) if len(parts) > 3 else 0
        return (0 << 16) | (op << 12) | (rs2 << 9) | (rs1 << 6) | (rd << 3)

    if mne in MEM_MAP:
        op = MEM_MAP[mne]
        if mne == "LW":
            rd = int(parts[1][1:])
            rs1 = int(parts[2][1:])
            return (0 << 16) | (op << 12) | (rs1 << 9) | (0 << 6) | (rd << 3)
        else:
            rs1 = int(parts[1][1:])
            rs2 = int(parts[2][1:])
            return (0 << 16) | (op << 12) | (rs1 << 9) | (rs2 << 6) | (0 << 3)

    print(f"unknown: {mne}", file=sys.stderr)
    return None


def assemble(source, output):
    words = []
    if isinstance(source, str) and "\n" in source:
        lines = source.split("\n")
    else:
        with open(source) as f:
            lines = f.readlines()

    for line in lines:
        w = assemble_line(line)
        if w is not None:
            words.append(w)

    with open(output, "w") as f:
        for w in words:
            f.write(f"{w:06x}\n")
    print(f"{len(words)} instructions -> {output}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 assembler.py input.s [output.hex]")
        sys.exit(1)

    src = sys.argv[1]
    out = sys.argv[2] if len(sys.argv) > 2 else src.rsplit(".", 1)[0] + ".hex"
    assemble(src, out)
