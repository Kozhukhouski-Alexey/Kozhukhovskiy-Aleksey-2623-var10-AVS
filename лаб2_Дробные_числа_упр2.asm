section .data
    title       db "Lab 2 Exercise 2: Decimal to base 2, 8, 16 with Horner check", 10
    title_len   equ $ - title

    nums        dd 463, 1209, 362, 3925, 11355
    cnt         equ 5

    lbl_a db "a) 463", 10
    lbl_b db "b) 1209", 10
    lbl_c db "c) 362", 10
    lbl_d db "d) 3925", 10
    lbl_e db "e) 11355", 10
    lbl_ptrs dd lbl_a, lbl_b, lbl_c, lbl_d, lbl_e
    lbl_lens dd 7, 8, 7, 8, 9

    msg_b2   db "   base 2:  "
    msg_b8   db "   base 8:  "
    msg_b16  db "   base 16: "
    msg_blen equ 12

    msg_chk    db "  (Horner check: "
    msg_chk_l  equ $ - msg_chk
    msg_ok     db " OK)", 10
    msg_ok_l   equ $ - msg_ok
    msg_fail   db " FAIL)", 10
    msg_fail_l equ $ - msg_fail

    digits db "0123456789ABCDEF"

section .bss
    conv_buf resb 40
    dec_buf  resb 20
    cur_orig resd 1

section .text
    global _start

_start:
    mov ecx, title
    mov edx, title_len
    call write_str

    xor esi, esi
.loop_n:
    cmp esi, cnt
    jge .done

    mov ecx, [lbl_ptrs + esi*4]
    mov edx, [lbl_lens + esi*4]
    call write_str

    mov eax, [nums + esi*4]
    mov [cur_orig], eax

    mov ecx, msg_b2
    mov edx, msg_blen
    call write_str
    mov eax, [cur_orig]
    mov ebx, 2
    call convert_and_verify

    mov ecx, msg_b8
    mov edx, msg_blen
    call write_str
    mov eax, [cur_orig]
    mov ebx, 8
    call convert_and_verify

    mov ecx, msg_b16
    mov edx, msg_blen
    call write_str
    mov eax, [cur_orig]
    mov ebx, 16
    call convert_and_verify

    inc esi
    jmp .loop_n

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

convert_and_verify:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov edi, conv_buf + 39
    mov byte [edi], 0
.cv_loop:
    xor edx, edx
    div ebx
    mov cl, [digits + edx]
    dec edi
    mov [edi], cl
    test eax, eax
    jnz .cv_loop

    mov ecx, edi
    mov edx, conv_buf + 39
    sub edx, edi
    call write_str

    mov esi, edi
    xor eax, eax
.hor_loop:
    movzx ecx, byte [esi]
    test ecx, ecx
    jz .hor_done
    cmp ecx, '9'
    jbe .h_dig
    sub ecx, 'A'
    add ecx, 10
    jmp .h_step
.h_dig:
    sub ecx, '0'
.h_step:
    xor edx, edx
    mul ebx
    add eax, ecx
    inc esi
    jmp .hor_loop
.hor_done:
    push eax
    mov ecx, msg_chk
    mov edx, msg_chk_l
    call write_str
    pop eax
    call print_uint32

    cmp eax, [cur_orig]
    jne .h_bad
    mov ecx, msg_ok
    mov edx, msg_ok_l
    call write_str
    jmp .cv_exit
.h_bad:
    mov ecx, msg_fail
    mov edx, msg_fail_l
    call write_str

.cv_exit:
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
    mov edi, dec_buf + 19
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
    mov edx, dec_buf + 19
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
