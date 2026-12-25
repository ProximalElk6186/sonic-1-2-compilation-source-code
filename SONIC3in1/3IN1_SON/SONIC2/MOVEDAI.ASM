;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	movedai,mawarupat		*,movedaipat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	emycol_d,emycol_d2,emycol_r,emycol_l,frameoutchkx
	xref	speedset,actwkchk2,atariridesub,dualmodesub
	xref	tobirapat

movetbladr	equ	$2c
yposi_m		equ	$30
xposi_m		equ	$32
movedaitimer	equ	$34
movedaiflag	equ	$36
movedaicnt	equ	$38
movedaiwtimer	equ	$3a
cddatstk	equ	$3c

;------------------------------------------------------------------------------
movedai:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	movedai_move_tbl(pc,d0.w),d1
	jmp	movedai_move_tbl(pc,d1.w)
movedai_move_tbl:
	dc.w	movedaiinit-movedai_move_tbl
	dc.w	movedaimove-movedai_move_tbl
	dc.w	movedaimove2-movedai_move_tbl
movedaiinit:
	addq.b	#word,r_no0(a0)
	move.l	#tobirapat,patbase(a0)
	move.w	#$6000,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#$18/2,sprvsize(a0)
	move.l	#movedaitbl,movetbladr(a0)
	move.b	#1,patno(a0)

	cmpi.b	#$0b,stageno
	bne.w	?jump
	addq.b	#word,r_no0(a0)
	move.l	#mawarupat,patbase(a0)
	move.w	#$63d4,sproffset(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#$40/2,sprvsize(a0)
	move.l	#mawarudaitbl,movetbladr(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	move.l	#mawarudaitblr,movetbladr(a0)
?jump0:
	move.b	#0,patno(a0)

	cmpi.b	#6*4,userflag(a0)
	bne.w	?jump2

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	bsr.b	?sub
	addi.w	#$40,xposi(a1)
	addi.w	#$40,yposi(a1)
	move.b	#6*1,userflag(a1)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump01
	move.b	#6*2,userflag(a1)
?jump01:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	bsr.b	?sub
	subi.w	#$40,xposi(a1)
	addi.w	#$40,yposi(a1)
	move.b	#6*2,userflag(a1)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump02
	move.b	#6*1,userflag(a1)
?jump02:
?worknai:
	bra.b	?jump
?sub:
	move.b	actno(a0),actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	yposi(a0),yposi_m(a1)
	move.b	cddat(a0),cddat(a1)
	rts
?jump:
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
?jump2:
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	userflag(a0),movedaicnt(a0)
	bra.w	movedaiset

movedaimove:
	move.w	xposi(a0),-(sp)
	tst.w	movedaiflag(a0)
	bne.b	?jump
	move.b	cddatstk(a0),d1
	move.b	cddat(a0),d0
	btst.l	#cd_rideon,d0
	bne.b	?jump00
	btst.l	#cd_rideon,d1
	beq.b	?jump0
	move.b	#1,movedaiflag(a0)
	move.b	#0,cddatstk(a0)
	bra.b	?jump2
?jump00:
	move.b	d0,cddatstk(a0)
?jump0:
	btst.l	#cd_rideon2,d0
	bne.b	?jump01
	btst.l	#cd_rideon2,d1
	beq.b	?jump2
	move.b	#1,movedaiflag(a0)
	move.b	#0,cddatstk(a0)
	bra.b	?jump2
?jump01:
	move.b	d0,cddatstk(a0)
	bra.b	?jump2
?jump:
	jsr	speedset2
	subq.w	#1,movedaitimer(a0)
	bne.b	?jump2
	bsr.w	movedaiset
?jump2:
	move.w	(sp)+,d4
	tst.b	actflg(a0)
	bpl.b	?jump3
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	jsr	atariridesub	;@@@	bsr.w	atariridesub
?jump3:
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx

movedaimove2:
	move.w	xposi(a0),-(sp)
	jsr	speedset2
	subq.w	#1,movedaitimer(a0)
	bne.b	?jump2
	bsr.w	movedaiset
?jump2:
	move.w	(sp)+,d4
	tst.b	actflg(a0)
	bpl.b	?jump3
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	jsr	atariridesub	;@@@	bsr.w	atariridesub
?jump3:
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx

movedaiset:
	moveq	#0,d0
	move.b	movedaicnt(a0),d0
*	lea	movedaitbl,a1
	movea.l	movetbladr(a0),a1
	lea	(a1,d0.w),a1
	move.w	(a1)+,xspeed(a0)
	move.w	(a1)+,yspeed(a0)
	move.w	(a1)+,movedaitimer(a0)
	move.w	#7,movedaiwtimer(a0)
	move.b	#0,movedaiflag(a0)
*	btst.b	#cd_right,cddat(a0)
*	bne.b	?jump2
	addq.b	#6,movedaicnt(a0)
	cmpi.b	#6*4,movedaicnt(a0)
	bcs.b	?jump
	move.b	#0,movedaicnt(a0)
?jump:
	rts
*?jump2:
*	subq.b	#6,movedaicnt(a0)
*	bcc.b	?jump3
*	move.b	#6*3,movedaicnt(a0)
*?jump3:
*	rts
movedaitbl:
	dc.w	$0000,$0400,$040/4
	dc.w	$0400,-$200,$080/4
	dc.w	$0000,$0400,$040/4
	dc.w	-$400,-$200,$080/4
mawarudaitbl:
	dc.w	$0000,$0100,$040
	dc.w	-$100,$0000,$080
	dc.w	$0000,-$100,$040
	dc.w	$0100,$0000,$080
	dc.w	$0100,$0000,$040
mawarudaitblr:
	dc.w	$0000,$0100,$040
	dc.w	$0100,$0000,$080
	dc.w	$0000,-$100,$040
	dc.w	-$100,$0000,$080
	dc.w	-$100,$0000,$040

;------------------------------------------------------------------------------
mawarupat:
	dc.w	mawarusp00-mawarupat
mawarusp00:
; MAWARU           Hsize 064 Vsize 064
	dc.b	$00,$04

	spno	$e0,$0f,$0000,$e0
	spno	$e0,$0f,$0010,$00
	spno	$00,$0f,$1810,$e0
	spno	$00,$0f,$1800,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

*	tst.w	movedaiwtimer(a0)
*	beq.b	?jump
*	subq.w	#1,movedaiwtimer(a0)
*	bne.b	?jump2
