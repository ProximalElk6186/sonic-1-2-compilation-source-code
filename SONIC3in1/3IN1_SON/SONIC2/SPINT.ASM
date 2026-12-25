;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	spint,spintpat
	xref	frameout,frameout2,speedset2,sinset
	xref	actionsub,actwkchk,dualmodesub,atariridesub

xposi_s		equ	$36
yposi_m		equ	$38
xposi_m		equ	$3a
length		equ	$3c
spint_flag	equ	$3d
dirspeed	equ	$3e
spintsuu	equ	$29

;------------------------------------------------------------------------------
spint:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spint_move_tbl(pc,d0.w),d1
	jmp	spint_move_tbl(pc,d1.w)
spint_move_tbl:
	dc.w	spintinit-spint_move_tbl
	dc.w	spintmove-spint_move_tbl
	dc.w	spintmove2-spint_move_tbl
spintinit:
	addq.b	#word,r_no0(a0)
	move.l	#spintpat,patbase(a0)
	move.w	#$26bc,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$00,colino(a0)
	bset.b	#7,cddat(a0)

	move.b	userflag(a0),d1
	andi.b	#$f0,d1
	ext.w	d1
	asl.w	#3,d1
	move.w	d1,dirspeed(a0)
	move.b	cddat(a0),d0
	ror.b	#2,d0
	andi.b	#$c0,d0
	move.b	d0,direc(a0)

	lea	spintsuu(a0),a2
	move.b	userflag(a0),d1
	andi.w	#$07,d1
	move.b	#0,(a2)+
	move.w	d1,d3
	lsl.w	#4,d3
	move.b	d3,length(a0)
	subq.w	#1,d1
	bcs.b	?end
	btst.b	#3,userflag(a0)
	beq.b	?loop
	subq.w	#1,d1
	bcs.b	?end
?loop:
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.b	#1,spintsuu(a0)
	move.w	a1,d5
	subi.w	#actwk&$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+

	move.b	#word*2,r_no0(a1)
	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	sprpri(a0),sprpri(a1)
	move.b	sprhsize(a0),sprhsize(a1)
	move.b	colino(a0),colino(a1)
	move.b	cddat(a0),cddat(a1)
	subi.b	#$10,d3
	move.b	d3,length(a1)
	dbra	d1,?loop
?worknai:
?end:
	move.w	a0,d5
	subi.w	#actwk&$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
spintmove:
	move.w	xposi(a0),-(sp)
	bsr.w	spintposiset

	move.w	#$10/2,d1
	move.w	#$10/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	(sp)+,d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub

	bra.w	spintfoutchk
spintposiset:
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
	move.b	direc(a0),d0
spintposiset2:
	jsr	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3
	lea	spintsuu(a0),a2
	moveq	#0,d6
	move.b	(a2)+,d6
?loop:
	moveq	#0,d4
	move.b	(a2)+,d4
	lsl.w	#6,d4
	addi.l	#actwk,d4
	movea.l	d4,a1
	moveq	#0,d4
	move.b	length(a1),d4
	move.l	d4,d5
	muls	d0,d4
	asr.l	#8,d4
	muls	d1,d5
	asr.l	#8,d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d4,yposi(a1)
	move.w	d5,xposi(a1)
	dbra	d6,?loop
?end:
	rts

spintfoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	jmp	actionsub	;@@@	bra.w	actionsub
?frameout:
	moveq	#0,d2
	lea	spintsuu(a0),a2
	move.b	(a2)+,d2
?loop:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a1
	jsr	frameout2	;@@@	bsr.w	frameout2
	dbra	d2,?loop
?end:
	rts
spintmove2:
	move.w	#$10/2,d1
	move.w	#$10/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi_s(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	move.w	xposi(a0),xposi_s(a0)
	jmp	actionsub	;@@@	bra.w	actionsub
;------------------------------------------------------------------------------
spintpat:
	dc.w	spintsp0-spintpat

spintsp0:
; spint            Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$0000,$f8
;;;	even

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
