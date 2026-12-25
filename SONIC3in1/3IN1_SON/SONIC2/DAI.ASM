;;;	addsym
;;;	nolist
	include	equ.lib
	include	y_equ.lib
	include macro.lib
;;;	list

	xdef	dai,daipat
	xref	frameout,frameout2,speedset2,sinset,emycol_r,emycol_d
	xref	actionsub,actwkchk,ridechksub,dualmodesub

xposi_m		equ	$30
yposi_m		equ	$32
daitimer	equ	$34
daiflag		equ	$36

;------------------------------------------------------------------------------
dai:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	dai_move_tbl(pc,d0.w),d1
	jmp	dai_move_tbl(pc,d1.w)
dai_move_tbl:
	dc.w	daiinit-dai_move_tbl
	dc.w	daimove-dai_move_tbl
daiinittbl:
	dc.b	$40/2,0
	dc.b	$30/2,1
	dc.b	$80/2,2
	dc.b	$40/2,3
daiinit:
	addq.b	#word,r_no0(a0)
	move.l	#daipat,patbase(a0)
	move.w	#$63a0,sproffset(a0)
	cmpi.b	#$0a,stageno
	bne.b	?jump
	move.w	#$62f4,sproffset(a0)
?jump:
	cmpi.b	#$06,stageno		;sky fortress zone
	bne.b	?jump1
	move.w	#dai_vram,sproffset(a0)
?jump1:
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.w	#$1e,d0
	lea	daiinittbl(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2)+,patno(a0)
	move.b	#4,sprpri(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	andi.b	#$0f,userflag(a0)
	cmpi.b	#$03,userflag(a0)
	bne.b	?jump2
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump3
?jump2:
	cmpi.b	#$07,userflag(a0)
	bne.b	?end
?jump3:
	subi.w	#24*8,yposi(a0)
?end:
daimove:
	move.w	xposi(a0),-(sp)
	bsr.w	daikind
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	move.w	#$11,d3
	move.w	(sp)+,d4
	jsr	ridechksub	;@@@	bsr.w	ridechksub
daifoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
	jmp	actionsub	;@@@	bra.w	actionsub
daikind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	add.w	d0,d0
	move.w	daikindtbl(pc,d0.w),d1
	jmp	daikindtbl(pc,d1.w)
daikindtbl:
	dc.w	dai_lr-daikindtbl		;0
	dc.w	dai_lr2-daikindtbl		;1
	dc.w	dai_ud-daikindtbl		;2
	dc.w	dai_wt-daikindtbl		;3
	dc.w	dai_um-daikindtbl		;4
	dc.w	dai_stop-daikindtbl		;5
	dc.w	dai_ud2-daikindtbl		;6 use
	dc.w	dai_ud2-daikindtbl		;7 use

	dc.w	dai_l_turn-daikindtbl		;8
	dc.w	dai_l_turn-daikindtbl		;9
	dc.w	dai_l_turn-daikindtbl		;a
	dc.w	dai_l_turn-daikindtbl		;b
	dc.w	dai_r_turn-daikindtbl		;c
	dc.w	dai_r_turn-daikindtbl		;d
	dc.w	dai_r_turn-daikindtbl		;e
	dc.w	dai_r_turn-daikindtbl		;f

;	dc.w	dai_wt-daikindtbl		;2
;	dc.w	dai_rm-daikindtbl		;3
;	dc.w	dai_wt-daikindtbl		;4
;	dc.w	dai_rm2-daikindtbl		;5
;	dc.w	dai_dm-daikindtbl		;6
;	dc.w	dai_kwt-daikindtbl		;7
;	dc.w	dai_wt-daikindtbl		;9
;	dc.w	dai_rmv-daikindtbl		;10
dai_lr:
	move.b	sysdirec2,d0
	move.w	#$40,d1
	bra.b	dai_lr_sub
dai_lr2:
	move.b	sysdirec3,d0
	move.w	#$60,d1
dai_lr_sub:
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	rts

dai_ud:
	move.b	sysdirec7,d0
	move.w	#$80,d1
dai_ud_sub:
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
	rts

dai_wt:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?end
	addq.b	#1,userflag(a0)
?end:
	rts
dai_um:
	jsr	speedset2	;@@@	bsr.w	speedset2
	moveq	#8,d1
	move.w	yposi_m(a0),d0
	subi.w	#12*8,d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump
	neg.w	d1
?jump:
	add.w	d1,yspeed(a0)
*	subi.w	#12*8,d0
*	cmp.w	yposi(a0),d0
	bne.b	?jump2
*	clr.w	yspeed(a0)
	addq.b	#1,userflag(a0)
?jump2:
dai_stop:
	rts
dai_ud2:
	jsr	speedset2	;@@@	bsr.w	speedset2
	moveq	#8,d1
	move.w	yposi_m(a0),d0
	subi.w	#12*8,d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump
	neg.w	d1
?jump:
	add.w	d1,yspeed(a0)
*	bne.b	?jump2
*	subq.b	#1,userflag(a0)
*?jump2:
	rts

dai_l_turn:
	move.b	sysdirec14,d1
	subi.b	#$40,d1
	ext.w	d1
	move.b	sysdirec15,d2
	subi.b	#$40,d2
	ext.w	d2
	btst.l	#1+1,d0
	beq.b	?jump
	neg.w	d1
	neg.w	d2
?jump:
	btst.l	#0+1,d0
	beq.b	?jump2
	neg.w	d1
	exg	d1,d2
?jump2:
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	add.w	yposi_m(a0),d2
	move.w	d2,yposi(a0)
	rts
dai_r_turn:
	move.b	sysdirec14,d1
	subi.b	#$40,d1
	ext.w	d1
	move.b	sysdirec15,d2
	subi.b	#$40,d2
	ext.w	d2
	btst.l	#1+1,d0
	beq.b	?jump
	neg.w	d1
	neg.w	d2
?jump:
	btst.l	#0+1,d0
	beq.b	?jump2
	neg.w	d1
	exg	d1,d2
?jump2:
	neg.w	d1
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	add.w	yposi_m(a0),d2
	move.w	d2,yposi(a0)
	rts


	ifnz	0
dai_wt:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?end
	addq.b	#1,userflag(a0)
?end:
	rts
dai_rm:
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	bsr.w	emycol_r
	tst.w	d1
	bmi.b	?jump
	addq.w	#1,xposi(a0)
	move.w	xposi(a0),xposi_m(a0)
	rts
?jump:
	clr.b	userflag(a0)
	rts
dai_rm2:
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	bsr.w	emycol_r
	tst.w	d1
	bmi.b	?jump
	addq.w	#1,xposi(a0)
	move.w	xposi(a0),xposi_m(a0)
	rts
?jump:
	addq.b	#1,userflag(a0)
	rts
dai_dm:
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	bsr.w	emycol_d
	tst.w	d1
	bpl.w	?jump
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	clr.b	userflag(a0)
?jump:
	rts
dai_kwt:
	tst.b	switchflag+2
	beq.b	?end
	subq.b	#3,userflag(a0)
?end:
	addq.l	#6,sp
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
	rts
dai_rmv:
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	add.w	d3,d3
	moveq	#8,d1
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	neg.w	d1
	neg.w	d3
?jump0:
	tst.w	daiflag(a0)
	bne.b	?jump2
	move.w	xposi(a0),d0
	sub.w	xposi_m(a0),d0
	cmp.w	d3,d0
	beq.b	?jump
	add.w	d1,xposi(a0)
	move.w	#5*60,daitimer(a0)
	rts
?jump:
	subq.w	#1,daitimer(a0)
	bne.b	?end
	move.w	#1,daiflag(a0)
?end:
	rts
?jump2:
	move.w	xposi(a0),d0
	sub.w	xposi_m(a0),d0
	beq.b	?jump3
	sub.w	d1,xposi(a0)
	rts
?jump3:
	clr.w	daiflag(a0)
	subq.b	#1,userflag(a0)
	rts

	endif
;------------------------------------------------------------------------------
daipat:
	dc.w	dai0dsp00-daipat
	dc.w	dai0dsp01-daipat
	dc.w	dai0asp00-daipat
	dc.w	dai_pt00-daipat
dai0dsp00:
; DAI              Hsize 064 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$0000,$e0
	spno	$f0,$0f,$0800,$00

dai0dsp01:
; DAI              Hsize 064 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0b,$0000,$e8
	spno	$f0,$0b,$0800,$00

dai0asp00:
; PLAT_LG          Hsize 064 Vsize 024
	dc.b	$00,$04

	spno	$f0,$0e,$0000,$c0
	spno	$f0,$0e,$000c,$e0
	spno	$f0,$0e,$080c,$00
	spno	$f0,$0e,$0800,$20

dai_pt00:
; DAI              Hsize 064 Vsize 024
	dc.b	$00,$02

	spno	$f0,$0e,$0000,$e0
	spno	$f0,$0e,$0800,$00

;------------------------------------------------------------------------------
frameout_:			;@@@
	jmp	frameout	;@@@
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
