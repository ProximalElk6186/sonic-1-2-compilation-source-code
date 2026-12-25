	list off
	include	equ.lib
	include macro.lib
	list on

	public	posidisp,blockdisp,screen_set,putchr_m
	extern	rcopy40

	globals	on

;-------------------------------------------------------
;	screen fix data set
;-------------------------------------------------------
screen_set:
	cmpi.w	#14,optionmode		;block show mode ?
	beq.w	block_show		;yes
	cmpi.w	#11,optionmode		;color chagne mode ?
	beq.w	color_disp		;yes
	cmpi.w	#5,optionmode		;map disp mode ?
	beq.w	map_disp		;yes

	move.w	y_base,d1
	moveq	#0,d5
	moveq	#28/2-1,d7
?loop0:
	move.w	x_base,d0
	moveq	#0,d4
	moveq	#32/2-1,d6
?loop1:
	bsr.b	block_open
	addq.w	#1,d0
	addq.w	#4,d4
	dbra	d6,?loop1
	addq.w	#1,d1
	addi.w	#32*2*2,d5
	dbra	d7,?loop0

	bsr.w	posidisp
	bsr.w	blockdisp

	rts

*pccul011
block_open:				;block open
	bsr.w	adr_search
	move.w	(a1),d2
	bmi.w	block_gray
block_open2:
	andi.w	#$7ff,d2
*	lea	blocktbl,a3
	movea.l	blockadr,a3
	lsl.w	#3,d2
	adda.w	d2,a3			;block data table address
	tst.w	nocolflag		; no col flag
	beq.b	blknomal_nl
	btst.b	#6,(a1)
	bne.w	block_openh
	btst.b	#5,(a1)
	bne.w	block_openr
blknomal_nl:
	btst.b	#4,(a1)
	bne.b	blknomal_ud
	btst.b	#3,(a1)
	bne.b	blknomal_lr
	move.l	(a3)+,(a2)
	adda.w	#32*2,a2
	move.l	(a3),(a2)
	rts
blknomal_lr:
	move.l	(a3)+,d2
	eor.l	#$08000800,d2
	swap	d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$08000800,d2
	swap	d2
	move.l	d2,(a2)
	rts
blknomal_ud:
	btst.b	#3,(a1)
	bne.b	blknomal_ul
	move.l	4(a3),d2
	eor.l	#$10001000,d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$10001000,d2
	move.l	d2,(a2)
	rts
blknomal_ul:
	move.l	4(a3),d2
	eor.l	#$18001800,d2
	swap	d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$18001800,d2
	swap	d2
	move.l	d2,(a2)
	rts

block_openr:
	move.w	#rr,d3			;white R
	bra.b	blknomal2_nl
block_openh:
	btst.b	#5,(a1)
	bne.w	block_openc
	move.w	#hh+$40,d3		;yellow H
	bra.b	blknomal2_nl
block_openc:
	move.w	#cc+$80,d3		;red C
blknomal2_nl:
	btst.b	#4,(a1)
	bne.b	blknomal2_ud
	btst.b	#3,(a1)
	bne.b	blknomal2_lr
	move.l	(a3)+,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	move.w	d3,d2
	move.l	d2,(a2)
	rts
blknomal2_lr:
	move.l	(a3)+,d2
	eor.l	#$08000800,d2
	swap	d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$08000800,d2
	swap	d2
	move.w	d3,d2
	move.l	d2,(a2)
	rts
blknomal2_ud:
	btst.b	#3,(a1)
	bne.b	blknomal2_ul
	move.l	4(a3),d2
	eor.l	#$10001000,d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$10001000,d2
	move.w	d3,d2
	move.l	d2,(a2)
	rts
blknomal2_ul:
	move.l	4(a3),d2
	eor.l	#$18001800,d2
	swap	d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$18001800,d2
	swap	d2
	move.w	d3,d2
	move.l	d2,(a2)
	rts

block_gray:
*	move.l	#$40004000,d3		;color palet 2 set
	move.l	#$20002000,d3		;color palet 1 set
	andi.w	#$7ff,d2
*	lea	blocktbl,a3
	movea.l	blockadr,a3
	lsl.w	#3,d2
	adda.w	d2,a3			;block data table address
blkgray_nl:
	btst.b	#4,(a1)
	bne.b	blkgray_ud
	btst.b	#3,(a1)
	bne.b	blkgray_lr
	move.l	(a3)+,d2
	andi.l	#$1fff1fff,d2
	or.l	d3,d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	andi.l	#$1fff1fff,d2
	or.l	d3,d2
	move.l	d2,(a2)
	rts
blkgray_lr:
	move.l	(a3)+,d2
	eor.l	#$08000800,d2
	swap	d2
	andi.l	#$1fff1fff,d2
	or.l	d3,d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$08000800,d2
	swap	d2
	andi.l	#$1fff1fff,d2
	or.l	d3,d2
	move.l	d2,(a2)
	rts
blkgray_ud:
	btst.b	#3,(a1)
	bne.b	blkgray_ul
	move.l	4(a3),d2
	eor.l	#$10001000,d2
	andi.l	#$1fff1fff,d2
	or.l	d3,d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$10001000,d2
	andi.l	#$1fff1fff,d2
	or.l	d3,d2
	move.l	d2,(a2)
	rts
blkgray_ul:
	move.l	4(a3),d2
	eor.l	#$18001800,d2
	swap	d2
	andi.l	#$1fff1fff,d2
	or.l	d3,d2
	move.l	d2,(a2)
	adda.w	#32*2,a2
	move.l	(a3),d2
	eor.l	#$18001800,d2
	swap	d2
	andi.l	#$1fff1fff,d2
	or.l	d3,d2
	move.l	d2,(a2)
	rts

	comment				@
block_open:				;block open
	bsr.w	adr_search
	move.w	(a1)+,d2		;monotone ?
	bmi.b	?00			;yes
*	lea	blocktbl,a3
	movea.l	blockadr,a3
	lsl.w	#3,d2
	adda.w	d2,a3			;block data table address
	move.w	(a3)+,(a2)		;1st cell write
	move.w	(a3)+,2(a2)		;2nd cell write
	adda.w	#32*2,a2
	move.w	(a3)+,(a2)+		;3rd cell write
	move.w	(a3)+,(a2)+		;4th cell write
	rts
?00:
	andi.w	#$7fff,d2
*	lea	blocktbl,a3
	movea.l	blockadr,a3
	lsl.w	#3,d2
	adda.w	d2,a3			;block data table address
	move.w	(a3)+,d2
	andi.w	#0001111111111111b,d2
	ori.w	#0100000000000000b,d2	;color palet 2 set
	move.w	d2,(a2)			;1st cell write
	move.w	(a3)+,d2
	andi.w	#0001111111111111b,d2
	ori.w	#0100000000000000b,d2	;color palet 2 set
	move.w	d2,2(a2)		;2nd cell write
	adda.w	#32*2,a2
	move.w	(a3)+,d2
	andi.w	#0001111111111111b,d2
	ori.w	#0100000000000000b,d2	;color palet 2 set
	move.w	d2,(a2)+		;3rd cell write
	move.w	(a3)+,d2
	andi.w	#0001111111111111b,d2
	ori.w	#0100000000000000b,d2	;color palet 2 set
	move.w	d2,(a2)+		;4th cell write
	rts
					@

;-------------------------------------------------------
;	address search
;	  in	d0.w = x_point
;		d1.w = y_point
;	  ret	a1.l = screen map address
;		a2.l = screen buffer address
;-------------------------------------------------------
adr_search:
	lea	screenmap,a1
	moveq	#0,d2
	move.w	d0,d2
	move.w	d1,d3
	lsr.w	#4,d2			;x_screen point
	lsr.w	#4,d3			;y_screen point
	mulu	scrxnm,d3		;y_offset
	add.w	d3,d2			;screen_offset
	move.b	0(a1,d2.w),d2		;screen_no read
	lsl.w	#8,d2
	lsl.w	#1,d2
	lea	blockwork,a1
	adda.l	d2,a1			;screen data address
	move.w	d0,d2
	move.w	d1,d3
	add.w	d2,d2
	andi.w	#00011110b,d2		;x_block offset
	lsl.w	#5,d3
	andi.w	#$01e0,d3		;y_block offset
	add.w	d3,d2			;block_offset
	adda.w	d2,a1			;object address
	lea	scrbuf_b,a2
	adda.w	d4,a2
	adda.w	d5,a2
	rts

;-------------------------------------------------------
;	block display
;-------------------------------------------------------
blockdisp:
*	cmpi.w	#5,optionmode
	cmpi.w	#14,optionmode
	beq.b	?jump
	cmpi.w	#1,optionmode
	beq.b	?jump
	tst.b	actwk0+mvstop
	bne.w	?end
?jump:
	lea	vdp_data,a2
	move.w	#col0+$8002,d7
	move.w	blocknm,d0
	andi.w	#$07ff,d0		;space ?
*	beq.b	?00
*	lea	blocktbl,a1
	movea.l	blockadr,a1
	move.w	d0,d1
	lsl.w	#3,d1
	adda.w	d1,a1			;block data table address
	svram	$e0c2
	move.w	(a1)+,(a2)		;1st cell write
	move.w	(a1)+,(a2)		;2nd cell write
	svram	$e142
	move.w	(a1)+,(a2)		;3rd cell write
	move.w	(a1)+,(a2)		;4th cell write
*	bra.b	?01
*?00:
*	move.w	#col1+$8001,d1
*	svram	$e0c2
*	move.w	d1,(a2)			;1st cell write
*	move.w	d1,(a2)			;2nd cell write
*	svram	$e142
*	move.w	d1,(a2)			;3rd cell write
*	move.w	d1,(a2)			;4th cell write
*?01:
	svram	$e146
	bsr.w	numset4_v
	svram	$e1c0
	move.w	blkrevers,d0
	bsr.w	blkrevdisp

	move.w	actwk0+xcount,d0
	move.w	actwk0+ycount,d1
	add.w	x_base,d0
	add.w	y_base,d1
	lea	screenmap,a1
	moveq	#0,d2
	move.w	d0,d2
	move.w	d1,d3
	lsr.w	#4,d2			;x_screen point
	lsr.w	#4,d3			;y_screen point
	mulu	scrxnm,d3		;y_offset
	add.w	d3,d2			;screen_offset
	move.b	0(a1,d2.w),d2		;screen_no read
	lsl.w	#8,d2
	lsl.w	#1,d2
	lea	blockwork,a1
	adda.l	d2,a1			;screen data address
	move.w	d0,d2
	move.w	d1,d3
	add.w	d2,d2
	andi.w	#00011110b,d2		;x_block offset
	lsl.w	#5,d3
	andi.w	#$01e0,d3		;y_block offset
	add.w	d3,d2			;block_offset
	move.w	0(a1,d2.w),d0
	move.w	d0,-(sp)
	andi.w	#$07ff,d0		;space ?
*	beq.b	?02
*	lea	blocktbl,a1
	movea.l	blockadr,a1
	move.w	d0,d1
	lsl.w	#3,d1
	adda.w	d1,a1			;block data table address
	svram	$e242
	move.w	(a1)+,(a2)		;1st cell write
	move.w	(a1)+,(a2)		;2nd cell write
	svram	$e2c2
	move.w	(a1)+,(a2)		;3rd cell write
	move.w	(a1)+,(a2)		;4th cell write
*	bra.b	?03
*?02:
*	move.w	#col1+$8001,d1
*	svram	$e242
*	move.w	d1,(a2)			;1st cell write
*	move.w	d1,(a2)			;2nd cell write
*	svram	$e2c2
*	move.w	d1,(a2)			;3rd cell write
*	move.w	d1,(a2)			;4th cell write
*?03:
	svram	$e2c6
	bsr.w	numset4_v
	svram	$e340
	move.w	(sp)+,d0
	bsr.w	blkrevdisp
?end:
	rts

;-------------------------------------------------------
;	block revers flag display
;-------------------------------------------------------
blkrevdisp:
	andi.w	#$7800,d0
	lsr.w	#7,d0
	lea	blkrevtbl(pc,d0.w),a1
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	move.l	(a1)+,(a2)
	rts

c	defl	col0+$8000	;white
b	defl	col0+$8040	;yellow
a	defl	col0+$8080	;red
blkrevtbl:
	dc.w	nn+c,oo+c,mm+c,aa+c,ll+c,sc+c,sc+c,sc+c	;nomal   
	dc.w	ll+a,rr+a,sc+c,rr+a,ee+a,vv+a,sc+c,sc+c	;lr rev  
	dc.w	uu+a,dd+a,sc+c,rr+a,ee+a,vv+a,sc+c,sc+c	;ud rev  
	dc.w	aa+a,ll+a,ll+a,sc+c,rr+a,ee+a,vv+a,sc+c	;all rev 

	dc.w	nn+b,oo+b,mm+b,aa+b,ll+b,sc+c,sc+c,sc+c	;nomal   
	dc.w	ll+b,rr+b,sc+c,rr+b,ee+b,vv+b,sc+c,sc+c	;lr rev  
	dc.w	uu+b,dd+b,sc+c,rr+b,ee+b,vv+b,sc+c,sc+c	;ud rev  
	dc.w	aa+b,ll+b,ll+b,sc+c,rr+b,ee+b,vv+b,sc+c	;all rev 

	dc.w	nn+b,oo+b,mm+b,aa+b,ll+b,sc+c,sc+c,sc+c	;nomal   
	dc.w	ll+b,rr+b,sc+c,rr+b,ee+b,vv+b,sc+c,sc+c	;lr rev  
	dc.w	uu+b,dd+b,sc+c,rr+b,ee+b,vv+b,sc+c,sc+c	;ud rev  
	dc.w	aa+b,ll+b,ll+b,sc+c,rr+b,ee+b,vv+b,sc+c	;all rev 

	dc.w	nn+b,oo+b,mm+b,aa+b,ll+b,sc+c,sc+c,sc+c	;nomal   
	dc.w	ll+b,rr+b,sc+c,rr+b,ee+b,vv+b,sc+c,sc+c	;lr rev  
	dc.w	uu+b,dd+b,sc+c,rr+b,ee+b,vv+b,sc+c,sc+c	;ud rev  
	dc.w	aa+b,ll+b,ll+b,sc+c,rr+b,ee+b,vv+b,sc+c	;all rev 

;-------------------------------------------------------
;	position display
;-------------------------------------------------------
posidisp:
	svram	$e3c6
	move.w	#col0+$8002,d7
	move.w	actwk0+xcount,d0
	add.w	x_base,d0
	bsr.w	numset4_v
	svram	$e446
	move.w	actwk0+ycount,d0
	add.w	y_base,d0
	bsr.w	numset4_v
	svram	$e4c0
	move.w	nocolflag,d0		; no col flag
	lea	nocoltbl(pc,d0.w),a1
	move.l	(a1)+,(a0)
	move.l	(a1)+,(a0)
	move.l	(a1)+,(a0)
	move.l	(a1)+,(a0)
	rts
nocoltbl:
	dc.w	sc+c,sc+c,sc+c,sc+c,sc+c,sc+c,sc+c,sc+c	;space
	dc.w	cc+b,oo+b,ll+b,mm+b,oo+b,dd+b,ee+b,sc+c	;colmode

;-------------------------------------------------------
;	score hex data into bdc string data ( to vram )
;	  set	d0.l = score
;		d7.w = '0-9' chr number
;-------------------------------------------------------
numset4_v:
	lea	vdp_data,a0
	tst.w	d0
	beq.b	?jump6
	move.b	#0,nullflg

	lea	subtbl(pc),a1
	moveq	#4-1,d1
?jump0:
	moveq	#0,d2
	move.w	(a1)+,d3
?jump1:
	sub.w	d3,d0
	bcs.b	?jump2
	addq.w	#1,d2
	bra.b	?jump1
?jump2:
	add.w	d3,d0
	add.w	d7,d2

	tst.b	nullflg
	bne.b	?jump3
	cmp.w	d7,d2
	beq.b	?jump4
	move.b	#1,nullflg
?jump3:
	move.w	d2,(a0)
	bra.b	?jump5
?jump4:
	move.w	#col0+$8001,(a0)
?jump5:
	dbra	d1,?jump0
	rts
?jump6:
	move.w	#col0+$8001,(a0)
	move.w	#col0+$8001,(a0)
	move.w	#col0+$8001,(a0)
	move.w	#col0+$8002,(a0)
	rts

;-------------------------------------------------------
;	score hex data into bdc string data ( to wram )
;	  set	a0.l = string data set address
;		d0.l = score
;		d7.w = '0-9' chr number)
;-------------------------------------------------------
numset4:
	tst.w	d0
	beq.b	?jump6
	move.b	#0,nullflg

	lea	subtbl(pc),a1
	moveq	#4-1,d1
?jump0:
	moveq	#0,d2
	move.w	(a1)+,d3
?jump1:
	sub.w	d3,d0
	bcs.b	?jump2
	addq.w	#1,d2
	bra.b	?jump1
?jump2:
	add.w	d3,d0
	add.w	d7,d2

	tst.b	nullflg
	bne.b	?jump3
	cmp.w	d7,d2
	beq.b	?jump4
	move.b	#1,nullflg
?jump3:
	move.w	d2,(a0)+
	bra.b	?jump5
?jump4:
*	adda.w	#2,a0
	move.w	#0,(a0)+
?jump5:
	dbra	d1,?jump0
	rts
?jump6:
	move.w	#0,0*2(a0)
	move.w	#0,1*2(a0)
	move.w	#0,2*2(a0)
	move.w	d7,3*2(a0)
	rts

;-------------------------------------------------------
;	character lines set
;	    set	a0.l = table top address
;		d0.w = omit data
;-------------------------------------------------------
putchr_m:
	move.w	(a0)+,d7		;loop counter
?loop0:
	move.l	(a0)+,a1		;table address
	move.l	#$ff0000,d1
	move.w	(a0)+,d1
	move.l	d1,a2			;write ram address
?loop1:
	moveq	#0,d1
	move.b	(a1)+,d1		;space ?
	beq.b	?jp			;yes
	cmpi.b	#-1,d1			;endmk ?
	beq.b	?loopend		;yes
	add.w	d0,d1
	move.w	d1,(a2)			;character number set
?jp:
	addq.w	#2,a2
	bra.b	?loop1
?loopend:
	dbra	d7,?loop0
	rts

;-------------------------------------------------------
;	block show
;-------------------------------------------------------
block_show:
	bsr.w	blockdisp
	lea	c2tbl(pc),a0		;0 - 9 number set
	move.w	#col0+$8040,d0
	bsr.w	putchr_m
*	subq.w	#1,bstimer
*	bne.b	?01
*	move.w	#4,bstimer
*	btst.b	#bit_u,swdata1
*	beq.b	?00
*	subi.w	#10,blockbase
*	bpl.b	?00
*	addi.w	#bnumber,blockbase
*?00:
*	btst.b	#bit_d,swdata1
*	beq.b	?01
*	addi.w	#10,blockbase
*	move.w	#bnumber,d0
*	cmp.w	blockbase,d0
*	bhi.b	?01
*	move.w	#0,blockbase
*?01:
	move.w	#col0+$8042,d7
	lea	scrbuf_b+$106,a0
	moveq	#00,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$186,a0
	moveq	#10,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$206,a0
	moveq	#20,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$286,a0
	moveq	#30,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$306,a0
	moveq	#40,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$386,a0
	moveq	#50,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$406,a0
	moveq	#60,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$486,a0
	moveq	#70,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$506,a0
	moveq	#80,d1
	bsr.w	addbase
	bsr.w	numset4
	lea	scrbuf_b+$586,a0
	moveq	#90,d1
	bsr.w	addbase
	bsr.w	numset4

	lea	bsaddress(pc),a1
	move.w	blockbase,d0
	move.w	#32*2,d6
	moveq	#100-1,d7
?loop1:
	movea.w	(a1)+,a2
	move.w	d0,d1
*	lea	blocktbl,a3
	movea.l	blockadr,a3
	lsl.w	#3,d1
	adda.w	d1,a3			;block data table address
	move.w	(a3)+,(a2)		;1st cell write
	move.w	(a3)+,2(a2)		;2nd cell write
	adda.w	d6,a2
	move.w	(a3)+,(a2)+		;3rd cell write
	move.w	(a3)+,(a2)+		;4th cell write
	moveq	#1,d1
	bsr.b	addbase1
	dbra	d7,?loop1

	rts

addbase:
	move.w	blockbase,d0
addbase1:
	add.w	d1,d0
	cmp.w	#bnumber,d0
	bcs.b	?end
	subi.w	#bnumber,d0
?end:
	rts
;------------------------------------------------------------------------------
color_disp:
	lea	cmtbl(pc),a0
	move.w	#col0+$8040,d0
	bsr.w	putchr_m

	bsr.w	cntmove

	lea	colorwk+$40,a1
	lea	colorsave,a2
	bsr.w	rcopy40

	lea	colorwk+$40,a0
	lea	scrbuf_b,a1
	lea	adrtbl(pc),a2
	lea	?chrtbl(pc),a3
	move.w	colorcnt,d4
	moveq	#0,d5
	moveq	#32-1,d7
?loop:
	move.w	(a0)+,d0
	move.w	d0,d1
	move.w	d0,d2
	lsr.w	#8,d0
	andi.w	#$00e,d0
	lsr.w	#4,d1
	andi.w	#$00e,d1
	andi.w	#$00e,d2
	move.w	0(a3,d0.w),d0
	move.w	0(a3,d1.w),d1
	move.w	0(a3,d2.w),d2
	cmp.w	d4,d5
	bne.b	?00
	addi.w	#$40,d0
?00:
	move.w	(a2)+,d6
	move.w	d0,0(a1,d6.w)
	addq.w	#1,d5
	cmp.w	d4,d5
	bne.b	?01
	addi.w	#$40,d1
?01:
	move.w	(a2)+,d6
	move.w	d1,0(a1,d6.w)
	addq.w	#1,d5
	cmp.w	d4,d5
	bne.b	?02
	addi.w	#$40,d2
?02:
	move.w	(a2)+,d6
	move.w	d2,0(a1,d6.w)
	addq.w	#1,d5
	dbra	d7,?loop
	rts

c	defl	col0+$8000
?chrtbl:
	dc.w	s0+c,s2+c,s4+c,s6+c,s8+c,aa+c,cc+c,ee+c

cntmove:
	lea	movtbl(pc),a1		;chrmap cursol move
	move.w	colorcnt,d0
	add.w	d0,d0
	add.w	d0,d0
	btst.b	#bit_u,swdata1+1
	beq.b	?00
	move.b	0(a1,d0.w),colorcnt+1
?00:
	btst.b	#bit_d,swdata1+1
	beq.b	?01
	move.b	1(a1,d0.w),colorcnt+1
?01:
	btst.b	#bit_l,swdata1+1
	beq.b	?02
	move.b	2(a1,d0.w),colorcnt+1
?02:
	btst.b	#bit_r,swdata1+1
	beq.b	?03
	move.b	3(a1,d0.w),colorcnt+1
?03:
	btst.b	#bit_a,swdata1+1		;color -
	beq.b	?04
	lea	colorwk+$40,a6
	moveq	#0,d0
	move.w	colorcnt,d0
	divu	#3,d0
	add.w	d0,d0
	move.w	d0,d1
	swap	d0
	move.w	#-$200,d3
	tst.w	d0
	beq.w	bc_set
	move.w	#-$20,d3
	subq.w	#1,d0
	beq.w	gc_set
	move.w	#-2,d3
	bra.w	rc_set
?04:
	btst.b	#bit_c,swdata1+1		;color +
	beq.b	?05
	lea	colorwk+$40,a6
	moveq	#0,d0
	move.w	colorcnt,d0
	divu	#3,d0
	add.w	d0,d0
	move.w	d0,d1
	swap	d0
	move.w	#$200,d3
	tst.w	d0
	beq.w	bc_set
	move.w	#$20,d3
	subq.w	#1,d0
	beq.w	gc_set
	move.w	#2,d3
	bra.w	rc_set
?05:
	rts

rc_set:
	move.w	0(a6,d1.w),d0		;color read
	move.w	d0,d2
	andi.w	#$00e,d0
	add.w	d3,d0
	andi.w	#$00e,d0
	andi.w	#$ee0,d2
	add.w	d2,d0
	move.w	d0,0(a6,d1.w)		;color set
	rts
gc_set:
	move.w	0(a6,d1.w),d0		;color read
	move.w	d0,d2
	andi.w	#$0e0,d0
	add.w	d3,d0
	andi.w	#$0e0,d0
	andi.w	#$e0e,d2
	add.w	d2,d0
	move.w	d0,0(a6,d1.w)		;color set
	rts
bc_set:
	move.w	0(a6,d1.w),d0		;color read
	move.w	d0,d2
	andi.w	#$e00,d0
	add.w	d3,d0
	andi.w	#$e00,d0
	andi.w	#$0ee,d2
	add.w	d2,d0
	move.w	d0,0(a6,d1.w)		;color set
	rts

;------------------------------------------------------------------------------
movtbl:
;		u   d   l   r
	dc.b	072,024,023,001		;00
	dc.b	073,025,000,002		;01
	dc.b	074,026,001,003		;02
	dc.b	075,027,002,004		;03
	dc.b	076,028,003,005		;04
	dc.b	077,029,004,006		;05
	dc.b	078,030,005,007		;06
	dc.b	079,031,006,008		;07
	dc.b	080,032,007,009		;08
	dc.b	081,033,008,010		;09
	dc.b	082,034,009,011		;10
	dc.b	083,035,010,012		;11
	dc.b	084,036,011,013		;12
	dc.b	085,037,012,014		;13
	dc.b	086,038,013,015		;14
	dc.b	087,039,014,016		;15
	dc.b	088,040,015,017		;16
	dc.b	089,041,016,018		;17
	dc.b	090,042,017,019		;18
	dc.b	091,043,018,020		;19
	dc.b	092,044,019,021		;20
	dc.b	093,045,020,022		;21
	dc.b	094,046,021,023		;22
	dc.b	095,047,022,000		;23
;		u   d   l   r
	dc.b	000,048,047,025		;24
	dc.b	001,049,024,026		;25
	dc.b	002,050,025,027		;26
	dc.b	003,051,026,028		;27
	dc.b	004,052,027,029		;28
	dc.b	005,053,028,030		;29
	dc.b	006,054,029,031		;30
	dc.b	007,055,030,032		;31
	dc.b	008,056,031,033		;32
	dc.b	009,057,032,034		;33
	dc.b	010,058,033,035		;34
	dc.b	011,059,034,036		;35
	dc.b	012,060,035,037		;36
	dc.b	013,061,036,038		;37
	dc.b	014,062,037,039		;38
	dc.b	015,063,038,040		;39
	dc.b	016,064,039,041		;40
	dc.b	017,065,040,042		;41
	dc.b	018,066,041,043		;42
	dc.b	019,067,042,044		;43
	dc.b	020,068,043,045		;44
	dc.b	021,069,044,046		;45
	dc.b	022,070,045,047		;46
	dc.b	023,071,046,024		;47
;		u   d   l   r
	dc.b	024,072,071,049		;48
	dc.b	025,073,048,050		;49
	dc.b	026,074,049,051		;50
	dc.b	027,075,050,052		;51
	dc.b	028,076,051,053		;52
	dc.b	029,077,052,054		;53
	dc.b	030,078,053,055		;54
	dc.b	031,079,054,056		;55
	dc.b	032,080,055,057		;56
	dc.b	033,081,056,058		;57
	dc.b	034,082,057,059		;58
	dc.b	035,083,058,060		;59
	dc.b	036,084,059,061		;60
	dc.b	037,085,060,062		;61
	dc.b	038,086,061,063		;62
	dc.b	039,087,062,064		;63
	dc.b	040,088,063,065		;64
	dc.b	041,089,064,066		;65
	dc.b	042,090,065,067		;66
	dc.b	043,091,066,068		;67
	dc.b	044,092,067,069		;68
	dc.b	045,093,068,070		;69
	dc.b	046,094,069,071		;70
	dc.b	047,095,070,048		;71
;		u   d   l   r
	dc.b	048,000,095,073		;72
	dc.b	049,001,072,074		;73
	dc.b	050,002,073,075		;74
	dc.b	051,003,074,076		;75
	dc.b	052,004,075,077		;76
	dc.b	053,005,076,078		;77
	dc.b	054,006,077,079		;78
	dc.b	055,007,078,080		;79
	dc.b	056,008,079,081		;80
	dc.b	057,009,080,082		;81
	dc.b	058,010,081,083		;82
	dc.b	059,011,082,084		;83
	dc.b	060,012,083,085		;84
	dc.b	061,013,084,086		;85
	dc.b	062,014,085,087		;86
	dc.b	063,015,086,088		;87
	dc.b	064,016,087,089		;88
	dc.b	065,017,088,090		;89
	dc.b	066,018,089,091		;90
	dc.b	067,019,090,092		;91
	dc.b	068,020,091,093		;92
	dc.b	069,021,092,094		;93
	dc.b	070,022,093,095		;94
	dc.b	071,023,094,072		;95
adrtbl:
	dc.w	$1c2,$1c4,$1c6		;
	dc.w	$1ca,$1cc,$1ce		;
	dc.w	$1d2,$1d4,$1d6		;
	dc.w	$1da,$1dc,$1de		;
	dc.w	$1e2,$1e4,$1e6		;
	dc.w	$1ea,$1ec,$1ee		;
	dc.w	$1f2,$1f4,$1f6		;
	dc.w	$1fa,$1fc,$1fe		;
	dc.w	$2c2,$2c4,$2c6		;
	dc.w	$2ca,$2cc,$2ce		;
	dc.w	$2d2,$2d4,$2d6		;
	dc.w	$2da,$2dc,$2de		;
	dc.w	$2e2,$2e4,$2e6		;
	dc.w	$2ea,$2ec,$2ee		;
	dc.w	$2f2,$2f4,$2f6		;
	dc.w	$2fa,$2fc,$2fe		;
	dc.w	$3c2,$3c4,$3c6		;
	dc.w	$3ca,$3cc,$3ce		;
	dc.w	$3d2,$3d4,$3d6		;
	dc.w	$3da,$3dc,$3de		;
	dc.w	$3e2,$3e4,$3e6		;
	dc.w	$3ea,$3ec,$3ee		;
	dc.w	$3f2,$3f4,$3f6		;
	dc.w	$3fa,$3fc,$3fe		;
	dc.w	$4c2,$4c4,$4c6		;
	dc.w	$4ca,$4cc,$4ce		;
	dc.w	$4d2,$4d4,$4d6		;
	dc.w	$4da,$4dc,$4de		;
	dc.w	$4e2,$4e4,$4e6		;
	dc.w	$4ea,$4ec,$4ee		;
	dc.w	$4f2,$4f4,$4f6		;
	dc.w	$4fa,$4fc,$4fe		;
cmtbl:
	dc.w	5-1
	dclw	?tbl0,scrbuf_b+$00c6
	dclw	?tbl1,scrbuf_b+$0142
	dclw	?tbl2,scrbuf_b+$0242
	dclw	?tbl3,scrbuf_b+$0342
	dclw	?tbl4,scrbuf_b+$0442
?tbl0:
	dc.b	cc,oo,ll,oo,rr,00,ss,ee,tt,endmk
?tbl1:
	dc.b	s0,00,00,00,s1,00,00,00,s2,00,00,00,s3,00,00,00
	dc.b	s4,00,00,00,s5,00,00,00,s6,00,00,00,s7,endmk
?tbl2:
	dc.b	s8,00,00,00,s9,00,00,00,aa,00,00,00,bb,00,00,00
	dc.b	cc,00,00,00,dd,00,00,00,ee,00,00,00,ff,endmk
?tbl3:
	dc.b	s1,s0,00,00,s1,s1,00,00,s1,s2,00,00,s1,s3,00,00
	dc.b	s1,s4,00,00,s1,s5,00,00,s1,s6,00,00,s1,s7,endmk
?tbl4:
	dc.b	s1,s8,00,00,s1,s9,00,00,s1,aa,00,00,s1,bb,00,00
	dc.b	s1,cc,00,00,s1,dd,00,00,s1,ee,00,00,s1,ff,endmk
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
map_disp:
	lea	mmtbl(pc),a0
	move.w	#col0+$8040,d0
	bsr.w	putchr_m

	move.w	mapcnt,d0
	lsr.w	#5,d0
	andi.w	#$03,d0
	mulu	#40,d0
	lea	mmtbl2(pc),a0
	adda.w	d0,a0
	move.w	#col0+$8040,d0
	bsr.w	putchr_m

	bsr.w	cntmove2

	move.w	mapcnt,d4
	move.w	d4,d0
	move.w	d4,d5
	andi.w	#$60,d5
	lsr.w	#1,d0
	andi.w	#$30,d0
	lea	screenmap,a0
	adda.w	d0,a0
	lea	scrbuf_b+$1c0,a1
	lea	?chrtbl(pc),a3
	move.w	#08-1,d7
?loop:
	move.w	d7,-(sp)
	move.w	#16-1,d7
?loop2:
	moveq	#0,d0
	move.b	(a0)+,d0
	move.w	d0,d1
	andi.w	#$00f,d1
	add.w	d1,d1
	lsr.w	#3,d0
	andi.w	#$00e,d0
	move.w	0(a3,d0.w),d0
	bsr.b	?sub
	move.w	0(a3,d1.w),d0
	bsr.b	?sub
	dbra	d7,?loop2
	addi.w	#128-32,d5
	adda.w	#$40,a1
	adda.w	#$40-$10,a0
	move.w	(sp)+,d7
	dbra	d7,?loop
	rts
?sub:
	cmp.w	d4,d5
	bne.b	?00
	addi.w	#$40,d0			* moji wo yellow ni suru
?00:
	move.w	d0,(a1)+
	addq.w	#1,d5
	rts

*	move.w	d5,d6
*	andi.w	#$3c0,d6
*	move.w	d5,d2
*	add.w	d2,d2
*	andi.w	#$3e,d2
*	add.w	d2,d6
*	addi.w	#$180,d6
*	btst.l	#5,d5
*	beq.b	?jump
*	addi.w	#$280,d6
*?jump:
*	move.w	d0,0(a1,d6.w)
*	addq.w	#1,d5
*	rts

c	defl	col0+$8000
?chrtbl:
	dc.w	s0+c,s1+c,s2+c,s3+c,s4+c,s5+c,s6+c,s7+c
	dc.w	s8+c,s9+c,aa+c,bb+c,cc+c,dd+c,ee+c,ff+c

cntmove2:
	subq.w	#01,maptimer
	bpl.b	?jump
	move.w	#03,maptimer
	;
	move.w	mapcnt,d0
	btst.b	#bit_u,swdata1+0
	beq.b	?00
	subi.w	#$10*8,d0
	andi.w	#$3ff,d0
?00:
	btst.b	#bit_d,swdata1+0
	beq.b	?01
	addi.w	#$10*8,d0
	andi.w	#$3ff,d0
?01:
	btst.b	#bit_l,swdata1+0
	beq.b	?02
	subi.w	#$1,d0
	andi.w	#$3ff,d0
?02:
	btst.b	#bit_r,swdata1+0
	beq.b	?03
	addi.w	#$1,d0
	andi.w	#$3ff,d0
?03:
	move.w	d0,mapcnt
?jump:
	btst.b	#bit_a,swdata1+1		;number -
	beq.b	?04
	moveq	#-1,d3
	bsr.b	?sub
?04:
	btst.b	#bit_c,swdata1+1		;number +
	beq.b	?05
	moveq	#1,d3
	bsr.b	?sub
?05:
	rts
?sub:
	lea	screenmap,a6
	move.w	mapcnt,d0
	lsr.w	#1,d0
	bcs.b	?jump4
	lsl.b	#4,d3
	move.b	(a6,d0.w),d1
	move.b	d1,d2
	andi.b	#$70,d1
	add.b	d3,d1
	andi.b	#$70,d1
	cmpi.b	#$60,d1
	bne.b	?jump0
	moveq	#0,d1
?jump0:
	cmpi.b	#$70,d1
	bne.b	?jump1
	move.b	#$50,d1
?jump1:
	andi.b	#$0f,d2
	add.b	d2,d1
	cmpi.b	#$52,d1
	bcs.b	?jump2
	move.b	#$52,d1
?jump2:
	move.b	d1,(a6,d0.w)
	rts
?jump4:
	move.b	(a6,d0.w),d1
	move.b	d1,d2
	andi.b	#$0f,d1
	add.b	d3,d1
	andi.b	#$0f,d1
	andi.b	#$70,d2
	add.b	d2,d1
	cmpi.b	#$52,d1
	bcs.b	?jump5
	move.b	#$52,d1
?jump5:
	move.b	d1,(a6,d0.w)
	rts

mmtbl:
	dc.w	1-1
	dclw	?tbl0,scrbuf_b+$00c6
?tbl0:
	dc.b	mm,aa,pp,00,ss,ee,tt,endmk
mmtbl2:
	dc.w	1-1
	dclw	?tbl1,scrbuf_b+$0140
?tbl1:
*	dc.b	s0,00,00,00,s2,00,00,00,s4,00,00,00,s6,00,00,00
*	dc.b	s8,00,00,00,aa,00,00,00,cc,00,00,00,ee,00,00,endmk
	dc.b	s0,s0,00,00,s0,s2,00,00,s0,s4,00,00,s0,s6,00,00
	dc.b	s0,s8,00,00,s0,aa,00,00,s0,cc,00,00,s0,ee,00,endmk
mmtbl3:
	dc.w	1-1
	dclw	?tbl2,scrbuf_b+$0140
?tbl2:
	dc.b	s1,s0,00,00,s1,s2,00,00,s1,s4,00,00,s1,s6,00,00
	dc.b	s1,s8,00,00,s1,aa,00,00,s1,cc,00,00,s1,ee,00,endmk
mmtbl4:
	dc.w	1-1
	dclw	?tbl3,scrbuf_b+$0140
?tbl3:
	dc.b	s2,s0,00,00,s2,s2,00,00,s2,s4,00,00,s2,s6,00,00
	dc.b	s2,s8,00,00,s2,aa,00,00,s2,cc,00,00,s2,ee,00,endmk
mmtbl5:
	dc.w	1-1
	dclw	?tbl4,scrbuf_b+$0140
?tbl4:
	dc.b	s3,s0,00,00,s3,s2,00,00,s3,s4,00,00,s3,s6,00,00
	dc.b	s3,s8,00,00,s3,aa,00,00,s3,cc,00,00,s3,ee,00,endmk
;------------------------------------------------------------------------------
l1	defl	scrbuf_b+$110
l2	defl	scrbuf_b+$190
l3	defl	scrbuf_b+$210
l4	defl	scrbuf_b+$290
l5	defl	scrbuf_b+$310
l6	defl	scrbuf_b+$390
l7	defl	scrbuf_b+$410
l8	defl	scrbuf_b+$490
l9	defl	scrbuf_b+$510
la	defl	scrbuf_b+$590

bsaddress:
 dc.w	l1+4*0,l1+4*1,l1+4*2,l1+4*3,l1+4*4,l1+4*5,l1+4*6,l1+4*7,l1+4*8,l1+4*9
 dc.w	l2+4*0,l2+4*1,l2+4*2,l2+4*3,l2+4*4,l2+4*5,l2+4*6,l2+4*7,l2+4*8,l2+4*9
 dc.w	l3+4*0,l3+4*1,l3+4*2,l3+4*3,l3+4*4,l3+4*5,l3+4*6,l3+4*7,l3+4*8,l3+4*9
 dc.w	l4+4*0,l4+4*1,l4+4*2,l4+4*3,l4+4*4,l4+4*5,l4+4*6,l4+4*7,l4+4*8,l4+4*9
 dc.w	l5+4*0,l5+4*1,l5+4*2,l5+4*3,l5+4*4,l5+4*5,l5+4*6,l5+4*7,l5+4*8,l5+4*9
 dc.w	l6+4*0,l6+4*1,l6+4*2,l6+4*3,l6+4*4,l6+4*5,l6+4*6,l6+4*7,l6+4*8,l6+4*9
 dc.w	l7+4*0,l7+4*1,l7+4*2,l7+4*3,l7+4*4,l7+4*5,l7+4*6,l7+4*7,l7+4*8,l7+4*9
 dc.w	l8+4*0,l8+4*1,l8+4*2,l8+4*3,l8+4*4,l8+4*5,l8+4*6,l8+4*7,l8+4*8,l8+4*9
 dc.w	l9+4*0,l9+4*1,l9+4*2,l9+4*3,l9+4*4,l9+4*5,l9+4*6,l9+4*7,l9+4*8,l9+4*9
 dc.w	la+4*0,la+4*1,la+4*2,la+4*3,la+4*4,la+4*5,la+4*6,la+4*7,la+4*8,la+4*9

subtbl:
	dc.w	1000
	dc.w	100
	dc.w	10
	dc.w	1

c2tbl:	
	dc.w	1-1
	dclw	c2t00,scrbuf_b+$0090
c2t00:
	dc.b 00,s0,00,s1,00,s2,00,s3,00,s4,00,s5,00,s6,00,s7,00,s8,00,s9,endmk

	end
