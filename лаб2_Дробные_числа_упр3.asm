section .data
    title       db "Lab 2 Exercise 3: Decimal fractions to base 2, 8, 16 (5 digits)", 10
    title_len   equ $ - title

    items_int   dd 0,     0,    0,    0,    217,  31,    725,    8846
    items_num   dd 625,   345,  225,  725,  375,  2375,  3125,   4
    items_den   dd 10000, 1000, 1000, 1000, 1000, 10000, 100000, 100
    cnt         equ 8

    lbl_a db "a) 0.0625", 10
    lbl_b db "b) 0.345", 10
    lbl_c db "c) 0.225", 10
    lbl_d db "d) 0.725", 10
    lbl_e db "e) 217.375", 10
    lbl_f db "f) 31.2375", 10
    lbl_g db "g) 725.03125", 10
    lbl_h db "h) 8846.04", 10
    lbl_ptrs dd lbl_a, lbl_b, lbl_c, lbl_d, lbl_e, lbl_f, lbl_g, lbl_h
    lbl_lens dd 10, 9, 9, 9, 11, 11, 13, 11

    msg_b2   db "   base 2:  "
    msg_b8   db "   base 8:  "
    msg_b16  db "   base 16: "
    msg_blen equ 12

    digits   db "0123456789ABCDEF"
    dot_char db '.'
    newline  db 10

section .bss
    int_buf  resb 40
    frac_buf resb 8
    cur_num  resd 1
    cur_den  resd 1

section .text
    global _start

_start:
    mov ecx, title
    mov edx, title_len
    call write_str

    xor esi, esi
.item_loop:
    cmp esi, cnt
    jge .done

    mov ecx, [lbl_ptrs + esi*4]
    mov edx, [lbl_lens + esi*4]
    call write_str

    mov ecx, msg_b2
    mov edx, msg_blen
    call write_str
    mov eax, [items_int + esi*4]
    mov ecx, [items_num + esi*4]
    mov edx, [items_den + esi*4]
    mov ebx, 2
    call print_fixed5

    mov ecx, msg_b8
    mov edx, msg_blen
    call write_str
    mov eax, [items_int + esi*4]
    mov ecx, [items_num + esi*4]
    mov edx, [items_den + esi*4]
    mov ebx, 8
    call print_fixed5

    mov ecx, msg_b16
    mov edx, msg_blen
    call write_str
    mov eax, [items_int + esi*4]
    mov ecx, [items_num + esi*4]
    mov edx, [items_den + esi*4]
    mov ebx, 16
    call print_fixed5

    inc esi
    jmp .item_loop

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

print_fixed5:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov [cur_num], ecx
    mov [cur_den], edx

    mov edi, int_buf + 39
.int_loop:
    xor edx, edx
    div ebx
    mov cl, [digits + edx]
    dec edi
    mov [edi], cl
    test eax, eax
    jnz .int_loop

    mov ecx, edi
    mov edx, int_buf + 39
    sub edx, edi
    call write_str

    mov ecx, dot_char
    mov edx, 1
    call write_str

    mov eax, [cur_num]
    xor esi, esi
.frac_loop:
    cmp esi, 5
    jge .frac_done
    xor edx, edx
    mul ebx
    div dword [cur_den]
    mov cl, [digits + eax]
    mov [frac_buf + esi], cl
    mov eax, edx
    inc esi
    jmp .frac_loop

.frac_done:
    mov ecx, frac_buf
    mov edx, 5
    call write_str

    mov ecx, newline
    mov edx, 1
    call write_str

    pop edi
    pop esi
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
