	list off
	include	equ.lib
	include macro.lib
	list on

	.public	shooter
	.extern	frameout,speedset2,soundset,frameoutchk,sinset

movetimer	equ	$2e
shooter_timer	equ	$30
shooter_direc	equ	$32
shooter_flag	equ	$34
movexposi	equ	$36		;2:
moveyposi	equ	$38		;2:
movecnt		equ	$3a		;2:
moveadr		equ	$3c		;4:

*	globals	on

;------------------------------------------------------------------------------
shooter:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	shooter_move_tbl(pc,d0.w),d1
	jsr	shooter_move_tbl(pc,d1.w)
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	rts
?frameout:
	jmp	frameout
shooter_move_tbl:
	dc.w	shooterinit-shooter_move_tbl
	dc.w	shootermove-shooter_move_tbl
	dc.w	shootermove2-shooter_move_tbl
	dc.w	shootermove3-shooter_move_tbl
shooterinit:
	addq.b	#word,r_no0(a0)
	move.b	userflag(a0),d0
	add.w	d0,d0
	andi.w	#$0f*2,d0
	lea	shooterpositbl(pc),a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,movecnt(a0)
	move.l	a2,moveadr(a0)
	move.w	(a2)+,movexposi(a0)
	move.w	(a2)+,moveyposi(a0)
*	addq.b	#4,movecnt(a0)
*	bsr.w	shooterspdset
shootermove:
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	addi.w	#$10-1,d0
?jump:
	cmpi.w	#$10,d0
	bcc.b	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	addi.w	#$20,d1
	cmpi.w	#$40,d1
	bcc.b	?end
	tst.b	playerflag
	bne.b	?end
	cmpi.b	#7,userflag(a0)
	bne.b	?jump2
	cmpi.w	#50,plring
	bcs.b	?end
?jump2:
	addq.b	#word,r_no0(a0)
	move.b	#$81,playerflag
	move.b	#2,mstno(a1)
	move.w	#$800,mspeed(a1)
	move.w	#$000,xspeed(a1)
	move.w	#$000,yspeed(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	clr.b	shooter_direc(a0)
	move.w	#$be,d0
	jsr	soundset
?end:
	rts
shootermove2:
	lea	playerwk,a1
	move.b	shooter_direc(a0),d0
	addq.b	#2,shooter_direc(a0)
	jsr	sinset
	asr.w	#5,d0
	move.w	yposi(a0),d2
	sub.w	d0,d2
	move.w	d2,yposi(a1)
	cmpi.b	#$80,shooter_direc(a0)
	bne.b	?end
*	move.w	#$000,xspeed(a1)
*	move.w	#$800,yspeed(a1)
*	tst.b	userflag(a0)
*	beq.b	?jump
*	move.w	#-$c00,yspeed(a1)
*?jump:
*	clr.b	playerflag
	bsr.w	shooterspdset
*	move.w	#08,shooter_timer(a0)
	addq.b	#word,r_no0(a0)
	move.w	#$bc,d0
	jsr	soundset
?end:
	rts
shootermove3:
	addq.l	#4,sp
	lea	playerwk,a1
	subq.b	#1,movetimer(a0)
	bpl.b	?jump3
*	move.w	xposi(a1),d0
*	cmp.w	movexposi(a0),d0
*	bne.b	?jump3
*	move.w	yposi(a1),d0
*	cmp.w	moveyposi(a0),d0
*	bne.b	?jump3
?jump1:
	move.w	movexposi(a0),xposi(a1)
	move.w	moveyposi(a0),yposi(a1)
*	andi.w	#$7ff,yposi(a1)
	moveq	#0,d1
	move.b	movecnt(a0),d1
	addq.b	#4,d1
	cmp.b	movecnt+1(a0),d1
	bcs.b	?jump2
	moveq	#0,d1
	bra.b	?end
?jump2:
	move.b	d1,movecnt(a0)
	movea.l	moveadr(a0),a2
	move.w	0(a2,d1.w),movexposi(a0)
	move.w	2(a2,d1.w),moveyposi(a0)
	bra.w	shooterspdset
?jump3:
	move.l	xposi(a1),d2
	move.l	yposi(a1),d3
	move.w	xspeed(a1),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a1),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi(a1)
	move.l	d3,yposi(a1)
	rts
?end:
	andi.w	#$7ff,yposi(a1)
	clr.b	r_no0(a0)
	clr.b	playerflag
	move.w	#$000,xspeed(a1)
	move.w	#$200,yspeed(a1)
*	subq.w	#1,shooter_timer(a0)
*	bpl.b	?end
*	move.w	#-$200,xspeed(a1)
*	move.w	#$000,yspeed(a1)
*	move.b	#word,r_no0(a0)
	rts

shooterspdset:
	moveq	#0,d0
	move.w	#$1000,d2
	move.w	movexposi(a0),d0
	sub.w	xposi(a1),d0
	bge.b	?jump
	neg.w	d0
	neg.w	d2
?jump:
	moveq	#0,d1
	move.w	#$1000,d3
	move.w	moveyposi(a0),d1
	sub.w	yposi(a1),d1
	bge.b	?jump2
	neg.w	d1
	neg.w	d3
?jump2:
	cmp.w	d0,d1
	bcs.b	?yposi	*x>y
?xposi:
	moveq	#0,d1
	move.w	moveyposi(a0),d1
	sub.w	yposi(a1),d1
	swap	d1
	divs	d3,d1
*$0200 0007
	moveq	#0,d0
	move.w	movexposi(a0),d0
	sub.w	xposi(a1),d0
	beq.b	?xposi2
	swap	d0
	divs	d1,d0
?xposi2:
	move.w	d0,xspeed(a1)
	move.w	d3,yspeed(a1)
	tst.w	d1
	bpl.b	?xposi3
	neg.w	d1
?xposi3:
	move.w	d1,movetimer(a0)
	rts
?yposi:
	moveq	#0,d0
	move.w	movexposi(a0),d0
	sub.w	xposi(a1),d0
	swap	d0
	divs	d2,d0
*$0200 0007
	moveq	#0,d1
	move.w	moveyposi(a0),d1
	sub.w	yposi(a1),d1
	beq.b	?yposi2
	swap	d1
	divs	d0,d1
?yposi2:
	move.w	d1,yspeed(a1)
	move.w	d2,xspeed(a1)
	tst.w	d0
	bpl.b	?yposi3
	neg.w	d0
?yposi3:
	move.w	d0,movetimer(a0)
	rts
shooterpositbl:
	dc.w	shooterposi_0-shooterpositbl
	dc.w	shooterposi_1-shooterpositbl
	dc.w	shooterposi_2-shooterpositbl
	dc.w	shooterposi_3-shooterpositbl
	dc.w	shooterposi_4-shooterpositbl
	dc.w	shooterposi_5-shooterpositbl
	dc.w	shooterposi_6-shooterpositbl
	dc.w	shooterposi_7-shooterpositbl

shooterposi_0:
	dc.w	1*4
*	dc.w	$0794,$0690
	dc.w	$0794,$018c+$0800
shooterposi_1:
	dc.w	1*4
*	dc.w	$0094,$0190
	dc.w	$0094,$038c
shooterposi_2:
	dc.w	7*4
*	dc.w	$0794,$0390
	dc.w	$0794,$02e8
	dc.w	$07a4,$02c0
	dc.w	$07d0,$02ac
	dc.w	$0858,$02ac
	dc.w	$0884,$0298
	dc.w	$0894,$0270
	dc.w	$0894,$0190
shooterposi_3:
	dc.w	1*4
*	dc.w	$0894,$0590
	dc.w	$0894,$0690
shooterposi_4:
	dc.w	7*4
*	dc.w	$1194,$0390
	dc.w	$1194,$0470	*-$10 $028
*118c 480
*1184 490
	dc.w	$1184,$0498	*-$2c $014
*1174 4a2
*1164 4ac
	dc.w	$1158,$04ac
	dc.w	$0fd0,$04ac
	dc.w	$0fa4,$04c0
	dc.w	$0f94,$04e8
	dc.w	$0f94,$0590
shooterposi_5:
	dc.w	1*4
*	dc.w	$1294,$0690
	dc.w	$1294,$0490
shooterposi_6:
	dc.w	7*4
*	dc.w	$1594,$0090
	dc.w	$1594,$ffe8	*$07e8
	dc.w	$1584,$ffc0
	dc.w	$1560,$ffac
	dc.w	$14d0,$ffac
	dc.w	$14a4,$ff98
	dc.w	$1494,$ff70
	dc.w	$1494,$fd90
shooterposi_7:
	dc.w	1*4
*	dc.w	$0894,$0190
	dc.w	$0894,$0090

;------------------------------------------------------------------------------
	end

	swap	d0
	move.w	d0,xposi+2(a1)
	clr.w	yposi+2(a1)
	ext.l	d1
	asl.l	#8,d1
	divs	d3,d1	*y/yspeed
	swap	d1
	asr.w	#8,d1
	add.w	d1,yposi(a1)

?yposi:
	move.w	yposi(a1),d1
	sub.w	moveyposi(a0),d1
	beq.b	?yposi2
	ext.l	d1
	asl.l	#8,d1
	divs	d0,d1	*y/x
	neg.w	d1
?yposi2:
	move.w	d1,yspeed(a1)
	move.w	d2,xspeed(a1)
	swap	d1
	move.w	d1,yposi+2(a1)
	clr.w	xposi+2(a1)
	ext.l	d0
	asl.l	#8,d0
	divs	d2,d0	*y/yspeed
	swap	d0
	asr.w	#8,d0
	add.w	d0,xposi(a1)
	rts


	cmp.w	d0,d1
	bcs.b	?yposi	*x>y
?xposi:
	move.w	moveyposi(a0),d1
	sub.w	yposi(a1),d1
	ext.l	d1
	asl.l	#8,d1
	divs	d3,d1
*$0200 0007
	move.w	movexposi(a0),d0
	sub.w	xposi(a1),d0
	beq.b	?xposi2
	ext.l	d0
	asl.l	#8,d0
*	swap	d1
*	sub.w	d1,d0
*	swap	d1
	divs	d1,d0
*	neg.w	d0
	nop
?xposi2:
	move.w	d0,xspeed(a1)
	move.w	d3,yspeed(a1)
	tst.w	d1
	bpl.b	?xposi3
	neg.w	d1
?xposi3:
	move.w	d1,movetimer(a0)
	rts
?yposi:
	move.w	movexposi(a0),d0
	sub.w	xposi(a1),d0
	ext.l	d0
	asl.l	#8,d0
	divs	d2,d0
*$0200 0007
	move.w	moveyposi(a0),d1
	sub.w	yposi(a1),d1
	beq.b	?yposi2
	ext.l	d1
	asl.l	#8,d1
*	swap	d0
*	sub.w	d0,d1
*	swap	d0
	divs	d0,d1
*	neg.w	d1
	nop
?yposi2:
	move.w	d1,yspeed(a1)
	move.w	d2,xspeed(a1)
	tst.w	d0
	bpl.b	?yposi3
	neg.w	d0
?yposi3:
	move.w	d0,movetimer(a0)
	rts
