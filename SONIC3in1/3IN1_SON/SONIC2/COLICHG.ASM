;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	colichg,colichgpat
	xref	frameout
	xref	actionsub,soundset,frameoutchk,frameoutchkn,dualmodesub

colichg_flag	equ	$30
colisize	equ	$32
colichgflag	equ	$34

;------------------------------------------------------------------------------
colichg:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	colichg_move_tbl(pc,d0.w),d1
	jsr	colichg_move_tbl(pc,d1.w)
*	tst.w	debugflag
*	beq.w	frameoutchkn
*	jmp	frameoutchk
	jmp	frameoutchkn
colichg_move_tbl:
	dc.w	colichginit-colichg_move_tbl
	dc.w	colichgmove-colichg_move_tbl
	dc.w	colichgmove2-colichg_move_tbl
colichginit:
	addq.b	#word,r_no0(a0)
	move.l	#colichgpat,patbase(a0)
	move.w	#$26bc,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#5,sprpri(a0)
	move.b	userflag(a0),d0
	btst.l	#2,d0
	beq.b	?jump
	addq.b	#word,r_no0(a0)
	andi.w	#$07,d0
	move.b	d0,patno(a0)
	andi.w	#$03,d0
	add.w	d0,d0
	move.w	?tbl(pc,d0.w),colisize(a0)

	move.w	yposi(a0),d1
	lea	playerwk,a1
	cmp.w	yposi(a1),d1
	bcc.b	?jump1
	move.b	#1,colichgflag(a0)
?jump1:
	lea	playerwk2,a1
	cmp.w	yposi(a1),d1
	bcc.b	?jump2
	move.b	#1,colichgflag+1(a0)
?jump2:
	bra.w	colichgmove2
?tbl:
	dc.w	$20,$40,$80,$100
?jump:
	andi.w	#$03,d0
	move.b	d0,patno(a0)
	add.w	d0,d0
	move.w	?tbl(pc,d0.w),colisize(a0)

	move.w	xposi(a0),d1
	lea	playerwk,a1
	cmp.w	xposi(a1),d1
	bcc.b	?jump3
	move.b	#1,colichgflag(a0)
?jump3:
	lea	playerwk2,a1
	cmp.w	xposi(a1),d1
	bcc.b	?jump4
	move.b	#1,colichgflag+1(a0)
?jump4:
colichgmove:
	tst.w	editmode
	bne.w	?end
	move.w	xposi(a0),d1
	lea	colichgflag(a0),a2
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	tst.b	(a2)+
	bne.b	?leftchk
?rightchk:
	cmp.w	xposi(a1),d1
	bhi.w	?end
	move.b	#1,-1(a2)
?rightchk2:
	move.w	yposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	blt.w	?end
	cmp.w	d3,d4
	bge.w	?end

	move.b	userflag(a0),d0
	bpl.b	?jump2
	btst.b	#cd_jump,cddat(a1)
	bne.w	?end
?jump2:
*right
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump3
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
	btst.l	#3,d0
	beq.b	?jump3
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump3:
	andi.w	#$7fff,sproffset(a1)
	btst.l	#5,d0
	beq.b	?jump6
	ori.w	#$8000,sproffset(a1)
	bra.b	?jump6

?leftchk:
	cmp.w	xposi(a1),d1
	bls.w	?end
	move.b	#0,-1(a2)
?leftchk2:
	move.w	yposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	blt.w	?end
	cmp.w	d3,d4
	bge.w	?end

	move.b	userflag(a0),d0
	bpl.b	?jump4
	btst.b	#cd_jump,cddat(a1)
	bne.w	?end
?jump4:
*left
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump5
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
	btst.l	#4,d0
	beq.b	?jump5
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump5:
	andi.w	#$7fff,sproffset(a1)
	btst.l	#6,d0
	beq.b	?jump6
	ori.w	#$8000,sproffset(a1)
?jump6:
*	tst.w	debugflag
*	beq.b	?end
*	move.w	#$a1,d0
*	jsr	soundset
?end:
	rts


colichgmove2:
	tst.w	editmode
	bne.w	?end
	move.w	yposi(a0),d1
	lea	colichgflag(a0),a2
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	tst.b	(a2)+
	bne.b	?upchk
?downchk:
	cmp.w	yposi(a1),d1
	bhi.w	?end
	move.b	#1,-1(a2)
?downchk2:
	move.w	xposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	xposi(a1),d4
	cmp.w	d2,d4
	blt.w	?end
	cmp.w	d3,d4
	bge.w	?end

	move.b	userflag(a0),d0
	bpl.b	?jump2
	btst.b	#cd_jump,cddat(a1)
	bne.w	?end
?jump2:
*down
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump3
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
	btst.l	#3,d0
	beq.b	?jump3
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump3:
	andi.w	#$7fff,sproffset(a1)
	btst.l	#5,d0
	beq.b	?jump6
	ori.w	#$8000,sproffset(a1)
	bra.b	?jump6

?upchk:
	cmp.w	yposi(a1),d1
	bls.w	?end
	move.b	#0,-1(a2)
?upchk2:
	move.w	xposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	xposi(a1),d4
	cmp.w	d2,d4
	blt.w	?end
	cmp.w	d3,d4
	bge.w	?end

	move.b	userflag(a0),d0
	bpl.b	?jump4
	btst.b	#cd_jump,cddat(a1)
	bne.w	?end
?jump4:
*up
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump5
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
	btst.l	#4,d0
	beq.b	?jump5
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump5:
	andi.w	#$7fff,sproffset(a1)
	btst.l	#6,d0
	beq.b	?jump6
	ori.w	#$8000,sproffset(a1)
?jump6:
*	tst.w	debugflag
*	beq.b	?end
*	move.w	#$a1,d0
*	jsr	soundset
?end:
	rts


	ifnz	0
nnaav	equ	$00
nnabv	equ	$08
nnbav	equ	$10
nnbbv	equ	$18
npaav	equ	$20
npabv	equ	$28
npbav	equ	$30
npbbv	equ	$38
pnaav	equ	$40
pnabv	equ	$48
pnbav	equ	$50
pnbbv	equ	$58
ppaav	equ	$60
ppabv	equ	$68
ppbav	equ	$70
ppbbv	equ	$78

nnaah	equ	$04
nnabh	equ	$0c
nnbah	equ	$14
nnbbh	equ	$1c
npaah	equ	$24
npabh	equ	$2c
npbah	equ	$34
npbbh	equ	$3c
pnaah	equ	$44
pnabh	equ	$4c
pnbah	equ	$54
pnbbh	equ	$5c
ppaah	equ	$64
ppabh	equ	$6c
ppbah	equ	$74
ppbbh	equ	$7c
	endif
;------------------------------------------------------------------------------
colichgpat:
	dc.w	colichgsp0-colichgpat
	dc.w	colichgsp1-colichgpat
	dc.w	colichgsp2-colichgpat
	dc.w	colichgsp3-colichgpat
	dc.w	colichgsp4-colichgpat
	dc.w	colichgsp5-colichgpat
	dc.w	colichgsp6-colichgpat
	dc.w	colichgsp7-colichgpat
colichgsp0:
	dc.b	00,$04

	spno	$e0,$05,$0000,$f8
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8
	spno	$10,$05,$0000,$f8

colichgsp1:
	dc.b	00,$04

	spno	$c0,$05,$0000,$f8
	spno	$e0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8
	spno	$30,$05,$0000,$f8

colichgsp2:
colichgsp3:
	dc.b	00,$04

	spno	$80,$05,$0000,$f8
	spno	$e0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8
	spno	$70,$05,$0000,$f8

colichgsp4:
	dc.b	00,$04

	spno	$f8,$05,$0000,$e0
	spno	$f8,$05,$0000,$f0
	spno	$f8,$05,$0000,$00
	spno	$f8,$05,$0000,$10

colichgsp5:
	dc.b	00,$04

	spno	$f8,$05,$0000,$c0
	spno	$f8,$05,$0000,$e0
	spno	$f8,$05,$0000,$00
	spno	$f8,$05,$0000,$30

colichgsp6:
colichgsp7:
	dc.b	00,$04

	spno	$f8,$05,$0000,$80
	spno	$f8,$05,$0000,$e0
	spno	$f8,$05,$0000,$00
	spno	$f8,$05,$0000,$70

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

colichgmove:
	tst.w	editmode
	bne.w	?end
	move.b	#0,colichgflag(a0)
	move.w	colichg_flag(a0),d5
	move.w	xposi(a0),d0
	move.w	d0,d1
	subq.w	#8,d0
	addq.w	#8,d1
	move.w	yposi(a0),d2
	move.w	d2,d3

	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3

	lea	colichgtbl,a2
	moveq	#08-1,d6
?loop:
	move.l	(a2)+,d4
	beq.w	?end1
	movea.l	d4,a1
	move.w	xposi(a1),d4
	cmp.w	d0,d4
	bcs.w	?jump
	cmp.w	d1,d4
	bcc.w	?jump
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	bcs.w	?jump
	cmp.w	d3,d4
	bcc.w	?jump
	ori.w	#$8000,d5
	bra.w	?end1
?jump:
	tst.w	d5
	bpl.w	?end1
	swap	d0

	move.b	userflag(a0),d0
	bpl.b	?jump2
	btst.b	#cd_jump,cddat(a1)
	bne.w	?end2
?jump2:
	move.w	xposi(a1),d4
	cmp.w	xposi(a0),d4
	bcs.b	?jump4
*right
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump3
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
	btst.l	#3,d0
	beq.b	?jump3
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump3:
	bclr.b	#7,sproffset(a1)
	btst.l	#5,d0
	beq.b	?jump6
	bset.b	#7,sproffset(a1)
	bra.b	?jump6
?jump4:
*left
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump5
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
	btst.l	#4,d0
	beq.b	?jump5
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump5:
	bclr.b	#7,sproffset(a1)
	btst.l	#6,d0
	beq.b	?jump6
	bset.b	#7,sproffset(a1)
?jump6:
	move.b	#1,colichgflag(a0)
*	tst.w	debugflag
*	beq.b	?end2
*	move.w	#$a1,d0
*	jsr	soundset
?end2:
	swap	d0
	andi.w	#$7fff,d5
?end1:
	add.l	d5,d5
	dbra	d6,?loop
	swap	d5
	move.b	d5,colichg_flag(a0)
*	bsr.w	colichgsub
?end:
	rts

colichgmove2:
	tst.w	editmode
	bne.w	?end
	move.b	#0,colichgflag(a0)
	move.w	colichg_flag(a0),d5
	move.w	xposi(a0),d0
	move.w	d0,d1
	move.w	colisize(a0),d4
	sub.w	d4,d0
	add.w	d4,d1
	move.w	yposi(a0),d2
	move.w	d2,d3
	subq.w	#8,d2
	addq.w	#8,d3

	lea	colichgtbl,a2
	moveq	#08-1,d6
?loop:
	move.l	(a2)+,d4
	beq.w	?end1
	movea.l	d4,a1
	move.w	xposi(a1),d4
	cmp.w	d0,d4
	bcs.w	?jump
	cmp.w	d1,d4
	bcc.w	?jump
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	bcs.w	?jump
	cmp.w	d3,d4
	bcc.w	?jump
	ori.w	#$8000,d5
	bra.w	?end1
?jump:
	tst.w	d5
	bpl.w	?end1
	swap	d0

	move.b	userflag(a0),d0
	bpl.b	?jump2
	btst.b	#cd_jump,cddat(a1)
	bne.w	?end2
?jump2:
	move.w	yposi(a1),d4
	cmp.w	yposi(a0),d4
	bcs.b	?jump4
*down
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump3
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
	btst.l	#3,d0
	beq.b	?jump3
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump3:
	bclr.b	#7,sproffset(a1)
	btst.l	#5,d0
	beq.b	?jump6
	bset.b	#7,sproffset(a1)
	bra.b	?jump6
?jump4:
*up
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump5
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
	btst.l	#4,d0
	beq.b	?jump5
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump5:
	bclr.b	#7,sproffset(a1)
	btst.l	#6,d0
	beq.b	?jump6
	bset.b	#7,sproffset(a1)
?jump6:
	move.b	#1,colichgflag(a0)
*	tst.w	debugflag
*	beq.b	?end2
*	move.w	#$a1,d0
*	jsr	soundset
?end2:
	swap	d0
	andi.w	#$7fff,d5
?end1:
	add.l	d5,d5
	dbra	d6,?loop
	swap	d5
	move.b	d5,colichg_flag(a0)
*	bsr.w	colichgsub
?end:
	rts
colichgtbl:
	dc.l	playerwk,playerwk2,0,0,0,0,0,0

	ifnz	0
colichgsub:
	tst.b	colichgflag(a0)
	beq.b	?end
	tst.w	playerwk+sproffset
	bpl.b	?jump
	bset.b	#7,actwk06+sproffset
	bra.b	?jump2
?jump:
	bclr.b	#7,actwk06+sproffset
?jump2:
	tst.w	playerwk2+sproffset
	bpl.b	?jump3
	bset.b	#7,actwk07+sproffset
	bra.b	?jump4
?jump3:
	bclr.b	#7,actwk07+sproffset
?jump4:
?end:
	rts
	endif
