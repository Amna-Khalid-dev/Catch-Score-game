; COAL Project - Catch and Score (Phase II)
; Amna Khalid 25L-0514, Maha Khan 25L-0809
;
[org 0x0100]
 jmp start

; variables
gametick: dw 0
lasttick: dw 0
tickcount: dw 0
seconds: dw 0
score: dw 0
timerflag: db 0
enterflag: db 0
escflag: db 0
leftflag: db 0
rightflag: db 0
bombhit: db 0
endreason: db 0
fallcount: db 0
spawncount: db 0
playerx: dw 38
seed: dw 1
oldkb: dd 0
oldtimer: dd 0

; falling objects (type 0 = 5 points, 1 = 10 points, 2 = 15 points, 3 = bomb)
objx: dw 0, 0, 0, 0
objy: dw 0, 0, 0, 0
objtype: dw 0, 0, 0, 0
; object tables
spritetab: dw coin5, coin10, diamond, bomb
attrtab: dw 0x0f, 0x0e, 0x0b, 0x4f
values: dw 5, 10, 15, 0
typemap: db 0,0,0,0,1,1,1,2,3,3

; 3x3 objects
coin5: db 0xdc, 0xdc, 0xdc, 0
 db '(5)', 0
 db 0xdf, 0xdf, 0xdf, 0
coin10: db 0xdc, 0xdc, 0xdc, 0
 db '($)', 0
 db 0xdf, 0xdf, 0xdf, 0
diamond: db ' ', 0x1e, ' ', 0
 db 0x11, 0x04, 0x10, 0
 db ' ', 0x1f, ' ', 0
bomb: db ' ', 0x0f, ' ', 0
 db '(X)', 0
 db '\_/', 0
blank: db '   ', 0
 db '   ', 0
 db '   ', 0
bucket: db 0xba, ' ', 0xba, 0
 db 0xba, ' ', 0xba, 0
 db 0xc8, 0xcd, 0xbc, 0

; text
s_title: db 'C A T C H   &   S C O R E', 0
s_sub: db 'COAL Project - Falling Object Game', 0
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
s_bomb: db 'You caught a bomb!', 0
s_final: db 'Final Score: ', 0
s_back: db 'Press Enter to go back to the start screen', 0
s_esc: db 'Press Esc to exit', 0
s_star: db '*', 0
s_dot: db '.', 0
s_plus: db '+', 0

; screen tables
starttext:
 dw 27, 3, 0x0E, s_title
 dw 23, 5, 0x0B, s_sub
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
 dw 14, 8, 0x0F, coin5
 dw 30, 8, 0x0E, coin10
 dw 46, 8, 0x0B, diamond
 dw 62, 8, 0x4F, bomb
 dw 38, 19, 0x06, bucket
 dw 11, 3, 0x0E, coin10
 dw 66, 3, 0x0B, diamond
sparkles:
 dw 5, 1, 0x0B, s_star
 dw 20, 0, 0x0E, s_dot
 dw 34, 1, 0x0D, s_plus
 dw 49, 0, 0x0B, s_star
 dw 62, 1, 0x0E, s_plus
 dw 74, 0, 0x0D, s_star
 dw 3, 4, 0x0E, s_plus
 dw 19, 4, 0x0B, s_dot
 dw 60, 4, 0x0D, s_dot
 dw 76, 4, 0x0B, s_star
 dw 4, 15, 0x0D, s_star
 dw 74, 16, 0x0E, s_star
 dw 8, 19, 0x0B, s_plus
 dw 25, 20, 0x0D, s_star
 dw 55, 20, 0x0E, s_star
 dw 70, 19, 0x0B, s_plus
gametext:
 dw 24, 0, 0x17, s_legend
 dw 0, 0, 0x1E, s_time
 dw 7, 0, 0x1E, s_colon
 dw 68, 0, 0x1E, s_score
endtext:
 dw 31, 8, 0x0C, s_over
 dw 33, 13, 0x0F, s_final
 dw 19, 15, 0x07, s_back
 dw 31, 17, 0x07, s_esc
; row tables (row, character and colour)
startrows:
 dw 2, 0x09CD
 dw 6, 0x09CD
 dw 22, 0x02B1
gamerows:
 dw 0, 0x1F20
 dw 1, 0x01C4
 dw 24, 0x02B1
endrows:
 dw 6, 0x0CCD
 dw 10, 0x0CCD
 dw 22, 0x02B1
endobjs:
 dw 22, 7, 0x0E, coin10
 dw 55, 7, 0x0B, diamond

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

; fill one row
fillrow: push bp
 mov bp, sp
 push es
 push ax
 push cx
 push di
 mov ax, 0xb800
 mov es, ax
 mov al, 80
 mul byte [bp+6]
 shl ax, 1
 mov di, ax
 mov ax, [bp+4]
 mov cx, 80
 cld
 rep stosw
 pop di
 pop cx
 pop ax
 pop es
 pop bp
 ret 4

; print row table
printrows: push ax
 push cx
 push si
nextline: push word [si]
 push word [si+2]
 call fillrow
 add si, 4
 loop nextline
 pop si
 pop cx
 pop ax
 ret

; keyboard ISR (example 9.6)
kbisr: push ax
; scan codes
 in al, 0x60
 cmp al, 0x4b
 jne next1
 mov byte [cs:leftflag], 1
 jmp kbexit
next1: cmp al, 0xcb
 jne next2
 mov byte [cs:leftflag], 0
 jmp kbexit
next2: cmp al, 0x4d
 jne next3
 mov byte [cs:rightflag], 1
 jmp kbexit
next3: cmp al, 0xcd
 jne next4
 mov byte [cs:rightflag], 0
 jmp kbexit
next4: cmp al, 0x1c
 jne next5
 mov byte [cs:enterflag], 1
 jmp kbexit
next5: cmp al, 0x01
 jne next6
 mov byte [cs:escflag], 1
 jmp kbexit
; ignore 0xe0
next6: cmp al, 0xe0
 je kbexit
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
 inc word [cs:gametick]
 cmp byte [cs:timerflag], 1
 jne skipall
 add word [cs:tickcount], 10
 cmp word [cs:tickcount], 182
 jb skipall
 sub word [cs:tickcount], 182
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
 mov ax, 0x1f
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
 mov ax, 0x1f
 push ax
 mov ax, s_zero
 push ax
 call printstr
 mov ax, 9
; seconds
twodigits: push ax
 mov ax, 0
 push ax
 mov ax, 0x1f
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
 mov ax, 0x1f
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
 mov si, startrows
 mov cx, 3
 call printrows
 mov si, starttext
 mov cx, 15
 call printtext
 mov si, sparkles
 mov cx, 16
 call printtext
 mov si, startobjs
 mov cx, 7
 call printobjects
 pop si
 pop cx
 pop ax
 ret

; random number
rand: push bp
 mov bp, sp
 push bx
 push dx
 mov ax, [seed]
 mov bx, 25173
 mul bx
 add ax, 13849
 mov [seed], ax
 mul word [bp+4]
 mov ax, dx
 pop dx
 pop bx
 pop bp
 ret 2

; new object
newobject: push ax
 push si
 mov word [objy+bx], 2
 mov ax, 78
 push ax
 call rand
 mov [objx+bx], ax
 mov ax, 10
 push ax
 call rand
 mov si, ax
 mov al, [typemap+si]
 mov ah, 0
 mov [objtype+bx], ax
 pop si
 pop ax
 ret

; spawn object
spawnobject: push bx
 push cx
 mov bx, 0
 mov cx, 4
nextfree: cmp word [objy+bx], 0
 je foundfree
 add bx, 2
 loop nextfree
 jmp nofree
foundfree: call newobject
nofree: pop cx
 pop bx
 ret

; draw objects
drawobjects: push ax
 push bx
 push cx
 push si
 mov bx, 0
 mov cx, 4
nextdraw: cmp word [objy+bx], 0
 je skipdraw
 push word [objx+bx]
 push word [objy+bx]
 mov si, [objtype+bx]
 shl si, 1
 push word [attrtab+si]
 push word [spritetab+si]
 call printobj
skipdraw: add bx, 2
 loop nextdraw
 pop si
 pop cx
 pop bx
 pop ax
 ret

; erase objects
eraseobjects: push ax
 push bx
 push cx
 mov bx, 0
 mov cx, 4
nexterase: cmp word [objy+bx], 0
 je skiperase
 push word [objx+bx]
 push word [objy+bx]
 mov ax, 0x07
 push ax
 mov ax, blank
 push ax
 call printobj
skiperase: add bx, 2
 loop nexterase
 pop cx
 pop bx
 pop ax
 ret

; draw and erase bucket
drawplayer: push ax
 push word [playerx]
 mov ax, 21
 push ax
 mov ax, 0x06
 push ax
 mov ax, bucket
 push ax
 call printobj
 pop ax
 ret

eraseplayer: push ax
 push word [playerx]
 mov ax, 21
 push ax
 mov ax, 0x07
 push ax
 mov ax, blank
 push ax
 call printobj
 pop ax
 ret

; move bucket
moveplayer: push ax
 cmp byte [leftflag], 0
 je noleft
 mov ax, [playerx]
 sub ax, 2
 jns saveleft
 mov ax, 0
saveleft: mov [playerx], ax
noleft: cmp byte [rightflag], 0
 je noright
 mov ax, [playerx]
 add ax, 2
 cmp ax, 77
 jbe saveright
 mov ax, 77
saveright: mov [playerx], ax
noright: pop ax
 ret

; move objects
moveobjects: push bx
 push cx
 mov bx, 0
 mov cx, 4
nextmove: cmp word [objy+bx], 0
 je stillfalling
 inc word [objy+bx]
 cmp word [objy+bx], 22
 jb stillfalling
 mov word [objy+bx], 0
stillfalling: add bx, 2
 loop nextmove
 pop cx
 pop bx
 ret

; check catch
checkcatch: push ax
 push bx
 push cx
 push si
 mov bx, 0
 mov cx, 4
nextcheck: cmp word [objy+bx], 19
 jb notcaught
 mov ax, [objx+bx]
 sub ax, [playerx]
 jns positive
 neg ax
positive: cmp ax, 2
 ja notcaught
 mov si, [objtype+bx]
 cmp si, 3
 je caughtbomb
 shl si, 1
 mov ax, [values+si]
 add [score], ax
 mov word [objy+bx], 0
 jmp notcaught
caughtbomb: mov byte [bombhit], 1
notcaught: add bx, 2
 loop nextcheck
 pop si
 pop cx
 pop bx
 pop ax
 ret

; game screen
gamescreen: push bx
 push cx
 push si
; set up
 mov word [seconds], 120
 mov word [tickcount], 0
 mov word [score], 0
 mov word [playerx], 38
 mov byte [fallcount], 0
 mov byte [bombhit], 0
; random seed
 in al, 0x40
 mov ah, al
 in al, 0x40
 xor ax, [gametick]
 mov [seed], ax
 mov bx, 0
 mov cx, 4
; start objects
makeobjects: mov word [objy+bx], 0
 add bx, 2
 loop makeobjects
 mov byte [spawncount], 0
 call spawnobject
; first screen
 call clrscr
 mov si, gamerows
 mov cx, 3
 call printrows
 mov si, gametext
 mov cx, 4
 call printtext
 call showscore
 call showtime
 call drawobjects
 call drawplayer
 mov ax, [gametick]
 mov [lasttick], ax
 mov byte [timerflag], 1
; game loop
gameloop: cmp byte [escflag], 0
 jne gameesc
 mov ax, [gametick]
 cmp ax, [lasttick]
 je gameloop
 mov [lasttick], ax
; erase and move
 call eraseobjects
 call eraseplayer
 call moveplayer
 inc byte [fallcount]
 cmp byte [fallcount], 3
 jb nofall
 mov byte [fallcount], 0
 call moveobjects
 inc byte [spawncount]
 cmp byte [spawncount], 5
 jb nofall
 mov byte [spawncount], 0
 call spawnobject
; collision
nofall: call checkcatch
 cmp byte [bombhit], 1
 je gamebomb
 call drawobjects
 call drawplayer
 call showscore
 call showtime
 cmp word [seconds], 0
 jne gameloop
 mov byte [endreason], 2
 jmp gamedone
gamebomb: mov byte [endreason], 1
; game over
gamedone: mov byte [timerflag], 0
 mov ax, 0
 jmp gameret
; escape
gameesc: mov byte [timerflag], 0
 mov ax, 1
gameret: pop si
 pop cx
 pop bx
 ret

; end screen
endscreen: push ax
 push bx
 push cx
 push si
 call clrscr
 mov si, endrows
 mov cx, 3
 call printrows
 mov si, endobjs
 mov cx, 2
 call printobjects
 mov si, endtext
 mov cx, 4
 call printtext
; reason
 mov ax, 34
 mov bx, s_timeup
 cmp byte [endreason], 2
 je showreason
 mov ax, 31
 mov bx, s_bomb
; final score
showreason: push ax
 mov ax, 12
 push ax
 mov ax, 0x0e
 push ax
 push bx
 call printstr
 mov ax, 46
 push ax
 mov ax, 13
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
