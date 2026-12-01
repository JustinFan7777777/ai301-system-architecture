# Lab 12 · Single-cycle MIPS

Open `processor_jump.circ` in Logisim 2.7.1 for the full demonstration. For the required CPU without the jump extension, open `processor_branch.circ`. Extract the whole archive before opening a circuit so Logisim can resolve its libraries.

| Experiment | Circuit | Instruction Memory image | Data Memory image |
| --- | --- | --- | --- |
| 4-bit ripple-carry ALU | `alu/4-bit-ALU.circ` | — | — |
| Array sum | `processor_branch.circ` | `instruction.txt` | `data.txt` |
| Jump bonus after the sum | `processor_jump.circ` | `instruction_jump.txt` | `data.txt` |

## Run the CPU

1. Open the circuit and select `Datapath`. Start with the clock low.
2. Right-click each RAM, select **Load Image**, and load the corresponding file from the table. Reload the data image before repeating a run because `sw` overwrites the last array element.
3. Set Reset to 1, then to 0. Count each low-to-high transition of Clock as one instruction. PC values below are byte addresses. The RAM editor uses word addresses.

| Rising edge | Instruction | What to observe |
| --- | --- | --- |
| 1 | `addi $s0,$zero,4` | The ALU selects the immediate. After the edge, $s0 = 4 and PC = 0x04. |
| 5 | `lw $s1,0($s0)` | ALU address 4 selects RAM word 1. After the edge, $s1 = 1. |
| 10, 16 | `beq $t2,$zero,loop` | Branch and Zero are both 1. PC goes from 0x24 to 0x10. The running sums are 1 and 3. |
| 22 | Same branch | Zero is 0. PC goes from 0x24 to 0x28. The sum is 6. |
| 23 | `sw $v0,-4($s0)` | RAM word 3 becomes 6. PC becomes 0x2C. Stop here for the base program. |
| 24 | `j 0x34` | In the bonus program, the opcode comparator selects JumpAddress. PC goes directly from 0x2C to 0x34, skipping an instruction that would write 99 to $v0. |
| 25 | `addi $t3,$v0,1` | The target executes. $t3 = 7, $v0 = 6, and PC = 0x38. |

## Datapath controls

| MUX | Select | Input 0 | Input 1 |
| --- | --- | --- | --- |
| ALU operand B | ALUSrc | Register read data 2 | Sign-extended immediate |
| Register write data | MemToReg | ALU result | RAM read data |
| Branch next PC | Branch AND Zero | PC + 4 | PC + 4 + (sign-extended offset × 4) |
| Jump next PC | Opcode equals 0x02 | Branch MUX output | Upper 4 bits of PC + 4, then the 26-bit target index, then two zero bits |

The jump comparator sits in the top-level datapath. Its input comes from the Opcode tunnel. On a jump, the main Control block keeps RegWrite and MemWrite low.

## Optional experiments

Use the base CPU and reset between experiments. Values in the image files are hexadecimal.

| Experiment | Instruction image | Data image | Expected result |
| --- | --- | --- | --- |
| Change the array to 2, 4, 6 | `instruction.txt` | `optional/data_2_4_6.txt` | After 23 rising edges, word 3 contains 0x0C. |
| Extend the loop to four elements | `optional/instruction_count4.txt` | `optional/data_1_2_3_4.txt` | After 29 rising edges, word 4 contains 0x0A. |
| Try unsupported opcode 0x3F | `optional/instruction_unknown.txt` | `data.txt` | After one rising edge, PC = 4. Branch, RegWrite and MemWrite are low during the instruction. Registers and RAM retain their values. |

## Files

- `alu/` contains the 4-bit ALU and the three libraries it uses.
- `cpu32.circ` and `misc32.circ` are the CPU libraries. Keep them beside the two final processor circuits.
- `starter/` contains the supplied student circuit, course README, program, data and libraries.
- `checkpoints/` contains the saved working copy and the intermediate ALUSrc and write-back circuits, plus their libraries.
- `handout/Lab12.pptx` is the supplied slide deck.
