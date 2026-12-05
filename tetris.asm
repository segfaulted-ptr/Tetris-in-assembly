INCLUDE Irvine32.inc

.data
; tetris blocks (T S Z J L O I)
tg_blocks BYTE "****", "*##*", "*##*", "****", 0    ; " ██ ", 0
tg_block_size BYTE 4
tg_block_x BYTE 0
tg_block_y BYTE 0

; tetris arena (10 x 20)
tg_arena_width BYTE 10
tg_arena_height BYTE 20
tg_arena BYTE   "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "|          |", 0ah, 
                "+==========+", 0ah, 0ah, 0ah, 0

; gravity timer
tg_gravity WORD 400
tg_time_start DWORD ?
tg_time_now DWORD ?
tg_time_elapsed DWORD ?

; global general purpose var
is_game_over BYTE 0

; game variables
score WORD 0
lines_cleared WORD 0

; general ui stuff
clr_scr_code BYTE 01bh, "[H", 01bh, "[J", 0



.code
main PROC
    ; call clr_scr
    ; call spawn_block
    ; call update_arena
    ; call print_arena
    call move_down
    call writeint
    exit
    
main ENDP

spawn_block PROC
    mov tg_block_x, 0
    xor eax , eax
    mov al, tg_arena_width
    mov bl, 2
    div bl
    mov tg_block_y, al
    xor eax, eax
    xor ebx, ebx
    ret
spawn_block ENDP


update_arena PROC
    xor eax, eax            ; eax holds the arena index
    xor ebx, ebx            ; bl holds the tg_blocks value
    xor ecx, ecx
    mov cl, tg_block_size   ; checking the rows
    mov ch, tg_block_size   ; checking the columns
    mov al, tg_block_x
    add al, tg_block_y
    lea edi, tg_arena       ; destination arena to update
    add edi, eax
    xor eax, eax
    xor esi, esi            ; tg_blocks index
    row_span:
        cmp ch, 0
        je return
        ; place the block in the arena
        mov bl, tg_blocks[esi]  ; tg_blocks value
        mov BYTE PTR [edi+eax], bl
        cmp cl, 1
        je col_span
        inc eax
        inc esi
        dec cl
        jmp row_span

    col_span:
        mov cl, tg_block_size
        add eax, 10
        inc esi
        dec ch
        jmp row_span
        
    return:
        ret

update_arena ENDP


move_down PROC
    xor eax, eax
    mov al, tg_block_x
    push eax
    xor eax, eax
    mov al, tg_block_y
    push eax
    ; calculating the tg_block offset in arena
    xor ebx, ebx
    mov ebx, 2
    mul ebx
    mov ebx, eax
    xor eax, eax
    mov al, tg_block_y
    xor ecx, ecx
    mov cl, tg_arena_width
    mul ecx
    add eax, ebx
    mov cl, tg_block_x
    add eax, ecx
    inc eax

    ; scanning the arena
    lea edi, tg_arena
    add edi, eax
    xor eax, eax            ; eax holds the arena index
    xor ebx, ebx            ; bl holds the tg_blocks value
    xor ecx, ecx            ; cl,ch used for counters
    mov cl, tg_block_size   ; checking the rows
    mov ch, tg_block_size   ; checking the columns
    xor eax, eax
    xor esi, esi            ; tg_blocks index
    row_span:
        call writeint
        cmp ch, 0
        je ret_true
        mov bl, tg_blocks[esi]  ; get tg_blocks value
        cmp BYTE PTR [edi+eax], bl
        jmp check_blocks
        not_equal:
        cmp cl, 1
        je col_span
        inc eax
        inc esi
        dec cl
        jmp row_span
    col_span:
        mov cl, tg_block_size
        add eax, 10
        inc esi
        dec ch
        jmp row_span

    check_blocks:
        cmp bl, '#'
        je ret_false
        jmp not_equal

    ret_false:
        pop eax
        mov tg_block_y, al
        pop eax
        mov tg_block_y, al
        xor eax, eax
        ret

    ret_true:
        pop eax
        mov tg_block_y, al
        pop eax
        mov tg_block_y, al
        xor eax, eax
        inc eax
        ret

move_down ENDP


print_arena PROC
    call clr_scr
    mov edx, offset tg_arena
    call writestring
    ret
print_arena ENDP


clr_scr PROC
    mov edx, offset clr_scr_code
    call writestring
    ret
clr_scr ENDP


END main