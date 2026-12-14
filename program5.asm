section .data
    num             dd 0x14523678

    ones_m1         dd 0
    zeros_m1        dd 0
    ones_m2         dd 0
    zeros_m2        dd 0
    pair_ones       dd 0
    pair_zeros      dd 0
    num_reversed    dd 0

    msg_orig        db "Исходное число: 0x14523678", 10
    len_orig        equ $ - msg_orig
    msg_m1          db "Способ 1 (SHR) -> Единиц: "
    m1_ones_pos     equ $ - msg_m1
                    db "00, Нулей: "
    m1_zeros_pos    equ $ - msg_m1
                    db "00", 10
    len_m1          equ $ - msg_m1
    msg_m2          db "Способ 2 (BT)  -> Единиц: "
    m2_ones_pos     equ $ - msg_m2
                    db "00, Нулей: "
    m2_zeros_pos    equ $ - msg_m2
                    db "00", 10
    len_m2          equ $ - msg_m2

    msg_pairs       db "Парные биты -> Единиц (11): "
    pairs_ones_pos  equ $ - msg_pairs
                    db "00, Нулей (00): "
    pairs_zeros_pos equ $ - msg_pairs
                    db "00", 10
    len_pairs       equ $ - msg_pairs
    msg_rev         db "Реверс младшего байта: 0x145236"
    rev_pos         equ $ - msg_rev
                    db "00", 10
    len_rev         equ $ - msg_rev
    hex_chars       db "0123456789ABCDEF"

section .text
    global _start

_start:
    mov eax, [num]          ; Способ 1: сдвиг вправо, проверка выдвинутого бита через CF
    mov ecx, 32
    xor ebx, ebx                ; EBX = количество единиц
    xor edx, edx                ; EDX = количество нулей

count_m1_loop:
    shr eax, 1
    jc is_one_m1
    inc edx
    jmp next_m1
is_one_m1:
    inc ebx
next_m1:
    loop count_m1_loop

    mov [ones_m1], ebx
    mov [zeros_m1], edx

    mov eax, [num]           ; Способ 2: команда BT помещает проверяемый бит во флаг CF
    xor ecx, ecx
    xor ebx, ebx
    xor edx, edx

count_m2_loop:
    bt eax, ecx
    jc is_one_m2
    inc edx
    jmp next_m2
is_one_m2:
    inc ebx
next_m2:
    inc ecx
    cmp ecx, 32
    jl count_m2_loop

    mov [ones_m2], ebx
    mov [zeros_m2], edx

    mov eax, [num]
    mov ecx, 31
    xor ebx, ebx                ; EBX = количество пар 11
    xor edx, edx                ; EDX = количество пар 00

pairs_loop:
    mov esi, eax
    and esi, 3
    cmp esi, 3
    je found_pair_ones
    cmp esi, 0
    je found_pair_zeros
    jmp next_pair
found_pair_ones:
    inc ebx
    jmp next_pair
found_pair_zeros:
    inc edx
next_pair:
    shr eax, 1
    loop pairs_loop

    mov [pair_ones], ebx
    mov [pair_zeros], edx

    mov eax, [num]              ; Реверс битов 0..7 младшего байта
    mov bl, al
    xor bh, bh
    mov ecx, 8
reverse_byte_loop:
    shr bl, 1
    rcl bh, 1
    loop reverse_byte_loop

    ; Сохраняем старшие 24 бита и заменяем младший байт
    mov al, bh
    mov [num_reversed], eax

    mov eax, [ones_m1]                    ; Подстановка результатов в текстовые строки
    lea edi, [msg_m1 + m1_ones_pos]
    call byte_to_hex
    mov eax, [zeros_m1]
    lea edi, [msg_m1 + m1_zeros_pos]
    call byte_to_hex

    mov eax, [ones_m2]
    lea edi, [msg_m2 + m2_ones_pos]
    call byte_to_hex
    mov eax, [zeros_m2]
    lea edi, [msg_m2 + m2_zeros_pos]
    call byte_to_hex

    mov eax, [pair_ones]
    lea edi, [msg_pairs + pairs_ones_pos]
    call byte_to_hex
    mov eax, [pair_zeros]
    lea edi, [msg_pairs + pairs_zeros_pos]
    call byte_to_hex

    mov eax, [num_reversed]
    lea edi, [msg_rev + rev_pos]
    call byte_to_hex

    mov ecx, msg_orig          ; Вывод строк
    mov edx, len_orig
    call print_str

    mov ecx, msg_m1
    mov edx, len_m1
    call print_str

    mov ecx, msg_m2
    mov edx, len_m2
    call print_str

    mov ecx, msg_pairs
    mov edx, len_pairs
    call print_str

    mov ecx, msg_rev
    mov edx, len_rev
    call print_str

    mov eax, 1
    xor ebx, ebx
    int 0x80

byte_to_hex:
    mov edx, eax
    shr edx, 4
    and edx, 0x0F
    mov bl, [hex_chars + edx]
    mov [edi], bl

    and eax, 0x0F
    mov bl, [hex_chars + eax]
    mov [edi + 1], bl
    ret

; Вход: ECX = адрес строки, EDX = длина строки
print_str:
    mov eax, 4
    mov ebx, 1     ; stdout
    int 0x80
    ret
