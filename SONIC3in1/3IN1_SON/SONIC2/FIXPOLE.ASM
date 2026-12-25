;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	fixpole
	xref	frameoutchkn,speedset2
	xref	actionsub,atariridesub,soundset,dualmodesub

tsukamaruflag	equ	$30	;4:

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
fixpole:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fixpole_move_tbl(pc,d0.w),d1
	jmp	fixpole_move_tbl(pc,d1.w)
fixpole_move_tbl:
	dc.w	fixpoleinit-fixpole_move_tbl
	dc.w	fixpolemove-fixpole_move_tbl
fixpoleinit:
	addq.b	#word,r_no0(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
fixpolemove:
	lea	tsukamaruflag(a0),a2
	lea	playerwk,a1
	move.w	swdata1+0,d0
	bsr.b	?sub
	lea	playerwk2,a1
	addq.w	#1,a2
	move.w	swdata2+0,d0
	bsr.b	?sub
	jmp	frameoutchkn	;@@@	bra.w	frameoutchkn
?sub:
	tst.b	(a2)
	beq.b	?jump4
	andi.b	#$70,d0
	beq.w	?end
	clr.b	playerflag(a1)
	clr.b	(a2)
	move.b	#18,2(a2)		;wait 0?3 sec
	andi.w	#$0f00,d0
	beq.b	?jump00
	move.b	#60,2(a2)		;wait 1?0 sec
?jump00:
	move.w	#-$300,yspeed(a1)
	bra.w	?end
?jump4:
	tst.b	2(a2)
	beq.b	?jump3
	subq.b	#1,2(a2)
	bne.w	?end
?jump3:
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addi.w	#$18,d0
	cmpi.w	#$30,d0
	bcc.w	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	cmpi.w	#$10,d1
	bcc.w	?end

	tst.b	playerflag(a1)
	bmi.b	?end
	cmpi.b	#word*3,r_no0(a1)	*playerwk+r_no0
	bcc.b	?end
	tst.w	editmode
	bne.b	?end

	clr.w	xspeed(a1)
	clr.w	yspeed(a1)
	clr.w	mspeed(a1)
*	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#20,mstno(a1)
	move.b	#1,playerflag(a1)
	move.b	#1,(a2)
?end:
	rts

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
