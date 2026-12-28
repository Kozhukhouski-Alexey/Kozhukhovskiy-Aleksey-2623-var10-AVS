section .data
    prompt_hex       db "Enter hexadecimal number: "
    prompt_hex_len   equ $ - prompt_hex

    msg_bin          db "Binary: "
    msg_bin_len      equ $ - msg_bin

    msg_err_empty    db "Error: empty input", 10
    msg_err_empty_len equ $ - msg_err_empty

    msg_err_hex      db "Error: hex number must contain only 0-9, A-F, a-f", 10
    msg_err_hex_len  equ $ - msg_err_hex

    newline          db 10

section .bss
    char_buf    resb 1
    hex_buf     resb 68
    bin_buf     resb 260

section .text
    global _start

_start:
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_hex
    mov edx, prompt_hex_len
    int 0x80

    mov edi, hex_buf
    mov ecx, 64
    call read_line
    test eax, eax
    jz .err_empty

    mov esi, hex_buf
    mov edi, bin_buf

.conv_loop:
    movzx eax, byte [esi]
    test eax, eax
    jz .conv_done

    cmp eax, '0'
    jb .err_hex
    cmp eax, '9'
    jbe .is_digit
    cmp eax, 'A'
    jb .err_hex
    cmp eax, 'F'
    jbe .is_upper
    cmp eax, 'a'
    jb .err_hex
    cmp eax, 'f'
    jbe .is_lower
    jmp .err_hex

.is_digit:
    sub eax, '0'
    jmp .emit_nibble
.is_upper:
    sub eax, 'A'
    add eax, 10
    jmp .emit_nibble
.is_lower:
    sub eax, 'a'
    add eax, 10

.emit_nibble:
    mov ecx, 4
    mov ebx, 8
.bit_loop:
    mov dl, '0'
    test eax, ebx
    jz .store_bit
    mov dl, '1'
.store_bit:
    mov [edi], dl
    inc edi
    shr ebx, 1
    dec ecx
    jnz .bit_loop

    inc esi
    jmp .conv_loop

.conv_done:
    mov byte [edi], 0

    mov esi, bin_buf
.skip_zeros:
    cmp byte [esi], '0'
    jne .print_out
    cmp byte [esi + 1], 0
    je .print_out
    inc esi
    jmp .skip_zeros

.print_out:
    push esi
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_bin
    mov edx, msg_bin_len
    int 0x80
    pop esi

    mov edx, edi
    sub edx, esi
    mov ecx, esi
    mov eax, 4
    mov ebx, 1
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    mov eax, 1
    xor ebx, ebx
    int 0x80

.err_empty:
    mov ecx, msg_err_empty
    mov edx, msg_err_empty_len
    jmp .print_err
.err_hex:
    mov ecx, msg_err_hex
    mov edx, msg_err_hex_len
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
