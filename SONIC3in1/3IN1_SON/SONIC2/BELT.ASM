;;;	addsym
 ;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	belt
	xref	frameoutchkn,speedset2,sinset
	xref	actionsub,actwkchk,dualmodesub

dirspeed	equ	$36
colisize	equ	$38
beltflag	equ	$3a
ycolsize	equ	$3c

fcolflag	equ	$38		;1: foot colition flag

*	globals	on

;------------------------------------------------------------------------------
belt:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	belt_move_tbl(pc,d0.w),d1
	jmp	belt_move_tbl(pc,d1.w)
belt_move_tbl:
	dc.w	beltinit-belt_move_tbl
	dc.w	beltmove-belt_move_tbl
beltinit:
	addq.b	#word,r_no0(a0)
	move.w	#$30,ycolsize(a0)
	move.b	userflag(a0),d0
	bpl.b	?jump0
	move.w	#$70,ycolsize(a0)
?jump0:
	andi.b	#$7f,d0
	lsl.b	#4,d0
	move.b	d0,colisize(a0)
	move.w	#2,dirspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	dirspeed(a0)
?jump:
beltmove:
	lea	playerwk,a1
	bsr.b	beltsub
	lea	playerwk2,a1
	bsr.b	beltsub
	jmp	frameoutchkn	;@@@	bra.w	frameoutchkn
beltsub:
*$6d0-$6ad=$023
	moveq	#0,d2
	move.b	colisize(a0),d2
	move.w	d2,d3
	add.w	d3,d3
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d2,d0
	cmp.w	d3,d0
	bcc.b	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	move.w	ycolsize(a0),d0
	add.w	d0,d1
	cmp.w	d0,d1
	bcc.b	?end
	btst.b	#cd_walk,cddat(a1)
	bne.b	?end
	move.w	dirspeed(a0),d0
	add.w	d0,xposi(a1)
?end:
	rts
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
