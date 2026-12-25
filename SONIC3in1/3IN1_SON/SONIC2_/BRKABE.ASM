;	addsym
	nolist
	include	"equ.lib"
	include "macro.lib"
	list

	section	code

	xdef	brkabe,brkabepat,breakgosub
	xref	frameout,speedset2,soundset,speedset,frameoutchk
	xref	actionsub,atariridesub,actwkchk2,actionsub2,dualmodesub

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
	move.w	#$4590,sproffset(a0)
	bsr.w	dualmodesub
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
	bne.s	.jump
.end:
	rts
.jump:
	lea	playerwk,a1
	cmpi.b	#2,mstno(a1)
	bne.s	.end
	move.w	speed_m(a0),d0
	bpl.s	.jump1
	neg.w	d0
.jump1:
	cmpi.w	#$480,d0		*$520,d0
	bcs.s	.end
*	addq.b	#word,r_no0(a0)
	move.w	speed_m(a0),xspeed(a1)
	addq.w	#4,xposi(a1)
	lea	brkabespdtbl,a4
	move.w	xposi(a0),d0
	cmp.w	xposi(a1),d0
	bcs.s	.jump2
	subi.w	#4*2,xposi(a1)
	lea	brkabespdtbl2,a4
.jump2:
	move.w	xspeed(a1),mspeed(a1)
*	move.b	#0,mstno(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)

*	moveq	#08-1,d1
*	move.w	#$0070,d2
	bsr.s	breakgosub
brkabemove2:
	bsr.w	speedset2
	addi.w	#$0070,yspeed(a0)
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub

breakgosub:
	moveq	#0,d0
	move.b	patno(a0),d0
	add.w	d0,d0
	move.l	patbase(a0),a3
	adda.w	(a3,d0.w),a3
	move.w	(a3)+,d1
	subq.w	#1,d1
	bset.b	#af_onespr,actflg(a0)
	move.b	actno(a0),d4
	move.b	actflg(a0),d5
	movea.l	a0,a1
	bra.s	.jump
.loop:
	bsr.w	actwkchk2
	bne.s	.worknai		;z=0:ok	z=1:no
	addq.w	#8,a3
.jump:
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
*	cmpa.l	a0,a1
*	bcc.s	.jump2
*	move.l	xposi(a1),d3
*	move.w	xspeed(a1),d0
*	ext.l	d0
*	asl.l	#8,d0
*	add.l	d0,d3
*	move.l	d3,xposi(a1)
*	move.l	yposi(a1),d3
*	move.w	yspeed(a1),d0
*	ext.l	d0
*	asl.l	#8,d0
*	add.l	d0,d3
*	move.l	d3,yposi(a1)
*	add.w	d2,yspeed(a1)
*	bsr.w	actionsub2
*.jump2:
	dbra	d1,.loop
.worknai:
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

brkabesp0:
; BR_KABE          Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$08

	spno	$e0,$05,$0000,$f0
	spno	$f0,$05,$0000,$f0
	spno	$00,$05,$0000,$f0
	spno	$10,$05,$0000,$f0

	spno	$e0,$05,$0004,$00
	spno	$f0,$05,$0004,$00
	spno	$00,$05,$0004,$00
	spno	$10,$05,$0004,$00

brkabesp1:
; BR_KABE          Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$08

	spno	$e0,$05,$0004,$f0
	spno	$f0,$05,$0004,$f0
	spno	$00,$05,$0004,$f0
	spno	$10,$05,$0004,$f0

	spno	$e0,$05,$0004,$00
	spno	$f0,$05,$0004,$00
	spno	$00,$05,$0004,$00
	spno	$10,$05,$0004,$00

brkabesp2:
; BR_KABE          Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$08

	spno	$e0,$05,$0004,$f0
	spno	$f0,$05,$0004,$f0
	spno	$00,$05,$0004,$f0
	spno	$10,$05,$0004,$f0

	spno	$e0,$05,$0008,$00
	spno	$f0,$05,$0008,$00
	spno	$00,$05,$0008,$00
	spno	$10,$05,$0008,$00

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
