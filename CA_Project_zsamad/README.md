# Single-Cycle RISC-V (RV32I) Processor on Basys 3 FPGA

**Course:** Computer Architecture Lab Project  
**Team Members:** `[Your Name (ID)]`, `[Partner Name (ID)]`  
**Target Hardware:** Digilent Basys 3 (Artix-7 `xc7a35tcpg236-1`)  
**Tooling:** Xilinx Vivado

---

## Project Overview

This repository contains a synthesizable **single-cycle RISC-V (RV32I-subset) processor** that runs at **1 MHz** on the Basys 3 FPGA. The 100 MHz board oscillator is divided down in hardware, and all visible timing (the 1-second LED steps) is produced by delay loops in the RISC-V program stored in instruction memory.

The demo program:

1. Runs a short **ALU self-test** at power-up (`xor`, `xori`, `sra`) and shows the results on the LEDs.
2. Polls the **switches** (memory-mapped I/O) until they are non-zero.
3. Calls a **stack-based subroutine** (`jal` / `jalr`, `sp`) that computes `N + (N-1) + ... + 1`, showing the running counter on the LEDs once per second.
4. Displays the final **sum** on the LEDs for one second, returns, and polls the switches again.

### Key Features
* **1 MHz clock divider** in `Top_FPGA.v` (100 MHz / 100, toggles every 50 cycles) routed through a `BUFG`.
* **Input synchronizers:** the reset button and the 16 switches pass through 2-flip-flop synchronizers into the 1 MHz domain.
* **Classic 5-stage-style datapath in a single cycle** (IF / ID / EX / MEM / WB), CPI = 1.
* **Extended control and branching:** `Branch_unit.v` evaluates `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` from `funct3`; `JAL` and `JALR` each have a dedicated adder and PC mux.
* **Shift and logic operations:** `SLL`, `SRL`, `SRA`, `XOR`, `OR`, `AND` plus their immediate forms, and `LUI`.
* **Memory-mapped I/O:** LEDs and switches are accessed with `sw` / `lw` through `Data_Memory.v`, next to 512 bytes of stack/data RAM.

---

## Repository Contents

| File | Module | Description |
| :--- | :--- | :--- |
| `Top_FPGA.v` | `Top_FPGA` | FPGA top level: 100 MHz → 1 MHz divider, `BUFG`, reset/switch synchronizers, instantiates the CPU. |
| `Toplevelprocessor.v` | `TopLevelProcessor` | Processor top level connecting every datapath and control module. |
| `Programcounter.v` | `ProgramCounter` | 32-bit PC register, synchronous reset to `0`. |
| `Pcadder.v` | `pcAdder` | Computes `PC + 4`. |
| `Branchadder.v` | `branchAdder` | Computes branch target `PC + (Imm << 1)`. |
| `Adder.v` | `Adder` | General 32-bit adder, used for the JAL target (`PC + Imm`) and JALR target (`rs1 + Imm`). |
| `Mux2.v` | `mux2` | 2-to-1 mux for the three next-PC selections (branch, JAL, JALR). |
| `mux.v` | `mux` | 2-to-1 mux for the ALU source (register/immediate) and the write-back selections. |
| `Instruction_Memory.v` | `Instruction_Memory` | 256-byte ROM (64 words) pre-loaded with the demo machine code (40 instructions). |
| `Instruction_parser.v` | `instruction_parser` | Splits an instruction into `opcode`, `rd`, `funct3`, `rs1`, `rs2`, `funct7`. |
| `Immgen.v` | `immGen` | Immediate generator for I, S, B, U (`LUI`), and J (`JAL`) formats; `JALR` handled as I-type. |
| `control_unit.v` | `control_unit` | Main decoder: `Branch`, `MemRead`, `MemtoReg`, `MemWrite`, `ALUSrc`, `RegWrite`, `Jump`, `JumpReg`, `ALUOp`. |
| `ALU_control.v` | `ALU_control` | Converts `ALUOp` + `{inst[30], funct3}` into the 4-bit ALU operation code. |
| `ALU_32_bit.v` | `ALU_32_bit` | 32-bit ALU (AND, OR, ADD, SUB, NOR, SLL, XOR, SRL, SRA) with `Zero` flag. |
| `ALU_64_bit.v` | `ALU_64_bit` | 64-bit version of the ALU. **Not instantiated** in the current design. |
| `Branch_unit.v` | `Branch_unit` | Compares `rs1` / `rs2` according to `funct3` and produces `branchSel`. |
| `registerFile.v` | `registerFile` | 32 × 32-bit register file, `x0` write-protected, `sp` (`x2`) initialised to `0x1F0`. |
| `Data_Memory.v` | `Data_Memory` | 512-byte byte-addressable RAM plus memory-mapped LEDs and switches. |
| `CA_Lab_Project_Report.*` | — | Final project report (schematics, waveforms, verification). |

> **Build note:** `ALU_64_bit.v` is optional. It is not connected to anything, so you can leave it out of the Vivado project or keep it as an unused design source.

---

## Processor Architecture

```
                 +--------------------------- Top_FPGA ---------------------------+
 clk_100m ──────►│ /100 divider ► BUFG ► clk_1m                                    │
 reset ─────────►│ 2-FF sync ──────────────────────────────┐                       │
 sw[15:0] ──────►│ 2-FF sync ──────────────────────────┐   │                       │
                 │                                     ▼   ▼                       │
                 │                           +-- TopLevelProcessor --+  led[15:0]  │
                 │                           | PC ► IMem ► Decode     |────────────►│
                 │                           | RegFile ► ALU ► DMem   |             │
                 │                           +------------------------+             │
                 +-----------------------------------------------------------------+
```

**Next-PC logic** (three cascaded muxes):

```
PCSrc          = Branch & BranchSelect
PC_After_Branch = PCSrc   ? PC + (Imm<<1) : PC + 4
PC_After_Jump   = Jump    ? PC + Imm      : PC_After_Branch      // JAL / JALR
PC_Next         = JumpReg ? rs1 + Imm     : PC_After_Jump        // JALR
```

**Write-back:** `WriteData = (Jump | JumpReg) ? PC + 4 : (MemtoReg ? ReadData : ALU_Result)`.

### Supported Instructions

| Type | Instructions | Opcode |
| :--- | :--- | :--- |
| R-type | `add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `sra` | `0110011` |
| I-type (ALU) | `addi`, `andi`, `ori`, `xori`, `slli`, `srli`, `srai` | `0010011` |
| Load | `lw` | `0000011` |
| Store | `sw` | `0100011` |
| Branch | `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu` | `1100011` |
| Upper immediate | `lui` | `0110111` |
| Jump | `jal`, `jalr` | `1101111`, `1100111` |

### Control Signals

| Instruction | ALUSrc | MemtoReg | RegWrite | MemRead | MemWrite | Branch | ALUOp | Jump | JumpReg |
| :--- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :-: |
| R-type | 0 | 0 | 1 | 0 | 0 | 0 | `10` | 0 | 0 |
| I-type ALU | 1 | 0 | 1 | 0 | 0 | 0 | `00` | 0 | 0 |
| `lw` | 1 | 1 | 1 | 1 | 0 | 0 | `00` | 0 | 0 |
| `sw` | 1 | x | 0 | 0 | 1 | 0 | `00` | 0 | 0 |
| Branch | 0 | x | 0 | 0 | 0 | 1 | `01` | 0 | 0 |
| `lui` | 1 | 0 | 1 | 0 | 0 | 0 | `11` | 0 | 0 |
| `jal` | 0 | 0 | 1 | 0 | 0 | 0 | `00` | 1 | 0 |
| `jalr` | 1 | 0 | 1 | 0 | 0 | 0 | `00` | 1 | 1 |

### ALU Operation Codes

| Code | Operation | Code | Operation |
| :-: | :--- | :-: | :--- |
| `0000` | AND | `1000` | SLL |
| `0001` | OR | `0100` | XOR |
| `0010` | ADD | `0101` | SRL |
| `0110` | SUB | `0111` | SRA |
| `1100` | NOR | | |

---

## Memory Map

| Address | Region | Access | Notes |
| :--- | :--- | :--- | :--- |
| `0x000` – `0x1FF` | Data / stack RAM (512 bytes) | `lw` / `sw` | Stack pointer starts at `0x1F0` and grows downward. |
| `0x200` | LEDs `led[15:0]` | `sw` (write), `lw` (read back) | Only the lower 16 bits of the stored word are used. |
| `0x300` | Switches `sw[15:0]` | `lw` (read) | Upper 16 bits read as zero. |

Instruction memory is a separate 256-byte ROM (Harvard-style), addressed by the PC from `0x00`.

---

## Demo Program

| Register | Alias | Role |
| :--- | :--- | :--- |
| `x9` | `s1` | Switch address `0x300` |
| `x18` | `s2` | LED address `0x200` |
| `x2` | `sp` | Stack pointer (`0x1F0`) |
| `x5` | `t0` | Switch value `N` |
| `x8` | `s0` | Loop counter inside the subroutine |
| `x10` | `a0` | Running sum |
| `x6` | `t1` | Delay counter (`122 << 12 = 499,712` iterations) |

**Timing:** each delay iteration is 2 instructions (`addi`, `bne`) = 2 cycles at 1 MHz, so one delay ≈ 999,424 µs ≈ **1 second**.

Full machine code with addresses and comments is listed in `Instruction_Memory.v` and in the report.

---

## Demo: What to Expect on the Board

1. **Power-up / reset:** the self-test runs in a few microseconds (LEDs go `000F → 0000 → FFFF`), then the LEDs stay at `FFFF` while the processor waits for the switches.
2. **Set the switches to `N`** (for example `SW2` + `SW0` = `0101` = 5). The LEDs count down `5 → 4 → 3 → 2 → 1`, one value per second.
3. **The sum appears** on the LEDs (`0x000F` = 15 for `N = 5`) and is held for about one second.
4. If the switches are still non-zero, the program runs again. **Set the switches back to `0000`** and the LEDs keep the last sum.

| Switches `N` | LED sequence | Final sum (LEDs) |
| :-: | :--- | :--- |
| 3 | `3 → 2 → 1` | 6 (`0000 0000 0000 0110`) |
| 4 | `4 → 3 → 2 → 1` | 10 (`0000 0000 0000 1010`) |
| 5 | `5 → 4 → 3 → 2 → 1` | 15 (`0000 0000 0000 1111`) |

> Total run time is roughly `N + 1` seconds. The sum is shown on 16 LEDs, so values of `N` above 361 overflow the display.


## Simulation & Rebuilding From Source

1. Create a Vivado project for `xc7a35tcpg236-1`, add all `.v` files plus your `.xdc`, and set **`Top_FPGA`** as the top module.
2. Simulate **`TopLevelProcessor`** (clock and reset driven by the testbench) or `Top_FPGA` (100 MHz clock).
3. For fast simulation, shorten the software delay in `Instruction_Memory.v`: change the two `addi t1,x0,122` words (`0x07A00313` at `0x64` and `0x80`) to `addi t1,x0,1` (`0x00100313`).
4. Run synthesis → implementation → bitstream generation, then program the board from Hardware Manager.

---
