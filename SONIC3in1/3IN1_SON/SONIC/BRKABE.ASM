	list off
	include	equ.lib
	include macro.lib
	list on

	.public	brkabe,brkabepat,breakgosub
	.extern	frameout,speedset2,soundset,speedset,frameoutchk
	.extern	actionsub,atariridesub,actwkchk,actionsub2

*	globals	on

speed_m		equ	$30
;------------------------------------------------------------------------------
brkabe:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	brkabe_move_tbl(pc,d0.w),d1
	jsr	brkabe_move_tbl(pc,d1.w)
	bra.w	frameoutchk
brkabe_move_tbl:
	dc.w	brkabeinit-brkabe_move_tbl
	dc.w	brkabemove-brkabe_move_tbl
	dc.w	brkabemove2-brkabe_move_tbl
brkabeinit:
	addq.b	#word,r_no0(a0)
	move.l	#brkabepat,patbase(a0)
	move.w	#$450f,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),patno(a0)
brkabemove:
	move.w	playerwk+xspeed,speed_m(a0)
	move.w	#($20+22)/2,d1
	move.w	#$40/2,d2
	move.w	#$20,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	btst.b	#cd_push,cddat(a0)
	bne.b	?jump
?end:
	rts
?jump:
	cmpi.b	#2,mstno(a1)
	bne.b	?end
	move.w	speed_m(a0),d0
	bpl.b	?jump1
	neg.w	d0
?jump1:
	cmpi.w	#$480,d0		*$520,d0
	bcs.b	?end
*	addq.b	#word,r_no0(a0)
	move.w	speed_m(a0),xspeed(a1)
	addq.w	#4,xposi(a1)
	lea	brkabespdtbl,a4
	move.w	xposi(a0),d0
	cmp.w	xposi(a1),d0
	bcs.b	?jump2
	subi.w	#4*2,xposi(a1)
	lea	brkabespdtbl2,a4
?jump2:
	move.w	xspeed(a1),mspeed(a1)
*	move.b	#0,mstno(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)

	moveq	#08-1,d1
	move.w	#$0070,d2
	bsr.b	breakgosub
brkabemove2:
	bsr.w	speedset2
	addi.w	#$0070,yspeed(a0)
	bsr.w	actionsub
	tst.b	actflg(a0)
	bpl.w	frameout
	rts

breakgosub:
	moveq	#0,d0
	move.b	patno(a0),d0
	add.w	d0,d0
	move.l	patbase(a0),a3
	adda.w	(a3,d0.w),a3
	addq.w	#1,a3
	bset.b	#af_onespr,actflg(a0)
	move.b	actno(a0),d4
	move.b	actflg(a0),d5
	movea.l	a0,a1
	bra.b	?jump
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.w	#5,a3
?jump:
	move.b	#word*2,r_no0(a1)
	move.b	d4,actno(a1)
	move.l	a3,patbase(a1)
	move.b	d5,actflg(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	sprpri(a0),sprpri(a1)
	move.b	sprhsize(a0),sprhsize(a1)
	move.w	(a4)+,xspeed(a1)
	move.w	(a4)+,yspeed(a1)
	cmpa.l	a0,a1
	bcc.b	?jump2
	move.l	a0,-(sp)
	movea.l	a1,a0
	bsr.w	speedset2
	add.w	d2,yspeed(a0)
	movea.l	(sp)+,a0
	bsr.w	actionsub2
?jump2:
	dbra	d1,?loop
?worknai:
	move.w	#$cb,d0			*b9,d0
	jmp	soundset

brkabespdtbl:
	dc.w	$0400,-$500,$0600,-$100,$0600,$0100,$0400,$0500
	dc.w	$0600,-$600,$0800,-$200,$0800,$0200,$0600,$0600
brkabespdtbl2:
	dc.w	-$600,-$600,-$800,-$200,-$800,$0200,-$600,$0600
	dc.w	-$400,-$500,-$600,-$100,-$600,$0100,-$400,$0500

*	dc.w	-$600,-$600,-$800,-$200,-$800,$0200,-$600,$0600
*	dc.w	$0600,-$600,$0800,-$200,$0800,$0200,$0600,$0600

*	dc.w	-$600,-$600,-$800,-$200,-$800,$0200,-$600,$0600
*	dc.w	$0600,-$600,$0800,-$200,$0800,$0200,$0600,$0600

*brkabespdtbl:
*	dc.w	-$200,-$400,-$200,-$3e0,-$200,-$3c0,-$200,-$3a0
*	dc.w	-$100,-$400,-$100,-$3e0,-$100,-$3c0,-$100,-$3a0
*	dc.w	$0100,-$400,$0100,-$3e0,$0100,-$3c0,$0100,-$3a0
*	dc.w	$0200,-$400,$0200,-$3e0,$0200,-$3c0,$0200,-$3a0

;------------------------------------------------------------------------------
brkabepat:
	dc.w	brkabesp0-brkabepat
	dc.w	brkabesp1-brkabepat
	dc.w	brkabesp2-brkabepat

brkabesp0	equ	$
; BR_KABE          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$08

	dc.b	$e0,$05,$00,$00,$f0
	dc.b	$f0,$05,$00,$00,$f0
	dc.b	$00,$05,$00,$00,$f0
	dc.b	$10,$05,$00,$00,$f0

	dc.b	$e0,$05,$00,$04,$00
	dc.b	$f0,$05,$00,$04,$00
	dc.b	$00,$05,$00,$04,$00
	dc.b	$10,$05,$00,$04,$00

brkabesp1	equ	$
; BR_KABE          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$08

	dc.b	$e0,$05,$00,$04,$f0
	dc.b	$f0,$05,$00,$04,$f0
	dc.b	$00,$05,$00,$04,$f0
	dc.b	$10,$05,$00,$04,$f0

	dc.b	$e0,$05,$00,$04,$00
	dc.b	$f0,$05,$00,$04,$00
	dc.b	$00,$05,$00,$04,$00
	dc.b	$10,$05,$00,$04,$00

brkabesp2	equ	$
; BR_KABE          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$08

	dc.b	$e0,$05,$00,$04,$f0
	dc.b	$f0,$05,$00,$04,$f0
	dc.b	$00,$05,$00,$04,$f0
	dc.b	$10,$05,$00,$04,$f0

	dc.b	$e0,$05,$00,$08,$00
	dc.b	$f0,$05,$00,$08,$00
	dc.b	$00,$05,$00,$08,$00
	dc.b	$10,$05,$00,$08,$00

;------------------------------------------------------------------------------
