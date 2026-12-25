	list off
	include	equ.lib
	include macro.lib
	list on

	.public	tekyu
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk

yposi_m		equ	$38
xposi_m		equ	$3a
length		equ	$3c
tekyu_flag	equ	$3d
dirspeed	equ	$3e
tekyusuu	equ	$29

*	globals	on

;------------------------------------------------------------------------------
tekyu:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tekyu_move_tbl(pc,d0.w),d1
	jmp	tekyu_move_tbl(pc,d1.w)
tekyu_move_tbl:
	dc.w	tekyuinit-tekyu_move_tbl
	dc.w	tekyumove-tekyu_move_tbl
	dc.w	tekyumove2-tekyu_move_tbl
tekyuinit:
	addq.b	#word,r_no0(a0)
	move.l	#tekyupat,patbase(a0)
	move.w	#$03ba,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$80+24,colino(a0)
	cmpi.b	#1,stageno
	bne.b	?jump
	move.b	#$00,colino(a0)
	move.w	#$0310,sproffset(a0)
	move.l	#tetsukyupat,patbase(a0)
?jump:
	move.b	userflag(a0),d1
	andi.b	#$f0,d1
	ext.w	d1
	asl.w	#3,d1
	move.w	d1,dirspeed(a0)
	move.b	cddat(a0),d0
	ror.b	#2,d0
	andi.b	#$c0,d0
	move.b	d0,direc(a0)

	lea	tekyusuu(a0),a2
	move.b	userflag(a0),d1
	andi.w	#$07,d1
	move.b	#0,(a2)+
	move.w	d1,d3
	lsl.w	#4,d3
	move.b	d3,length(a0)
	subq.w	#1,d1
	bcs.b	?end
	btst.b	#3,userflag(a0)
	beq.b	?loop
	subq.w	#1,d1
	bcs.b	?end
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.b	#1,tekyusuu(a0)
	move.w	a1,d5
	subi.w	#actwk.and.$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+

	move.b	#word*2,r_no0(a1)
	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	sprpri(a0),sprpri(a1)
	move.b	sprhsize(a0),sprhsize(a1)
	move.b	colino(a0),colino(a1)
	subi.b	#$10,d3
	move.b	d3,length(a1)
	cmpi.b	#1,stageno
	bne.b	?jump2
	tst.b	d3
	bne.b	?jump2
	move.b	#2,patno(a1)
?jump2:
	dbra	d1,?loop
?worknai:
?end:
	move.w	a0,d5
	subi.w	#actwk.and.$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
	cmpi.b	#1,stageno
	bne.b	?jump3
	move.b	#$80+11,colino(a0)
	move.b	#1,patno(a0)
?jump3:
tekyumove:
	bsr.w	tekyuposiset
	bra.w	tekyufoutchk
tekyuposiset:
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
	move.b	direc(a0),d0
*	btst.b	#cd_right,cddat(a0)
*	beq.b	?jump
*	neg.b	d0
*?jump:
tekyuposiset2:
	jsr	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3
	lea	tekyusuu(a0),a2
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

tekyufoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	bra.w	actionsub
?frameout:
	moveq	#0,d2
	lea	tekyusuu(a0),a2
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
tekyumove2:
	bra.w	actionsub
;------------------------------------------------------------------------------
tekyupat:
	dc.w	tekyusp0-tekyupat

tekyusp0	equ	$
; TEKYU            Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

tetsukyupat:
	dc.w	tetsukyusp0-tetsukyupat
	dc.w	tetsukyusp1-tetsukyupat
	dc.w	tetsukyusp2-tetsukyupat
tetsukyusp0	equ	$
; WA               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

tetsukyusp1	equ	$
; TETSUKYU         Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$04,$f0

tetsukyusp2	equ	$
; MANNAKA          Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$14,$f8

;------------------------------------------------------------------------------
	end
