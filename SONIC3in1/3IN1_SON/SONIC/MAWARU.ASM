	list off
	include	equ.lib
	include macro.lib
	list on

	.public	mawaru,mawarupat
	.extern	frameout,speedset2,soundset,frameoutchk,actwkchk,atariridesub

mawaru_timer	equ	$30
mawaru_patno	equ	$32
mawaru_direc	equ	$34
mawaru_flag	equ	$36
switchno	equ	$38
*	globals	on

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
	bra.b	?jump
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#mawaru_act,actno(a1)
	addq.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#3,sprpri(a1)
	move.b	#16,patno(a1)
?jump:
	move.l	#mawarupat,patbase(a1)
	move.w	#$4348,sproffset(a1)
	ori.b	#af_scra,actflg(a1)
	move.b	#$70/2,sprhsize(a1)
?worknai:
	dbra	d1,?loop
	move.b	#$60/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	#1*60,mawaru_timer(a0)
	move.b	#1,mawaru_direc(a0)
	move.b	userflag(a0),switchno(a0)
mawarumove:
	bsr.w	mawarupatchg
	tst.b	actflg(a0)
	bpl.w	?end
	move.w	#$60/2,d1
	move.w	d1,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	btst.b	#cd_push,cddat(a0)
	beq.w	?end
	lea	playerwk,a1
	moveq	#14,d1			*左側
	move.w	xposi(a1),d0
	cmp.w	xposi(a0),d0
	bcs.b	?jump2
	moveq	#7,d1			*右側
?jump2:
	cmp.b	patno(a0),d1
	bne.b	?end
	move.b	d1,mawaru_patno(a0)
	addq.b	#word*2,r_no0(a0)
	move.b	#1,playerflag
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
?end:
mawarukage:
	bra.w	frameoutchk
mawaruplay:
	move.b	patno(a0),d0
	cmpi.b	#4,d0
	beq.b	?jump
	cmpi.b	#7,d0
	bne.b	?jump2
?jump:
	cmp.b	mawaru_patno(a0),d0
	beq.b	?jump2
	lea	playerwk,a1
	move.w	#$000,xspeed(a1)
	move.w	#$800,yspeed(a1)
	cmpi.b	#4,d0
	beq.b	?jump1
	move.w	#$800,xspeed(a1)
	move.w	#$800,yspeed(a1)
?jump1:
	clr.b	playerflag
	subq.b	#word*2,r_no0(a0)
?jump2:
	bsr.b	mawarupatchg
	bsr.b	mawaruplaysub
	bra.w	frameoutchk
mawarupatchg:
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.b	?jump
	tst.b	mawaru_flag(a0)
	bne.b	?jump1
	neg.b	mawaru_direc(a0)
	move.b	#1,mawaru_flag(a0)
	bra.b	?jump1
?jump:
	clr.b	mawaru_flag(a0)
?jump1:
	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#08-1,pattim(a0)		*#2-1,pattim(a0)
	move.b	mawaru_direc(a0),d1
	move.b	patno(a0),d0
	add.b	d1,d0
	andi.b	#$0f,d0
	move.b	d0,patno(a0)
?jump2:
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
	dc.b	(000-$20).and.$ff,(032-$20).and.$ff
	dc.b	(002-$20).and.$ff,(046-$20).and.$ff
	dc.b	(008-$20).and.$ff,(056-$20).and.$ff
	dc.b	(018-$20).and.$ff,(062-$20).and.$ff
	dc.b	(032-$20).and.$ff,(064-$20).and.$ff
	dc.b	(046-$20).and.$ff,(062-$20).and.$ff
	dc.b	(056-$20).and.$ff,(056-$20).and.$ff
	dc.b	(062-$20).and.$ff,(046-$20).and.$ff
	dc.b	(064-$20).and.$ff,(032-$20).and.$ff
	dc.b	(062-$20).and.$ff,(018-$20).and.$ff
	dc.b	(056-$20).and.$ff,(008-$20).and.$ff
	dc.b	(046-$20).and.$ff,(002-$20).and.$ff
	dc.b	(032-$20).and.$ff,(000-$20).and.$ff
	dc.b	(018-$20).and.$ff,(002-$20).and.$ff
	dc.b	(008-$20).and.$ff,(008-$20).and.$ff
	dc.b	(002-$20).and.$ff,(018-$20).and.$ff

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

mawarusp0	equ	$
; B1               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$e8,$05,$00,$22,$d0
	dc.b	$08,$05,$10,$22,$d0
	dc.b	$c8+32,$0a,$00,$00,$c8+00
	dc.b	$c8+32,$0a,$08,$00,$e0+00
	dc.b	$e0+32-$100,$0a,$10,$00,$c8+00
	dc.b	$e0+32-$100,$0a,$18,$00,$e0+00

*	dc.b	$00+00,$0a,$00,$00,$00+00
*	dc.b	$00+00,$0a,$08,$00,$18+00
*	dc.b	$18+00,$0a,$10,$00,$00+00
*	dc.b	$18+00,$0a,$18,$00,$18+00
mawarusp1	equ	$
; B2               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$f8,$03,$00,$26,$d0
	dc.b	$18,$05,$00,$2a,$d8
	dc.b	$c8+46,$0a,$00,$00,$c8+02
	dc.b	$c8+46,$0a,$08,$00,$e0+02
	dc.b	$e0+46-$100,$0a,$10,$00,$c8+02
	dc.b	$e0+46-$100,$0a,$18,$00,$e0+02

mawarusp2	equ	$
; B3               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$00,$06,$00,$2e,$d0
	dc.b	$20,$09,$00,$34,$e8
	dc.b	$c8+56-$100,$0a,$00,$00,$c8+08
	dc.b	$c8+56-$100,$0a,$08,$00,$e0+08
	dc.b	$e0+56-$100,$0a,$10,$00,$c8+08
	dc.b	$e0+56-$100,$0a,$18,$00,$e0+08

mawarusp3	equ	$
; B4               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$08,$07,$00,$3a,$d8
	dc.b	$28,$08,$00,$42,$f0
	dc.b	$c8+62-$100,$0a,$00,$00,$c8+18
	dc.b	$c8+62-$100,$0a,$08,$00,$e0+18
	dc.b	$e0+62-$100,$0a,$10,$00,$c8+18
	dc.b	$e0+62-$100,$0a,$18,$00,$e0+18

mawarusp4	equ	$
; B5               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$20,$05,$00,$45,$e8
	dc.b	$20,$05,$08,$45,$08
	dc.b	$c8+64-$100,$0a,$00,$00,$c8+32
	dc.b	$c8+64-$100,$0a,$08,$00,$e0+32-$100
	dc.b	$e0+64-$100,$0a,$10,$00,$c8+32
	dc.b	$e0+64-$100,$0a,$18,$00,$e0+32-$100

mawarusp5	equ	$
; B6               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$28,$08,$08,$42,$f8
	dc.b	$08,$07,$08,$3a,$18
	dc.b	$c8+62-$100,$0a,$00,$00,$c8+46
	dc.b	$c8+62-$100,$0a,$08,$00,$e0+46-$100
	dc.b	$e0+62-$100,$0a,$10,$00,$c8+46
	dc.b	$e0+62-$100,$0a,$18,$00,$e0+46-$100

mawarusp6	equ	$
; B7               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$20,$09,$08,$34,$00
	dc.b	$00,$06,$08,$2e,$20
	dc.b	$c8+56-$100,$0a,$00,$00,$c8+56-$100
	dc.b	$c8+56-$100,$0a,$08,$00,$e0+56-$100
	dc.b	$e0+56-$100,$0a,$10,$00,$c8+56-$100
	dc.b	$e0+56-$100,$0a,$18,$00,$e0+56-$100

mawarusp7	equ	$
; B8               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$18,$05,$08,$2a,$18
	dc.b	$f8,$03,$08,$26,$28
	dc.b	$c8+46,$0a,$00,$00,$c8+62-$100
	dc.b	$c8+46,$0a,$08,$00,$e0+62-$100
	dc.b	$e0+46-$100,$0a,$10,$00,$c8+62-$100
	dc.b	$e0+46-$100,$0a,$18,$00,$e0+62-$100

mawarusp8	equ	$
; B9               Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$e8,$05,$08,$22,$20
	dc.b	$08,$05,$18,$22,$20
	dc.b	$c8+32,$0a,$00,$00,$c8+64-$100
	dc.b	$c8+32,$0a,$08,$00,$e0+64-$100
	dc.b	$e0+32-$100,$0a,$10,$00,$c8+64-$100
	dc.b	$e0+32-$100,$0a,$18,$00,$e0+64-$100

mawarusp9	equ	$
; B10              Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$d8,$05,$18,$2a,$18
	dc.b	$e8,$03,$18,$26,$28
	dc.b	$c8+18,$0a,$00,$00,$c8+62-$100
	dc.b	$c8+18,$0a,$08,$00,$e0+62-$100
	dc.b	$e0+18,$0a,$10,$00,$c8+62-$100
	dc.b	$e0+18,$0a,$18,$00,$e0+62-$100

mawarusp10	equ	$
; B11              Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$d0,$09,$18,$34,$00
	dc.b	$e8,$06,$18,$2e,$20
	dc.b	$c8+08,$0a,$00,$00,$c8+56-$100
	dc.b	$c8+08,$0a,$08,$00,$e0+56-$100
	dc.b	$e0+08,$0a,$10,$00,$c8+56-$100
	dc.b	$e0+08,$0a,$18,$00,$e0+56-$100

mawarusp11	equ	$
; B12              Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$d0,$08,$18,$42,$f8
	dc.b	$d8,$07,$18,$3a,$18
	dc.b	$c8+02,$0a,$00,$00,$c8+46
	dc.b	$c8+02,$0a,$08,$00,$e0+46-$100
	dc.b	$e0+02,$0a,$10,$00,$c8+46
	dc.b	$e0+02,$0a,$18,$00,$e0+46-$100

mawarusp12	equ	$
; B13              Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$d0,$05,$10,$45,$e8
	dc.b	$d0,$05,$18,$45,$08
	dc.b	$c8+00,$0a,$00,$00,$c8+32
	dc.b	$c8+00,$0a,$08,$00,$e0+32-$100
	dc.b	$e0+00,$0a,$10,$00,$c8+32
	dc.b	$e0+00,$0a,$18,$00,$e0+32-$100

mawarusp13	equ	$
; B14              Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$d8,$07,$10,$3a,$d8
	dc.b	$d0,$08,$10,$42,$f0
	dc.b	$c8+02,$0a,$00,$00,$c8+18
	dc.b	$c8+02,$0a,$08,$00,$e0+18
	dc.b	$e0+02,$0a,$10,$00,$c8+18
	dc.b	$e0+02,$0a,$18,$00,$e0+18

mawarusp14	equ	$
; B15              Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$e8,$06,$10,$2e,$d0
	dc.b	$d0,$09,$10,$34,$e8
	dc.b	$c8+08,$0a,$00,$00,$c8+08
	dc.b	$c8+08,$0a,$08,$00,$e0+08
	dc.b	$e0+08,$0a,$10,$00,$c8+08
	dc.b	$e0+08,$0a,$18,$00,$e0+08

mawarusp15	equ	$
; B16              Ｈサイズ 112 Ｖサイズ 112
	dc.b	$02+4

	dc.b	$e8,$03,$10,$26,$d0
	dc.b	$d8,$05,$10,$2a,$d8
	dc.b	$c8+18,$0a,$00,$00,$c8+02
	dc.b	$c8+18,$0a,$08,$00,$e0+02
	dc.b	$e0+18,$0a,$10,$00,$c8+02
	dc.b	$e0+18,$0a,$18,$00,$e0+02

mawarusp16	equ	$
; KAGE             Ｈサイズ 112 Ｖサイズ 112
	dc.b	$0c

	dc.b	$c8,$0d,$00,$09,$e0
	dc.b	$d0,$0a,$00,$11,$d0
	dc.b	$e0,$07,$00,$1a,$c8
	dc.b	$c8,$0d,$08,$09,$00
	dc.b	$d0,$0a,$08,$11,$18
	dc.b	$e0,$07,$08,$1a,$28
	dc.b	$00,$07,$10,$1a,$c8
	dc.b	$18,$0a,$10,$11,$d0
	dc.b	$28,$0d,$10,$09,$e0
	dc.b	$28,$0d,$18,$09,$00
	dc.b	$18,$0a,$18,$11,$18
	dc.b	$00,$07,$18,$1a,$28

	comment				@
mawarusp17	equ	$
; A                Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$00,$e8
	dc.b	$e8,$0a,$08,$00,$00
	dc.b	$00,$0a,$10,$00,$e8
	dc.b	$00,$0a,$18,$00,$00
					@
;------------------------------------------------------------------------------
	end
