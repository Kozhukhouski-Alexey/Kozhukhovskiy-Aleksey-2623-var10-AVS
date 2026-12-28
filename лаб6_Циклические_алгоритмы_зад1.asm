section .data
    a           dd 1
    b           dd 6
    h           dd 1

    message     db "Result: "
    message_len equ $ - message

    minus_char  db '-'
    newline     db 10

section .bss
    sum         resd 1
    out_buf     resb 16

section .text
    global _start

_start:
    mov eax, [a]
    mov ebx, [b]
    mov ecx, [h]
    xor edx, edx

    cmp eax, ebx
    jg .end_loop

.loop_start:
    mov esi, eax
    shl esi, 2
    add esi, eax
    inc esi

    add edx, esi

    add eax, ecx
    cmp eax, ebx
    jle .loop_start

.end_loop:
    mov [sum], edx

    mov eax, 4
    mov ebx, 1
    mov ecx, message
    mov edx, message_len
    int 0x80

    mov eax, [sum]
    call print_signed_int

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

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
