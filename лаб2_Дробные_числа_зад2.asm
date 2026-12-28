section .data
    s_a db "101111111", 0
    s_b db "1111100110", 0
    s_c db "10011000.1101011", 0
    s_d db "1110001101.1001", 0
    s_e db "140.22", 0
    s_f db "1DE.54", 0

    lbl_a db "a) 101111111 (2)        = "
    lbl_b db "b) 1111100110 (2)       = "
    lbl_c db "c) 10011000.1101011 (2) = "
    lbl_d db "d) 1110001101.1001 (2)  = "
    lbl_e db "e) 140.22 (8)           = "
    lbl_f db "f) 1DE.54 (16)          = "
    lbl_len equ 26

    str_ptrs  dd s_a, s_b, s_c, s_d, s_e, s_f
    lbl_ptrs  dd lbl_a, lbl_b, lbl_c, lbl_d, lbl_e, lbl_f
    bases     dd 2, 2, 2, 2, 8, 16
    items_cnt equ 6

    dot_char db '.'
    newline  db 10

section .bss
    int_buf  resb 20
    frac_buf resb 32

section .text
    global _start

_start:
    xor esi, esi

.item_loop:
    cmp esi, items_cnt
    jge .done

    mov ecx, [lbl_ptrs + esi*4]
    mov edx, lbl_len
    mov eax, 4
    mov ebx, 1
    int 0x80

    mov edi, [str_ptrs + esi*4]
    mov ebx, [bases + esi*4]
    call convert_and_print_decimal

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    inc esi
    jmp .item_loop

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

convert_and_print_decimal:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov esi, edi

    xor eax, eax
.int_loop:
    movzx ecx, byte [esi]
    test ecx, ecx
    jz .int_done
    cmp ecx, '.'
    je .int_done

    call char_to_val
    xor edx, edx
    mul ebx
    add eax, ecx
    inc esi
    jmp .int_loop

.int_done:
    call print_uint32

    cmp byte [esi], '.'
    jne .exit

    push ebx
    mov eax, 4
    mov ebx, 1
    mov ecx, dot_char
    mov edx, 1
    int 0x80
    pop ebx

    inc esi

    xor eax, eax
    mov edi, 1
.frac_parse:
    movzx ecx, byte [esi]
    test ecx, ecx
    jz .frac_parsed

    call char_to_val
    xor edx, edx
    mul ebx
    add eax, ecx

    push eax
    mov eax, edi
    xor edx, edx
    mul ebx
    mov edi, eax
    pop eax

    inc esi
    jmp .frac_parse

.frac_parsed:
    mov ecx, 0
.div_loop:
    test eax, eax
    jz .write_frac
    cmp ecx, 16
    jge .write_frac

    push ecx
    mov ecx, 10
    xor edx, edx
    mul ecx
    div edi
    pop ecx

    add al, '0'
    mov [frac_buf + ecx], al
    inc ecx
    mov eax, edx
    jmp .div_loop

.write_frac:
    test ecx, ecx
    jz .exit
    mov edx, ecx
    mov ecx, frac_buf
    mov eax, 4
    mov ebx, 1
    int 0x80

.exit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

char_to_val:
    cmp ecx, '9'
    jbe .ctv_d
    sub ecx, 'A'
    add ecx, 10
    ret
.ctv_d:
    sub ecx, '0'
    ret

print_uint32:
    push eax
    push ebx
    push ecx
    push edx
    push edi

    mov edi, int_buf + 19
    mov ecx, 10
.pu_loop:
    xor edx, edx
    div ecx
    add dl, '0'
    dec edi
    mov [edi], dl
    test eax, eax
    jnz .pu_loop

    mov ecx, edi
    mov edx, int_buf + 19
    sub edx, edi
    mov eax, 4
    mov ebx, 1
    int 0x80

    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
