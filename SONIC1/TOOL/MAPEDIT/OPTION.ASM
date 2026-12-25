	list off
	include	equ.lib
	include macro.lib
	list on

	public	option,mess_option,koumoku_disp
	extern	saves28,loads28,sync,bitdev,rfill800,vfill800,boxwrt,panel_map
	extern	rcopy40,colblk

	globals	on

;-------------------------------------------------------
;	option
;-------------------------------------------------------
option:
	move.w	optionmode,d0
	beq.b	?end
	add.w	d0,d0
	add.w	d0,d0
	jmp	?jumptbl-4(pc,d0.w)
?end:
	rts
?jumptbl:
	bra.w	option1			;001 main menu
	bra.w	option2			;002 map initial
	bra.w	option3			;003 word load data
	bra.w	option4			;004 word save data
	bra.w	optionmap		;005 map set
	bra.w	option1			;006 cross dummy
	bra.w	option7			;007 box set
	bra.w	option8			;008 box copy
	bra.w	option9			;009 box fill
	bra.w	option10		;010 block change
	bra.w	option11		;011 color set
*	bra.w	option12		;012 byte load data
*	bra.w	option13		;013 byte save data
*	bra.w	option1			;012 block up&down dummy
*	bra.w	option1			;013 block left&right dummy
	bra.w	optionpuls		;012 box puls
	bra.w	option1			;013 col block
	bra.w	option5			;014 block show
	bra.w	option1			;015 no col set dummy
	bra.w	option14		;016 error
;------------------------------------------------------------------------------
option1:
	move.b	#1,actwk0+mvstop	;cursol move stop
	move.b	swdata1+1,d0		;switch on ?
	andi.b	#00000011b,d0		;
	beq.b	?00			;no
	lea	octblall(pc),a0		;panel message clear
	move.w	#col0+$8000,d0		;white character
	bsr.w	putchr
	lea	optcnt1,a1		;counter change
	moveq	#0,d6
	moveq	#14-1,d7
	bsr.w	cnt_pm_du
	bsr.w	koumoku_disp
?00:
	btst.b	#bit_s,swdata1+1	;escape from option mode ?
	bne.w	option_end		;yes
	btst.b	#bit_b,swdata1+1	;escape from option mode ?
	bne.w	option_end		;yes
	btst.b	#bit_c,swdata1+1	;object diside ?
	bne.b	?01			;yes
	rts				;option end
?01:
	move.w	optcnt1,d0
	add.w	d0,d0
	add.w	d0,d0
	jmp	?jumptbl(pc,d0.w)
?jumptbl:
	bra.w	to_option2		;000 map initial
	bra.w	to_option3		;001 word data load
	bra.w	to_option4		;002 word data save
	bra.w	to_optionmap		;003 map set
	bra.w	to_option6		;004 cross on/off
	bra.w	to_option7		;005 box set
	bra.w	to_option8		;006 box copy
	bra.w	to_option9		;007 box fill
	bra.w	to_option10		;008 block change
	bra.w	to_option11		;009 color set
*	bra.w	to_option12		;010 byte data load
*	bra.w	to_option13		;011 byte data save
*	bra.w	to_optionbu		;010 block up&down
*	bra.w	to_optionbl		;011 block left&right
	bra.w	to_optionpuls		;010 box puls
	bra.w	to_optioncol		;011 col block
	bra.w	to_option5		;012 block show
	bra.w	to_optionnco		;013 no col set

option_end:
*	move.w	#0,swdata1
*	move.w	#32,actwk0+timer0
	move.w	#0,optionmode
	move.b	#0,actwk0+mvstop
	bsr.w	mess_edit
	bsr.w	koumoku_clr
	rts
to_option1:
	move.w	#1,optionmode
optcntclr:
	move.w	#0,optcnt7
	move.w	#0,optcnt9
	bsr.w	mess_clr
	bra.w	grayclr
to_option2:
	move.w	#2,optionmode
	rts
to_option3:
	move.w	#3,optionmode
	rts
to_option4:
	move.w	#4,optionmode
	rts
to_option5:
	lea	scrbuf_b,a1		;screen clear
	moveq	#0,d6
	move.w	#$a00/4-1,d7
?loop0:
	move.l	d6,(a1)+
	dbra	d7,?loop0
	move.w	blocknm,d0
	ext.l	d0
	divu	#10,d0
	mulu	#10,d0
	move.w	d0,blockbase
*	move.w	#5,optionmode
	move.w	#14,optionmode
	move.w	#4,bstimer
	tst.b	crossflg
	beq.b	?end
	bsr.w	cross_set_small
?end:
	bset.b	#2,actwk0+actflg
	move.w	#2,actwk1+actno
	rts
to_option6:
	eori.b	#1,crossflg		;cross set ?
	beq.b	?00			;yes
	bsr.w	cross_set_big
	move.w	#1,optionmode
	rts
?00:
	bsr.w	cross_clr
	move.w	#1,optionmode
	rts
to_option7:
	move.w	#7,optionmode
	rts
to_option8:
	move.w	#8,optionmode
	rts
to_option9:
	move.w	#9,optionmode
	rts
to_option10:
	move.w	#10,optionmode
	rts
to_option11:
	move.w	#11,optionmode
	move.w	#$ff00,swdata1		;swdata clear
	rts
*to_option12:
*	move.w	#12,optionmode
*	rts
*to_option13:
*	move.w	#13,optionmode
*	rts
*to_optionbu:
*	eori.w	#$1000,blkrevers
*	bra.w	option_end
**	move.w	#1,optionmode
**	rts
*to_optionbl:
*	eori.w	#$0800,blkrevers
*	bra.w	option_end
**	move.w	#1,optionmode
**	rts
to_optionpuls:
	move.w	#12,optionmode
	rts
to_optioncol:
	lea	blocktbl,a1
	cmpa.l	blockadr,a1
	bne.b	?jump
	lea	blocktbl2,a1
?jump:
	move.l	a1,blockadr
*	move.w	#13,optionmode
	bra.w	option_end
to_optionmap:
	move.l	#$7c000003,vdp_cmd	;h_scroll ram address set_up
	move.w	#$20,vdp_data		;scroll_a h_scroll data set
	move.w	#$20,vdp_data		;scroll_b h_scroll data set

	move.w	#5,optionmode
	move.w	#$ff00,swdata1		;swdata clear

	move.w	x_base,d0
	move.w	y_base,d1
	add.w	actwk0+xcount,d0
	add.w	actwk0+ycount,d1
	lsr.w	#3,d0
	andi.w	#$07e,d0
	lsl.w	#3,d1
	andi.w	#$380,d1
	add.w	d1,d0
	move.w	d0,mapcnt
	rts
to_optionnco:
	eori.w	#$0010,nocolflag	; no col flag
*	eori.w	#$2000,blkrevers
	bra.w	option_end

to_error:
	bsr.w	grayclr
	move.w	optionmode,optcntsave
*	move.w	#14,optionmode
	move.w	#15,optionmode
	bra.w	optcntclr
;------------------------------------------------------------------------------
option2:
	move.b	#1,actwk0+mvstop	;cursol move stop
	lea	octbl24(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1	;initial cansel ?
	bne.w	op2_end			;yes
	btst.b	#bit_c,swdata1+1	;initial ok ?
	bne.b	?00			;yes
	rts
?00:
	move.w	savesnm,savenm
	move.w	scrxnmsave,d0
	move.w	d0,scrxnm
	mulu	#16,d0
	move.w	d0,x_size
	move.w	scrynmsave,d0
	move.w	d0,scrynm
	mulu	#16,d0
	move.w	d0,y_size

	lea	colorsave,a1
	lea	colorwk+$40,a2
	bsr.w	rcopy40

*	racdma	colorwk,0,64,2		;color set
*	svram	$100*$20		;cg data set
	lea	cgblock,a0
	moveq	#0,d0
	move.w	(a0)+,d0
	beq.b	?jump
	lsl.l	#2,d0
	lsr.w	#2,d0
	ori.w	#$4000,d0
	swap	d0
	move.l	d0,vdp_cmd
	bsr.w	bitdev
	move.w	#0,cgblock

	lea	blockcol,a0
	lea	blocktbl2,a2
	move.w	#768-1,d1
?loop:
	moveq	#0,d0
	move.b	(a0)+,d0
	lsl.w	#3,d0
	lea	colblk,a1
	adda.w	d0,a1
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	dbra	d1,?loop
?jump:
	move.w	#0,actwk0+xcount	;cursol point clear
	move.w	#0,actwk0+ycount
op2_end:
	bra.w	to_option1
;------------------------------------------------------------------------------
option3:
	move.b	#1,actwk0+mvstop
	lea	octbl32(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.b	op3_end
	btst.b	#bit_c,swdata1+1
	bne.b	?00
	rts
?00:
	lea	octbl34(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	bsr.w	sync
	bsr.w	loads28
op3_end:
	bra.w	to_option1
;------------------------------------------------------------------------------
option4:
	move.b	#1,actwk0+mvstop
	lea	octbl29(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.b	op4_end
	btst.b	#bit_c,swdata1+1
	bne.b	?00
	rts
?00:
	lea	octbl28(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	bsr.w	sync
	lea	blockwork,a0
	move.w	savenm,d0
	lsl.w	#8,d0
	lsl.w	#1,d0
	bsr.w	saves28
op4_end:
	bra.w	to_option1
;------------------------------------------------------------------------------
option5:
	move.b	#1,actwk0+mvstop
	btst.b	#bit_c,swdata1+1
	bne.b	?jump
	btst.b	#bit_b,swdata1+1
	beq.b	op5_end
?jump:
	bclr.b	#2,actwk0+actflg
	bset.b	#0,actwk1+actflg
	bsr.w	mess_clr		;message clear
	bsr.w	option_end
	tst.b	crossflg
	beq.b	cross_clr		;yes
cross_set_big:
	boxset	crossmap,$d000,32,32	;cross map set
	move.w	#$91*$100+00010000b,vdp_cmd
	rts
cross_set_small:
	boxset	crossmap_s,$d000,32,32	;small cross map set
	move.w	#$91*$100+00010000b,vdp_cmd
	rts
cross_clr:
	svram	$d000
	lea	vdp_data,a1
	moveq	#0,d1
	bsr.w	vfill800
	bsr.w	vfill800
	move.w	#$91*$100+00000000b,vdp_cmd
op5_end:
	rts
;------------------------------------------------------------------------------
option7:
	move.b	#0,actwk0+mvstop
	bsr.w	grayclr
	tst.w	optcnt7			;end mode ?
	bne.b	?01			;yes
?00:					;start mode
	lea	octbl20(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.w	op7_end
	btst.b	#bit_c,swdata1+1
	bne.b	?000
	rts
?000:
	bsr.w	cparaset
	move.l	a1,curadrsave
	move.w	d1,cursxsave
	move.w	d2,cursysave
	move.w	#1,optcnt7
	rts
?01:
	lea	octbl21(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	bsr.w	grayset
	btst.b	#bit_b,swdata1+1
	bne.w	optcntclr
	btst.b	#bit_c,swdata1+1
	bne.b	?010
	rts
?010:
	bsr.w	cparaset
	move.l	curadrsave,curadr
	cmp.w	cursxsave,d1
	bcs.w	to_error
	cmp.w	cursysave,d2
	bcs.w	to_error
	sub.w	cursxsave,d1
	sub.w	cursysave,d2
	move.w	d1,cursx
	move.w	d2,cursy
	bsr.w	grayclr
op7_end:
	bra.w	to_option1
;------------------------------------------------------------------------------
option8:
	move.b	#0,actwk0+mvstop
	lea	octbl23(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.w	to_option1
	btst.b	#bit_c,swdata1+1
	bne.b	?00
	btst.b	#bit_a,swdata1+1
	bne.w	?revers
	rts
?00:
	bsr.w	cparaset
	add.w	cursx,d4
	cmp.w	x_size,d4
	bcc.w	to_error
	add.w	cursy,d5
	cmp.w	y_size,d5
	bcc.w	to_error
	move.w	d1,d0			;x_start
	move.w	d2,d1			;y_start
	move.w	cursx,d4
	move.w	cursy,d5
	move.w	d0,d7
	lea	blocksave,a2
?loop0:
	move.w	d4,d6
	move.w	d7,d0
?loop1:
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
	move.w	(a2)+,0(a1,d2.w)
	addq.w	#1,d0
	dbra	d6,?loop1
	addq.w	#1,d1
	dbra	d5,?loop0
?end:
	rts

?revers:
	bsr.w	cparaset
	add.w	cursx,d4
	cmp.w	x_size,d4
	bcc.w	to_error
	add.w	cursy,d5
	cmp.w	y_size,d5
	bcc.w	to_error
	move.w	d1,d0			;x_start
	move.w	d2,d1			;y_start
	move.w	cursx,d4
	move.w	cursy,d5
	move.w	d0,d7
	lea	blocksave,a2
	move.w	d4,d3
	addq.w	#1,d3
	add.w	d3,d3
	adda.w	d3,a2
?loop2:
	move.w	d4,d6
	move.w	d7,d0
?loop3:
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
	move.w	-(a2),d3
	eori.w	#$0800,d3
	move.w	d3,0(a1,d2.w)
	addq.w	#1,d0
	dbra	d6,?loop3
	move.w	d4,d3
	addq.w	#1,d3
	lsl.w	#2,d3
	adda.w	d3,a2
	addq.w	#1,d1
	dbra	d5,?loop2
	rts

;------------------------------------------------------------------------------
option9:
	move.b	#0,actwk0+mvstop
	bsr.w	grayclr
	tst.w	optcnt9			;end mode ?
	bne.b	?01			;yes
?00:
	lea	octbl20(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.w	to_option1
	btst.b	#bit_c,swdata1+1
	bne.b	?000
	rts
?000:
	bsr.w	cparaset
	move.l	a1,curadrsave1
	move.w	d1,cursxsave1
	move.w	d2,cursysave1
	move.w	#1,optcnt9
	rts
?01:
	lea	octbl21(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	bsr.w	grayset4
	btst.b	#bit_b,swdata1+1
	bne.w	optcntclr
	btst.b	#bit_c,swdata1+1
	bne.b	?010
	rts
?010:
	bsr.w	cparaset
	move.w	cursxsave1,d0		;x_start
	move.w	cursysave1,d1		;y_start
	cmp.w	d0,d4
	bcs.w	to_error
	cmp.w	d1,d5
	bcs.w	to_error
	sub.w	d0,d4			;x_counter
	sub.w	d1,d5			;y_counter
	lea	blocksave,a2
	move.w	d0,d7
?loop0:
	move.w	d4,d6
	move.w	d7,d0
?loop1:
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
	move.w	blocknm,0(a1,d2.w)
	addq.w	#1,d0
	dbra	d6,?loop1
	addq.w	#1,d1
	dbra	d5,?loop0
	bra.w	to_option1
?end:
	rts
;------------------------------------------------------------------------------
option10:
	move.b	#0,actwk0+mvstop
	lea	octbl26(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.w	to_option1
	btst.b	#bit_c,swdata1+1
	bne.b	?00
	rts
?00:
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
	andi.w	#$07ff,d0
	move.w	blocknm,d1
	move.w	savenm,d7
	lsl.w	#8,d7
	subq.w	#1,d7
	lea	blockwork,a1
?loop:
	move.w	(a1),d2
	andi.w	#$07ff,d2
	cmp.w	d0,d2
	bne.b	?loopend
	move.w	(a1),d2
	andi.w	#$f800,d2
	or.w	d1,d2
	move.w	d2,(a1)
?loopend:
	addq.w	#2,a1
	dbra	d7,?loop

	bra.w	to_option1
;------------------------------------------------------------------------------
option11:
	move.b	#1,actwk0+mvstop
	btst.b	#bit_b,swdata1+1
	beq.b	?end
*	racdma	colorwk,0,64,2		;color set
	bra.w	to_option1
?end:
	rts
;------------------------------------------------------------------------------
option12:
	move.b	#1,actwk0+mvstop
	lea	octbl32(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.w	to_option1
	btst.b	#bit_c,swdata1+1
	bne.b	?00
	rts
?00:
	lea	octbl34(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	bsr.w	sync

;	lea	blockwork,a1		;screen block data clear
;	moveq	#0,d1
;	moveq	#$5800/$800-1,d7
;?lp0:
;	bsr.w	rfill800
;	dbra	d7,?lp0

	bsr.w	loads28			;screen block data load

	lea	cgblock,a1
	lea	blockwork,a2
	move.w	savenm,d7
	lsl.w	#8,d7
	subq.w	#1,d7
?loop:
	moveq	#0,d0
	move.b	(a1)+,d0
	move.w	d0,(a2)+
	dbra	d7,?loop

;	lea	blockwork,a1
;	move.w	savenm,d0
;	lsl.w	#8,d0
;	subq.w	#1,d0
;	move.w	d0,d1
;	move.w	d0,d7
;	adda.w	d0,a1			;byte address
;	lsl.w	#1,d1
;	lea	blockwork,a2
;	adda.w	d1,a2			;word address
;	subq.w	#1,d7
;?lp1:
;	moveq	#0,d2
;	move.b	-(a1),d2
;	move.w	d2,-(a2)
;	dbra	d7,?lp1

	bra.w	to_option1
;------------------------------------------------------------------------------
option13:
	move.b	#1,actwk0+mvstop
	lea	octbl29(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.w	to_option1
	btst.b	#bit_c,swdata1+1
	bne.b	?00
	rts
?00:
	lea	octbl28(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	bsr.w	sync

	lea	blockwork,a1
	lea	cgblock,a2
	move.w	savenm,d7
	lsl.w	#8,d7
	subq.w	#1,d7
?loop:
	move.w	(a1)+,d1
	move.b	d1,(a2)+
	dbra	d7,?loop
	lea	cgblock,a0
	move.w	savenm,d0
	lsl.w	#8,d0
	bsr.w	saves28
	bra.w	to_option1

;	lea	blockwork,a1
;	lea	blockwork,a2
;	move.w	savenm,d0
;	lsl.w	#8,d0
;	lsl.w	#1,d0
;	move.w	d0,d7
;	subq.w	#1,d7
;?lp0:
;	move.w	(a1)+,d2
;	move.b	d2,(a2)+
;	dbra	d7,?lp0

	lea	blockwork,a0
	move.w	savenm,d0
	lsl.w	#8,d0
	bsr.w	saves28

;	lea	blockwork,a1
;	move.w	savenm,d0
;	lsl.w	#8,d0
;	subq.w	#1,d0
;	move.w	d0,d1
;	move.w	d0,d7
;	adda.w	d0,a1			;byte address
;	lsl.w	#1,d1
;	lea	blockwork,a2
;	adda.w	d1,a2			;word address
;	subq.w	#1,d7
;?lp1:
;	moveq	#0,d2
;	move.b	-(a1),d2
;	move.w	d2,-(a2)
;	dbra	d7,?lp1
	bra.w	to_option1
;------------------------------------------------------------------------------
option14:
	move.b	#1,actwk0+mvstop
	lea	octbl22(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_c,swdata1+1
	beq.b	?end
	move.w	optcntsave,optionmode
?end:
	rts
;------------------------------------------------------------------------------
optionmap:
	move.b	#1,actwk0+mvstop
	btst.b	#bit_b,swdata1+1
	beq.b	?end
	move.l	#$7c000003,vdp_cmd	;h_scroll ram address set_up
	move.w	#0,vdp_data		;scroll_a h_scroll data set
	move.w	#0,vdp_data		;scroll_b h_scroll data set

	move.w	mapcnt,d0
	move.w	d0,d1
	lsl.w	#3,d0
	andi.w	#$03f0,d0
*	move.w	x_base,d2
*	andi.w	#$000f,d2
*	add.w	d2,d0
	move.w	d0,x_base
	lsr.w	#3,d1
	andi.w	#$0070,d1
*	move.w	y_base,d2
*	andi.w	#$000f,d2
*	add.w	d2,d1
	move.w	d1,y_base
*	bra.w	to_option1
	bra.w	option_end
?end:
	rts
;------------------------------------------------------------------------------
optionpuls:
	move.b	#0,actwk0+mvstop
	bsr.w	grayclr
	tst.w	optcnt9			;end mode ?
	bne.b	?01			;yes
?00:
	lea	octbl20(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	btst.b	#bit_b,swdata1+1
	bne.w	to_option1
	btst.b	#bit_c,swdata1+1
	bne.b	?000
	rts
?000:
	bsr.w	cparaset
	move.l	a1,curadrsave1
	move.w	d1,cursxsave1
	move.w	d2,cursysave1
	move.w	#1,optcnt9
	rts
?01:
	lea	octbl21(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bsr.w	putchr
	bsr.w	grayset4
	btst.b	#bit_b,swdata1+1
	bne.w	optcntclr
	btst.b	#bit_c,swdata1+1
	bne.b	?010
	rts
?010:
	bsr.w	cparaset
	move.w	cursxsave1,d0		;x_start
	move.w	cursysave1,d1		;y_start
	cmp.w	d0,d4
	bcs.w	to_error
	cmp.w	d1,d5
	bcs.w	to_error
	sub.w	d0,d4			;x_counter
	sub.w	d1,d5			;y_counter
	lea	blocksave,a2
	move.w	d0,d7
	move.w	blocknm,-(sp)
?loop0:
	move.w	d4,d6
	move.w	d7,d0
?loop1:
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
	move.w	blocknm,0(a1,d2.w)
	addq.w	#1,blocknm
	move.w	blockmax,d2
	cmp.w	blocknm,d2
	bhi.b	?jump
	sub.w	d2,blocknm
?jump:
	addq.w	#1,d0
	dbra	d6,?loop1
	addq.w	#1,d1
	dbra	d5,?loop0
	move.w	(sp)+,blocknm
	bra.w	to_option1
?end:
	rts
;------------------------------------------------------------------------------
;-------------------------------------------------------
;	select menu display
;-------------------------------------------------------
koumoku_disp:
	move.w	optcnt1,d0			;object display
	add.w	d0,d0
	add.w	d0,d0
	lea	occhrtbl,a1
	movea.l	0(a1,d0.w),a0
	move.w	#col0+$8040,d0			;yellow character
	bsr.w	putchr
	rts
koumoku_set:
	boxset	panel_map,$e040,8,28		;option panel map set
	rts
koumoku_clr:
	boxset	panel_map+160,$e540,8,14	;option panel map clear
	rts

;-------------------------------------------------------
;	area select gray color set & clear
;-------------------------------------------------------
grayclr:
	lea	blockwork,a1
	move.l	#$7fff7fff,d1
	move.w	#($a600)/$20-1,d7
?loop:
	and.l	d1,(a1)+
	and.l	d1,(a1)+
	and.l	d1,(a1)+
	and.l	d1,(a1)+
	and.l	d1,(a1)+
	and.l	d1,(a1)+
	and.l	d1,(a1)+
	and.l	d1,(a1)+
	dbra	d7,?loop
	rts

grayset:
	bsr.w	cparaset
	move.w	cursxsave,d0		;x_start
	move.w	cursysave,d1		;y_start
	cmp.w	d0,d4
	bcs.b	?end
	cmp.w	d1,d5
	bcs.b	?end
	sub.w	d0,d4			;x_counter
	sub.w	d1,d5			;y_counter
	move.w	d4,d6
	move.w	d5,d7
	addq.w	#1,d6
	addq.w	#1,d7
	mulu	d6,d7
	add.w	d7,d7
	cmpi.w	#$800,d7
	bcc.w	to_error
	lea	blocksave,a2
	move.w	d0,d7
?loop0:
	move.w	d4,d6
	move.w	d7,d0
?loop1:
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
	move.w	0(a1,d2.w),(a2)+
	ori.w	#$8000,0(a1,d2.w)
	addq.w	#1,d0
	dbra	d6,?loop1
	addq.w	#1,d1
	dbra	d5,?loop0
?end:
	rts

grayset4:
	bsr.w	cparaset
	move.w	cursxsave1,d0		;x_start
	move.w	cursysave1,d1		;y_start
	cmp.w	d0,d4
	bcs.b	?end
	cmp.w	d1,d5
	bcs.b	?end
	sub.w	d0,d4			;x_counter
	sub.w	d1,d5			;y_counter
	lea	blocksave,a2
	move.w	d0,d7
?loop0:
	move.w	d4,d6
	move.w	d7,d0
?loop1:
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
	ori.w	#$8000,0(a1,d2.w)
	addq.w	#1,d0
	dbra	d6,?loop1
	addq.w	#1,d1
	dbra	d5,?loop0
?end:
	rts

;-------------------------------------------------------
;	cursol parameter set
;	  out	a1.l = blockwork address
;		d1.w = xcount
;		d2.w = ycount
;-------------------------------------------------------
cparaset:
	move.w	actwk0+xcount,d0
	move.w	actwk0+ycount,d1
	add.w	x_base,d0
	move.w	d0,d4
	add.w	y_base,d1
	move.w	d1,d5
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
	adda.w	d2,a1
	move.w	d4,d1
	move.w	d5,d2
	rts

;-------------------------------------------------------
;	message area display
;-------------------------------------------------------
mess_clr:
	lea	mtbl00(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bra.w	putchr
mess_edit:
	lea	mtbl01(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bra.w	putchr
mess_option:
	lea	mtbl02(pc),a0
	move.w	#col0+$8040,d0		;yellow character
	bra.w	putchr

;-------------------------------------------------------
;	counter +,-
;-------------------------------------------------------
cnt_pm_du:
	btst.b	#bit_u,swdata1+1
	beq.b	?00
	bsr.w	cntminus
?00:
	btst.b	#bit_d,swdata1+1
	beq.b	?01
	bsr.w	cntplus
?01:
	rts

cnt_pm_rl:
	btst.b	#bit_l,swdata1+1
	beq.b	?00
	bsr.w	cntminus
?00:
	btst.b	#bit_r,swdata1+1
	beq.b	?01
	bsr.w	cntplus
?01:
	rts

;-------------------------------------------------------
;	counter +-
;	    set a1.l = work address (data size = word)
;		d6.w = under limit
;		d7.w = upper limit
;-------------------------------------------------------
cntminus:
	move.w	(a1),d0
	subq.w	#1,d0
	cmp.w	d6,d0
	bge.b	?end
	move.w	d7,d0
?end:
	move.w	d0,(a1)
	rts
cntplus:
	move.w	(a1),d0
	addq.w	#1,d0
	cmp.w	d7,d0
	bls.b	?end
	move.w	d6,d0
?end:
	move.w	d0,(a1)
	rts

;-------------------------------------------------------
;	character lines set
;	    set	a0.l = table top address
;		d0.w = omit data
;-------------------------------------------------------
putchr:
	lea	vdp_data,a2
	move.w	(a0)+,d2		;loop counter
?loop0:
	move.l	(a0)+,a1		;table address
	move.l	(a0)+,vdp_cmd
?loop1:
	moveq	#0,d1
	move.b	(a1)+,d1		;space ?
	cmpi.b	#-1,d1			;endmk ?
	beq.b	?loopend		;yes
	add.w	d0,d1
	move.w	d1,(a2)			;character number set
	bra.b	?loop1
?loopend:
	dbra	d2,?loop0
	rts

	globals	off

octblall:
	dc.w	14-1
	dcav	oct00,$e540
	dcav	oct01,$e5c0
	dcav	oct02,$e640
	dcav	oct03,$e6c0
	dcav	oct04,$e740
	dcav	oct05,$e7c0
	dcav	oct06,$e840
	dcav	oct07,$e8c0
	dcav	oct08,$e940
	dcav	oct09,$e9c0
	dcav	oct10,$ea40
	dcav	oct11,$eac0
	dcav	oct12,$eb40
	dcav	oct13,$ebc0
occhrtbl:
	dc.l	octbl00,octbl01,octbl02,octbl03,octbl04,octbl05,octbl06,octbl07
	dc.l	octbl08,octbl09,octbl10,octbl11,octbl12,octbl13

octbl00:
	dcav1	oct00,$e540
octbl01:
	dcav1	oct01,$e5c0
octbl02:
	dcav1	oct02,$e640
octbl03:
	dcav1	oct03,$e6c0
octbl04:
	dcav1	oct04,$e740
octbl05:
	dcav1	oct05,$e7c0
octbl06:
	dcav1	oct06,$e840
octbl07:
	dcav1	oct07,$e8c0
octbl08:
	dcav1	oct08,$e940
octbl09:
	dcav1	oct09,$e9c0
octbl10:
	dcav1	oct10,$ea40
octbl11:
	dcav1	oct11,$eac0
octbl12:
	dcav1	oct12,$eb40
octbl13:
	dcav1	oct13,$ebc0

octbl20:
	dcav1	oct20,$ebc0
octbl21:
	dcav1	oct21,$ebc0
octbl22:
	dcav1	oct22,$ebc0
octbl23:
	dcav1	oct23,$ebc0
octbl24:
	dcav1	oct24,$ebc0
octbl25:
	dcav1	oct25,$ebc0
octbl26:
	dcav1	oct26,$ebc0
octbl28:
	dcav1	oct28,$ebc0
octbl29:
	dcav1	oct29,$ebc0
octbl31:
	dcav1	oct31,$ebc0
octbl32:
	dcav1	oct32,$ebc0
octbl34:
	dcav1	oct34,$ebc0

oct00:
	dc.b	mm,aa,pp,ii,nn,ii,tt,endmk
oct01:
	dc.b	ll,oo,aa,dd,endmk
oct02:
	dc.b	ss,aa,vv,ee,endmk
oct03:
	dc.b	mm,aa,pp,ss,ee,tt,endmk
oct04:
	dc.b	cc,rr,oo,ss,ss,endmk
oct05:
	dc.b	bb,oo,xx,ss,ee,tt,endmk
oct06:
	dc.b	bb,oo,xx,cc,oo,pp,yy,endmk
oct07:
	dc.b	bb,oo,xx,ff,ii,ll,ll,endmk
oct08:
	dc.b	bb,cc,hh,aa,nn,gg,ee,endmk
oct09:
	dc.b	cc,oo,ll,oo,rr,ss,ee,tt,endmk
oct10:
	dc.b	bb,oo,xx,pp,uu,ll,ss,endmk
oct11:
	dc.b	cc,oo,ll,bb,ll,oo,cc,kk,endmk
oct12:
	dc.b	bb,ss,hh,oo,ww,endmk
oct13:
	dc.b	cc,oo,ll,mm,oo,dd,ee,endmk

oct20:
	dc.b	ss,tt,aa,rr,tt,51,cc,52,endmk
oct21:
	dc.b	ee,nn,dd,sc,sc,51,cc,52,endmk
oct22:
	dc.b	ee,rr,rr,oo,rr,51,cc,52,endmk
oct23:
	dc.b	ss,ee,tt,sc,sc,51,cc,52,endmk
oct24:
	dc.b	ii,nn,ii,tt,sc,oo,kk,50,endmk
oct25:
	dc.b	qq,uu,ii,cc,kk,sc,mm,vv,endmk
oct26:
	dc.b	cc,hh,gg,50,sc,51,cc,52,endmk
oct28:
	dc.b	ss,aa,vv,ee,sc,nn,oo,ww,endmk
oct29:
	dc.b	ss,aa,vv,ee,sc,51,cc,52,endmk
oct31:
	dc.b	oo,kk,50,sc,sc,51,cc,52,endmk
oct32:
	dc.b	ll,oo,aa,dd,sc,51,cc,52,endmk
oct34:
	dc.b	ll,oo,aa,dd,sc,nn,oo,ww,endmk

mtbl00:
	dcav1	mess00,$ebc0
mtbl01:
	dcav1	mess01,$ecc2
mtbl02:
	dcav1	mess02,$ecc2
mess00:
	dc.b	sc,sc,sc,sc,sc,sc,sc,sc,endmk
mess01:
	dc.b	ee,dd,ii,tt,sc,sc,endmk
mess02:
	dc.b	oo,pp,tt,ii,oo,nn,endmk

;------------------------------------------------------------------------------
c	defl	col0+$8000
crossmap:
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c
	dc.w	$00+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c

crossmap_s:
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$2e+c
	dc.w	$2d+c,$2e+c,$2d+c,$2e+c,$2d+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c
	dc.w	$2f+c,$00+c,$2f+c,$00+c,$2f+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c
	dc.w	$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c,$00+c

	end
