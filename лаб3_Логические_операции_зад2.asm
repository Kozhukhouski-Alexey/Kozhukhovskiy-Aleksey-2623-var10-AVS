section .data
    title       db "Lab 3 Task 2 (Variant 10): F(A,B) = !((!A | B) & A) & !B", 10, 10
    title_len   equ $ - title

    circuit     db "Logic circuit (3 NOT, 1 OR, 2 AND):", 10
                db "  A ---[NOT]---\", 10
                db "                [OR]---\", 10
                db "  B -----------/        [AND]---[NOT]---\", 10
                db "  A -------------------/                 [AND]---> F(A,B)", 10
                db "  B ---[NOT]----------------------------/", 10, 10
    circuit_len equ $ - circuit

    hdr         db "A | B | !A | !A|B | (!A|B)&A | !((!A|B)&A) | !B | F(A,B)", 10
    hdr_len     equ $ - hdr
    sep_line    db "--+---+----+------+----------+-------------+----+-------", 10
    sep_len     equ $ - sep_line

    vals_a      db 1, 1, 0, 0
    vals_b      db 1, 0, 1, 0

    s_a         db " | "
    s_b         db "  | "
    s_c         db "    |    "
    s_d         db "    |      "
    s_e         db "      | "
    s_f         db "  | "
    newline     db 10

section .bss
    digit_buf   resb 1
    tmp_a       resb 1
    tmp_b       resb 1
    tmp_na      resb 1
    tmp_or      resb 1
    tmp_and1    resb 1
    tmp_not1    resb 1
    tmp_nb      resb 1
    tmp_f       resb 1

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
    mov ecx, circuit
    mov edx, circuit_len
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

    mov al, [vals_a + esi]
    mov bl, [vals_b + esi]
    mov [tmp_a], al
    mov [tmp_b], bl

    mov cl, al
    xor cl, 1
    mov [tmp_na], cl

    mov dl, cl
    or  dl, bl
    mov [tmp_or], dl

    mov ch, dl
    and ch, al
    mov [tmp_and1], ch

    mov dh, ch
    xor dh, 1
    mov [tmp_not1], dh

    mov cl, bl
    xor cl, 1
    mov [tmp_nb], cl

    and dh, cl
    mov [tmp_f], dh

    mov al, [tmp_a]
    call print_bit
    mov ecx, s_a
    mov edx, 3
    call write_str

    mov al, [tmp_b]
    call print_bit
    mov ecx, s_a
    mov edx, 3
    call write_str

    mov al, [tmp_na]
    call print_bit
    mov ecx, s_b
    mov edx, 4
    call write_str

    mov al, [tmp_or]
    call print_bit
    mov ecx, s_c
    mov edx, 9
    call write_str

    mov al, [tmp_and1]
    call print_bit
    mov ecx, s_d
    mov edx, 11
    call write_str

    mov al, [tmp_not1]
    call print_bit
    mov ecx, s_e
    mov edx, 8
    call write_str

    mov al, [tmp_nb]
    call print_bit
    mov ecx, s_f
    mov edx, 4
    call write_str

    mov al, [tmp_f]
    call print_bit
    mov ecx, newline
    mov edx, 1
    call write_str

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

write_str:
    push eax
    push ebx
    mov eax, 4
    mov ebx, 1
    int 0x80
    pop ebx
    pop eax
    ret
