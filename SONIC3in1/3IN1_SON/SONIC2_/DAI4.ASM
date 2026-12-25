;	addsym
	nolist
	include	"equ.lib"
	include "macro.lib"
	list

	section	code

	xdef	dai4,dai4pat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	emycol_d,emycol_d2,emycol_r,emycol_l
	xref	speedset,actwkchk,atariridesub,dualmodesub

yposi_m		equ	$30
yposi_mm	equ	$32
xposi_m		equ	$34
dai4timer	equ	$36
dai4flag	equ	$38
moveoffset	equ	$3a
moveoffset_m	equ	$3c
switchno	equ	$3e

*	globals	on
;------------------------------------------------------------------------------
dai4:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	dai4_move_tbl(pc,d0.w),d1
	jmp	dai4_move_tbl(pc,d1.w)
dai4_move_tbl:
	dc.w	dai4init-dai4_move_tbl
	dc.w	dai4move-dai4_move_tbl
dai4inittbl:
	dc.b	$80/2,$18/2,$80,$01	;0:
	dc.b	$38/2,$40/2,$38,$03	;1:
	dc.b	$38/2,$40/2,$40,$04	;2:
	dc.b	$38/2,$40/2,$60,$04	;3:
	dc.b	$100/2,$80/2,$00,$05	;4:
*x000xxxx patno
*0xxxx000 move kind
*1xxx0000 switch
dai4init:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#2,d0
	andi.w	#$1c,d0
	lea	dai4inittbl(pc,d0.w),a3
	move.b	(a3)+,sprhsize(a0)
	move.b	(a3)+,sprvsize(a0)
	lsr.w	#2,d0
	move.b	d0,patno(a0)
	move.l	#dai4pat,patbase(a0)
	move.w	#$22c0,sproffset(a0)
	bsr.w	dualmodesub
	cmpi.b	#2-1,stageno
	bne.s	.jump
	bset.b	#0,sekichyuflag
	beq.s	.jump0
.frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.frameout2
	bclr.b	#7,2(a2,d0.w)
.frameout2:
	jmp	frameout
.jump0:
	move.w	#$41f0,sproffset(a0)
	bsr.w	dualmodesub
	cmpi.w	#$a80,xposi(a0)
	bne.s	.jump
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.jump
	btst.b	#0,2(a2,d0.w)
	beq.s	.jump
	clr.b	sekichyuflag
	bra.s	.frameout
.jump:
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)

	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)

	moveq	#0,d0
	move.b	(a3)+,d0
	move.w	d0,moveoffset_m(a0)

	moveq	#0,d0
	move.b	userflag(a0),d0
	bpl.s	.end
	andi.b	#$0f,d0
	move.b	d0,switchno(a0)
	move.b	(a3),userflag(a0)
	cmpi.b	#5,(a3)
	bne.s	.jump2
	bset.b	#af_sprvsize,actflg(a0)
.jump2:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.end
	bclr.b	#7,2(a2,d0.w)
*	btst.b	#0,2(a2,d0.w)
*	beq.s	.end
*	addq.b	#1,userflag(a0)
*	clr.w	moveoffset(a0)
.end:
dai4move:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#15,d0
	add.w	d0,d0
	move.w	dai4kindtbl(pc,d0.w),d1
	jsr	dai4kindtbl(pc,d1.w)
	move.w	(sp)+,d4
	tst.b	actflg(a0)
	bpl.s	.jump
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	bsr.w	atariridesub
.jump:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.s	.frameout
	jmp	actionsub
.frameout:
	cmpi.b	#2-1,stageno
	bne.s	.frameout2
	clr.b	sekichyuflag
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.frameout2
	bclr.b	#7,2(a2,d0.w)
.frameout2:
	jmp	frameout
dai4kindtbl:
	dc.w	dai4_stop-dai4kindtbl	;0
	dc.w	dai4_swl-dai4kindtbl	;1
	dc.w	dai4_swr-dai4kindtbl	;2
	dc.w	dai4_down-dai4kindtbl	;3
	dc.w	dai4_updown-dai4kindtbl	;4
	dc.w	dai4_swld-dai4kindtbl	;5
dai4_stop:
	rts
dai4_swl:
	tst.b	dai4flag(a0)
	bne.s	.jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.s	.end
	move.b	#1,dai4flag(a0)
.jump2:
	move.w	moveoffset_m(a0),d0
	cmp.w	moveoffset(a0),d0
	beq.s	.jump3
	addq.w	#2,moveoffset(a0)
.end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
	add.w	#$80,d0
.jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	rts
.jump3:
	addq.b	#1,userflag(a0)
	move.w	#3*60,dai4timer(a0)
	clr.b	dai4flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.end
	bset.b	#0,2(a2,d0.w)
	bra.s	.end

dai4_swr:
	tst.b	dai4flag(a0)
	bne.s	.jump2
	subq.w	#1,dai4timer(a0)
	bne.s	.end
	move.b	#1,dai4flag(a0)
.jump2:
	tst.w	moveoffset(a0)
	beq.s	.jump3
	subq.w	#2,moveoffset(a0)
.end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
	add.w	#$80,d0
.jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	rts
.jump3:
	subq.b	#1,userflag(a0)
	clr.b	dai4flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.end
	bclr.b	#0,2(a2,d0.w)
	bra.s	.end

dai4_down:
	tst.b	dai4flag(a0)
	bne.s	.jump4
	tst.w	moveoffset(a0)
	beq.s	.jump2
	subq.w	#1,moveoffset(a0)
	bra.s	.end
.jump2:
	subq.w	#1,dai4timer(a0)
	bpl.s	.end
	move.w	#60,dai4timer(a0)
	move.b	#1,dai4flag(a0)
.jump4:
	addq.w	#8,moveoffset(a0)
	move.w	moveoffset(a0),d0
	cmp.w	moveoffset_m(a0),d0
	bne.s	.end
	clr.b	dai4flag(a0)
.end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
	add.w	#$38,d0
.jump:
	move.w	yposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,yposi(a0)
.jump3:
	rts

dai4_updown:
	tst.b	dai4flag(a0)
	bne.s	.jump4
	tst.w	moveoffset(a0)
	beq.s	.jump2
	subq.w	#8,moveoffset(a0)
	bra.s	.end
.jump2:
	subq.w	#1,dai4timer(a0)
	bpl.s	.end
	move.w	#60,dai4timer(a0)
	move.b	#1,dai4flag(a0)
.jump4:
	move.w	moveoffset(a0),d0
	cmp.w	moveoffset_m(a0),d0
	beq.s	.jump5
	addq.w	#8,moveoffset(a0)
	bra.s	.end
.jump5:
	subq.w	#1,dai4timer(a0)
	bpl.s	.end
	move.w	#60,dai4timer(a0)
	clr.b	dai4flag(a0)
.end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
	add.w	#$38,d0
.jump:
	move.w	yposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,yposi(a0)
.jump3:
	rts

dai4_swld:
	tst.b	dai4flag(a0)
	bne.s	.jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.s	.end
	move.b	#1,dai4flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.jump2
	bset.b	#0,2(a2,d0.w)
.jump2:
*a80 0c0
*980 140
	subi.l	#$00010000,xposi(a0)
	addi.l	#$00008000,yposi(a0)
	move.w	xposi(a0),xposi_m(a0)
	cmpi.w	#$980,xposi(a0)
	beq.s	.jump3
.end:
	rts
.jump3:
	clr.b	userflag(a0)
	clr.b	dai4flag(a0)
	rts

;------------------------------------------------------------------------------
dai4pat:
	dc.w	dai4sp0-dai4pat
	dc.w	dai4sp1-dai4pat
	dc.w	dai4sp1-dai4pat
	dc.w	dai4sp1-dai4pat
	dc.w	dai4sp2-dai4pat
dai4sp0:
; YUKA_H           Ｈサイズ 064 Ｖサイズ 024
	dc.b	00,$04
*$46f-$2c0=$1af
	spno	$f4,$0e,$2100+$af,$c0
	spno	$f4,$0e,$2103+$af,$e0
	spno	$f4,$0e,$2103+$af,$00
	spno	$f4,$0e,$2100+$af,$20

dai4sp1:
; FE_OCHI          Ｈサイズ 056 Ｖサイズ 064
	dc.b	00,$08

	spno	$e0,$0c,$000c,$e4
	spno	$e0,$08,$0010,$04
	spno	$e8,$0e,$2013,$e4
	spno	$e8,$0a,$201f,$04
	spno	$00,$0e,$2013,$e4
	spno	$00,$0a,$201f,$04
	spno	$18,$0c,$000c,$e4
	spno	$18,$08,$0010,$04

dai4sp2:
; SEKICHYU         Ｈサイズ 256 Ｖサイズ 128
	dc.b	00,$0e

	spno	$c0,$0f,$0000,$80
	spno	$c0,$0f,$0010,$a0
	spno	$c0,$0f,$0020,$c0
	spno	$c0,$0f,$0010,$e0
	spno	$c0,$0f,$0020,$00
	spno	$c0,$0f,$0010,$20
	spno	$c0,$0f,$0030,$40
	spno	$c0,$0d,$0040,$60
	spno	$e0,$0f,$0048,$80
	spno	$e0,$0f,$0048,$c0
	spno	$e0,$0f,$0058,$00
	spno	$00,$0f,$0048,$80
	spno	$00,$0f,$0058,$c0
	spno	$20,$0f,$0058,$80

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end

	dc.w	dai4_stop-dai4kindtbl	;0
	dc.w	dai4_lr4-dai4kindtbl	;1
	dc.w	dai4_lr8-dai4kindtbl	;2
	dc.w	dai4_ud4-dai4kindtbl	;3
	dc.w	dai4_ud8-dai4kindtbl	;4
	dc.w	dai4_swu-dai4kindtbl	;5
	dc.w	dai4_swd-dai4kindtbl	;6

	dc.w	dai4_rmv-dai4kindtbl	;7

dai4_lr4:
	move.w	#$40,d1
	moveq	#0,d0
	move.b	sysdirec2,d0
	bra.s	dai4_lr
dai4_lr8:
	move.w	#$80,d1
	moveq	#0,d0
	move.b	sysdirec7,d0
dai4_lr:
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
	add.w	d1,d0
.jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	rts
dai4_ud4:
	move.w	#$40,d1
	moveq	#0,d0
	move.b	sysdirec2,d0
	bra.s	dai4_ud
dai4_ud8:
	moveq	#0,d0
	move.b	sysdirec7,d0
dai4_ud:
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
	add.w	#$80,d0
.jump:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
	rts

dai4_rmv:
	tst.b	dai4flag(a0)
	bne.s	.jump2
	tst.b	switchflag+15
	beq.s	.end
	move.b	#1,dai4flag(a0)
	clr.w	moveoffset(a0)
.jump2:
	addq.w	#1,xposi(a0)
	move.w	xposi(a0),xposi_m(a0)
	addq.w	#1,moveoffset(a0)
	cmpi.w	#56*16,moveoffset(a0)
	bne.s	.end
	clr.b	userflag(a0)
.end:
	rts

dai4_swu:
	tst.b	dai4flag(a0)
	bne.s	.jump2
	cmpi.w	#$100,stageno
	bne.s	.jump00
	cmpi.b	#3,switchno(a0)
	bne.s	.jump00
	clr.b	waterstop
	move.w	playerwk+xposi,d0
	cmp.w	xposi(a0),d0
	bcc.s	.jump00
	move.b	#1,waterstop
.jump00:
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.s	.end
	cmpi.w	#$100,stageno
	bne.s	.jump0
	cmpi.b	#3,d0
	bne.s	.jump0
	clr.b	waterstop
.jump0:
	move.b	#1,dai4flag(a0)
.jump2:
	tst.w	moveoffset(a0)
	beq.s	.jump3
	subq.w	#2,moveoffset(a0)
.end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
.jump:
	move.w	yposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,yposi(a0)
	rts
.jump3:
	addq.b	#1,userflag(a0)
	clr.b	dai4flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.end
	bset.b	#0,2(a2,d0.w)
	bra.s	.end

dai4_swd:
*	cmpi.w	#$100,stageno
*	bne.s	.jump00
*	cmpi.b	#3,switchno(a0)
*	bne.s	.jump00
*	clr.b	waterstop
*	move.w	playerwk+xposi,d0
*	cmp.w	xposi(a0),d0
*	bcc.s	.jump00
*	move.b	#1,waterstop
*.jump00:
	tst.b	dai4flag(a0)
	bne.s	.jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	tst.b	(a2,d0.w)
	bpl.s	.end
	move.b	#1,dai4flag(a0)
.jump2:
	moveq	#0,d0
	move.b	sprvsize(a0),d0
	add.w	d0,d0
	cmp.w	moveoffset(a0),d0
	beq.s	.jump3
	addq.w	#2,moveoffset(a0)
.end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
.jump:
	move.w	yposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,yposi(a0)
	rts
.jump3:
	subq.b	#1,userflag(a0)
	clr.b	dai4flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.end
	bclr.b	#0,2(a2,d0.w)
	bra.s	.end

