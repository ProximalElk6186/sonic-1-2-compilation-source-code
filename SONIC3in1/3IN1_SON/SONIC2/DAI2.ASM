;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	dai2,kdaipat		*,dai2pat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	emycol_d,emycol_d2,emycol_r,emycol_l,frameoutchkx
	xref	speedset,actwkchk,atariridesub,dualmodesub
	xref	tobirapat

cddat_stk	equ	$2e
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
	dc.b	$40/2,$18/2,1,0	;0:
	dc.b	$20/2,$20/2,0,0	;1:
*x000xxxx patno
*0xxxx000 move kind
*1xxx0000 switch
dai2init:
	addq.b	#word,r_no0(a0)
	move.l	#tobirapat,patbase(a0)
	move.w	#$6000,sproffset(a0)
	cmpi.b	#$0d,stageno
	bne.b	?jump
	move.l	#kdaipat,patbase(a0)
	move.w	#$6418,sproffset(a0)
?jump:
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#2,d0
	andi.w	#$1c,d0
	lea	dai2inittbl(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2)+,sprvsize(a0)
	move.b	(a2)+,patno(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	cddat(a0),cddat_stk(a0)

	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	subq.w	#8,d0
	bcs.b	?jump2
	lsl.w	#2,d0
	lea	sysdirspd10,a2
	lea	(a2,d0.w),a2
	tst.w	(a2)
	bpl.b	?jump2
	bchg.b	#0,cddat_stk(a0)
?jump2:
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
	jsr	atariridesub	;@@@	bsr.w	atariridesub
?jump:
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx

dai2kindtbl:
	dc.w	dai2_stop-dai2kindtbl	;0
	dc.w	dai2_lr4-dai2kindtbl	;1
	dc.w	dai2_lr8-dai2kindtbl	;2
	dc.w	dai2_ud4-dai2kindtbl	;3
	dc.w	dai2_ud8-dai2kindtbl	;4
	dc.w	dai2_wave-dai2kindtbl	;5
	dc.w	dai2_dm-dai2kindtbl	;6
	dc.w	dai2_dm2-dai2kindtbl	;7

	dc.w	dai2_step_2-dai2kindtbl	;8
	dc.w	dai2_step_6-dai2kindtbl	;9
	dc.w	dai2_step_a-dai2kindtbl	;a
	dc.w	dai2_step_e-dai2kindtbl	;b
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
dai2_wave:
	move.b	sysdirec0,d0
	lsr.w	#1,d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	move.b	cddat(a0),d1
	andi.b	#$18,d1
	beq.b	?jump
	addq.b	#1,userflag(a0)
?jump:
	rts
dai2_dm:
	move.l	yposi(a0),d3
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d3,yposi(a0)
	addi.w	#$0008,yspeed(a0)
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	bcc.b	?end
	move.b	#0,userflag(a0)
?end:
	rts
dai2_dm2:
	tst.b	dai2flag(a0)
	bne.b	?jump0
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?end
	move.b	#8,dai2flag(a0)
?jump0:
	jsr	speedset2	;@@@	bsr.w	speedset2
	andi.w	#$7ff,yposi(a0)
	cmpi.w	#$2a8,yspeed(a0)
	bne.b	?jump1
	neg.b	dai2flag(a0)
?jump1:
	move.b	dai2flag(a0),d1
	ext.w	d1
	add.w	d1,yspeed(a0)
	bne.b	?jump2
	clr.b	userflag(a0)
?jump2:
?end:
	rts
*	moveq	#8,d1
*	move.w	yposi_m(a0),d0
*	addi.w	#14*8,d0
*	cmp.w	yposi(a0),d0
*	bcc.b	?jump
*	neg.w	d1
*?jump:
*	add.w	d1,yspeed(a0)
*	subi.w	#12*8,d0
*	cmp.w	yposi(a0),d0
*	bne.b	?jump2
*	clr.w	yspeed(a0)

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
	addq.b	#1,cddat_stk(a0)
	andi.b	#3,cddat_stk(a0)
?jump:
	move.b	cddat_stk(a0),d2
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
kdaipat:
	dc.w	kdaisp00-kdaipat
kdaisp00:
; K-DAI            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
*	moveq	#0,d0
*	move.b	(a2),d0
*	add.w	d0,d0
*	move.w	d0,moveoffset(a0)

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
