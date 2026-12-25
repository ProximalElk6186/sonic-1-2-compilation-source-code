	list off
	include	equ.lib
	include macro.lib
	list on

	.public	noko,nokopat
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk,soundset

yposi_m		equ	$38
xposi_m		equ	$3a
length		equ	$3c
noko_flag	equ	$3d
dirspeed	equ	$3e

*	globals	on

;------------------------------------------------------------------------------
noko:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	noko_move_tbl(pc,d0.w),d1
	jmp	noko_move_tbl(pc,d1.w)
noko_move_tbl:
	dc.w	nokoinit-noko_move_tbl
	dc.w	nokomove-noko_move_tbl
*	dc.w	nokomove2-noko_move_tbl
nokoinit:
	addq.b	#word,r_no0(a0)
	move.l	#nokopat,patbase(a0)
	move.w	#$43b5,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$40/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	cmpi.b	#3,userflag(a0)
	bcc.b	?end
	move.b	#$80+34,colino(a0)
?end:
*	move.b	#$80/2,sprvsize(a0)
*	bset.b	#af_sprvsize,actflg(a0)
nokomove:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	nokokindtbl(pc,d0.w),d1
	jsr	nokokindtbl(pc,d1.w)
nokofoutchk:
	move.w	xposi_m(a0),d0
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
nokokindtbl:
	dc.w	noko_stop-nokokindtbl	;0
	dc.w	noko_lr6-nokokindtbl	;1
	dc.w	noko_ud6-nokokindtbl	;2
	dc.w	noko_move-nokokindtbl	;3
	dc.w	noko_move2-nokokindtbl	;4
noko_stop:
	rts
noko_lr6:
	move.w	#$60,d1
	moveq	#0,d0
	move.b	sysdirec3,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)

	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#3-1,pattim(a0)
	bchg.b	#0,patno(a0)
?jump2:
	tst.b	actflg(a0)
	bpl.b	?jump3
	move.w	gametimer,d0
	andi.w	#$0f,d0
	bne.b	?jump3
	move.w	#$b0,d0
	jsr	soundset
?jump3:
	rts
noko_ud6:
	move.w	#$30,d1
	moveq	#0,d0
	move.b	sysdirec1,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	#$80,d0
?jump:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)

	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#3-1,pattim(a0)
	bchg.b	#0,patno(a0)
?jump2:
	tst.b	actflg(a0)
	bpl.b	?jump3
	move.b	sysdirec1,d0
	cmpi.b	#$18,d0
	bne.b	?jump3
*	move.w	gametimer,d0
*	andi.w	#$0f,d0
*	bne.b	?jump3
	move.w	#$b0,d0
	jsr	soundset
?jump3:
	rts
noko_move:
	tst.b	noko_flag(a0)
	bne.b	?jump
	move.w	playerwk+xposi,d0
	subi.w	#$c0,d0
	bcs.b	?jump0
	sub.w	xposi(a0),d0
	bcs.b	?jump0
	move.w	playerwk+yposi,d0
	subi.w	#$80,d0
	cmp.w	yposi(a0),d0
	bcc.b	?end
	addi.w	#$80*2,d0
	cmp.w	yposi(a0),d0
	bcs.b	?end
	move.b	#1,noko_flag(a0)
	move.w	#$600,xspeed(a0)
	move.b	#$80+34,colino(a0)
	move.b	#2,patno(a0)
	move.w	#$b0,d0
	jsr	soundset
?jump0:
	addq.l	#4,sp
?end:
	rts
?jump:
	jsr	speedset2
	move.w	xposi(a0),xposi_m(a0)
	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#3-1,pattim(a0)
	bchg.b	#0,patno(a0)
?jump2:
	rts

noko_move2:
	tst.b	noko_flag(a0)
	bne.b	?jump
	move.w	playerwk+xposi,d0
	addi.w	#$c0+$20,d0
	sub.w	xposi(a0),d0
	bcc.b	?jump0
	move.w	playerwk+yposi,d0
	subi.w	#$80,d0
	cmp.w	yposi(a0),d0
	bcc.b	?end
	addi.w	#$80*2,d0
	cmp.w	yposi(a0),d0
	bcs.b	?end
	move.b	#1,noko_flag(a0)
	move.w	#-$600,xspeed(a0)
	move.b	#$80+34,colino(a0)
	move.b	#2,patno(a0)
	move.w	#$b0,d0
	jsr	soundset
?jump0:
	addq.l	#4,sp
?end:
	rts
?jump:
	jsr	speedset2
	move.w	xposi(a0),xposi_m(a0)
	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#3-1,pattim(a0)
	bchg.b	#0,patno(a0)
?jump2:
	rts

;------------------------------------------------------------------------------
nokopat:
	dc.w	nokosp0-nokopat
	dc.w	nokosp1-nokopat
	dc.w	nokosp2-nokopat
	dc.w	nokosp3-nokopat

nokosp0	equ	$
; NOKO1            Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04+3

	dc.b	$c4,$01,$00,$20,$fc
	dc.b	$d4,$01,$00,$20,$fc
	dc.b	$e4,$03,$00,$20,$fc

	dc.b	$e0,$0f,$00,$00,$e0
	dc.b	$e0,$0f,$08,$00,$00
	dc.b	$00,$0f,$10,$00,$e0
	dc.b	$00,$0f,$18,$00,$00

nokosp1	equ	$
; NOKO2            Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04+3

	dc.b	$c4,$01,$00,$20,$fc
	dc.b	$d4,$01,$00,$20,$fc
	dc.b	$e4,$03,$00,$20,$fc

	dc.b	$e0,$0f,$00,$10,$e0
	dc.b	$e0,$0f,$08,$10,$00
	dc.b	$00,$0f,$10,$10,$e0
	dc.b	$00,$0f,$18,$10,$00

nokosp2	equ	$
; NOKO1            Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$0f,$00,$00,$e0
	dc.b	$e0,$0f,$08,$00,$00
	dc.b	$00,$0f,$10,$00,$e0
	dc.b	$00,$0f,$18,$00,$00

nokosp3	equ	$
; NOKO2            Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$0f,$00,$10,$e0
	dc.b	$e0,$0f,$08,$10,$00
	dc.b	$00,$0f,$10,$10,$e0
	dc.b	$00,$0f,$18,$10,$00


; SASAE            Ｈサイズ 008 Ｖサイズ 032
*	dc.b	$03

*	dc.b	$c0,$01,$00,$20,$fc
*	dc.b	$d0,$01,$00,$20,$fc
*	dc.b	$e0,$03,$00,$20,$fc

;------------------------------------------------------------------------------
	end
