LOADI r1, 42    # r1 = 42
LOADI r2, 5     # r2 = 5 (address)
SW    r1, [r2]  # mem[5] = 42
LOADI r3, 0     # r3 = 0
LW    r3, [r2]  # r3 = mem[5] = 42
ADD   r4, r3, r1  # r4 = 42 + 42 = 84
