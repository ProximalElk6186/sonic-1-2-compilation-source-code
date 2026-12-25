	list off
	include	equ.lib
	include macro.lib
	list on

	.public	dai3,dai3pat
	.extern	actionsub,frameout,patchg,speedset2,soundset
	.extern	emycol_d,emycol_u,sinset
	.extern	speedset,actwkchk,rideonset,ridechk,atariridesub

yposi_m		equ	$30
yposi_mm	equ	$32
xposi_m		equ	$34
dai3timer	equ	$36
dai3flag	equ	$38
moveoffset	equ	$3a
switchno	equ	$3c
rideon_time	equ	$3e
dai3atariflag	equ	$3f

*	globals	on
;------------------------------------------------------------------------------
dai3:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	dai3_move_tbl(pc,d0.w),d1
	jmp	dai3_move_tbl(pc,d1.w)
dai3_move_tbl:
	dc.w	dai3init-dai3_move_tbl
	dc.w	dai3move-dai3_move_tbl
dai3inittbl:
	dc.b	$20/2,$20/2	;0:
	dc.b	$40/2,$18/2	;1:
	dc.b	$20/2,$20/2	;2:
	dc.b	$20/2,$20/2	;3:
*x000xxxx patno
*0xxxx000 move kind
dai3init:
	addq.b	#word,r_no0(a0)
	move.l	#dai3pat,patbase(a0)
	move.w	#$43e6,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.w	#$0e,d0
	lea	dai3inittbl(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2),sprvsize(a0)
	lsr.w	#1,d0
	move.b	d0,patno(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	userflag(a0),d0
	andi.b	#$0f,d0
	beq.b	?end
	cmpi.b	#7,d0
	beq.b	?end
	move.b	#1,dai3flag(a0)
?end:
dai3move:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#15,d0
	add.w	d0,d0
	move.w	dai3kindtbl(pc,d0.w),d1
	jsr	dai3kindtbl(pc,d1.w)
	move.w	(sp)+,d4
	tst.b	actflg(a0)
	bpl.b	?jump
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	bsr.w	atariridesub
	move.b	d4,dai3atariflag(a0)
	bsr.w	dai3sub
?jump:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
dai3kindtbl:
	dc.w	dai3_stop-dai3kindtbl	;0
	dc.w	dai3_wt-dai3kindtbl	;1
	dc.w	dai3_dm-dai3kindtbl	;2
	dc.w	dai3_wt-dai3kindtbl	;3
	dc.w	dai3_um-dai3kindtbl	;4
	dc.w	dai3_tc-dai3kindtbl	;5
	dc.w	dai3_dm-dai3kindtbl	;6
	dc.w	dai3_water-dai3kindtbl	;7
dai3_stop:
	rts
dai3_wt:
	tst.w	dai3timer(a0)
	bne.b	?jump2
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?end
	move.w	#30,dai3timer(a0)
?end:
	rts
?jump2:
	subq.w	#1,dai3timer(a0)
	bne.b	?end
	addq.b	#1,userflag(a0)
	clr.b	dai3flag(a0)
	rts
dai3_dm:
	bsr.w	speedset2
	addi.w	#$0008,yspeed(a0)
	bsr.w	emycol_d
	tst.w	d1
	bpl.w	?jump
	addq.w	#1,d1
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	clr.b	userflag(a0)
?jump:
	rts
dai3_um:
	bsr.w	speedset2
	subi.w	#$0008,yspeed(a0)
	bsr.w	emycol_u
	tst.w	d1
	bpl.w	?jump
	sub.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	clr.b	userflag(a0)
?jump:
	rts
dai3_tc:
	cmpi.b	#1,dai3atariflag(a0)
	bne.b	?end
*	btst.b	#cd_push,cddat(a0)
*	beq.b	?end
	addq.b	#1,userflag(a0)
	clr.b	dai3flag(a0)
?end:
	rts
dai3_water:
	move.w	waterposi,d0		*$000~$800
	sub.w	yposi(a0),d0
	beq.b	?end
	bcc.b	?nowater
?water:
*$200-$202
	cmpi.w	#-2,d0
	bge.b	?jump
	moveq	#-2,d0
?jump:
	add.w	d0,yposi(a0)
	bsr.w	emycol_u
	tst.w	d1
	bpl.w	?jump2
	sub.w	d1,yposi(a0)
?jump2:
	rts
?nowater:
*$200-$1fe
	cmpi.w	#2,d0
	ble.b	?jump3
	moveq	#2,d0
?jump3:
	add.w	d0,yposi(a0)
	bsr.w	emycol_d
	tst.w	d1
	bpl.w	?jump4
	addq.w	#1,d1
	add.w	d1,yposi(a0)
?jump4:
?end:
	rts

;------------------------------------------------------------------------------
dai3sub:
	tst.b	dai3flag(a0)
	beq.b	?end
	btst.b	#cd_rideon,cddat(a0)
	bne.b	?jump2
	tst.b	rideon_time(a0)
	beq.b	?end
	subq.b	#4,rideon_time(a0)
	bra.b	?jump3
?jump2:
	cmpi.b	#$40,rideon_time(a0)
	beq.b	?end
	addq.b	#4,rideon_time(a0)
?jump3:
	move.b	rideon_time(a0),d0
	jsr	sinset
	move.w	#$0400,d1
	muls	d1,d0
	swap	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
?end:
	rts
;------------------------------------------------------------------------------
dai3pat:
	dc.w	dai3sp0-dai3pat
	dc.w	dai3sp1-dai3pat
	dc.w	dai3sp2-dai3pat
	dc.w	dai3sp3-dai3pat
dai3sp0	equ	$
; YUKAB            Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$00,$f0

dai3sp1	equ	$
; UKABUIWA         Ｈサイズ 064 Ｖサイズ 024
	dc.b	$02

	dc.b	$f4,$0e,$00,$69,$e0
	dc.b	$f4,$0e,$00,$75,$00

dai3sp2	equ	$
; UKUISHI          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01
*$43e6-$0500
	dc.b	$f0,$0f,$01,$1a,$f0

dai3sp3	equ	$
; IWA              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01
*$43e6-$01e0
	dc.b	$f0,$0f,$fd,$fa,$f0

;------------------------------------------------------------------------------
	end
