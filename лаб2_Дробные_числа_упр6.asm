section .data
    title       db "Lab 2 Exercise 6: Convert octal/hex numbers to binary", 10
    title_len   equ $ - title

    s_a db "1725.326", 0
    s_b db "341.34", 0
    s_c db "7BF.52A", 0
    s_d db "3D2.C", 0

    lbl_a db "a) 1725.326 (8) = "
    lbl_b db "b) 341.34 (8)   = "
    lbl_c db "c) 7BF.52A (16) = "
    lbl_d db "d) 3D2.C (16)   = "
    lbl_len equ 18

    str_ptrs dd s_a, s_b, s_c, s_d
    lbl_ptrs dd lbl_a, lbl_b, lbl_c, lbl_d
    bits_per dd 3, 3, 4, 4
    cnt      equ 4

    dot_char db '.'
    newline  db 10

section .bss
    int_bin  resb 128
    frac_bin resb 128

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
    mov ebx, [bits_per + esi*4]
    call convert_to_bin

    mov ecx, newline
    mov edx, 1
    call write_str

    inc esi
    jmp .item_loop

.done:
    mov eax, 1
    xor ebx, ebx
    int 0x80

convert_to_bin:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov esi, edi
    mov edi, int_bin
.int_loop:
    movzx eax, byte [esi]
    test eax, eax
    jz .int_done
    cmp eax, '.'
    je .int_done
    call emit_group
    inc esi
    jmp .int_loop

.int_done:
    mov byte [edi], 0
    push esi
    mov esi, int_bin
.skip_lead:
    cmp byte [esi], '0'
    jne .print_int
    cmp byte [esi + 1], 0
    je .print_int
    inc esi
    jmp .skip_lead
.print_int:
    mov ecx, esi
    mov edx, edi
    sub edx, esi
    call write_str
    pop esi

    cmp byte [esi], '.'
    jne .cb_exit
    inc esi

    mov edi, frac_bin
.frac_loop:
    movzx eax, byte [esi]
    test eax, eax
    jz .frac_done
    call emit_group
    inc esi
    jmp .frac_loop

.frac_done:
    mov edx, edi
    sub edx, frac_bin
.trim_trail:
    test edx, edx
    jz .cb_exit
    cmp byte [frac_bin + edx - 1], '0'
    jne .print_frac
    dec edx
    jmp .trim_trail

.print_frac:
    push edx
    mov ecx, dot_char
    mov edx, 1
    call write_str
    pop edx
    mov ecx, frac_bin
    call write_str

.cb_exit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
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

write_str:
    push eax
    push ebx
    mov eax, 4
    mov ebx, 1
    int 0x80
    pop ebx
    pop eax
    ret
