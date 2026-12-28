section .data
    prompt_a         db "Enter A (signed int): "
    prompt_a_len     equ $ - prompt_a

    prompt_b         db "Enter B (signed int): "
    prompt_b_len     equ $ - prompt_b

    prompt_c         db "Enter C (signed int): "
    prompt_c_len     equ $ - prompt_c

    msg_res          db "X = 2B - 1 + 4(A - 3C) = "
    msg_res_len      equ $ - msg_res

    msg_err_empty    db "Error: empty input", 10
    msg_err_empty_len equ $ - msg_err_empty

    msg_err_num      db "Error: invalid signed 32-bit integer", 10
    msg_err_num_len  equ $ - msg_err_num

    minus_char       db '-'
    newline          db 10

section .bss
    char_buf    resb 1
    line_buf    resb 64
    out_buf     resb 16
    val_a       resd 1
    val_b       resd 1
    val_c       resd 1
    val_x       resd 1

section .text
    global _start

_start:
    mov ecx, prompt_a
    mov edx, prompt_a_len
    call write_str
    mov edi, line_buf
    mov ecx, 63
    call read_line
    test eax, eax
    jz .err_empty
    mov esi, line_buf
    call parse_signed_dec
    jc .err_num
    mov [val_a], eax

    mov ecx, prompt_b
    mov edx, prompt_b_len
    call write_str
    mov edi, line_buf
    mov ecx, 63
    call read_line
    test eax, eax
    jz .err_empty
    mov esi, line_buf
    call parse_signed_dec
    jc .err_num
    mov [val_b], eax

    mov ecx, prompt_c
    mov edx, prompt_c_len
    call write_str
    mov edi, line_buf
    mov ecx, 63
    call read_line
    test eax, eax
    jz .err_empty
    mov esi, line_buf
    call parse_signed_dec
    jc .err_num
    mov [val_c], eax

    mov eax, [val_b]
    sal eax, 1
    dec eax

    mov ebx, [val_c]
    imul ebx, 3
    mov ecx, [val_a]
    sub ecx, ebx
    sal ecx, 2

    add eax, ecx
    mov [val_x], eax

    mov ecx, msg_res
    mov edx, msg_res_len
    call write_str

    mov eax, [val_x]
    call print_signed_int

    mov ecx, newline
    mov edx, 1
    call write_str

    mov eax, 1
    xor ebx, ebx
    int 0x80

.err_empty:
    mov ecx, msg_err_empty
    mov edx, msg_err_empty_len
    jmp .print_err
.err_num:
    mov ecx, msg_err_num
    mov edx, msg_err_num_len
.print_err:
    call write_str
    mov eax, 1
    mov ebx, 1
    int 0x80

parse_signed_dec:
    push ebx
    push ecx
    push edx
    push esi
    push edi

    xor edi, edi
    cmp byte [esi], '-'
    jne .chk_plus
    mov edi, 1
    inc esi
    jmp .chk_empty
.chk_plus:
    cmp byte [esi], '+'
    jne .chk_empty
    inc esi
.chk_empty:
    cmp byte [esi], 0
    je .psd_err

    xor eax, eax
    mov ebx, 10
.psd_loop:
    movzx ecx, byte [esi]
    test ecx, ecx
    jz .psd_done
    cmp ecx, '0'
    jb .psd_err
    cmp ecx, '9'
    ja .psd_err
    sub ecx, '0'

    xor edx, edx
    mul ebx
    test edx, edx
    jnz .psd_err
    add eax, ecx
    jc .psd_err

    inc esi
    jmp .psd_loop

.psd_done:
    test edi, edi
    jz .psd_pos
    cmp eax, 0x80000000
    ja .psd_err
    neg eax
    clc
    jmp .psd_exit
.psd_pos:
    cmp eax, 0x7FFFFFFF
    ja .psd_err
    clc
    jmp .psd_exit
.psd_err:
    stc
.psd_exit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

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

write_str:
    push eax
    push ebx
    mov eax, 4
    mov ebx, 1
    int 0x80
    pop ebx
    pop eax
    ret
