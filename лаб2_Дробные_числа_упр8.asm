section .data
    title       db "Lab 2 Exercise 8: Convert between octal and hex via binary", 10
    title_len   equ $ - title

    s_a db "312.7", 0
    s_b db "51.43", 0
    s_c db "5B.F", 0
    s_d db "D4.19", 0

    lbl_a db "a) 312.7 (8)  -> "
    lbl_b db "b) 51.43 (8)  -> "
    lbl_c db "c) 5B.F (16)  -> "
    lbl_d db "d) D4.19 (16) -> "
    lbl_len equ 17

    str_ptrs dd s_a, s_b, s_c, s_d
    lbl_ptrs dd lbl_a, lbl_b, lbl_c, lbl_d
    src_bits dd 3, 3, 4, 4
    dst_bits dd 4, 4, 3, 3
    cnt      equ 4

    msg_arrow db " (2) -> "
    msg_arr_l equ $ - msg_arrow
    msg_b16   db " (16)", 10
    msg_b16_l equ $ - msg_b16
    msg_b8    db " (8)", 10
    msg_b8_l  equ $ - msg_b8

    digits   db "0123456789ABCDEF"
    dot_char db '.'

section .bss
    bin_full resb 128
    int_bin  resb 64
    frac_bin resb 64
    out_int  resb 64
    out_frac resb 64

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

    mov edi, [str_ptrs + esi*4]
    mov ebx, [src_bits + esi*4]
    call src_to_bin_buf

    mov ecx, bin_full
    mov edx, eax
    call write_str

    mov ecx, msg_arrow
    mov edx, msg_arr_l
    call write_str

    mov edi, bin_full
    mov ebx, [dst_bits + esi*4]
    call bin_to_dst_print

    cmp dword [dst_bits + esi*4], 4
    jne .is_oct
    mov ecx, msg_b16
    mov edx, msg_b16_l
    call write_str
    jmp .next
.is_oct:
    mov ecx, msg_b8
    mov edx, msg_b8_l
    call write_str
.next:
    inc esi
    jmp .item_loop

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

src_to_bin_buf:
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov esi, edi
    mov edi, int_bin
.ib_loop:
    movzx eax, byte [esi]
    test eax, eax
    jz .ib_done
    cmp eax, '.'
    je .ib_done
    call emit_group
    inc esi
    jmp .ib_loop
.ib_done:
    mov byte [edi], 0

    mov edx, int_bin
.skip_l0:
    cmp byte [edx], '0'
    jne .copy_int
    cmp byte [edx + 1], 0
    je .copy_int
    inc edx
    jmp .skip_l0
.copy_int:
    mov ebx, bin_full
.ci_loop:
    mov al, [edx]
    test al, al
    jz .ci_done
    mov [ebx], al
    inc edx
    inc ebx
    jmp .ci_loop
.ci_done:
    cmp byte [esi], '.'
    jne .stb_finish
    inc esi
    mov byte [ebx], '.'
    inc ebx

    mov edi, frac_bin
    push ebx
    mov ebx, [esp + 20]
.fb_loop:
    movzx eax, byte [esi]
    test eax, eax
    jz .fb_done
    call emit_group
    inc esi
    jmp .fb_loop
.fb_done:
    pop ebx
    mov ecx, edi
    sub ecx, frac_bin
.trim_r0:
    test ecx, ecx
    jz .stb_finish
    cmp byte [frac_bin + ecx - 1], '0'
    jne .copy_frac
    dec ecx
    jmp .trim_r0
.copy_frac:
    xor edx, edx
.cf_loop:
    cmp edx, ecx
    jge .stb_finish
    mov al, [frac_bin + edx]
    mov [ebx], al
    inc ebx
    inc edx
    jmp .cf_loop

.stb_finish:
    mov byte [ebx], 0
    mov eax, ebx
    sub eax, bin_full

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

emit_group:
    push eax
    push ebx
    push ecx
    push edx
    cmp eax, '9'
    jbe .eg_d
    sub eax, 'A'
    add eax, 10
    jmp .eg_bits
.eg_d:
    sub eax, '0'
.eg_bits:
    mov ecx, ebx
    dec ecx
.eg_loop:
    mov edx, eax
    shr edx, cl
    and edx, 1
    add dl, '0'
    mov [edi], dl
    inc edi
    test ecx, ecx
    jz .eg_done
    dec ecx
    jmp .eg_loop
.eg_done:
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

bin_to_dst_print:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov esi, edi
    mov edx, esi
.fd_loop:
    mov al, [edx]
    test al, al
    jz .fd_done
    cmp al, '.'
    je .fd_done
    inc edx
    jmp .fd_loop
.fd_done:
    push edx

    mov edi, out_int + 63
.ig_loop:
    cmp edx, esi
    jbe .ig_print
    xor eax, eax
    mov ecx, 1
    push ebx
.ib_bit:
    cmp edx, esi
    jbe .ib_save
    dec edx
    cmp byte [edx], '1'
    jne .ib_n1
    add eax, ecx
.ib_n1:
    shl ecx, 1
    dec ebx
    jnz .ib_bit
.ib_save:
    pop ebx
    mov cl, [digits + eax]
    dec edi
    mov [edi], cl
    jmp .ig_loop

.ig_print:
    mov ecx, edi
    mov edx, out_int + 63
    sub edx, edi
    call write_str

    pop esi
    cmp byte [esi], '.'
    jne .bd_exit
    inc esi

    mov ecx, dot_char
    mov edx, 1
    call write_str

    mov edi, out_frac
.fg_loop:
    cmp byte [esi], 0
    je .fg_print
    xor eax, eax
    push ebx
.fb_bit:
    shl eax, 1
    cmp byte [esi], 0
    je .fb_pad
    cmp byte [esi], '1'
    jne .fb_adv
    or eax, 1
.fb_adv:
    inc esi
.fb_pad:
    dec ebx
    jnz .fb_bit
    pop ebx
    mov cl, [digits + eax]
    mov [edi], cl
    inc edi
    jmp .fg_loop

.fg_print:
    mov ecx, out_frac
    mov edx, edi
    sub edx, out_frac
    call write_str

.bd_exit:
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
