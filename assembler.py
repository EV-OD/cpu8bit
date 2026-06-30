import sys

# ---------------------------------------------------------------------------
# Instruction format:  {IMM[7:0], ALUOP[3:0], RR1[2:0], RR2[2:0], WR[2:0], WE, M2S, M1S}
#                      [23:16]   [15:12]     [11:9]    [8:6]     [5:3]     [2] [1]  [0]
# ALU = (M2S ? IMM : (M1S ? ~REGOUT2+1 : REGOUT2))  op  REGOUT1
#
# Assembly syntax:  OP rd, rs1, rs2
# ALU a = regs[RR2], ALU b = regs[RR1]  →  RR2=rs1, RR1=rs2
#
# Mnemonic  ALUOP  M2S  M1S  ALU operation          Assembly
# ---------------------------------------------------------------------------
# LOADI     ADD    1    0    IMM + 0 → rd            LOADI rd, imm
# ADD       ADD    0    0    rs1 + rs2 → rd          ADD   rd, rs1, rs2
# SUB       SUB    0    0    rs1 - rs2 → rd          SUB   rd, rs1, rs2
# AND       AND    0    0    rs1 & rs2 → rd          AND   rd, rs1, rs2
# OR        OR     0    0    rs1 | rs2 → rd          OR    rd, rs1, rs2
# XOR       XOR    0    0    rs1 ^ rs2 → rd          XOR   rd, rs1, rs2
# NAND      NAND   0    0    ~(rs1 & rs2) → rd       NAND  rd, rs1, rs2
# NOR       NOR    0    0    ~(rs1 | rs2) → rd       NOR   rd, rs1, rs2
# XNOR      XNOR   0    0    ~(rs1 ^ rs2) → rd       XNOR  rd, rs1, rs2
# PASSA     PASSA  0    0    rs1 → rd                PASSA rd, rs1
# PASSB     PASSB  0    0    rs2 → rd                PASSB rd, rs2
# NOTA      NOTA   0    0    ~rs1 → rd               NOTA  rd, rs1
# NOTB      NOTB   0    0    ~rs2 → rd               NOTB  rd, rs2
# SLL       SLL    0    0    rs1 << 1 → rd           SLL   rd, rs1
# SRL       SRL    0    0    rs1 >> 1 → rd           SRL   rd, rs1
# MUL       MUL    0    0    rs1 * rs2 → rd          MUL   rd, rs1, rs2
# EQ        EQ     0    0    (rs1 == rs2) → rd       EQ    rd, rs1, rs2
# ---------------------------------------------------------------------------

ALU_MAP = {
    "ADD": 0, "SUB": 1, "AND": 2, "OR": 3, "XOR": 4,
    "NAND": 5, "NOR": 6, "XNOR": 7,
    "PASSA": 8, "PASSB": 9, "NOTA": 10, "NOTB": 11,
    "SLL": 12, "SRL": 13, "MUL": 14, "EQ": 15,
}


def assemble_line(line):
    line = line.strip()
    if not line or line.startswith("#"):
        return None
    if "#" in line:
        line = line.split("#")[0].strip()
    if not line:
        return None

    parts = line.replace(",", " ").split()
    mne = parts[0].upper()

    if mne == "LOADI":
        rd = int(parts[1][1:])
        imm = int(parts[2])
        return (imm << 16) | (0 << 12) | (0 << 9) | (rd << 6) | (rd << 3) | (1 << 2) | (1 << 1) | (0 << 0)

    if mne in ALU_MAP:
        op = ALU_MAP[mne]
        rd = int(parts[1][1:])
        rs1 = int(parts[2][1:])   # RR2 = rs1  (ALU a)
        rs2 = int(parts[3][1:]) if len(parts) > 3 else 0  # RR1 = rs2 (ALU b)
        return (0 << 16) | (op << 12) | (rs2 << 9) | (rs1 << 6) | (rd << 3) | (1 << 2) | (0 << 1) | (0 << 0)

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
