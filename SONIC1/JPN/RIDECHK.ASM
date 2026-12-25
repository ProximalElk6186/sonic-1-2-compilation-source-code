	list off
	include	equ.lib
	include macro.lib
	list on

	.public	atariridechk,atariridechk_t,atariridesub,atariridesub2
	.extern	playdieset,rideonset,ridechk,rideplayset2,jumpcolsub

rideactwkno	equ	$3d		;1: ride action work no

*	globals	on
;------------------------------------------------------------------------------
atariridesub:
	tst.b	r_no1(a0)
	beq.w	atariridechk
	move.w	d1,d2
	add.w	d2,d2
	lea	playerwk,a1
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	?jump
	cmp.w	d2,d0
	bcs.b	?jump2
?jump:
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
?end:
	moveq	#0,d4
	rts
?jump2:
	move.w	d4,d2
	bsr.w	rideplayset2
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
atariridesub2:
	tst.b	r_no1(a0)
	beq.w	atariridechk2
	move.w	d1,d2
	add.w	d2,d2
	lea	playerwk,a1
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	?jump
	cmp.w	d2,d0
	bcs.b	?jump2
?jump:
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
?end:
	moveq	#0,d4
	rts
?jump2:
	move.w	d4,d2
	bsr.w	rideplayset2
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
atariridechk_t:
	lea	playerwk,a1
	tst.b	actflg(a0)
	bpl.w	atariridechk_e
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
	beq.b	?jump
	not.w	d5
	add.w	d3,d5
?jump:
	lsr.w	#1,d5
	moveq	#0,d3
	move.b	(a2,d5.w),d3
	sub.b	(a2),d3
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
*	subq.w	#4,d3
	move.w	d2,d4
	add.w	d4,d4
	cmp.w	d4,d3
	bcc.w	atariridechk_e
	bra.w	atari_ridechk

atariridechk:
	tst.b	actflg(a0)
	bpl.w	atariridechk_e
atariridechk1:
atariridechk2:
	lea	playerwk,a1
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
*	subq.w	#4,d3
	move.w	d2,d4
	add.w	d4,d4
	cmp.w	d4,d3
	bcc.w	atariridechk_e
atari_ridechk:
	tst.b	playerflag
	bmi.w	atariridechk_e
	cmpi.b	#word*3,playerwk+r_no0
	bcc.w	atariridechk_e3
	tst.w	editmode
	bne.w	atariridechk_e3
*atari
	move.w	d0,d5
	cmp.w	d0,d1
	bcc.b	?jump1
	add.w	d1,d1
	sub.w	d1,d0
	move.w	d0,d5
	neg.w	d5
?jump1:
	move.w	d3,d1
	cmp.w	d3,d2
	bcc.b	?jump2
	subq.w	#4,d3
	sub.w	d4,d3
	move.w	d3,d1
	neg.w	d1
?jump2:
	cmp.w	d1,d5
	bhi.w	atari_y
atari_x:
	cmpi.w	#4,d1
	bls.b	?jump6
	tst.w	d0
	beq.b	?jump5
	bmi.b	?jump3
	tst.w	xspeed(a1)
	bmi.b	?jump5
*	btst.b	#cd_right,cddat(a1)
*	bne.b	?jump5
	bra.b	?jump4
?jump3:
	tst.w	xspeed(a1)
	bpl.b	?jump5
*	btst.b	#cd_left,cddat(a1)
*	beq.b	?jump5
?jump4:
	move.w	#0,mspeed(a1)
	move.w	#0,xspeed(a1)
?jump5:
	sub.w	d0,xposi(a1)
*	btst.b	#cd_rideon,cddat(a1)
*	bne.b	?jump55
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump6
*?jump55:
	bset.b	#cd_push,cddat(a1)
	bset.b	#cd_push,cddat(a0)
	moveq	#1,d4
	rts
?jump6:
	bsr.b	atariridechk_e2
	moveq	#1,d4
	rts
atariridechk_e:
	btst.b	#cd_push,cddat(a0)
	beq.b	atariridechk_e3
	move.w	#$0001,mstno(a1)
atariridechk_e2:
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
atariridechk_e3:
	moveq	#0,d4
	rts
atari_y:
	tst.w	d3
	bmi.b	?jump2
	cmpi.w	#$10,d3
	bcs.b	?rideon
	bra.b	atariridechk_e
?jump2:
	tst.w	yspeed(a1)
	beq.b	?playdie
	bpl.b	?y_atari2
	tst.w	d3
	bpl.b	?y_atari2
	sub.w	d3,yposi(a1)
	move.w	#0,yspeed(a1)
*	neg.w	yspeed(a1)
?y_atari2:
	moveq	#-1,d4
	rts
?playdie:
	btst.b	#cd_jump,cddat(a1)
	bne.b	?y_atari2
	move.l	a0,-(sp)
	movea.l	a1,a0
	jsr	playdieset
	move.l	(sp)+,a0
	moveq	#-1,d4
	rts
?rideon:
	subq.w	#4,d3
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
*	addq.w	#4,d1		*4/18 naka
	move.w	d1,d2
	add.w	d2,d2
	add.w	xposi(a1),d1
	sub.w	xposi(a0),d1
*	bmi.w	atari_x
	bmi.b	?end
	cmp.w	d2,d1
*	bcc.w	atari_x
	bcc.b	?end
*èÊÇ¡ÇΩ
	tst.w	yspeed(a1)
	bmi.b	?end
	sub.w	d3,yposi(a1)
	subq.w	#1,yposi(a1)
	bsr.b	rideonset2
	move.b	#word,r_no1(a0)
	bset.b	#cd_rideon,cddat(a0)
	moveq	#-1,d4
	rts
?end:
	moveq	#0,d4
	rts
;------------------------------------------------------------------------------
rideonset2:
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump
	moveq	#0,d0
	move.b	rideactwkno(a1),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a2
	bclr.b	#cd_rideon,cddat(a2)
	clr.b	r_no1(a2)
?jump:
	move.w	a0,d0
	subi.w	#actwk.and.$ffff,d0
	lsr.w	#6,d0
	andi.w	#$007f,d0
	move.b	d0,rideactwkno(a1)
	move.b	#0,direc(a1)
	move.w	#0,yspeed(a1)
*n1/24	asr.w	xspeed(a1)
*4/23	move.w	xspeed(a1),d0
*4/23	asr.w	#2,d0
*4/23	sub.w	d0,xspeed(a1)
	move.w	xspeed(a1),mspeed(a1)
	btst.b	#cd_jump,cddat(a1)
	beq.b	?jump2
	movea.l	a0,-(sp)
	movea.l	a1,a0
	jsr	jumpcolsub
	movea.l	(sp)+,a0
?jump2:
	bset.b	#cd_rideon,cddat(a1)
	bset.b	#cd_rideon,cddat(a0)
	rts
;------------------------------------------------------------------------------
