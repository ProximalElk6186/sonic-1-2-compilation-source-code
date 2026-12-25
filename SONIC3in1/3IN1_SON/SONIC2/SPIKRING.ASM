;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	spikring,spikringpat
	xref	frameout,frameout2,speedset2,sinset
	xref	actionsub,actwkchk2,soundsetf,dualmodesub

xposi_m		equ	$30
xposi_l_limit	equ	$32
xposi_r_limit	equ	$34
spikringflag	equ	$36

actwkadr	equ	$3c
;------------------------------------------------------------------------------
spikring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spikring_move_tbl(pc,d0.w),d1
	jmp	spikring_move_tbl(pc,d1.w)
spikring_move_tbl:
	dc.w	spikringinit-spikring_move_tbl
	dc.w	spikringmove-spikring_move_tbl
	dc.w	spikringmove2-spikring_move_tbl
spikringinittbl:
	dc.w	(1-1)*$100+($100-$30)/2,$0000,$0000	;$00:
	dc.w	(2-1)*$100+($200-$30)/2,-$018,$0018	;$06:
	dc.w	(2-1)*$100+($180-$30)/2,-$058,-$028	;$0c:
spikringinit:
	addq.b	#word,r_no0(a0)
	move.w	#$c30c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	moveq	#0,d1
	move.b	userflag(a0),d1
	lea	spikringinittbl(pc,d1.w),a2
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
	move.b	#1,spikringflag(a1)
?jump:
	move.l	#spikringpat,patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$30/2,sprhsize(a1)
	move.b	#$80+37,colino(a1)
	move.w	xposi(a1),xposi_m(a1)
?worknai:
	dbra	d1,?loop
	move.l	a0,actwkadr(a1)
	move.l	a1,actwkadr(a0)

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
spikringmove:
	bsr.b	spikringsub
spikringfoutchk:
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
spikringmove2:
	bsr.b	spikringsub
	bsr.b	spikringcol
	jmp	actionsub
spikringsub:
	tst.b	spikringflag(a0)
	bne.b	?right
?left:
	move.w	xposi(a0),d1
	subq.w	#1,d1
	cmp.w	xposi_l_limit(a0),d1
	bne.b	?left2
	move.b	#1,spikringflag(a0)
	move.w	#$d5,d0			*iron hit se
	jsr	soundsetf
?left2:
	move.w	d1,xposi(a0)
	rts
?right:
	move.w	xposi(a0),d1
	addq.w	#1,d1
	cmp.w	xposi_r_limit(a0),d1
	bne.b	?right2
	move.b	#0,spikringflag(a0)
	move.w	#$d5,d0			*iron hit se
	jsr	soundsetf
?right2:
	move.w	d1,xposi(a0)
	rts
spikringcol:
	move.l	actwkadr(a0),a1
	move.w	xposi(a0),d0
	subi.w	#$18,d0
	move.w	xposi(a1),d2
	addi.w	#$18,d2
	cmp.w	d0,d2
	bne.b	?jump
	eori.b	#1,spikringflag(a0)
	eori.b	#1,spikringflag(a1)
	move.w	#$d5,d0			*iron hit se
	jsr	soundsetf
?jump:
	rts

;------------------------------------------------------------------------------
spikringpat:
	dc.w	spikringsp00-spikringpat

spikringsp00:
; SPIK_TOP         Hsize 048 Vsize 032
	dc.b	$00,$06

	spno	$e0,$05,$0000,$e8
	spno	$d8,$0f,$0004,$f8
	spno	$f8,$09,$0014,$e8
	spno	$f8,$09,$001a,$00
	spno	$10,$05,$1000,$e8
	spno	$08,$0f,$1004,$f8

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
