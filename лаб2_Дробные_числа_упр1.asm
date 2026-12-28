section .data
    title       db "Lab 2 Exercise 1: Convert to decimal and verify integer part by Horner", 10
    title_len   equ $ - title

    int_a db "110111", 0
    int_b db "10110111", 0
    int_c db "563", 0
    int_d db "721", 0
    int_e db "1C4", 0
    int_f db "9A2F", 0
    int_g db "0", 0
    int_h db "0", 0
    int_i db "0", 0
    int_j db "0", 0
    int_k db "4", 0

    pre_a db "", 0
    pre_b db "1011", 0
    pre_c db "44", 0
    pre_d db "35", 0
    pre_e db "A", 0
    pre_f db "B5", 0
    pre_g db "13", 0
    pre_h db "0", 0
    pre_i db "", 0
    pre_j db "", 0
    pre_k db "2", 0

    per_a db "", 0
    per_b db "", 0
    per_c db "", 0
    per_d db "", 0
    per_e db "", 0
    per_f db "", 0
    per_g db "", 0
    per_h db "0011", 0
    per_i db "001", 0
    per_j db "C", 0
    per_k db "6", 0

    lbl_a db "a) 110111 (2)       = "
    lbl_b db "b) 10110111.1011(2) = "
    lbl_c db "c) 563.44 (8)       = "
    lbl_d db "d) 721.35 (8)       = "
    lbl_e db "e) 1C4.A (16)       = "
    lbl_f db "f) 9A2F.B5 (16)     = "
    lbl_g db "g) 0.13 (15)        = "
    lbl_h db "h) 0.0(0011) (2)    = "
    lbl_i db "i) 0.(001) (2)      = "
    lbl_j db "j) 0.(C) (16)       = "
    lbl_k db "k) 4.2(6) (8)       = "
    lbl_len equ 22

    int_ptrs  dd int_a, int_b, int_c, int_d, int_e, int_f, int_g, int_h, int_i, int_j, int_k
    pre_ptrs  dd pre_a, pre_b, pre_c, pre_d, pre_e, pre_f, pre_g, pre_h, pre_i, pre_j, pre_k
    per_ptrs  dd per_a, per_b, per_c, per_d, per_e, per_f, per_g, per_h, per_i, per_j, per_k
    lbl_ptrs  dd lbl_a, lbl_b, lbl_c, lbl_d, lbl_e, lbl_f, lbl_g, lbl_h, lbl_i, lbl_j, lbl_k
    bases     dd 2, 2, 8, 8, 16, 16, 15, 2, 2, 16, 8
    cnt       equ 11

    msg_horner_ok   db "  [Horner OK]", 10
    msg_horner_ok_l equ $ - msg_horner_ok
    msg_horner_bad  db "  [Horner FAIL]", 10
    msg_horner_bad_l equ $ - msg_horner_bad

    dot_char db '.'
    lp_char  db '('
    rp_char  db ')'

section .bss
    int_buf   resb 20
    frac_dig  resb 300
    seen_rem  resd 300
    cur_base  resd 1
    cur_num   resd 1
    cur_den   resd 1
    hor_val   resd 1
    exp_val   resd 1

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
    mov edx, lbl_len
    call write_str

    mov ebx, [bases + esi*4]
    mov [cur_base], ebx

    mov edi, [int_ptrs + esi*4]
    call parse_horner
    mov [hor_val], eax

    mov edi, [int_ptrs + esi*4]
    call parse_expanded
    mov [exp_val], eax

    mov eax, [hor_val]
    call print_uint32

    mov edi, [pre_ptrs + esi*4]
    call parse_horner
    push eax
    mov edi, [pre_ptrs + esi*4]
    call str_len
    push eax

    mov edi, [per_ptrs + esi*4]
    call parse_horner
    push eax
    mov edi, [per_ptrs + esi*4]
    call str_len
    mov ecx, eax
    pop eax
    pop edx
    pop edi

    test ecx, ecx
    jz .no_period

    push eax
    push edx
    push edi
    mov eax, [cur_base]
    call pow_u32
    dec eax
    mov ebx, eax
    pop edi
    pop edx
    pop eax

    push edx
    push eax
    mov eax, edi
    xor edx, edx
    mul ebx
    pop ecx
    add eax, ecx
    mov [cur_num], eax
    pop ecx

    mov eax, [cur_base]
    call pow_u32
    xor edx, edx
    mul ebx
    mov [cur_den], eax
    call print_fraction_dec
    jmp .check_horner

.no_period:
    test edx, edx
    jz .check_horner
    mov [cur_num], edi
    mov ecx, edx
    mov eax, [cur_base]
    call pow_u32
    mov [cur_den], eax
    call print_fraction_dec

.check_horner:
    mov eax, [hor_val]
    cmp eax, [exp_val]
    jne .h_bad
    mov ecx, msg_horner_ok
    mov edx, msg_horner_ok_l
    call write_str
    jmp .next_item
.h_bad:
    mov ecx, msg_horner_bad
    mov edx, msg_horner_bad_l
    call write_str

.next_item:
    inc esi
    jmp .item_loop

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

parse_horner:
    push ebx
    push ecx
    push edx
    push edi
    xor eax, eax
    mov ebx, [cur_base]
.ph_loop:
    movzx ecx, byte [edi]
    test ecx, ecx
    jz .ph_done
    call char_to_val
    xor edx, edx
    mul ebx
    add eax, ecx
    inc edi
    jmp .ph_loop
.ph_done:
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret

parse_expanded:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    call str_len
    mov esi, eax
    xor ebx, ebx
.pe_loop:
    movzx ecx, byte [edi]
    test ecx, ecx
    jz .pe_done
    dec esi
    call char_to_val
    push ecx
    mov eax, [cur_base]
    mov ecx, esi
    call pow_u32
    pop ecx
    xor edx, edx
    mul ecx
    add ebx, eax
    inc edi
    jmp .pe_loop
.pe_done:
    mov eax, ebx
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

pow_u32:
    push ebx
    push ecx
    push edx
    mov ebx, eax
    mov eax, 1
.pw_loop:
    test ecx, ecx
    jz .pw_done
    xor edx, edx
    mul ebx
    dec ecx
    jmp .pw_loop
.pw_done:
    pop edx
    pop ecx
    pop ebx
    ret

str_len:
    push edi
    xor eax, eax
.sl_loop:
    cmp byte [edi], 0
    je .sl_done
    inc eax
    inc edi
    jmp .sl_loop
.sl_done:
    pop edi
    ret

char_to_val:
    cmp ecx, '9'
    jbe .ctv_d
    sub ecx, 'A'
    add ecx, 10
    ret
.ctv_d:
    sub ecx, '0'
    ret

print_fraction_dec:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov eax, [cur_num]
    test eax, eax
    jz .pf_done

    mov ecx, dot_char
    mov edx, 1
    call write_str

    mov eax, [cur_num]
    xor esi, esi
    mov edi, -1

.pf_loop:
    test eax, eax
    jz .pf_print
    cmp esi, 64
    jge .pf_print

    xor ecx, ecx
.pf_chk:
    cmp ecx, esi
    jge .pf_new
    cmp [seen_rem + ecx*4], eax
    jne .pf_next_chk
    mov edi, ecx
    jmp .pf_print
.pf_next_chk:
    inc ecx
    jmp .pf_chk

.pf_new:
    mov [seen_rem + esi*4], eax
    mov ecx, 10
    xor edx, edx
    mul ecx
    div dword [cur_den]
    add al, '0'
    mov [frac_dig + esi], al
    inc esi
    mov eax, edx
    jmp .pf_loop

.pf_print:
    cmp edi, -1
    jne .pf_per
    mov ecx, frac_dig
    mov edx, esi
    call write_str
    jmp .pf_done

.pf_per:
    test edi, edi
    jz .pf_open
    mov ecx, frac_dig
    mov edx, edi
    call write_str
.pf_open:
    mov ecx, lp_char
    mov edx, 1
    call write_str
    lea ecx, [frac_dig + edi]
    mov edx, esi
    sub edx, edi
    call write_str
    mov ecx, rp_char
    mov edx, 1
    call write_str

.pf_done:
    pop edi
    pop esi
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
    mov edi, int_buf + 19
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
    mov edx, int_buf + 19
    sub edx, edi
    call write_str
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
