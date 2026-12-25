	list off
	include	equ.lib
	include macro.lib
	list on

	.public	switch2,switch2pat
	.extern	frameout,frameout2,speedset2
	.extern	actionsub,atariridesub,soundset

*	globals	on

;------------------------------------------------------------------------------
switch2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	switch2_move_tbl(pc,d0.w),d1
	jmp	switch2_move_tbl(pc,d1.w)
switch2_move_tbl:
	dc.w	switch2init-switch2_move_tbl
	dc.w	switch2move-switch2_move_tbl
switch2init:
	addq.b	#word,r_no0(a0)
	move.l	#switch2pat,patbase(a0)
	move.w	#$4513,sproffset(a0)
	cmpi.b	#3-1,stageno
	beq.b	?jump
	move.w	#$0513,sproffset(a0)
?jump:
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	addq.w	#3,yposi(a0)
switch2move:
	tst.b	actflg(a0)
	bpl.b	?end
	move.w	#($20+22)/2,d1
	move.w	#10/2,d2
	move.w	#$05,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	bclr.b	#0,patno(a0)
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lea	switchflag,a3
	lea	(a3,d0.w),a3
	moveq	#0,d3
	btst.b	#6,userflag(a0)
	beq.b	?jump0
	moveq	#7,d3
?jump0:
	tst.b	userflag(a0)
	bpl.b	?jump
	bsr.w	boxcol
	bne.b	?jump1
?jump:
	tst.b	r_no1(a0)		*乗ったかどうかのチェック
	bne.b	?jump1
	bclr.b	d3,(a3)
	bra.b	?jump4
?jump1:
	tst.b	(a3)
	bne.b	?jump2
	move.w	#$cd,d0
	jsr	soundset
?jump2:
	bset.b	d3,(a3)
	bset.b	#0,patno(a0)
?jump4:
	btst.b	#5,userflag(a0)
	beq.b	?end
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#8-1,pattim(a0)
	bchg.b	#1,patno(a0)
?end:
	bsr.w	actionsub
switch2foutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	rts
?frameout:
	bsr.w	frameout
	rts

;------------------------------------------------------------------------------
boxcol:
	move.w	d3,-(sp)
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	subi.w	#$10,d2
	subi.w	#$08,d3
	move.w	#$20,d4
	move.w	#$10,d5
	lea	actwk20,a1
	move.w	#96-1,d6
?loop:
	tst.b	actflg(a1)
	bpl.b	?jump
	cmpi.b	#box_act,(a1)
	beq.b	?jump2
?jump:
	lea	actwide(a1),a1
	dbra	d6,?loop
?hazure:
	move.w	(sp)+,d3
	moveq	#0,d0
	rts

?colitbl:
	dc.b	$20/2,$20/2			;1: box

?jump2:
	moveq	#1,d0
	andi.w	#$3f,d0
	add.w	d0,d0
	lea	?colitbl-2(pc,d0.w),a2
	move.b	(a2)+,d1
	ext.w	d1
	move.w	xposi(a1),d0
	sub.w	d1,d0
	sub.w	d2,d0
	bcc.b	?jump3
	add.w	d1,d1
	add.w	d1,d0
	bcs.b	?jump4
	bra.b	?jump
?jump3:
	cmp.w	d4,d0
	bhi.b	?jump
?jump4:
	move.b	(a2)+,d1
	ext.w	d1
	move.w	yposi(a1),d0
	sub.w	d1,d0
	sub.w	d3,d0
	bcc.b	?jump5
	add.w	d1,d1
	add.w	d1,d0
	bcs.b	?atari
	bra.b	?jump
?jump5:
	cmp.w	d5,d0
	bhi.b	?jump
?atari:
	move.w	(sp)+,d3
	moveq	#1,d0
	rts

;------------------------------------------------------------------------------
switch2pat:
	dc.w	switch2sp0-switch2pat
	dc.w	switch2sp1-switch2pat
	dc.w	switch2sp2-switch2pat
	dc.w	switch2sp1-switch2pat

switch2sp0	equ	$
; SWICH_1          Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$00,$f0
	dc.b	$f5,$05,$08,$00,$00

switch2sp1	equ	$
; SWICH_2          Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$04,$f0
	dc.b	$f5,$05,$08,$04,$00

switch2sp2	equ	$
; S03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$ff,$fc,$f0
	dc.b	$f5,$05,$07,$fc,$00

	dc.b	$f8,$05,$00,$00,$f8

;------------------------------------------------------------------------------
	end
