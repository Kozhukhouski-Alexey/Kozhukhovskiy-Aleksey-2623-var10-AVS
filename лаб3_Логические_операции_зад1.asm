section .data
    title       db "Lab 3 Task 1 (Variant 10): C = (!B & A) <-> ((A -> !B) XOR B)", 10
    title_len   equ $ - title

    hdr         db "A | B | !B | !B&A | A->!B | (A->!B)^B | C", 10
    hdr_len     equ $ - hdr

    sep_line    db "--+---+----+------+-------+-----------+--", 10
    sep_len     equ $ - sep_line

    vals_a      db 1, 1, 0, 0
    vals_b      db 1, 0, 1, 0

    col_sep1    db " | "
    col_sep2    db "  | "
    col_sep3    db "    |  "
    col_sep4    db "    |     "
    col_sep5    db "     | "
    newline     db 10

section .bss
    digit_buf   resb 1

section .text
    global _start

_start:
    mov eax, 4
    mov ebx, 1
    mov ecx, title
    mov edx, title_len
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, hdr
    mov edx, hdr_len
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, sep_line
    mov edx, sep_len
    int 0x80

    xor esi, esi

.row_loop:
    cmp esi, 4
    jge .done

    movzx eax, byte [vals_a + esi]
    movzx ebx, byte [vals_b + esi]

    push eax
    call print_bit
    call print_sep1
    mov eax, ebx
    call print_bit
    call print_sep1
    pop eax

    mov cl, bl
    xor cl, 1
    push eax
    movzx eax, cl
    call print_bit
    call print_sep2
    pop eax

    mov ch, cl
    and ch, al
    push eax
    movzx eax, ch
    call print_bit
    call print_sep3
    pop eax

    mov dl, al
    xor dl, 1
    or  dl, cl
    push eax
    movzx eax, dl
    call print_bit
    call print_sep4
    pop eax

    mov dh, dl
    xor dh, bl
    push eax
    movzx eax, dh
    call print_bit
    call print_sep5
    pop eax

    mov al, ch
    xor al, dh
    xor al, 1
    movzx eax, al
    call print_bit
    call print_nl

    inc esi
    jmp .row_loop

.done:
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

print_sep1:
    push eax
    push ebx
    push ecx
    push edx
    mov eax, 4
    mov ebx, 1
    mov ecx, col_sep1
    mov edx, 3
    int 0x80
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

print_sep2:
    push eax
    push ebx
    push ecx
    push edx
    mov eax, 4
    mov ebx, 1
    mov ecx, col_sep2
    mov edx, 4
    int 0x80
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

print_sep3:
    push eax
    push ebx
    push ecx
    push edx
    mov eax, 4
    mov ebx, 1
    mov ecx, col_sep3
    mov edx, 7
    int 0x80
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

print_sep4:
    push eax
    push ebx
    push ecx
    push edx
    mov eax, 4
    mov ebx, 1
    mov ecx, col_sep4
    mov edx, 10
    int 0x80
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

print_sep5:
    push eax
    push ebx
    push ecx
    push edx
    mov eax, 4
    mov ebx, 1
    mov ecx, col_sep5
    mov edx, 7
    int 0x80
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

print_nl:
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
