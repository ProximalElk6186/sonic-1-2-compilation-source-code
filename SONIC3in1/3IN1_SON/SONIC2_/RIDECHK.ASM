;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	atariridechk,atariridesub,atariridesub0,atariridesub2
	xdef	rideplayset,rideplayset2,rideplayset_t,atariridesub_t
	xdef	atariridesub3,atariridechk2
	xdef	atariridesub_t2,atariridesub_s,atariridesub_ts

	xdef	rideonchk,rideonchk_t,rideonchk_h
	xdef	rideonset,ridechksub,ridechksub2,rideonchk2,ridechksub_t
	xdef	ridechksub_h,ridechksubr

	xdef	fcolridechk

	xref	playdieset,jumpcolsub,jumpcolsub2,plycol_d2

rideactwkno	equ	$3d		;1: ride action work no

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
; d1 = x length
; d2 = y length
; d3 = y offset
; d4 = xposi

atariridesub:
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	atariridesub0
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	tst.b	actflg(a1)
	bpl.w	atariridesube
*	moveq	#cd_rideon2,d6
	addq.b	#1,d6
atariridesub0:
	btst.b	d6,cddat(a0)
	beq.w	atariridechk
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	d4,d2
	bsr.w	rideplayset2
	moveq	#0,d4
atariridesube:
	rts

;------------------------------------------------------------------------------
atariridesub2:
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	atariridesub3
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
*	moveq	#cd_rideon2,d6
	addq.b	#1,d6
atariridesub3:
	btst.b	d6,cddat(a0)
	beq.w	atariridechk2
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	d4,d2
	bsr.w	rideplayset2
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
atariridesub_t:
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	atariridesub_t2
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
*	moveq	#cd_rideon2,d6
	addq.b	#1,d6
atariridesub_t2:
	btst.b	d6,cddat(a0)
	beq.w	atariridechk_t
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	d4,d2
	bsr.w	rideplayset_t
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
atariridesub_ts:
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	atariridesub_ts2
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
*	moveq	#cd_rideon2,d6
	addq.b	#1,d6
atariridesub_ts2:
	btst.b	d6,cddat(a0)
	beq.w	atariridechk_ts
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	d4,d2
	bsr.w	rideplayset_ts
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
atariridesub_s:
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	atariridesub_s2
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
*	moveq	#cd_rideon2,d6
	addq.b	#1,d6
atariridesub_s2:
	btst.b	d6,cddat(a0)
	beq.w	atariridechk_s
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	add.w	d1,d1
	cmp.w	d1,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	yposi(a0),d0
	sub.w	d2,d0
	add.w	d3,d0
	moveq	#0,d1
	move.b	sprvs(a1),d1
	sub.w	d1,d0
	move.w	d0,yposi(a1)
	sub.w	xposi(a0),d4
	sub.w	d4,xposi(a1)
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
atariridechk_s:
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	atariridechk_e
	move.w	d1,d4
	add.w	d4,d4
	cmp.w	d4,d0
	bhi.w	atariridechk_e
	move.w	yposi(a0),d5
	add.w	d3,d5
	move.b	sprvs(a1),d3
	ext.w	d3
	add.w	d3,d2	*
	move.w	yposi(a1),d3
	sub.w	d5,d3
	addq.w	#4,d3
	add.w	d2,d3	*
	bmi.w	atariridechk_e
	move.w	d2,d4
	add.w	d4,d4
	cmp.w	d4,d3
	bcc.w	atariridechk_e
	bra.w	atari_ridechk

atariridechk_t:
*	tst.b	actflg(a0)
*	bpl.w	atariridechk_e

	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	atariridechk_e
	move.w	d1,d3
	add.w	d3,d3
	cmp.w	d3,d0
	bhi.w	atariridechk_e
	move.w	d0,d5
	btst.b	#af_lrrev,actflg(a0)
	beq.s	.jump
	not.w	d5
	add.w	d3,d5
.jump:
	lsr.w	#1,d5
	move.b	(a2,d5.w),d3
	sub.b	(a2),d3
	ext.w	d3
	move.w	yposi(a0),d5
	sub.w	d3,d5

	move.b	sprvs(a1),d3
	ext.w	d3
	add.w	d3,d2	*
	move.w	yposi(a1),d3
	sub.w	d5,d3
	addq.w	#4,d3
	add.w	d2,d3	*
	bmi.w	atariridechk_e
	move.w	d2,d4
	add.w	d4,d4
	cmp.w	d4,d3
	bcc.w	atariridechk_e
	bra.w	atari_ridechk

atariridechk_ts:
*	tst.b	actflg(a0)
*	bpl.w	atariridechk_e

	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	atariridechk_e
	move.w	d1,d3
	add.w	d3,d3
	cmp.w	d3,d0
	bhi.w	atariridechk_e
	move.w	d0,d5
	btst.b	#af_lrrev,actflg(a0)
	beq.s	.jump
	not.w	d5
	add.w	d3,d5
.jump:
	andi.w	#$fffe,d5
	move.b	0(a2,d5.w),d3
	move.b	1(a2,d5.w),d2
	ext.w	d2
	ext.w	d3
	move.w	yposi(a0),d5
	sub.w	d3,d5

	move.w	yposi(a1),d3
	sub.w	d5,d3
	move.b	sprvs(a1),d5
	ext.w	d5
	add.w	d5,d3
	addq.w	#4,d3
	bmi.w	atariridechk_e
	add.w	d5,d2
	move.w	d2,d4
	add.w	d5,d4
	cmp.w	d4,d3
	bcc.w	atariridechk_e
	bra.w	atari_ridechk

atariridechk:
	tst.b	actflg(a0)
	bpl.w	atariridechk_e
atariridechk2:
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	atariridechk_e
	move.w	d1,d3
	add.w	d3,d3
	cmp.w	d3,d0
	bhi.w	atariridechk_e

	move.b	sprvs(a1),d3
	ext.w	d3
	add.w	d3,d2
	move.w	yposi(a1),d3
	sub.w	yposi(a0),d3
	addq.w	#4,d3
	add.w	d2,d3
	bmi.w	atariridechk_e
	andi.w	#$7ff,d3
	move.w	d2,d4
	add.w	d4,d4
	cmp.w	d4,d3
	bcc.w	atariridechk_e
atari_ridechk:
	tst.b	playerflag(a1)
	bmi.w	atariridechk_e
	cmpi.b	#word*3,r_no0(a1)	*playerwk+r_no0
	bcc.w	atariridechk_e3
	tst.w	editmode
	bne.w	atariridechk_e3
*atari
	move.w	d0,d5
	cmp.w	d0,d1
	bcc.s	.jump1
	add.w	d1,d1
	sub.w	d1,d0
	move.w	d0,d5
	neg.w	d5
.jump1:
	move.w	d3,d1
	cmp.w	d3,d2
	bcc.s	.jump2
	subq.w	#4,d3
	sub.w	d4,d3
	move.w	d3,d1
	neg.w	d1
.jump2:
	cmp.w	d1,d5
	bhi.w	atari_y
atari_x:
	cmpi.w	#4,d1
	bls.s	.jump6
	tst.w	d0
	beq.s	.jump5
	bmi.s	.jump3
	tst.w	xspeed(a1)
	bmi.s	.jump5
	bra.s	.jump4
.jump3:
	tst.w	xspeed(a1)
	bpl.s	.jump5
.jump4:
	move.w	#0,mspeed(a1)
	move.w	#0,xspeed(a1)
.jump5:
	sub.w	d0,xposi(a1)
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump6
	move.l	d6,d4
	addq.b	#2,d4
	bset.b	d4,cddat(a0)
	bset.b	#cd_push,cddat(a1)

	move.w	d6,d4
	addi.b	#16-3,d4
	bset.l	d4,d6
	moveq	#1,d4
	rts
.jump6:
	bsr.s	atariridechk_e2
	move.w	d6,d4
	addi.b	#16-3,d4
	bset.l	d4,d6
	moveq	#1,d4
	rts
atariridechk_e:
	move.l	d6,d4
	addq.b	#2,d4
	btst.b	d4,cddat(a0)
	beq.s	atariridechk_e3
	cmpi.b	#$02,mstno(a1)
	beq.s	.jump
	move.w	#$0001,mstno(a1)
.jump:
atariridechk_e2:
	move.l	d6,d4
	addq.b	#2,d4
	bclr.b	d4,cddat(a0)
	bclr.b	#cd_push,cddat(a1)		;7/2 am3:05 y.naka
atariridechk_e3:
	moveq	#0,d4
	rts
atari_y:
	tst.w	d3
	bmi.s	.jump2
	cmpi.w	#$10,d3
	bcs.s	.rideon
	cmpi.b	#bane_act,(a0)			;9/24 Y.Naka
	bne.s	atariridechk_e			;9/24 Y.Naka
	cmpi.w	#$14,d3				;9/24 Y.Naka
	bcs.s	.rideon				;9/24 Y.Naka
	bra.s	atariridechk_e
.jump2:
	tst.w	yspeed(a1)
	beq.s	.playdie
	bpl.s	.y_atari2
	tst.w	d3
	bpl.s	.y_atari2
.jump3:
	sub.w	d3,yposi(a1)
	move.w	#0,yspeed(a1)
.y_atari2:
	move.w	d6,d4
	addi.b	#18-3,d4
	bset.l	d4,d6
	moveq	#-2,d4
	rts
.playdie:
	btst.b	#cd_jump,cddat(a1)
	bne.s	.y_atari2
	move.w	d0,d4
	bpl.s	.jump4
	neg.w	d4
.jump4:
	cmpi.w	#$10,d4
	bcs.w	atari_x

	move.l	a0,-(sp)
	movea.l	a1,a0
	jsr	playdieset
	move.l	(sp)+,a0

	move.w	d6,d4
	addi.b	#18-3,d4
	bset.l	d4,d6
	moveq	#-2,d4
	rts
.rideon:
	subq.w	#4,d3
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	move.w	d1,d2
	add.w	d2,d2
	add.w	xposi(a1),d1
	sub.w	xposi(a0),d1
	bmi.s	.end
	cmp.w	d2,d1
	bcc.s	.end
	tst.w	yspeed(a1)
	bmi.s	.end
	sub.w	d3,yposi(a1)
	subq.w	#1,yposi(a1)
	bsr.w	rideonset

	move.w	d6,d4
	addi.b	#20-3,d4
	bset.l	d4,d6
	moveq	#-1,d4
	rts
.end:
	moveq	#0,d4
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
rideplayset2:
	move.w	yposi(a0),d0
	sub.w	d3,d0
	bra.s	rideplayset3
rideplayset:
	move.w	yposi(a0),d0
	subi.w	#8+1,d0
rideplayset3:
	tst.b	playerflag(a1)
	bmi.s	.end
	cmpi.b	#word*3,r_no0(a1)
	bcc.s	.end
	tst.w	editmode
	bne.s	.end
	moveq	#0,d1
	move.b	sprvs(a1),d1
	sub.w	d1,d0
	move.w	d0,yposi(a1)
	sub.w	xposi(a0),d2
	sub.w	d2,xposi(a1)
.end:
	rts
;------------------------------------------------------------------------------
rideplayset_t:
	btst.b	#cd_rideon,cddat(a1)
	beq.s	rideplayset_e
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	lsr.w	#1,d0
	btst.b	#af_lrrev,actflg(a0)
	beq.s	.jump
	not.w	d0
	add.w	d1,d0
.jump:
rideplayset_t2:
	move.b	(a2,d0.w),d1
	ext.w	d1
	move.w	yposi(a0),d0
	sub.w	d1,d0
	moveq	#0,d1
	move.b	sprvs(a1),d1
	sub.w	d1,d0
	move.w	d0,yposi(a1)
	sub.w	xposi(a0),d2
	sub.w	d2,xposi(a1)
.end:
rideplayset_e:
	rts
rideplayset_ts:
	btst.b	#cd_rideon,cddat(a1)
	beq.s	rideplayset_e
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	btst.b	#af_lrrev,actflg(a0)
	beq.s	.jump
	not.w	d0
	add.w	d1,d0
.jump:
	andi.w	#$fffe,d0
	bra.s	rideplayset_t2

;------------------------------------------------------------------------------
ridechksub:
; d1 = x length
; d2 = y length
; d3 = y offset
; d4 = xposi
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	.sub
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	addq.b	#1,d6
.sub:
ridechksub2:
	btst.b	d6,cddat(a0)
	beq.w	rideonchk
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	d4,d2
	bsr.w	rideplayset2
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
ridechksub_t:
; d1 = x length
; d2 = y length
; d3 = y offset
; d4 = xposi
; a2 = table address
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	.sub
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	addq.b	#1,d6
.sub:
	btst.b	d6,cddat(a0)
	beq.w	rideonchk_t
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	d4,d2
	bsr.w	rideplayset_t
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
ridechksub_h:
; d1 = x length
; d2 = y length
; d3 = y offset
; d4 = xposi
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	.sub
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	addq.b	#1,d6
.sub:
	btst.b	d6,cddat(a0)
	beq.w	rideonchk_h
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	d4,d2
	bsr.w	rideplayset2
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
ridechksubr:
; d1 = x length
; d2 = y length
; d3 = y offset
; d4 = xposi
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.s	.sub
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	addq.b	#1,d6
.sub:
ridechksubr2:
	btst.b	d6,cddat(a0)
	bne.s	.jump0
	btst.b	#cd_rideon,cddat(a1)
	bne.s	.end
	bra.w	rideonchk
.jump0:
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.jump2
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
.end:
	moveq	#0,d4
	rts
.jump2:
	move.w	d4,d2
	bsr.w	rideplayset2
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
rideonchk2:
	tst.w	yspeed(a1)
	bmi.w	rideonchkend
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	rideonchkend
	cmp.w	d2,d0
	bcc.w	rideonchkend
	bra.s	rideonchk1
rideonchk:
	tst.w	yspeed(a1)
	bmi.w	rideonchkend
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	rideonchkend
	add.w	d1,d1
	cmp.w	d1,d0
	bcc.w	rideonchkend
rideonchk1:
	move.w	yposi(a0),d0
	sub.w	d3,d0
rideonchk3:
	move.w	yposi(a1),d2
	move.b	sprvs(a1),d1
	ext.w	d1
	add.w	d2,d1
	addq.w	#4,d1
	sub.w	d1,d0
	bhi.w	rideonchkend
	cmpi.w	#-$10,d0
	bcs.w	rideonchkend
	tst.b	playerflag(a1)
	bmi.w	rideonchkend
	cmpi.b	#word*3,r_no0(a1)
	bcc.w	rideonchkend
	add.w	d0,d2
	addq.w	#4-1,d2
	move.w	d2,yposi(a1)
rideonset:
	btst.b	#cd_rideon,cddat(a1)
	beq.s	.jump
	moveq	#0,d0
	move.b	rideactwkno(a1),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a3
	bclr.b	d6,cddat(a3)
.jump:
	move.w	a0,d0
	subi.w	#actwk&$ffff,d0
	lsr.w	#6,d0
	andi.w	#$007f,d0
	move.b	d0,rideactwkno(a1)
	move.b	#0,direc(a1)
	move.w	#0,yspeed(a1)
	move.w	xspeed(a1),mspeed(a1)
	btst.b	#cd_jump,cddat(a1)
	beq.s	.jump2
	move.l	a0,-(sp)
	movea.l	a1,a0

	move.w	a0,d1
	subi.w	#playerwk&$ffff,d1
	bne.s	.jump0
	cmpi.w	#2,playermode
	beq.s	.jump0
	jsr	jumpcolsub
	bra.s	.jump1
.jump0:
	jsr	jumpcolsub2
.jump1:
	movea.l	(sp)+,a0
.jump2:
	bset.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_jump,cddat(a1)
	bset.b	d6,cddat(a0)
rideonchkend:
	rts

rideonchk_t:
	tst.w	yspeed(a1)
	bmi.w	rideonchkend
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	rideonchkend
	add.w	d1,d1
	cmp.w	d1,d0
	bcc.s	rideonchkend
	btst.b	#af_lrrev,actflg(a0)
	beq.s	.jump
	not.w	d0
	add.w	d1,d0
.jump:
	lsr.w	#1,d0
	move.b	(a2,d0.w),d3
	ext.w	d3
	move.w	yposi(a0),d0
	sub.w	d3,d0
	bra.w	rideonchk3

rideonchk_h:
	tst.w	yspeed(a1)
	bmi.w	rideonchkend
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	rideonchkend
	add.w	d1,d1
	cmp.w	d1,d0
	bcc.w	rideonchkend
	move.w	yposi(a0),d0
	sub.w	d3,d0
	bra.w	rideonchk3

;------------------------------------------------------------------------------
	ifne	0
ridechk:
	move.w	d1,d2
ridechk2:
	add.w	d2,d2
	lea	playerwk,a1
	btst.b	#cd_jump,cddat(a1)
	bne.s	.jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.s	.jump
	cmp.w	d2,d0
	bcs.s	.end
.jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
*	move.b	#word,r_no0(a0)
	bclr.b	#cd_rideon,cddat(a0)
.end:
	rts
	endc
;------------------------------------------------------------------------------
fcolridechk:
	lea	playerwk,a1
	btst.b	#cd_rideon,cddat(a0)
	beq.s	.jump2
	jsr	plycol_d2
	tst.w	d1
	beq.s	.jump
	bpl.s	.jump2
.jump:
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
.jump2:
	lea	playerwk2,a1
	btst.b	#cd_rideon2,cddat(a0)
	beq.s	.jump4
	jsr	plycol_d2
	tst.w	d1
	beq.s	.jump3
	bpl.s	.jump4
.jump3:
	lea	playerwk2,a1
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon2,cddat(a0)
.jump4:
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
