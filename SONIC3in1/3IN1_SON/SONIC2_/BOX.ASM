;	addsym
	nolist
	include	"equ.lib"
	include "macro.lib"
	list

	section	code

	xdef	box,boxpat
	xref	actionsub,frameout,patchg,speedset2,soundset,dualmodesub
	xref	emycol_d,emycol_d2,emycol_r,emycol_l,rideplayset2
	xref	speedset,actwkchk,rideonset,ridechk,atariridechk,scronchk2

xspeed_m	equ	$30
yoganflag	equ	$32
xposi_m		equ	$34
yposi_m		equ	$36
actwkadr	equ	$3c
*	globals	on
;------------------------------------------------------------------------------
box:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	box_move_tbl(pc,d0.w),d1
	jmp	box_move_tbl(pc,d1.w)
box_move_tbl:
	dc.w	boxinit-box_move_tbl
	dc.w	boxmove-box_move_tbl
	dc.w	boxwait-box_move_tbl
boxinittbl:
	dc.b	$20/2,0
	dc.b	$80/2,1
boxinit:
	addq.b	#word,r_no0(a0)
	move.b	#15,sprvs(a0)
	move.b	#15,sprhs(a0)
	move.l	#boxpat,patbase(a0)
	move.w	#$42b8,sproffset(a0)
	cmpi.b	#2-1,stageno
	bne.s	.jump0
	move.w	#$43e6-8,sproffset(a0)
.jump0:
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	andi.w	#$0e,d0
	lea	boxinittbl(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2)+,patno(a0)
	tst.b	userflag(a0)
	beq.s	.jump
	move.w	#$c2b8,sproffset(a0)
.jump:
	bsr.w	dualmodesub
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.end
	bclr.b	#7,2(a2,d0.w)
	bset.b	#0,2(a2,d0.w)
	bne.w	frameout
.end:
boxmove:
	tst.b	yoganflag(a0)
	bne.w	boxmove2
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	bsr.w	pushmovesub
	cmpi.w	#$200,stageno
	bne.s	.end
	bclr.b	#7,userflag(a0)
	move.w	xposi(a0),d0
	cmpi.w	#$a20,d0
	bcs.s	.end
	cmpi.w	#$aa0+1,d0
	bcc.s	.end
	move.w	rideposi,d0
	subi.w	#16+12,d0
	move.w	d0,yposi(a0)
	bset.b	#7,rideposi
	bset.b	#7,userflag(a0)
.end:
boxsub:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.s	boxdie2
	bra.w	actionsub
boxdie:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.s	.frameout
	move.w	xposi_m(a0),xposi(a0)
	move.w	yposi_m(a0),yposi(a0)
	move.b	#word*2,r_no0(a0)
	bra.s	boxwait
.frameout:
boxdie2:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.end
	bclr.b	#0,2(a2,d0.w)
.end:
	bra.w	frameout
boxwait:
	bsr.w	scronchk2
	beq.s	.jump			;z=0:ok	z=1:no
	move.b	#word,r_no0(a0)
	clr.b	yoganflag(a0)
	clr.w	xspeed(a0)
	clr.w	yspeed(a0)
.jump:
	rts

boxmove2:
*溶岩に落ちた後の動き専用
	move.w	xposi(a0),-(sp)
	cmpi.b	#word*2,r_no1(a0)
	bcc.s	.jump0
	bsr.w	speedset2
.jump0:
	btst.b	#cd_jump,cddat(a0)
	beq.s	.jump1
	addi.w	#$0018,yspeed(a0)
	jsr	emycol_d
	tst.w	d1
	bpl.w	.jump01
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	bclr.b	#cd_jump,cddat(a0)

	move.w	(a1),d0
	andi.w	#$3ff,d0
	cmpi.w	#$16a,d0
	bcs.s	.jump01
	move.w	xspeed_m(a0),d0
	asr.w	#3,d0
	move.w	d0,xspeed(a0)
	move.b	#1,yoganflag(a0)
	clr.w	yposi+2(a0)
.jump01:
	bra.s	.main
.jump1:
	tst.w	xspeed(a0)
	beq.w	.jump3
	bmi.s	.jump
	moveq	#0,d3
	move.b	sprhsize(a0),d3
*	moveq	#16,d3
	jsr	emycol_r
	tst.w	d1
	bmi.s	.jump2
	bra.s	.main
.jump:
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	not.w	d3
*	moveq	#-17,d3
	jsr	emycol_l
	tst.w	d1
	bmi.s	.jump2
	bra.s	.main
.jump2:
	clr.w	xspeed(a0)
	bra.s	.main
.jump3:
	addi.l	#$02001,yposi(a0)
	cmp.b	#$a0,yposi+3(a0)
	bcc.s	.die
.main:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	(sp)+,d4
	bsr.w	pushmovesub
*	bsr.s	.sub
	bra.w	boxsub
.die:
	move.w	(sp)+,d4
	bclr.b	#cd_rideon,playerwk+cddat
	bclr.b	#cd_rideon,playerwk2+cddat
	bclr.b	#cd_rideon,cddat(a0)
	bra.w	boxdie
.sub:
	cmpi.w	#$201,stageno
	bne.s	.sub2
	move.w	#-$20,d2
	cmpi.w	#$0db0+$20,xposi(a0)
	beq.s	.yogan
	cmpi.w	#$0ca0+$20,xposi(a0)
	beq.s	.yogan
	cmpi.w	#$0b80+$20,xposi(a0)		*$0b50+$20
	beq.s	.yogan
	rts
.sub2:
	cmpi.w	#$202,stageno
	bne.s	.end
	move.w	#$20,d2
	cmpi.w	#$0580-$20,xposi(a0)
	beq.s	.yogan
	cmpi.w	#$05e0-$20,xposi(a0)
	beq.s	.yogan
.end:
	rts
.yogan:
	bsr.w	actwkchk
	bne.s	.worknai		;z=0:ok	z=1:no
	move.b	#myogan_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	add.w	d2,xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#16,yposi(a1)
	move.l	a0,actwkadr(a1)
.worknai:
	rts

pushmovesub:
	move.b	r_no1(a0),d0
	beq.w	.jump0
	subq.b	#word,d0
	bne.s	.jump00
*now riding
	bsr.w	ridechk
	btst.b	#cd_rideon,cddat(a1)
	bne.s	.jump1
	clr.b	r_no1(a0)
	rts
.jump1:
	move.w	d4,d2
	bra.w	rideplayset2
.jump00:
	subq.b	#word,d0
	bne.s	.jump10
*now fall down
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	jsr	emycol_d
	tst.w	d1
	bpl.w	.jump01
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	clr.b	r_no1(a0)
	move.w	(a1),d0
	andi.w	#$3ff,d0
	cmpi.w	#$16a,d0
	bcs.s	.jump01
	move.w	xspeed_m(a0),d0
	asr.w	#3,d0
	move.w	d0,xspeed(a0)
	move.b	#1,yoganflag(a0)
	clr.w	yposi+2(a0)
.jump01:
	rts
.jump10:
*now sriding
	bsr.w	speedset2
	move.w	xposi(a0),d0
	andi.w	#$000c,d0
	bne.w	.end
	andi.w	#$fff0,xposi(a0)
	move.w	xspeed(a0),xspeed_m(a0)
	clr.w	xspeed(a0)
	subq.b	#word,r_no1(a0)
	rts
.jump0:
	bsr.w	atariridechk
	tst.w	d4
	beq.w	.jump5
	bmi.w	.jump5
	tst.b	yoganflag(a0)
	beq.s	.jump2
	bra.w	.end
.jump2:
	tst.w	d0
	beq.w	.end
	bmi.s	.jump3
	btst.b	#cd_right,cddat(a1)
	bne.w	.jump5
	move.w	d0,-(sp)
	moveq	#0,d3
	move.b	sprhsize(a0),d3
*	moveq	#16,d3
	jsr	emycol_r
	move.w	(sp)+,d0
	tst.w	d1
	bmi.w	.jump5
	addi.l	#$10000,xposi(a0)
	moveq	#1,d0
	move.w	#$40,d1
	bra.s	.jump4
.jump3:
	btst.b	#cd_left,cddat(a1)
	beq.s	.jump5
	move.w	d0,-(sp)
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	not.w	d3
*	moveq	#-17,d3
	jsr	emycol_l
	move.w	(sp)+,d0
	tst.w	d1
	bmi.s	.jump5
	subi.l	#$10000,xposi(a0)
	moveq	#-1,d0
	move.w	#-$40,d1
.jump4:
	lea	playerwk,a1
	add.w	d0,xposi(a1)
	move.w	d1,mspeed(a1)
*	move.w	#0,mspeed(a1)
	move.w	#0,xspeed(a1)
	move.w	d0,-(sp)
*	btst.b	#0,xposi+1(a0)
*	beq.s	.jump6
*	move.b	systemtimer+3,d0
*	andi.b	#$1f,d0
*	bne.s	.jump6
	move.w	#$a7,d0
	jsr	soundset
*.jump6:
	move.w	(sp)+,d0
	tst.b	userflag(a0)
	bmi.s	.jump5
	move.w	d0,-(sp)
	jsr	emycol_d
	move.w	(sp)+,d0
	cmpi.w	#4,d1
	ble.s	.jump9
	move.w	#$400,xspeed(a0)
	tst.w	d0
	bpl.s	.jump99
	neg.w	xspeed(a0)
.jump99:
	move.b	#word*3,r_no1(a0)
	bra.s	.jump5
.jump9:
	add.w	d1,yposi(a0)
.jump5:
.end:
	rts
;------------------------------------------------------------------------------
boxpat:
	dc.w	boxsp0-boxpat
	dc.w	boxsp1-boxpat
boxsp0:
;                  Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$01

	spno	$f0,$0f,$0008,$f0

boxsp1:
;                  Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$04

	spno	$f0,$0f,$0008,$c0
	spno	$f0,$0f,$0008,$e0
	spno	$f0,$0f,$0008,$00
	spno	$f0,$0f,$0008,$20

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
