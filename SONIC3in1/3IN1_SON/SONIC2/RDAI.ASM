;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	rdai,rdaipat
	xref	frameout,frameout2,speedset2,sinset,ridechksub
	xref	actionsub,actwkchk2,soundset,dualmodesub
	xref	buranko0bpat

xposi_m		equ	$30
xposi_l_limit	equ	$32
xposi_r_limit	equ	$34
rdaiflag	equ	$36

actwkadr	equ	$3c
;------------------------------------------------------------------------------
rdai:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	rdai_move_tbl(pc,d0.w),d1
	jmp	rdai_move_tbl(pc,d1.w)
rdai_move_tbl:
	dc.w	rdaiinit-rdai_move_tbl
	dc.w	rdaimove-rdai_move_tbl
	dc.w	rdaimove2-rdai_move_tbl
rdaiinittbl:
	dc.w	(1-1)*$100+($100-$30)/2,-$068,$0000	;$00:
	dc.w	(2-1)*$100+($180-$30)/2,-$0b0,$0040	;$06:
	dc.w	(2-1)*$100+($200-$30)/2,-$080,$0080	;$0c:
	dc.w	(1-1)*$100+($100-$30)/2,$0067,$0000	;$12:
rdaiinit:
	addq.b	#word,r_no0(a0)
	move.l	#rdaipat,patbase(a0)
	move.w	#$e418,sproffset(a0)
	cmpi.b	#$0b,stageno
	bne.b	?jump0
	move.l	#buranko0bpat,patbase(a0)
	move.w	#$0000,sproffset(a0)
?jump0:
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	moveq	#0,d1
	move.b	userflag(a0),d1
	lea	rdaiinittbl(pc,d1.w),a2
	move.b	(a2)+,d1
	movea.l	a0,a1
	bra.b	?jump
?loop:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	move.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
?jump:
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$30/2,sprhsize(a1)
	move.w	xposi(a1),xposi_m(a1)
?worknai:
	dbra	d1,?loop
	move.l	a0,actwkadr(a1)
	move.l	a1,actwkadr(a0)
	cmpi.b	#$0c,userflag(a0)
	bne.b	?jump2
	move.b	#1,rdaiflag(a0)
?jump2:
	moveq	#0,d1
	move.b	(a2)+,d1
	move.w	xposi_m(a0),d0
	sub.w	d1,d0
	move.w	d0,xposi_l_limit(a0)
	move.w	d0,xposi_l_limit(a1)
	add.w	d1,d0
	add.w	d1,d0
	move.w	d0,xposi_r_limit(a0)
	move.w	d0,xposi_r_limit(a1)
	move.w	(a2)+,d0
	add.w	d0,xposi(a0)
	move.w	(a2)+,d0
	add.w	d0,xposi(a1)
rdaimove:
	bsr.b	rdaisub
rdaifoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	jmp	actionsub	;@@@	bra.w	actionsub
?frameoutd:
	move.w	xposi_l_limit(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bls.b	?noframeout
	move.w	xposi_r_limit(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
?noframeout:
	jmp	actionsub
?frameout:
	move.l	actwkadr(a0),a1
	cmpa.l	a0,a1
	beq.b	?frameout1
	jsr	frameout2
?frameout1:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	jmp	frameout
rdaimove2:
	bsr.b	rdaisub
	bsr.b	rdaicol
	jmp	actionsub
rdaisub:
	move.w	xposi(a0),-(sp)
	tst.b	rdaiflag(a0)
	beq.b	?right
?left:
	move.w	xposi(a0),d0
	subq.w	#1,d0
	cmp.w	xposi_l_limit(a0),d0
	bne.b	?left2
	move.b	#0,rdaiflag(a0)
?left2:
	move.w	d0,xposi(a0)
	bra.b	?jump
?right:
	move.w	xposi(a0),d0
	addq.w	#1,d0
	cmp.w	xposi_r_limit(a0),d0
	bne.b	?right2
	move.b	#1,rdaiflag(a0)
?right2:
	move.w	d0,xposi(a0)
?jump:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	move.w	#$08,d3
	move.w	(sp)+,d4
	jsr	ridechksub	;@@@	bsr.w	ridechksub
	rts
rdaicol:
	move.l	actwkadr(a0),a1
	move.w	xposi(a0),d0
	subi.w	#$18,d0
	move.w	xposi(a1),d2
	addi.w	#$18,d2
	cmp.w	d0,d2
	bne.b	?jump
	eori.b	#1,rdaiflag(a0)
	eori.b	#1,rdaiflag(a1)
?jump:
	rts

;------------------------------------------------------------------------------
rdaipat:
	dc.w	rdaisp00-rdaipat
rdaisp00:
; M-DAI            Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$0010,$e8
	spno	$f8,$09,$0810,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
