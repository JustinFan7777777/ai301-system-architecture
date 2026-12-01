# Lab 12 — Logisim Processor (Student Version)

## Overview

`processor_student.circ` is a single-cycle MIPS processor with **three multiplexers and all of their wires removed**. Your job is to rebuild the missing MUXes and reconnect the signals so the processor runs correctly.

Do **not** look at the original `processor.circ` — the goal is to work out the connections yourself.

## Files in this package

| File | Purpose |
|------|---------|
| `processor_student.circ` | The circuit you will edit (open this in Logisim) |
| `cpu32.circ` | Library: InstructionDecode, Registers, SignExtend, ALU, ALUadd |
| `misc32.circ` | Library: WordAddress |
| `instruction.txt` | Program image to load into Instruction Memory |
| `data.txt` | Data image to load into Data Memory |

Keep all files in the **same folder** — Logisim resolves the libraries by filename.

## About the library files

`cpu32.circ` and `misc32.circ` are **Logisim libraries**, not complete processors on their own. Think of them as boxes of pre-built parts that `processor_student.circ` calls. You do not need to open or edit them for this task — just keep them beside the main circuit.

**`cpu32.circ` — CPU building blocks (7 subcircuits):**

| Subcircuit | Function |
|------------|----------|
| `InstructionDecode` | Splits a 32-bit MIPS instruction into op, rs, rt, rd, shamt, funct, immediate, address |
| `Registers` | 32 × 32-bit register file, 2 read ports + 1 write port (Clock / Clear / RegWrite) |
| `ALU` | 32-bit arithmetic/logic unit, 4-bit operation code, outputs Result / Zero / Overflow |
| `ALUadd` | Standalone 32-bit adder, used to compute PC+4 |
| `SignExtend` | Sign-extends the 16-bit immediate to 32 bits |
| `ShiftLeft2` | Shifts left by 2 bits (branch target address) |
| `JumpAddress` | Builds a jump address from PC+4 and the 26-bit address field |

**`misc32.circ` — small helper blocks (8 subcircuits):**

| Subcircuit | Function |
|------------|----------|
| `GetSign` | Takes the sign bit of a 32-bit value |
| `SetLSB` | Sets the least-significant bit |
| `Zero` | Detects whether a 32-bit value is all zero |
| `Overflow` | Detects arithmetic overflow |
| `Registers4`, `Registers4Z` | Tiny 4-entry register files used inside `Registers` (Z adds clear) |
| `WordAddress` | Converts a byte address to a word address (shift right by 2) — the one helper the main circuit calls directly |
| `MemoryData` | Shapes data for memory reads and writes |

**How the three files fit together:**

```
processor_student.circ
   ├── cpu32.circ: ALU, ALUadd, InstructionDecode, Registers, SignExtend
   └── misc32.circ: WordAddress
cpu32.circ internally reuses misc32.circ:
   ├── Registers → Registers4, Registers4Z
   └── ALU       → GetSign, SetLSB, Zero, Overflow
```

They are read-only dependencies. Rebuilding the three MUXes never requires changing either library.

## Your task

Three gaps are marked in the circuit with small labels `(1)`, `(2)`, `(3)`. At each gap, place a 2-to-1 multiplexer with **Data Bits = 32**, then wire all four pins (two data inputs, one select, one output).

| Mark | MUX to rebuild | Select signal | Grid location |
|------|----------------|---------------|---------------|
| `(1)` | Branch MUX | `Branch` | (800, 200) — upper right |
| `(2)` | ALUSrc MUX | `ALUSrc` | (660, 390) — center right |
| `(3)` | Write-back MUX | `MemtoReg` | (870, 580) — lower right |

The 5-bit `RegDst` MUX near the instruction decoder is **left intact and fully wired** — use it as an example of how a MUX is placed and connected.

For each gap, work out:
1. Which two 32-bit signals feed the MUX inputs.
2. Which control signal drives `sel`.
3. Where the MUX output should go.

## How to run

1. Open `processor_student.circ` in **Logisim 2.7.1** (older versions may not load the file).
2. Rebuild the three MUXes as described above.
3. Right-click **Instruction Memory** → *Load Image…* → choose `instruction.txt`.
4. Right-click **Data Memory** → *Load Image…* → choose `data.txt`.
5. Poke `Reset = 1`, then `Reset = 0`.
6. Tick `Clock` and trace each instruction against the datapath in the lecture slides.
7. After the `sw`, check that Data Memory address `0x03` holds `00000006`.

Useful shortcuts: `Ctrl+T` opens the probe/poke tool; `Ctrl+K` toggles the simulation clock.

## Notes

- All signals are 32 bits wide unless marked otherwise; the select lines are 1 bit.
- Only the three MUXes and their wires were removed — every other component and connection is intact.
- If Logisim reports a missing library, check that `cpu32.circ` and `misc32.circ` are in the same folder as `processor_student.circ`.
