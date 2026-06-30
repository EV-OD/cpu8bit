import sys

ALUOP = {"ADD": 0, "SUB": 1, "AND": 2, "OR": 3, "XOR": 4, "SLL": 5, "SRL": 6, "NOT": 7}

def assemble_line(line):
    line = line.strip()
    if not line or line.startswith("#"):
        return None
    if "#" in line:
        line = line.split("#")[0].strip()
    if not line:
        return None

    parts = line.replace(",", " ").split()
    mnemonic = parts[0].upper()

    if mnemonic == "LOADI":
        rd = int(parts[1][1:])
        imm = int(parts[2])
        return (imm << 16) | (ALUOP["ADD"] << 13) | (0 << 10) | (rd << 7) | (rd << 4) | (1 << 3) | (1 << 2) | (0 << 1)

    if mnemonic in ALUOP:
        op = ALUOP[mnemonic]
        rd = int(parts[1][1:])
        rs1 = int(parts[2][1:])  # 1st source -> ALU b (regout1 = regs[RR1])
        rs2 = int(parts[3][1:]) if len(parts) > 3 else 0  # 2nd source -> ALU a (mux2_out = regs[RR2])
        # ALU = a op b = regs[RR2] op regs[RR1]; so RR2=rs1, RR1=rs2 for rs1 op rs2
        return (0 << 16) | (op << 13) | (rs2 << 10) | (rs1 << 7) | (rd << 4) | (1 << 3) | (0 << 2) | (0 << 1)

    print(f"Unknown: {mnemonic}", file=sys.stderr)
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
