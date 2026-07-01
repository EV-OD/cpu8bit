# ============================================================
# Load test values
LOADI r1, 10       # r1 = 10
LOADI r2, 3        # r2 = 3

# Binary ALU ops: rd = rs1 op rs2
ADD   r3, r1, r2   # r3 = 10 + 3 = 13
SUB   r4, r1, r2   # r4 = 10 - 3 = 7
AND   r5, r1, r2   # r5 = 10 & 3 = 2
OR    r6, r1, r2   # r6 = 10 | 3 = 11
XOR   r7, r1, r2   # r7 = 10 ^ 3 = 9

NAND  r0, r1, r2   # r0 = ~(10 & 3) = ~2 = 253
NOR   r0, r1, r2   # r0 = ~(10 | 3) = ~11 = 244
XNOR  r0, r1, r2   # r0 = ~(10 ^ 3) = ~9 = 246

# Unary ALU ops: rd = op rs1
PASSA r0, r3       # r0 = r3 = 13
PASSB r0, r4       # r0 = r4 = 7
NOTA  r0, r3       # r0 = ~13 = 242
NOTB  r0, r4       # r0 = ~7 = 248
SLL   r0, r3       # r0 = 13 << 1 = 26

# Memory store / load
LOADI r0, 5        # r0 = 5 (address)
SW    r3, [r0]     # mem[5] = r3 = 13
LW    r1, [r0]     # r1 = mem[5] = 13
