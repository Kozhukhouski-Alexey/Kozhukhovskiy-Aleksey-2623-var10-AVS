section .data
    title       db "Lab 2 Exercise 5: Periodic decimal fractions to target base", 10
    title_len   equ $ - title

    pre_val     dd 0,  7,  13, 0
    pre_len     dd 0,  1,  2,  0
    per_val     dd 7,  6,  18, 8
    per_len     dd 1,  1,  2,  1
    tgt_base    dd 16, 12, 8,  3
    cnt         equ 4

    lbl_a db "a) 0.(7) (10) -> base 16:   "
    lbl_b db "b) 0.7(6) (10) -> base 12:  "
    lbl_c db "c) 0.13(18) (10) -> base 8: "
    lbl_d db "d) 0.(8) (10) -> base 3:    "
    lbl_len equ 28
    lbl_ptrs dd lbl_a, lbl_b, lbl_c, lbl_d

    msg_zdot    db "0."
    msg_eq      db " = "
    slash_char  db '/'
    digits      db "0123456789ABCDEF"
    lp_char     db '('
    rp_char     db ')'
    newline     db 10

section .bss
    int_buf     resb 20
    frac_dig    resb 256
    seen_rem    resd 256
    cur_base    resd 1
    cur_num     resd 1
    cur_den     resd 1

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

    mov eax, 10
    mov ecx, [per_len + esi*4]
    call pow_u32
    dec eax
    mov ebx, eax

    mov eax, [pre_val + esi*4]
    xor edx, edx
    mul ebx
    add eax, [per_val + esi*4]
    mov edi, eax

    mov eax, 10
    mov ecx, [pre_len + esi*4]
    call pow_u32
    xor edx, edx
    mul ebx
    mov ebx, eax

    mov eax, edi
    call gcd_u32
    mov ecx, eax

    mov eax, edi
    xor edx, edx
    div ecx
    mov [cur_num], eax

    mov eax, ebx
    xor edx, edx
    div ecx
    mov [cur_den], eax

    mov eax, [cur_num]
    call print_uint32
    mov ecx, slash_char
    mov edx, 1
    call write_str
    mov eax, [cur_den]
    call print_uint32
    mov ecx, msg_eq
    mov edx, 3
    call write_str

    mov eax, [tgt_base + esi*4]
    mov [cur_base], eax

    mov ecx, msg_zdot
    mov edx, 2
    call write_str

    call print_frac_in_base

    mov ecx, newline
    mov edx, 1
    call write_str

    inc esi
    jmp .item_loop

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

print_frac_in_base:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov eax, [cur_num]
    xor esi, esi
    mov edi, -1
.pf_loop:
    test eax, eax
    jz .pf_print
    cmp esi, 250
    jge .pf_print

    xor ecx, ecx
.pf_chk:
    cmp ecx, esi
    jge .pf_new
    cmp [seen_rem + ecx*4], eax
    jne .pf_next
    mov edi, ecx
    jmp .pf_print
.pf_next:
    inc ecx
    jmp .pf_chk

.pf_new:
    mov [seen_rem + esi*4], eax
    xor edx, edx
    mul dword [cur_base]
    div dword [cur_den]
    mov cl, [digits + eax]
    mov [frac_dig + esi], cl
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

gcd_u32:
    push ebx
    push edx
.g_loop:
    test ebx, ebx
    jz .g_done
    xor edx, edx
    div ebx
    mov eax, ebx
    mov ebx, edx
    jmp .g_loop
.g_done:
    pop edx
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
