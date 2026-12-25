;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	ele0c,ele0cpat
	xref	frameoutchk,frameout2,speedset2
	xref	actionsub,ridechksubr,soundset,dualmodesub

xposi_m		equ	$30
yposi_m		equ	$32
ele0cflag	equ	$34
;------------------------------------------------------------------------------
ele0c:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ele0c_move_tbl(pc,d0.w),d1
	jmp	ele0c_move_tbl(pc,d1.w)
ele0c_move_tbl:
	dc.w	ele0cinit-ele0c_move_tbl
	dc.w	ele0cmove-ele0c_move_tbl
ele0cinit:
	addq.b	#word,r_no0(a0)
	move.l	#ele0cpat,patbase(a0)
	move.w	#$4384,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	#$8000,yposi+2(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#3-1,d0
	sub.w	d0,yposi(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	ele0cmove
	add.w	d0,d0
	add.w	d0,yposi(a0)
ele0cmove:
	jsr	speedset2	;@@@	bsr.w	speedset2
	move.w	ele0cflag(a0),d0
	move.w	ele0ckindtbl(pc,d0.w),d1
	jsr	ele0ckindtbl(pc,d1.w)
	cmpi.w	#6,ele0cflag(a0)
	bcc.b	?jump

	move.w	#$20/2,d1
	move.w	#$09,d3
	move.w	xposi(a0),d4
	jsr	ridechksubr	;@@@	bsr.w	ridechksubr
?jump:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
ele0ckindtbl:
	dc.w	ele0c_wt-ele0ckindtbl	;0
	dc.w	ele0c_ud-ele0ckindtbl	;2
	dc.w	ele0c_wt2-ele0ckindtbl	;4
	dc.w	ele0c_ud2-ele0ckindtbl	;6
ele0c_wt:
	move.b	cddat(a0),d0
	andi.w	#$18,d0
	beq.b	?jump
	move.w	#$d6,d0
	jsr	soundset
	addq.w	#word,ele0cflag(a0)
?jump:
	rts
ele0c_ud:
	moveq	#8,d1
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump
	neg.w	d1
?jump:
	add.w	d1,yspeed(a0)

	bne.b	?end
	addq.w	#word,ele0cflag(a0)
	move.w	d0,yposi(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#3-1,d0
	sub.w	d0,yposi(a0)
	btst.b	#cd_right,cddat(a0)
	bne.b	?end
	add.w	d0,d0
	add.w	d0,yposi(a0)
?end:
	rts
ele0c_wt2:
	move.b	cddat(a0),d0
	andi.w	#$18,d0
	bne.b	?jump
	move.w	#$d6,d0
	jsr	soundset
	addq.w	#word,ele0cflag(a0)
?jump:
	rts
ele0c_ud2:
	moveq	#8,d1
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump
	neg.w	d1
?jump:
	add.w	d1,yspeed(a0)
	bne.b	?end
	clr.w	ele0cflag(a0)
	move.w	d0,yposi(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#3-1,d0
	sub.w	d0,yposi(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?end
	add.w	d0,d0
	add.w	d0,yposi(a0)
?end:
	rts
;------------------------------------------------------------------------------
ele0cpat:
	dc.w	ele0csp00-ele0cpat

ele0csp00:
; ELE              Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$0000,$f0
	spno	$f8,$05,$0800,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
