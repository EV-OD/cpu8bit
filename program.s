# r0 is zero register (always 0, do not write to it)

LOADI r1, 10     # r1 = 10
LOADI r2, 15     # r2 = 15

ADD   r3, r1, r2 # r3 = r1 + r2 = 25
SUB   r4, r2, r1 # r4 = r2 - r1 = 5
AND   r5, r1, r2 # r5 = r1 & r2 = 10
OR    r6, r1, r2 # r6 = r1 | r2 = 15
XOR   r7, r1, r2 # r7 = r1 ^ r2 = 5

NAND  r3, r1, r2 # r3 = ~(r1 & r2) = 245
NOR   r4, r1, r2 # r4 = ~(r1 | r2) = 240
XNOR  r5, r1, r2 # r5 = ~(r1 ^ r2) = 250

SLL   r6, r1     # r6 = r1 << 1 = 20
SRL   r7, r2     # r7 = r2 >> 1 = 7

MUL   r3, r1, r2 # r3 = r1 * r2 = 150
EQ    r4, r1, r2 # r4 = (r1 == r2) = 0
EQ    r5, r1, r1 # r5 = (r1 == r1) = 1
