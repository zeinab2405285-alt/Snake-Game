; =========================
; DATA SEGMENT
; =========================
.data

max_len equ 255

snake_len dw 5
snake     dw max_len dup(0)
tail      dw ?

food_x db ?
food_y db ?

; keyboard scan codes
left  equ 4Bh
right equ 4Dh
up    equ 48h
down  equ 50h

cur_dir db right

wait_time dw 0
score     dw 0

game_over_msg db "GAME OVER! Score: $"
score_buffer  db "0000$"

; =========================
; CODE SEGMENT
; =========================
.code

; =========================
; MAIN
; =========================
main proc
    mov ax, @data
    mov ds, ax

    call init_game

main_loop:
    call draw_food
    call draw_head
    call save_tail
    call move_snake
    call check_wall_collision
    call check_food_collision
    call erase_tail
    call draw_body
    call handle_input
    call delay_frame
    jmp main_loop
main endp

; =========================
; INITIALIZATION
; =========================
init_game proc
    ; video mode 80x25
    mov ax, 0003h
    int 10h

    ; hide cursor
    mov ah, 01h
    mov ch, 2Bh
    mov cl, 0Bh
    int 10h

    ; initial snake (center)
    mov snake[0], 0C28h
    mov snake[2], 0C27h
    mov snake[4], 0C26h
    mov snake[6], 0C25h
    mov snake[8], 0C24h

    call generate_food
    ret
init_game endp

; =========================
; DRAW FOOD
; =========================
draw_food proc
    mov dl, food_x
    mov dh, food_y
    mov ah, 02h
    int 10h

    mov al, 'F'
    mov ah, 09h
    mov bl, 0Ch
    mov cx, 1
    int 10h
    ret
draw_food endp

; =========================
; DRAW HEAD
; =========================
draw_head proc
    mov dx, snake[0]
    mov ah, 02h
    int 10h

    mov al, 'S'
    mov ah, 09h
    mov bl, 0Eh
    mov cx, 1
    int 10h
    ret
draw_head endp

; =========================
; SAVE TAIL
; =========================
save_tail proc
    mov ax, snake_len
    dec ax
    add ax, ax
    mov di, ax
    mov ax, snake[di]
    mov tail, ax
    ret
save_tail endp

; =========================
; ERASE TAIL
; =========================
erase_tail proc
    mov dx, tail
    mov ah, 02h
    int 10h

    mov al, ' '
    mov ah, 09h
    mov bl, 00h
    mov cx, 1
    int 10h
    ret
erase_tail endp

; =========================
; DRAW BODY
; =========================
draw_body proc
    mov cx, snake_len
    dec cx
    mov si, 2

draw_loop:
    mov dx, snake[si]
    mov ah, 02h
    int 10h

    mov al, 'o'
    mov ah, 09h
    mov bl, 0Ah
    mov cx, 1
    int 10h

    add si, 2
    loop draw_loop
    ret
draw_body endp

; =========================
; MOVE SNAKE
; =========================
move_snake proc
    mov ax, snake_len
    dec ax
    add ax, ax
    mov di, ax

    mov cx, snake_len
    dec cx

shift_loop:
    mov ax, snake[di-2]
    mov snake[di], ax
    sub di, 2
    loop shift_loop

    cmp cur_dir, left
    je move_left
    cmp cur_dir, right
    je move_right
    cmp cur_dir, up
    je move_up
    cmp cur_dir, down
    je move_down
    ret

move_left:
    dec byte ptr snake[0]
    ret
move_right:
    inc byte ptr snake[0]
    ret
move_up:
    dec byte ptr snake[1]
    ret
move_down:
    inc byte ptr snake[1]
    ret
move_snake endp

; =========================
; INPUT
; =========================
handle_input proc
    mov ah, 01h
    int 16h
    jz no_key

    mov ah, 00h
    int 16h

    cmp al, 1Bh
    je exit_game

    mov cur_dir, ah
no_key:
    ret
handle_input endp

; =========================
; WALL COLLISION
; =========================
check_wall_collision proc
    mov al, byte ptr snake[0]
    cmp al, 0
    jl game_over
    cmp al, 79
    jg game_over

    mov al, byte ptr snake[1]
    cmp al, 0
    jl game_over
    cmp al, 24
    jg game_over
    ret

game_over:
    call show_game_over
    mov ah, 4Ch
    int 21h
check_wall_collision endp

; =========================
; FOOD COLLISION
; =========================
check_food_collision proc
    mov al, byte ptr snake[0]
    cmp al, food_x
    jne no_food

    mov al, byte ptr snake[1]
    cmp al, food_y
    jne no_food

    inc snake_len
    inc score
    call generate_food

no_food:
    ret
check_food_collision endp

; =========================
; RANDOM FOOD
; =========================
generate_food proc
    mov ah, 00h
    int 1Ah
    mov ax, dx
    xor dx, dx
    mov cx, 78
    div cx
    inc dl
    mov food_x, dl

    mov ah, 00h
    int 1Ah
    mov ax, dx
    xor dx, dx
    mov cx, 23
    div cx
    inc dl
    mov food_y, dl
    ret
generate_food endp

; =========================
; GAME OVER SCREEN
; =========================
show_game_over proc
    mov ax, 0003h
    int 10h

    mov ah, 02h
    mov dh, 10
    mov dl, 28
    int 10h

    mov ah, 09h
    mov dx, offset game_over_msg
    int 21h

    mov ax, score
    mov bx, 10
    mov cx, 4
    mov di, offset score_buffer + 3

conv_loop:
    xor dx, dx
    div bx
    add dl, '0'
    mov [di], dl
    dec di
    loop conv_loop

    mov ah, 09h
    mov dx, offset score_buffer
    int 21h

    mov ah, 00h
    int 16h
    ret
show_game_over endp

; =========================
; FRAME DELAY
; =========================
delay_frame proc
    mov ah, 00h
    int 1Ah
    cmp dx, wait_time
    jb delay_frame
    add dx, 2
    mov wait_time, dx
    ret
delay_frame endp

exit_game:
    mov ah, 4Ch
    int 21h

end main