section .data
    BASE             dd 13

    prompt_a         db "Enter first base-13 number (0-9, A-C): "
    prompt_a_len     equ $ - prompt_a

    prompt_b         db "Enter second base-13 number (0-9, A-C): "
    prompt_b_len     equ $ - prompt_b

    msg_prod         db "Product (base 13): "
    msg_prod_len     equ $ - msg_prod

    msg_quot         db "Quotient (base 13):  "
    msg_quot_len     equ $ - msg_quot

    msg_rem          db "Remainder (base 13): "
    msg_rem_len      equ $ - msg_rem

    msg_div_zero     db "Division: Error - division by zero", 10
    msg_div_zero_len equ $ - msg_div_zero

    msg_err_empty    db "Error: empty input", 10
    msg_err_empty_len equ $ - msg_err_empty

    msg_err_digit    db "Error: invalid base-13 number (allowed: optional '-', 0-9, A-C)", 10
    msg_err_digit_len equ $ - msg_err_digit

    msg_err_ovf      db "Error: 32-bit signed overflow", 10
    msg_err_ovf_len  equ $ - msg_err_ovf

    digits           db "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    minus_char       db '-'
    newline          db 10

section .bss
    char_buf    resb 1
    line_buf    resb 128
    out_buf     resb 48
    num_a       resd 1
    num_b       resd 1
    sign_a      resd 1
    sign_b      resd 1
    mag_a       resd 1
    mag_b       resd 1

section .text
    global _start

_start:
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_a
    mov edx, prompt_a_len
    int 0x80

    mov edi, line_buf
    mov ecx, 127
    call read_line
    test eax, eax
    jz .err_empty

    mov esi, line_buf
    mov ebx, [BASE]
    call parse_signed_base
    cmp edx, 1
    je .err_digit
    cmp edx, 2
    je .err_ovf
    mov [num_a], eax
    mov ecx, 0
    test eax, eax
    jns .a_pos
    mov ecx, 1
    neg eax
.a_pos:
    mov [sign_a], ecx
    mov [mag_a], eax

    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_b
    mov edx, prompt_b_len
    int 0x80

    mov edi, line_buf
    mov ecx, 127
    call read_line
    test eax, eax
    jz .err_empty

    mov esi, line_buf
    mov ebx, [BASE]
    call parse_signed_base
    cmp edx, 1
    je .err_digit
    cmp edx, 2
    je .err_ovf
    mov [num_b], eax
    mov ecx, 0
    test eax, eax
    jns .b_pos
    mov ecx, 1
    neg eax
.b_pos:
    mov [sign_b], ecx
    mov [mag_b], eax

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_prod
    mov edx, msg_prod_len
    int 0x80

    mov eax, [mag_a]
    mov ebx, [mag_b]
    mul ebx

    mov ecx, eax
    or ecx, edx
    jz .print_prod
    mov ecx, [sign_a]
    xor ecx, [sign_b]
    jz .print_prod
    push eax
    push edx
    mov eax, 4
    mov ebx, 1
    mov ecx, minus_char
    mov edx, 1
    int 0x80
    pop edx
    pop eax

.print_prod:
    mov ebx, [BASE]
    call print_uint64_base
    call print_newline

    mov ebx, [mag_b]
    test ebx, ebx
    jz .div_by_zero

    mov eax, [mag_a]
    xor edx, edx
    div ebx
    push edx
    push eax

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_quot
    mov edx, msg_quot_len
    int 0x80

    pop eax
    test eax, eax
    jz .print_q_mag
    mov ecx, [sign_a]
    xor ecx, [sign_b]
    jz .print_q_mag
    push eax
    mov eax, 4
    mov ebx, 1
    mov ecx, minus_char
    mov edx, 1
    int 0x80
    pop eax
.print_q_mag:
    xor edx, edx
    mov ebx, [BASE]
    call print_uint64_base
    call print_newline

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_rem
    mov edx, msg_rem_len
    int 0x80

    pop eax
    test eax, eax
    jz .print_r_mag
    cmp dword [sign_a], 0
    je .print_r_mag
    push eax
    mov eax, 4
    mov ebx, 1
    mov ecx, minus_char
    mov edx, 1
    int 0x80
    pop eax
.print_r_mag:
    xor edx, edx
    mov ebx, [BASE]
    call print_uint64_base
    call print_newline
    jmp .exit_ok

.div_by_zero:
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_div_zero
    mov edx, msg_div_zero_len
    int 0x80

.exit_ok:
    mov eax, 1
    xor ebx, ebx
    int 0x80

.err_empty:
    mov ecx, msg_err_empty
    mov edx, msg_err_empty_len
    jmp .print_err
.err_digit:
    mov ecx, msg_err_digit
    mov edx, msg_err_digit_len
    jmp .print_err
.err_ovf:
    mov ecx, msg_err_ovf
    mov edx, msg_err_ovf_len
.print_err:
    mov eax, 4
    mov ebx, 1
    int 0x80
    mov eax, 1
    mov ebx, 1
    int 0x80

print_uint64_base:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov esi, eax
    mov ecx, edx
    mov edi, out_buf + 47

.p64_loop:
    mov eax, ecx
    xor edx, edx
    div ebx
    mov ecx, eax

    mov eax, esi
    div ebx
    mov esi, eax

    mov al, [digits + edx]
    dec edi
    mov [edi], al

    mov eax, ecx
    or eax, esi
    jnz .p64_loop

    mov ecx, edi
    mov edx, out_buf + 47
    sub edx, edi
    mov eax, 4
    mov ebx, 1
    int 0x80

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

parse_signed_base:
    push ebx
    push ecx
    push esi
    push edi

    xor edi, edi
    cmp byte [esi], '-'
    jne .check_plus
    mov edi, 1
    inc esi
    jmp .start_digits
.check_plus:
    cmp byte [esi], '+'
    jne .start_digits
    inc esi
.start_digits:
    cmp byte [esi], 0
    je .psb_bad_digit
    xor eax, eax
.psb_loop:
    movzx ecx, byte [esi]
    test ecx, ecx
    jz .psb_done
    cmp ecx, '0'
    jb .psb_bad_digit
    cmp ecx, '9'
    jbe .psb_d
    cmp ecx, 'A'
    jb .psb_bad_digit
    cmp ecx, 'Z'
    jbe .psb_u
    cmp ecx, 'a'
    jb .psb_bad_digit
    cmp ecx, 'z'
    jbe .psb_l
    jmp .psb_bad_digit
.psb_d:
    sub ecx, '0'
    jmp .psb_chk
.psb_u:
    sub ecx, 'A'
    add ecx, 10
    jmp .psb_chk
.psb_l:
    sub ecx, 'a'
    add ecx, 10
.psb_chk:
    cmp ecx, ebx
    jae .psb_bad_digit
    xor edx, edx
    mul ebx
    test edx, edx
    jnz .psb_ovf
    add eax, ecx
    jc .psb_ovf
    inc esi
    jmp .psb_loop
.psb_done:
    test edi, edi
    jz .psb_pos
    cmp eax, 0x80000000
    ja .psb_ovf
    neg eax
    xor edx, edx
    jmp .psb_exit
.psb_pos:
    cmp eax, 0x7FFFFFFF
    ja .psb_ovf
    xor edx, edx
    jmp .psb_exit
.psb_bad_digit:
    mov edx, 1
    jmp .psb_exit
.psb_ovf:
    mov edx, 2
.psb_exit:
    pop edi
    pop esi
    pop ecx
    pop ebx
    ret

read_line:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov esi, edi
    mov ebx, ecx
    xor edx, edx
    push edx
.rl_loop:
    mov eax, 3
    push ebx
    mov ebx, 0
    mov ecx, char_buf
    mov edx, 1
    int 0x80
    pop ebx
    cmp eax, 0
    jle .rl_done
    mov al, [char_buf]
    cmp al, 10
    je .rl_done
    cmp al, 13
    je .rl_loop
    pop edx
    cmp edx, ebx
    jae .rl_skip
    mov [edi], al
    inc edi
    inc edx
.rl_skip:
    push edx
    jmp .rl_loop
.rl_done:
    pop edx
    mov byte [edi], 0
.trim_end:
    test edx, edx
    jz .trim_start
    mov al, [esi + edx - 1]
    cmp al, ' '
    je .cut_end
    cmp al, 9
    je .cut_end
    jmp .trim_start
.cut_end:
    dec edx
    mov byte [esi + edx], 0
    jmp .trim_end
.trim_start:
    xor ebx, ebx
.skip_lead:
    cmp ebx, edx
    jae .all_ws
    mov al, [esi + ebx]
    cmp al, ' '
    je .inc_lead
    cmp al, 9
    je .inc_lead
    jmp .do_shift
.inc_lead:
    inc ebx
    jmp .skip_lead
.all_ws:
    mov byte [esi], 0
    xor eax, eax
    jmp .rl_exit
.do_shift:
    test ebx, ebx
    jz .no_shift
    sub edx, ebx
    xor ecx, ecx
.shift_loop:
    mov al, [esi + ebx]
    mov [esi + ecx], al
    inc ebx
    inc ecx
    cmp ecx, edx
    jb .shift_loop
    mov byte [esi + edx], 0
.no_shift:
    mov eax, edx
.rl_exit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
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
