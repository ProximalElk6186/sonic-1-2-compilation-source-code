	list off
	include	equ.lib
	include macro.lib
	list on

	.public	bten,btenpat
	.extern	frameout,frameout2,speedset2
	.extern	actionsub,soundset,scoreup

btentimer	equ	$30
btenflag	equ	$32

*	globals	on
;------------------------------------------------------------------------------
bten:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bten_move_tbl(pc,d0.w),d1
	jmp	bten_move_tbl(pc,d1.w)
bten_move_tbl:
	dc.w	bteninit-bten_move_tbl
	dc.w	btenmove-bten_move_tbl
bteninit:
	moveq	#$10,d2
	move.w	d2,d3
	add.w	d3,d3
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d2,d0
	cmp.w	d3,d0
	bcc.b	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	add.w	d2,d1
	cmp.w	d3,d1
	bcc.b	?end
	tst.w	editmode
	bne.b	?end
*	tst.b	pltime_f
*	bne.b	?end
	tst.b	specflag
	bne.b	?end
	addq.b	#word,r_no0(a0)
	move.l	#btenpat,patbase(a0)
	move.w	#$84b6,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#0,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	userflag(a0),patno(a0)
	move.w	#60*2-1,btentimer(a0)
	move.w	#$c9,d0
	jsr	soundset
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	btentbl(pc,d0.w),d0
	jsr	scoreup
?end:
btenfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	rts
?frameout:
	jmp	frameout
btentbl:
	dc.w	0,10000/10,1000/10,10/10
btenmove:
	subq.w	#1,btentimer(a0)
	bmi.b	?frameout
*	move.w	gametimer,d0
*	andi.w	#7,d0
*	bne.b	?jump2
*	tst.b	patno(a0)
*	beq.b	?jump
*	clr.b	patno(a0)
*	bra.b	?jump2
*?jump:
*	move.b	userflag(a0),patno(a0)
*?jump2:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	jmp	frameout

;------------------------------------------------------------------------------
btenpat:
	dc.w	btensp0-btenpat
	dc.w	btensp1-btenpat
	dc.w	btensp2-btenpat
	dc.w	btensp3-btenpat

btensp0	equ	$
	dc.b	$00
btensp1	equ	$
; 10000            Ｈサイズ 032 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0e,$00,$00,$f0

btensp2	equ	$
; 1000             Ｈサイズ 032 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0e,$00,$0c,$f0

btensp3	equ	$
; 100              Ｈサイズ 032 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0e,$00,$18,$f0

;------------------------------------------------------------------------------
	end
