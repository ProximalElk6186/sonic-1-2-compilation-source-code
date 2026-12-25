	list off
	include	equ.lib
	include macro.lib
	list on

	.public	fetama,fetamapat
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk

yposi_m		equ	$38
xposi_m		equ	$3a
length		equ	$3c
fetama_flag	equ	$3d
dirspeed	equ	$3e

*	globals	on

;------------------------------------------------------------------------------
fetama:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fetama_move_tbl(pc,d0.w),d1
	jmp	fetama_move_tbl(pc,d1.w)
fetama_move_tbl:
	dc.w	fetamainit-fetama_move_tbl
	dc.w	fetamamove-fetama_move_tbl
fetamainit:
	addq.b	#word,r_no0(a0)
	move.l	#fetamapat,patbase(a0)
	move.w	#$0396,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$80+6,colino(a0)
	move.b	userflag(a0),d1
	andi.b	#$f0,d1
	ext.w	d1
	asl.w	#3,d1
	move.w	d1,dirspeed(a0)
	move.b	cddat(a0),d0
	ror.b	#2,d0
	andi.b	#$c0,d0
	move.b	d0,direc(a0)
	move.b	#$50,length(a0)
fetamamove:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	fetamakindtbl(pc,d0.w),d1
	jsr	fetamakindtbl(pc,d1.w)
fetamafoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
fetamakindtbl:
	dc.w	fetama_stop-fetamakindtbl	;0
	dc.w	fetama_lr6-fetamakindtbl	;1
	dc.w	fetama_ud6-fetamakindtbl	;2
	dc.w	fetama_rol-fetamakindtbl	;3
fetama_stop:
	rts
fetama_lr6:
	move.w	#$60,d1
	moveq	#0,d0
	move.b	sysdirec3,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	rts
fetama_ud6:
	move.w	#$60,d1
	moveq	#0,d0
	move.b	sysdirec3,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	#$80,d0
?jump:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
	rts
fetama_rol:
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
	move.b	direc(a0),d0
	jsr	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3
	moveq	#0,d4
	move.b	length(a0),d4
	move.l	d4,d5
	muls	d0,d4
	asr.l	#8,d4
	muls	d1,d5
	asr.l	#8,d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d4,yposi(a0)
	move.w	d5,xposi(a0)
	rts
;------------------------------------------------------------------------------
fetamapat:
	dc.w	fetamasp0-fetamapat
	dc.w	fetamasp1-fetamapat
	dc.w	fetamasp2-fetamapat

fetamasp0	equ	$
; FE_TAMA          Ｈサイズ 048 Ｖサイズ 048
	dc.b	$05

	dc.b	$e8,$04,$00,$00,$f8
	dc.b	$f0,$0f,$00,$02,$f0
	dc.b	$f8,$01,$00,$12,$e8
	dc.b	$f8,$01,$00,$14,$10
	dc.b	$10,$04,$00,$16,$f8

fetamasp1	equ	$
; WA               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$20,$f8

fetamasp2	equ	$
; NEMOTO           Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0d,$00,$18,$f0
	dc.b	$e8,$0d,$10,$18,$f0

;------------------------------------------------------------------------------
	end
