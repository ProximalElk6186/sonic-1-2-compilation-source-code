	list off
	include	equ.lib
	include macro.lib
	list on

	.public	pedal,pedalpat
	.extern	frameout,frameout2,speedset2,sinset,emycol_r
	.extern	actionsub,actwkchk,rideonchk,ridechk,rideplayset
*	.extern	rideonchk_h,rideplayset2

yposi_m		equ	$30
xposi_m		equ	$32
length		equ	$34
lenspeed	equ	$38
lenflag		equ	$3a
length_m	equ	$3c

*	globals	on

;------------------------------------------------------------------------------
pedal:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	pedal_move_tbl(pc,d0.w),d1
	jsr	pedal_move_tbl(pc,d1.w)
pedalfoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
pedal_move_tbl:
	dc.w	pedalinit-pedal_move_tbl
	dc.w	pedalmove-pedal_move_tbl
	dc.w	pedalride-pedal_move_tbl
pedalinit:
	addq.b	#word,r_no0(a0)
	move.l	#pedalpat,patbase(a0)
*	move.w	#$4480,sproffset(a0)
	move.w	#$4000,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
pedalmove:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
*	move.w	#$10,d3
*	jsr	rideonchk_h
	jsr	rideonchk
	bra.w	pedalkind
pedalride:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	ridechk
	move.w	xposi(a0),-(sp)
	bsr.w	pedalkind
	move.w	(sp)+,d2
*	move.w	#$10+1,d3
*	jmp	rideplayset2
	jmp	rideplayset
pedalkind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0c,d0
	lsr.w	#1,d0
*	add.w	d0,d0
	move.w	pedalkindtbl(pc,d0.w),d1
	jmp	pedalkindtbl(pc,d1.w)
pedalkindtbl:
	dc.w	pedal_l-pedalkindtbl		;0
	dc.w	pedal_r-pedalkindtbl		;4
pedal_l:
	move.b	sysdirec8,d1
	subi.b	#$50,d1
	ext.w	d1
	move.b	sysdirec9,d2
	subi.b	#$50,d2
	ext.w	d2
	btst.b	#0,userflag(a0)
	beq.b	?jump
	neg.w	d1
	neg.w	d2
?jump:
	btst.b	#1,userflag(a0)
	beq.b	?jump2
	neg.w	d1
	exg	d1,d2
?jump2:
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	add.w	yposi_m(a0),d2
	move.w	d2,yposi(a0)
	rts
pedal_r:
	move.b	sysdirec8,d1
	subi.b	#$50,d1
	ext.w	d1
	move.b	sysdirec9,d2
	subi.b	#$50,d2
	ext.w	d2
	btst.b	#0,userflag(a0)
	beq.b	?jump
	neg.w	d1
	neg.w	d2
?jump:
	btst.b	#1,userflag(a0)
	beq.b	?jump2
	neg.w	d1
	exg	d1,d2
?jump2:
	neg.w	d1
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	add.w	yposi_m(a0),d2
	move.w	d2,yposi(a0)
	rts

;------------------------------------------------------------------------------
pedalpat:
	dc.w	pedalsp0-pedalpat
pedalsp0	equ	$
; MAWARU           Ｈサイズ 048 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$09,$00,$51,$e8
	dc.b	$f8,$09,$08,$51,$00

; R_L              Ｈサイズ 032 Ｖサイズ 032
*	dc.b	$02

*	dc.b	$f0,$0f,$00,$31,$e0
*	dc.b	$f0,$0f,$00,$31,$00

;------------------------------------------------------------------------------
	end
