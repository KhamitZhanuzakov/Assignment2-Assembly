# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

## A. Project Overview
This project is a **Register and Memory Operations Analyzer** written in x86-64 NASM assembly and tested using SASM. The main purpose of this assignment is to practice working with different register sizes, see how memory addresses are calculated in x86-64, check how processor flags change during arithmetic operations, and test basic bitwise instructions (`AND`, `OR`, `XOR`, `NOT`).

In `register_analyzer.asm`, I loaded initial values from `.data` into registers, ran a small experiment changing lower parts of `RAX` (`AL`, `AX`, `EAX`), accessed elements of the `numbers` array with different addressing modes, used breakpoints in SASM to check `ZF`, `CF`, `SF`, and `OF`, and stored the bitwise results in memory.

---


## B. Register Organization

### General-Purpose Registers and Size Relationships
In x86-64, general-purpose registers are 64 bits wide, and their lower parts can be accessed as smaller registers:
* `RAX` (64-bit) -> `EAX` (lower 32 bits) -> `AX` (lower 16 bits) -> `AH` (bits 8–15) and `AL` (bits 0–7).
* `RBX`, `RCX`, and `RDX` follow the same pattern (`EBX`/`BX`/`BH`/`BL`, `ECX`/`CX`/`CH`/`CL`, `EDX`/`DX`/`DH`/`DL`).

In the first part, `value_a` (`100`), `value_b` (`250`), `value_c` (`500`), `byte_data` (`0x3A`), and `word_data` (`0x1234`) are moved into their respective registers. Then, when testing `0x123456789ABCDEF0` in `RAX`, modifying `AL` (`0x55`) or `AX` (`0x1122`) only changes the lower bytes, while writing to 32-bit `EAX` (`0xAABBCCDD`) clears the upper 32 bits of `RAX` to zero. In x86-64, writing to a 32-bit register automatically zero-extends into the full 64-bit register so the CPU does not have to stall on old upper-bit dependencies.

### Special-Purpose and Segment Registers
* **General-purpose registers:** `RAX`, `RBX`, `RCX`, `RDX` (along with `RSI`, `RDI`, `R8`–`R15`) are used for general calculations, moving data, and holding addresses or offsets.
* **Special-purpose registers:**
  * `RIP` (Instruction Pointer): points to the next instruction to run and moves forward step by step as instructions execute.
  * `RFLAGS` (Processor Flags): holds status flags like `ZF`, `CF`, `SF`, and `OF` after instructions execute.
  * `RSP` (Stack Pointer): points to the top of the stack and shifts when stack operations happen.
  * `RBP` (Base Pointer): used as a base reference pointer for stack frames.
* **Segment registers (`CS`, `DS`, `SS`, `ES`):** In 64-bit mode, segmentation is mostly handled by the OS/flat memory model, so we do not change segment registers manually in the program.

### Register Screenshots from SASM
* ![Registers Before and After Modification](docs/screenshots/registers_experiment.jpeg)

---

## C. Addressing Modes
* **Register and Immediate Addressing:**
  * `mov rax, rbx` is **register addressing** because both operands are registers (`RBX` is source, `RAX` is destination).
  * `mov rcx, 100` and `mov rdx, 0x1234` use **immediate addressing** because a literal constant is given directly in the instruction.
  * Immediate operands are fixed constants, while registers hold values that can change during execution.
* **Memory Addressing Modes (`numbers dq 10, 20, 30, 40, 50`):**
  * **Direct addressing (`[numbers]`):** reads directly from the memory address of `numbers` (first element = `10`).
  * **Register indirect (`lea rbx, [numbers]`, then `[rbx]`):** `LEA` loads the address of `numbers` into `RBX`, and `[rbx]` reads the value at that address (`10`).
  * **Based-indexed (`[rbx + rsi*8]`):** takes the base address in `RBX` and adds `rsi * 8` because each `dq` element is 8 bytes (`rsi = 2` gives `30`).
  * **Displacement and indexed (`[numbers + 8]`, `[numbers + rcx*8 + 0]`, `[numbers + r8*8]`):** uses byte offsets (`8`) and scaled indices (`*8`) to access `numbers[1]` (`20`), `numbers[2]` (`30`), and `numbers[4]` (`50`).

### Memory Access Screenshots from SASM
* ![Memory Array and Results](docs/screenshots/memory_addressing.jpeg)

---

## D. Processor Flags
* **ZF (Zero Flag):** becomes `1` when a result equals `0`.
* **CF (Carry Flag):** becomes `1` when unsigned subtraction borrows or unsigned addition carries out.
* **SF (Sign Flag):** matches the most significant bit (sign bit) of the result.
* **OF (Overflow Flag):** becomes `1` when signed arithmetic goes outside the valid signed range.

### Flag Experiment Table
| Operation | Result | ZF | CF | SF | OF |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `25 - 25` | `0` | `1` | `0` | `0` | `0` |
| `3 - 5` (16-bit) | `0xFFFE` | `0` | `1` | `1` | `0` |
| `127 + 1` (8-bit) | `0x80` | `0` | `0` | `1` | `1` |

`CF` is about unsigned carry/borrow, while `OF` is about signed overflow (for example, `127 + 1` in 8-bit signed numbers wraps to `-128` / `0x80`, setting `OF = 1` and `SF = 1`). I put breakpoints right after each arithmetic instruction because running more instructions later overwrites the flags.

### RFLAGS Screenshots from SASM
* ![Processor Flags in SASM](docs/screenshots/flags_verification.jpeg)

---

## E. Bitwise Operations
Binary values for the operands:
* `bit_a = 0x3C` -> `00111100`
* `bit_b = 0x0F` -> `00001111`

| Operation | Operand A | Operand B | Result (Hex) | Result (8-bit Binary) |
| :--- | :---: | :---: | :---: | :---: |
| `AND` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x0C` | `00001100` |
| `OR` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x3F` | `00111111` |
| `XOR` | `0x3C` (`00111100`) | `0x0F` (`00001111`) | `0x33` | `00110011` |
| `NOT` | `0x3C` (`00111100`) | — | `0xC3` | `11000011` |

`AND` keeps bits where both operands have `1`, `OR` sets bits where at least one operand has `1`, `XOR` sets bits where the two operands differ, and `NOT` inverts every bit without changing processor flags.

### Bitwise Screenshots from SASM
* ![Bitwise Results in SASM](docs/screenshots/bitwise_verification.jpeg)

---

## F. Instructions to Compile and Run
1. Open **SASM IDE** and go to **Settings -> Build**.
2. Choose **NASM** and **x86-64** mode.
3. Open `src/register_analyzer.asm`.
4. Press **F9** to build and run the code.
5. Press **F5** to debug and **F10** to step through instructions while checking **Registers** and **Memory**.

---

## G. Reflection
This assignment helped me understand how 64-bit, 32-bit, 16-bit, and 8-bit registers relate to each other and how effective addresses (`base + index*8 + displacement`) point to data in memory. Using breakpoints in SASM made it much easier to see `ZF`, `CF`, `SF`, and `OF` right when they happened instead of missing them after later instructions.

The main things I had to watch out for were data sizes (`db`, `dw`, `dq`), multiplying the index by `8` for 64-bit array elements, and viewing 1-byte bitwise variables properly in SASM. Bitwise operations also showed me a practical way to mask, combine, or flip individual bits cleanly.