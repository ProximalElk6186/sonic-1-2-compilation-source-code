*	nolist
*	include	"equ.lib"
*	include	"macro.lib"
*	list

	section	code

*	xref	bitdev,asciicg
	xref	swread
	xdef	mdice,mdice2,mdiceret,ascii

*	blkl	23,error		;blkl = assembler's macro (size,value)

*	dc.l	buserr_pro,adderr_pro,illins_pro,zerdiv_pro,chkins_pro
*	dc.l	trpins_pro,privio_pro,trace_pro,line10_pro,line11_pro
*	blkl	13,error_pro

*sprbbase	equ	$f800
*hscrbase	equ	$fc00
*scrabase	equ	$c000
*0123456789$-=yzabcdefghijklmnopqrstuvwx
*******************************************************************************
*	ramfc ~ ramfc ( ice use )
ice_reg		equ	ramfc+$00	;4*16: register buffer
ice_erradr	equ	ramfc+$40	;4: error address
ice_msgno	equ	ramfc+$44	;1: message no

*******************************************************************************
***   Exception Processing   ***
* bus error
buserr_pro:
	move.b	#1*2,ice_msgno
	bra.s	mdice

* address error
adderr_pro:
	move.b	#2*2,ice_msgno
	bra.s	mdice

* illegal instruction
illins_pro:
	move.b	#3*2,ice_msgno
	addq.l	#2,2(sp)		* next pc address
	bra.s	mdice2

* zero divide
zerdiv_pro:
	move.b	#4*2,ice_msgno
	bra.s	mdice2

* chk instruction
chkins_pro:
	move.b	#5*2,ice_msgno
	bra.s	mdice2

* trapv instruction
trpins_pro:
	move.b	#6*2,ice_msgno
	bra.s	mdice2

* privilege violation
privio_pro:
	move.b	#7*2,ice_msgno
	bra.s	mdice2

* trace
trace_pro:
	move.b	#8*2,ice_msgno
	bra.s	mdice2

* line 1010 emulator
line10_pro:
	move.b	#9*2,ice_msgno
	addq.l	#2,2(sp)		* next pc address
	bra.s	mdice2

* line 1111 emulator
line11_pro:
	move.b	#10*2,ice_msgno
	addq.l	#2,2(sp)		* next pc address
	bra.s	mdice2

* error exception
error_pro:
	move.b	#0*2,ice_msgno
	bra.s	mdice2
*******************************************************************************
*	Mega Drive Ice
*
mdice:
	di
	addq.w	#2,sp
	move.l	(sp)+,ice_erradr	* error address
	addq.w	#2,sp
	movem.l	a0-a7/d0-d7,ice_reg
	bsr.w	icemsgwrt
	move.l	2(sp),d0		* next pc address
	bsr.w	icehexwrt
	move.l	ice_erradr,d0		* error address
	bsr.w	icehexwrt
	bra.s	mdiceret
mdice2:
	di
	movem.l	a0-a7/d0-d7,ice_reg
	bsr.w	icemsgwrt
	move.l	2(sp),d0		* next pc address
	bsr.w	icehexwrt
mdiceret:
	bsr.w	swwait
	movem.l	ice_reg,a0-a7/d0-d7
	ei
	rte
icemsgwrt:
	lea	vdp_data,a6
	svram	sprbbase		; $0040
	lea	ascii,a0		; ascii cg set
*	bsr.w	bitdev
	move.w	#$28*$20/2-1,d1
.loop0:
	move.w	(a0)+,(a6)
	dbra	d1,.loop0

	moveq	#0,d0
	move.b	ice_msgno,d0
	move.w	epmsgtbl(pc,d0.w),d0
	lea	epmsgtbl(pc,d0.w),a0

	svram	scrabase+12*64*2+02*2
	moveq	#19-1,d1
.loop:
	moveq	#0,d0
	move.b	(a0)+,d0
	addi.w	#sprbbase/$20-$30,d0
	move.w	d0,(a6)
	dbra	d1,.loop
	rts
epmsgtbl:
	dc.w	epmsg0-epmsgtbl,epmsg1-epmsgtbl
	dc.w	epmsg2-epmsgtbl,epmsg3-epmsgtbl
	dc.w	epmsg4-epmsgtbl,epmsg5-epmsgtbl
	dc.w	epmsg6-epmsgtbl,epmsg7-epmsgtbl
	dc.w	epmsg8-epmsgtbl,epmsg9-epmsgtbl
	dc.w	epmsg10-epmsgtbl
epmsg0:		dc.b	'ERROR EXCEPTION    '
epmsg1:		dc.b	'BUS ERROR          '
epmsg2:		dc.b	'ADDRESS ERROR      '
epmsg3:		dc.b	'ILLEGAL INSTRUCTION'
epmsg4:		dc.b	'@ERO DIVIDE        '	*ZERO DIVIDE
epmsg5:		dc.b	'CHK INSTRUCTION    '
epmsg6:		dc.b	'TRAPV INSTRUCTION  '
epmsg7:		dc.b	'PRIVILEGE VIOLATION'
epmsg8:		dc.b	'TRACE              '
epmsg9:		dc.b	'LINE 1010 EMULATOR '
epmsg10:	dc.b	'LINE 1111 EMULATOR '
	even

icehexwrt:
	move.w	#sprbbase/$20+$0a,(a6)
	moveq	#8-1,d2
.loop:
	rol.l	#4,d0
	bsr.s	.sub
	dbra	d2,.loop
	rts
.sub:
	move.w	d0,d1
	andi.w	#$000f,d1
	cmpi.w	#$000a,d1
	bcs.s	.jump
	addq.w	#$0007,d1
.jump:
	addi.w	#sprbbase/$20,d1
	move.w	d1,(a6)
	rts
swwait:
	bsr.w	swread			; switch read
	cmpi.b	#%00100000,swdata1+1	; C button check
	bne.w	swwait
	rts

;
;	キャラクター　テーブル
;
ascii:
*0123456789$-=yzabcdefghijklmnopqrstuvwx
*eroxcptinbsadlguzvhkm
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$0ff0,$0ff0	; 00 (0)
	dc.w	$fff0,$fff0,$ffff,$0ff0,$ff00,$ff00,$0fff,$f000
	dc.w	$0000,$0000,$0000,$0000,$000f,$ff00,$00f0,$ff00	; 01 (1)
	dc.w	$0000,$ff00,$000f,$f000,$000f,$f000,$0fff,$ff00
	dc.w	$0000,$0000,$0000,$0000,$00ff,$f000,$0f00,$ff00	; 02 (2)
	dc.w	$0000,$ff00,$000f,$f000,$00ff,$0000,$0fff,$ff00
	dc.w	$0000,$0000,$0000,$0000,$0fff,$ff00,$0000,$ff00	; 03 (3)
	dc.w	$000f,$f000,$0000,$ff00,$0f00,$ff00,$0fff,$f000
	dc.w	$0000,$0000,$0000,$0000,$000f,$ff00,$00f0,$ff00	; 04 (4)
	dc.w	$0f00,$f000,$ffff,$fff0,$000f,$f000,$00ff,$f000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$00f0,$0000	; 05 (5)
	dc.w	$00ff,$ff00,$0000,$0ff0,$0f00,$fff0,$00ff,$ff00
	dc.w	$0000,$0000,$0000,$0000,$000f,$ff00,$00ff,$0000	; 06 (6)
	dc.w	$0fff,$f000,$ff00,$ff00,$ff00,$ff00,$ffff,$f000
	dc.w	$0000,$0000,$0000,$0000,$0fff,$ff00,$0f00,$ff00	; 07 (7)
	dc.w	$000f,$f000,$00ff,$0000,$0ff0,$0000,$fff0,$0000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$0ff0,$0ff0	; 08 (8)
	dc.w	$00ff,$ff00,$0fff,$f000,$ff00,$ff00,$0fff,$f000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$0ff0,$0ff0	; 09 (9)
	dc.w	$0ff0,$0ff0,$00ff,$ff00,$0000,$ff00,$0fff,$f000

	dc.w	$0000,$0000,$000f,$0000,$00ff,$ff00,$0f0f,$0000	; 0a ($)
	dc.w	$00ff,$f000,$000f,$0f00,$0fff,$f000,$000f,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; 0b (-)
	dc.w	$0fff,$fff0,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0fff,$fff0	; 0c (=)
	dc.w	$0000,$0000,$0fff,$fff0,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$f000,$0000,$ff00,$0fff,$fff0	; 0d (->)
	dc.w	$0fff,$fff0,$0000,$ff00,$0000,$f000,$0000,$0000
	dc.w	$0000,$0000,$0000,$f000,$0000,$ff00,$0fff,$fff0	; 0e (->)
	dc.w	$0fff,$fff0,$0000,$ff00,$0000,$f000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0ff0,$0ff0,$0ff0,$0ff0	; 0f (y)
	dc.w	$00f0,$ff00,$00ff,$f000,$0fff,$0000,$fff0,$0000
	dc.w	$0000,$0000,$0000,$0000,$0fff,$fff0,$0000,$ff00	; 10 (z)
	dc.w	$000f,$f000,$00ff,$0000,$0ff0,$0000,$ffff,$ff00

	dc.w	$0000,$0000,$0000,$0000,$0000,$fff0,$000f,$0ff0	; 11 (a)
	dc.w	$00f0,$0ff0,$00ff,$fff0,$0ff0,$0ff0,$ff00,$0ff0
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$00f0,$0ff0	; 12 (b)
	dc.w	$0fff,$ff00,$0fff,$f000,$ff00,$ff00,$ffff,$f000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$0ff0,$0ff0	; 13 (c)
	dc.w	$0ff0,$0000,$ff00,$0000,$ff00,$ff00,$ffff,$f000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$00ff,$0ff0	; 14 (d)
	dc.w	$0ff0,$0ff0,$0ff0,$0ff0,$ff00,$ff00,$ffff,$f000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$fff0,$00ff,$0000	; 15 (e)
	dc.w	$0ff0,$0000,$0fff,$f000,$ff00,$0000,$ffff,$ff00
	dc.w	$0000,$0000,$0000,$0000,$00ff,$fff0,$0fff,$0000	; 16 (f)
	dc.w	$0ff0,$0000,$0fff,$ff00,$fff0,$0000,$fff0,$0000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$0fff,$00f0	; 17 (g)
	dc.w	$0ff0,$0000,$ff00,$fff0,$ff00,$ff00,$ffff,$ff00
	dc.w	$0000,$0000,$0000,$0000,$00ff,$00f0,$00ff,$0ff0	; 18 (h)
	dc.w	$0ff0,$0ff0,$0fff,$ff00,$ff00,$ff00,$ff00,$ff00
	dc.w	$0000,$0000,$0000,$0000,$000f,$f000,$000f,$f000	; 19 (i)
	dc.w	$00ff,$0000,$00ff,$0000,$0ff0,$0000,$0ff0,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0ff0,$0000,$0ff0	; 1a (j)
	dc.w	$0f00,$ff00,$ff00,$ff00,$ffff,$f000,$0fff,$0000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$00f0,$00ff,$0ff0	; 1b (k)
	dc.w	$0ff0,$ff00,$0fff,$f000,$ff00,$ff00,$ff00,$0ff0
	dc.w	$0000,$0000,$0000,$0000,$000f,$f000,$00ff,$0000	; 1c (l)
	dc.w	$0ff0,$0000,$0ff0,$0000,$ff00,$0000,$ffff,$ff00
	dc.w	$0000,$0000,$0000,$0000,$00ff,$00f0,$00ff,$0ff0	; 1d (m)
	dc.w	$00ff,$fff0,$0f0f,$0ff0,$0f00,$0ff0,$ff00,$0ff0
	dc.w	$0000,$0000,$0000,$0000,$00ff,$00f0,$00ff,$00f0	; 1e (n)
	dc.w	$00ff,$f0f0,$0f0f,$ff00,$0f00,$ff00,$ff00,$ff00
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$0ff0,$0ff0	; 1f (o)
	dc.w	$fff0,$fff0,$fff0,$fff0,$ff00,$ff00,$0fff,$f000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$00ff,$00f0	; 20 (p)
	dc.w	$0ff0,$0ff0,$0fff,$ff00,$fff0,$0000,$ff00,$0000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$0ff0,$0ff0	; 21 (q)
	dc.w	$ff00,$0ff0,$ffff,$fff0,$ff00,$ff00,$ffff,$fff0
	dc.w	$0000,$0000,$0000,$0000,$00ff,$ff00,$00ff,$00f0	; 22 (r)
	dc.w	$0ff0,$0ff0,$0fff,$ff00,$ff00,$ff00,$ff00,$fff0
	dc.w	$0000,$0000,$0000,$0000,$00ff,$fff0,$0ff0,$0ff0	; 23 (s)
	dc.w	$0fff,$0000,$00ff,$ff00,$ff00,$fff0,$ffff,$ff00
	dc.w	$0000,$0000,$0000,$0000,$0fff,$fff0,$000f,$f000	; 24 (t)
	dc.w	$000f,$f000,$00ff,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$0000,$0000,$0000,$0000,$00ff,$00f0,$00ff,$00f0	; 25 (u)
	dc.w	$0ff0,$0ff0,$0ff0,$0f00,$ffff,$ff00,$ffff,$f000
	dc.w	$0000,$0000,$0000,$0000,$0ff0,$00f0,$0ff0,$00f0	; 26 (v)
	dc.w	$0ff0,$0ff0,$0ff0,$ff00,$0fff,$f000,$ffff,$0000
	dc.w	$0000,$0000,$0000,$0000,$ff00,$00f0,$ff00,$00f0	; 27 (w)
	dc.w	$ff0f,$0ff0,$ffff,$ff00,$ff00,$ff00,$ff00,$ff00
	dc.w	$0000,$0000,$0000,$0000,$0ff0,$00f0,$0fff,$0f00	; 28 (x)
	dc.w	$00ff,$f000,$000f,$f000,$00ff,$ff00,$ff00,$fff0
*	dc.w	$0000,$0000,$0000,$0000,$0ff0,$0ff0,$0ff0,$0ff0	; 29 (y)
*	dc.w	$00f0,$ff00,$00ff,$f000,$0fff,$0000,$fff0,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0fff,$fff0,$0000,$ff00	; 2a (z)
*	dc.w	$000f,$f000,$00ff,$0000,$0ff0,$0000,$ffff,$ff00

	ifne	0

	end
*sample error
	move.w	$01,d0

	dc.w	$ffff

	divu	#0,d0

	dc.w	$aaaa

	move.w	$10001,d0

	chk	d0,d1

	move.w	#$7000,d0
	addi.w	#$3000,d0
	trapv

	dc.w	$4fff

	move.w	$43215,d0

	endc
