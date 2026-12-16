# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

## A. Project Overview
This project implements **Register and Memory Operations Analyzer** (`register_analyzer.asm`) in x86-64 NASM syntax using SASM. The goal of the assignment is to practice working with x86-64 registers of different sizes, explore how memory addresses are calculated in different addressing modes, observe how arithmetic instructions update processor flags (`ZF`, `CF`, `SF`, `OF`), and perform bitwise operations (`AND`, `OR`, `XOR`, `NOT`) on 8-bit values[cite: 18, 19, 20, 22, 23].

In `register_analyzer.asm`, I loaded variables into registers, tested how modifying `AL`, `AX`, and `EAX` affects `RAX`, accessed elements of a 64-bit integer array using direct, register-indirect (`LEA`), based-indexed, and displacement addressing, triggered flag changes with breakpoints, and saved bitwise operation results into memory[cite: 19, 20, 21, 22, 23, 25].

---

## B. Register Organization

### General-Purpose Registers and Size Relationships
In x86-64, general-purpose registers like `RAX`, `RBX`, `RCX`, and `RDX` are 64 bits wide, and each has smaller sub-registers for 32-bit, 16-bit, and 8-bit data[cite: 18, 19]:
* `RAX` (64-bit) -> `EAX` (lower 32 bits) -> `AX` (lower 16 bits) -> `AH` (bits 8–15) and `AL` (bits 0–7)[cite: 19].
* The same hierarchy applies to `RBX` (`EBX`, `BX`, `BH`, `BL`), `RCX` (`ECX`, `CX`, `CH`, `CL`), and `RDX` (`EDX`, `DX`, `DH`, `DL`)[cite: 19].

**Why writing to `EAX` clears the upper 32 bits of `RAX`:** In x86-64 architecture, writing to a 32-bit register like `EAX` automatically zero-extends the result into the full 64-bit `RAX` register (clearing bits 32–63 to `0`)[cite: 19]. This avoids false partial-register dependencies and makes 64-bit register updates cleaner and faster in hardware.

### Special-Purpose and Segment Registers
* **General-purpose calculation registers:** `RAX`, `RBX`, `RCX`, `RDX` (plus `RSI`, `RDI`, `R8`–`R15`) are used for arithmetic, data movement, addresses, and temporary values[cite: 18, 25].
* **Special-purpose registers:**
  * `RIP` (Instruction Pointer): holds the address of the next instruction to execute and moves forward as instructions run (or changes on jumps/calls)[cite: 19, 25].
  * `RFLAGS` (Processor Flags): stores status flags (`ZF`, `CF`, `SF`, `OF`, etc.) resulting from instructions[cite: 18, 19, 22].
  * `RSP` (Stack Pointer): points to the top of the call stack and changes when pushing/popping or calling functions[cite: 19, 25].
  * `RBP` (Base Pointer): traditionally used as a frame reference pointer inside stack frames[cite: 19].
* **Segment registers (`CS`, `DS`, `SS`, `ES`):** In modern 64-bit mode, flat memory model is used, so `CS` (code segment), `DS` (data segment), `SS` (stack segment), and `ES` (extra segment) are mostly fixed by the OS/runtime and should not be manually modified in user code[cite: 19].

### Register Screenshots from SASM
*(Add your SASM register inspection screenshots in `docs/screenshots/`)*
* ![Registers Before and After Modification](docs/screenshots/registers_experiment.jpeg)

---

## C. Addressing Modes
* **Register and Immediate Addressing:**
  * `mov rax, rbx` uses **register addressing** (both source `RBX` and destination `RAX` are registers)[cite: 19, 20].
  * `mov rcx, 100` and `mov rdx, 0x1234` use **immediate addressing** (a constant value is encoded directly inside the instruction)[cite: 19, 20].
  * Immediate values are fixed constants in the instruction itself, whereas registers hold variable runtime data[cite: 20].
* **Memory Addressing Modes on `numbers` (`10, 20, 30, 40, 50`):**
  * **Direct addressing (`[numbers]`):** reads directly from the label's memory address (element 0 = `10`)[cite: 20, 21].
  * **Register indirect (`lea rbx, [numbers]` then `[rbx]`):** loads the starting address of `numbers` into `RBX` using `LEA` and dereferences `RBX` to get `10`[cite: 21].
  * **Based-indexed (`[rbx + rsi*8]`):** multiplies index `rsi` by element size `8` bytes (since each `dq` is 8 bytes) and adds it to base `rbx` (`10 + 2*8` -> `30`)[cite: 21].
  * **Displacement / indexed (`[numbers + 8]`, `[numbers + rcx*8 + 0]`, `[numbers + r8*8]`):** uses a fixed byte displacement or scaled index to reach `numbers[1] = 20`, `numbers[2] = 30`, and `numbers[4] = 50`[cite: 21].

### Memory Access Screenshots from SASM
*(Add your SASM memory inspection screenshots in `docs/screenshots/`)*
* ![Memory Array and Results](docs/screenshots/memory_addressing.jpeg)

---

## D. Processor Flags
* **ZF (Zero Flag):** set to `1` when an operation produces `0`[cite: 22].
* **CF (Carry Flag):** set to `1` when an unsigned operation produces a carry out or a borrow[cite: 22].
* **SF (Sign Flag):** equals the most significant bit (sign bit) of the result (`1` if negative in two's complement)[cite: 22].
* **OF (Overflow Flag):** set to `1` when signed arithmetic overflows the representable signed range[cite: 22].

### Flag Experiment Table
| Operation | Result | ZF | CF | SF | OF |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `25 - 25` | `0` | `1` | `0` | `0` | `0` |
| `3 - 5` (16-bit) | `0xFFFE` | `0` | `1` | `1` | `0` |
| `127 + 1` (8-bit) | `0x80` | `0` | `0` | `1` | `1` |

* **Signed overflow vs. unsigned carry:** `CF` tracks unsigned borrow/carry across the boundary, while `OF` checks whether the signed result wrapped into the wrong sign (for example, adding `1` to `+127` in 8-bit signed math gives `-128` / `0x80`, setting `OF = 1` and `SF = 1`)[cite: 22]. Using breakpoints right after each arithmetic instruction is important because later instructions (like `SUB` or `ADD`) overwrite flags[cite: 22, 25].

### RFLAGS Screenshots from SASM
*(Add your SASM flag inspection screenshots in `docs/screenshots/`)*
* ![Processor Flags in SASM](docs/screenshots/flags_verification.jpeg)

---

## E. Bitwise Operations
Operands in 8-bit binary:
* `bit_a = 0x3C` = `00111100`
* `bit_b = 0x0F` = `00001111`

| Operation | Operand A | Operand B | Result (Hex) | Result (8-bit Binary) |
| :--- | :---: | :---: | :---: | :---: |
| `AND` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x0C` | `00001100` |
| `OR` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x3F` | `00111111` |
| `XOR` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x33` | `00110011` |
| `NOT` | `0x3C` (`00111100`) | — | `0xC3` | `11000011` |

* `AND` keeps `1` only where both bits are `1` (`00001100` = `0x0C`)[cite: 23, 24].
* `OR` sets `1` where at least one bit is `1` (`00111111` = `0x3F`)[cite: 23, 24].
* `XOR` sets `1` where corresponding bits differ (`00110011` = `0x33`)[cite: 23, 24].
* `NOT` flips every bit (`0` <-> `1`) and does not modify processor flags[cite: 23, 24].

### Bitwise Screenshots from SASM
*(Add your SASM bitwise screenshots in `docs/screenshots/`)*
* ![Bitwise Results in SASM](docs/screenshots/bitwise_verification.jpeg)

---

## F. Instructions to Compile and Run
1. Open **SASM IDE** and go to **Settings -> Build**[cite: 25].
2. Select **NASM** as the assembler and **x86-64** as the mode[cite: 18, 25].
3. Open `src/register_analyzer.asm` via **File -> Open**[cite: 25, 26].
4. Press **F9** (Build and Run) to verify compilation without errors[cite: 25].
5. Press **F5** (Debug) and step through with **F10** while watching **Registers**, **Memory**, and **RFLAGS**[cite: 22, 25].

---

## G. Reflection
Working on this assignment helped me connect low-level register sizes (`RAX`, `EAX`, `AX`, `AH`, `AL`) and effective address calculations (`base + index*8 + displacement`) to how memory is actually organized in x86-64[cite: 19, 21]. Stepping through the debugger with breakpoints made `ZF`, `CF`, `SF`, and `OF` much clearer because I could see exact bit changes right after `SUB` and `ADD` instructions[cite: 22, 25].

One challenge was keeping track of operand sizes (byte vs. word vs. quadword) and remembering to multiply array indices by `8` for 64-bit numbers, as well as setting breakpoints before subsequent instructions changed the flags[cite: 21, 22, 25]. Bitwise instructions (`AND`, `OR`, `XOR`, `NOT`) showed how useful low-level bit masking and toggling are for flags, masks, and hardware/system code[cite: 23, 24, 25].