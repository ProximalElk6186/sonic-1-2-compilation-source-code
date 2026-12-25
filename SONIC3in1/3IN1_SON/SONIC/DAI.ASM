	list off
	include	equ.lib
	include macro.lib
	list on

	.public	dai,daipat,udaipat
	.extern	frameout,frameout2,speedset2,sinset,emycol_r,emycol_d
	.extern	actionsub,actwkchk,rideonchk,ridechk,rideplayset

xposi_m		equ	$30
yposi_m		equ	$32
daitimer	equ	$34
daiflag		equ	$36

*	globals	on

;------------------------------------------------------------------------------
dai:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	dai_move_tbl(pc,d0.w),d1
	jmp	dai_move_tbl(pc,d1.w)
dai_move_tbl:
	dc.w	daiinit-dai_move_tbl
	dc.w	daimove-dai_move_tbl
	dc.w	dairide-dai_move_tbl
daiinittbl:
	dc.b	$20/2,0
	dc.b	$40/2,1
	dc.b	$40/2,2
	dc.b	$80/2,3
	dc.b	$60/2,4
daiinit:
	addq.b	#word,r_no0(a0)
	move.l	#daipat,patbase(a0)
	move.w	#$42b8,sproffset(a0)
	cmpi.b	#2-1,stageno
	bne.b	?jump
	move.l	#udaipat,patbase(a0)
	move.w	#$43bc,sproffset(a0)
	move.b	#07,sprvs(a0)
?jump:
	cmpi.b	#6-1,stageno
	bne.b	?jump2
*	move.l	#daipat,patbase(a0)
	move.w	#$22c0,sproffset(a0)
	cmpi.b	#$28,userflag(a0)
	beq.b	?jump2
	move.w	#$4460,sproffset(a0)
?jump2:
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
daimove:
	bsr.w	daikind
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	rideonchk
	bra.b	daifoutchk
dairide:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	ridechk
	move.w	xposi(a0),-(sp)
	bsr.w	daikind
	move.w	(sp)+,d2
	jsr	rideplayset
daifoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
daikind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	add.w	d0,d0
	move.w	daikindtbl(pc,d0.w),d1
	jmp	daikindtbl(pc,d1.w)
daikindtbl:
	dc.w	dai_n-daikindtbl		;0
	dc.w	dai_lr-daikindtbl		;1
	dc.w	dai_wt-daikindtbl		;2
	dc.w	dai_rm-daikindtbl		;3
	dc.w	dai_wt-daikindtbl		;4
	dc.w	dai_rm2-daikindtbl		;5
	dc.w	dai_dm-daikindtbl		;6
	dc.w	dai_kwt-daikindtbl		;7
	dc.w	dai_ud-daikindtbl		;8
	dc.w	dai_wt-daikindtbl		;9
	dc.w	dai_rmv-daikindtbl		;10
dai_n:
	rts
dai_lr:
	move.b	sysdirec3,d0
	move.w	#$60,d1
dai_sub:
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	rts
dai_wt:
	cmpi.b	#word*2,r_no0(a0)
	bne.b	?end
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
	bsr.w	speedset2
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
	addq.l	#4,sp
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts
dai_ud:
	move.b	sysdirec7,d0
	move.w	#$80,d1
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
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

;------------------------------------------------------------------------------
daipat:
	dc.w	daisp0-daipat
	dc.w	daisp1-daipat
	dc.w	daisp2-daipat
	dc.w	daisp3-daipat
	dc.w	daisp4-daipat
daisp0	equ	$
; BLOCK2           Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8,$0f,$00,$08,$f0

daisp1	equ	$
; BLOCK2           Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f8,$0f,$00,$08,$e0
	dc.b	$f8,$0f,$00,$08,$00

daisp2	equ	$
; YUKA_A           Ｈサイズ 064 Ｖサイズ 024
	dc.b	$04

	dc.b	$f8,$0c,$20,$00,$e0
	dc.b	$00,$0d,$00,$04,$e0
	dc.b	$f8,$0c,$20,$00,$00
	dc.b	$00,$0d,$00,$04,$00

daisp3	equ	$
; YUKA_G           Ｈサイズ 064 Ｖサイズ 024
	dc.b	$04

	dc.b	$f8,$0e,$00,$00,$c0
	dc.b	$f8,$0e,$00,$03,$e0
	dc.b	$f8,$0e,$00,$03,$00
	dc.b	$f8,$0e,$08,$00,$20

daisp4	equ	$
; BLOCK2           Ｈサイズ 032 Ｖサイズ 032
	dc.b	$03

	dc.b	$f8,$0f,$00,$08,$d0
	dc.b	$f8,$0f,$00,$08,$f0
	dc.b	$f8,$0f,$00,$08,$10

udaipat:
	dc.w	udaisp0-udaipat
udaisp0	equ	$
; UGOKUDAI         Ｈサイズ 032 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$0d,$00,$00,$f0

;------------------------------------------------------------------------------
	end
