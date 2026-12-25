	list off
	include	equ.lib
	include macro.lib
	list on

	.public	actsetchk,actwkchk,actwkchk2
	.extern	asettbl

asetsize	equ	6

*	globals	on

;------------------------------------------------------------------------------
actsetchk:
	moveq	#0,d0
	move.b	actset_rno,d0
	move.w	actsetchk_tbl(pc,d0.w),d0
	jmp	actsetchk_tbl(pc,d0.w)
actsetchk_tbl:
	dc.w	actsetinit-actsetchk_tbl
	dc.w	actset-actsetchk_tbl
actsetinit:
	addq.b	#word,actset_rno
	move.w	stageno,d0
	lsl.b	#6,d0
	lsr.w	#4,d0
	lea	asettbl,a0
	movea.l	a0,a1
	adda.w	(a0,d0.w),a0
	movea.l	a0,asetadr
	movea.l	a0,asetadr2
	adda.w	2(a1,d0.w),a1
	movea.l	a1,asetadrz
	movea.l	a1,asetadrz2

	lea	flagworkcnt,a2
	move.w	#$0101,(a2)+
	move.w	#$17e/4-1,d0
?loop0:
	clr.l	(a2)+
	dbra	d0,?loop0

	lea	flagworkcnt,a2
	moveq	#0,d2
	move.w	scra_h_posit,d6
	subi.w	#$0080,d6
	bcc.b	?jump0
	moveq	#0,d6
?jump0:
	andi.w	#$ff80,d6
	movea.l	asetadr,a0
?loop:
	cmp.w	(a0),d6
	bls.b	?jump
	tst.b	4(a0)
	bpl.b	?jump1
	move.b	(a2),d2			*flagworkcnt
	addq.b	#1,(a2)
?jump1:
	addq.w	#asetsize,a0
	bra.b	?loop
?jump:
	movea.l	a0,asetadr

	movea.l	asetadr2,a0
	subi.w	#$0080,d6
	bcs.b	?jump2
?loop2:
	cmp.w	(a0),d6
	bls.b	?jump2
	tst.b	4(a0)
	bpl.b	?jump3
	addq.b	#1,1(a2)
?jump3:
	addq.w	#asetsize,a0
	bra.b	?loop2
?jump2:
	movea.l	a0,asetadr2

	move.w	#-1,asetposi
actset:
	lea	flagworkcnt,a2
	moveq	#0,d2
	move.w	scra_h_posit,d6
	andi.w	#$ff80,d6
	cmp.w	asetposi,d6
	beq.w	actsetend
	bge.b	rightcheck
leftcheck:
	move.w	d6,asetposi
	movea.l	asetadr2,a0
	subi.w	#$080,d6
	bcs.b	?jump
?loop:
	cmp.w	-asetsize(a0),d6
*	bgt.b	?jump
	bge.b	?jump
	subq.w	#asetsize,a0
	tst.b	4(a0)
	bpl.b	?jump1
	subq.b	#1,1(a2)
	move.b	1(a2),d2		*flagworkcnt
?jump1:
	bsr.w	actnoset
	bne.b	?jump0
?jump00:
	subq.w	#asetsize,a0
	bra.b	?loop
?jump0:
	tst.b	4(a0)
	bpl.b	?jump000
	addq.b	#1,1(a2)
?jump000:
	addq.w	#asetsize,a0
?jump:
	movea.l	a0,asetadr2

	movea.l	asetadr,a0
	addi.w	#$0280+$0080,d6
?loop2:
	cmp.w	-asetsize(a0),d6
	bgt.b	?jump2
*	bge.b	?jump2
	tst.b	4-asetsize(a0)
	bpl.b	?jump3
	subq.b	#1,(a2)
?jump3:
	subq.w	#asetsize,a0
	bra.b	?loop2
?jump2:
	movea.l	a0,asetadr
	rts
rightcheck:
	move.w	d6,asetposi
	movea.l	asetadr,a0
	addi.w	#$0280,d6
?loop:
	cmp.w	(a0),d6
*	bcs.b	?jump
	bls.b	?jump
	tst.b	4(a0)
	bpl.b	?jump1
	move.b	(a2),d2			*flagworkcnt
	addq.b	#1,(a2)
?jump1:
	bsr.w	actnoset
	beq.b	?loop
?jump:
	movea.l	a0,asetadr

	movea.l	asetadr2,a0
	subi.w	#$0080+$0280,d6
	bcs.b	?jump2
?loop2:
	cmp.w	(a0),d6
*	bcs.b	?jump2
	bls.b	?jump2
	tst.b	4(a0)
	bpl.b	?jump3
	addq.b	#1,1(a2)
?jump3:
	addq.w	#asetsize,a0
	bra.b	?loop2
?jump2:
	movea.l	a0,asetadr2
actsetend:
	rts

	comment				@
actsetz:
	movea.l	asetadrz,a0
	move.w	scrz_h_posit,d0
	addi.w	#$0200,d0
	andi.w	#$ff80,d0
	cmp.w	(a0),d0
	bcs.b	?end
	bsr.w	actnoset
	movea.l	a0,asetadrz
	bra.w	actsetz
?end:
	rts
					@
;------------------------------------------------------------------------------
actnoset:
	tst.b	4(a0)
	bpl.b	?jump2
*	tst.b	2(a2,d2.w)
*	bmi.b	?jump2
	bset.b	#7,2(a2,d2.w)
	beq.b	?jump2
	addq.w	#asetsize,a0
	moveq	#0,d0
	rts
?jump2:
	bsr.w	actwkchk
	bne.b	?worknai
	move.w	(a0)+,xposi(a1)
	move.w	(a0)+,d0
	move.w	d0,d1
	andi.w	#$0fff,d0
	move.w	d0,yposi(a1)
	rol.w	#2,d1
	andi.b	#$03,d1
	move.b	d1,actflg(a1)
	move.b	d1,cddat(a1)
	move.b	(a0)+,d0
	bpl.b	?jump3
	andi.b	#$7f,d0
	move.b	d2,cdsts(a1)
?jump3:
	move.b	d0,actno(a1)
	move.b	(a0)+,userflag(a1)
	moveq	#0,d0
?worknai:
	rts
;------------------------------------------------------------------------------
actwkchk:
;z=0:ok	z=1:no
	lea	actwk20,a1
	move.w	#96-1,d0
?loop:
	tst.b	(a1)			;actno
	beq.b	?jump
	lea	actwide(a1),a1
	dbra	d0,?loop
?jump:
	rts
;------------------------------------------------------------------------------
actwkchk2:
;z=0:ok	z=1:no
	movea.l	a0,a1
	move.w	#(actwk20.and.$ffff)+actwide*96,d0
	sub.w	a0,d0
	lsr.w	#6,d0
	subq.w	#1,d0
	bcs.b	?jump
?loop:
	tst.b	(a1)			;actno
	beq.b	?jump
	lea	actwide(a1),a1
	dbra	d0,?loop
?jump:
	rts
;------------------------------------------------------------------------------
*	include	actset.lib

