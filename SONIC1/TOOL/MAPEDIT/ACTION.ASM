	list off
	include	equ.lib
	include macro.lib
	list on

	public	action,patset

; actflg
;	bit 2 = pattern set on(0)/off(1)
;	bit 1 = pattern change on(0)/off(1)
;	bit 0 = frame out on(1)/off(0)

;-------------------------------------------------------
;	action routine
;-------------------------------------------------------
action:
	lea	actwk0,a0
	bsr	actmain
	lea	actwk1,a0
	bsr	actmain

	move.b	#0,linkdata		;sprite buffer initial
	move.b	#80,sprpage
	lea	sprbuf,a1
	move.l	a1,sbufadr

	lea	actwk0,a0
	bsr	patset
	lea	actwk1,a0
	bsr	patset

	movea.l	sbufadr,a0
	move.l	#0,(a0)			;sprite end set
	rts

actmain:
	move.w	(a0),d0			;actno read
	beq.b	actend			;no action
	lea	act_tbl-4(pc),a1
	add.w	d0,d0
	add.w	d0,d0
	jsr	0(a1,d0.w)		;jump to action routine
	btst.b	#0,actflg(a0)		;frame out ?
	beq.b	actend			;no
	movea.l	a0,a1			;frame out
	moveq	#0,d1
	moveq	#$40/4-1,d7
?loop:
	move.l	d1,(a1)+
	dbra	d7,?loop
actend:
	rts
;------------------------------------------------------------------------------
;-------------------------------------------------------
;	sprite pattern set
;	  in	a1.l = pattern address table
;-------------------------------------------------------
patset:
	tst.w	actno(a0)		;action on ?
	beq.w	?end			;no
	movea.l	pattbl(a0),a1
	moveq	#0,d0
	move.b	pattblno(a0),d0
	add.b	d0,d0
	add.b	d0,d0
	movea.l	0(a1,d0.w),a1
	move.w	(a1)+,d1
	btst.b	#1,actflg(a0)		;pattern change on ?
	bne.b	?00
	subq.b	#1,pctime(a0)
	bne.b	?00
	move.b	pctime_b(a0),pctime(a0)
	addq.b	#1,patno(a0)
	cmp.b	patno(a0),d1
	bhi.b	?00
	move.b	#0,patno(a0)
?00:
	btst.b	#2,actflg(a0)		;pattern set on ?
	bne.b	?end			;yes
	moveq	#0,d0
	move.b	patno(a0),d0
	add.w	d0,d0
	add.w	d0,d0
	movea.l	0(a1,d0.w),a1
	moveq	#0,d1
	move.b	(a1)+,d1		;read counter
	movea.l	sbufadr,a2		;read now sprite buffer address
?loop:
	tst.b	sprpage			;sprite page > 80 ?
	beq.b	?01			;yes
	subq.b	#1,sprpage
	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	yposi(a0),d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,(a2)+		;sprite size set
	addq.b	#1,linkdata		;linkdata +1
	move.b	linkdata,(a2)+		;linkdata set
	move.b	(a1)+,d0
	lsl.w	#8,d0
	move.b	(a1)+,d0
	add.w	sprcolor(a0),d0
	move.w	d0,(a2)+		;pattern number set
	move.b	(a1)+,d0		;read h_offset
	ext.w	d0
	add.w	xposi(a0),d0
	move.w	d0,(a2)+		;cell_hposi set
	dbra	d1,?loop
?01:
	move.l	a2,sbufadr
?end:
	rts

;------------------------------------------------------------------------------
;-------------------------------------------------------
;	action jump table
;-------------------------------------------------------
act_tbl:
	bra.w	cursol		;001
	bra.w	bshowcursol	;002
	bra.w	dummy		;003

dummy:
	rts

;-------------------------------------------------------
;	cursol action
;-------------------------------------------------------
bchg_timer	defl	4	;	8

cursol:
	lea	?acttbl(pc),a1
	moveq	#0,d0
	move.b	exeno(a0),d0
	add.w	d0,d0
	add.w	d0,d0
	jmp	0(a1,d0.w)
?acttbl:
	bra.w	act00_0			;initial
	bra.w	act00_1			;main (move)
;------------------------------------------------------------------------------
act00_0:
	move.b	#00000010b,actflg(a0)
	move.w	#col0+$000,sprcolor(a0)
	move.l	#sprtbl,pattbl(a0)
	move.w	#bchg_timer,timer1(a0)
	addq.b	#1,exeno(a0)
act00_1:
	bsr.w	blockchange

	moveq	#0,d7				;switch data set
	move.b	swdata1+1,d7
	bne.b	?01
	tst.b	swdata1
	bne.b	?00
	move.w	#08,timer0(a0)
	rts
?00:
	subq.w	#01,timer0(a0)
	bne.b	?02
	move.w	#02,timer0(a0)
?01:
	move.b	swdata1,d7
?02:
	moveq	#1,d6				;cursol move
	tst.b	mvstop(a0)
	bne.w	?07
	btst.l	#bit_a,d7
	bne.w	?07
	btst.l	#bit_b,d7
	bne.w	?07
	btst.l	#bit_r,d7
	beq.b	?04
	bsr.w	r_move
?04:
	btst.l	#bit_l,d7
	beq.b	?05
	bsr.w	l_move
?05:
	btst.l	#bit_d,d7
	beq.b	?06
	bsr.w	d_move
?06:
	btst.l	#bit_u,d7
	beq.b	?07
	bsr.w	u_move
?07:
	lea	positbl(pc),a1			;position set
	move.w	xcount(a0),d0
	add.w	d0,d0
	move.w	0(a1,d0.w),xposi(a0)
	move.w	ycount(a0),d0
	add.w	d0,d0
	move.w	0(a1,d0.w),yposi(a0)

	tst.w	optionmode			;block set
	bne.b	?end
	btst.l	#bit_c,d7
	beq.b	?08
	move.w	blocknm,d4
	or.w	blkrevers,d4
	bsr.w	?09
?08:
*	btst.l	#bit_b,d7
*	beq.b	?10
	btst.b	#bit_b,swdata1+1
	beq.b	?10
	bra.w	?jump
?10:
	btst.l	#bit_a,d7
	beq.w	?end
	bra.w	?jump2
*	move.w	#0,d4
?09:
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
	move.w	d4,0(a1,d2.w)
*	move.b	d7,d0
*	andi.b	#00001111b,d0
*	bne.b	?end
*	bsr.w	r_move
?end:
	rts
?jump:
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
	move.w	0(a1,d2.w),d4
	andi.w	#$7ff,d4
	move.w	d4,blocknm
	move.w	0(a1,d2.w),d4
	andi.w	#$3800,d4
	move.w	d4,blkrevers
*	move.b	d7,d0
*	andi.b	#00001111b,d0
*	bne.b	?end2
*	bsr.w	r_move
?end2:
	rts
?jump2:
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
	tst.w	nocolflag		; no col flag
	bne.b	?jump22
	move.w	0(a1,d2.w),d3
	andi.w	#$67ff,d3
	move.w	0(a1,d2.w),d4
	andi.w	#$1800,d4
	addi.w	#$0800,d4
	andi.w	#$1800,d4
	or.w	d3,d4
	move.w	d4,0(a1,d2.w)
	rts
?jump22:
	move.w	0(a1,d2.w),d3
	andi.w	#$1fff,d3
	move.w	0(a1,d2.w),d4
	andi.w	#$6000,d4
	addi.w	#$2000,d4
	andi.w	#$6000,d4
	or.w	d3,d4
	move.w	d4,0(a1,d2.w)
	rts

r_move:
	add.w	d6,xcount(a0)
	cmpi.w	#screenxb,xcount(a0)
	bcs.b	?end
	sub.w	d6,xcount(a0)
	add.w	d6,x_base
	move.w	x_size,d0
	subi.w	#screenxb,d0
	cmp.w	x_base,d0
	bcc.b	?end
	sub.w	d6,x_base
?end:
	rts
l_move:
	sub.w	d6,xcount(a0)
	bpl.b	?end
	add.w	d6,xcount(a0)
	sub.w	d6,x_base
	bpl.b	?end
	add.w	d6,x_base
?end:
	rts
d_move:
	add.w	d6,ycount(a0)
	cmpi.w	#screenyb,ycount(a0)
	bcs.b	?end
	sub.w	d6,ycount(a0)
	add.w	d6,y_base
	move.w	y_size,d0
	subi.w	#screenyb,d0
	cmp.w	y_base,d0
	bcc.b	?end
	sub.w	d6,y_base
?end:
	rts
u_move:
	sub.w	d6,ycount(a0)
	bpl.b	?end
	add.w	d6,ycount(a0)
	sub.w	d6,y_base
	bpl.b	?end
	add.w	d6,y_base
?end:
	rts

blockchange:
	btst.b	#bit_b,swdata1+1
	bne.b	?end
	subq.w	#1,timer1(a0)
	bne.w	?end
	move.w	#bchg_timer,timer1(a0)
	btst.b	#bit_b,swdata1
	beq.w	?end
*	btst.b	#bit_a,swdata1+1
*	beq.b	?jump
*	move.w	#0,timer1(a0)
*	bsr.b	?sub
*?jump:
	btst.b	#bit_d,swdata1
	beq.b	?00
	addi.w	#10,blocknm
	move.w	blockmax,d0
	cmp.w	blocknm,d0
	bhi.b	?00
	sub.w	d0,blocknm
?00:
	btst.b	#bit_u,swdata1
	beq.b	?01
	subi.w	#10,blocknm
	bpl.b	?01
	move.w	blockmax,d0
	add.w	d0,blocknm
?01:
	btst.b	#bit_l,swdata1
	beq.b	?02
	subq.w	#1,blocknm
	bpl.b	?02
	move.w	blockmax,d0
	add.w	d0,blocknm
?02:
	btst.b	#bit_r,swdata1
	beq.b	?end
?sub:
	addq.w	#1,blocknm
	move.w	blockmax,d0
	cmp.w	blocknm,d0
	bhi.b	?end
	sub.w	d0,blocknm
?end:
	rts

positbl:
	dc.w	$088,$098,$0a8,$0b8,$0c8,$0d8,$0e8,$0f8,$108,$118
	dc.w	$128,$138,$148,$158,$168,$178,$188,$198,$1a8,$1b8

sprtbl:	dc.l	?table
?table:
	dc.w	1
	dc.l	?tbl
?tbl:
	dc.b	$04-1
	dc.b	$f8,$00,$00,$69,$f8
	dc.b	$f8,$00,$00,$6a,$00
	dc.b	$00,$00,$00,$6b,$f8
	dc.b	$00,$00,$00,$6c,$00

;-------------------------------------------------------
;	block show cursol action
;-------------------------------------------------------

bshowcursol:
	lea	?acttbl(pc),a1
	moveq	#0,d0
	move.b	exeno(a0),d0
	add.w	d0,d0
	add.w	d0,d0
	jmp	0(a1,d0.w)
?acttbl:
	bra.w	act01_0			;initial
	bra.w	act01_1			;main (move)
;------------------------------------------------------------------------------
act01_0:
	move.b	#00000010b,actflg(a0)
	move.w	#col0+$000,sprcolor(a0)
	move.l	#sprtbl,pattbl(a0)
*	move.w	blockbase,blocknm
	addq.b	#1,exeno(a0)
act01_1:
	moveq	#0,d7				;switch data set
	move.b	swdata1+1,d7
	bne.b	?01
	tst.b	swdata1
	bne.b	?00
	move.w	#12,timer0(a0)
	rts
?00:
	subq.w	#01,timer0(a0)
	bne.b	?02
	move.w	#03,timer0(a0)
?01:
	move.b	swdata1,d7
?02:
	moveq	#1,d6				;cursol move
	btst.l	#bit_r,d7
	beq.b	?04
	addq.w	#1,blocknm
	move.w	blockmax,d0
	cmp.w	blocknm,d0
	bhi.b	?04
	sub.w	d0,blocknm
	move.w	#0,blockbase
?04:
	btst.l	#bit_l,d7
	beq.b	?05
	subq.w	#1,blocknm
	bpl.b	?05
	move.w	blockmax,d0
	add.w	d0,blocknm
	move.w	#bnumber-10,blockbase
?05:
	btst.l	#bit_d,d7
	beq.b	?06
	addi.w	#10,blocknm
	move.w	blockmax,d0
	cmp.w	blocknm,d0
	bhi.b	?06
	sub.w	d0,blocknm
	move.w	#0,blockbase
?06:
	btst.l	#bit_u,d7
	beq.b	?07
	subi.w	#10,blocknm
	bpl.b	?07
	move.w	blockmax,d0
	add.w	d0,blocknm
	move.w	#bnumber-10,blockbase
?07:
	move.w	blockbase,d0
	cmp.w	blocknm,d0
	bls.b	?jump2
	subi.w	#10,blockbase
	bpl.b	?jump2
	addi.w	#bnumber,blockbase
?jump2:
	addi.w	#10*10,d0
	cmp.w	blocknm,d0
	bhi.b	?jump3
	addi.w	#10,blockbase
	move.w	#bnumber,d0
	cmp.w	blockbase,d0
	bhi.b	?jump3
	move.w	#0,blockbase
?jump3:
	move.w	blocknm,d4
	sub.w	blockbase,d4
	ext.l	d4
	divu	#10,d4
	lsl.w	#4,d4
	addi.w	#$a8,d4
	move.w	d4,yposi(a0)
	swap	d4
	lsl.w	#4,d4
	addi.w	#$c8,d4
	move.w	d4,xposi(a0)
?end:
	rts

	end
