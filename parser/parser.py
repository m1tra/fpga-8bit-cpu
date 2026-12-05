import sys

"""
Написание полноценного транслятора не входит в задачи проекта
Написал просто чтобы упростить себе работу и тестирование
"""

OPCODES = {
    "add":   0x00,
    "sub":   0x01,
    "load":  0x02,
    "store": 0x03,
    "ldi":   0x04,
    "jump":  0x05,
    "bec":   0x06,
    "benc":  0x07,
    "bev":   0x08,
    "benv":  0x09,
    "ben":   0x0A,
    "benn":  0x0B,
    "bez":   0x0C,
    "benz":  0x0D,
    "halt":  0x0E,
    "nop":   0x0F,
    "in":    0x10,
    "out":   0x11,
}

with open(sys.argv[1]) as source, open(sys.argv[2], "w") as output:
    for line in source:
        line = line.split(";")[0].strip().lower()
        if not line:
            continue

        parts = line.replace("[", "").replace("]", "").split()
        command = parts[0]

        output.write(f"{OPCODES[command]:02X}\n")

        if command not in ("halt", "nop"):
            operand = int(parts[1], 0)
            output.write(f"{operand & 0xFF:02X}\n")