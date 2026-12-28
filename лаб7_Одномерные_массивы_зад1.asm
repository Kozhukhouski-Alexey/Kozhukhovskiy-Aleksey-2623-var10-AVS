section .data
    MASS        db -45, 12, -3, 78, -128, 7, 5, -9, 100, -14
    MASS_LEN    equ 10

    msg_arr     db "Array: "
    msg_arr_len equ $ - msg_arr

    msg_val     db "Min by abs (element): "
    msg_val_len equ $ - msg_val

    msg_abs     db "Min absolute value:   "
    msg_abs_len equ $ - msg_abs

    space_char  db ' '
    minus_char  db '-'
    newline     db 10

section .bss
    min_elem    resd 1
    min_abs     resd 1
    out_buf     resb 16

section .text
    global _start

_start:
    mov esi, MASS
    movsx eax, byte [esi]
    mov [min_elem], eax
    test eax, eax
    jns .init_pos
    neg eax
.init_pos:
    mov [min_abs], eax

    mov ecx, MASS_LEN - 1
    inc esi

.find_loop:
    movsx eax, byte [esi]
    mov edx, eax
    test eax, eax
    jns .chk_abs
    neg eax
.chk_abs:
    cmp eax, [min_abs]
    jge .no_update
    mov [min_abs], eax
    mov [min_elem], edx
.no_update:
    inc esi
    dec ecx
    jnz .find_loop

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_arr
    mov edx, msg_arr_len
    int 0x80

    mov esi, MASS
    mov ecx, MASS_LEN
.print_arr:
    movsx eax, byte [esi]
    call print_signed_int
    cmp ecx, 1
    je .skip_sp
    push ecx
    mov eax, 4
    mov ebx, 1
    mov ecx, space_char
    mov edx, 1
    int 0x80
    pop ecx
.skip_sp:
    inc esi
    dec ecx
    jnz .print_arr

    call print_newline

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_val
    mov edx, msg_val_len
    int 0x80
    mov eax, [min_elem]
    call print_signed_int
    call print_newline

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_abs
    mov edx, msg_abs_len
    int 0x80
    mov eax, [min_abs]
    call print_signed_int
    call print_newline

    mov eax, 1
    xor ebx, ebx
    int 0x80

print_signed_int:
    push eax
    push ebx
    push ecx
    push edx
    push edi

    test eax, eax
    jns .psi_pos
    push eax
    mov eax, 4
    mov ebx, 1
    mov ecx, minus_char
    mov edx, 1
    int 0x80
    pop eax
    neg eax

.psi_pos:
    mov edi, out_buf + 15
    mov ecx, 10
.psi_loop:
    xor edx, edx
    div ecx
    add dl, '0'
    dec edi
    mov [edi], dl
    test eax, eax
    jnz .psi_loop

    mov ecx, edi
    mov edx, out_buf + 15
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

print_newline:
    push eax
    push ebx
    push ecx
    push edx
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
