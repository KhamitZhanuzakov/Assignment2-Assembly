; Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations
; Architecture: x86-64 (NASM Intel syntax)
; Environment: SASM IDE

section .data
    ; Part 1A: Variables for general-purpose registers
    value_a         dq  100
    value_b         dq  250
    value_c         dq  500
    byte_data       db  0x3A
    word_data       dw  0x1234

    ; Register size experiment test constant
    reg_test_val    dq  0x123456789ABCDEF0

    ; Part 2B: Array of five 64-bit integers (each is 8 bytes)
    numbers         dq  10, 20, 30, 40, 50

    ; Part 4: Bitwise operation operands
    bit_a           db  0x3C
    bit_b           db  0x0F

section .bss
    ; Storage for addressing mode results
    addr_direct_val     resq 1
    addr_indirect_val   resq 1
    addr_indexed_val    resq 1
    addr_elem_second    resq 1
    addr_elem_third     resq 1
    addr_elem_fifth     resq 1

    ; Storage for flag experiments
    flag_zf_res         resq 1
    flag_cf_sf_res      resw 1
    flag_of_res         resb 1

    ; Storage for bitwise operation results
    bit_and_res         resb 1
    bit_or_res          resb 1
    bit_xor_res         resb 1
    bit_not_res         resb 1

section .text
    global main

main:
    mov rbp, rsp; for correct debugging
    ; ==========================================================
    ; 1A. General-Purpose Registers & Register Size Relationships
    ; ==========================================================
    mov rax, qword [value_a]
    mov rbx, qword [value_b]
    mov rcx, qword [value_c]
    mov al, byte [byte_data]
    mov dx, word [word_data]

    ; Experiment: RAX -> EAX -> AX -> AH/AL modifications
    mov rax, qword [reg_test_val]   ; RAX = 0x123456789ABCDEF0
    mov al, 0x55                    ; Only AL changes (0xF0 -> 0x55)
    mov ax, 0x1122                  ; AX changes (0x123456789ABC1122)
    mov eax, 0xAABBCCDD             ; Writing 32-bit EAX clears upper 32 bits of RAX

    ; ==========================================================
    ; 2A & 2B. Register/Immediate & Memory Addressing Modes
    ; ==========================================================
    ; Register and immediate addressing
    mov rax, rbx                    ; register-to-register
    mov rcx, 100                    ; immediate decimal constant
    mov rdx, 0x1234                 ; immediate hex constant

    ; Task 1: Direct memory addressing
    mov rax, qword [numbers]        ; first element (10)
    mov qword [addr_direct_val], rax

    ; Task 2: Register indirect addressing using LEA
    lea rbx, [numbers]
    mov rax, qword [rbx]
    mov qword [addr_indirect_val], rax

    ; Task 3: Based-indexed addressing (base + index*8)
    lea rbx, [numbers]
    mov rsi, 2                      ; index 2 -> third element (30)
    mov rax, qword [rbx + rsi*8]
    mov qword [addr_indexed_val], rax

    ; Task 4: Displacement and indexed addressing (numbers[1], numbers[2], numbers[4])
    mov rbx, qword [numbers + 8]    ; second element: numbers[1] = 20
    mov qword [addr_elem_second], rbx

    mov rcx, 2
    mov rdx, qword [numbers + rcx*8 + 0] ; third element: numbers[2] = 30
    mov qword [addr_elem_third], rdx

    mov r8, 4
    mov r9, qword [numbers + r8*8]  ; fifth element: numbers[4] = 50
    mov qword [addr_elem_fifth], r9

    ; ==========================================================
    ; 3. Processor Flags (ZF, CF, SF, OF)
    ; ==========================================================
    ; Part A: Zero Flag (25 - 25 = 0 -> ZF = 1)
    mov rax, 25
    sub rax, 25
    mov qword [flag_zf_res], rax

    ; Part B & C: Carry Flag and Sign Flag (16-bit: 3 - 5 = 0xFFFE -> CF = 1, SF = 1)
    mov ax, 3
    sub ax, 5
    mov word [flag_cf_sf_res], ax

    ; Part D: Overflow Flag (8-bit signed: 127 + 1 = 0x80 -> OF = 1, SF = 1)
    mov al, 127
    add al, 1
    mov byte [flag_of_res], al

    ; ==========================================================
    ; 4. Bitwise Operations (AND, OR, XOR, NOT)
    ; ==========================================================
    ; Part A: AND (0x3C & 0x0F = 0x0C)
    mov al, byte [bit_a]
    and al, byte [bit_b]
    mov byte [bit_and_res], al

    ; Part B: OR (0x3C | 0x0F = 0x3F)
    mov al, byte [bit_a]
    or al, byte [bit_b]
    mov byte [bit_or_res], al

    ; Part C: XOR (0x3C ^ 0x0F = 0x33)
    mov al, byte [bit_a]
    xor al, byte [bit_b]
    mov byte [bit_xor_res], al

    ; Part D: NOT (~0x3C = 0xC3)
    mov al, byte [bit_a]
    not al
    mov byte [bit_not_res], al

    xor eax, eax
    ret