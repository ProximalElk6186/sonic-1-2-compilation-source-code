;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	kdai	*,kdaipat
	xref	frameout,frameout2,speedset2,sinset,frameoutchkx
	xref	actionsub,actwkchk2,dualmodesub,actionsub3,ridechksub
	xref	buranko0fpat

xposi_old	equ	$2c
dirspeed	equ	$2e
xposi_m		equ	$30
yposi_m		equ	$32
actwkadr1	equ	$34
actwkadr2	equ	$38
actwkadr3	equ	$3c

;------------------------------------------------------------------------------
kdai:
	btst.b	#af_manyspr,actflg(a0)
	bne.w	?jump
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	kdai_move_tbl(pc,d0.w),d1
	jmp	kdai_move_tbl(pc,d1.w)
?jump:
	move.w	#$500/2,d0
	jmp	actionsub3	;@@@	bra.w	actionsub3
kdai_move_tbl:
	dc.w	kdaiinit-kdai_move_tbl
	dc.w	kdaimove-kdai_move_tbl
	dc.w	kdaimove2-kdai_move_tbl
kdaiinit:
	addq.b	#word,r_no0(a0)
	move.l	#buranko0fpat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$40/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)

	move.b	userflag(a0),d1
	move.b	d1,d0
	andi.w	#$0f,d1
	andi.b	#$f0,d0
	ext.w	d0
	asl.w	#3,d0
	move.w	d0,dirspeed(a0)
	move.b	cddat(a0),d0
	ror.b	#2,d0
	andi.b	#$c0,d0
	move.b	d0,direc(a0)
?jump:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	bset.b	#af_manyspr,actflg(a1)
	move.b	#$080/2,sprhsize_ms(a1)
	moveq	#8,d1
	move.b	d1,manysprcnt(a1)
	subq.w	#1,d1
	lea	sprpositbl(a1),a2
?loop:
	addq.w	#4,a2
	move.w	#$0001,(a2)+
	dbra	d1,?loop
	move.b	#1,patno_ms(a1)
	move.b	#$080/2,sprvsize_ms(a1)
	bset.b	#af_sprvsize,actflg(a1)
	move.l	a1,actwkadr1(a0)
	bsr.b	?sub
	move.l	a1,actwkadr2(a0)
	bsr.b	?sub
	move.l	a1,actwkadr3(a0)
?worknai:
?end:
	bra.b	kdaimove
?sub:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai2		;z=0:ok	z=1:no
	addq.b	#word*2,r_no0(a1)
	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$40/2,sprhsize(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	yposi(a0),yposi_m(a1)
	move.w	xposi(a0),xposi_old(a1)
?worknai2:
	rts
kdaimove:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	moveq	#0,d1
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3

	moveq	#0,d6
	movea.l	actwkadr1(a0),a1
	lea	sprpositbl(a1),a2

	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr.w	sinset
	swap	d0
	swap	d1
	asr.l	#4,d0
	asr.l	#4,d1
	move.l	d0,d4
	move.l	d1,d5
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d5,xposi(a1)
	move.w	d4,yposi(a1)
	move.l	d0,d4
	move.l	d1,d5
	add.l	d0,d4
	add.l	d1,d5
	moveq	#2-1,d6
	bsr.w	kdaisub
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d5,xposi(a0)
	move.w	d4,yposi(a0)

	move.b	direc(a0),d0
	addi.b	#$55,d0
	jsr	sinset	;@@@	bsr.w	sinset
	swap	d0
	swap	d1
	asr.l	#4,d0
	asr.l	#4,d1
	move.l	d0,d4
	move.l	d1,d5
	moveq	#3-1,d6
	bsr.w	kdaisub
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	movea.l	actwkadr2(a0),a1
	move.w	d5,xposi(a1)
	move.w	d4,yposi(a1)

	move.b	direc(a0),d0
	subi.b	#$55,d0
	jsr	sinset	;@@@	bsr.w	sinset
	swap	d0
	swap	d1
	asr.l	#4,d0
	asr.l	#4,d1
	move.l	d0,d4
	move.l	d1,d5
	moveq	#3-1,d6
	bsr.w	kdaisub
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	movea.l	actwkadr3(a0),a1
	move.w	d5,xposi(a1)
	move.w	d4,yposi(a1)
?end:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$10/2,d2
	move.w	#$09,d3
	move.w	(sp)+,d4
	jsr	ridechksub	;@@@	bsr.w	ridechksub
kdaifoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	jmp	actionsub	;@@@	bra.w	actionsub
?frameoutd:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	jmp	actionsub	;@@@	bra.w	actionsub
?frameout:
	movea.l	actwkadr1(a0),a1
	jsr	frameout2	;@@@	bsr.w	frameout2
	jmp	frameout	;@@@	bra.w	frameout
kdaisub:
?loop:
	movem.l	d4-d5,-(sp)
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d5,(a2)+	;xposi(a1)
	move.w	d4,(a2)+	;yposi(a1)
	movem.l	(sp)+,d4-d5
	add.l	d0,d4
	add.l	d1,d5
	addq.w	#2,a2
	dbra	d6,?loop
	rts
kdaimove2:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$10/2,d2
	move.w	#$09,d3
	move.w	xposi_old(a0),d4
	jsr	ridechksub	;@@@	bsr.w	ridechksub
	move.w	xposi(a0),xposi_old(a0)
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
