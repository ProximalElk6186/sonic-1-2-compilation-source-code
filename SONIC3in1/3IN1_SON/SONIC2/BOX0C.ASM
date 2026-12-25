;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	box0c,box0cpat
	xref	frameoutchkx,frameout2,speedset2
	xref	actionsub,atariridesub,soundset,dualmodesub

xposi_m		equ	$30
yposi_m		equ	$32
;------------------------------------------------------------------------------
box0c:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	box0c_move_tbl(pc,d0.w),d1
	jmp	box0c_move_tbl(pc,d1.w)
box0c_move_tbl:
	dc.w	box0cinit-box0c_move_tbl
	dc.w	box0cmove-box0c_move_tbl
box0cinit:
	addq.b	#word,r_no0(a0)
	move.l	#box0cpat,patbase(a0)
	move.w	#$436c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	#$8000,xposi+2(a0)
	move.w	#$8000,yposi+2(a0)
	tst.b	userflag(a0)
	bne.b	?updown
?leftright:
	subi.w	#12*8,xposi(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	box0cmove
	addi.w	#12*8*2,xposi(a0)
	bra.b	box0cmove
?updown:
	subi.w	#12*8,yposi(a0)
	btst.b	#cd_up,cddat(a0)
	beq.b	box0cmove
	addi.w	#12*8*2,yposi(a0)
*	bra.b	box0cmove
box0cmove:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.w	box0ckindtbl(pc,d0.w),d1
	jsr	box0ckindtbl(pc,d1.w)
	jsr	speedset2	;@@@	bsr.w	speedset2
	move.w	#($40+22)/2,d1
	move.w	#$40/2,d2
	move.w	#$21,d3
	move.w	(sp)+,d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx
box0ckindtbl:
	dc.w	box0c_lr-box0ckindtbl	;0
	dc.w	box0c_ud-box0ckindtbl	;1
box0c_lr:
	moveq	#4,d1
	move.w	xposi_m(a0),d0
	cmp.w	xposi(a0),d0
	bhi.b	?jump
	neg.w	d1
?jump:
	add.w	d1,xspeed(a0)
	rts
box0c_ud:
	moveq	#4,d1
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bhi.b	?jump
	neg.w	d1
?jump:
	add.w	d1,yspeed(a0)
	rts
;------------------------------------------------------------------------------
box0cpat:
	dc.w	box0csp00-box0cpat
box0csp00:
; BOX              Hsize 064 Vsize 064
	dc.b	$00,$04

	spno	$e0,$0f,$0000,$e0
	spno	$e0,$0f,$0800,$00
	spno	$00,$0f,$1000,$e0
	spno	$00,$0f,$1800,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
