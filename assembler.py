import sys

# ---------------------------------------------------------------------------
# Instruction format:  {IMM[7:0], ALUOP[2:0], RR1[2:0], RR2[2:0], WR[2:0], WE, M2S, M1S, X}
#                      [23:16]   [15:13]     [12:10]   [9:7]     [6:4]     [3] [2]  [1]  [0]
# ALU = (M2S ? IMM : (M1S ? ~REGOUT2+1 : REGOUT2))  op  REGOUT1
#
# Mnemonic    ALUOP  M2S  M1S  WE  Encoding                  Assembly
# ---------------------------------------------------------------------------
# LOADI       ADD    1    0    1   IMM+0 → rd                LOADI rd, imm
# ADD         ADD    0    0    1   rs2 + rs1 → rd            ADD  rd, rs1, rs2
# SUB         SUB    0    0    1   rs2 - rs1 → rd            SUB  rd, rs1, rs2
# AND         AND    0    0    1   rs2 & rs1 → rd            AND  rd, rs1, rs2
# OR          OR     0    0    1   rs2 | rs1 → rd            OR   rd, rs1, rs2
# XOR         XOR    0    0    1   rs2 ^ rs1 → rd            XOR  rd, rs1, rs2
# SLL         SLL    0    0    1   rs2 << 1 → rd             SLL  rd, rs1
# SRL         SRL    0    0    1   rs2 >> 1 → rd             SRL  rd, rs1
# NOT         NOT    0    0    1   ~rs2 → rd                  NOT  rd, rs1
# ---------------------------------------------------------------------------

INST = [
    # (mnemonic, aluop, m2s, m1s)
    ("LOADI", "ADD", 1, 0),
    ("ADD",   "ADD", 0, 0),
    ("SUB",   "SUB", 0, 0),
    ("AND",   "AND", 0, 0),
    ("OR",    "OR",  0, 0),
    ("XOR",   "XOR", 0, 0),
    ("SLL",   "SLL", 0, 0),
    ("SRL",   "SRL", 0, 0),
    ("NOT",   "NOT", 0, 0),
]

ALU_MAP = {"ADD": 0, "SUB": 1, "AND": 2, "OR": 3, "XOR": 4, "SLL": 5, "SRL": 6, "NOT": 7}
MNEMONIC_MAP = {row[0]: row for row in INST}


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
        op = ALU_MAP["ADD"]
        return (imm << 16) | (op << 13) | (0 << 10) | (rd << 7) | (rd << 4) | (1 << 3) | (1 << 2) | (0 << 1)

    if mne in MNEMONIC_MAP:
        _, aluop_name, _, _ = MNEMONIC_MAP[mne]
        op = ALU_MAP[aluop_name]
        rd = int(parts[1][1:])
        rs1 = int(parts[2][1:])
        rs2 = int(parts[3][1:]) if len(parts) > 3 else 0
        # ALU = regs[RR2] op regs[RR1]  →  RR2=rs1, RR1=rs2
        return (0 << 16) | (op << 13) | (rs2 << 10) | (rs1 << 7) | (rd << 4) | (1 << 3) | (0 << 2) | (0 << 1)

    print(f"unknown instruction: {mne}", file=sys.stderr)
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
