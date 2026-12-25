;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	crank,crankpat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	speedset,actwkchk2,atariridesub,dualmodesub,frameoutchk

yposi_m		equ	$30
yposi_mm	equ	$32
xposi_m		equ	$34
cranktimer	equ	$36
crankflag	equ	$38

actwkadr	equ	$3c
;------------------------------------------------------------------------------
crank:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	crank_move_tbl(pc,d0.w),d1
	jmp	crank_move_tbl(pc,d1.w)
crank_move_tbl:
	dc.w	crankinit-crank_move_tbl
	dc.w	crankmove-crank_move_tbl
	dc.w	crankmove2-crank_move_tbl
crankinittbl:
	dc.b	$20/2,$18/2	;0:
	dc.b	$50/2,$10/2	;1:
	dc.b	$c0/2,$30/2	;2:
	dc.b	$18/2,$18/2	;3:
*x000xxxx patno
*0xxxx000 move kind
*1xxx0000 switch
crankinit:
	addq.b	#word,r_no0(a0)
	move.l	#crankpat,patbase(a0)
	move.w	#$6000,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.w	#$0e,d0
	lea	crankinittbl(pc,d0.w),a3
	move.b	(a3)+,sprhsize(a0)
	move.b	(a3)+,sprvsize(a0)
	lsr.w	#1,d0
	move.b	d0,patno(a0)

	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	cmpi.b	#3,d0
	bne.b	?jump
	addq.b	#word,r_no0(a0)
	move.w	#$63f0,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#5,sprpri(a0)
	bra.w	crankmove2
?jump:
crankmove:
	move.w	xposi(a0),-(sp)
	move.b	sysdirec8,d1
	subi.b	#$38,d1
	ext.w	d1
	move.b	sysdirec9,d2
	subi.b	#$38,d2
	ext.w	d2
	btst.b	#0,userflag(a0)
	beq.b	?jump
	neg.w	d1
	neg.w	d2
?jump:
	btst.b	#1,userflag(a0)
	beq.b	?jump2
	neg.w	d1
	exg	d1,d2
?jump2:
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	add.w	yposi_m(a0),d2
	move.w	d2,yposi(a0)

	move.w	(sp)+,d4
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	jsr	atariridesub	;@@@	bsr.w	atariridesub

	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	jmp	frameout
crankmove2:
	move.b	sysdirec8,d1
	lsr.b	#1,d1
	subi.b	#$38/2,d1
	ext.w	d1
	move.b	sysdirec9,d2
	lsr.b	#1,d2
	subi.b	#$38/2,d2
	ext.w	d2
	btst.b	#0,userflag(a0)
	beq.b	?jump
	neg.w	d1
	neg.w	d2
?jump:
	btst.b	#1,userflag(a0)
	beq.b	?jump2
	neg.w	d1
	exg	d1,d2
?jump2:
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	add.w	yposi_m(a0),d2
	move.w	d2,yposi(a0)

	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	jmp	frameout
;------------------------------------------------------------------------------
crankpat:
	dc.w	cranksp00-crankpat
	dc.w	cranksp01-crankpat
	dc.w	cranksp02-crankpat
	dc.w	cranksp03-crankpat
cranksp00:
; CRANK.DS         Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$0025,$f0

cranksp01:
; CRANK.DS         Hsize 080 Vsize 016
	dc.b	$00,$03

	spno	$f8,$0d,$0031,$d8
	spno	$f8,$0d,$0031,$f8
	spno	$f8,$05,$0031,$18

cranksp02:
; CRANK.DS         Hsize 192 Vsize 048
	dc.b	$00,$0a

	spno	$e8,$0e,$0039,$a0
	spno	$e8,$0e,$0839,$c0
	spno	$e8,$0e,$0039,$e0

	spno	$e8,$0e,$0839,$00
	spno	$e8,$0e,$0039,$20
	spno	$e8,$0e,$0839,$40

	spno	$00,$06,$0045,$a0
	spno	$00,$06,$0845,$b0
	spno	$00,$06,$0045,$40
	spno	$00,$06,$0845,$50

cranksp03:
; GRSPOT.DS        Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0000,$f4

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
