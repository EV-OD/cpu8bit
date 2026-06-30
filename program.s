# r0 is always 0 (zero register, do not write to it)

LOADI r1, 10    # r1 = 10
LOADI r2, 15    # r2 = 15
ADD   r3, r1, r2  # r3 = r1 + r2 = 25
SUB   r4, r2, r1  # r4 = r2 - r1 = 5
AND   r5, r1, r2  # r5 = r1 & r2 = 10
OR    r6, r1, r2  # r6 = r1 | r2 = 15
