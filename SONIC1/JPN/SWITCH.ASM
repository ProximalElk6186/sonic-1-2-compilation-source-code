	list off
	include	equ.lib
	include macro.lib
	list on

	.public	switch
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk,rideonchk_h,ridechk,rideplayset2

yposi_m		equ	$30
*	globals	on

;------------------------------------------------------------------------------
switch:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	switch_move_tbl(pc,d0.w),d1
	jmp	switch_move_tbl(pc,d1.w)
switch_move_tbl:
	dc.w	switchinit-switch_move_tbl
	dc.w	switchmove-switch_move_tbl
	dc.w	switchdie-switch_move_tbl
switchinit:
	addq.b	#word,r_no0(a0)
	move.l	#switchpat,patbase(a0)
	move.w	#$4000,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#5,sprpri(a0)
switchmove:
	move.w	yposi_m(a0),yposi(a0)
	move.w	#$20/2,d1			*ride on length
	bsr.w	contactchk
	beq.b	?jump
	addq.w	#2,yposi(a0)
	moveq	#1,d0
	move.w	d0,switchflag
?jump:
	bsr.w	actionsub
switchfoutchk:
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
switchdie:
	bsr.w	frameout
	rts

contactchk:
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	?end
	add.w	d1,d1
	cmp.w	d1,d0
	bcc.b	?end
	move.w	yposi(a1),d2
	move.b	sprvs(a1),d1
	ext.w	d1
	add.w	d2,d1
	move.w	yposi(a0),d0
	sub.w	#$10,d0
	sub.w	d1,d0
	bhi.b	?end
	cmpi.w	#-$10,d0
	bcs.b	?end
	moveq	#-1,d0
	rts
?end:
	moveq	#0,d0
	rts

;------------------------------------------------------------------------------
switchpat:
	dc.w	switchsp0-switchpat

switchsp0	equ	$
; SWICH            Ｈサイズ 032 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$07,$00,$54,$f0
	dc.b	$08,$05,$00,$5c,$f0
	dc.b	$e8,$07,$00,$54,$00
	dc.b	$08,$05,$00,$5c,$00

;------------------------------------------------------------------------------
	end
