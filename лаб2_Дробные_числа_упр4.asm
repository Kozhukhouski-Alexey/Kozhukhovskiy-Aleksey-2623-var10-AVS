section .data
    int_val     dd 20
    frac_num    dd 45
    frac_den    dd 100
    base_val    dd 4
    target_pos  dd 1999

    msg_res     db "20.45 (10) in base 4 = "
    msg_res_l   equ $ - msg_res

    msg_d1999   db 10, "1999th digit after dot = "
    msg_d1999_l equ $ - msg_d1999

    dot_char    db '.'
    lp_char     db '('
    rp_char     db ')'
    newline     db 10

section .bss
    int_buf     resb 20
    frac_dig    resb 128
    seen_rem    resd 128
    digit_buf   resb 1

section .text
    global _start

_start:
    mov ecx, msg_res
    mov edx, msg_res_l
    call write_str

    mov eax, [int_val]
    mov ebx, [base_val]
    mov edi, int_buf + 19
.int_loop:
    xor edx, edx
    div ebx
    add dl, '0'
    dec edi
    mov [edi], dl
    test eax, eax
    jnz .int_loop
    mov ecx, edi
    mov edx, int_buf + 19
    sub edx, edi
    call write_str

    mov ecx, dot_char
    mov edx, 1
    call write_str

    mov eax, [frac_num]
    xor esi, esi
    mov edi, -1
.frac_loop:
    test eax, eax
    jz .print_frac
    xor ecx, ecx
.chk_seen:
    cmp ecx, esi
    jge .not_seen
    cmp [seen_rem + ecx*4], eax
    jne .next_seen
    mov edi, ecx
    jmp .print_frac
.next_seen:
    inc ecx
    jmp .chk_seen
.not_seen:
    mov [seen_rem + esi*4], eax
    xor edx, edx
    mul dword [base_val]
    div dword [frac_den]
    add al, '0'
    mov [frac_dig + esi], al
    inc esi
    mov eax, edx
    jmp .frac_loop

.print_frac:
    cmp edi, -1
    jne .with_per
    mov ecx, frac_dig
    mov edx, esi
    call write_str
    jmp .calc_1999
.with_per:
    test edi, edi
    jz .open_p
    mov ecx, frac_dig
    mov edx, edi
    call write_str
.open_p:
    mov ecx, lp_char
    mov edx, 1
    call write_str
    lea ecx, [frac_dig + edi]
    mov edx, esi
    sub edx, edi
    call write_str
    mov ecx, rp_char
    mov edx, 1
    call write_str

.calc_1999:
    mov eax, [frac_num]
    mov ecx, [target_pos]
    mov ebx, [base_val]
.iter_loop:
    xor edx, edx
    mul ebx
    div dword [frac_den]
    mov esi, eax
    mov eax, edx
    dec ecx
    jnz .iter_loop

    mov ecx, msg_d1999
    mov edx, msg_d1999_l
    call write_str

    mov eax, esi
    add al, '0'
    mov [digit_buf], al
    mov ecx, digit_buf
    mov edx, 1
    call write_str

    mov ecx, newline
    mov edx, 1
    call write_str

    mov eax, 1
    xor ebx, ebx
    int 0x80

write_str:
    push eax
    push ebx
    mov eax, 4
    mov ebx, 1
    int 0x80
    pop ebx
    pop eax
    ret
