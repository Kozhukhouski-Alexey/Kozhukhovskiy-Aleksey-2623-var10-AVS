section .data
    items_int  dd 524, 222, 579, 847, 53
    items_num  dd 0,   0,   5,   625, 35
    items_den  dd 1,   1,   10,  1000, 100
    items_cnt  equ 5

    lbl_a db "a) 524", 10
    lbl_b db "b) 222", 10
    lbl_c db "c) 579.5", 10
    lbl_d db "d) 847.625", 10
    lbl_e db "e) 53.35", 10
    lbl_ptrs dd lbl_a, lbl_b, lbl_c, lbl_d, lbl_e
    lbl_lens dd 7, 7, 9, 11, 9

    msg_b2  db "   base 2:  "
    msg_b8  db "   base 8:  "
    msg_b16 db "   base 16: "
    msg_b_len equ 12

    digits   db "0123456789ABCDEF"
    dot_char db '.'
    lp_char  db '('
    rp_char  db ')'
    newline  db 10

section .bss
    int_buf   resb 40
    frac_dig  resb 128
    seen_rem  resd 128
    cur_num   resd 1
    cur_den   resd 1
    cur_base  resd 1

section .text
    global _start

_start:
    xor esi, esi

.item_loop:
    cmp esi, items_cnt
    jge .done

    mov ecx, [lbl_ptrs + esi*4]
    mov edx, [lbl_lens + esi*4]
    mov eax, 4
    mov ebx, 1
    int 0x80

    mov ecx, msg_b2
    mov edx, msg_b_len
    mov eax, 4
    mov ebx, 1
    int 0x80

    mov eax, [items_int + esi*4]
    mov ecx, [items_num + esi*4]
    mov edx, [items_den + esi*4]
    mov ebx, 2
    call print_number_in_base

    mov ecx, msg_b8
    mov edx, msg_b_len
    mov eax, 4
    mov ebx, 1
    int 0x80

    mov eax, [items_int + esi*4]
    mov ecx, [items_num + esi*4]
    mov edx, [items_den + esi*4]
    mov ebx, 8
    call print_number_in_base

    mov ecx, msg_b16
    mov edx, msg_b_len
    mov eax, 4
    mov ebx, 1
    int 0x80

    mov eax, [items_int + esi*4]
    mov ecx, [items_num + esi*4]
    mov edx, [items_den + esi*4]
    mov ebx, 16
    call print_number_in_base

    inc esi
    jmp .item_loop

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

print_number_in_base:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov [cur_num], ecx
    mov [cur_den], edx
    mov [cur_base], ebx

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
    mov eax, 4
    mov ebx, 1
    int 0x80

    mov eax, [cur_num]
    test eax, eax
    jz .finish_line

    mov eax, 4
    mov ebx, 1
    mov ecx, dot_char
    mov edx, 1
    int 0x80

    mov eax, [cur_num]
    xor esi, esi
    mov edi, -1

.frac_loop:
    test eax, eax
    jz .print_frac
    cmp esi, 64
    jge .print_frac

    xor ecx, ecx
.check_seen:
    cmp ecx, esi
    jge .not_seen
    cmp [seen_rem + ecx*4], eax
    jne .next_seen
    mov edi, ecx
    jmp .print_frac
.next_seen:
    inc ecx
    jmp .check_seen

.not_seen:
    mov [seen_rem + esi*4], eax

    xor edx, edx
    mul dword [cur_base]
    div dword [cur_den]

    mov cl, [digits + eax]
    mov [frac_dig + esi], cl
    inc esi
    mov eax, edx
    jmp .frac_loop

.print_frac:
    cmp edi, -1
    jne .print_with_period

    mov eax, 4
    mov ebx, 1
    mov ecx, frac_dig
    mov edx, esi
    int 0x80
    jmp .finish_line

.print_with_period:
    test edi, edi
    jz .open_paren
    mov eax, 4
    mov ebx, 1
    mov ecx, frac_dig
    mov edx, edi
    int 0x80

.open_paren:
    mov eax, 4
    mov ebx, 1
    mov ecx, lp_char
    mov edx, 1
    int 0x80

    lea ecx, [frac_dig + edi]
    mov edx, esi
    sub edx, edi
    mov eax, 4
    mov ebx, 1
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, rp_char
    mov edx, 1
    int 0x80

.finish_line:
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
