INCLUDE Irvine32.inc

.data
; tetris blocks (T S Z J L O I)
tg_blocks BYTE "    ", " ## ", " ## ", "    ", 0    ; " ██ ", 0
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

tg_arena_left_wall BYTE 0
tg_arena_right_wall BYTE 11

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
    ; call take_input
    ; call move_down
    ; call print_arena
    call can_move_down
    ; call update_arena
    call writeint
    exit
    
main ENDP


; Spawns a block into the arena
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


; updates the arena by moving the block into it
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


; checks if there is no collision in moving down a block
; returns result in 'eax'
; 0 means there is a collision
; 1 means no collision
; USES FOLLOWING REGISTERS:
; eax: holds the arena index where the block would me if moved down
; ebx: bl; holds the tg_block's each block value to check with arena
; ecx: cl; holds the tg_block's rows to iterate. ch; holds the tg_column's column to iterate
; edi: holds the address of the arena
; esi: holds the index of tg_block
can_move_down PROC
    ; push current original values to stack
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
    inc tg_block_y
    mov al, tg_block_y
    xor ecx, ecx
    mov cl, tg_arena_width
    mul ecx
    add eax, ebx
    mov cl, tg_block_x
    add eax, ecx
    ; inc eax
    call writeint

    ; scanning the arena
    lea edi, tg_arena
    ; add edi, eax            ; eax holds the arena index
    ; xor eax, eax            
    xor ebx, ebx            ; bl holds the tg_blocks value
    xor ecx, ecx            ; cl,ch used for counters
    mov cl, tg_block_size   ; checking the rows
    mov ch, tg_block_size   ; checking the columns
    ; xor eax, eax
    xor esi, esi            ; tg_blocks index
    row_span:
        ; call writeint
        ; checks if the block index is in range
        cmp al, tg_arena_left_wall
        jl ret_false
        cmp al, tg_arena_right_wall
        jg ret_false

        cmp ch, 0
        je ret_true
        mov bl, tg_blocks[esi]  ; get tg_blocks value
        push eax
        ; print the character just checked
        xor eax, eax
        mov al, '\'
        call writechar
        mov al, bl
        call writechar
        mov al, '\'
        call writechar
        xor eax, eax

        pop eax
        cmp BYTE PTR [edi+eax], bl
        je check_collision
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
        add tg_arena_left_wall, 13
        add tg_arena_right_wall, 13
        call crlf
        jmp row_span

    check_collision:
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
can_move_down ENDP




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