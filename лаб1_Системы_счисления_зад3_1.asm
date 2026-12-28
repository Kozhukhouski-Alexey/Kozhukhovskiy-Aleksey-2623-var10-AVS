section .data
    prompt_bin       db "Enter binary number: "
    prompt_bin_len   equ $ - prompt_bin

    msg_hex          db "Hex: "
    msg_hex_len      equ $ - msg_hex

    msg_bin          db "Bin: "
    msg_bin_len      equ $ - msg_bin

    msg_err_empty    db "Error: empty input", 10
    msg_err_empty_len equ $ - msg_err_empty

    msg_err_bin      db "Error: binary number must contain only 0 and 1", 10
    msg_err_bin_len  equ $ - msg_err_bin

    hex_digits       db "0123456789ABCDEF"
    newline          db 10

section .bss
    char_buf     resb 1
    bin_buf      resb 260
    hex_buf      resb 80
    bin_back_buf resb 264

section .text
    global _start

_start:
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_bin
    mov edx, prompt_bin_len
    int 0x80

    mov edi, bin_buf
    mov ecx, 255
    call read_line
    test eax, eax
    jz .err_empty

    mov esi, bin_buf
    mov ecx, eax
.val_loop:
    mov bl, [esi]
    cmp bl, '0'
    je .val_ok
    cmp bl, '1'
    je .val_ok
    jmp .err_bin
.val_ok:
    inc esi
    dec ecx
    jnz .val_loop

    mov esi, bin_buf
.skip_zeros:
    mov bl, [esi]
    cmp bl, '0'
    jne .zeros_done
    cmp byte [esi + 1], 0
    je .zeros_done
    inc esi
    jmp .skip_zeros
.zeros_done:
    push esi
    xor ecx, ecx
.len_loop:
    cmp byte [esi + ecx], 0
    je .len_done
    inc ecx
    jmp .len_loop
.len_done:
    mov edi, hex_buf + 79
    mov byte [edi], 0
    mov ebx, esi
    add ebx, ecx

.tetrad_loop:
    xor eax, eax
    mov edx, 1
.bit_loop:
    cmp ebx, esi
    jbe .save_nibble
    dec ebx
    cmp byte [ebx], '1'
    jne .not_one
    add eax, edx
.not_one:
    shl edx, 1
    cmp edx, 16
    jb .bit_loop
.save_nibble:
    mov dl, [hex_digits + eax]
    dec edi
    mov [edi], dl
    cmp ebx, esi
    ja .tetrad_loop

    pop esi

    push edi
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_hex
    mov edx, msg_hex_len
    int 0x80
    pop edi

    push edi
    mov ecx, edi
    mov edx, hex_buf + 79
    sub edx, edi
    mov eax, 4
    mov ebx, 1
    int 0x80
    call print_newline
    pop esi

    mov edi, bin_back_buf
.hex_to_bin_loop:
    movzx eax, byte [esi]
    test eax, eax
    jz .hex_to_bin_done
    cmp eax, '9'
    jbe .h_digit
    sub eax, 'A'
    add eax, 10
    jmp .emit_tetrad
.h_digit:
    sub eax, '0'
.emit_tetrad:
    mov ecx, 4
    mov ebx, 8
.emit_bit:
    mov dl, '0'
    test eax, ebx
    jz .store_bit
    mov dl, '1'
.store_bit:
    mov [edi], dl
    inc edi
    shr ebx, 1
    dec ecx
    jnz .emit_bit
    inc esi
    jmp .hex_to_bin_loop

.hex_to_bin_done:
    mov byte [edi], 0

    mov esi, bin_back_buf
.skip_back_zeros:
    cmp byte [esi], '0'
    jne .print_back
    cmp byte [esi + 1], 0
    je .print_back
    inc esi
    jmp .skip_back_zeros

.print_back:
    push esi
    push edi
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_bin
    mov edx, msg_bin_len
    int 0x80
    pop edi
    pop esi

    mov ecx, esi
    mov edx, edi
    sub edx, esi
    mov eax, 4
    mov ebx, 1
    int 0x80
    call print_newline

    mov eax, 1
    xor ebx, ebx
    int 0x80

.err_empty:
    mov ecx, msg_err_empty
    mov edx, msg_err_empty_len
    jmp .print_err
.err_bin:
    mov ecx, msg_err_bin
    mov edx, msg_err_bin_len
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
