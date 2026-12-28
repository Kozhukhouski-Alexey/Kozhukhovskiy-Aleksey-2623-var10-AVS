section .data
    X           dd 2

    title       db "Lab 3 Task 5 (Variant 10): !((X > 3) | (X < 3)) | (X < 1) at X = 2", 10
    title_len   equ $ - title

    msg_p1      db "X > 3 = "
    msg_p1_len  equ $ - msg_p1

    msg_p2      db "X < 3 = "
    msg_p2_len  equ $ - msg_p2

    msg_p3      db "!((X > 3) | (X < 3)) = "
    msg_p3_len  equ $ - msg_p3

    msg_p4      db "X < 1 = "
    msg_p4_len  equ $ - msg_p4

    msg_res     db "Result: "
    msg_res_len equ $ - msg_res

    msg_true    db " (TRUE)", 10
    msg_true_len equ $ - msg_true

    msg_false   db " (FALSE)", 10
    msg_false_len equ $ - msg_false

    newline     db 10

section .bss
    digit_buf   resb 1

section .text
    global _start

_start:
    mov ecx, title
    mov edx, title_len
    call write_str

    mov eax, [X]

    cmp eax, 3
    setg bl
    movzx ebx, bl

    cmp eax, 3
    setl cl
    movzx ecx, cl

    mov dl, bl
    or  dl, cl
    xor dl, 1
    movzx edx, dl

    cmp eax, 1
    setl bh

    push ebx
    push ecx
    push edx

    mov ecx, msg_p1
    mov edx, msg_p1_len
    call write_str
    mov al, bl
    call print_bit
    mov ecx, newline
    mov edx, 1
    call write_str

    mov ecx, msg_p2
    mov edx, msg_p2_len
    call write_str
    mov eax, [esp + 4]
    call print_bit
    mov ecx, newline
    mov edx, 1
    call write_str

    mov ecx, msg_p3
    mov edx, msg_p3_len
    call write_str
    mov eax, [esp]
    call print_bit
    mov ecx, newline
    mov edx, 1
    call write_str

    mov ecx, msg_p4
    mov edx, msg_p4_len
    call write_str
    mov eax, [esp + 8]
    mov al, ah
    call print_bit
    mov ecx, newline
    mov edx, 1
    call write_str

    pop edx
    pop ecx
    pop ebx
    or  dl, bh

    push edx
    mov ecx, msg_res
    mov edx, msg_res_len
    call write_str
    pop edx
    mov al, dl
    call print_bit

    test dl, dl
    jz .is_false
    mov ecx, msg_true
    mov edx, msg_true_len
    jmp .print_label
.is_false:
    mov ecx, msg_false
    mov edx, msg_false_len
.print_label:
    call write_str

    mov eax, 1
    xor ebx, ebx
    int 0x80

print_bit:
    push eax
    push ebx
    push ecx
    push edx
    add al, '0'
    mov [digit_buf], al
    mov eax, 4
    mov ebx, 1
    mov ecx, digit_buf
    mov edx, 1
    int 0x80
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
