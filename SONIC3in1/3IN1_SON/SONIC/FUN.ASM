	list off
	include	equ.lib
	include macro.lib
	list on

	.public	fun,funpat
	.extern	frameout
	.extern	actionsub,soundset

*	globals	on

movetimer	equ	$30
moveflag	equ	$32
;------------------------------------------------------------------------------
fun:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fun_move_tbl(pc,d0.w),d1
	jmp	fun_move_tbl(pc,d1.w)
fun_move_tbl:
	dc.w	funinit-fun_move_tbl
	dc.w	funmove-fun_move_tbl
funinit:
	addq.b	#word,r_no0(a0)
	move.l	#funpat,patbase(a0)
	move.w	#$43a0,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
funmove:
	btst.b	#1,userflag(a0)
	bne.b	?jump2
	subq.w	#1,movetimer(a0)
	bpl.b	?jump2
	move.w	#2*60,movetimer(a0)
	bchg.b	#0,moveflag(a0)
	beq.b	?jump2
	move.w	#3*60,movetimer(a0)
?jump2:
	tst.b	moveflag(a0)
	bne.w	?end
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump3
	neg.w	d0
?jump3:
	addi.w	#10*8,d0
	cmpi.w	#30*8,d0		*20*8
	bcc.b	?jump6

	move.w	yposi(a1),d1
	addi.w	#12*8,d1		*2*8
	sub.w	yposi(a0),d1
	bcs.b	?jump6
	cmpi.w	#14*8,d1		*4*8
	bcc.b	?jump6

	subi.w	#10*8,d0
	bcc.b	?jump8
	not.w	d0
	add.w	d0,d0
?jump8:
	addi.w	#12*8,d0
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump4
	neg.w	d0
?jump4:
	neg.b	d0
	asr.w	#4,d0
	btst.b	#0,userflag(a0)
	beq.b	?jump5
	neg.w	d0
?jump5:
	add.w	d0,xposi(a1)
?jump6:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#1-1,pattim(a0)		*#2-1,pattim(a0)
	addq.b	#1,patcnt(a0)
	cmpi.b	#3,patcnt(a0)
	bcs.b	?jump7
	move.b	#0,patcnt(a0)
?jump7:
	moveq	#0,d0
	btst.b	#0,userflag(a0)
	beq.b	?jump9
	moveq	#3-1,d0
?jump9:
	add.b	patcnt(a0),d0
	move.b	d0,patno(a0)
?end:
	bsr.w	actionsub
funfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts

;------------------------------------------------------------------------------
funpat:
	dc.w	funsp0-funpat
	dc.w	funsp1-funpat
	dc.w	funsp2-funpat
*	dc.w	funsp2-funpat
	dc.w	funsp1-funpat
	dc.w	funsp0-funpat

funsp0	equ	$
; fun1         Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$09,$00,$00,$f8
	dc.b	$00,$0d,$00,$06,$f0

funsp1	equ	$
; fun2         Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0d,$00,$0e,$f0
	dc.b	$00,$0d,$00,$16,$f0

funsp2	equ	$
; fun3         Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0d,$00,$1e,$f0
	dc.b	$00,$09,$00,$26,$f8


;------------------------------------------------------------------------------
	end

