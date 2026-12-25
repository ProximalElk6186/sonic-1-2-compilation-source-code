;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	mogura,mogurapat
	xref	actionsub,frameout,speedset,speedset2,fcol,patchg
	xref	emycol_d,emycol_d2,frameoutchk,dualmodesub

mogura_time	equ	$30
mogura_flag	equ	$32

*	globals	on
;------------------------------------------------------------------------------
mogura:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	mogura_move_tbl(pc,d0.w),d1
	jmp	mogura_move_tbl(pc,d1.w)
mogura_move_tbl:
	dc.w	mogurainit-mogura_move_tbl
	dc.w	moguramove-mogura_move_tbl
mogurainit:
	addq.b	#word,r_no0(a0)
	move.b	#19,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.l	#mogurapat,patbase(a0)
	move.w	#$04a6,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#5,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	addq.b	#word*3,r_no1(a0)
	move.b	#2,mstno(a0)

*	bset.b	#cd_left,cddat(a0)
*	bsr.w	speedset
*	jsr	emycol_d
*	tst.w	d1
*	bpl.s	.end
*	add.w	d1,yposi(a0)
*	move.w	#0,yspeed(a0)
*	addq.b	#word,r_no0(a0)
*.end:
*	rts
moguramove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	moguramove_tbl(pc,d0.w),d1
	jsr	moguramove_tbl(pc,d1.w)
	lea	mogurachg,a1
	bsr.w	patchg
	bra.w	frameoutchk
moguramove_tbl:
	dc.w	mogura_0-moguramove_tbl
	dc.w	mogura_1-moguramove_tbl
	dc.w	mogura_2-moguramove_tbl
	dc.w	mogura_3-moguramove_tbl
mogura_0:	;wait
	subq.w	#1,mogura_time(a0)
	bpl.s	.jump
	addq.b	#word,r_no1(a0)
	move.w	#16*4*4-1,mogura_time(a0)
	move.w	#$080,xspeed(a0)
	move.b	#1,mstno(a0)
	bchg.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	xspeed(a0)
.jump:
	rts

mogura_1:	;move
	subq.w	#1,mogura_time(a0)
	bmi.s	.jump2
	bsr.w	speedset2
	bchg.b	#0,mogura_flag(a0)
	bne.s	.jump1
	move.w	xposi(a0),d3
	addi.w	#12,d3
	btst.b	#cd_right,cddat(a0)
	bne.s	.jump
	subi.w	#12*2,d3
.jump:
	jsr	emycol_d2
	cmpi.w	#12,d1
	bge.s	.jump2
	rts
.jump1:
	jsr	emycol_d
	add.w	d1,yposi(a0)
	rts
.jump2:
	btst.b	#2,systemtimer+3
	beq.s	.jump3
	subq.b	#word,r_no1(a0)
	move.w	#60-1,mogura_time(a0)
	move.w	#$000,xspeed(a0)
	move.b	#0,mstno(a0)
	rts
.jump3:
	addq.b	#word,r_no1(a0)
	move.w	#-$400,yspeed(a0)
	move.b	#2,mstno(a0)
	rts
mogura_2:	;jump
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	bmi.s	.end
	move.b	#3,mstno(a0)
	jsr	emycol_d
	tst.w	d1
	bpl.s	.end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	move.b	#1,mstno(a0)
	move.w	#16*4*4-1,mogura_time(a0)
	subq.b	#word,r_no1(a0)
	bsr.w	mogurawaitsub
.end:
	rts
mogura_3:	;wait
	move.w	#$60,d2
	bsr.w	mogurawaitsub
	bcc.s	.end
	move.w	playerwk+yposi,d0
*	move.w	d0,plyposi(a0)
	sub.w	yposi(a0),d0
	bcc.s	.end
	cmpi.w	#-$080,d0
	bcs.s	.end
	tst.w	editmode
	bne.s	.end
	subq.b	#word,r_no1(a0)
	move.w	d1,xspeed(a0)
	move.w	#-$400,yspeed(a0)
*	move.b	#2,mstno(a0)
.end:
	rts
mogurawaitsub:
	move.w	#$080,d1
	bset.b	#cd_right,cddat(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.s	.jump
	neg.w	d0
	neg.w	d1
	bclr.b	#cd_right,cddat(a0)
.jump:
	cmp.w	d2,d0
*c = in  nc = out
	rts
;------------------------------------------------------------------------------
mogurachg:
	dc.w	mogurachg0-mogurachg,mogurachg1-mogurachg
	dc.w	mogurachg2-mogurachg,mogurachg3-mogurachg
*	dc.w	mogurachg4-mogurachg,mogurachg5-mogurachg
mogurachg0:
	dc.b	04-1	;timer
	dc.b	00,06,-1
mogurachg1:
	dc.b	04-1	;timer
	dc.b	00,01,-1
mogurachg2:
	dc.b	04-1	;timer
	dc.b	02,03,-1
mogurachg3:
	dc.b	04-1	;timer
	dc.b	04,-1
	even
;------------------------------------------------------------------------------
mogurapat:
	dc.w	mogurasp0-mogurapat
	dc.w	mogurasp1-mogurapat
	dc.w	mogurasp2-mogurapat
	dc.w	mogurasp3-mogurapat
	dc.w	mogurasp4-mogurapat
	dc.w	mogurasp5-mogurapat
	dc.w	mogurasp6-mogurapat

mogurasp0:
; S01              Ｈサイズ 024 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$0a,$00,$00,$f4-4
	dc.b	$04,$09,$00,$09,$f8-4

mogurasp1:
; S02              Ｈサイズ 024 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$0a,$00,$0f,$f4-4
	dc.b	$04,$09,$00,$18,$f8-4

mogurasp2:
; S03              Ｈサイズ 024 Ｖサイズ 048
	dc.b	$02

	dc.b	$e8,$0a,$00,$1e,$f8-4
	dc.b	$00,$0a,$00,$27,$f8-4

mogurasp3:
; S04              Ｈサイズ 024 Ｖサイズ 048
	dc.b	$02

	dc.b	$e8,$0a,$00,$30,$f8-4
	dc.b	$00,$0a,$00,$39,$f8-4

mogurasp4:
; S05              Ｈサイズ 024 Ｖサイズ 048
	dc.b	$02

	dc.b	$e8,$0a,$00,$0f,$f4-4
	dc.b	$00,$0a,$00,$42,$f8-4

mogurasp5:
; S06              Ｈサイズ 040 Ｖサイズ 024
	dc.b	$02

	dc.b	$f4,$06,$00,$4b,$ec-4
	dc.b	$f4,$0a,$00,$51,$fc-4

mogurasp6:
; S01              Ｈサイズ 024 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$0a,$00,$0f,$f4-4
	dc.b	$04,$09,$00,$09,$f8-4

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
