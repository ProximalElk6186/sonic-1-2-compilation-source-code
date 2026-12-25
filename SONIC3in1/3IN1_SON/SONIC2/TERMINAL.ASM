;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	terminal,terminalspdset
	xref	frameout,speedset2,soundset,frameoutchkn

terminal_hsize	equ	$2a		;2:
terminal_mode	equ	$2c		;1:
terminal_mode2	equ	$36		;1:

moveflag	equ	$01		;1:
movetimer	equ	$02		;2:
movecnt		equ	$04		;2:
moveadr		equ	$06		;4:

playerflag	equ	$2a		;1: playerflag
jumpflag	equ	$3c		;1: jumpflag
;------------------------------------------------------------------------------
terminal:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	terminal_move_tbl(pc,d0.w),d1
	jsr	terminal_move_tbl(pc,d1.w)
	move.b	terminal_mode(a0),d0
	add.b	terminal_mode2(a0),d0
	beq.w	frameoutchkn_	;@@@	beq.w	frameoutchkn
	rts
frameoutchkn_:			;@@@
	jmp	frameoutchkn	;@@@

terminal_move_tbl:
	dc.w	terminalinit-terminal_move_tbl
	dc.w	terminalmove-terminal_move_tbl
terminalinittbl:
	dc.w	$00a0,$0100,$0120
terminalinit:
	addq.b	#word,r_no0(a0)
	move.b	userflag(a0),d0
	add.w	d0,d0
	andi.w	#$06,d0
	move.w	terminalinittbl(pc,d0.w),terminal_hsize(a0)
terminalmove:
	lea	playerwk,a1
	lea	terminal_mode(a0),a4
	bsr.b	?sub
	lea	playerwk2,a1
	lea	terminal_mode2(a0),a4
?sub:
	moveq	#0,d0
	move.b	(a4),d0
	move.w	terminalmove_tbl(pc,d0.w),d0
	jmp	terminalmove_tbl(pc,d0.w)
terminalmove_tbl:
	dc.w	terminalmove1-terminalmove_tbl
	dc.w	terminalmove2-terminalmove_tbl
	dc.w	terminalmove3-terminalmove_tbl
	dc.w	terminalmove4-terminalmove_tbl
terminalmove1:
	tst.w	editmode
	bne.w	?end
	move.w	terminal_hsize(a0),d2
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	cmp.w	d2,d0
	bcc.w	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	cmpi.w	#$80,d1
	bcc.w	?end
	cmpi.b	#32,mstno(a1)
	beq.w	?end
*	tst.b	playerflag(a1)
*	bne.w	?end

	moveq	#0,d3
	cmpi.w	#$a0,d2
	beq.b	?term1
	moveq	#8,d3
	cmpi.w	#$120,d2
	beq.b	?term1
	moveq	#4,d3
	neg.w	d0
	addi.w	#$100,d0
?term1:
	cmpi.w	#$80,d0
	bcs.b	?term12
	moveq	#0,d2
	move.b	userflag(a0),d0
	lsr.w	#2,d0
	andi.w	#$0f,d0
	move.b	?termtbl(pc,d0.w),d2
	cmpi.b	#2,d2
	bne.b	?term13
	move.b	pltime+2,d2
	andi.b	#1,d2
	bra.b	?term13
?termtbl:
	dc.b	2,2,2,2,2,2,2,2
	dc.b	2,2,0,2,0,1,2,1
?term12:
	moveq	#2,d2
	cmpi.w	#$40,d1
	bcc.b	?term13
	moveq	#3,d2
?term13:
	move.b	d2,moveflag(a4)
	add.w	d3,d2
	add.w	d2,d2
	andi.w	#$0f*2,d2
	lea	terminalpositbl(pc),a2
	adda.w	(a2,d2.w),a2
	move.w	(a2)+,movecnt(a4)
	subq.w	#4,movecnt(a4)
	move.w	(a2)+,d4
	add.w	xposi(a0),d4
	move.w	d4,xposi(a1)
	move.w	(a2)+,d5
	add.w	yposi(a0),d5
	move.w	d5,yposi(a1)
	move.l	a2,moveadr(a4)
	move.w	(a2)+,d4
	add.w	xposi(a0),d4		;movexposi
	move.w	(a2)+,d5
	add.w	yposi(a0),d5		;moveyposi

	addq.b	#word,(a4)
	move.b	#$81,playerflag(a1)
	move.b	#2,mstno(a1)
	move.w	#$800,mspeed(a1)
	move.w	#$000,xspeed(a1)
	move.w	#$000,yspeed(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	move.b	#0,jumpflag(a1)
	bclr.b	#7,sproffset(a1)
*	bset.b	#7,sproffset(a1)

	move.w	#$0800,d2
	bsr.w	terminalspdset
	move.w	#$be,d0
	jsr	soundset
?end:
	rts
terminalmove2:
*	addq.l	#4,sp
	subq.b	#1,movetimer(a4)
	bpl.b	?jump3

	move.l	moveadr(a4),a2
	move.w	(a2)+,d4
	add.w	xposi(a0),d4
	move.w	d4,xposi(a1)
	move.w	(a2)+,d5
	add.w	yposi(a0),d5
	move.w	d5,yposi(a1)

	tst.b	moveflag(a4)
	bpl.b	?jump2
	subq.w	#8,a2
?jump2:
	move.l	a2,moveadr(a4)

	subq.w	#4,movecnt(a4)
	beq.b	?end

	move.w	(a2)+,d4
	add.w	xposi(a0),d4
	move.w	(a2)+,d5
	add.w	yposi(a0),d5
	move.w	#$0800,d2
	bra.w	terminalspdset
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
	cmpi.b	#4,moveflag(a4)
	bcc.b	?jump
	move.b	userflag(a0),d0
	andi.w	#$fc,d0
	add.b	moveflag(a4),d0
	move.b	#4,moveflag(a4)
	move.b	terminalconnecttbl(pc,d0.w),d0
	bne.w	terminalconnect
?jump:
	andi.w	#$7ff,yposi(a1)
*	clr.b	(a4)
	move.b	#word*3,(a4)
	clr.b	playerflag(a1)
*	move.w	#$000,xspeed(a1)
*	move.w	#$000,yspeed(a1)
	move.w	#$bc,d0
	jmp	soundset
terminalconnecttbl:
	dc.b	002,001,000,000
	dc.b	-01,003,000,000
	dc.b	004,-02,000,000
	dc.b	-03,-04,000,000
	dc.b	-05,-05,000,000
	dc.b	007,006,000,000
	dc.b	-07,-06,000,000
	dc.b	008,009,000,000

	dc.b	-08,-09,000,000
	dc.b	011,010,000,000
	dc.b	012,000,000,000
	dc.b	-11,-10,000,000
	dc.b	-12,000,000,000
	dc.b	000,013,000,000
	dc.b	-13,014,000,000
	dc.b	000,-14,000,000

terminalmove3:
	subq.b	#1,movetimer(a4)
	bpl.b	?jump3

	move.l	moveadr(a4),a2
	move.w	(a2)+,d4
	move.w	d4,xposi(a1)
	move.w	(a2)+,d5
	move.w	d5,yposi(a1)

	tst.b	moveflag(a4)
	bpl.b	?jump2
	subq.w	#8,a2
?jump2:
	move.l	a2,moveadr(a4)

	subq.w	#4,movecnt(a4)
	beq.b	?end

	move.w	(a2)+,d4
	move.w	(a2)+,d5
	move.w	#$0800,d2
	bra.w	terminalspdset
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
	clr.b	(a4)
*	move.b	#word*3,(a4)
*	clr.b	playerflag(a1)
*	move.w	#$000,xspeed(a1)
*	move.w	#$000,yspeed(a1)
	move.w	#$bc,d0
	jmp	soundset

terminalmove4:
	move.w	terminal_hsize(a0),d2
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	cmp.w	d2,d0
	bcc.w	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	cmpi.w	#$80,d1
	bcc.w	?end
	rts
?end:
	clr.b	(a4)
	rts

terminalconnect:
	bpl.b	?jump
	neg.b	d0
	move.b	#-4,moveflag(a4)
	add.w	d0,d0
	lea	terminallinetbl,a2
	adda.w	(a2,d0.w),a2

	move.w	(a2)+,d0
	subq.w	#4,d0
	move.w	d0,movecnt(a4)
	lea	(a2,d0.w),a2
	move.w	(a2)+,d4
	move.w	d4,xposi(a1)
	move.w	(a2)+,d5
	move.w	d5,yposi(a1)
	subq.w	#8,a2
	bra.b	?jump2
?jump:
	add.w	d0,d0
	lea	terminallinetbl,a2
	adda.w	(a2,d0.w),a2

	move.w	(a2)+,movecnt(a4)
	subq.w	#4,movecnt(a4)

	move.w	(a2)+,d4
	move.w	d4,xposi(a1)
	move.w	(a2)+,d5
	move.w	d5,yposi(a1)
?jump2:
	move.l	a2,moveadr(a4)
	move.w	(a2)+,d4
	move.w	(a2)+,d5
	move.w	#$0800,d2
	bsr.w	terminalspdset
	move.w	#$be,d0
	jsr	soundset
	addq.b	#word,(a4)
	rts

terminalspdset:
	moveq	#0,d0
*	move.w	#$0800,d2
	move.w	d2,d3
	move.w	d4,d0			;movexposi(a0),d0
	sub.w	xposi(a1),d0
	bge.b	?jump
	neg.w	d0
	neg.w	d2
?jump:
	moveq	#0,d1
*	move.w	#$1000,d3
	move.w	d5,d1			;moveyposi(a0),d1
	sub.w	yposi(a1),d1
	bge.b	?jump2
	neg.w	d1
	neg.w	d3
?jump2:
	cmp.w	d0,d1
	bcs.b	?yposi	*x>y
?xposi:
	moveq	#0,d1
	move.w	d5,d1			;moveyposi(a0),d1
	sub.w	yposi(a1),d1
	swap	d1
	divs	d3,d1
*$0200 0007
	moveq	#0,d0
	move.w	d4,d0			;movexposi(a0),d0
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
	move.w	d1,movetimer(a4)
	rts
?yposi:
	moveq	#0,d0
	move.w	d4,d0			;movexposi(a0),d0
	sub.w	xposi(a1),d0
	swap	d0
	divs	d2,d0
*$0200 0007
	moveq	#0,d1
	move.w	d5,d1			;moveyposi(a0),d1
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
	move.w	d0,movetimer(a4)
	rts

terminalpositbl:
	dc.w	terminalposi_0-terminalpositbl
	dc.w	terminalposi_1-terminalpositbl
	dc.w	terminalposi_2-terminalpositbl
	dc.w	terminalposi_3-terminalpositbl
	dc.w	terminalposi_4-terminalpositbl
	dc.w	terminalposi_5-terminalpositbl
	dc.w	terminalposi_6-terminalpositbl
	dc.w	terminalposi_7-terminalpositbl
	dc.w	terminalposi_8-terminalpositbl
	dc.w	terminalposi_9-terminalpositbl
	dc.w	terminalposi_a-terminalpositbl
	dc.w	terminalposi_b-terminalpositbl

terminalposi_0:
	dc.w	29*4

	dc.w	$0090,$0010

	dc.w	$0090,$0070
	dc.w	$0040,$0070
	dc.w	$0035,$006f
	dc.w	$0028,$006a

	dc.w	$001e,$0062
	dc.w	$0015,$0058
	dc.w	$0011,$004a
	dc.w	$0010,$0040

	dc.w	$0011,$0035
	dc.w	$0015,$0027
	dc.w	$001e,$001e
	dc.w	$0028,$0015

	dc.w	$0035,$0011
	dc.w	$0040,$0010
	dc.w	$0050,$0010
	dc.w	$005e,$0012

	dc.w	$0068,$0018
	dc.w	$006d,$0024
	dc.w	$0070,$0030
	dc.w	$006d,$003d

	dc.w	$0068,$0048
	dc.w	$005e,$004e
	dc.w	$0050,$0050
	dc.w	$0030,$0050

	dc.w	$0022,$0052
	dc.w	$0017,$005a
	dc.w	$0011,$0063
	dc.w	$0010,$0070

terminalposi_1:
	dc.w	23*4

	dc.w	$0090,$0010

	dc.w	$0090,$0070
	dc.w	$0040,$0070
	dc.w	$002e,$006e
	dc.w	$001d,$0062

	dc.w	$0013,$0053
	dc.w	$0010,$0040
	dc.w	$0013,$002d
	dc.w	$001d,$001e

	dc.w	$002e,$0013
	dc.w	$0040,$0010
	dc.w	$0058,$0010
	dc.w	$0064,$0014

	dc.w	$006c,$001a
	dc.w	$0070,$0028
	dc.w	$006c,$0036
	dc.w	$0064,$003c

	dc.w	$0058,$0040
	dc.w	$004b,$003d
	dc.w	$0040,$0038
	dc.w	$0036,$0032

	dc.w	$0028,$0030
	dc.w	$0010,$0030

terminalposi_2:
	dc.w	29*4
	dc.w	$0010,$0070
	dc.w	$0011,$0063
	dc.w	$0017,$005a
	dc.w	$0022,$0052

	dc.w	$0030,$0050
	dc.w	$0050,$0050
	dc.w	$005e,$004e
	dc.w	$0068,$0048

	dc.w	$006d,$003d
	dc.w	$0070,$0030
	dc.w	$006d,$0024
	dc.w	$0068,$0018

	dc.w	$005e,$0012
	dc.w	$0050,$0010
	dc.w	$0040,$0010
	dc.w	$0035,$0011

	dc.w	$0028,$0015
	dc.w	$001e,$001e
	dc.w	$0015,$0027
	dc.w	$0011,$0035

	dc.w	$0010,$0040
	dc.w	$0011,$004a
	dc.w	$0015,$0058
	dc.w	$001e,$0062

	dc.w	$0028,$006a
	dc.w	$0035,$006f
	dc.w	$0040,$0070
	dc.w	$0090,$0070

	dc.w	$0090,$0010

terminalposi_3:
	dc.w	23*4
	dc.w	$0010,$0030
	dc.w	$0028,$0030

	dc.w	$0036,$0032
	dc.w	$0040,$0038
	dc.w	$004b,$003d
	dc.w	$0058,$0040

	dc.w	$0064,$003c
	dc.w	$006c,$0036
	dc.w	$0070,$0028
	dc.w	$006c,$001a

	dc.w	$0064,$0014
	dc.w	$0058,$0010
	dc.w	$0040,$0010
	dc.w	$002e,$0013

	dc.w	$001d,$001e
	dc.w	$0013,$002d
	dc.w	$0010,$0040
	dc.w	$0013,$0053

	dc.w	$001d,$0062
	dc.w	$002e,$006e
	dc.w	$0040,$0070
	dc.w	$0090,$0070
	dc.w	$0090,$0010

terminalposi_4:
	dc.w	28*4

	dc.w	$0010,$0010
	dc.w	$0010,$0070

	dc.w	$0040+$80,$0070
	dc.w	$004a+$80,$006f
	dc.w	$0054+$80,$006c

	dc.w	$005b+$80,$0068
	dc.w	$0063+$80,$0062
	dc.w	$0068+$80,$005a
	dc.w	$006d+$80,$0052

	dc.w	$006f+$80,$0048
	dc.w	$0070+$80,$0040
	dc.w	$006f+$80,$0036
	dc.w	$006d+$80,$002e

	dc.w	$0068+$80,$0026
	dc.w	$0063+$80,$001e
	dc.w	$005b+$80,$0017
	dc.w	$0054+$80,$0014

	dc.w	$004a+$80,$0012
	dc.w	$0040+$80,$0010
	dc.w	$0037+$80,$0011
	dc.w	$002f+$80,$0012

	dc.w	$0026+$80,$0017
	dc.w	$001e+$80,$001e
	dc.w	$0017+$80,$0026
	dc.w	$0013+$80,$002e

	dc.w	$0011+$80,$0036
	dc.w	$0010+$80,$0040
	dc.w	$0010+$80,$0070

terminalposi_5:
	dc.w	23*4

	dc.w	$0010,$0010
	dc.w	$0010,$0070

	dc.w	$0080-$0040+$80,$0070
	dc.w	$0080-$002e+$80,$006e
	dc.w	$0080-$001d+$80,$0062

	dc.w	$0080-$0013+$80,$0053
	dc.w	$0080-$0010+$80,$0040
	dc.w	$0080-$0013+$80,$002d
	dc.w	$0080-$001d+$80,$001e

	dc.w	$0080-$002e+$80,$0013
	dc.w	$0080-$0040+$80,$0010
	dc.w	$0080-$0058+$80,$0010
	dc.w	$0080-$0064+$80,$0014

	dc.w	$0080-$006c+$80,$001a
	dc.w	$0080-$0070+$80,$0028
	dc.w	$0080-$006c+$80,$0036
	dc.w	$0080-$0064+$80,$003c

	dc.w	$0080-$0058+$80,$0040
	dc.w	$0080-$004b+$80,$003d
	dc.w	$0080-$0040+$80,$0038
	dc.w	$0080-$0036+$80,$0032

	dc.w	$0080-$0028+$80,$0030
	dc.w	$0080-$0010+$80,$0030

terminalposi_6:
	dc.w	28*4
	dc.w	$0010+$80,$0070
	dc.w	$0010+$80,$0040
	dc.w	$0011+$80,$0036

	dc.w	$0013+$80,$002e
	dc.w	$0017+$80,$0026
	dc.w	$001e+$80,$001e
	dc.w	$0026+$80,$0017

	dc.w	$002f+$80,$0012
	dc.w	$0037+$80,$0011
	dc.w	$0040+$80,$0010
	dc.w	$004a+$80,$0012

	dc.w	$0054+$80,$0014
	dc.w	$005b+$80,$0017
	dc.w	$0063+$80,$001e
	dc.w	$0068+$80,$0026

	dc.w	$006d+$80,$002e
	dc.w	$006f+$80,$0036
	dc.w	$0070+$80,$0040
	dc.w	$006f+$80,$0048

	dc.w	$006d+$80,$0052
	dc.w	$0068+$80,$005a
	dc.w	$0063+$80,$0062
	dc.w	$005b+$80,$0068

	dc.w	$0054+$80,$006c
	dc.w	$004a+$80,$006f
	dc.w	$0040+$80,$0070

	dc.w	$0010,$0070
	dc.w	$0010,$0010

terminalposi_7:
	dc.w	23*4
	dc.w	$0080-$0010+$80,$0030
	dc.w	$0080-$0028+$80,$0030

	dc.w	$0080-$0036+$80,$0032
	dc.w	$0080-$0040+$80,$0038
	dc.w	$0080-$004b+$80,$003d
	dc.w	$0080-$0058+$80,$0040

	dc.w	$0080-$0064+$80,$003c
	dc.w	$0080-$006c+$80,$0036
	dc.w	$0080-$0070+$80,$0028
	dc.w	$0080-$006c+$80,$001a

	dc.w	$0080-$0064+$80,$0014
	dc.w	$0080-$0058+$80,$0010
	dc.w	$0080-$0040+$80,$0010
	dc.w	$0080-$002e+$80,$0013

	dc.w	$0080-$001d+$80,$001e
	dc.w	$0080-$0013+$80,$002d
	dc.w	$0080-$0010+$80,$0040
	dc.w	$0080-$0013+$80,$0053

	dc.w	$0080-$001d+$80,$0062
	dc.w	$0080-$002e+$80,$006e
	dc.w	$0080-$0040+$80,$0070

	dc.w	$0010,$0070
	dc.w	$0010,$0010

terminalposi_8:
	dc.w	29*4

	dc.w	$0110,$0010

	dc.w	$0110,$0070
	dc.w	$0040,$0070
	dc.w	$0035,$006f
	dc.w	$0028,$006a

	dc.w	$001e,$0062
	dc.w	$0015,$0058
	dc.w	$0011,$004a
	dc.w	$0010,$0040

	dc.w	$0011,$0035
	dc.w	$0015,$0027
	dc.w	$001e,$001e
	dc.w	$0028,$0015

	dc.w	$0035,$0011
	dc.w	$0040,$0010
	dc.w	$0050,$0010
	dc.w	$005e,$0012

	dc.w	$0068,$0018
	dc.w	$006d,$0024
	dc.w	$0070,$0030
	dc.w	$006d,$003d

	dc.w	$0068,$0048
	dc.w	$005e,$004e
	dc.w	$0050,$0050
	dc.w	$0030,$0050

	dc.w	$0022,$0052
	dc.w	$0017,$005a
	dc.w	$0011,$0063
	dc.w	$0010,$0070

terminalposi_9:
	dc.w	23*4

	dc.w	$0110,$0010

	dc.w	$0110,$0070
	dc.w	$0040,$0070
	dc.w	$002e,$006e
	dc.w	$001d,$0062

	dc.w	$0013,$0053
	dc.w	$0010,$0040
	dc.w	$0013,$002d
	dc.w	$001d,$001e

	dc.w	$002e,$0013
	dc.w	$0040,$0010
	dc.w	$0058,$0010
	dc.w	$0064,$0014

	dc.w	$006c,$001a
	dc.w	$0070,$0028
	dc.w	$006c,$0036
	dc.w	$0064,$003c

	dc.w	$0058,$0040
	dc.w	$004b,$003d
	dc.w	$0040,$0038
	dc.w	$0036,$0032

	dc.w	$0028,$0030
	dc.w	$0010,$0030

terminalposi_a:
	dc.w	29*4
	dc.w	$0010,$0070
	dc.w	$0011,$0063
	dc.w	$0017,$005a
	dc.w	$0022,$0052

	dc.w	$0030,$0050
	dc.w	$0050,$0050
	dc.w	$005e,$004e
	dc.w	$0068,$0048

	dc.w	$006d,$003d
	dc.w	$0070,$0030
	dc.w	$006d,$0024
	dc.w	$0068,$0018

	dc.w	$005e,$0012
	dc.w	$0050,$0010
	dc.w	$0040,$0010
	dc.w	$0035,$0011

	dc.w	$0028,$0015
	dc.w	$001e,$001e
	dc.w	$0015,$0027
	dc.w	$0011,$0035

	dc.w	$0010,$0040
	dc.w	$0011,$004a
	dc.w	$0015,$0058
	dc.w	$001e,$0062

	dc.w	$0028,$006a
	dc.w	$0035,$006f
	dc.w	$0040,$0070
	dc.w	$0110,$0070

	dc.w	$0110,$0010

terminalposi_b:
	dc.w	23*4
	dc.w	$0010,$0030
	dc.w	$0028,$0030

	dc.w	$0036,$0032
	dc.w	$0040,$0038
	dc.w	$004b,$003d
	dc.w	$0058,$0040

	dc.w	$0064,$003c
	dc.w	$006c,$0036
	dc.w	$0070,$0028
	dc.w	$006c,$001a

	dc.w	$0064,$0014
	dc.w	$0058,$0010
	dc.w	$0040,$0010
	dc.w	$002e,$0013

	dc.w	$001d,$001e
	dc.w	$0013,$002d
	dc.w	$0010,$0040
	dc.w	$0013,$0053

	dc.w	$001d,$0062
	dc.w	$002e,$006e
	dc.w	$0040,$0070
	dc.w	$0110,$0070
	dc.w	$0110,$0010

terminallinetbl:
	dc.w	terminalline_01-terminallinetbl
	dc.w	terminalline_01-terminallinetbl
	dc.w	terminalline_02-terminallinetbl
	dc.w	terminalline_03-terminallinetbl
	dc.w	terminalline_04-terminallinetbl
	dc.w	terminalline_05-terminallinetbl
	dc.w	terminalline_06-terminallinetbl
	dc.w	terminalline_07-terminallinetbl
	dc.w	terminalline_08-terminallinetbl
	dc.w	terminalline_09-terminallinetbl
	dc.w	terminalline_10-terminallinetbl
	dc.w	terminalline_11-terminallinetbl
	dc.w	terminalline_12-terminallinetbl
	dc.w	terminalline_13-terminallinetbl
	dc.w	terminalline_14-terminallinetbl

terminalline_01:
	dc.w	5*4
	dc.w	$0790,$03b0
	dc.w	$0710,$03b0
	dc.w	$0710,$06b0
	dc.w	$0a90,$06b0
	dc.w	$0a90,$0670
terminalline_02:
	dc.w	10*4
	dc.w	$0790,$03f0
	dc.w	$0790,$04b0
	dc.w	$0a00,$04b0
	dc.w	$0c10,$04b0
	dc.w	$0c10,$0330
	dc.w	$0d90,$0330
	dc.w	$0d90,$01b0
	dc.w	$0f10,$01b0
	dc.w	$0f10,$02b0
	dc.w	$0f90,$02b0
terminalline_03:
	dc.w	5*4
	dc.w	$0af0,$0630
	dc.w	$0e90,$0630
	dc.w	$0e90,$06b0
	dc.w	$0f90,$06b0
	dc.w	$0f90,$0670
terminalline_04:
	dc.w	5*4
	dc.w	$0f90,$02f0
	dc.w	$0f90,$04b0
	dc.w	$0f10,$04b0
	dc.w	$0f10,$0630
	dc.w	$0f90,$0630
terminalline_05:
	dc.w	5*4
	dc.w	$1410,$0530
	dc.w	$1190,$0530
	dc.w	$1190,$06b0
	dc.w	$1410,$06b0
	dc.w	$1410,$0570
terminalline_06:
	dc.w	4*4
	dc.w	$1af0,$0530
	dc.w	$1b90,$0530
	dc.w	$1b90,$0330
	dc.w	$1e10,$0330
terminalline_07:
	dc.w	6*4
	dc.w	$1a90,$0570
	dc.w	$1a90,$05b0
	dc.w	$1c10,$05b0
	dc.w	$1c10,$0430
	dc.w	$1e10,$0430
	dc.w	$1e10,$0370
terminalline_08:
	dc.w	6*4
	dc.w	$2490,$0370
	dc.w	$2490,$03d0
	dc.w	$2390,$03d0
	dc.w	$2390,$05d0
	dc.w	$2510,$05d0
	dc.w	$2510,$0570
terminalline_09:
	dc.w	4*4
	dc.w	$24f0,$0330
	dc.w	$2590,$0330
	dc.w	$2590,$0530
	dc.w	$2570,$0530
terminalline_10:
	dc.w	4*4
	dc.w	$0310,$0330
	dc.w	$0290,$0330
	dc.w	$0290,$0230
	dc.w	$0490,$0230
terminalline_11:
	dc.w	6*4
	dc.w	$0310,$0370
	dc.w	$0310,$03b0
	dc.w	$0410,$03b0
	dc.w	$0410,$02b0
	dc.w	$0490,$02b0
	dc.w	$0490,$0270
terminalline_12:
	dc.w	5*4
	dc.w	$0490,$06f0
	dc.w	$0490,$0730
	dc.w	$0690,$0730
	dc.w	$0890,$0730
	dc.w	$0890,$06f0
terminalline_13:
	dc.w	3*4
	dc.w	$0bf0,$0330
	dc.w	$0d90,$0330
	dc.w	$0d90,$02f0
terminalline_14:
	dc.w	7*4
	dc.w	$0d90,$02b0
	dc.w	$0c90,$02b0
	dc.w	$0c90,$00b0
	dc.w	$0e80,$00b0
	dc.w	$1110,$00b0
	dc.w	$1110,$0230
	dc.w	$10f0,$0230

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
