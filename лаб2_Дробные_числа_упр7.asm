section .data
    title       db "Lab 2 Exercise 7: Convert binary numbers to octal/hex", 10
    title_len   equ $ - title

    s_a db "11011001.01011", 0
    s_b db "1011110.1101", 0
    s_c db "11011111101.0101101", 0
    s_d db "110101000.100101", 0

    lbl_a db "a) 11011001.01011 (2)      -> (8):  "
    lbl_b db "b) 1011110.1101 (2)        -> (8):  "
    lbl_c db "c) 11011111101.0101101 (2) -> (16): "
    lbl_d db "d) 110101000.100101 (2)    -> (16): "
    lbl_len equ 36

    str_ptrs dd s_a, s_b, s_c, s_d
    lbl_ptrs dd lbl_a, lbl_b, lbl_c, lbl_d
    grp_size dd 3, 3, 4, 4
    cnt      equ 4

    digits   db "0123456789ABCDEF"
    dot_char db '.'
    newline  db 10

section .bss
    int_out  resb 64
    frac_out resb 64

section .text
    global _start

_start:
    mov ecx, title
    mov edx, title_len
    call write_str

    xor esi, esi
.item_loop:
    cmp esi, cnt
    jge .done

    mov ecx, [lbl_ptrs + esi*4]
    mov edx, lbl_len
    call write_str

    mov edi, [str_ptrs + esi*4]
    mov ebx, [grp_size + esi*4]
    call bin_to_pow2

    mov ecx, newline
    mov edx, 1
    call write_str

    inc esi
    jmp .item_loop

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

bin_to_pow2:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov esi, edi
    mov edx, esi
.find_dot:
    mov al, [edx]
    test al, al
    jz .dot_found
    cmp al, '.'
    je .dot_found
    inc edx
    jmp .find_dot
.dot_found:
    push edx

    mov edi, int_out + 63
.int_grp:
    cmp edx, esi
    jbe .int_print
    xor eax, eax
    mov ecx, 1
    push ebx
.int_bit:
    cmp edx, esi
    jbe .int_save
    dec edx
    cmp byte [edx], '1'
    jne .int_not1
    add eax, ecx
.int_not1:
    shl ecx, 1
    dec ebx
    jnz .int_bit
.int_save:
    pop ebx
    mov cl, [digits + eax]
    dec edi
    mov [edi], cl
    jmp .int_grp

.int_print:
    mov ecx, edi
    mov edx, int_out + 63
    sub edx, edi
    call write_str

    pop esi
    cmp byte [esi], '.'
    jne .exit
    inc esi

    mov ecx, dot_char
    mov edx, 1
    call write_str

    mov edi, frac_out
.frac_grp:
    cmp byte [esi], 0
    je .frac_print
    xor eax, eax
    push ebx
.frac_bit:
    shl eax, 1
    cmp byte [esi], 0
    je .frac_pad
    cmp byte [esi], '1'
    jne .frac_adv
    or eax, 1
.frac_adv:
    inc esi
.frac_pad:
    dec ebx
    jnz .frac_bit
    pop ebx
    mov cl, [digits + eax]
    mov [edi], cl
    inc edi
    jmp .frac_grp

.frac_print:
    mov ecx, frac_out
    mov edx, edi
    sub edx, frac_out
    call write_str

.exit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

write_str:
    push eax
    push ebx
    mov eax, 4
    mov ebx, 1
    int 0x80
    pop ebx
    pop eax
    ret
