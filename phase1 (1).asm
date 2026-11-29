; COAL Project - Catch and Score (Phase I)
; Amna Khalid 25L-0514, Maha Khan 25L-0809
;
[org 0x0100]
 jmp start

; variables
tickcount: dw 0
seconds: dw 0
score: dw 0
timerflag: db 0
enterflag: db 0
escflag: db 0
endreason: db 0
oldkb: dd 0
oldtimer: dd 0

; 3x3 objects
coin5: db '.-.', 0
 db '(5)', 0
 db "'-'", 0
coin10: db '.-.', 0
 db '($)', 0
 db "'-'", 0
diamond: db ' ^ ', 0
 db '<*>', 0
 db ' v ', 0
bomb: db ' * ', 0
 db '(X)', 0
 db '\_/', 0
bucket: db '| |', 0
 db '| |', 0
 db '\_/', 0

; text
s_title: db 'C A T C H   &   S C O R E', 0
s_sub: db 'COAL Project - Phase I', 0
n1: db 'Silver coin', 0
n2: db 'Gold coin', 0
n3: db 'Diamond', 0
n4: db 'Bomb', 0
p1: db '5 points', 0
p2: db '10 points', 0
p3: db '15 points', 0
p4: db 'GAME OVER', 0
i1: db 'Left and Right arrow keys move the bucket', 0
i2: db 'Catch the coins and diamonds to get points', 0
i3: db 'If you catch a bomb the game ends', 0
i4: db 'Game time is 2 minutes, Esc to quit', 0
s_enter: db 'Press Enter to Start', 0
s_time: db 'Time: ', 0
s_colon: db ':', 0
s_zero: db '0', 0
s_score: db 'Score: ', 0
s_legend: db 'Silver 5   Gold 10   Diamond 15', 0
s_over: db 'G A M E   O V E R', 0
s_timeup: db 'Time is up!', 0
s_bomb: db 'Game ended', 0
s_final: db 'Final Score: ', 0
s_back: db 'Press Enter to go back to the start screen', 0
s_esc: db 'Press Esc to exit', 0

; screen tables
starttext:
 dw 27, 3, 0x0E, s_title
 dw 29, 5, 0x0B, s_sub
 dw 10, 12, 0x07, n1
 dw 11, 13, 0x0F, p1
 dw 27, 12, 0x0E, n2
 dw 27, 13, 0x0F, p2
 dw 44, 12, 0x0B, n3
 dw 43, 13, 0x0F, p3
 dw 61, 12, 0x0C, n4
 dw 59, 13, 0x0C, p4
 dw 19, 15, 0x07, i1
 dw 19, 16, 0x07, i2
 dw 23, 17, 0x07, i3
 dw 22, 18, 0x07, i4
 dw 30, 23, 0x0A, s_enter
startobjs:
 dw 14, 8, 0x07, coin5
 dw 30, 8, 0x0E, coin10
 dw 46, 8, 0x0B, diamond
 dw 62, 8, 0x4F, bomb
 dw 38, 19, 0x0A, bucket
gametext:
 dw 24, 0, 0x07, s_legend
 dw 0, 0, 0x0E, s_time
 dw 7, 0, 0x0E, s_colon
 dw 68, 0, 0x0E, s_score
gameobjs:
 dw 15, 4, 0x07, coin5
 dw 35, 8, 0x0E, coin10
 dw 55, 4, 0x0B, diamond
 dw 62, 12, 0x4F, bomb
 dw 38, 21, 0x0A, bucket
endtext:
 dw 31, 8, 0x0C, s_over
 dw 33, 11, 0x0F, s_final
 dw 19, 15, 0x07, s_back
 dw 31, 17, 0x07, s_esc

; clear screen (example 7.1)
clrscr: push es
 push ax
 push cx
 push di
 mov ax, 0xb800
 mov es, ax
 xor di, di
 mov ax, 0x0720
 mov cx, 2000
 cld
 rep stosw
 pop di
 pop cx
 pop ax
 pop es
 ret

; print string (example 7.3)
printstr: push bp
 mov bp, sp
 push es
 push ax
 push cx
 push si
 push di
; string length
 push ds
 pop es
 mov di, [bp+4]
 mov cx, 0xffff
 xor al, al
 repne scasb
 mov ax, 0xffff
 sub ax, cx
 dec ax
 jz exit
; print string
 mov cx, ax
 mov ax, 0xb800
 mov es, ax
 mov al, 80
 mul byte [bp+8]
 add ax, [bp+10]
 shl ax, 1
 mov di, ax
 mov si, [bp+4]
 mov ah, [bp+6]
 cld
nextchar: lodsb
 stosw
 loop nextchar
exit: pop di
 pop si
 pop cx
 pop ax
 pop es
 pop bp
 ret 8

; print number (example 6.3)
printnum: push bp
 mov bp, sp
 push es
 push ax
 push bx
 push cx
 push dx
 push di
 mov ax, 0xb800
 mov es, ax
 mov ax, [bp+4]
 mov bx, 10
 mov cx, 0
; digits to stack
nextdigit: mov dx, 0
 div bx
 add dl, 0x30
 push dx
 inc cx
 cmp ax, 0
 jnz nextdigit
 mov al, 80
 mul byte [bp+8]
 add ax, [bp+10]
 shl ax, 1
 mov di, ax
; print digits
nextpos: pop dx
 mov dh, [bp+6]
 mov [es:di], dx
 add di, 2
 loop nextpos
 pop di
 pop dx
 pop cx
 pop bx
 pop ax
 pop es
 pop bp
 ret 8

; print 3x3 object
printobj: push bp
 mov bp, sp
 push cx
 push dx
 push si
 mov si, [bp+4]
 mov dx, [bp+8]
 mov cx, 3
nextrow: push word [bp+10]
 push dx
 push word [bp+6]
 push si
 call printstr
 add si, 4
 inc dx
 loop nextrow
 pop si
 pop dx
 pop cx
 pop bp
 ret 8

; print text table
printtext: push ax
 push cx
 push si
nexttext: push word [si]
 push word [si+2]
 push word [si+4]
 push word [si+6]
 call printstr
 add si, 8
 loop nexttext
 pop si
 pop cx
 pop ax
 ret

; print object table
printobjects: push ax
 push cx
 push si
nextobject: push word [si]
 push word [si+2]
 push word [si+4]
 push word [si+6]
 call printobj
 add si, 8
 loop nextobject
 pop si
 pop cx
 pop ax
 ret

; keyboard ISR (example 9.2)
kbisr: push ax
; scan codes
 in al, 0x60
 cmp al, 0x1c
 jne nextcmp
 mov byte [cs:enterflag], 1
 jmp kbexit
nextcmp: cmp al, 0x01
 jne nomatch
 mov byte [cs:escflag], 1
 jmp kbexit
; interrupt chaining
nomatch: pop ax
 jmp far [cs:oldkb]
; EOI
kbexit: mov al, 0x20
 out 0x20, al
 pop ax
 iret

; timer ISR (example 9.8)
timer: push ax
 cmp byte [cs:timerflag], 1
 jne skipall
 inc word [cs:tickcount]
 cmp word [cs:tickcount], 18
 jne skipall
 mov word [cs:tickcount], 0
 cmp word [cs:seconds], 0
 je skipall
 dec word [cs:seconds]
; interrupt chaining
skipall: pop ax
 jmp far [cs:oldtimer]

; show timer
showtime: push ax
 push bx
 push dx
; minutes and seconds
 mov ax, [seconds]
 mov dx, 0
 mov bx, 60
 div bx
; minutes
 mov bx, ax
 mov ax, 6
 push ax
 mov ax, 0
 push ax
 mov ax, 0x0f
 push ax
 push bx
 call printnum
; zero before seconds
 mov ax, 8
 cmp dx, 10
 jae twodigits
 push ax
 mov ax, 0
 push ax
 mov ax, 0x0f
 push ax
 mov ax, s_zero
 push ax
 call printstr
 mov ax, 9
; seconds
twodigits: push ax
 mov ax, 0
 push ax
 mov ax, 0x0f
 push ax
 push dx
 call printnum
 pop dx
 pop bx
 pop ax
 ret

; show score
showscore: push ax
 mov ax, 75
 push ax
 mov ax, 0
 push ax
 mov ax, 0x0f
 push ax
 push word [score]
 call printnum
 pop ax
 ret

; wait for enter (ax = 0 enter, ax = 1 escape)
waitenter: mov byte [enterflag], 0
waitloop: cmp byte [escflag], 0
 jne gotesc
 cmp byte [enterflag], 0
 je waitloop
 mov ax, 0
 ret
gotesc: mov ax, 1
 ret

; start screen
startscreen: push ax
 push cx
 push si
 call clrscr
 mov si, starttext
 mov cx, 15
 call printtext
 mov si, startobjs
 mov cx, 5
 call printobjects
 pop si
 pop cx
 pop ax
 ret

; game screen
gamescreen: push cx
 push si
; set up
 mov word [seconds], 120
 mov word [tickcount], 0
 mov word [score], 0
; first screen
 call clrscr
 mov si, gametext
 mov cx, 4
 call printtext
 mov si, gameobjs
 mov cx, 5
 call printobjects
 call showscore
 mov byte [enterflag], 0
 mov byte [timerflag], 1
; game loop
gameloop: call showtime
 cmp byte [escflag], 0
 jne gameesc
 cmp byte [enterflag], 0
 jne gameenter
 cmp word [seconds], 0
 jne gameloop
 mov byte [endreason], 2
 jmp gamedone
; enter
gameenter: mov byte [endreason], 1
; game over
gamedone: mov byte [timerflag], 0
 mov ax, 0
 jmp gameret
; escape
gameesc: mov byte [timerflag], 0
 mov ax, 1
gameret: pop si
 pop cx
 ret

; end screen
endscreen: push ax
 push bx
 push cx
 push si
 call clrscr
 mov si, endtext
 mov cx, 4
 call printtext
 mov ax, 34
 cmp byte [endreason], 2
 jne bombmsg
 mov bx, s_timeup
 jmp showreason
bombmsg: mov bx, s_bomb
; final score
showreason: push ax
 mov ax, 10
 push ax
 mov ax, 0x0e
 push ax
 push bx
 call printstr
 mov ax, 46
 push ax
 mov ax, 11
 push ax
 mov ax, 0x0a
 push ax
 push word [score]
 call printnum
 pop si
 pop cx
 pop bx
 pop ax
 ret

; hook interrupts
start: mov ah, 1
 mov cx, 0x2000
 int 0x10
 xor ax, ax
 mov es, ax
 mov ax, [es:9*4]
 mov [oldkb], ax
 mov ax, [es:9*4+2]
 mov [oldkb+2], ax
 mov ax, [es:8*4]
 mov [oldtimer], ax
 mov ax, [es:8*4+2]
 mov [oldtimer+2], ax
 cli
 mov word [es:9*4], kbisr
 mov [es:9*4+2], cs
 mov word [es:8*4], timer
 mov [es:8*4+2], cs
 sti

; main loop
again: call startscreen
 call waitenter
 cmp ax, 1
 je finish
 call gamescreen
 cmp ax, 1
 je finish
 call endscreen
 call waitenter
 cmp ax, 1
 jne again

; unhook interrupts
finish: mov ax, [oldkb]
 mov bx, [oldkb+2]
 mov cx, [oldtimer]
 mov dx, [oldtimer+2]
 xor si, si
 mov es, si
 cli
 mov [es:9*4], ax
 mov [es:9*4+2], bx
 mov [es:8*4], cx
 mov [es:8*4+2], dx
 sti
 call clrscr
 mov ah, 1
 mov cx, 0x0607
 int 0x10
; exit
 mov ax, 0x4c00
 int 0x21
