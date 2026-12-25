*	list off
*	include	equ.lib
*	include macro.lib
*	list on

*	.extern	bitdev,asciicg
	.extern	swread
	.public	mdice,mdice2,mdiceret,ascii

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
	bra.b	mdice

* address error
adderr_pro:
	move.b	#2*2,ice_msgno
	bra.b	mdice

* illegal instruction
illins_pro:
	move.b	#3*2,ice_msgno
	addq.l	#2,2(sp)		* next pc address
	bra.b	mdice2

* zero divide
zerdiv_pro:
	move.b	#4*2,ice_msgno
	bra.b	mdice2

* chk instruction
chkins_pro:
	move.b	#5*2,ice_msgno
	bra.b	mdice2

* trapv instruction
trpins_pro:
	move.b	#6*2,ice_msgno
	bra.b	mdice2

* privilege violation
privio_pro:
	move.b	#7*2,ice_msgno
	bra.b	mdice2

* trace
trace_pro:
	move.b	#8*2,ice_msgno
	bra.b	mdice2

* line 1010 emulator
line10_pro:
	move.b	#9*2,ice_msgno
	addq.l	#2,2(sp)		* next pc address
	bra.b	mdice2

* line 1111 emulator
line11_pro:
	move.b	#10*2,ice_msgno
	addq.l	#2,2(sp)		* next pc address
	bra.b	mdice2

* error exception
error_pro:
	move.b	#0*2,ice_msgno
	bra.b	mdice2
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
	bra.b	mdiceret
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
?loop0:
	move.w	(a0)+,(a6)
	dbra	d1,?loop0

	moveq	#0,d0
	move.b	ice_msgno,d0
	move.w	epmsgtbl(pc,d0.w),d0
	lea	epmsgtbl(pc,d0.w),a0

	svram	scrabase+12*64*2+02*2
	moveq	#19-1,d1
?loop:
	moveq	#0,d0
	move.b	(a0)+,d0
	addi.w	#sprbbase/$20-$30,d0
	move.w	d0,(a6)
	dbra	d1,?loop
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

icehexwrt:
	move.w	#sprbbase/$20+$0a,(a6)
	moveq	#8-1,d2
?loop:
	rol.l	#4,d0
	bsr.b	?sub
	dbra	d2,?loop
	rts
?sub:
	move.w	d0,d1
	andi.w	#$000f,d1
	cmpi.w	#$000a,d1
	bcs.b	?jump
	addq.w	#$0007,d1
?jump:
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
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 00 (0)
	dc.w	$6660,$6660,$6666,$0660,$6600,$6600,$0666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0006,$6600,$0060,$6600	; 01 (1)
	dc.w	$0000,$6600,$0006,$6000,$0006,$6000,$0666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0066,$6000,$0600,$6600	; 02 (2)
	dc.w	$0000,$6600,$0006,$6000,$0066,$0000,$0666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0666,$6600,$0000,$6600	; 03 (3)
	dc.w	$0006,$6000,$0000,$6600,$0600,$6600,$0666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0006,$6600,$0060,$6600	; 04 (4)
	dc.w	$0600,$6000,$6666,$6660,$0006,$6000,$0066,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0060,$0000	; 05 (5)
	dc.w	$0066,$6600,$0000,$0660,$0600,$6660,$0066,$6600
	dc.w	$0000,$0000,$0000,$0000,$0006,$6600,$0066,$0000	; 06 (6)
	dc.w	$0666,$6000,$6600,$6600,$6600,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0666,$6600,$0600,$6600	; 07 (7)
	dc.w	$0006,$6000,$0066,$0000,$0660,$0000,$6660,$0000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 08 (8)
	dc.w	$0066,$6600,$0666,$6000,$6600,$6600,$0666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 09 (9)
	dc.w	$0660,$0660,$0066,$6600,$0000,$6600,$0666,$6000

	dc.w	$0000,$0000,$0006,$0000,$0066,$6600,$0606,$0000	; 0a ($)
	dc.w	$0066,$6000,$0006,$0600,$0666,$6000,$0006,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; 0b (-)
	dc.w	$0666,$6660,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0666,$6660	; 0c (=)
	dc.w	$0000,$0000,$0666,$6660,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$6000,$0000,$6600,$0666,$6660	; 0d (->)
	dc.w	$0666,$6660,$0000,$6600,$0000,$6000,$0000,$0000
	dc.w	$0000,$0000,$0000,$6000,$0000,$6600,$0666,$6660	; 0e (->)
	dc.w	$0666,$6660,$0000,$6600,$0000,$6000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0660,$0660,$0660,$0660	; 0f (y)
	dc.w	$0060,$6600,$0066,$6000,$0666,$0000,$6660,$0000
	dc.w	$0000,$0000,$0000,$0000,$0666,$6660,$0000,$6600	; 10 (z)
	dc.w	$0006,$6000,$0066,$0000,$0660,$0000,$6666,$6600

	dc.w	$0000,$0000,$0000,$0000,$0000,$6660,$0006,$0660	; 11 (a)
	dc.w	$0060,$0660,$0066,$6660,$0660,$0660,$6600,$0660
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0060,$0660	; 12 (b)
	dc.w	$0666,$6600,$0666,$6000,$6600,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 13 (c)
	dc.w	$0660,$0000,$6600,$0000,$6600,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0066,$0660	; 14 (d)
	dc.w	$0660,$0660,$0660,$0660,$6600,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6660,$0066,$0000	; 15 (e)
	dc.w	$0660,$0000,$0666,$6000,$6600,$0000,$6666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0066,$6660,$0666,$0000	; 16 (f)
	dc.w	$0660,$0000,$0666,$6600,$6660,$0000,$6660,$0000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0666,$0060	; 17 (g)
	dc.w	$0660,$0000,$6600,$6660,$6600,$6600,$6666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0066,$0060,$0066,$0660	; 18 (h)
	dc.w	$0660,$0660,$0666,$6600,$6600,$6600,$6600,$6600
	dc.w	$0000,$0000,$0000,$0000,$0006,$6000,$0006,$6000	; 19 (i)
	dc.w	$0066,$0000,$0066,$0000,$0660,$0000,$0660,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0660,$0000,$0660	; 1a (j)
	dc.w	$0600,$6600,$6600,$6600,$6666,$6000,$0666,$0000
	dc.w	$0000,$0000,$0000,$0000,$0066,$0060,$0066,$0660	; 1b (k)
	dc.w	$0660,$6600,$0666,$6000,$6600,$6600,$6600,$0660
	dc.w	$0000,$0000,$0000,$0000,$0006,$6000,$0066,$0000	; 1c (l)
	dc.w	$0660,$0000,$0660,$0000,$6600,$0000,$6666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0066,$0060,$0066,$0660	; 1d (m)
	dc.w	$0066,$6660,$0606,$0660,$0600,$0660,$6600,$0660
	dc.w	$0000,$0000,$0000,$0000,$0066,$0060,$0066,$0060	; 1e (n)
	dc.w	$0066,$6060,$0606,$6600,$0600,$6600,$6600,$6600
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 1f (o)
	dc.w	$6660,$6660,$6660,$6660,$6600,$6600,$0666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0066,$0060	; 20 (p)
	dc.w	$0660,$0660,$0666,$6600,$6660,$0000,$6600,$0000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 21 (q)
	dc.w	$6600,$0660,$6666,$6660,$6600,$6600,$6666,$6660
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0066,$0060	; 22 (r)
	dc.w	$0660,$0660,$0666,$6600,$6600,$6600,$6600,$6660
	dc.w	$0000,$0000,$0000,$0000,$0066,$6660,$0660,$0660	; 23 (s)
	dc.w	$0666,$0000,$0066,$6600,$6600,$6660,$6666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0666,$6660,$0006,$6000	; 24 (t)
	dc.w	$0006,$6000,$0066,$0000,$0066,$0000,$0066,$0000
	dc.w	$0000,$0000,$0000,$0000,$0066,$0060,$0066,$0060	; 25 (u)
	dc.w	$0660,$0660,$0660,$0600,$6666,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0660,$0060,$0660,$0060	; 26 (v)
	dc.w	$0660,$0660,$0660,$6600,$0666,$6000,$6666,$0000
	dc.w	$0000,$0000,$0000,$0000,$6600,$0060,$6600,$0060	; 27 (w)
	dc.w	$6606,$0660,$6666,$6600,$6600,$6600,$6600,$6600
	dc.w	$0000,$0000,$0000,$0000,$0660,$0060,$0666,$0600	; 28 (x)
	dc.w	$0066,$6000,$0006,$6000,$0066,$6600,$6600,$6660
*	dc.w	$0000,$0000,$0000,$0000,$0660,$0660,$0660,$0660	; 29 (y)
*	dc.w	$0060,$6600,$0066,$6000,$0666,$0000,$6660,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0666,$6660,$0000,$6600	; 2a (z)
*	dc.w	$0006,$6000,$0066,$0000,$0660,$0000,$6666,$6600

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

