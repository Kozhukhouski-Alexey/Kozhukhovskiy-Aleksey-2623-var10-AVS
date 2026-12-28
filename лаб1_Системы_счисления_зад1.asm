section .data
    prompt_base     db "Enter base (2..36): "
    prompt_base_len equ $ - prompt_base

    prompt_num      db "Enter number: "
    prompt_num_len  equ $ - prompt_num

    msg_res         db "Decimal: "
    msg_res_len     equ $ - msg_res

    msg_err_base    db "Error: base must be an integer from 2 to 36", 10
    msg_err_base_len equ $ - msg_err_base

    msg_err_empty   db "Error: empty input", 10
    msg_err_empty_len equ $ - msg_err_empty

    msg_err_digit   db "Error: invalid digit for the given base", 10
    msg_err_digit_len equ $ - msg_err_digit

    msg_err_ovf     db "Error: 32-bit unsigned overflow", 10
    msg_err_ovf_len equ $ - msg_err_ovf

    newline         db 10

section .bss
    char_buf    resb 1
    line_buf    resb 128
    out_buf     resb 16
    base_val    resd 1

section .text
    global _start

_start:
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_base
    mov edx, prompt_base_len
    int 0x80

    mov edi, line_buf
    mov ecx, 127
    call read_line
    test eax, eax
    jz .err_empty

    mov esi, line_buf
    call parse_decimal
    jc .err_base
    cmp eax, 2
    jb .err_base
    cmp eax, 36
    ja .err_base
    mov [base_val], eax

    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_num
    mov edx, prompt_num_len
    int 0x80

    mov edi, line_buf
    mov ecx, 127
    call read_line
    test eax, eax
    jz .err_empty

    mov esi, line_buf
    mov ebx, [base_val]
    xor eax, eax

.convert_loop:
    movzx ecx, byte [esi]
    test ecx, ecx
    jz .convert_done

    cmp ecx, '0'
    jb .err_digit
    cmp ecx, '9'
    jbe .is_digit
    cmp ecx, 'A'
    jb .err_digit
    cmp ecx, 'Z'
    jbe .is_upper
    cmp ecx, 'a'
    jb .err_digit
    cmp ecx, 'z'
    jbe .is_lower
    jmp .err_digit

.is_digit:
    sub ecx, '0'
    jmp .check_range
.is_upper:
    sub ecx, 'A'
    add ecx, 10
    jmp .check_range
.is_lower:
    sub ecx, 'a'
    add ecx, 10

.check_range:
    cmp ecx, ebx
    jae .err_digit

    xor edx, edx
    mul ebx
    test edx, edx
    jnz .err_ovf
    add eax, ecx
    jc .err_ovf

    inc esi
    jmp .convert_loop

.convert_done:
    push eax
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_res
    mov edx, msg_res_len
    int 0x80
    pop eax

    call print_uint32
    call print_newline

    mov eax, 1
    xor ebx, ebx
    int 0x80

.err_empty:
    mov ecx, msg_err_empty
    mov edx, msg_err_empty_len
    jmp .print_err
.err_base:
    mov ecx, msg_err_base
    mov edx, msg_err_base_len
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
    jae .rl_skip_store
    mov [edi], al
    inc edi
    inc edx
.rl_skip_store:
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
    jae .shift_done_zero
    mov al, [esi + ebx]
    cmp al, ' '
    je .inc_lead
    cmp al, 9
    je .inc_lead
    jmp .do_shift
.inc_lead:
    inc ebx
    jmp .skip_lead
.shift_done_zero:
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

parse_decimal:
    push ebx
    push ecx
    push edx
    push esi

    xor eax, eax
    xor ecx, ecx
    mov ebx, 10
.pd_loop:
    movzx edx, byte [esi]
    test edx, edx
    jz .pd_end
    cmp edx, '0'
    jb .pd_err
    cmp edx, '9'
    ja .pd_err
    sub edx, '0'
    push edx
    xor edx, edx
    mul ebx
    test edx, edx
    pop edx
    jnz .pd_err
    add eax, edx
    jc .pd_err
    inc ecx
    inc esi
    jmp .pd_loop
.pd_end:
    test ecx, ecx
    jz .pd_err
    clc
    jmp .pd_exit
.pd_err:
    stc
.pd_exit:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

print_uint32:
    push eax
    push ebx
    push ecx
    push edx
    push edi

    mov edi, out_buf + 15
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
