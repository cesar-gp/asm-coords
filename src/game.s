;	--------------------- NASM DIRECTIVES ---------------------
;
global		_start


;	------------------------ CONSTANTS ------------------------
;
STDIN:			equ 0					; System constants.
STDOUT:			equ 1
STDERR:			equ 2

SYS_READ:		equ 0x00
SYS_WRITE:		equ 0x01
SYS_IOCTL:		equ 0x10
SYS_EXIT:		equ 0x3C

LF:				equ 0x0D
CR:				equ 0x0A

TCGETS:			equ 0x5401
TCSETS:			equ 0x5402

HWALL:			equ 0					; Program constants.
VWALL:			equ 1
CORNER:			equ 2
SPACE:			equ 3
PLAYER:			equ 4

LEFT:			equ 'a'
RIGHT:			equ 'd'
UP:				equ 'w'
DOWN:			equ 's'
QUIT:			equ 'q'

LINES:			equ 23
CELLS:			equ 78

NULL:			equ 0


;	----------------------- NASM MACROS -----------------------
;

;	- - - - - - Jump to symbol if a key was pressed - - - - - -
;
;	Jumps to a symbol if a key was pressed. It should be
;	executed after reading an input of one byte.
;
;	Input:
;		- %1: ASCII code emitted by the pressed key.
;		- %2: Symbol to jump to if the key was pressed.
;
;	Output:
;		- Overwrites bl.
;
%macro keyjmp 2
	mov		bl, %1
	cmp		bl, [BUF_INPUT]
	je		%2
%endmacro


;	- - - - - - - - - - - Move the player - - - - - - - - - - -
;
;	Moves the player in an specific axis (%1), with explicit
;	limit (%2) and pseudo-delta (%3) values.
;
;	Input:
;		- %1: axis (CHAR_X or CHAR_Y).
;		- %2: limit (for example, 0 for left collision).
;		- %3: delta ('inc' for positive, 'dec' for negative).
;
;	Output:
;		- CHAR_X or CHAR_Y change if limit is not reached.
;
%macro move 3
	cmp		[%1], %2			; Limit reached? Do nothing.
	je		DRAWLOOP

	%3		[%1]				; Move player and return.
	jmp		DRAWLOOP
%endmacro


;	- - - - - - - - - - - Horizontal fill - - - - - - - - - - -
;
;	Prints a horizontal line by repeating 'CELLS' times the
;	received character.
;
;	Input:
;		- %1: character to print repeatedly.
;
;	Output:
;		- Overwrites bh and bl.
;
%macro hfill 1
	mov		bh, CELLS
	mov		bl, %1
	call	PUTC
%endmacro


;	- - - - - - - - - Draw a horizontal line  - - - - - - - - -
;
;	Draws a horizontal line formed by repetitions of the
;	character 'HWALL', with a 'CORNER' character on its sides.
;
;	Input:
;		- None.
;
;	Output:
;		- Overwrites bl and bh.
;
%macro drawline 0
	mov		bh, 1				; Draw left corner.
	mov		bl, CORNER
	call	PUTC

	hfill	HWALL				; Draw central part.

	mov		bh, 1				; Draw right corner.
	mov		bl, CORNER
	call	PUTC
%endmacro


;	---------------------- DATA SECTION -----------------------
;
section		.data

STR_DRAWCHARS:					; Drawing characters.
	db		"-|+ x"

STR_CLEAR:						; ANSI seqs. to clear screen.
	db		0x1B, "[2J", 0x1B, "[0;0H", 0x1B, "[3J", 0

CHAR_X:							; X coord [0, CELLS].
	db		5

CHAR_Y:							; Y coord [0, LINES - 1].
	db		LINES - 2


;	----------------------- BSS SECTION -----------------------
;
section		.bss

BUF_TERMIOS:					; Buffer for termios.
	resb	60
BUF_INPUT:						; Buffer for user input.
	resb	1


;	---------------------- TEXT SECTION -----------------------
;
section		.text

_start:
	mov		rax, SYS_IOCTL		; Copy termios to buffer.
	mov		rdi, STDIN
	mov		rsi, TCGETS
	mov		rdx, BUF_TERMIOS
	syscall
	
	; Disable line buffering and character echo.
	and		byte [BUF_TERMIOS + 12], 0b11110101
	
	mov		rax, SYS_IOCTL		; Save changes on termios.
	mov		rdi, STDIN
	mov		rsi, TCSETS
	mov		rdx, BUF_TERMIOS
	syscall
DRAWLOOP:
	mov		rsi, STR_CLEAR		; Clear screen.
	call	PRINT

	drawline					; Draw top line.
	call	PUTCENTER			; Draw central space.
	drawline					; Draw bottom line.

	mov		rax, SYS_READ		; Read user input.
	mov		rdi, STDIN
	mov		rsi, BUF_INPUT
	mov		rdx, 1
	syscall

	keyjmp	QUIT, END			; React to pressed key.
	keyjmp	LEFT, MOVLEFT
	keyjmp	RIGHT, MOVRIGHT
	keyjmp	UP, MOVUP
	keyjmp	DOWN, MOVDOWN

	jmp		DRAWLOOP			; Other key. Loop again.
MOVLEFT:
	move	CHAR_X, 0, dec
MOVRIGHT:
	move	CHAR_X, CELLS - 1, inc
MOVUP:
	move	CHAR_Y, 0, dec
MOVDOWN:
	move	CHAR_Y, LINES - 1, inc
END:
	mov		rax, SYS_EXIT		; Exit with code 0.
	mov		rdi, 0
	syscall


;	- - - - - - - - - - - Print character - - - - - - - - - - -
;
;	Prints a character from STR_DRAWCHARS to the terminal.
;
;	Input:
;		- bh: Number of repetitions for the print operation.
;		- bl: Index of the character in STR_DRAWCHARS.
;
;	Output:
;		- Preserves rax, rsi, rdi, rdx, rbx, rcx and r10.
;		- SYS_WRITE call saves output flags on r11.
;
PUTC:
	push	rax					; Save registers.
	push	rsi
	push	rdi
	push	rdx
	push	rbx
	push	rcx

	mov		rax, rbx			; Save char address on 'rsi'.
	and		rax, 0xFF
	mov		rsi, STR_DRAWCHARS
	add		rsi, rax

	mov		rax, SYS_WRITE		; Prepare syscall.
	mov		rdi, STDOUT
	mov		rdx, 1

.START:
	cmp		bh, 0				; Is counter 0?
	je		.END				; Yes. Return.
	dec		bh					; No. Decrement it.
.PRINT:
	syscall						; Print character.
	jmp .START					; Loop again.
.END:
	pop		rcx					; Restore registers.
	pop		rbx
	pop		rdx
	pop		rdi
	pop		rsi
	pop		rax

	ret							; Return from procedure.


;	- - - - - - - - - Print character string  - - - - - - - - -
;
;	Prints a character string until it finds a null terminator
;	('\0').
;
;	Input:
;		- rsi:	Address of the string.
;
;	Output;
;		- Preserves rax, rsi, rdi, rdx and rbx.
;		- SYS_WRITE call saves output flags on r11.
;
PRINT:
	push	rax					; Save registers.
	push	rsi
	push	rdi
	push	rdx
	push	rbx

	mov		rax, SYS_WRITE		; Prepare SYS_WRITE call.
	mov		rdi, STDOUT
	mov		rdx, 1
.START:
	mov		bl, [rsi]			; Load next byte.
	cmp		bl, 0				; Is it '\0'?
	je		.END				; Yes. Stop printing.

	syscall						; Print it.
	inc		rsi					; Point to next byte.
	jmp		.START				; Loop again.
.END:
	pop		rbx					; Restore registers.
	pop		rdx
	pop		rdi
	pop		rsi
	pop		rax
	ret							; Return from procedure.


;	- - - - - - Draw the central part of the screen - - - - - -
;	
;	Draws lines formed with the SPACE character and a VWALL
;	character on its left and right limits, and fills the
;	player cell with a PLAYER character.
;
;	Input:
;		- None.
;
;	Output:
;		- bh, bl and cl are overwritten.
;
PUTCENTER:
	mov		cl, 0
.LEFT:
	mov		bl, VWALL
	call	PUTC

	cmp		cl, [CHAR_Y]
	je		.NONEMPTY
.EMPTY:
	hfill	SPACE
	jmp		.RIGHT
.NONEMPTY:
	mov		bh, [CHAR_X]
	mov		bl, SPACE
	call	PUTC

	mov		bh, 1
	mov		bl, PLAYER
	call	PUTC

	mov		bh, 77
	sub		bh, [CHAR_X]
	mov		bl, SPACE
	call	PUTC
.RIGHT:
	mov		bh, 1
	mov		bl, VWALL
	call	PUTC

	cmp		cl, LINES - 1
	je		.END
	inc		cl
	jmp		.LEFT
.END:
	ret