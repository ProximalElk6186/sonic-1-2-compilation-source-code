	list off
	include	equ.lib
	include macro.lib
	list on

	.public	box,boxpat
	.extern	actionsub,frameout,patchg,speedset2,soundset
	.extern	emycol_d,emycol_d2,emycol_r,emycol_l,rideplayset2
	.extern	speedset,actwkchk,rideonset,ridechk,atariridechk,scronchk2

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
*	dc.w	boxmove2-box_move_tbl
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
	cmpi.b	#1,stageno
	bne.b	?jump0
	move.w	#$43e6-8,sproffset(a0)
?jump0:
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
	beq.b	?jump
	move.w	#$c2b8,sproffset(a0)
?jump:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?end
	bclr.b	#7,2(a2,d0.w)
	bset.b	#0,2(a2,d0.w)
	bne.w	frameout
?end:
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
	bne.b	?end
	bclr.b	#7,userflag(a0)
	move.w	xposi(a0),d0
	cmpi.w	#$a20,d0
	bcs.b	?end
	cmpi.w	#$aa0+1,d0
	bcc.b	?end
	move.w	rideposi,d0
	subi.w	#16+12,d0
	move.w	d0,yposi(a0)
	bset.b	#7,rideposi
	bset.b	#7,userflag(a0)
?end:
boxsub:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	bra.w	actionsub
?frameout:
boxdie:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	move.w	xposi_m(a0),xposi(a0)
	move.w	yposi_m(a0),yposi(a0)
	move.b	#word*2,r_no0(a0)
	bra.b	boxwait
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?end
	bclr.b	#0,2(a2,d0.w)
?end:
	bra.w	frameout
boxwait:
	bsr.w	scronchk2
	beq.b	?jump			;z=0:ok	z=1:no
	move.b	#word,r_no0(a0)
	clr.b	yoganflag(a0)
	clr.w	xspeed(a0)
	clr.w	yspeed(a0)
?jump:
	rts

boxmove2:
*溶岩に落ちた後の動き専用
	move.w	xposi(a0),-(sp)
	cmpi.b	#word*2,r_no1(a0)
	bcc.b	?jump0
	bsr.w	speedset2
?jump0:
	btst.b	#cd_jump,cddat(a0)
	beq.b	?jump1
	addi.w	#$0018,yspeed(a0)
	jsr	emycol_d
	tst.w	d1
	bpl.w	?jump01
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	bclr.b	#cd_jump,cddat(a0)
*	clr.b	r_no1(a0)
*	btst.b	#cd_rideon,cddat(a0)
*	beq.b	?jump02
*	move.b	#word,r_no1(a0)
*?jump02:
	move.w	(a1),d0
	andi.w	#$3ff,d0
	cmpi.w	#$16a,d0
	bcs.b	?jump01
	move.w	xspeed_m(a0),d0
	asr.w	#3,d0
	move.w	d0,xspeed(a0)
	move.b	#1,yoganflag(a0)
	clr.w	yposi+2(a0)
?jump01:
	bra.b	?main
?jump1:
	tst.w	xspeed(a0)
	beq.w	?jump3
	bmi.b	?jump
	moveq	#0,d3
	move.b	sprhsize(a0),d3
*	moveq	#16,d3
	jsr	emycol_r
	tst.w	d1
	bmi.b	?jump2
	bra.b	?main
?jump:
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	not.w	d3
*	moveq	#-17,d3
	jsr	emycol_l
	tst.w	d1
	bmi.b	?jump2
	bra.b	?main
?jump2:
	clr.w	xspeed(a0)
	bra.b	?main
?jump3:
	addi.l	#$02001,yposi(a0)
	cmp.b	#$a0,yposi+3(a0)
	bcc.b	?die
?main:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	(sp)+,d4
	bsr.w	pushmovesub
	bsr.b	?sub
	bra.w	boxsub
?die:
	move.w	(sp)+,d4
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
	bra.w	boxdie
?sub:
	cmpi.w	#$201,stageno
	bne.b	?sub2
	move.w	#-$20,d2
	cmpi.w	#$0db0+$20,xposi(a0)
	beq.b	?yogan
	cmpi.w	#$0ca0+$20,xposi(a0)
	beq.b	?yogan
	cmpi.w	#$0b80+$20,xposi(a0)		*$0b50+$20
	beq.b	?yogan
	rts
?sub2:
	cmpi.w	#$202,stageno
	bne.b	?end
	move.w	#$20,d2
	cmpi.w	#$0580-$20,xposi(a0)
	beq.b	?yogan
	cmpi.w	#$05e0-$20,xposi(a0)
	beq.b	?yogan
?end:
	rts
?yogan:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#myogan_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	add.w	d2,xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#16,yposi(a1)
	move.l	a0,actwkadr(a1)
?worknai:
	rts

pushmovesub:
	move.b	r_no1(a0),d0
	beq.w	?jump0
	subq.b	#word,d0
	bne.b	?jump00
*now riding
	bsr.w	ridechk
	btst.b	#cd_rideon,cddat(a1)
	bne.b	?jump1
	clr.b	r_no1(a0)
	rts
?jump1:
	move.w	d4,d2
	bra.w	rideplayset2
?jump00:
	subq.b	#word,d0
	bne.b	?jump10
*now fall down
*	movem.l	d1-d4,-(sp)
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	jsr	emycol_d
	tst.w	d1
	bpl.w	?jump01
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	clr.b	r_no1(a0)
*	btst.b	#cd_rideon,cddat(a0)
*	beq.b	?jump02
*	move.b	#word,r_no1(a0)
*?jump02:
	move.w	(a1),d0
	andi.w	#$3ff,d0
	cmpi.w	#$16a,d0
	bcs.b	?jump01
	move.w	xspeed_m(a0),d0
	asr.w	#3,d0
	move.w	d0,xspeed(a0)
	move.b	#1,yoganflag(a0)
	clr.w	yposi+2(a0)
?jump01:
	rts
?jump10:
*now sriding
	bsr.w	speedset2
	move.w	xposi(a0),d0
	andi.w	#$000c,d0
	bne.w	?end
	andi.w	#$fff0,xposi(a0)
	move.w	xspeed(a0),xspeed_m(a0)
	clr.w	xspeed(a0)
	subq.b	#word,r_no1(a0)
	rts
?jump0:
	bsr.w	atariridechk
	tst.w	d4
	beq.w	?jump5
	bmi.w	?jump5
	tst.b	yoganflag(a0)
	beq.b	?jump2
*	clr.w	xspeed(a0)
	bra.w	?end
?jump2:
	tst.w	d0
	beq.w	?end
	bmi.b	?jump3
	btst.b	#cd_right,cddat(a1)
	bne.w	?jump5
	move.w	d0,-(sp)
	moveq	#0,d3
	move.b	sprhsize(a0),d3
*	moveq	#16,d3
	jsr	emycol_r
	move.w	(sp)+,d0
	tst.w	d1
	bmi.w	?jump5
	addi.l	#$10000,xposi(a0)
	moveq	#1,d0
	move.w	#$40,d1
	bra.b	?jump4
?jump3:
	btst.b	#cd_left,cddat(a1)
	beq.b	?jump5
	move.w	d0,-(sp)
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	not.w	d3
*	moveq	#-17,d3
	jsr	emycol_l
	move.w	(sp)+,d0
	tst.w	d1
	bmi.b	?jump5
	subi.l	#$10000,xposi(a0)
	moveq	#-1,d0
	move.w	#-$40,d1
?jump4:
	lea	playerwk,a1
	add.w	d0,xposi(a1)
	move.w	d1,mspeed(a1)
*	move.w	#0,mspeed(a1)
	move.w	#0,xspeed(a1)
	move.w	d0,-(sp)
*	btst.b	#0,xposi+1(a0)
*	beq.b	?jump6
*	move.b	systemtimer+3,d0
*	andi.b	#$1f,d0
*	bne.b	?jump6
	move.w	#$a7,d0
	jsr	soundset
*?jump6:
	move.w	(sp)+,d0
	tst.b	userflag(a0)
	bmi.b	?jump5
	move.w	d0,-(sp)
	jsr	emycol_d
	move.w	(sp)+,d0
	cmpi.w	#4,d1
	ble.b	?jump9
	move.w	#$400,xspeed(a0)
	tst.w	d0
	bpl.b	?jump99
	neg.w	xspeed(a0)
?jump99:
	move.b	#word*3,r_no1(a0)
	bra.b	?jump5
?jump9:
	add.w	d1,yposi(a0)
?jump5:
?end:
	rts
;------------------------------------------------------------------------------
boxpat:
	dc.w	boxsp0-boxpat
	dc.w	boxsp1-boxpat
boxsp0	equ	$
;                  Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$08,$f0

boxsp1	equ	$
;                  Ｈサイズ 032 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$0f,$00,$08,$c0
	dc.b	$f0,$0f,$00,$08,$e0
	dc.b	$f0,$0f,$00,$08,$00
	dc.b	$f0,$0f,$00,$08,$20

;------------------------------------------------------------------------------
	end
