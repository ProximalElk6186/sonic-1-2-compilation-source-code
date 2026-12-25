	list off
	include	equ.lib
	include macro.lib
	list on

	.public	buranko,rideplayset,rideplayset2
	.public	burankoposiset,burankoposiset2,burankopat
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk,rideonchk_h,ridechk,ballpat,fetamapat

yposi_m		equ	$38
xposi_m		equ	$3a
length		equ	$3c
buranko_flag	equ	$3d
dirspeed	equ	$3e
kusarisuu	equ	userflag

*	globals	on

;------------------------------------------------------------------------------
buranko:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	buranko_move_tbl(pc,d0.w),d1
	jmp	buranko_move_tbl(pc,d1.w)
buranko_move_tbl:
	dc.w	burankoinit-buranko_move_tbl
	dc.w	burankomove-buranko_move_tbl
	dc.w	burankoride-buranko_move_tbl
	dc.w	burankodie-buranko_move_tbl
	dc.w	burankoerase-buranko_move_tbl
	dc.w	burankomove2-buranko_move_tbl
	dc.w	burankomove3-buranko_move_tbl
burankoinit:
	addq.b	#word,r_no0(a0)
	move.l	#burankopat,patbase(a0)
	move.w	#$4380,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#$10/2,sprvsize(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	xposi(a0),xposi_m(a0)
	cmpi.b	#4-1,stageno
	bne.b	?jump00
	move.l	#burancopat,patbase(a0)
	move.w	#$43dc,sproffset(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#$20/2,sprvsize(a0)
	move.b	#$80+25,colino(a0)
?jump00:
	cmpi.b	#6-1,stageno
	bne.b	?jump01
	move.l	#fetamapat,patbase(a0)
	move.w	#$0391,sproffset(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#$30/2,sprvsize(a0)
	move.b	#$80+06,colino(a0)
	move.b	#word*6,r_no0(a0)
?jump01:
	move.b	actno(a0),d4
	moveq	#0,d1
	lea	kusarisuu(a0),a2
	move.b	(a2),d1
	move.w	d1,-(sp)
	andi.w	#$0f,d1
	move.b	#0,(a2)+
	move.w	d1,d3
	lsl.w	#4,d3
	addi.b	#$08,d3
	move.b	d3,length(a0)
	subi.b	#$08,d3
	tst.b	patno(a0)
	beq.b	?jump1
	addi.b	#$08,d3
	subq.w	#1,d1
?jump1:
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.b	#1,kusarisuu(a0)
	move.w	a1,d5
	subi.w	#actwk.and.$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
	move.b	#word*5,r_no0(a1)
	move.b	d4,actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	bclr.b	#6,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#1,patno(a1)
	move.b	d3,length(a1)
	subi.b	#$10,d3
	bcc.b	?jump
	move.b	#2,patno(a1)
	move.b	#3,sprpri(a1)
	bset.b	#6,sproffset(a1)
*	move.w	#$4380,sproffset(a1)
?jump:
	dbra	d1,?loop
?end:
?worknai:
	move.w	a0,d5
	subi.w	#actwk.and.$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
	move.w	#$4080,direc(a0)
	move.w	#-$200,dirspeed(a0)

	move.w	(sp)+,d1
	btst.l	#4,d1
*	btst.b	#4,kusarisuu(a0)
	beq.b	?jump0
	move.l	#ballpat,patbase(a0)
	move.w	#$43aa,sproffset(a0)
	move.b	#1,patno(a0)
	move.b	#2,sprpri(a0)
	move.b	#$81,colino(a0)
*	andi.b	#$0f,kusarisuu(a0)
?jump0:
	cmpi.b	#6-1,stageno
	beq.b	burankomove3
burankomove:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	moveq	#0,d3
	move.b	sprvsize(a0),d3
	bsr.w	rideonchk_h
burankomove3:
	bsr.w	burankoposiset1
	bsr.w	actionsub
	bra.w	burankofoutchk

burankoride:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	bsr.w	ridechk
	move.w	xposi(a0),-(sp)
	bsr.w	burankoposiset1
	move.w	(sp)+,d2
	moveq	#0,d3
	move.b	sprvsize(a0),d3
	addq.b	#1,d3
	bsr.w	rideplayset2
	bsr.w	actionsub
	bra.w	burankofoutchk
	rts

rideplayset2:
	lea	playerwk,a1
	move.w	yposi(a0),d0
	sub.w	d3,d0
	bra.b	rideplayset3
rideplayset:
	lea	playerwk,a1
	move.w	yposi(a0),d0
	subi.w	#8+1,d0
rideplayset3:
	tst.b	playerflag
	bmi.b	?end
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?end
	tst.w	editmode
	bne.b	?end
	moveq	#0,d1
	move.b	sprvs(a1),d1
	sub.w	d1,d0
	move.w	d0,yposi(a1)
	sub.w	xposi(a0),d2
	sub.w	d2,xposi(a1)
?end:
	rts

burankoposiset1:
	move.b	sysdirec6,d0
	move.w	#$80,d1
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	bra.b	burankoposiset2
burankoposiset:
	tst.b	buranko_flag(a0)
	bne.b	?jump
	move.w	dirspeed(a0),d0
	addi.w	#$0008,d0
	move.w	d0,dirspeed(a0)
	add.w	d0,direc(a0)
	cmpi.w	#$200,d0
	bne.b	?jump2
*	cmpi.b	#$40,direc(a0)
*	bcs.b	?jump2
	move.b	#1,buranko_flag(a0)
	bra.b	?jump2
?jump:
	move.w	dirspeed(a0),d0
	subi.w	#$0008,d0
	move.w	d0,dirspeed(a0)
	add.w	d0,direc(a0)
	cmpi.w	#-$200,d0
	bne.b	?jump2
*	cmpi.b	#$40,direc(a0)
*	bcc.b	?jump2
	move.b	#0,buranko_flag(a0)
?jump2:
	move.b	direc(a0),d0
burankoposiset2:
	bsr.w	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3
	lea	kusarisuu(a0),a2
	moveq	#0,d6
	move.b	(a2)+,d6
?loop:
	moveq	#0,d4
	move.b	(a2)+,d4
	lsl.w	#6,d4
	addi.l	#actwk,d4
	movea.l	d4,a1
	moveq	#0,d4
	move.b	length(a1),d4
	move.l	d4,d5
	muls	d0,d4
	asr.l	#8,d4
	muls	d1,d5
	asr.l	#8,d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d4,yposi(a1)
	move.w	d5,xposi(a1)
	dbra	d6,?loop
?end:
	rts

burankofoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	rts
?frameout:
	moveq	#0,d2
	lea	kusarisuu(a0),a2
	move.b	(a2)+,d2
?loop:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a1
	bsr.w	frameout2
	dbra	d2,?loop
?end:
	rts

burankodie:
burankoerase:
	bsr.w	frameout
	rts
burankomove2:
	bra.w	actionsub
;------------------------------------------------------------------------------
burankopat:
	dc.w	burankosp-burankopat
	dc.w	burankosp2-burankopat
	dc.w	burankosp3-burankopat

burankosp	equ	$
; BURANKO          Ｈサイズ 048 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$09,$00,$04,$e8
	dc.b	$f8,$09,$00,$04,$00

burankosp2	equ	$
; WA               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

burankosp3	equ	$
; MARU             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$0a,$f8

;------------------------------------------------------------------------------
burancopat:
	dc.w	burancosp-burancopat
	dc.w	burancosp2-burancopat
	dc.w	burancosp3-burancopat

burancosp	equ	$
; BRANCO           Ｈサイズ 096 Ｖサイズ 048
	dc.b	$08

	dc.b	$e8+8,$0f,$00,$04,$e0
	dc.b	$e8+8,$0f,$08,$04,$00
	dc.b	$e8+8,$05,$00,$14,$d0
	dc.b	$e8+8,$05,$08,$14,$20
	dc.b	$08+8,$04,$00,$18,$e0
	dc.b	$08+8,$04,$08,$18,$10
	dc.b	$08+8,$01,$00,$1a,$f8
	dc.b	$08+8,$01,$08,$1a,$00

burancosp2	equ	$
; WA               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$40,$00,$f8

burancosp3	equ	$
; MANMAKA          Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$1c,$f8

;------------------------------------------------------------------------------
	end
