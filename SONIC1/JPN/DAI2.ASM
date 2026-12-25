	list off
	include	equ.lib
	include macro.lib
	list on

	.public	dai2,dai2pat
	.extern	actionsub,frameout,patchg,speedset2,soundset
	.extern	emycol_d,emycol_d2,emycol_r,emycol_l
	.extern	speedset,actwkchk,rideonset,ridechk,atariridesub

yposi_m		equ	$30
yposi_mm	equ	$32
xposi_m		equ	$34
dai2timer	equ	$36
dai2flag	equ	$38
moveoffset	equ	$3a
switchno	equ	$3c

*	globals	on
;------------------------------------------------------------------------------
dai2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	dai2_move_tbl(pc,d0.w),d1
	jmp	dai2_move_tbl(pc,d1.w)
dai2_move_tbl:
	dc.w	dai2init-dai2_move_tbl
	dc.w	dai2move-dai2_move_tbl
dai2inittbl:
	dc.b	$20/2,$20/2	;0:
	dc.b	$40/2,$40/2	;1:
	dc.b	$20/2,$40/2	;2:
	dc.b	$40/2,$34/2	;3:
	dc.b	$20/2,$4e/2	;4:
	dc.b	$20/2,$20/2	;5:
	dc.b	$10/2,$40/2	;6:
	dc.b	$80/2,$20/2	;7:
*x000xxxx patno
*0xxxx000 move kind
*1xxx0000 switch
dai2init:
	addq.b	#word,r_no0(a0)
	move.l	#dai2pat,patbase(a0)
	move.w	#$4000,sproffset(a0)
	cmpi.b	#2-1,stageno
	bne.b	?jump
	move.w	#$43c4,sproffset(a0)
?jump:
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.w	#$0e,d0
	lea	dai2inittbl(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2),sprvsize(a0)
	lsr.w	#1,d0
	move.b	d0,patno(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	moveq	#0,d0
	move.b	(a2),d0
	add.w	d0,d0
	move.w	d0,moveoffset(a0)

	cmpi.b	#$37,userflag(a0)
	bne.b	?jump1
	cmpi.w	#$1bb8,xposi(a0)
	bne.b	?jump0
	tst.b	dai2rmvflag
	beq.b	?jump1
	jmp	frameout
?jump0:
	clr.b	userflag(a0)
	tst.b	dai2rmvflag
	bne.b	?jump1
	jmp	frameout
?jump1:
	moveq	#0,d0
	cmpi.b	#2-1,stageno
	beq.b	?jump2
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	subq.w	#8,d0
	bcs.b	?jump2
	lsl.w	#2,d0
	lea	sysdirspd10,a2
	lea	(a2,d0.w),a2
	tst.w	(a2)
	bpl.b	?jump2
	bchg.b	#0,cddat(a0)
?jump2:
	move.b	userflag(a0),d0
	bpl.b	?end
	andi.b	#$0f,d0
	move.b	d0,switchno(a0)
	move.b	#5,userflag(a0)
	cmpi.b	#7,patno(a0)
	bne.b	?jump3
	move.b	#$c,userflag(a0)
	move.w	#$80,moveoffset(a0)
?jump3:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?end
	bclr.b	#7,2(a2,d0.w)
	btst.b	#0,2(a2,d0.w)
	beq.b	?end
	addq.b	#1,userflag(a0)
	clr.w	moveoffset(a0)
?end:
dai2move:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#15,d0
	add.w	d0,d0
	move.w	dai2kindtbl(pc,d0.w),d1
	jsr	dai2kindtbl(pc,d1.w)
	move.w	(sp)+,d4
	tst.b	actflg(a0)
	bpl.b	?jump
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	bsr.w	atariridesub
?jump:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
?jump2:
	bra.w	actionsub
?frameout:
	cmpi.b	#$37,userflag(a0)
	bne.b	?frameout2
	tst.b	dai2flag(a0)
	bne.b	?jump2
?frameout2:
	jmp	frameout

dai2kindtbl:
	dc.w	dai2_stop-dai2kindtbl	;0
	dc.w	dai2_lr4-dai2kindtbl	;1
	dc.w	dai2_lr8-dai2kindtbl	;2
	dc.w	dai2_ud4-dai2kindtbl	;3
	dc.w	dai2_ud8-dai2kindtbl	;4
	dc.w	dai2_swu-dai2kindtbl	;5
	dc.w	dai2_swd-dai2kindtbl	;6
	dc.w	dai2_rmv-dai2kindtbl	;7

	dc.w	dai2_step_2-dai2kindtbl	;8
	dc.w	dai2_step_6-dai2kindtbl	;9
	dc.w	dai2_step_a-dai2kindtbl	;a
	dc.w	dai2_step_e-dai2kindtbl	;b

	dc.w	dai2_swl-dai2kindtbl	;c
	dc.w	dai2_swr-dai2kindtbl	;d
dai2_stop:
	rts
dai2_lr4:
	move.w	#$40,d1
	moveq	#0,d0
	move.b	sysdirec2,d0
	bra.b	dai2_lr
dai2_lr8:
	move.w	#$80,d1
	moveq	#0,d0
	move.b	sysdirec7,d0
dai2_lr:
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	rts
dai2_ud4:
	move.w	#$40,d1
	moveq	#0,d0
	move.b	sysdirec2,d0
	bra.b	dai2_ud
dai2_ud8:
	move.w	#$80,d1
	moveq	#0,d0
	move.b	sysdirec7,d0
dai2_ud:
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
	rts
dai2_swu:
	tst.b	dai2flag(a0)
	bne.b	?jump2
	cmpi.w	#$100,stageno
	bne.b	?jump00
	cmpi.b	#3,switchno(a0)
	bne.b	?jump00
	clr.b	waterstop
	move.w	playerwk+xposi,d0
	cmp.w	xposi(a0),d0
	bcc.b	?jump00
	move.b	#1,waterstop
?jump00:
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.b	?end
	cmpi.w	#$100,stageno
	bne.b	?jump0
	cmpi.b	#3,d0
	bne.b	?jump0
	clr.b	waterstop
?jump0:
	move.b	#1,dai2flag(a0)
?jump2:
	tst.w	moveoffset(a0)
	beq.b	?jump3
	subq.w	#2,moveoffset(a0)
?end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
?jump:
	move.w	yposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,yposi(a0)
	rts
?jump3:
	addq.b	#1,userflag(a0)
	clr.b	dai2flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?end
	bset.b	#0,2(a2,d0.w)
	bra.b	?end

dai2_swd:
*	cmpi.w	#$100,stageno
*	bne.b	?jump00
*	cmpi.b	#3,switchno(a0)
*	bne.b	?jump00
*	clr.b	waterstop
*	move.w	playerwk+xposi,d0
*	cmp.w	xposi(a0),d0
*	bcc.b	?jump00
*	move.b	#1,waterstop
*?jump00:
	tst.b	dai2flag(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	tst.b	(a2,d0.w)
	bpl.b	?end
	move.b	#1,dai2flag(a0)
?jump2:
	moveq	#0,d0
	move.b	sprvsize(a0),d0
	add.w	d0,d0
	cmp.w	moveoffset(a0),d0
	beq.b	?jump3
	addq.w	#2,moveoffset(a0)
?end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
?jump:
	move.w	yposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,yposi(a0)
	rts
?jump3:
	subq.b	#1,userflag(a0)
	clr.b	dai2flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?end
	bclr.b	#0,2(a2,d0.w)
	bra.b	?end
dai2_rmv:
	tst.b	dai2flag(a0)
	bne.b	?jump2
	tst.b	switchflag+15
	beq.b	?end
	move.b	#1,dai2flag(a0)
	clr.w	moveoffset(a0)
?jump2:
	addq.w	#1,xposi(a0)
	move.w	xposi(a0),xposi_m(a0)
	addq.w	#1,moveoffset(a0)
	cmpi.w	#56*16,moveoffset(a0)
	bne.b	?end
	move.b	#1,dai2rmvflag
	clr.b	dai2flag(a0)
	clr.b	userflag(a0)
?end:
	rts

dai2_swl:
	tst.b	dai2flag(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.b	?end
	move.b	#1,dai2flag(a0)
?jump2:
	tst.w	moveoffset(a0)
	beq.b	?jump3
	subq.w	#2,moveoffset(a0)
?end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	#$80,d0
?jump:
	move.w	xposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,xposi(a0)
	rts
?jump3:
	addq.b	#1,userflag(a0)
	clr.b	dai2flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?end
	bset.b	#0,2(a2,d0.w)
	bra.b	?end

dai2_swr:
	tst.b	dai2flag(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	tst.b	(a2,d0.w)
	bpl.b	?end
	move.b	#1,dai2flag(a0)
?jump2:
*	moveq	#0,d0
*	move.b	sprvsize(a0),d0
*	add.w	d0,d0
	move.w	#$80,d0
	cmp.w	moveoffset(a0),d0
	beq.b	?jump3
	addq.w	#2,moveoffset(a0)
?end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	#$80,d0
?jump:
	move.w	xposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,xposi(a0)
	rts
?jump3:
	subq.b	#1,userflag(a0)
	clr.b	dai2flag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?end
	bclr.b	#0,2(a2,d0.w)
	bra.b	?end
;------------------------------------------------------------------------------
dai2_step_2:
	move.w	#$20/2,d1
	moveq	#0,d0
	move.b	sysdirec10,d0
	lsr.w	#1,d0
	move.w	sysdirspd10,d3
	bra.b	dai2_step
dai2_step_6:
	move.w	#$60/2,d1
	moveq	#0,d0
	move.b	sysdirec11,d0
	move.w	sysdirspd11,d3
	bra.b	dai2_step
dai2_step_a:
	move.w	#$a0/2,d1
	moveq	#0,d0
	move.b	sysdirec12,d0
	move.w	sysdirspd12,d3
	bra.b	dai2_step
dai2_step_e:
	move.w	#$e0/2,d1
	moveq	#0,d0
	move.b	sysdirec13,d0
	move.w	sysdirspd13,d3
dai2_step:
	tst.w	d3
	bne.b	?jump
	addq.b	#1,cddat(a0)
	andi.b	#3,cddat(a0)
?jump:
	move.b	cddat(a0),d2
	andi.b	#3,d2
	bne.b	dai2_step_r
dai2_step_u:
	sub.w	d1,d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	neg.w	d1
	add.w	yposi_m(a0),d1
	move.w	d1,yposi(a0)
	rts
dai2_step_r:
	subq.b	#1,d2
	bne.b	dai2_step_d
	subq.w	#1,d1
	sub.w	d1,d0
	neg.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	addq.w	#1,d1
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	rts
dai2_step_d:
	subq.b	#1,d2
	bne.b	dai2_step_l
	subq.w	#1,d1
	sub.w	d1,d0
	neg.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	addq.w	#1,d1
	add.w	yposi_m(a0),d1
	move.w	d1,yposi(a0)
	rts
dai2_step_l:
	sub.w	d1,d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	neg.w	d1
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	rts

;------------------------------------------------------------------------------
dai2pat:
	dc.w	dai2sp0-dai2pat
	dc.w	dai2sp1-dai2pat
	dc.w	dai2sp2-dai2pat
	dc.w	dai2sp3-dai2pat
	dc.w	dai2sp4-dai2pat
	dc.w	dai2sp5-dai2pat
	dc.w	dai2sp6-dai2pat
	dc.w	dai2sp7-dai2pat
dai2sp0	equ	$
; Z5DAI02          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$61,$f0

dai2sp1	equ	$
; Z5DAI02          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$04

	dc.b	$e0,$0f,$00,$61,$e0
	dc.b	$e0,$0f,$00,$61,$00
	dc.b	$00,$0f,$00,$61,$e0
	dc.b	$00,$0f,$00,$61,$00

dai2sp2	equ	$
; Z5DAI02          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$e0,$0f,$00,$61,$f0
	dc.b	$00,$0f,$00,$61,$f0

dai2sp3	equ	$
; Z5DAI03          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$04

	dc.b	$e6,$0f,$00,$81,$e0
	dc.b	$e6,$0f,$00,$81,$00
	dc.b	$00,$0f,$00,$81,$e0
	dc.b	$00,$0f,$00,$81,$00

dai2sp4	equ	$
; Z5DAI03          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$03

	dc.b	$d9,$0f,$00,$81,$f0
	dc.b	$f3,$0f,$00,$81,$f0
	dc.b	$0d,$0f,$00,$81,$f0

dai2sp5	equ	$
; UP_DOWN          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$21,$f0

dai2sp6	equ	$
; TOBIRA           Ｈサイズ 016 Ｖサイズ 064
	dc.b	$02

	dc.b	$e0,$07,$00,$00,$f8
	dc.b	$00,$07,$10,$00,$f8

dai2sp7	equ	$
;                  Ｈサイズ 032 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$0f,$00,$22,$c0
	dc.b	$f0,$0f,$00,$22,$e0
	dc.b	$f0,$0f,$00,$22,$00
	dc.b	$f0,$0f,$00,$22,$20

;------------------------------------------------------------------------------
	end
