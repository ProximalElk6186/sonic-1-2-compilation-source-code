;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	mawaru,mawarupat
	xref	frameout,speedset2,soundset,frameoutchk,actwkchk,atariridesub
	xref	dualmodesub2

mawaru_timer	equ	$30
mawaru_patno	equ	$32
mawaru_direc	equ	$34
mawaru_flag	equ	$36
switchno	equ	$38

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
mawaru:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	mawaru_move_tbl(pc,d0.w),d1
	jmp	mawaru_move_tbl(pc,d1.w)
mawaru_move_tbl:
	dc.w	mawaruinit-mawaru_move_tbl
	dc.w	mawarumove-mawaru_move_tbl
	dc.w	mawarukage-mawaru_move_tbl
	dc.w	mawaruplay-mawaru_move_tbl
mawaruinit:
	addq.b	#word,r_no0(a0)
	move.w	#2-1,d1
	movea.l	a0,a1
	bra.s	.jump
.loop:
	bsr.w	actwkchk
	bne.s	.worknai		;z=0:ok	z=1:no
	move.b	#mawaru_act,actno(a1)
	addq.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#3,sprpri(a1)
	move.b	#16,patno(a1)
.jump:
	move.l	#mawarupat,patbase(a1)
	move.w	#$4348,sproffset(a1)
	bsr.w	dualmodesub2
	ori.b	#af_scra,actflg(a1)
	move.b	#$70/2,sprhsize(a1)
.worknai:
	dbra	d1,.loop
	move.b	#$60/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	#1*60,mawaru_timer(a0)
	move.b	#1,mawaru_direc(a0)
	move.b	userflag(a0),switchno(a0)
mawarumove:
	bsr.w	mawarupatchg
	tst.b	actflg(a0)
	bpl.w	.end
	move.w	#$60/2,d1
	move.w	d1,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	btst.b	#cd_push,cddat(a0)
	beq.w	.end
	lea	playerwk,a1
	moveq	#14,d1			*左側
	move.w	xposi(a1),d0
	cmp.w	xposi(a0),d0
	bcs.s	.jump2
	moveq	#7,d1			*右側
.jump2:
	cmp.b	patno(a0),d1
	bne.s	.end
	move.b	d1,mawaru_patno(a0)
	addq.b	#word*2,r_no0(a0)
	move.b	#1,playerwk+playerflag
	move.b	#2,mstno(a1)
	move.w	#$800,mspeed(a1)
	move.w	#$000,xspeed(a1)
	move.w	#$000,yspeed(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	move.w	xposi(a1),d2
	move.w	yposi(a1),d3
	bsr.w	mawaruplaysub
	add.w	d2,xposi(a1)
	add.w	d3,yposi(a1)
	asr.w	xposi(a1)
	asr.w	yposi(a1)
.end:
mawarukage:
	bra.w	frameoutchk
mawaruplay:
	move.b	patno(a0),d0
	cmpi.b	#4,d0
	beq.s	.jump
	cmpi.b	#7,d0
	bne.s	.jump2
.jump:
	cmp.b	mawaru_patno(a0),d0
	beq.s	.jump2
	lea	playerwk,a1
	move.w	#$000,xspeed(a1)
	move.w	#$800,yspeed(a1)
	cmpi.b	#4,d0
	beq.s	.jump1
	move.w	#$800,xspeed(a1)
	move.w	#$800,yspeed(a1)
.jump1:
	clr.b	playerwk+playerflag
	subq.b	#word*2,r_no0(a0)
.jump2:
	bsr.s	mawarupatchg
	bsr.s	mawaruplaysub
	bra.w	frameoutchk
mawarupatchg:
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.s	.jump
	tst.b	mawaru_flag(a0)
	bne.s	.jump1
	neg.b	mawaru_direc(a0)
	move.b	#1,mawaru_flag(a0)
	bra.s	.jump1
.jump:
	clr.b	mawaru_flag(a0)
.jump1:
	subq.b	#1,pattim(a0)
	bpl.s	.jump2
	move.b	#08-1,pattim(a0)		*#2-1,pattim(a0)
	move.b	mawaru_direc(a0),d1
	move.b	patno(a0),d0
	add.b	d1,d0
	andi.b	#$0f,d0
	move.b	d0,patno(a0)
.jump2:
	rts
mawaruplaysub:
	lea	playerwk,a1
	moveq	#0,d0
	move.b	patno(a0),d0
	add.w	d0,d0
	lea	mawaruplaytbl(pc,d0.w),a2
	move.b	(a2)+,d0
	ext.w	d0
	add.w	xposi(a0),d0
	move.w	d0,xposi(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	yposi(a0),d0
	move.w	d0,yposi(a1)
	rts
mawaruplaytbl:
	dc.b	(000-$20)&$ff,(032-$20)&$ff
	dc.b	(002-$20)&$ff,(046-$20)&$ff
	dc.b	(008-$20)&$ff,(056-$20)&$ff
	dc.b	(018-$20)&$ff,(062-$20)&$ff
	dc.b	(032-$20)&$ff,(064-$20)&$ff
	dc.b	(046-$20)&$ff,(062-$20)&$ff
	dc.b	(056-$20)&$ff,(056-$20)&$ff
	dc.b	(062-$20)&$ff,(046-$20)&$ff
	dc.b	(064-$20)&$ff,(032-$20)&$ff
	dc.b	(062-$20)&$ff,(018-$20)&$ff
	dc.b	(056-$20)&$ff,(008-$20)&$ff
	dc.b	(046-$20)&$ff,(002-$20)&$ff
	dc.b	(032-$20)&$ff,(000-$20)&$ff
	dc.b	(018-$20)&$ff,(002-$20)&$ff
	dc.b	(008-$20)&$ff,(008-$20)&$ff
	dc.b	(002-$20)&$ff,(018-$20)&$ff

;------------------------------------------------------------------------------
mawarupat:
	dc.w	mawarusp0-mawarupat
	dc.w	mawarusp1-mawarupat
	dc.w	mawarusp2-mawarupat
	dc.w	mawarusp3-mawarupat
	dc.w	mawarusp4-mawarupat
	dc.w	mawarusp5-mawarupat
	dc.w	mawarusp6-mawarupat
	dc.w	mawarusp7-mawarupat
	dc.w	mawarusp8-mawarupat
	dc.w	mawarusp9-mawarupat
	dc.w	mawarusp10-mawarupat
	dc.w	mawarusp11-mawarupat
	dc.w	mawarusp12-mawarupat
	dc.w	mawarusp13-mawarupat
	dc.w	mawarusp14-mawarupat
	dc.w	mawarusp15-mawarupat
	dc.w	mawarusp16-mawarupat
*	dc.w	mawarusp17-mawarupat

mawarusp0:
; B1               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$e8,$05,$0022,$d0
	spno	$08,$05,$1022,$d0
	spno	$c8+32,$0a,$0000,$c8+00
	spno	$c8+32,$0a,$0800,$e0+00
	spno	$e0+32-$100,$0a,$1000,$c8+00
	spno	$e0+32-$100,$0a,$1800,$e0+00

*	spno	$00+00,$0a,$0000,$00+00
*	spno	$00+00,$0a,$0800,$18+00
*	spno	$18+00,$0a,$1000,$00+00
*	spno	$18+00,$0a,$1800,$18+00
mawarusp1:
; B2               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$f8,$03,$0026,$d0
	spno	$18,$05,$002a,$d8
	spno	$c8+46,$0a,$0000,$c8+02
	spno	$c8+46,$0a,$0800,$e0+02
	spno	$e0+46-$100,$0a,$1000,$c8+02
	spno	$e0+46-$100,$0a,$1800,$e0+02

mawarusp2:
; B3               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$00,$06,$002e,$d0
	spno	$20,$09,$0034,$e8
	spno	$c8+56-$100,$0a,$0000,$c8+08
	spno	$c8+56-$100,$0a,$0800,$e0+08
	spno	$e0+56-$100,$0a,$1000,$c8+08
	spno	$e0+56-$100,$0a,$1800,$e0+08

mawarusp3:
; B4               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$08,$07,$003a,$d8
	spno	$28,$08,$0042,$f0
	spno	$c8+62-$100,$0a,$0000,$c8+18
	spno	$c8+62-$100,$0a,$0800,$e0+18
	spno	$e0+62-$100,$0a,$1000,$c8+18
	spno	$e0+62-$100,$0a,$1800,$e0+18

mawarusp4:
; B5               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$20,$05,$0045,$e8
	spno	$20,$05,$0845,$08
	spno	$c8+64-$100,$0a,$0000,$c8+32
	spno	$c8+64-$100,$0a,$0800,$e0+32-$100
	spno	$e0+64-$100,$0a,$1000,$c8+32
	spno	$e0+64-$100,$0a,$1800,$e0+32-$100

mawarusp5:
; B6               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$28,$08,$0842,$f8
	spno	$08,$07,$083a,$18
	spno	$c8+62-$100,$0a,$0000,$c8+46
	spno	$c8+62-$100,$0a,$0800,$e0+46-$100
	spno	$e0+62-$100,$0a,$1000,$c8+46
	spno	$e0+62-$100,$0a,$1800,$e0+46-$100

mawarusp6:
; B7               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$20,$09,$0834,$00
	spno	$00,$06,$082e,$20
	spno	$c8+56-$100,$0a,$0000,$c8+56-$100
	spno	$c8+56-$100,$0a,$0800,$e0+56-$100
	spno	$e0+56-$100,$0a,$1000,$c8+56-$100
	spno	$e0+56-$100,$0a,$1800,$e0+56-$100

mawarusp7:
; B8               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$18,$05,$082a,$18
	spno	$f8,$03,$0826,$28
	spno	$c8+46,$0a,$0000,$c8+62-$100
	spno	$c8+46,$0a,$0800,$e0+62-$100
	spno	$e0+46-$100,$0a,$1000,$c8+62-$100
	spno	$e0+46-$100,$0a,$1800,$e0+62-$100

mawarusp8:
; B9               Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$e8,$05,$0822,$20
	spno	$08,$05,$1822,$20
	spno	$c8+32,$0a,$0000,$c8+64-$100
	spno	$c8+32,$0a,$0800,$e0+64-$100
	spno	$e0+32-$100,$0a,$1000,$c8+64-$100
	spno	$e0+32-$100,$0a,$1800,$e0+64-$100

mawarusp9:
; B10              Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$d8,$05,$182a,$18
	spno	$e8,$03,$1826,$28
	spno	$c8+18,$0a,$0000,$c8+62-$100
	spno	$c8+18,$0a,$0800,$e0+62-$100
	spno	$e0+18,$0a,$1000,$c8+62-$100
	spno	$e0+18,$0a,$1800,$e0+62-$100

mawarusp10:
; B11              Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$d0,$09,$1834,$00
	spno	$e8,$06,$182e,$20
	spno	$c8+08,$0a,$0000,$c8+56-$100
	spno	$c8+08,$0a,$0800,$e0+56-$100
	spno	$e0+08,$0a,$1000,$c8+56-$100
	spno	$e0+08,$0a,$1800,$e0+56-$100

mawarusp11:
; B12              Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$d0,$08,$1842,$f8
	spno	$d8,$07,$183a,$18
	spno	$c8+02,$0a,$0000,$c8+46
	spno	$c8+02,$0a,$0800,$e0+46-$100
	spno	$e0+02,$0a,$1000,$c8+46
	spno	$e0+02,$0a,$1800,$e0+46-$100

mawarusp12:
; B13              Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$d0,$05,$1045,$e8
	spno	$d0,$05,$1845,$08
	spno	$c8+00,$0a,$0000,$c8+32
	spno	$c8+00,$0a,$0800,$e0+32-$100
	spno	$e0+00,$0a,$1000,$c8+32
	spno	$e0+00,$0a,$1800,$e0+32-$100

mawarusp13:
; B14              Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$d8,$07,$103a,$d8
	spno	$d0,$08,$1042,$f0
	spno	$c8+02,$0a,$0000,$c8+18
	spno	$c8+02,$0a,$0800,$e0+18
	spno	$e0+02,$0a,$1000,$c8+18
	spno	$e0+02,$0a,$1800,$e0+18

mawarusp14:
; B15              Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$e8,$06,$102e,$d0
	spno	$d0,$09,$1034,$e8
	spno	$c8+08,$0a,$0000,$c8+08
	spno	$c8+08,$0a,$0800,$e0+08
	spno	$e0+08,$0a,$1000,$c8+08
	spno	$e0+08,$0a,$1800,$e0+08

mawarusp15:
; B16              Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$02+4

	spno	$e8,$03,$1026,$d0
	spno	$d8,$05,$102a,$d8
	spno	$c8+18,$0a,$0000,$c8+02
	spno	$c8+18,$0a,$0800,$e0+02
	spno	$e0+18,$0a,$1000,$c8+02
	spno	$e0+18,$0a,$1800,$e0+02

mawarusp16:
; KAGE             Ｈサイズ 112 Ｖサイズ 112
	dc.b	00,$0c

	spno	$c8,$0d,$0009,$e0
	spno	$d0,$0a,$0011,$d0
	spno	$e0,$07,$001a,$c8
	spno	$c8,$0d,$0809,$00
	spno	$d0,$0a,$0811,$18
	spno	$e0,$07,$081a,$28
	spno	$00,$07,$101a,$c8
	spno	$18,$0a,$1011,$d0
	spno	$28,$0d,$1009,$e0
	spno	$28,$0d,$1809,$00
	spno	$18,$0a,$1811,$18
	spno	$00,$07,$181a,$28

	ifne	0
	comment				@
mawarusp17:
; A                Ｈサイズ 048 Ｖサイズ 048
	dc.b	00,$04

	spno	$e8,$0a,$0000,$e8
	spno	$e8,$0a,$0800,$00
	spno	$00,$0a,$1000,$e8
	spno	$00,$0a,$1800,$00
					@
	endc
;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
