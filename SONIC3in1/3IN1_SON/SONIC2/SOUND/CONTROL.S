;------------------- sound and song control
soundctrl	equ	$ffffc0 ;@@@$ffffe0
buff0		equ	0			; using for music open etc...
buff1		equ	1			; using for sonic sound etc...
buff2		equ	2			; using for enemy sound etc...
buff3		equ	3			; more one.
;------------------  z80 control
z80ctrl		equ	$a01b80
z80pauseflg	equ	3
z80songctrl	equ	8
z80sectrl0	equ	9
z80sectrl1	equ	10
z80sectrl2	equ	11
;------------------  fanction
pauseoncode	equ	$fe
pauseoffcode	equ	$ff
;------------------  data
empty		equ	$80


	;	必ずz80を止めてから実行　（終った後はz80を動かそう）
		lea	soundctrl,a0
		lea	z80ctrl,a1
	;--------- read from song control buffer
		cmpi.b	#empty,z80songctrl(a1)
		bne.s	.skipctrl
		move.b	buff0(a0),d0
		beq.s	.skipctrl
		clr.b	buff0(a0)
		move.b	d0,d1
		subi.b	#pauseoncode,d1
		bcs.s	.nextctrl
		addi.b	#$7f,d1
		move.b	d1,z80pauseflg(a1)
		bra.s	.skipctrl
	.nextctrl:
		move.b	d0,z80songctrl(a1)
	.skipctrl:
	;--------- read from s.e. control buffer
		move.b	#3,d1
	.seloop:
		move.b	buff1(a0,d1.w),d0
		beq.s	.seskip
		tst.b	z80sectrl0(a1,d1.w)
		bne.s	.seskip
		clr.b	buff1(a0,d1.w)
		move.b	d0,z80sectrl0(a1,d1.w)
	.seskip:
		dbra	d1,.seloop


