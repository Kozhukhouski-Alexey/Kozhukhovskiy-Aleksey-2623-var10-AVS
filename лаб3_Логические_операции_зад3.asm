section .data
    title       db "Lab 3 Task 3 (Variant 10):", 10
                db "D = (!A | B) | (B | C) | (A & C)", 10
                db "Step 1 (assoc + idempotence B|B=B): !A | B | C | (A & C)", 10
                db "Step 2 (absorption C|(A&C)=C):      !A | B | C", 10, 10
    title_len   equ $ - title

    hdr         db "A | B | C | D_orig | D_simp | Equal", 10
    hdr_len     equ $ - hdr
    sep_line    db "--+---+---+--------+--------+------", 10
    sep_len     equ $ - sep_line

    msg_ok      db 10, "Verification: ALL 8 rows match (simplification is CORRECT).", 10
    msg_ok_len  equ $ - msg_ok
    msg_fail    db 10, "Verification: MISMATCH found!", 10
    msg_fail_len equ $ - msg_fail

    s1          db " | "
    s2          db "      | "
    s3          db "      | "
    newline     db 10

section .bss
    digit_buf   resb 1
    all_eq      resb 1
    tmp_a       resb 1
    tmp_b       resb 1
    tmp_c       resb 1
    tmp_dorig   resb 1
    tmp_dsimp   resb 1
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
    jl .verify

    mov eax, esi
    shr eax, 2
    and eax, 1
    mov ebx, esi
    shr ebx, 1
    and ebx, 1
    mov ecx, esi
    and ecx, 1

    mov dl, al
    xor dl, 1
    mov dh, dl
    or  dh, bl
    mov ch, bl
    or  ch, cl
    or  dh, ch
    mov ch, al
    and ch, cl
    or  dh, ch

    or  dl, bl
    or  dl, cl

    mov ch, 1
    cmp dh, dl
    je .eq_ok
    mov ch, 0
    mov byte [all_eq], 0
.eq_ok:

    mov [tmp_a], al
    mov [tmp_b], bl
    mov [tmp_c], cl
    mov [tmp_dorig], dh
    mov [tmp_dsimp], dl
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

    mov al, [tmp_dorig]
    call print_bit
    mov ecx, s2
    mov edx, 8
    call write_str

    mov al, [tmp_dsimp]
    call print_bit
    mov ecx, s3
    mov edx, 8
    call write_str

    mov al, [tmp_eq]
    call print_bit
    mov ecx, newline
    mov edx, 1
    call write_str

    dec esi
    jmp .loop_abc

.verify:
    cmp byte [all_eq], 1
    jne .bad
    mov ecx, msg_ok
    mov edx, msg_ok_len
    jmp .print_ver
.bad:
    mov ecx, msg_fail
    mov edx, msg_fail_len
.print_ver:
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
