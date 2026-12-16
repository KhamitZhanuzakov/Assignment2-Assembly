section .data
    ; Part 1: Register variables
    value_a         dq  100
    value_b         dq  250
    value_c         dq  500
    byte_data       db  0x3A
    word_data       dw  0x1234
    reg_test_val    dq  0x123456789ABCDEF0

    ; Part 2: 64-bit array 
    numbers         dq  10, 20, 30, 40, 50

    ; Part 4: Bitwise operands
    bit_a           db  0x3C
    bit_b           db  0x0F

section .bss
    addr_direct_val     resq 1
    addr_indirect_val   resq 1
    addr_indexed_val    resq 1
    addr_elem_second    resq 1
    addr_elem_third     resq 1
    addr_elem_fifth     resq 1
    flag_zf_res         resq 1
    flag_cf_sf_res      resw 1
    flag_of_res         resb 1
    bit_and_res         resb 1
    bit_or_res          resb 1
    bit_xor_res         resb 1
    bit_not_res         resb 1

section .text
    global main

main:
    mov rbp, rsp; for correct debugging

    ; 1. Registers and size relationships
    mov rax, qword [value_a]
    mov rbx, qword [value_b]
    mov rcx, qword [value_c]
    mov al, byte [byte_data]
    mov dx, word [word_data]

    mov rax, qword [reg_test_val]
    mov al, 0x55                    ; modify lowest 8 bits
    mov ax, 0x1122                  ; modify lowest 16 bits
    mov eax, 0xAABBCCDD             ; clears upper 32 bits of RAX

    ; 2. Addressing modes
    mov rax, rbx                    ; register addressing
    mov rcx, 100                    ; immediate addressing
    mov rdx, 0x1234

    mov rax, qword [numbers]        ; direct addressing: numbers[0]
    mov qword [addr_direct_val], rax

    lea rbx, [numbers]              ; load base address
    mov rax, qword [rbx]            ; register indirect addressing
    mov qword [addr_indirect_val], rax

    lea rbx, [numbers]
    mov rsi, 2
    mov rax, qword [rbx + rsi*8]    ; based-indexed: numbers[2]
    mov qword [addr_indexed_val], rax

    mov rbx, qword [numbers + 8]    ; displacement: numbers[1]
    mov qword [addr_elem_second], rbx

    mov rcx, 2
    mov rdx, qword [numbers + rcx*8 + 0] ; numbers[2]
    mov qword [addr_elem_third], rdx

    mov r8, 4
    mov r9, qword [numbers + r8*8]  ; indexed: numbers[4]
    mov qword [addr_elem_fifth], r9

    ; 3. Processor flags (ZF, CF, SF, OF)
    mov rax, 25
    sub rax, 25                     ; 0 -> sets ZF=1
    mov qword [flag_zf_res], rax

    mov ax, 3
    sub ax, 5                       ; borrow & negative -> CF=1, SF=1
    mov word [flag_cf_sf_res], ax

    mov al, 127
    add al, 1                       ; signed overflow -> OF=1, SF=1
    mov byte [flag_of_res], al

    ; 4. Bitwise operations
    mov al, byte [bit_a]
    and al, byte [bit_b]            ; 0x3C AND 0x0F = 0x0C
    mov byte [bit_and_res], al

    mov al, byte [bit_a]
    or al, byte [bit_b]             ; 0x3C OR 0x0F = 0x3F
    mov byte [bit_or_res], al

    mov al, byte [bit_a]
    xor al, byte [bit_b]            ; 0x3C XOR 0x0F = 0x33
    mov byte [bit_xor_res], al

    mov al, byte [bit_a]
    not al                          ; NOT 0x3C = 0xC3 
    mov byte [bit_not_res], al

    xor eax, eax
    ret