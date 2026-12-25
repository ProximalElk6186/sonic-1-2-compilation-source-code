;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	switch,switchpat
	xref	frameoutchk,speedset2
	xref	actionsub,atariridesub,soundset,dualmodesub

;------------------------------------------------------------------------------
switch:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	switch_move_tbl(pc,d0.w),d1
	jmp	switch_move_tbl(pc,d1.w)
switch_move_tbl:
	dc.w	switchinit-switch_move_tbl
	dc.w	switchmove-switch_move_tbl
switchinit:
	addq.b	#word,r_no0(a0)
	move.l	#switchpat,patbase(a0)
	move.w	#$0424,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	addq.w	#4,yposi(a0)
switchmove:
	tst.b	actflg(a0)
	bpl.b	?end
	move.w	#($20+22)/2,d1
	move.w	#08/2,d2
	move.w	#$05,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	move.b	#0,patno(a0)
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lea	switchflag,a3
	lea	(a3,d0.w),a3
	moveq	#0,d3
	btst.b	#6,userflag(a0)
	beq.b	?jump0
	moveq	#7,d3
?jump0:
*	tst.b	userflag(a0)
*	bpl.b	?jump
*	bsr.w	boxcol
*	bne.b	?jump1
?jump:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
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
	move.b	#1,patno(a0)
?jump4:
?end:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

;------------------------------------------------------------------------------
	ifnz	0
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
	endif
;------------------------------------------------------------------------------
switchpat:
	dc.w	switchsp00-switchpat
	dc.w	switchsp01-switchpat
	dc.w	switchsp02-switchpat	;edit you
switchsp00:
; SWICH1           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f4,$0d,$0000,$f0

switchsp01:
; SWICH2           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f4,$0d,$0008,$f0

switchsp02:
; SWICH1           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0000,$f0


	ifnz	0
switchpat:
	dc.w	switchsp0-switchpat
	dc.w	switchsp1-switchpat
	dc.w	switchsp2-switchpat
	dc.w	switchsp1-switchpat

switchsp0:
; SWICH_1          Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$02

	spno	$f5,$05,$0000,$f0
	spno	$f5,$05,$0800,$00

switchsp1:
; SWICH_2          Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$02

	spno	$f5,$05,$0004,$f0
	spno	$f5,$05,$0804,$00

switchsp2:
; S03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$02

	spno	$f5,$05,$fffc,$f0
	spno	$f5,$05,$07fc,$00

	spno	$f8,$05,$0000,$f8
	endif
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
