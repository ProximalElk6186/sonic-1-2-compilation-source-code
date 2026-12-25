;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bwall,bwallpat
	xref	frameout,frameout2,speedset2,dualmodesub,atariridesub2
	xref	actionsub,atariridesub,patchg,soundset,atariridesub3,atariridesub_t2

*	globals	on

speed_m		equ	$30

direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer
;------------------------------------------------------------------------------
;userflag	nnnnabjs
;------------------------------------------------------------------------------
bwall:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bwall_move_tbl(pc,d0.w),d1
	jmp	bwall_move_tbl(pc,d1.w)
bwall_move_tbl:
	dc.w	bwallinit-bwall_move_tbl
	dc.w	bwallmove-bwall_move_tbl
bwallinit:
	addq.b	#word,r_no0(a0)
	move.l	#bwallpat,patbase(a0)
	move.w	#$8680,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	#$80/2,sprvsize(a0)
	move.b	userflag(a0),d0
	lsr.b	#4,d0
	andi.b	#$07,d0
	move.b	d0,patno(a0)
	beq.b	?jump
	move.b	#$100/2,sprvsize(a0)
?jump:
bwallmove:
	move.w	#($10+22)/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
*	btst.b	#cd_push,cddat(a0)
*	beq.b	?jump2
	cmpi.b	#1,d4
	bne.b	?jump2
	btst.b	#cd_jump,cddat(a1)
	beq.b	?jump2
	move.b	cddat(a0),d1
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcs.b	?jump
	eor.b	#1,d1
?jump:
	andi.b	#1,d1
	bne.b	?jump2
	bsr.b	bwallsub
?jump2:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
*	btst.b	#cd_push2,cddat(a0)
*	beq.b	?jump4
	cmpi.b	#1,d4
	bne.b	?jump4
	btst.b	#cd_jump,cddat(a1)
	beq.b	?jump4
	move.b	cddat(a0),d1
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcs.b	?jump3
	eor.b	#1,d1
?jump3:
	andi.b	#1,d1
	bne.b	?jump4
	bsr.b	bwallsub
?jump4:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
*	tst.w	editmode
*	beq.b	?jump5
*	bsr.w	actionsub
*?jump5:
	rts
frameout_:			;@@@
	jmp	frameout	;@@@
bwallsub:
	cmpi.b	#word*2,r_no0(a1)
	bcs.b	?jump
	rts
?jump:
	move.w	speed_m(a0),xspeed(a1)
	move.w	#-$800,xspeed(a1)
	move.w	#-$800,yspeed(a1)
	bset.b	#cd_right,cddat(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump2
	bclr.b	#cd_right,cddat(a1)
	neg.w	xspeed(a1)
?jump2:
	move.w	#1*15,falltimer(a1)
	move.w	xspeed(a1),mspeed(a1)

	btst.b	#cd_ball,cddat(a1)
	bne.b	?jump3
	move.b	#0,mstno(a1)
?jump3:
	move.b	userflag(a0),d0
	bpl.b	?jump4
	move.w	#0,yspeed(a1)
?jump4:
	btst	#0,d0	;@@@	btst.b	#0,d0
	beq.b	?jump33
	move.w	#1,mspeed(a1)
	move.b	#1,direc+1(a1)
	move.b	#0,mstno(a1)
	move.b	#2-1,direccnt(a1)
	move.b	#8,direcspd(a1)
	btst	#1,d0	;@@@	btst.b	#1,d0
	bne.b	?jump30
	move.b	#4-1,direccnt(a1)
?jump30:
	btst.b	#cd_right,cddat(a1)
	beq.b	?jump33
	neg.b	direc+1(a1)
	neg.w	mspeed(a1)
?jump33:
	andi.b	#$0c,d0
	cmpi.b	#$04,d0
	bne.b	?jump5
*a coli
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
?jump5:
	cmpi.b	#$08,d0
	bne.b	?jump6
*b coli
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump6:
*	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push2,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	move.w	#$cc,d0
	jmp	soundset

;------------------------------------------------------------------------------
bwallpat:
	dc.w	bwallsp00-bwallpat
	dc.w	bwallsp01-bwallpat
bwallsp00:
	dc.b	00,$02
	spno	$c0,$05,$0034,$f8
	spno	$30,$05,$0034,$f8
bwallsp01:
	dc.b	00,$02
	spno	$80,$05,$0034,$f8
	spno	$70,$05,$0034,$f8

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
