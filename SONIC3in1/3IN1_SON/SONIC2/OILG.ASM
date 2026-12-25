;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	oilg
	xref	frameout,frameout2,speedset2,sinset,ridechksub2,dualmodesub
	xref	actionsub,actwkchk,atariridesub,playdieset

yposi_m		equ	$30
rideon_time	equ	$38
rideon_time2	equ	$3a

;------------------------------------------------------------------------------
oilg:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	oilg_move_tbl(pc,d0.w),d1
	jmp	oilg_move_tbl(pc,d1.w)
oilg_move_tbl:
	dc.w	oilginit-oilg_move_tbl
	dc.w	oilgmove-oilg_move_tbl
oilginit:
	addq.b	#word,r_no0(a0)
	move.w	#$758,yposi(a0)
*	move.w	#$2d8,yposi(a0)
*	move.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$30,rideon_time(a0)
	bset.b	#7,cddat(a0)		;sonic don't balance pattern change
oilgmove:
	tst.w	editmode
	bne.w	?end
	lea	playerwk,a1
	moveq	#$08,d1
	move.b	cddat(a0),d0
	and.b	d1,d0
	bne.b	?rideon
	cmpi.b	#$30,rideon_time(a0)
	beq.b	?jump
	addq.b	#1,rideon_time(a0)
	bra.b	?jump
?rideon:
	tst.b	rideon_time(a0)
	beq.b	?die
	subq.b	#1,rideon_time(a0)
?jump:
	moveq	#64/2,d1
	moveq	#0,d3
	move.b	rideon_time(a0),d3
	moveq	#cd_rideon,d6
	move.w	xposi(a1),d4
	move.w	d4,xposi(a0)
	jsr	ridechksub2	;@@@	bsr.w	ridechksub2

	lea	playerwk2,a1
	moveq	#$10,d1
	move.b	cddat(a0),d0
	and.b	d1,d0
	bne.b	?rideon2
	cmpi.b	#$30,rideon_time2(a0)
	beq.b	?jump2
	addq.b	#1,rideon_time2(a0)
	bra.b	?jump2
?rideon2:
	tst.b	rideon_time2(a0)
	beq.b	?die
	subq.b	#1,rideon_time2(a0)
?jump2:
	moveq	#64/2,d1
	moveq	#0,d3
	move.b	rideon_time2(a0),d3
	moveq	#cd_rideon2,d6
	move.w	xposi(a1),d4
	move.w	d4,xposi(a0)
	jsr	ridechksub2	;@@@	bsr.w	ridechksub2
	rts
?die:
	not.b	d1
	and.b	d1,cddat(a0)

	move.l	a0,-(sp)
	move.l	a0,a2
	movea.l	a1,a0
	jsr	playdieset	;@@@	bsr.w	playdieset
	movea.l	(sp)+,a0
?end:
	rts

	ifnz	0
oilgposiset:
	move.b	rideon_time(a0),d0
*	bsr.w	sinset
*	move.w	#$0400,d1
*	muls	d1,d0
*	swap	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts
	endif
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
