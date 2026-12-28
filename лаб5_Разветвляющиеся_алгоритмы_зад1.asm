section .data
    A           dd 8
    B           dd 1
    C           dd 2
    D           dd 1
    X1          dd 7
    X2          dd 2

    msg_x1      db "Case 1 (X = 7 >= 5): Y = AX - B = "
    msg_x1_len  equ $ - msg_x1

    msg_x2      db "Case 2 (X = 2 < 5):  Y = C^2*X + 5D = "
    msg_x2_len  equ $ - msg_x2

    minus_char  db '-'
    newline     db 10

section .bss
    result      resd 1
    out_buf     resb 16

section .text
    global _start

_start:
    mov eax, [X1]
    call calc_y
    mov [result], eax

    mov ecx, msg_x1
    mov edx, msg_x1_len
    call write_str

    mov eax, [result]
    call print_signed_int

    mov ecx, newline
    mov edx, 1
    call write_str

    mov eax, [X2]
    call calc_y
    mov [result], eax

    mov ecx, msg_x2
    mov edx, msg_x2_len
    call write_str

    mov eax, [result]
    call print_signed_int

    mov ecx, newline
    mov edx, 1
    call write_str

    mov eax, 1
    xor ebx, ebx
    int 0x80

calc_y:
    push ebx
    push ecx

    cmp eax, 5
    jl .below_five

    imul eax, [A]
    sub eax, [B]
    jmp .done

.below_five:
    mov ebx, [C]
    imul ebx, ebx
    imul eax, ebx
    mov ecx, [D]
    imul ecx, 5
    add eax, ecx

.done:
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

write_str:
    push eax
    push ebx
    mov eax, 4
    mov ebx, 1
    int 0x80
    pop ebx
    pop eax
    ret
