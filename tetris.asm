INCLUDE Irvine32.inc

.data
; tetris blocks (T S Z J L O I)
tg_blocks BYTE "....", ".##.", ".##.", "....", 0    ; " ██ ", 0
; tg_blocks BYTE "    ", " ## ", " ## ", "    ", 0    ; " ██ ", 0
tg_block_size BYTE 4
tg_block_x BYTE 0
tg_block_y BYTE 0

; tetris arena (10 x 20)
tg_arena_width BYTE 10
tg_arena_height BYTE 15
tg_arena_extended_height DWORD 16
tg_arena_extended_width DWORD 13
tg_arena BYTE   "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ",
                "          ", 0
tg_arena_left_wall BYTE 0
tg_arena_right_wall BYTE 9
tg_arena_wall BYTE 0bah  ; hex value of '║' character in unsigned ascii
tg_arena_base BYTE 0c8h, 0cdh, 0cdh, 0cdh, 0cdh, 0cdh, 0cdh, 0cdh, 0cdh, 0cdh, 0cdh, 0bch, 0  ; hex array for "╚══════════╝" character array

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
newline BYTE 0ah
no_collision_msg BYTE 0ah, "no collision with base", 0ah, 0
place_block_msg BYTE "printed one row", 0ah, 0

; allocation stuff
allocation_msg BYTE "Heap Allocation Failed", 0


; all the defined functions
; spawn_block
; update arena
; print arena;
; can_move_down
; clr_scrn


.code
main PROC
    call spawn_block
    ; call take_input
    ; call move_down
    ; call update_arena
    ; lop:
    call print_arena
    inc tg_block_y
    inc tg_block_x
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call update_arena
    call spawn_block
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call print_arena
    inc tg_block_y
    mov eax, 1000
    push eax
    call sleep
    call update_arena
    ; call can_move_down
    call crlf
    call writedec
    ;     cmp eax, 1
    ;     je move_down
    ;     call update_arena
    ;     jmp spawn_new_block
    ; move_down:
    ;     inc tg_block_y
    ;     mov eax, 1000
    ;     push eax
    ;     call sleep
    ;     jmp lop
    ; spawn_new_block:
    ;     call spawn_block
    ;     jmp lop
    exit
    
main ENDP


; Spawns a block into the arena
spawn_block PROC
    mov tg_block_y, 0
    xor eax , eax
    mov al, tg_arena_width
    mov bl, 2
    div bl
    mov tg_block_x, al
    sub tg_block_x, 2
    xor eax, eax
    xor ebx, ebx
    ret
spawn_block ENDP


; updates the arena by moving the block into it
update_arena PROC
    xor eax, eax            ; eax holds the arena index where the block needs to be
    xor ebx, ebx            ; bl holds the tg_blocks value
    xor ecx, ecx
    mov cl, tg_block_size   ; checking the rows
    mov ch, tg_block_size   ; checking the columns
    mov al, tg_block_y
    mov bl, tg_arena_width
    mul ebx
    add al, tg_block_x
    lea edi, tg_arena       ; destination arena to update
    add edi, eax
    xor ebx, ebx
    xor eax, eax            ; tg_arena index
    xor esi, esi            ; tg_blocks index
    row_span:
        cmp ch, 0
        je return
        ; place the block in the arena
        mov bl, tg_blocks[esi]  ; tg_blocks value
        cmp bl, '#'
        je place_block
        continue:
            cmp cl, 1
            je col_span
            inc eax
            inc esi
            dec cl
            jmp row_span

    col_span:
        mov cl, tg_block_size
        add eax, 7
        inc esi
        dec ch
        jmp row_span
        
    place_block:
        mov BYTE PTR [edi+eax], bl
        jmp continue

    return:
        ret

update_arena ENDP


; checks if there is no collision in moving down a block
; returns result in 'eax'
; 0 means there is a collision
; 1 means no collision
; USES FOLLOWING REGISTERS:
; eax: holds the arena index where the block would be when moved down
; ebx: bl; holds the tg_block's each block value to check with arena
; ecx: cl; holds the tg_block's rows to iterate. ch; holds the tg_column's column to iterate
; edi: holds the address of the arena
; esi: holds the index of tg_block
can_move_down PROC
    LOCAL tg_block_new_x:BYTE
    LOCAL tg_block_new_y:BYTE
    LOCAL tg_base_offset:BYTE   ; index value of the last character in tg_arena string, used to check if the block is at the base or not
    ; initializing the x, y values and the base offset variable
    mov al, tg_arena_height
    mov tg_base_offset, al
    mov bl, tg_arena_width
    mul bl
    mov tg_base_offset, al
    mov al, tg_block_x
    mov tg_block_new_x, al
    mov al, tg_block_y
    mov tg_block_new_y, al
    inc tg_block_new_y
    ; calculating the tg_block offset in arena
    xor eax, eax
    xor ebx, ebx
    mov al, tg_block_new_y
    mov bl, tg_arena_width
    mul ebx
    add al, tg_block_new_x
    call crlf
    call writedec
    call crlf
    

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
        ; call writedec
        ; checks if the block index is in range of the 
        ; cmp al, tg_arena_left_wall
        ; jl ret_false
        ; cmp al, tg_arena_right_wall
        ; jg ret_false

        cmp ch, 0
        je ret_true     ; if the loop ends with no collision

        mov bl, tg_blocks[esi]  ; get tg_blocks value

        ; printing the character just got
        push eax
        xor eax, eax
        mov al, bl
        call writechar
        xor eax, eax
        pop eax

        cmp bl, '#'
        je check_collision_with_base
        no_collision_with_base:
            cmp BYTE PTR [edi+eax], bl
            je check_collision_with_block
        no_collision_with_block:
            cmp cl, 1
            je col_span
            inc eax
            inc esi
            dec cl
            jmp row_span
    col_span:
        mov cl, tg_block_size
        add eax, 7      ; go to the next row
        inc esi         ; next tg_block character
        dec ch
        ; add tg_arena_left_wall, 13
        ; add tg_arena_right_wall, 13
        call crlf
        jmp row_span

    check_collision_with_base:
        mov bh, tg_base_offset
        call crlf
        call writedec
        call crlf
        push eax
        mov al, bh
        call crlf
        call writedec
        call crlf
        pop eax
        cmp al, bh
        jl no_collision_with_base
        ; lea edx, no_collision_msg
        ; call writestring
        jmp ret_false

    check_collision_with_block:
        ; push eax
        ; mov al, '|'
        ; call writechar
        ; mov al, [edi+eax]
        ; call writechar        
        ; mov al, '|'
        ; call writechar
        ; call crlf
        ; pop eax
        cmp bl, '#'
        je ret_false
        jmp no_collision_with_block

    ret_false:
        ; mov ebx, eax
        ; inc ebx
        ; mov al, '|'
        ; call writechar
        ; mov al, [edi+ebx]
        ; call writechar
        ; mov al, '|'
        ; call writechar
        xor eax, eax
        ret

    ret_true:
        xor eax, eax
        inc eax
        ret
can_move_down ENDP




; print_arena PROC
;     call clr_scr
;     mov edx, offset tg_arena
;     call writestring
;     ret
; print_arena ENDP

print_arena PROC

    ; allocate space for whole arena, with walls and base
    ; loop over the arena and add each element from original arena to new arena
    ; add the block if there is any
    ; add the base
    ; print the whole arena

    ; alloc byte mem, size: 13 * 16 = 208
    ; loop1: 
    ;       add |; the wall
    ;       loop2: 
    ;               add the 10 elements from original arena
    ;               check if the current index is a tg_block index and it is a #
    ;               else add original arena element
    ;       add |; the wall
    ;       add 0ah; newline
    ; print arena
    ; free arena


    ; local variables
    LOCAL heap_process:DWORD
    LOCAL heap_arena:DWORD
    LOCAL arena_size:DWORD
    LOCAL tg_block_in_arena:BYTE
    LOCAL tg_block_idx:BYTE
    mov arena_size, 0
    mov tg_block_idx, 0
    mov al, tg_block_x
    mov tg_block_in_arena, al
    mov al, tg_block_y
    mov bl, tg_arena_width
    mul ebx
    add tg_block_in_arena, al
    
    ; getting a heap process to allocate heap memory
    INVOKE GetProcessHeap

    mov heap_process, eax

    ; getting the extended arena size for the loop
    mov eax, tg_arena_extended_width
    mov ebx, tg_arena_extended_height
    mul ebx
    inc eax
    inc eax
    mov arena_size, eax
    sub arena_size, 16
    ; call writedec
    ; call crlf


    INVOKE HeapAlloc, heap_process, 8, eax

    test eax, eax
    jz allocation_error

    mov heap_arena, eax


    xor esi, esi
    xor edi, edi
    mov esi, offset tg_arena    ; curr_arena
    mov edi, heap_arena         ; heap_arena
    xor eax, eax                ; index for heap_arena
    xor ebx, ebx                ; index for curr_arena
    heap_ar_loop:
        mov ecx, 10
        mov dl, tg_arena_wall
        mov BYTE PTR [edi+eax], dl
        inc eax
        curr_ar_loop:
            cmp bl, tg_block_in_arena
            je place_block_in_arena
            not_solid_block:
                mov dl, BYTE PTR [esi+ebx]
                mov BYTE PTR [edi+eax], dl
                inc eax
            continue:
                inc ebx
                dec ecx
                cmp ecx, 0
                jne curr_ar_loop
        mov dl, tg_arena_wall
        mov BYTE PTR [edi+eax], dl
        inc eax
        mov dl, newline
        mov BYTE PTR [edi+eax], dl
        inc eax
        cmp eax, arena_size
        jl heap_ar_loop
    jmp print_arena_base

    
    place_block_in_arena:
        cmp tg_block_idx, 16
        jge not_solid_block
        push ebx
        push ecx
        ; calculating how many columns in a row of tg_block to print
        push eax
        xor eax, eax
        xor ebx, ebx
        xor edx, edx
        mov al, tg_block_idx
        mov ebx, 4
        div ebx
        mov ecx, 4
        sub ecx, edx
        pop eax
        loop_place:
            mov bl, tg_block_idx
            mov dl, tg_blocks[ebx]
            cmp dl, '#'
            je place
            inc tg_block_idx
            inc tg_block_in_arena
            dec ecx
            cmp ecx, 0
            je offset_next_row
            pop ecx
            pop ebx
            jmp not_solid_block
            offset_next_row:
                add tg_block_in_arena, 6
                pop ecx
                pop ebx
                jmp not_solid_block
            place:
                mov BYTE PTR [edi+eax], dl
                inc eax
                pop ebx     ; get the original ecx value
                pop edx     ; get the original ebx value
                dec ebx     ; decrement the original counter
                inc edx     ; increment the original ebx value
                push edx
                push ebx
                xor ebx, ebx
                xor edx, edx
                inc tg_block_idx
                inc tg_block_in_arena
                dec ecx
                cmp ecx, 0
                jne loop_place
        add tg_block_in_arena, 6    ; offset to where the next row of tg_blocks start in arena
        pop ecx
        pop ebx
        jmp continue

        
    print_arena_base:
    ; add the base at the bottom of the arena
    mov ebx, 0
    xor edx, edx
    lea esi, tg_arena_base
    loop_add_base:
        mov dl, BYTE PTR [esi+ebx]
        mov BYTE PTR [edi+eax], dl
        inc eax
        inc ebx
        cmp ebx, 12
        jle loop_add_base
    mov dl, newline
    mov BYTE PTR [edi+eax], dl
    inc eax
    mov dl, newline
    mov BYTE PTR [edi+eax], dl
    inc eax


    call clr_scr
    mov edx, edi
    call writestring
    call crlf

    
    INVOKE HeapFree, heap_process, 8, edi
    ret

    allocation_error:
        lea edx, allocation_msg
        call writestring
        exit
print_arena ENDP

clr_scr PROC
    mov edx, offset clr_scr_code
    call writestring
    ret
clr_scr ENDP


END main