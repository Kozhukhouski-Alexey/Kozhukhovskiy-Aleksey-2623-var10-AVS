section .data
    title       db "Lab 3 Task 4 (Variant 10):", 10
                db "F1 = A | (B & C)", 10
                db "F2 = (A & B) | (A & C)", 10, 10
    title_len   equ $ - title

    hdr         db "A | B | C | F1 | F2 | Equal", 10
    hdr_len     equ $ - hdr
    sep_line    db "--+---+---+----+----+------", 10
    sep_len     equ $ - sep_line

    msg_yes     db 10, "Result: EQUIVALENT (YES)", 10
    msg_yes_len equ $ - msg_yes
    msg_no      db 10, "Result: NOT EQUIVALENT (NO)", 10
    msg_no_len  equ $ - msg_no

    s1          db " | "
    s2          db "  | "
    newline     db 10

section .bss
    digit_buf   resb 1
    all_eq      resb 1
    tmp_a       resb 1
    tmp_b       resb 1
    tmp_c       resb 1
    tmp_f1      resb 1
    tmp_f2      resb 1
    tmp_eq      resb 1

section .text
    global _start

_start:
    mov byte [all_eq], 1

    mov ecx, title
    mov edx, title_len
    call write_str

    mov ecx, hdr
    mov edx, hdr_len
    call write_str

    mov ecx, sep_line
    mov edx, sep_len
    call write_str

    mov esi, 7
.loop_abc:
    cmp esi, 0
    jl .done_check

    mov eax, esi
    shr eax, 2
    and eax, 1
    mov ebx, esi
    shr ebx, 1
    and ebx, 1
    mov ecx, esi
    and ecx, 1

    mov dl, bl
    and dl, cl
    or  dl, al

    mov dh, al
    and dh, bl
    mov ch, al
    and ch, cl
    or  dh, ch

    mov ch, 1
    cmp dl, dh
    je .same
    mov ch, 0
    mov byte [all_eq], 0
.same:

    mov [tmp_a], al
    mov [tmp_b], bl
    mov [tmp_c], cl
    mov [tmp_f1], dl
    mov [tmp_f2], dh
    mov [tmp_eq], ch

    mov al, [tmp_a]
    call print_bit
    mov ecx, s1
    mov edx, 3
    call write_str

    mov al, [tmp_b]
    call print_bit
    mov ecx, s1
    mov edx, 3
    call write_str

    mov al, [tmp_c]
    call print_bit
    mov ecx, s1
    mov edx, 3
    call write_str

    mov al, [tmp_f1]
    call print_bit
    mov ecx, s2
    mov edx, 4
    call write_str

    mov al, [tmp_f2]
    call print_bit
    mov ecx, s2
    mov edx, 4
    call write_str

    mov al, [tmp_eq]
    call print_bit
    mov ecx, newline
    mov edx, 1
    call write_str

    dec esi
    jmp .loop_abc

.done_check:
    cmp byte [all_eq], 1
    jne .not_eq
    mov ecx, msg_yes
    mov edx, msg_yes_len
    jmp .print_res
.not_eq:
    mov ecx, msg_no
    mov edx, msg_no_len
.print_res:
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
