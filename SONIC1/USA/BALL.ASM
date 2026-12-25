	list off
	include	equ.lib
	include macro.lib
	list on

	.public	ball,ballpat
	.extern	actionsub,frameout,speedset,speedset2,sinset,emycol_d
	.extern	fcol,jumpcolchk,atariridesub,pcole

nocolitimer	equ	$30

*	globals	on

;------------------------------------------------------------------------------
ball:
	rts

	comment				@
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ball_move_tbl(pc,d0.w),d1
	jmp	ball_move_tbl(pc,d1.w)
ball_move_tbl:
	dc.w	ballinit-ball_move_tbl
	dc.w	ballmove-ball_move_tbl
	dc.w	balljump-ball_move_tbl
	dc.w	balldie-ball_move_tbl
	dc.w	ballwait-ball_move_tbl
ballinit:
	move.b	#24,sprvs(a0)
	move.b	#12,sprhs(a0)
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	move.b	#word*4,r_no0(a0)
	move.l	#ballpat,patbase(a0)
	move.w	#$43aa,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
*	move.b	#$81,colino(a0)
*	move.b	#0,mstno(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#1,pattimm(a0)
	bsr.w	ballpatchg
?end:
	rts
ballwait:
	move.w	#($30+22)/2,d1
	move.w	#$30/2,d2
	move.w	#$18,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	btst.b	#cd_push,cddat(a0)
	bne.b	?move
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcs.b	?end
?move:
*	bclr.b	#cd_push,cddat(a0)
*	bclr.b	#cd_push,cddat(a1)
*	addq.b	#word,r_no0(a0)
	move.b	#word*1,r_no0(a0)
	move.w	#$0080,mspeed(a0)
?end:
	bsr.w	ballpatchg
	bsr.w	actionsub
	bra.w	ballfoutchk
ballmove:
	btst.b	#cd_jump,cddat(a0)
	bne.w	balljump
	bsr.w	ballpatchg
	bsr.w	speedsub
	bsr.w	speedset2
*	tst.w	playerwk+nocolitimer
*	bne.w	?jump
	move.w	#($30+22)/2,d1
	move.w	#$30/2,d2
	move.w	#$18,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
*	btst.b	#cd_push,cddat(a0)
*	beq.b	?jump
*	bclr.b	#cd_push,cddat(a0)
*	bclr.b	#cd_push,cddat(a1)
*	move.w	xposi(a1),d0
*	move.w	xposi(a0),d1
*	tst.w	mspeed(a0)
*	beq.b	?jump
*	bmi.b	?left
*	exg	d0,d1
*?left:
*	cmp.w	d0,d1
*	bcs.b	?jump
*	move.l	a0,-(sp)
*	exg	a0,a1
*	bsr.w	pcole
*	move.l	(sp)+,a0
?jump:
	jsr	fcol
	cmpi.w	#$20,xposi(a0)
	bcc.b	?jump1
*	neg.w	mspeed(a0)
	move.w	#$0020,xposi(a0)
	move.w	#$0400,mspeed(a0)
?jump1:
	btst.b	#cd_jump,cddat(a0)
	beq.b	?jump2
*	addq.b	#word,r_no0(a0)
	move.w	#-$400,yspeed(a0)
?jump2:
	bsr.w	actionsub
	bra.w	ballfoutchk

balljump:
	bsr.w	ballpatchg
	bsr.w	speedset2
	move.w	#($30+22)/2,d1
	move.w	#$30/2,d2
	move.w	#$18,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
*	cmpi.b	#word,r_no0(a0)
*	bne.b	?jump0
*	move.b	#word*2,r_no0(a0)
*?jump0:
	jsr	jumpcolchk

	btst.b	#cd_jump,cddat(a0)
	beq.b	?jump2
	move.w	yspeed(a0),d0
	add.w	#$0028,d0
	move.w	d0,yspeed(a0)
	bra.b	?jump3
?jump2:
*	move.w	#0,yspeed(a0)
	nop
*	subq.b	#word,r_no0(a0)
?jump3:
	bsr.w	actionsub
	bra.w	ballfoutchk

ballpatchg:
	tst.b	patno(a0)
	beq.b	?jump
	move.b	#0,patno(a0)
	rts
?jump:
	move.b	mspeed(a0),d0
	beq.b	?jump4
	bmi.b	?jump5
	subq.b	#1,pattim(a0)
	bpl.b	?jump4
	neg.b	d0
	addq.b	#8,d0
	bcs.b	?jump2
	moveq	#0,d0
?jump2:
*	add.b	d0,d0
	move.b	d0,pattim(a0)
	move.b	pattimm(a0),d0
	addq.b	#1,d0
	cmpi.b	#4,d0
	bne.b	?jump3
	moveq	#1,d0
?jump3:
	move.b	d0,pattimm(a0)
?jump4:
	move.b	pattimm(a0),patno(a0)
	rts
?jump5:
	subq.b	#1,pattim(a0)
	bpl.b	?jump4
	addq.b	#8,d0
	bcs.b	?jump6
	moveq	#0,d0
?jump6:
*	add.b	d0,d0
	move.b	d0,pattim(a0)
	move.b	pattimm(a0),d0
	subq.b	#1,d0
	bne.b	?jump7
	moveq	#3,d0
?jump7:
	move.b	d0,pattimm(a0)
	bra.b	?jump4

ballfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts
balldie:
ballerase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
speedsub:
	move.b	direc(a0),d0
	bsr.w	sinset
	move.w	d0,d2
	muls	#$38,d2			*#$002a,d2
	asr.l	#8,d2
	add.w	d2,mspeed(a0)
	muls	mspeed(a0),d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	mspeed(a0),d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	rts
					@
	comment				@
	tst.w	mspeed(a0)
*	beq.b	?jump3
	bmi.b	?jump2
	tst.w	d2
	beq.b	?jump3
	add.w	d2,mspeed(a0)
*	bcs.b	?jump3
*	bset.b	#cd_jump,cddat(a0)
	bra.b	?jump3
?jump2:
	add.w	d2,mspeed(a0)
*	bcc.b	?jump3
*	bset.b	#cd_jump,cddat(a0)
?jump3:
	muls	mspeed(a0),d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	mspeed(a0),d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	rts
					@
;------------------------------------------------------------------------------
ballpat:
	dc.w	ballsp0-ballpat
	dc.w	ballsp1-ballpat
	dc.w	ballsp2-ballpat
	dc.w	ballsp3-ballpat

ballsp0	equ	$
; Q0               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04+$02

; TERI             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f0,$04,$00,$24,$f0
	dc.b	$f8,$04,$10,$24,$f0
; Q0               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$e8,$0a,$00,$00,$e8
	dc.b	$e8,$0a,$08,$00,$00
	dc.b	$00,$0a,$10,$00,$e8
	dc.b	$00,$0a,$18,$00,$00

ballsp1	equ	$
; Q1               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$09,$e8
	dc.b	$e8,$0a,$08,$09,$00
	dc.b	$00,$0a,$10,$09,$e8
	dc.b	$00,$0a,$18,$09,$00

ballsp2	equ	$
; Q2               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$12,$e8
	dc.b	$e8,$0a,$00,$1b,$00
	dc.b	$00,$0a,$18,$1b,$e8
	dc.b	$00,$0a,$18,$12,$00

ballsp3	equ	$
; Q3               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$08,$1b,$e8
	dc.b	$e8,$0a,$08,$12,$00
	dc.b	$00,$0a,$10,$12,$e8
	dc.b	$00,$0a,$10,$1b,$00

;------------------------------------------------------------------------------
	end


;------------------------------------------------------------------------------
ball:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ball_move_tbl(pc,d0.w),d1
	jmp	ball_move_tbl(pc,d1.w)
ball_move_tbl:
	dc.w	ballinit-ball_move_tbl
	dc.w	ballmove-ball_move_tbl
	dc.w	balljump-ball_move_tbl
	dc.w	balldie-ball_move_tbl
	dc.w	ballerase-ball_move_tbl
ballinit:
	addq.b	#word,r_no0(a0)
	move.b	#24,sprvs(a0)
	move.b	#12,sprhs(a0)
	move.l	#ballpat,patbase(a0)
	move.w	#$43aa,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#1,colino(a0)
	move.b	#0,mstno(a0)
	move.w	#$0400,mspeed(a0)
*	move.w	#$30/2*$100+$30/2,sprhsize(a0)
	move.b	#$30/2,sprhsize(a0)
	addq.b	#word,r_no0(a0)
	bra.b	balljump
ballmove:
	bsr.w	ballpatchg
	bsr.w	speedsub
	bsr.w	speedset2
	jsr	fcol
	bsr.w	actionsub

	cmpi.w	#$20,xposi(a0)
	bcc.b	?jump1
*	neg.w	mspeed(a0)
	move.w	#$0020,xposi(a0)
	move.w	#$0400,mspeed(a0)
?jump1:
	btst.b	#cd_jump,cddat(a0)
	beq.b	?jump2
	addq.b	#word,r_no0(a0)
	move.w	#-$400,yspeed(a0)
?jump2:
	rts

balljump:
	bsr.w	ballpatchg
	bsr.w	speedset2
	jsr	jumpcolchk
	bsr.w	actionsub

	btst.b	#cd_jump,cddat(a0)
	beq.b	?jump2
	move.w	yspeed(a0),d0
	add.w	#$0028,d0
	move.w	d0,yspeed(a0)
	rts
?jump2:
*	move.w	#0,yspeed(a0)
	subq.b	#word,r_no0(a0)
	rts
ballpatchg:
	tst.b	patno(a0)
	beq.b	?jump
	move.b	#0,patno(a0)
	rts
?jump:
	move.b	mspeed(a0),d0
	bmi.b	?jump5
	subq.b	#1,pattim(a0)
	bpl.b	?jump4
	neg.b	d0
	addq.b	#8,d0
	bcs.b	?jump2
	moveq	#0,d0
?jump2:
*	add.b	d0,d0
	move.b	d0,pattim(a0)
	move.b	pattimm(a0),d0
	addq.b	#1,d0
	cmpi.b	#4,d0
	bne.b	?jump3
	moveq	#1,d0
?jump3:
	move.b	d0,pattimm(a0)
?jump4:
	move.b	pattimm(a0),patno(a0)
	rts
?jump5:
	subq.b	#1,pattim(a0)
	bpl.b	?jump4
	addq.b	#8,d0
	bcs.b	?jump6
	moveq	#0,d0
?jump6:
*	add.b	d0,d0
	move.b	d0,pattim(a0)
	move.b	pattimm(a0),d0
	subq.b	#1,d0
	bne.b	?jump7
	moveq	#3,d0
?jump7:
	move.b	d0,pattimm(a0)
	bra.b	?jump4

balldie:
ballerase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
speedsub:
	move.b	direc(a0),d0
	bsr.w	sinset
	move.w	d0,d2
	muls	#$002a,d2
	asr.l	#8,d2
	tst.w	mspeed(a0)
*	beq.b	?jump3
	bmi.b	?jump2
	tst.w	d2
	beq.b	?jump3
	add.w	d2,mspeed(a0)
*	bcs.b	?jump3
*	bset.b	#cd_jump,cddat(a0)
	bra.b	?jump3
?jump2:
	add.w	d2,mspeed(a0)
*	bcc.b	?jump3
*	bset.b	#cd_jump,cddat(a0)
?jump3:
	muls	mspeed(a0),d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	mspeed(a0),d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
ball:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ball_move_tbl(pc,d0.w),d1
	jmp	ball_move_tbl(pc,d1.w)
ball_move_tbl:
	dc.w	ballinit-ball_move_tbl
	dc.w	ballmove-ball_move_tbl
	dc.w	balldie-ball_move_tbl
ballinit:
	move.b	#24,sprvs(a0)
	move.b	#12,sprhs(a0)
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no0(a0)
	move.l	#ballpat,patbase(a0)
	move.w	#$43aa,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
*	move.b	#$01,colino(a0)
?end:
	rts
ballmove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	ballmove_tbl(pc,d0.w),d1
	jsr	ballmove_tbl(pc,d1.w)
	bsr.w	actionsub

	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	bmi.w	balldie
*	cmpi.w	#$280,d0
*	bhi.w	balldie
	rts
ballmove_tbl:
	dc.w	ball_0-ballmove_tbl
	dc.w	ball_1-ballmove_tbl
	dc.w	ball_2-ballmove_tbl
ball_0:	;wait
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcs.b	?end
	cmpi.w	#$20,d0
	bcc.b	?end
	addq.b	#word,r_no1(a0)
	move.b	#1,mstno(a0)
	move.w	#$400,xspeed(a0)
?end:
	rts

ball_1:	;move
	bsr.w	ballpatchg
	bsr.w	speedsub
	bsr.w	speedset2
	jsr	emycol_d
	cmpi.w	#-8,d1
	blt.b	?jump2
	cmpi.w	#12,d1
	bge.b	?jump2
	add.w	d1,yposi(a0)
	rts
?jump2:
	addq.b	#word,r_no1(a0)
*	bset.b	#0,ball_flag(a0)
*	beq.b	?jump3
	move.w	#-$400,yspeed(a0)
*?jump3:
	rts
ball_2:	;jump
	bsr.w	ballpatchg
	bsr.w	speedset2
	addi.w	#$28,yspeed(a0)
	tst.w	yspeed(a0)
	bmi.b	?end
	jsr	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	subq.b	#word,r_no1(a0)
	move.w	#0,yspeed(a0)
?end:
	rts

balldie:
	bra.w	frameout
;------------------------------------------------------------------------------
ballpat:
	dc.w	ballsp00-ballpat
	dc.w	ballsp01-ballpat
	dc.w	ballsp02-ballpat
	dc.w	ballsp03-ballpat

ballsp00	equ	$
; XX               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$00,$e8
	dc.b	$e8,$0a,$00,$09,$00
	dc.b	$00,$0a,$00,$12,$e8
	dc.b	$00,$0a,$00,$1b,$00

ballsp01	equ	$
; Q1               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$24,$e8
	dc.b	$e8,$0a,$00,$2d,$00
	dc.b	$00,$0a,$18,$2d,$e8
	dc.b	$00,$0a,$18,$24,$00

ballsp02	equ	$
; Q2               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$36,$e8
	dc.b	$e8,$0a,$00,$3f,$00
	dc.b	$00,$0a,$18,$3f,$e8
	dc.b	$00,$0a,$18,$36,$00

ballsp03	equ	$
; Q3               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$48,$e8
	dc.b	$e8,$0a,$00,$51,$00
	dc.b	$00,$0a,$18,$51,$e8
	dc.b	$00,$0a,$18,$48,$00

;------------------------------------------------------------------------------

