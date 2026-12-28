section .data
    ARR         db 0xC6, 0x38, 0x1B, 0x06, 0x55, 0xCF, 0x01, 0x83
    ARR_LEN     equ 8

    msg_hex     db "Bytes (hex): "
    msg_hex_len equ $ - msg_hex

    msg_bin     db "Bits  (64):  "
    msg_bin_len equ $ - msg_bin

    msg_res     db "Pairs of 1s surrounded by 0s: "
    msg_res_len equ $ - msg_res

    hex_digits  db "0123456789ABCDEF"
    space_char  db ' '
    newline     db 10

section .bss
    pair_count  resd 1
    char_buf    resb 1
    out_buf     resb 16

section .text
    global _start

_start:
    mov esi, ARR
    mov ecx, ARR_LEN
    xor edx, edx
    xor edi, edi

.byte_loop:
    mov al, [esi]
    mov ebx, 8

.bit_loop:
    test al, 0x80
    jz .is_zero

    inc edx
    jmp .next_bit

.is_zero:
    cmp edx, 2
    jne .reset_run
    inc edi
.reset_run:
    xor edx, edx

.next_bit:
    shl al, 1
    dec ebx
    jnz .bit_loop

    inc esi
    dec ecx
    jnz .byte_loop

    cmp edx, 2
    jne .save_res
    inc edi

.save_res:
    mov [pair_count], edi

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_hex
    mov edx, msg_hex_len
    int 0x80

    mov esi, ARR
    mov ecx, ARR_LEN
.print_hex_loop:
    movzx eax, byte [esi]
    push eax
    shr eax, 4
    and eax, 0x0F
    mov al, [hex_digits + eax]
    call print_char
    pop eax
    and eax, 0x0F
    mov al, [hex_digits + eax]
    call print_char

    cmp ecx, 1
    je .hex_no_sp
    mov al, ' '
    call print_char
.hex_no_sp:
    inc esi
    dec ecx
    jnz .print_hex_loop
    call print_newline

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_bin
    mov edx, msg_bin_len
    int 0x80

    mov esi, ARR
    mov ecx, ARR_LEN
.print_bin_byte:
    mov al, [esi]
    mov ebx, 8
.print_bin_bit:
    push eax
    test al, 0x80
    jz .pb_zero
    mov al, '1'
    jmp .pb_emit
.pb_zero:
    mov al, '0'
.pb_emit:
    call print_char
    pop eax
    shl al, 1
    dec ebx
    jnz .print_bin_bit

    cmp ecx, 1
    je .bin_no_sp
    mov al, ' '
    call print_char
.bin_no_sp:
    inc esi
    dec ecx
    jnz .print_bin_byte
    call print_newline

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_res
    mov edx, msg_res_len
    int 0x80

    mov eax, [pair_count]
    call print_uint32
    call print_newline

    mov eax, 1
    xor ebx, ebx
    int 0x80

print_char:
    push eax
    push ebx
    push ecx
    push edx
    mov [char_buf], al
    mov eax, 4
    mov ebx, 1
    mov ecx, char_buf
    mov edx, 1
    int 0x80
    pop edx
    pop ecx
    pop ebx
    pop eax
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
