;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

;-------------------------------------------------------
;	scroll
;-------------------------------------------------------

	xref	bitdev,bitdevr,colorset,colorset2,soundset,boxwrt,bgmset
	xref	alldevset,divdevset,divdevset2,playload,awasintbl
	xref	mapinittbl,zonemaptbl,scrchk,unlze,mapdevr,Decompact
	xref	zonec00blk
	xdef	scr_set,scroll,scrollwrt,mapwrt,vramadrset,mapinit,mapset
	xdef	mapwrt2,scrollwrtadva,advascroll
	xdef	hblockwrt2,vramadrset2
*** yama ************************************************************************
	xdef	zone0escrset
*********************************************************************************

*	globals	on

***********************************************************************
**		  set scroll limit etc.    for stage start.	     **
***********************************************************************
scr_set:
	clr.w	scrflaga
	clr.w	scrflagb
	clr.w	scrflagc
	clr.w	scrflagz
	clr.w	sc2flaga
	clr.w	sc2flagb
	clr.w	sc2flagc
	clr.w	sc2flagz

	clr.w	scrflagaw
	clr.w	scrflagbw
	clr.w	scrflagcw
	clr.w	scrflagzw
	clr.w	sc2flagaw
	clr.w	sc2flagbw
	clr.w	sc2flagcw
	clr.w	sc2flagzw
	clr.b	scroll_start
	clr.b	scrollmode
	clr.b	scrollshake
	clr.b	scrollstop
	clr.b	scrollstop2

	moveq 	#00,d0
	move.b	d0,zone_flag
	move.w	d0,logotimer
	move.w	d0,logocnt
	move.w	d0,scrb_h_offset
	move.w	d0,scrb_v_offset
	move.w	stageno,d0
	ror.b	#1,d0
	lsr.w	#4,d0
	lea	scr_lim_tbl(pc,d0.w),a0
	move.l	(a0)+,d0
	move.l	d0,scralim_left
	move.l	d0,scralim_n_left
	move.l	d0,scralim2_left
	move.l	(a0)+,d0
	move.l	d0,scralim_up
	move.l	d0,scralim_n_up
	move.l	d0,scralim2_up

	move.w	#$1010,scra_h_count
	move.w	#$0060,scra_vline
	move.w	#$0060,sc2a_vline
	bra.w	playposiset

;------------------------------------------------------
;	zone scroll limit data
;------------------------------------------------------
scr_lim_tbl:
	;	lim,l;lim,r;lim,u;lim,d
;zone 00
	dc.w	$0000,$29a0,$0000,$0320	; stage 0
	dc.w	$0000,$2940,$0000,$0420	; stage 1
;zone 01
	dc.w	$0000,$3fff,$0000,$0720	; stage 0
	dc.w	$0000,$3fff,$0000,$0720	; stage 1
;zone 02
	dc.w	$0000,$3fff,$0000,$0720	; stage 0
	dc.w	$0000,$3fff,$0000,$0720	; stage 1
;zone 03
	dc.w	$0000,$3fff,$0000,$0720	; stage 0
	dc.w	$0000,$3fff,$0000,$0720	; stage 1
;zone 04
	dc.w	$0000,$2280,$ff00,$0800	; stage 0
	dc.w	$0000,$1e80,$ff00,$0800	; stage 1
;zone 05
	dc.w	$0000,$2a80,$ff00,$0800	; stage 0
	dc.w	$0000,$3fff,$ff00,$0800	; stage 1
;zone 06
	dc.w	$0000,$3fff,$0000,$0720	; stage 0
	dc.w	$0000,$3fff,$0000,$0720	; stage 1
;zone 07
	dc.w	$0000,$2800,$0000,$0720	; stage 0
	dc.w	$0000,$3280,$0000,$0720	; stage 1
;zone 08
	dc.w	$0000,$3fff,$0000,$0720	; stage 0
	dc.w	$0000,$3fff,$0000,$0720	; stage 1
;zone 09
	dc.w	$0000,$3fff,$0000,$0720	; stage 0
	dc.w	$0000,$3fff,$0000,$0720	; stage 1
;zone 0a
	dc.w	$0000,$2f80,$0000,$0680	; stage 0
	dc.w	$0000,$2d00,$0000,$0680	; stage 1
;zone 0b
	dc.w	$0000,$2380,$03c0,$0720	; stage 0
	dc.w	$0000,$3fff,$0060,$0720	; stage 1
;zone 0c
	dc.w	$0000,$27a0,$0000,$0720	; stage 0
	dc.w	$0000,$2a80,$0000,$0720	; stage 1
;zone 0d
	dc.w	$0000,$2780,$0000,$0720	; stage 0
	dc.w	$0000,$2a80,$0000,$0720	; stage 1
;zone 0e
	dc.w	$0000,$1000,$00c8,$00c8	; stage 0
	dc.w	$0000,$1000,$00c8,$00c8	; stage 1
;zone 0f
	dc.w	$0000,$28c0,$0200,$0600	;$03a0	; stage 0
	dc.w	$0000,$3fff,$0180,$0710	;$05a0	; stage 1
;zone 10
	dc.w	$0000,$3fff,$0000,$0000	; stage 0
	dc.w	$0000,$3fff,$0000,$0720	; stage 1

playposiset:
	tst.b	plflag
	beq.b	?jump
	jsr	playload
	move.w	playerwk+xposi,d1
	move.w	playerwk+yposi,d0
	bra.b	?jump2
?jump:
	move.w	stageno,d0
	ror.b	#1,d0
	lsr.w	#5,d0
	lea	playpositbl(pc,d0.w),a1
	moveq	#0,d1
	move.w	(a1)+,d1
	move.w	d1,playerwk+xposi
	moveq	#0,d0
	move.w	(a1),d0
	move.w	d0,playerwk+yposi
?jump2:
	sub.w	#$a0,d1
	bcc.b	?jump3
	moveq	#0,d1
?jump3:
	move.w	scralim_right,d2
	cmp.w	d2,d1
	bcs.b	?jump6
	move.w	d2,d1
?jump6:
	move.w	d1,scra_h_posit
	move.w	d1,sc2a_h_posit
	subi.w	#$60,d0
	bcc.b	?jump4
	moveq	#0,d0
?jump4:
	cmp.w	scralim_down,d0
	blt.b	?jump5
	move.w	scralim_down,d0
?jump5:
	move.w	d0,scra_v_posit
	move.w	d0,sc2a_v_posit

	bsr.w	scrbinit

	rts

playpositbl:
	dc.w	$0060,$028f,$0060,$02af	;zone00
	dc.w	$0060,$028f,$0060,$02af	;zone01
	dc.w	$0060,$01ac,$0060,$01ac	;zone02
	dc.w	$0060,$028f,$0060,$02af	;zone03
	dc.w	$0060,$028c,$0060,$05ec	;zone04
	dc.w	$0060,$020c,$0060,$02af	;zone05
*	dc.w	$2c60,$05ec,$01e0,$04cc	;zone06
*	dc.w	$28c0,$042c,$01e0,$04cc	;zone06
	dc.w	$0060,$04cc,$01e0,$04cc	;zone06
	dc.w	$0060,$03ef,$0060,$06af	;zone07
	dc.w	$0230,$01ac,$0230,$01ac	;zone08
	dc.w	$0060,$028f,$0060,$02af	;zone09
	dc.w	$0060,$06ac,$0060,$056c	;zone0a
	dc.w	$0060,$06ac,$0060,$05ac	;zone0b
	dc.w	$0060,$02ac,$0060,$058c	;zone0c
	dc.w	$0060,$01ec,$0060,$012c	;zone0d
	dc.w	$0060,$012d,$0060,$012d	;zone0e
	dc.w	$0060,$037e,$0060,$037e	;zone0f
	dc.w	$0120,$0070,$0140,$0070	;zone10

;------------------------------------------------------------------------------
scrbinit:
	tst.b	plflag
	bne.b	?jump
	move.w	d0,scrb_v_posit
	move.w	d0,scrc_v_posit
	move.w	d1,scrb_h_posit
	move.w	d1,scrc_h_posit
	move.w	d1,scrz_h_posit
	move.w	d0,sc2b_v_posit
	move.w	d0,sc2c_v_posit
	move.w	d1,sc2b_h_posit
	move.w	d1,sc2c_h_posit
	move.w	d1,sc2z_h_posit
?jump:
	moveq	#0,d2
	move.b	stageno,d2
	add.w	d2,d2
	move.w	scrbinittbl(pc,d2.w),d2
	jmp	scrbinittbl(pc,d2.w)
scrbinittbl:
	dc.w	zone00init-scrbinittbl
	dc.w	zone01init-scrbinittbl
	dc.w	zone02init-scrbinittbl
	dc.w	zone03init-scrbinittbl
	dc.w	zone04init-scrbinittbl
	dc.w	zone05init-scrbinittbl
	dc.w	zone06init-scrbinittbl
	dc.w	zone07init-scrbinittbl
	dc.w	zone08init-scrbinittbl
	dc.w	zone09init-scrbinittbl
	dc.w	zone0ainit-scrbinittbl
	dc.w	zone0binit-scrbinittbl
	dc.w	zone0cinit-scrbinittbl
	dc.w	zone0dinit-scrbinittbl
	dc.w	zone0einit-scrbinittbl
	dc.w	zone0finit-scrbinittbl
	dc.w	zone10init-scrbinittbl
;------------------------------------------------------------------------------
zone00init:
	clr.l	scrb_h_posit
	clr.l	scrb_v_posit
	clr.l	scrc_v_posit
	clr.l	scrz_v_posit
	lea	hscrollwork,a2
	clr.l	(a2)+
	clr.l	(a2)+
	clr.l	(a2)+
	clr.l	sc2b_h_posit
	clr.l	sc2b_v_posit
	clr.l	sc2c_v_posit
	clr.l	sc2z_v_posit
	rts

zone01init:
zone03init:
*	rts
zone02init:
*	asr.w	#2,d0
*	addi.w	#$400,d0
*	move.w	d0,scrb_v_posit
*	asr.w	#3,d1
*	move.w	d1,scrb_h_posit
*	rts
zone04init:
zone05init:
	asr.w	#2,d0
*	addi.w	#$e0,d0
	move.w	d0,scrb_v_posit
	asr.w	#3,d1
	move.w	d1,scrb_h_posit
	rts
zone06init:
*	clr.l	scrb_h_posit
*	clr.l	scrb_v_posit
	rts
zone07init:
	clr.l	scrb_h_posit
	clr.l	scrb_v_posit
	clr.l	scrc_v_posit
	clr.l	scrz_v_posit
	lea	hscrollwork,a2
	clr.l	(a2)+
	clr.l	(a2)+
	clr.l	(a2)+
	clr.l	sc2b_h_posit
	clr.l	sc2b_v_posit
	clr.l	sc2c_v_posit
	clr.l	sc2z_v_posit
	rts

zone08init:
*	asr.w	#1,d0
*	move.w	d0,scrb_v_posit
*	clr.l	scrb_h_posit
*	rts

*	asl.l	#4,d0		*16
*	move.l	d0,d2
*	asl.l	#1,d0		*32
*	add.l	d2,d0
*	asr.l	#8,d0
*	addq.w	#1,d0
*	move.w	d0,scrb_v_posit
*	clr.l	scrb_h_posit
*	rts

zone09init:
	rts

zone0ainit:
	lsr.w	#3,d0
	addi.w	#$50,d0
	move.w	d0,scrb_v_posit
	clr.l	scrb_h_posit
	rts

zone0binit:
*120/6a0 6c0/6=120
*120/320 360/3=120
	clr.l	scrb_h_posit
	clr.l	sc2b_h_posit

	tst.b	stageno+1
	bne.b	?jump
	divu	#3,d0
	subi.w	#$140,d0
	move.w	d0,scrb_v_posit
	move.w	d0,sc2b_v_posit
	rts
?jump:
	divu	#6,d0
	subi.w	#$010,d0
	move.w	d0,scrb_v_posit
	move.w	d0,sc2b_v_posit
	rts

zone0cinit:
	clr.l	scrb_h_posit
	clr.l	scrb_v_posit
	clr.l	sc2b_v_posit
	rts

zone0dinit:
	lsr.w	#2,d0
	move.w	d0,scrb_v_posit
	move.w	d0,sc2b_v_posit
	lsr.w	#1,d1
	move.w	d1,scrc_h_posit
	lsr.w	#2,d1
	move.w	d1,scrb_h_posit
	rts

zone0einit:
	rts

zone0finit:
	tst.b	stageno+1
	beq.b	?jump
	subi.w	#$0e0,d0
	lsr.w	#1,d0
	move.w	d0,scrb_v_posit
	bra.b	?jump2
?jump:
	subi.w	#$180,d0
	move.w	d0,scrb_v_posit
?jump2:
	muls	#$119,d1
	asr.l	#8,d1
	move.w	d1,scrb_h_posit
	move.w	d1,scrb_h_positn
	clr.w	scrb_h_posit+2
	clr.w	scrb_h_positn+2
	clr.l	scrc_v_posit
	clr.l	scrz_v_posit
	rts
zone10init:
	clr.l	scrb_h_posit
	clr.l	scrb_v_posit
	rts
;------------------------------------------------------------------------------

***********************************************************************
**		  move scroll					     **
***********************************************************************
scroll:
	tst.b	scroll_start
	beq.b	?jump
	rts
?jump:
	clr.w	scrflaga
	clr.w	scrflagb
	clr.w	scrflagc
	clr.w	scrflagz
	clr.w	sc2flaga
	clr.w	sc2flagb
	clr.w	sc2flagc
	clr.w	sc2flagz
	clr.w	scra_hz
	clr.w	scra_vz
	clr.w	sc2a_hz
	clr.w	sc2a_vz

	cmpi.b	#$10,stageno
	bne.w	?jump1
	tst.w	editmode
	beq.w	?jump2
?jump1:
	tst.b	scrollstop
	bne.b	?jump11
	lea	playerwk,a0
	lea	scra_h_posit,a1
	lea	scralim_left,a2
	lea	scrflaga,a3
	lea	scra_hz,a4
	lea	scrollwait,a5
	lea	playposiwk,a6
	cmpi.w	#2,playermode
	bne.b	?jump12
	lea	scrollwait2,a5
	lea	playposiwk2,a6
?jump12:
	bsr	scroll_h	      ; h control.(left & right)
	lea	scra_h_count,a2
	bsr	scroll_hw
	lea	scra_v_posit,a1
	lea	scralim_left,a2
	lea	scra_vz,a4
	move.w	scra_vline,d3
	cmpi.w	#2,playermode
	bne.b	?jump10
	move.w	sc2a_vline,d3
?jump10:
	bsr	scroll_v	      ; v control.(up	& down )
	lea	scra_v_count,a2
	bsr	scroll_vw
?jump11:
	tst.w	dualmode		; dual mode check
	beq.b	?jump2
	tst.b	scrollstop2
	bne.b	?jump2
	lea	playerwk2,a0
	lea	sc2a_h_posit,a1
	lea	scralim2_left,a2
	lea	sc2flaga,a3
	lea	sc2a_hz,a4
	lea	scrollwait2,a5
	lea	playposiwk2,a6
	bsr	scroll_h	      ; h control.(left & right)
	lea	sc2a_h_count,a2
	bsr	scroll_hw
	lea	sc2a_v_posit,a1
	lea	scralim2_left,a2
	lea	sc2a_vz,a4
	move.w	sc2a_vline,d3
	bsr	scroll_v	      ; v control.(up	& down )
	lea	sc2a_v_count,a2
	bsr	scroll_vw
?jump2:
	bsr.w	scrchk
	move.w	scra_v_posit,vscroll
	move.w	scrb_v_posit,vscroll+2
	move.l	scra_h_posit,scra_h_posi_crt
	move.l	scra_v_posit,scra_v_posi_crt

	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	move.w	scrsettbl(pc,d0.w),d0
	jmp	scrsettbl(pc,d0.w)
;------------------------------------------------------------------------------
scrsettbl:
	dc.w	zone00scrset-scrsettbl
	dc.w	zone01scrset-scrsettbl
	dc.w	zone02scrset-scrsettbl
	dc.w	zone03scrset-scrsettbl
	dc.w	zone04scrset-scrsettbl
	dc.w	zone05scrset-scrsettbl
	dc.w	zone06scrset-scrsettbl
	dc.w	zone07scrset-scrsettbl
	dc.w	zone08scrset-scrsettbl
	dc.w	zone09scrset-scrsettbl
	dc.w	zone0ascrset-scrsettbl
	dc.w	zone0bscrset-scrsettbl
	dc.w	zone0cscrset-scrsettbl
	dc.w	zone0dscrset-scrsettbl
	dc.w	zone0escrset-scrsettbl
	dc.w	zone0fscrset-scrsettbl
	dc.w	zone10scrset-scrsettbl
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
advascroll:
	move.w	scrb_v_posit,vscroll+2

	addq.w	#1,scra_h_posit
	move.w	scra_h_posit,d2
	neg.w	d2
	asr.w	#2,d2

	lea	hscrollbuff,a1

	moveq	#0,d0
	move.w	#20*8-1,d1
?loop1:
	move.l	d0,(a1)+
	dbra	d1,?loop1

	move.w	d2,d0
	move.w	#4*8-1,d1
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2

	move.w	d0,d3
	move.b	systemtimer+3,d1
	andi.w	#07,d1
	bne.b	?jump2
	subq.w	#1,hscrollwork
?jump2:
	move.w	hscrollwork,d1
	andi.w	#$001f,d1
	lea	zone00settbl(pc),a2
	lea	(a2,d1.w),a2
	move.w	#2*8-1,d1
?loop3:
	move.b	(a2)+,d0
	ext.w	d0
	add.w	d3,d0
	move.l	d0,(a1)+
	dbra	d1,?loop3
	rts

zone00scrset:
	tst.w	dualmode		; dual mode check
	bne.w	zone00setd

	ifnz	0
*000 - 700
*080 - 180
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#4,d5		*16

	moveq	#0,d5
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
	endif

	ifnz	0
	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scra_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
	endif

	move.w	scrb_v_posit,vscroll+2

	lea	hscrollbuff,a1
	move.w	scra_h_posit,d0
	neg.w	d0
	move.w	d0,d2
	swap	d0
zone00setsub:
	move.w	#0,d0
	move.w	#22-1,d1
?loop1:
	move.l	d0,(a1)+
	dbra	d1,?loop1

*$2800 => $c0
	move.w	d2,d0
	asr.w	#6,d0
	move.w	#50-1+8,d1
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2

	move.w	d0,d3
	move.b	systemtimer+3,d1
	andi.w	#07,d1
	bne.b	?jump
	subq.w	#1,hscrollwork
?jump:
	move.w	hscrollwork,d1
	andi.w	#$001f,d1
	lea	zone00settbl,a2
	lea	(a2,d1.w),a2
	move.w	#21-1,d1
?loop3:
	move.b	(a2)+,d0
	ext.w	d0
	add.w	d3,d0
	move.l	d0,(a1)+
	dbra	d1,?loop3

	move.w	#0,d0
	move.w	#11-1,d1
?loop4:
	move.l	d0,(a1)+
	dbra	d1,?loop4

	move.w	d2,d0
	asr.w	#4,d0
	move.w	#16-1,d1
?loop5:
	move.l	d0,(a1)+
	dbra	d1,?loop5

	move.w	d2,d0
	asr.w	#4,d0
	move.w	d0,d1
	asr.w	#1,d1
	add.w	d1,d0
	move.w	#16-1,d1
?loop6:
	move.l	d0,(a1)+
	dbra	d1,?loop6

	move.l	d0,d4
	swap	d4
	move.w	d2,d0
	asr.w	#1,d0
	move.w	d2,d1
	asr.w	#3,d1
	sub.w	d1,d0			*$0000~$2000
	ext.l	d0
	asl.l	#8,d0
	divs	#48,d0
	ext.l	d0
*	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	asr.w	#3,d3
*	move.w	#48-1,d1
	move.w	#15-1,d1
?loop7:
	move.w	d4,(a1)+
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop7

	move.w	#18/2-1,d1
?loop8:
	move.w	d4,(a1)+
	move.w	d3,(a1)+
	move.w	d4,(a1)+
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop8

	move.w	#(15+32)/3-1,d1
?loop9:
	move.w	d4,(a1)+
	move.w	d3,(a1)+
	move.w	d4,(a1)+
	move.w	d3,(a1)+
	move.w	d4,(a1)+
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop9
	rts

zone00settbl:
	dc.b	01,02,01,03,01,02,02,01,02,03,01,02,01,02,00,00
	dc.b	02,00,03,02,02,03,02,02,01,03,00,00,01,00,01,03
	dc.b	01,02,01,03,01,02,02,01,02,03,01,02,01,02,00,00
	dc.b	02,00,03,02,02,03,02,02,01,03,00,00,01,00,01,03
	dc.b	01,02
zone00setd:
	move.b	systemtimer+3,d1
	andi.w	#07,d1
	bne.b	?jump
	subq.w	#1,hscrollwork
?jump:
	move.w	scrb_v_posit,vscroll+2
	andi.l	#$fffefffe,vscroll

	lea	hscrollbuff,a1
	move.w	scra_h_posit,d0
	move.w	#22/2-1,d1
	bsr.b	zone00setd2

	moveq	#0,d0
	move.w	d0,vscroll3+2
	subi.w	#$e0,vscroll3+2
	move.w	sc2a_v_posit,vscroll3
	subi.w	#$e0,vscroll3
	andi.l	#$fffefffe,vscroll3

	lea	hscrollbuff+28*8/2*4-16,a1
	move.w	sc2a_h_posit,d0
	move.w	#22/2-1+4,d1
zone00setd2:
	neg.w	d0
	move.w	d0,d2
	swap	d0

	move.w	#0,d0
*	move.w	#22/2-1,d1
?loop1:
	move.l	d0,(a1)+
	dbra	d1,?loop1

*$2800 => $c0
	move.w	d2,d0
	asr.w	#6,d0
	move.w	#58/2-1,d1
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2

	move.w	d0,d3
	move.w	hscrollwork,d1
	andi.w	#$001f,d1
	lea	zone00settbl,a2
	lea	(a2,d1.w),a2
	move.w	#22/2-1,d1
?loop3:
	move.b	(a2)+,d0
	ext.w	d0
	add.w	d3,d0
	move.l	d0,(a1)+
	dbra	d1,?loop3

	move.w	#0,d0
	move.w	#10/2-1,d1
?loop4:
	move.l	d0,(a1)+
	dbra	d1,?loop4

	move.w	d2,d0
	asr.w	#4,d0
	move.w	#16/2-1,d1
?loop5:
	move.l	d0,(a1)+
	dbra	d1,?loop5

	move.w	d2,d0
	asr.w	#4,d0
	move.w	d0,d1
	asr.w	#1,d1
	add.w	d1,d0
	move.w	#16/2-1,d1
?loop6:
	move.l	d0,(a1)+
	dbra	d1,?loop6

	move.w	d2,d0
	asr.w	#1,d0
	move.w	d2,d1
	asr.w	#3,d1
	sub.w	d1,d0			*$0000~$2000
	ext.l	d0
	asl.l	#8,d0
	divs	#48,d0
	ext.l	d0
*	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	asr.w	#3,d3
	move.w	#(48+32)/2-1,d1
?loop7:
	move.w	d2,(a1)+
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop7
	rts

	ifnz	0
zone00setd:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#4,d5		*16

	moveq	#0,d5
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	andi.l	#$fffefffe,vscroll

	lea	hscrollbuff,a1
	move.w	#28*8/2-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
zone00setd2:
	move.w	sc2a_hz,d4
	ext.l	d4
	asl.l	#6,d4
	add.l	d4,sc2b_h_posit
	moveq	#0,d0
	move.w	d0,vscroll3+2
	subi.w	#$e0,vscroll3+2
	move.w	sc2a_v_posit,vscroll3
	subi.w	#$e0,vscroll3
	andi.l	#$fffefffe,vscroll3

	lea	hscrollbuff+28*8/2*4-16,a1
	move.w	#28*8/2-1+4,d1
	move.w	sc2a_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	sc2b_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts

	endif

;------------------------------------------------------------------------------
zone02scrset:
	ifnz	0
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#6,d5		*16
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	endif
	rts
;------------------------------------------------------------------------------
zone04scrset:
zone05scrset:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#6,d5		*16
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
;------------------------------------------------------------------------------
zone06scrset:
	move.w	scrb_hz,d4
	ext.l	d4
	asl.l	#8,d4
	moveq	#2,d6
	bsr.w	scrollb_h
	move.w	scrb_vz,d5
	ext.l	d5
	lsl.l	#8,d5
	moveq	#6,d6
	bsr.w	scrollb_v
	move.w	scrb_v_posit,vscroll+2

	move.l	scrb_h_posit,d0
	move.l	d0,d1

	lea	hscrollwork,a2
	move.l	d0,(a2)+
	move.l	d1,(a2)+
	addi.l	#$00008000,(a2)+
	addi.l	#$00004000,(a2)+
	addi.l	#$00002000,(a2)+

	lea	zone06scrtbl,a3
	cmpi.w	#$2700,scra_h_posit
	bcc.b	?jump
	lea	zone06scrtbl2,a3
?jump:
	lea	hscrollwork,a2
	lea	hscrollbuff,a1
	move.w	scrb_v_posit,d1
	andi.w	#$7ff,d1
	moveq	#0,d0
	moveq	#0,d3
?loop:
	move.b	(a3)+,d0
	addq.w	#1,a3
	sub.w	d0,d1
	bcc.b	?loop
	neg.w	d1

	move.w	#28*8-1,d2
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.b	-1(a3),d3
	move.w	(a2,d3.w),d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	subq.w	#1,d1
	bne.b	?jump2
	move.b	(a3)+,d1
	move.b	(a3)+,d3
	move.w	(a2,d3.w),d0
	neg.w	d0
?jump2:
	dbra	d2,?loop2
	rts
zone06scrtbl:
	dc.b	12*16,00,12*16,00,08*16,00
	dc.b	02*16,08,03*16,12,03*16,16,02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16,02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16,02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16
	dc.b	08*16,04,08*16,04		;escape ship position
	dc.b	02*16,08,03*16,12,03*16,16,02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16

	dc.b	12*16,00,12*16,00,08*16,00	;loop you

zone06scrtbl2:
	dc.b	12*16,00,12*16,00,08*16,00
	dc.b	02*16,08,03*16,12,03*16,16,02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16,02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16,02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16,02*16,08,03*16,12,03*16,16
	dc.b	02*16,08,03*16,12,03*16,16

	dc.b	12*16,00,12*16,00,08*16,00	;loop you

;------------------------------------------------------------------------------
zone07scrset:
	tst.w	dualmode		; dual mode check
	bne.w	zone07setd

*	move.b	#1,scrollmode
	tst.b	scrollmode
	bne.w	zone07set_2

	move.w	scrb_v_posit,vscroll+2

	lea	hscrollbuff,a1
	move.w	scra_h_posit,d0
	neg.w	d0
	move.w	d0,d2
	swap	d0

	move.w	d2,d0
	asr.w	#3,d0
	move.w	#128-1,d1
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2

	move.l	d0,d4

	move.w	hscrollwork+$22,d0
	addq.w	#4,hscrollwork+$22
	sub.w	d0,d2

	move.w	d2,d0
*	neg.w	d0
	move.w	d0,d1
	asr.w	#1,d0
	asr.w	#4,d1
	sub.w	d1,d0
	ext.l	d0
	asl.l	#8,d0
	divs	#112,d0
	ext.l	d0
	asl.l	#8,d0

	lea	hscrollwork,a2

	moveq	#0,d3
	move.w	d1,d3
	swap	d3
	add.l	d0,d3
	swap	d3
	move.w	d3,(a2)+
	swap	d3
	add.l	d0,d3
	swap	d3
	move.w	d3,(a2)+
	swap	d3
	add.l	d0,d3
	swap	d3
	move.w	d3,(a2)+
	move.w	d3,(a2)+
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3
	moveq	#4-1,d1
?loop:
	move.w	d3,(a2)+
	move.w	d3,(a2)+
	move.w	d3,(a2)+
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop

	add.l	d0,d0
	add.l	d0,d0

	move.w	d3,d4
	move.l	d4,(a1)+
	move.l	d4,(a1)+
	move.l	d4,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	move.w	d3,d4
	move.l	d4,(a1)+
	move.l	d4,(a1)+
	move.l	d4,(a1)+
	move.l	d4,(a1)+
	move.l	d4,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3

	move.w	d3,d4
	move.w	#7-1,d1
?loop3:
	move.l	d4,(a1)+
	dbra	d1,?loop3
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3

	move.w	d3,d4
	move.w	#8-1,d1
?loop4:
	move.l	d4,(a1)+
	dbra	d1,?loop4
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3

	move.w	d3,d4
	move.w	#10-1,d1
?loop5:
	move.l	d4,(a1)+
	dbra	d1,?loop5
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3

	move.w	d3,d4
	move.w	#15-1,d1
?loop6:
	move.l	d4,(a1)+
	dbra	d1,?loop6
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3

	move.w	#3-1,d2
?loop7:
	move.w	d3,d4
	move.w	#16-1,d1
?loop8:
	move.l	d4,(a1)+
	dbra	d1,?loop8
	swap	d3
	add.l	d0,d3
	add.l	d0,d3
	add.l	d0,d3
	add.l	d0,d3
	swap	d3
	dbra	d2,?loop7

	rts
zone07set_2:
	move.w	scrb_hz,d4
	ext.l	d4
	lsl.l	#8,d4
	moveq	#2,d6
	bsr.w	scrollb_h
	move.w	scrb_vz,d5
	ext.l	d5
	lsl.l	#8,d5
	moveq	#0,d6
	bsr.w	scrollb_v

*	move.b	scrflagb,d0
*	move.b	d0,d1
*	andi.b	#$0c,d0
*	lsl.b	#4,d1
*	andi.b	#$30,d1
*	or.b	d1,d0
*	move.b	d0,scrflagb
*	move.l	scra_h_posit,scrb_h_posit
*	move.l	scra_v_posit,scrb_v_posit
	move.w	scrb_v_posit,vscroll+2

	move.w	scra_v_posit,vscroll
	move.w	scrb_v_posit,vscroll+2

	moveq	#0,d2
	tst.b	scrollshake
	beq.b	?jump
	move.w	gametimer,d0
	andi.w	#$3f,d0
	lea	zone00settbl,a1
	lea	(a1,d0.w),a1
	moveq	#0,d0
	move.b	(a1)+,d0
	add.w	d0,vscroll
	add.w	d0,vscroll+2
	add.w	d0,scra_v_posi_crt
	move.b	(a1)+,d2
	add.w	d2,scra_h_posi_crt
?jump:
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	add.w	d2,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	add.w	d2,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts



zone07setd:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#2,d5		*16

	moveq	#0,d5
	bsr.w	scrollb_hv
	move.b	#0,scrflagb

	move.w	scrb_v_posit,vscroll+2
	andi.l	#$fffefffe,vscroll

	lea	hscrollbuff,a1
	move.w	#28*8/2-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
zone07setd2:
	move.w	sc2a_hz,d4
	ext.l	d4
	asl.l	#6,d4
	add.l	d4,sc2b_h_posit
	moveq	#0,d0
	move.w	d0,vscroll3+2
	subi.w	#$e0,vscroll3+2
	move.w	sc2a_v_posit,vscroll3
	subi.w	#$e0,vscroll3
	andi.l	#$fffefffe,vscroll3

	lea	hscrollbuff+28*8/2*4-16,a1
	move.w	#28*8/2-1+4,d1
	move.w	sc2a_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	sc2b_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts

;------------------------------------------------------------------------------
zone08scrset:
	ifnz	0

	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#7,d5		*16
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts

	endif


	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	moveq	#2,d6
	bsr.w	scrollb_h
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#7,d5		*16
	moveq	#6,d6
	bsr.w	scrollb_v
	move.w	scrb_v_posit,vscroll+2

	lea	hscrollwork,a1
	move.w	scra_h_posit,d2
	neg.w	d2

	move.w	d2,d0
	asr.w	#1,d0
	move.w	#8-1,d1
?loop1:
	move.w	d0,(a1)+
	dbra	d1,?loop1

	move.w	d2,d0
	asr.w	#3,d0
	sub.w	d2,d0			*$0000~$2000
	ext.l	d0
	asl.l	#4-1,d0
	divs	#8,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	asr.w	#1,d3

	lea	hscrollwork+6*8*2,a2
	swap	d3
	add.l	d0,d3
	swap	d3
	move.w	d3,(a1)+
	move.w	d3,(a1)+
	move.w	d3,(a1)+
	move.w	d3,-(a2)
	move.w	d3,-(a2)
	move.w	d3,-(a2)
	swap	d3
	add.l	d0,d3
	swap	d3
	move.w	d3,(a1)+
	move.w	d3,(a1)+
	move.w	d3,-(a2)
	move.w	d3,-(a2)
	swap	d3
	add.l	d0,d3
	swap	d3
	move.w	d3,(a1)+
	move.w	d3,-(a2)
	swap	d3
	add.l	d0,d3
	swap	d3
	move.w	d3,(a1)+
	move.w	d3,-(a2)
*	swap	d3
*	add.l	d0,d3
*	swap	d3
*	move.w	d3,(a1)+
*	move.w	d3,-(a2)

*	move.w	d2,d0
*	asr.w	#2,d0
	move.w	scrb_h_posit,d0
	neg.w	d0
	move.w	#26-1,d1
?loop2:
	move.w	d0,(a1)+
	dbra	d1,?loop2

	adda.w	#7*2,a1

	move.w	d2,d0
	asr.w	#1,d0
	move.w	#24-1,d1
?loop3:
	move.w	d0,(a1)+
	dbra	d1,?loop3

	lea	hscrollwork,a2
	move.w	scrb_v_posit,d0
	move.w	d0,d2
	andi.w	#$3f0,d0
	lsr.w	#3,d0
	lea	(a2,d0.w),a2
	bra.w	zonescrsetsub

;------------------------------------------------------------------------------
zone0ascrset:
	move.w	scra_hz,d0
	ext.l	d0
	asl.l	#5,d0
	add.l	d0,scrb_h_posit
	move.w	scra_vz,d0
	ext.l	d0
	asl.l	#5,d0
	move.l	scrb_v_posit,d3
	add.l	d3,d0
	moveq	#4,d6
	bsr.w	scrollb_v2
	move.w	scrb_v_posit,vscroll+2
;---------------------------------------
	lea	hscrollbuff+28*8*2*2,a1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d7
	neg.w	d7

	move.w	scrb_v_posit,d1
	subi.w	#$50,d1
	bcc.s	?jump
	moveq	#0,d1
?jump:
	subi.w	#(16+6)*8,d1
	bcs.s	?jump2
	moveq	#0,d1
?jump2:
	move.w	#28*8-1,d6
	add.w	d6,d1
	move.w	d7,d0
	bsr.s	z0a_loop
	bsr.s	waru12
	bsr.s	waru16
	bsr.s	waru08
	move.w	d7,d0
	asr.w	#4,d0
	moveq	#7-1,d1
	bsr.s	z0a_loop				; adj.

	move.b	systemtimer+3,d1
	andi.w	#07,d1
	bne.b	?jump3
	subq.w	#1,hscrollwork
?jump3:
	move.w	hscrollwork,d1
	andi.w	#$001f,d1
	lea	zone00settbl(pc),a2
	lea	(a2,d1.w),a2
	moveq	#4*8-1+1,d1
?loop3:
	move.b	(a2)+,d0
	ext.w	d0
*	asr.w	#1,d0
	move.l	d0,-(a1)
	subq.w	#1,d6
	bmi.s	?esc
	dbra	d1,?loop3				; taiyo yura_yura

	bsr.s	waru12
	bsr.s	waru16
	bsr.s	waru08
	bsr.s	waru16
	bsr.s	waru12
	move.w	d7,d0
	moveq	#(3+6)*8-1,d1
	bsr.s	z0a_loop
?esc:
	rts
waru08:
	move.w	d7,d0
	asr.w	#2,d0
	bra.s	watta
waru12:
	move.w	d7,d0
	asr.w	#3,d0
	bra.s	watta
waru16:
	move.w	d7,d0
	asr.w	#4,d0
watta:
	moveq	#8-1,d1
z0a_loop:
	move.l	d0,-(a1)
	subq.w	#1,d6
	bmi.s	?esc
	dbra	d1,z0a_loop
	rts
?esc:
	addq.l	#4,a7
	rts

;------------------------------------------------------------------------------
zone0bscrset:
	tst.w	dualmode		; dual mode check
	bne.w	zone0bsetd

	move.w	scra_v_posit,d0
	move.l	scrb_v_posit,d3
	tst.b	stageno+1
	bne.b	?jump
	divu	#3,d0
	subi.w	#$140,d0
	bra.b	?jump1
?jump:
	divu	#6,d0
	subi.w	#$010,d0
?jump1:
	swap	d0
	moveq	#6,d6
	bsr.w	scrollb_v2
	move.w	scrb_v_posit,vscroll+2

*120/6a0 6c0/6=120
*120/320 360/3=120

	moveq	#0,d2				; Bill Mod
	tst.b	scrollshake
	beq.b	?bjump
	move.w	gametimer,d0
	andi.w	#$3f,d0
	lea	zone00settbl,a1
	lea	(a1,d0.w),a1
	moveq	#0,d0
	move.b	(a1)+,d0
	add.w	d0,vscroll
	add.w	d0,vscroll+2
	add.w	d0,scra_v_posi_crt
	move.b	(a1)+,d2
	add.w	d2,scra_h_posi_crt
?bjump:						; End Bill Mod

	lea	hscrollwork,a2
	lea	15*2(a2),a3
	move.w	scra_h_posit,d0
	ext.l	d0
	asl.l	#4,d0
	divs	#10,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	move.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?1
	move.w	d1,07*2(a2)	;0?1
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?2
	move.w	d1,06*2(a2)	;0?2
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?3
	move.w	d1,05*2(a2)	;0?3
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?4
	move.w	d1,04*2(a2)	;0?4
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?5
	move.w	d1,03*2(a2)	;0?5
	move.w	d1,08*2(a2)	;0?5
	move.w	d1,14*2(a2)	;0?5
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?6
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?7
	move.w	d1,02*2(a2)	;0?7
	move.w	d1,09*2(a2)	;0?7
	move.w	d1,13*2(a2)	;0?7
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?8
	move.w	d1,01*2(a2)	;0?8
	move.w	d1,10*2(a2)	;0?8
	move.w	d1,12*2(a2)	;0?8
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?9
	move.w	d1,(a2)		;0?9
	move.w	d1,11*2(a2)	;0?9

	lea	zone0bscrtbl,a3
	lea	hscrollwork,a2
	lea	hscrollbuff,a1
	move.w	scrb_v_posit,d1
	moveq	#0,d0
?loop:
	move.b	(a3)+,d0
	addq.w	#2,a2
	sub.w	d0,d1
	bcc.b	?loop
	neg.w	d1
	subq.w	#2,a2

	move.w	#28*8-1,d2
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	(a2)+,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	subq.w	#1,d1
	bne.b	?jump2
	move.b	(a3)+,d1
	move.w	(a2)+,d0
	neg.w	d0
?jump2:
	dbra	d2,?loop2
	rts
zone0bscrtbl:
	dc.b	37,23,18,07,07,02,02,48
	dc.b	13,19,32,64,32,19,13,48
	dc.b	02,02,07,07,32,18,23,37

zone0bsetd:
	moveq	#0,d0
	move.w	scra_v_posit,d0
	tst.b	stageno+1
	bne.b	?jump
	divu	#3,d0
	subi.w	#$140,d0
	bra.b	?jump1
?jump:
	divu	#6,d0
	subi.w	#$010,d0
?jump1:
	move.w	d0,scrb_v_posit
	move.w	d0,vscroll+2
	andi.l	#$fffefffe,vscroll

	lea	hscrollwork,a2
	lea	15*2(a2),a3
	move.w	scra_h_posit,d0
	ext.l	d0
	asl.l	#4,d0
	divs	#10,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	move.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?1
	move.w	d1,07*2(a2)	;0?1
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?2
	move.w	d1,06*2(a2)	;0?2
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?3
	move.w	d1,05*2(a2)	;0?3
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?4
	move.w	d1,04*2(a2)	;0?4
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?5
	move.w	d1,03*2(a2)	;0?5
	move.w	d1,08*2(a2)	;0?5
	move.w	d1,14*2(a2)	;0?5
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?6
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?7
	move.w	d1,02*2(a2)	;0?7
	move.w	d1,09*2(a2)	;0?7
	move.w	d1,13*2(a2)	;0?7
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?8
	move.w	d1,01*2(a2)	;0?8
	move.w	d1,10*2(a2)	;0?8
	move.w	d1,12*2(a2)	;0?8
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?9
	move.w	d1,(a2)		;0?9
	move.w	d1,11*2(a2)	;0?9

	lea	zone0bscrtbld,a3
	lea	hscrollwork,a2
	lea	hscrollbuff,a1
	move.w	scrb_v_posit,d1
	lsr.w	#1,d1
	moveq	#0,d0
?loop:
	move.b	(a3)+,d0
	addq.w	#2,a2
	sub.w	d0,d1
	bcc.b	?loop
	neg.w	d1
	subq.w	#2,a2

	move.w	#28*8/2-1,d2
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	(a2)+,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	subq.w	#1,d1
	bne.b	?jump2
	move.b	(a3)+,d1
	move.w	(a2)+,d0
	neg.w	d0
?jump2:
	dbra	d2,?loop2
	bra.b	zone0bsetd2
zone0bscrtbld:
	dc.b	38/2,22/2,18/2,08/2,06/2,02/2,02/2,48/2
	dc.b	12/2,20/2,32/2,64/2,32/2,20/2,12/2,48/2
	dc.b	02/2,02/2,06/2,08/2,32/2,18/2,22/2,38/2

*	dc.b	37,23,18,07,07,02,02,48
*	dc.b	13,19,32,64,32,19,13,48
*	dc.b	02,02,07,07,32,18,23,37

zone0bsetd2:
	moveq	#0,d0
	move.w	sc2a_v_posit,d0
	tst.b	stageno+1
	bne.b	?jump
	divu	#3,d0
	subi.w	#$140,d0
	bra.b	?jump1
?jump:
	divu	#6,d0
	subi.w	#$010,d0
?jump1:
	move.w	d0,sc2b_v_posit
	move.w	d0,vscroll3+2
	subi.w	#$e0,vscroll3+2
	move.w	sc2a_v_posit,vscroll3
	subi.w	#$e0,vscroll3
	andi.l	#$fffefffe,vscroll3

	lea	hscrollwork,a2
	lea	15*2(a2),a3
	move.w	sc2a_h_posit,d0
	ext.l	d0
	asl.l	#4,d0
	divs	#10,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	move.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?1
	move.w	d1,07*2(a2)	;0?1
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?2
	move.w	d1,06*2(a2)	;0?2
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?3
	move.w	d1,05*2(a2)	;0?3
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?4
	move.w	d1,04*2(a2)	;0?4
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?5
	move.w	d1,03*2(a2)	;0?5
	move.w	d1,08*2(a2)	;0?5
	move.w	d1,14*2(a2)	;0?5
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?6
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?7
	move.w	d1,02*2(a2)	;0?7
	move.w	d1,09*2(a2)	;0?7
	move.w	d1,13*2(a2)	;0?7
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?8
	move.w	d1,01*2(a2)	;0?8
	move.w	d1,10*2(a2)	;0?8
	move.w	d1,12*2(a2)	;0?8
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?9
	move.w	d1,(a2)		;0?9
	move.w	d1,11*2(a2)	;0?9

	lea	zone0bscrtbld+1,a3
	lea	hscrollwork,a2
	lea	hscrollbuff+28*8/2*4-16,a1
	move.w	sc2b_v_posit,d1
	lsr.w	#1,d1
	moveq	#38/2+8/2,d0
	bra.b	?jump3
?loop:
	move.b	(a3)+,d0
?jump3:
	addq.w	#2,a2
	sub.w	d0,d1
	bcc.b	?loop
	neg.w	d1
	subq.w	#2,a2

	move.w	#28*8/2-1+4,d2
	move.w	sc2a_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	(a2)+,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	subq.w	#1,d1
	bne.b	?jump2
	move.b	(a3)+,d1
	move.w	(a2)+,d0
	neg.w	d0
?jump2:
	dbra	d2,?loop2
	rts

;------------------------------------------------------------------------------
zone0cscrset:
	tst.w	dualmode		; dual mode check
	bne.w	zone0csetd

	move.w	scra_v_posit,d0
	lsr.w	#6,d0
	move.w	d0,scrb_v_posit
	move.w	scrb_v_posit,vscroll+2
	move.w	scra_h_posit,d2
	bsr.w	zone0cscrsub

	lea	zone0cscrtbl,a3
	lea	hscrollwork,a2
	lea	hscrollbuff,a1
	move.w	scrb_v_posit,d1
	moveq	#0,d0
?loop:
	move.b	(a3)+,d0
	addq.w	#2,a2
	sub.w	d0,d1
	bcc.b	?loop
	neg.w	d1
	subq.w	#2,a2

	move.w	#28*8-1,d2
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	(a2)+,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	subq.w	#1,d1
	bne.b	?jump2
?jump1:
	move.w	(a2)+,d0
	neg.w	d0
	move.b	(a3)+,d1
	beq.b	?jump3
?jump2:
	dbra	d2,?loop2
	rts
?jump3:
	move.w	#16-1,d1
	move.w	d0,d3
	move.b	systemtimer+3,d0
	lsr.w	#3,d0
	neg.w	d0
	andi.w	#$001f,d0
	lea	zone00settbl,a4
	lea	(a4,d0.w),a4
?loop3:
	move.b	(a4)+,d0
	ext.w	d0
	add.w	d3,d0
	move.l	d0,(a1)+
	dbra	d1,?loop3
	subi.w	#16,d2
	bra.b	?jump1

zone0cscrtbl:
	dc.b	01*16,01*16,01*16,01*16,01*16,01*16,01*16
	dc.b	01*16,00*16
	dc.b	15*16
;;;	even
zone0cscrsub:
	lea	hscrollwork,a1
	move.w	d2,d0
	asr.w	#3,d0
	sub.w	d2,d0			*$0000~$2000
	ext.l	d0
*	add.l	d0,d0

*	asl.l	#4,d0
*	divs	#7,d0
*	ext.l	d0

	asl.l	#5,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	move.w	#7-1,d1
?loop1:
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop1

	move.w	d2,d0
	asr.w	#3,d0
	move.w	d0,4(a1)
	asr.w	#1,d0
	move.w	d0,(a1)+
	move.w	d0,(a1)+
	rts

zone0csetd:
	move.w	scra_v_posit,d0
	lsr.w	#6,d0
	move.w	d0,scrb_v_posit
	move.w	scrb_v_posit,vscroll+2
	andi.l	#$fffefffe,vscroll
	move.w	scra_h_posit,d2
	bsr.w	zone0cscrsub

	lea	hscrollbuff,a1
	move.w	scrb_v_posit,d1
	moveq	#0,d0
	move.w	scra_h_posit,d0
	move.w	#28*8/2-1,d2
	lea	zone0cscrtbld,a3
	bsr.b	zone0csetdsub

	move.w	sc2a_v_posit,d0
	lsr.w	#6,d0
	move.w	d0,sc2b_v_posit
	move.w	d0,vscroll3+2
	subi.w	#$e0,vscroll3+2
	move.w	sc2a_v_posit,vscroll3
	subi.w	#$e0,vscroll3
	andi.l	#$fffefffe,vscroll3

	move.w	sc2a_h_posit,d2
	bsr.w	zone0cscrsub

	lea	hscrollbuff+28*8/2*4-16,a1
	move.w	sc2b_v_posit,d1
	moveq	#0,d0
	move.w	sc2a_h_posit,d0
	move.w	#28*8/2-1+4,d2
	lea	zone0cscrtbld-1,a3
zone0csetdsub:
	lsr.w	#1,d1
	lea	hscrollwork,a2
	moveq	#0,d3
?loop:
	move.b	(a3)+,d3
	addq.w	#2,a2
	sub.w	d3,d1
	bcc.b	?loop
	neg.w	d1
	subq.w	#2,a2

	neg.w	d0
	swap	d0
	move.w	(a2)+,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	subq.w	#1,d1
	bne.b	?jump2
?jump1:
	move.w	(a2)+,d0
	neg.w	d0
	move.b	(a3)+,d1
	beq.b	?jump3
?jump2:
	dbra	d2,?loop2
	rts
?jump3:
	move.w	#16/2-1,d1
	move.w	d0,d3
	move.b	systemtimer+3,d0
	lsr.w	#3,d0
	neg.w	d0
	andi.w	#$001f,d0
	lea	zone00settbl,a4
	lea	(a4,d0.w),a4
?loop3:
	move.b	(a4)+,d0
	ext.w	d0
	add.w	d3,d0
	move.l	d0,(a1)+
	dbra	d1,?loop3
	subq.w	#16/2,d2
	bra.b	?jump1

	dc.b	08/2,08/2
zone0cscrtbld:
	dc.b	01*16/2,01*16/2,01*16/2,01*16/2,01*16/2,01*16/2,01*16/2
	dc.b	01*16/2,00*16/2
	dc.b	15*16/2
;;;	even


	ifnz	0
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#2,d5		*16
	bsr.w	scrollb_hv
	clr.b	scrflagb

	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts

zone0csetd:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#2,d5		*16

	moveq	#0,d5
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	andi.l	#$fffefffe,vscroll

	lea	hscrollbuff,a1
	move.w	#28*8/2-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
zone0csetd2:
	move.w	sc2a_hz,d4
	ext.l	d4
	asl.l	#6,d4
	add.l	d4,sc2b_h_posit
	moveq	#0,d0
	move.w	d0,vscroll3+2
	subi.w	#$e0,vscroll3+2
	move.w	sc2a_v_posit,vscroll3
	subi.w	#$e0,vscroll3
	andi.l	#$fffefffe,vscroll3

	lea	hscrollbuff+28*8/2*4-16,a1
	move.w	#28*8/2-1+4,d1
	move.w	sc2a_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	sc2b_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
	endif

;------------------------------------------------------------------------------
zone0dscrset:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#6,d5
	bsr.w	scrollb_hv

	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	moveq	#4,d6
	bsr.w	scrollc_h		*êX

	move.w	scrb_v_posit,d0
	move.w	d0,scrc_v_posit
	move.w	d0,vscroll+2

	move.b	scrflagb,d0
	or.b	scrflagc,d0
	move.b	d0,scrflagz
	clr.b	scrflagb
	clr.b	scrflagc

	move.b	systemtimer+3,d1
	andi.w	#07,d1
	bne.b	?jump00
	subq.w	#1,hscrollwork
?jump00:
	lea	zone0dwrttbl+1,a0
	move.w	scrb_v_posit,d0
	move.w	d0,d2
	andi.w	#$3f0,d0
	lsr.w	#4,d0
	lea	(a0,d0.w),a0
	move.w	d0,d4

	lea	hscrollbuff,a1
	move.w	#14-1+1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	andi.w	#$0f,d2

	move.w	scrb_h_posit,d0
	cmpi.b	#18,d4
	beq.b	?jump2
	bcs.b	?jump0
	move.w	scrc_h_posit,d0
?jump0:
	neg.w	d0
	add.w	d2,d2
	jmp	?jump(pc,d2.w)
?loop:
	move.w	scrb_h_posit,d0
	cmpi.b	#18,d4
	beq.b	?jump3
	bcs.b	?jump1
	move.w	scrc_h_posit,d0
?jump1:
	neg.w	d0
?jump:
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	addq.b	#1,d4
	dbra	d1,?loop
	rts
?jump2:
	move.w	#16-1,d0
	sub.w	d2,d0
	move.w	d0,d2
	bra.b	?jump4
?jump3:
	move.w	#16-1,d2
?jump4:
	move.w	scrb_h_posit,d3
	neg.w	d3
	move.w	hscrollwork,d0
	andi.w	#$001f,d0
	lea	zone00settbl,a2
	lea	(a2,d0.w),a2
?loop3:
	move.b	(a2)+,d0
	ext.w	d0
	add.w	d3,d0
	move.l	d0,(a1)+
	dbra	d2,?loop3
	addq.b	#1,d4
	dbra	d1,?loop
	rts

;------------------------------------------------------------------------------
zone0escrset:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#8,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#8,d5
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2

	move.w	scra_h_posit,d4
	lea	hscrollwork,a2
	move.w	d4,(a2)+

	addq.w	#3,(a2)+
	addq.w	#2,(a2)+
	addq.w	#4,(a2)+
	addq.w	#1,(a2)+
	addq.w	#2,(a2)+
	addq.w	#4,(a2)+
	addq.w	#3,(a2)+
	addq.w	#4,(a2)+
	addq.w	#2,(a2)+
	addq.w	#6,(a2)+
	addq.w	#3,(a2)+
	addq.w	#4,(a2)+
	addq.w	#1,(a2)+
	addq.w	#2,(a2)+
	addq.w	#4,(a2)+
	addq.w	#3,(a2)+

	addq.w	#2,(a2)+
	addq.w	#3,(a2)+
	addq.w	#4,(a2)+
	addq.w	#1,(a2)+
	addq.w	#3,(a2)+
	addq.w	#4,(a2)+
	addq.w	#2,(a2)+
	addq.w	#1,(a2)
	move.w	(a2)+,d0
	moveq	#0,d1
	move.w	d0,d1
	lsr.w	#1,d0
	move.w	d0,(a2)+
	addq.w	#3,(a2)+
	addq.w	#2,(a2)+
	addq.w	#4,(a2)+
	swap	d1
	move.l	d1,d0
	lsr.l	#3,d1
	sub.l	d1,d0
	swap	d0
	move.w	d0,4(a2)
	swap	d0
	sub.l	d1,d0
	swap	d0
	move.w	d0,2(a2)
	swap	d0
	sub.l	d1,d0
	swap	d0
	move.w	d0,(a2)+
	addq.w	#4,a2
	addq.w	#1,(a2)+
	move.w	d4,(a2)+
	move.w	d4,(a2)+
	move.w	d4,(a2)+

	lea	zone0escrtbl,a3
	lea	hscrollwork,a2
	lea	hscrollbuff,a1
	move.w	scrb_v_posit,d1
	moveq	#0,d0
?loop:
	move.b	(a3)+,d0
	addq.w	#2,a2
	sub.w	d0,d1
	bcc.b	?loop
	neg.w	d1
	subq.w	#2,a2

	move.w	#28*8-1,d2
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	(a2)+,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	subq.w	#1,d1
	bne.b	?jump2
	move.b	(a3)+,d1
	move.w	(a2)+,d0
	neg.w	d0
?jump2:
	dbra	d2,?loop2
*** yama ************************************************************************
	moveq	#0,d2
	tst.b	scrollshake
	beq.b	?jump
	subq.w	#$01,logotimer
	bpl.b	?100
	clr.b	scrollshake
?100:
	move.w	gametimer,d0
	andi.w	#$3f,d0
	lea	zone00settbl,a1
	lea	(a1,d0.w),a1
	moveq	#0,d0
	move.b	(a1)+,d0
	add.w	d0,vscroll
	add.w	d0,vscroll+2
	add.w	d0,scra_v_posi_crt
	move.b	(a1)+,d2
	add.w	d2,scra_h_posi_crt
?jump:
	rts
*********************************************************************************

zone0escrtbl:
	dc.b	128
	dc.b	08,08,08,08,08,08,08,08
	dc.b	08,08,08,08,08,08,08,08
	dc.b	08,08,08,08,08,08,08,08,08,08,08,08
	dc.b	03,05,08,16
	dc.b	128,128,128
;;;	even
;------------------------------------------------------------------------------
zone0fscrset:
	move.w	scra_hz,d4
	ext.l	d4
	muls	#$119,d4
	moveq	#2,d6
	bsr.w	scrollb_hs
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#7,d5		*16
	tst.b	stageno+1
	bne.b	?jump
	asl.l	#1,d5
?jump:
	moveq	#6,d6
	bsr.w	scrollb_v
	move.w	scrb_v_posit,vscroll+2

	moveq	#0,d2				; Bill Mod
	tst.b	scrollshake
	beq.b	?bjump
	move.w	gametimer,d0
	andi.w	#$3f,d0
	lea	zone00settbl,a1
	lea	(a1,d0.w),a1
	moveq	#0,d0
	move.b	(a1)+,d0
	add.w	d0,vscroll
	add.w	d0,vscroll+2
	add.w	d0,scra_v_posi_crt
	move.b	(a1)+,d2
	add.w	d2,scra_h_posi_crt
?bjump:						; End Bill Mod

	lea	hscrollwork,a2
	lea	3*2(a2),a3
	move.w	scra_h_posit,d0
	ext.l	d0
	asl.l	#4,d0
	divs	#10,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	move.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?1
	swap	d1
	add.l	d1,d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?3
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?4
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?5
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?6
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?7
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?8
	swap	d1
	add.l	d0,d1
	swap	d1
	move.w	d1,(a3)+	;0?9
	move.w	d1,(a2)		;0?9
	move.w	d1,2*2(a2)	;0?9

	move.w	scrb_h_posit,d0
	move.w	d0,1*2(a2)	;1?3
	move.w	d0,11*2(a2)	;1?3
	move.w	d0,0*2(a2)	;1?3
	move.w	d0,2*2(a2)	;1?3
	move.w	d0,12*2(a2)	;1?3
	move.w	d0,13*2(a2)	;1?3
	move.w	d0,14*2(a2)	;1?3
	move.w	d0,15*2(a2)	;1?3

	lea	zone0fscrtbl,a3
	lea	hscrollwork,a2
	lea	hscrollbuff,a1
	move.w	scrb_v_posit,d1
	moveq	#0,d0
?loop:
	move.b	(a3)+,d0
	addq.w	#2,a2
	sub.w	d0,d1
	bcc.b	?loop
	neg.w	d1
	subq.w	#2,a2

	move.w	#28*8-1,d2
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	(a2)+,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	subq.w	#1,d1
	bne.b	?jump2
	move.b	(a3)+,d1
	move.w	(a2)+,d0
	neg.w	d0
?jump2:
	dbra	d2,?loop2
	rts
zone0fscrtbl:
	dc.b	11*16,07*16,03*16,06*16
	dc.b	21,12,14,06,12,31
	dc.b	03*16,12*16,15*16,15*16,15*16,15*16
;------------------------------------------------------------------------------
zone10scrset:
	tst.w	editmode
	bne.w	zone10scrsetsub

	lea	scra_h_posit,a1
	lea	scrflaga,a3
	lea	scra_hz,a4
	move.w	scrxspeed,d0
	move.w	(a1),d4			;scra_h_posit,d4
	add.w	(a1),d0			;scra_h_posit,d0
	move.w	d0,d1
	sub.w	(a1),d1			;scra_h_posit,d1
	asl.w	#8,d1
	move.w	d0,(a1)			;scra_h_posit
	move.w	d1,(a4)			;scra_hz

	lea	scra_h_count,a2
	bsr.w	scroll_hw

	lea	scra_v_posit,a1
	lea	scra_vz,a4
	move.w	scryspeed,d0
	move.w	(a1),d4			;scra_v_posit,d4
	add.w	(a1),d0			;scra_v_posit,d0
	move.w	d0,d1
	sub.w	(a1),d1			;scra_v_posit,d1
	asl.w	#8,d1
	move.w	d0,(a1)			;scra_v_posit
	move.w	d1,(a4)			;scra_vz

	lea	scra_v_count,a2
	bsr.w	scroll_vw

	move.w	scra_hz,d4
	beq.b	?jump
	move.w	#$100,d4
?jump:
	ext.l	d4
	asl.l	#7,d4
	moveq	#0,d5
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
zone10scrsetsub:


zone01scrset:
zone03scrset:
zone09scrset:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#6,d5		*16
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2
	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
;------------------------------------------------------------------------------
zonescrsetsub:
	lea	hscrollbuff,a1
	move.w	#14-1+1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	andi.w	#$0f,d2
	add.w	d2,d2
	move.w	(a2)+,d0
	jmp	?jump(pc,d2.w)
?loop:
	move.w	(a2)+,d0
?jump:
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	dbra	d1,?loop
	rts
;------------------------------------------------------------------------------
*******************************************************************************
scroll_hw:
	move.w	(a1),d0			;scra_h_posit,d0
	andi.w	#$0010,d0
	move.b	(a2),d1			;scra_h_count,d1
	eor.b	d1,d0
	bne.b	?end
	eori.b	#$0010,(a2)		;scra_h_count
	move.w	(a1),d0			;scra_h_posit,d0
	sub.w	d4,d0
	bpl.b	?jump
	bset.b	#2,(a3)			;scrflaga	; scroll write flag set
	rts
?jump:
	bset.b	#3,(a3)			;scrflaga	; scroll write flag set
?end:
	rts
scroll_h:
	move.w	(a1),d4			;scra_h_posit,d4
*	bra.b	scrh_move
scrh_move:
	tst.b	actionstop
	bne.b	?end
	move.w	(a5),d1			;scrollwait,d1
	beq.b	?jump2
	subi.w	#$100,d1
	move.w	d1,(a5)			;scrollwait
	moveq	#0,d1
	move.b	(a5),d1			;scrollwait,d1
	lsl.b	#2,d1
	addq.b	#4,d1
	move.w	2(a5),d0		;plposiwkadr,d0
	sub.b	d1,d0
	move.w	(a6,d0.w),d0
	andi.w	#$3fff,d0
	bra.b	?jump3
?jump2:
*	move.w	2(a5),d0		;plposiwkadr,d0
*	subq.b	#4,d0
*	move.w	(a6,d0.w),d0
*	andi.w	#$3fff,d0
	move.w	xposi(a0),d0
?jump3:
	sub.w	(a1),d0			;scra_h_posit,d0
*	subi.w	#$00a0,d0
	sub.w	#$90,d0			*$90
	blt.b	scrh_left_check
	sub.w	#$10,d0			*$20
	bge.b	scrh_right_check
	clr.w	(a4)			;scra_hz
?end:
	rts

scrh_left_check:
	cmpi.w	#-$10,d0
	bgt.b	?jump
	move.w	#-$10,d0
?jump:
	add.w	(a1),d0			;scra_h_posit,d0
	cmp.w	(a2),d0			;scralim_left,d0
	bgt.b	scrh_check_ok
	move.w	(a2),d0			;scralim_left,d0
	bra.b	scrh_check_ok

scrh_right_check:
	cmpi.w	#$10,d0
	bcs.b	?jump
	move.w	#$10,d0
?jump:
	add.w	(a1),d0			;scra_h_posit,d0
	cmp.w	2(a2),d0		;scralim_right,d0
	blt.b	scrh_check_ok
	move.w	2(a2),d0		;scralim_right,d0
scrh_check_ok:
	move.w	d0,d1
	sub.w	(a1),d1			;scra_h_posit,d1
	asl.w	#8,d1
	move.w	d0,(a1)			;scra_h_posit
	move.w	d1,(a4)			;scra_hz
	rts

*******************************************************************************
scroll_v:
	moveq	#0,d1
	move.w	yposi(a0),d0
	sub.w	(a1),d0			;scra_v_posit,d0
	cmpi.w	#$ff00,scralim_up
	bne.b	?jump0
*	cmpi.w	#$800,d0
*	blt.b	?jump0
	andi.w	#$7ff,d0
?jump0:
	btst.b	#cd_ball,cddat(a0)
	beq.b	?jump1
	subq.w	#5,d0
?jump1:
	btst.b	#cd_walk,cddat(a0)
	beq.b	?jump2
	addi.w	#$20,d0
	sub.w	d3,d0			;scra_vline,d0
	bcs.b	scrv_move_main2
	subi.w	#$40,d0
	bcc.b	scrv_move_main2
	tst.b	limmoveflag
	bne.b	scrv_move_sub2
	bra.b	scrv_end
?jump2:
	sub.w	d3,d0			;scra_vline,d0
	bne.b	scrv_move_main
	tst.b	limmoveflag
	bne.b	scrv_move_sub2
scrv_end:
	clr.w	(a4)			;scra_vz
	rts
scrv_move_main:
	cmpi.w	#$60,d3			;scra_vline
	bne.b	scrv_move_main1
	move.w	mspeed(a0),d1
	bpl.b	?jump
	neg.w	d1
?jump:
	cmpi.w	#$800,d1
	bcc.b	scrv_move_main2
	move.w	#$0600,d1
	cmpi.w	#$0006,d0
	bgt.b	scrv_move_plus
	cmpi.w	#-$006,d0
	blt.b	scrv_move_minus
	bra.b	scrv_move_sub
scrv_move_main1:
	move.w	#$0200,d1
	cmpi.w	#$0002,d0
	bgt.b	scrv_move_plus
	cmpi.w	#-$002,d0
	blt.b	scrv_move_minus
	bra.b	scrv_move_sub

scrv_move_main2:
	move.w	#$1000,d1
	cmpi.w	#$0010,d0
	bgt.b	scrv_move_plus
	cmpi.w	#-$010,d0
	blt.b	scrv_move_minus
	bra.b	scrv_move_sub
scrv_move_sub2:
	moveq	#0,d0
	move.b	d0,limmoveflag
scrv_move_sub:
	moveq	#0,d1
	move.w	d0,d1			; 2dot move
	add.w	(a1),d1			;scra_v_posit,d1	; data set d1
	tst.w	d0
	bpl.w	scrv_down_ch
	bra	scrv_up_ch
scrv_move_minus:
	neg.w	d1
*	move.w	#-$0400,d1
	ext.l	d1
	asl.l	#8,d1
	add.l	(a1),d1			;scra_v_posit,d1
	swap	d1
scrv_up_ch:
	cmp.w	4(a2),d1		;scralim_up,d1
	bgt.b	scrv_move
	cmpi.w	#$ff00,d1
	bgt.b	?jump
	andi.w	#$07ff,d1
*	andi.w	#$07ff,yposi(a0)	;playerwk+yposi
	andi.w	#$07ff,(a1)		;scra_v_posit
*	andi.w	#$03ff,8(a1)		;scrb_v_posit
	bra.b	scrv_move
?jump:
	move.w	4(a2),d1		;scralim_up,d1
	bra.b	scrv_move
scrv_move_plus:
*	move.w	#$0400,d1
	ext.l	d1
	asl.l	#8,d1
	add.l	(a1),d1			;scra_v_posit,d1
	swap	d1
scrv_down_ch:
	cmp.w	6(a2),d1		;scralim_down,d1
	blt.b	scrv_move
	subi.w	#$800,d1
	bcs.b	?jump
*	andi.w	#$07ff,yposi(a0)	;playerwk+yposi
	subi.w	#$0800,(a1)		;scra_v_posit
*	andi.w	#$03ff,8(a1)		;scrb_v_posit
	bra.b	scrv_move
?jump:
	move.w	6(a2),d1		;scralim_down,d1
scrv_move:
	move.w	(a1),d4			;scra_v_posit,d4
	swap	d1
	move.l	d1,d3
	sub.l	(a1),d3			;scra_v_posit,d3
	ror.l	#8,d3
	move.w	d3,(a4)			;scra_vz
	move.l	d1,(a1)			;scra_v_posit
	rts

scroll_vw:
	move.w	(a1),d0			;scra_v_posit,d0
	andi.w	#$0010,d0
	move.b	(a2),d1			;scra_v_count,d1
	eor.b	d1,d0
	bne.b	?end
	eori.b	#$0010,(a2)		;scra_v_count
	move.w	(a1),d0			;scra_v_posit,d0
	sub.w	d4,d0
	bpl.b	?jump
	bset.b	#0,(a3)			;scrflaga	; scroll write flag set
	rts
?jump:
	bset.b	#1,(a3)			;scrflaga	; scroll write flag set
?end:
	rts
*******************************************************************************
;------------------------------------------------------------------------------
scrollb_hv:
	move.l	scrb_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrb_h_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrb_h_count,d3
	eor.b	d3,d1
	bne.b	?jump2
	eori.b	#$0010,scrb_h_count
	sub.l	d2,d0
	bpl.b	?jump
	bset.b	#2,scrflagb	; scroll write flag set
	bra.b	?jump2
?jump:
	bset.b	#3,scrflagb	; scroll write flag set
?jump2:
scrollb_hvv:
	move.l	scrb_v_posit,d3
	move.l	d3,d0
	add.l	d5,d0
	move.l	d0,scrb_v_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrb_v_count,d2
	eor.b	d2,d1
	bne.b	?jump4
	eori.b	#$0010,scrb_v_count
	sub.l	d3,d0
	bpl.b	?jump3
	bset.b	#0,scrflagb	; scroll write flag set
	rts
?jump3:
	bset.b	#1,scrflagb	; scroll write flag set
?jump4:
	rts
;------------------------------------------------------------------------------
scrollb_h:
	move.l	scrb_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrb_h_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrb_h_count,d3
	eor.b	d3,d1
	bne.b	?jump2
	eori.b	#$0010,scrb_h_count
	sub.l	d2,d0
	bpl.b	?jump
	bset.b	d6,scrflagb	; scroll write flag set
	bra.b	?jump2
?jump:
	addq.b	#1,d6
	bset.b	d6,scrflagb	; scroll write flag set
?jump2:
	rts
;------------------------------------------------------------------------------
scrollb_v:
	move.l	scrb_v_posit,d3
	move.l	d3,d0
	add.l	d5,d0
scrollb_v2:
	move.l	d0,scrb_v_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrb_v_count,d2
	eor.b	d2,d1
	bne.b	?jump4
	eori.b	#$0010,scrb_v_count
	sub.l	d3,d0
	bpl.b	?jump3
	bset.b	d6,scrflagb	; scroll write flag set
	rts
?jump3:
	addq.b	#1,d6
	bset.b	d6,scrflagb	; scroll write flag set
?jump4:
	rts
;------------------------------------------------------------------------------
scrollb_hs:
	move.l	scrb_h_positn,d0
	add.l	d4,d0
	move.l	d0,scrb_h_positn
	lea	scrb_h_posit,a1
	move.w	(a1),d2
	move.w	scrb_h_positn,d0
	sub.w	d2,d0
	bcs.b	?leftcheck
	bhi.b	?rightcheck
	rts
?leftcheck:
	cmpi.w	#-$10,d0
	bgt.b	?jump
	move.w	#-$10,d0
	bra.b	?jump
?rightcheck:
	cmpi.w	#$10,d0
	bcs.b	?jump
	move.w	#$10,d0
?jump:
	add.w	(a1),d0			;scrb_h_posit,d0
	move.w	d0,(a1)			;scrb_h_posit
	move.w	d0,d1
	andi.w	#$0010,d1
	move.b	scrb_h_count,d3
	eor.b	d3,d1
	bne.b	?jump2
	eori.b	#$0010,scrb_h_count
	sub.w	d2,d0
	bpl.b	?jump1
	bset.b	d6,scrflagb	; scroll write flag set
	bra.b	?jump2
?jump1:
	addq.b	#1,d6
	bset.b	d6,scrflagb	; scroll write flag set
?jump2:
	rts
;------------------------------------------------------------------------------
scrollc_h:
	move.l	scrc_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrc_h_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrc_h_count,d3
	eor.b	d3,d1
	bne.b	?jump2
	eori.b	#$0010,scrc_h_count
	sub.l	d2,d0
	bpl.b	?jump
	bset.b	d6,scrflagc	; scroll write flag set
	bra.b	?jump2
?jump:
	addq.b	#1,d6
	bset.b	d6,scrflagc	; scroll write flag set
?jump2:
	rts
;------------------------------------------------------------------------------
scrollz_h:
	move.l	scrz_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrz_h_posit
	move.l	d0,d1
	swap	d1
	andi.w	#$0010,d1
	move.b	scrz_h_count,d3
	eor.b	d3,d1
	bne.b	?jump2
	eori.b	#$0010,scrz_h_count
	sub.l	d2,d0
	bpl.b	?jump
	bset.b	d6,scrflagz	; scroll write flag set
	bra.b	?jump2
?jump:
	addq.b	#1,d6
	bset.b	d6,scrflagz	; scroll write flag set
?jump2:
	rts

;------------------------------------------------------------------------------
;
;	scroll write
;
scrollwrtadva:
	lea	vdp_cmd,a5
	lea	vdp_data,a6

	lea	scrflagb,a2		; scroll write flag
	lea	scrb_h_posit,a3
	lea	mapwkb,a4
	move.w	#$6000,d2		; scroll b vram address set
	bsr.w	scrollwrtb

	lea	scrflagc,a2		; scroll write flag
	lea	scrc_h_posit,a3
	bra.w	scrollwrtc

scrollwrt:
	lea	vdp_cmd,a5
	lea	vdp_data,a6

	lea	scrflagbw,a2		; scroll write flag
	lea	scrb_h_posiw,a3
	lea	mapwkb,a4
	move.w	#$6000,d2		; scroll b vram address set
	bsr.w	scrollwrtb

	lea	scrflagcw,a2		; scroll write flag
	lea	scrc_h_posiw,a3
*	lea	mapwkb,a4
*	move.w	#$6000,d2		; scroll c vram address set
	bsr.w	scrollwrtc

	lea	scrflagzw,a2		; scroll write flag
	lea	scrz_h_posiw,a3
*	lea	mapwkb,a4
**	move.w	#$6000,d2		; scroll z vram address set
	bsr.w	scrollwrtz

	tst.w	dualmode		; dual mode check
	beq.b	?jump
	lea	sc2flagaw,a2		; scroll write flag
	lea	sc2a_h_posiw,a3
	lea	mapwka,a4
	move.w	#$6000,d2		; scroll a vram address set
	bsr.w	scrollwrt3
?jump:
	lea	scrflagaw,a2		; scroll write flag
	lea	scra_h_posiw,a3
	lea	mapwka,a4
	move.w	#$4000,d2		; scroll a vram address set

	tst.b	efectmoveflag
	beq.b	?jump2
	move.b	#0,efectmoveflag

	moveq	#-$10,d4
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	moveq	#-$10,d5
	move.w	d4,d1
	bsr.w	vramadrset
	move.w	d1,d4
	moveq	#-$10,d5
	bsr.w	hblockwrts
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	move.b	#0,scrflagaw
	rts
?jump2:
;---------------------------------------
scrollwrt2:
	tst.b	(a2)
	beq.b	?end

	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
*up write
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
*down write
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump2:
	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
*left write
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vblockwrt
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
*right write
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vblockwrt
?jump4:
?end:
	rts
;---------------------------------------
; dual mode only
scrollwrt3:
	tst.b	(a2)
	beq.b	?end

	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
*up write
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset2
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
*down write
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	vramadrset2
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump2:
	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
*left write
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset2
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vblockwrt
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
*right write
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vramadrset2
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vblockwrt
?jump4:
?end:
	rts
;---------------------------------------
scrollwrtb:
	tst.b	(a2)
	beq.w	?end

	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
*up write
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
*down write
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump2:
	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
*left write
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vblockwrt
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
*right write
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vblockwrt
?jump4:
*ÇyÇnÇmÇdÇSÅïÇyÇnÇmÇdÇT
	bclr.b	#4,(a2)			; scroll write flag check
	beq.b	?jump5
*up write
	moveq	#-$10,d4
	moveq	#0,d5
	bsr.w	vramadrset1
	moveq	#-$10,d4
	moveq	#0,d5
	moveq	#32-1,d6
	bsr.w	hblockwrt1
?jump5:
	bclr.b	#5,(a2)			; scroll write flag check
	beq.b	?jump6
*down write
	move.w	#$0e0,d4
	moveq	#0,d5
	bsr.w	vramadrset1
	move.w	#$0e0,d4
	moveq	#0,d5
	moveq	#32-1,d6
	bsr.w	hblockwrt1
?jump6:
	bclr.b	#6,(a2)			; scroll write flag check
	beq.b	?jump7
*up write
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	moveq	#32-1,d6
	bsr.w	hblockwrt2
?jump7:
	bclr.b	#7,(a2)			; scroll write flag check
	beq.b	?jump8
*down write
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$0e0,d4
	moveq	#-$10,d5
	moveq	#32-1,d6
	bsr.w	hblockwrt2
?jump8:
?end:
	rts
;---------------------------------------
scrollwrtc:
	tst.b	(a2)
	beq.w	?end
*	cmpi.b	#6-1,stageno
*	beq.w	scrollwrtc2
*
	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
*left write
	move.w	#$70,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$70,d4
	moveq	#-$10,d5
	moveq	#03-1,d6
	bsr.w	vblockwrt2
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
*right write
	move.w	#$70,d4
	move.w	#$140,d5
	bsr.w	vramadrset
	move.w	#$70,d4
	move.w	#$140,d5
	moveq	#03-1,d6
	bsr.w	vblockwrt2
?jump2:
*
?end:
	rts
;---------------------------------------
*ÇyÇnÇmÇdÇU
zone6wrttbl:
	dc.b	0
	dc.b	0,0,0,0,6,6,6,6,6,6,6,6,6,6,4,4
	dc.b	4,4,4,4,4,2,2,2,2,2,2,2,2,2,2,2
;;;	even
scrollwrtc2:
	moveq	#-$10,d4
	bclr.b	#0,(a2)			; scroll write flag check
	bne.b	?jump
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump4
	move.w	#$0e0,d4
?jump:
	lea	zone6wrttbl+1,a0
	move.w	scrb_v_posit,d0
	add.w	d4,d0
	andi.w	#$1f0,d0
	lsr.w	#4,d0
	move.b	(a0,d0.w),d0
	lea	vblockwrt3tbl,a3
	movea.w	(a3,d0.w),a3
	beq.b	?jump3
	moveq	#-$10,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	bsr.w	hblockwrt
	bra.b	?jump4
?jump3:
	moveq	#0,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset1
	movem.l	(sp)+,d4-d5		;reg. pop
	moveq	#32-1,d6
	bsr.w	hblockwrt1
?jump4:
	tst.b	(a2)
	bne.b	?jump5
	rts
?jump5:
scrollwrtc3:
*left & right write
	moveq	#-$10,d4
	moveq	#-$10,d5
	move.b	(a2),d0
	andi.b	#%10101000,d0
	beq.b	?jump
	lsr.b	#1,d0
	move.b	d0,(a2)
	move.w	#$140,d5
?jump:
	lea	zone6wrttbl,a0
	move.w	scrb_v_posit,d0
	andi.w	#$1f0,d0
	lsr.w	#4,d0
	lea	(a0,d0.w),a0
	bra.w	vblockwrt3
;---------------------------------------
scrollwrtz:
	tst.b	(a2)
	beq.w	?end
	cmpi.b	#$0d,stageno
	beq.w	scrollwrtz2
*	tst.b	stageno
*	bne.w	scrollwrtz2
*ÇyÇnÇmÇdÇPÅ@éRÇP
	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
*left write
	move.w	#$40,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$40,d4
	moveq	#-$10,d5
	moveq	#03-1,d6
	bsr.w	vblockwrt2
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
*right write
	move.w	#$40,d4
	move.w	#$140,d5
	bsr.w	vramadrset
	move.w	#$40,d4
	move.w	#$140,d5
	moveq	#03-1,d6
	bsr.w	vblockwrt2
?jump2:
?end:
	rts
;============================================
*ÇyÇnÇmÇdÇR
zone0dwrttbl:
	dc.b	2
	dc.b	2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2
	dc.b	2,2,2,4,4,4,4,4,4,4,4,4,4,4,4,4
	dc.b	4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
	dc.b	4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
;;;	even
scrollwrtz2:
	moveq	#-$10,d4
	bclr.b	#0,(a2)			; scroll write flag check
	bne.b	?jump
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump4
	move.w	#$0e0,d4
?jump:
	lea	zone0dwrttbl+1,a0
	move.w	scrb_v_posit,d0
	add.w	d4,d0
	andi.w	#$3f0,d0
	lsr.w	#4,d0
	move.b	(a0,d0.w),d0
	movea.w	vblockwrt3tbl(pc,d0.w),a3
	moveq	#-$10,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	bsr.w	hblockwrt
?jump4:
	tst.b	(a2)
	bne.b	?jump5
	rts
?jump5:
scrollwrtz3:
*left & right write
	moveq	#-$10,d4
	moveq	#-$10,d5
	move.b	(a2),d0
	andi.b	#%10101000,d0
	beq.b	?jump
	lsr.b	#1,d0
	move.b	d0,(a2)
	move.w	#$140,d5
?jump:
	lea	zone0dwrttbl,a0
	move.w	scrb_v_posit,d0
	andi.w	#$7f0,d0
	lsr.w	#4,d0
	lea	(a0,d0.w),a0
	bra.w	vblockwrt3
vblockwrt3tbl:
	dc.w	scrb_h_posiw&$ffff
	dc.w	scrb_h_posiw&$ffff
	dc.w	scrc_h_posiw&$ffff
	dc.w	scrz_h_posiw&$ffff
vblockwrt3:
	tst.w	dualmode		; dual mode check
	bne.b	vblockwrt3d
	moveq	#16-1,d6
	move.l	#(32*2*2)*$10000,d7
?loop:
	moveq	#0,d0
	move.b	(a0)+,d0
	btst.b	d0,(a2)			; scroll write flag check
	beq.b	?jump
	movea.w	vblockwrt3tbl(pc,d0.w),a3
	movem.l	d4-d5/a0,-(sp)		;reg. push
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	bsr.w	vramadrset
	bsr.w	blockwrt
	movem.l	(sp)+,d4-d5/a0		;reg. pop
?jump:
	addi.w	#$10,d4
	dbra	d6,?loop
	clr.b	(a2)
	rts
vblockwrt3d:
	moveq	#16-1,d6
	move.l	#(32*2*2)*$10000,d7
?loop:
	moveq	#0,d0
	move.b	(a0)+,d0
	btst.b	d0,(a2)			; scroll write flag check
	beq.b	?jump
	movea.w	vblockwrt3tbl(pc,d0.w),a3
	movem.l	d4-d5/a0,-(sp)		;reg. push
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	bsr.w	vramadrset
	bsr.w	blockwrtd
	movem.l	(sp)+,d4-d5/a0		;reg. pop
?jump:
	addi.w	#$10,d4
	dbra	d6,?loop
	clr.b	(a2)
	rts

;------------------------------------------------------------------------------
vblockwrt:
	moveq	#16-1,d6
vblockwrt2:
	add.w	(a3),d5			; h scroll position
	add.w	4(a3),d4		; v scroll position
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
	bsr.w	mapadrsets
	tst.w	dualmode		; dual mode check
	bne.b	vblockwrtd
?loop:
	move.w	(a0),d3
	andi.w	#$3ff,d3
	lsl.w	#3,d3
	lea	blockwk,a1		; block map work
	adda.w	d3,a1
	move.l	d1,d0
	bsr.w	blockwrt
	adda.w	#$10,a0	;@@@	addi.w	#$10,a0

	addi.w	#$100,d1
	andi.w	#%0000111111111111,d1

	addi.w	#$10,d4
	move.w	d4,d0
	andi.w	#$0070,d0
	bne.b	?jump2
	bsr.w	mapadrsets
?jump2:

	dbra	d6,?loop
	rts

vblockwrtd:
?loop:
	move.w	(a0),d3
	andi.w	#$3ff,d3
	lsl.w	#3,d3
	lea	blockwk,a1		; block map work
	adda.w	d3,a1
	move.l	d1,d0
	bsr.w	blockwrtd
	adda.w	#$10,a0	;@@@	addi.w	#$10,a0

	addi.w	#$080,d1
	andi.w	#%0000111111111111,d1

	addi.w	#$10,d4
	move.w	d4,d0
	andi.w	#$0070,d0
	bne.b	?jump2
	bsr.w	mapadrsets
?jump2:

	dbra	d6,?loop
	rts

;------------------------------------------------------------------------------
hblockwrt2:
	add.w	(a3),d5			; h scroll position
	add.w	4(a3),d4		; v scroll position
	bra.b	hblockwrts3
hblockwrt:
hblockwrts:
	moveq	#22-1,d6
	add.w	(a3),d5			; h scroll position
hblockwrt1:
	add.w	4(a3),d4		; v scroll position
hblockwrts3:
	tst.w	dualmode		; dual mode check
	bne.b	hblockwrtsd
	move.l	a2,-(sp)
	move.w	d6,-(sp)
	lea	hblockwk,a2
	move.l	d0,d1
	or.w	d2,d1
	swap	d1
	move.l	d1,-(sp)
	move.l	d1,(a5)			;address set up
	swap	d1
	bsr.w	mapadrsets
?loop:
	move.w	(a0),d3
	andi.w	#$3ff,d3
	lsl.w	#3,d3
	lea	blockwk,a1		; block map work
	adda.w	d3,a1
	bsr.w	blockwrts
	addq.w	#2,a0

	addq.b	#$04,d1
	bpl.b	?jump
	andi.b	#$7f,d1
	swap	d1
	move.l	d1,(a5)			;address set up
	swap	d1
?jump:
	addi.w	#$10,d5
	move.w	d5,d0
	andi.w	#$0070,d0
	bne.b	?jump2
	bsr.w	mapadrsets
?jump2:
	dbra	d6,?loop

	move.l	(sp)+,d1
	addi.l	#(32*2*2)*$10000,d1
	lea	hblockwk,a2
	move.l	d1,(a5)			;address set up
	swap	d1
	move.w	(sp)+,d6
?loop2:
	move.l	(a2)+,(a6)
	addq.b	#$04,d1
	bmi.b	?jump3
	ori.b	#$80,d1
	swap	d1
	move.l	d1,(a5)			;address set up
	swap	d1
?jump3:
	dbra	d6,?loop2
	movea.l	(sp)+,a2
	rts

hblockwrtsd:
	move.l	d0,d1
	or.w	d2,d1
	swap	d1
	move.l	d1,(a5)			;address set up
	swap	d1
	tst.b	d1
	bmi.b	hblockwrtsd2
	bsr.w	mapadrsets
?loop:
	move.w	(a0),d3
	andi.w	#$3ff,d3
	lsl.w	#3,d3
	lea	blockwk,a1		; block map work
	adda.w	d3,a1
	bsr.w	blockwrtsd
	addq.w	#2,a0

	addq.b	#$04,d1
	bpl.b	?jump
	andi.b	#$7f,d1
	swap	d1
	move.l	d1,(a5)			;address set up
	swap	d1
?jump:
	addi.w	#$10,d5
	move.w	d5,d0
	andi.w	#$0070,d0
	bne.b	?jump2
	bsr.w	mapadrsets
?jump2:
	dbra	d6,?loop
	rts
hblockwrtsd2:
	bsr.w	mapadrsets
?loop:
	move.w	(a0),d3
	andi.w	#$3ff,d3
	lsl.w	#3,d3
	lea	blockwk,a1		; block map work
	adda.w	d3,a1
	bsr.w	blockwrtsd
	addq.w	#2,a0

	addq.b	#$04,d1
	bmi.b	?jump
	ori.b	#$80,d1
	swap	d1
	move.l	d1,(a5)			;address set up
	swap	d1
?jump:
	addi.w	#$10,d5
	move.w	d5,d0
	andi.w	#$0070,d0
	bne.b	?jump2
	bsr.w	mapadrsets
?jump2:
	dbra	d6,?loop
	rts

mapadrsets:
	movem.l	d4-d5,-(sp)		;reg. push
*	add.w	(a3),d5			; h scroll position
*	add.w	4(a3),d4		; v scroll position

	move.w	d4,d3
	add.w	d3,d3
	andi.w	#$0f00,d3

	lsr.w	#3,d5			; hposi
	move.w	d5,d0
	lsr.w	#4,d0
	andi.w	#$007f,d0
	add.w	d3,d0

	moveq	#-1,d3			;lea	mapwk,a4	;$ff0000
	clr.w	d3
	move.b	0(a4,d0.w),d3
	lsl.w	#7,d3
	;
	andi.w	#$0070,d4
	andi.w	#$000e,d5
	add.w	d4,d3
	add.w	d5,d3
	movea.l	d3,a0
	;
	movem.l	(sp)+,d4-d5		;reg. pop
	rts

blockwrts:
	btst.b	#3,(a0)
	bne.b	blkwrts_ud
	btst.b	#2,(a0)
	bne.b	blkwrts_lr
blkwrts_nl:
	move.l	(a1)+,(a6)		;h_write
	move.l	(a1)+,(a2)+
	rts
blkwrts_lr:
	move.l	(a1)+,d3
	eor.l	#$08000800,d3
	swap	d3
	move.l	d3,(a6)			;h_write

	move.l	(a1)+,d3
	eor.l	#$08000800,d3
	swap	d3
	move.l	d3,(a2)+
	rts
blkwrts_ud:
	btst.b	#2,(a0)
	bne.b	blkwrts_ul

	move.l	(a1)+,d0
	move.l	(a1)+,d3
	eor.l	#$10001000,d3
	move.l	d3,(a6)			;h_write

	eor.l	#$10001000,d0
	move.l	d0,(a2)+
	rts
blkwrts_ul:
	move.l	(a1)+,d0
	move.l	(a1)+,d3
	eor.l	#$18001800,d3
	swap	d3
	move.l	d3,(a6)			;h_write

	eor.l	#$18001800,d0
	swap	d0
	move.l	d0,(a2)+
	rts

blockwrtsd:
	btst.b	#3,(a0)
	bne.b	blkwrtsd_ud
	btst.b	#2,(a0)
	bne.b	blkwrtsd_lr
blkwrtsd_nl:
	move.l	(a1)+,(a6)		;h_write
	rts
blkwrtsd_lr:
	move.l	(a1)+,d3
	eor.l	#$08000800,d3
	swap	d3
	move.l	d3,(a6)			;h_write
	rts
blkwrtsd_ud:
	btst.b	#2,(a0)
	bne.b	blkwrtsd_ul
	move.l	(a1)+,d3
	eor.l	#$10001000,d3
	move.l	d3,(a6)			;h_write
	rts
blkwrtsd_ul:
	move.l	(a1)+,d3
	eor.l	#$18001800,d3
	swap	d3
	move.l	d3,(a6)			;h_write
	rts

;------------------------------------------------------------------------------
blockwrt:
	or.w	d2,d0
	swap	d0
	btst.b	#3,(a0)
	bne.b	blkwrt_ud
	btst.b	#2,(a0)
	bne.b	blkwrt_lr
blkwrt_nl:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,(a6)		;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,(a6)		;h_write
	rts
blkwrt_lr:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d3
	eor.l	#$08000800,d3
	swap	d3
	move.l	d3,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d3
	eor.l	#$08000800,d3
	swap	d3
	move.l	d3,(a6)			;h_write
	rts
blkwrt_ud:
	btst.b	#2,(a0)
	bne.b	blkwrt_ul
	move.l	d5,-(sp)
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d5
	move.l	(a1)+,d3
	eor.l	#$10001000,d3
	move.l	d3,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	eor.l	#$10001000,d5
	move.l	d5,(a6)			;h_write
	move.l	(sp)+,d5
	rts
blkwrt_ul:
	move.l	d5,-(sp)
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d5
	move.l	(a1)+,d3
	eor.l	#$18001800,d3
	swap	d3
	move.l	d3,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	eor.l	#$18001800,d5
	swap	d5
	move.l	d5,(a6)			;h_write
	move.l	(sp)+,d5
	rts

;------------------------------------------------------------------------------
blockwrtd:
	or.w	d2,d0
	swap	d0
	btst.b	#3,(a0)
	bne.b	blkwrtd_ud
	btst.b	#2,(a0)
	bne.b	blkwrtd_lr
blkwrtd_nl:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,(a6)		;h_write
	rts
blkwrtd_lr:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d3
	eor.l	#$08000800,d3
	swap	d3
	move.l	d3,(a6)			;h_write
	rts
blkwrtd_ud:
	btst.b	#2,(a0)
	bne.b	blkwrtd_ul
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d3
	eor.l	#$10001000,d3
	move.l	d3,(a6)			;h_write
	rts
blkwrtd_ul:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d3
	eor.l	#$18001800,d3
	swap	d3
	move.l	d3,(a6)			;h_write
	rts

;------------------------------------------------------------------------------

mapadrset:
	add.w	(a3),d5			; h scroll position
mapadrset1:
	add.w	4(a3),d4		; v scroll position
mapadrset2:
	lea	blockwk,a1		; block map work
	move.w	d4,d3
	add.w	d3,d3
	andi.w	#$0f00,d3
	lsr.w	#3,d5			; hposi
	move.w	d5,d0
	lsr.w	#4,d0
	andi.w	#$007f,d0
	add.w	d3,d0

	moveq	#-1,d3			;lea	mapwk,a0	;$ff0000
	clr.w	d3
	move.b	0(a4,d0.w),d3
	lsl.w	#7,d3
	;
	andi.w	#$0070,d4
	andi.w	#$000e,d5
	add.w	d4,d3
	add.w	d5,d3
	movea.l	d3,a0
	;
	move.w	(a0),d3
	andi.w	#$3ff,d3
	lsl.w	#3,d3
	adda.w	d3,a1
?end:
	rts
;------------------------------------------------------------------------------
vramadrset:
	add.w	(a3),d5			; h scroll position
vramadrset1:
	tst.w	dualmode		; dual mode check
	bne.b	vramadrset1d

	add.w	4(a3),d4		; v scroll position
	andi.w	#%0000000011110000,d4	; $0010~$00f0
	andi.w	#%0000000111110000,d5	; $0010~$01f0
	lsl.w	#4,d4		; $0200~$0e00
	lsr.w	#2,d5		; $0008~$0078
	add.w	d5,d4		; $0208~$0e78
	moveq	#3,d0
	swap	d0
	move.w	d4,d0		; $0208~$0e78
	rts
vramadrset1d:
	add.w	4(a3),d4		; v scroll position
vramadrset1d2:
	andi.w	#%0000000111110000,d4	; $0010~$00f0
	andi.w	#%0000000111110000,d5	; $0010~$01f0
	lsl.w	#3,d4		; $0200~$0e00
	lsr.w	#2,d5		; $0008~$0078
	add.w	d5,d4		; $0208~$0e78
	moveq	#3,d0
	swap	d0
	move.w	d4,d0		; $0208~$0e78
	rts

vramadrset2:
	tst.w	dualmode		; dual mode check
	bne.b	vramadrset2d

	add.w	4(a3),d4		; v scroll position
	add.w	(a3),d5			; h scroll position
	andi.w	#%0000000011110000,d4	; $0010~$00f0
	andi.w	#%0000000111110000,d5	; $0010~$01f0
	lsl.w	#4,d4		; $0200~$0e00
	lsr.w	#2,d5		; $0008~$0078
	add.w	d5,d4		; $0208~$0e78
	moveq	#2,d0
	swap	d0
	move.w	d4,d0		; $0208~$0e78
	rts

vramadrset2d:
	add.w	4(a3),d4		; v scroll position
	add.w	(a3),d5			; h scroll position
	andi.w	#%0000000111110000,d4	; $0010~$00f0
	andi.w	#%0000000111110000,d5	; $0010~$01f0
	lsl.w	#3,d4		; $0200~$0e00
	lsr.w	#2,d5		; $0008~$0078
	add.w	d5,d4		; $0208~$0e78
	moveq	#2,d0
	swap	d0
	move.w	d4,d0		; $0208~$0e78
	rts
;------------------------------------------------------------------------------
mapwrt:
	lea	vdp_cmd,a5
	lea	vdp_data,a6

	ifnz	0
	tst.w	dualmode		; dual mode check
	beq.b	?jump

	lea	sc2a_h_posit,a3
	lea	mapwka,a4
	move.w	#$6000,d2		; scroll d vram address set
	bsr.b	mapwrt3
?jump:
	lea	scra_h_posit,a3
	lea	mapwka,a4
	move.w	#$4000,d2		; scroll a vram address set
	bsr.b	mapwrt2
	endif

	lea	scrb_h_posit,a3
	lea	mapwkb,a4
	move.w	#$6000,d2		; scroll b vram address set
	moveq	#0,d4
	cmpi.b	#$0c,stageno
	beq.w	mapwrt21
	tst.w	dualmode		; dual mode check
	beq.w	mapwrt2
	cmpi.b	#$0b,stageno
	beq.w	mapwrt2d
mapwrt2:
	moveq	#-$10,d4
mapwrt21:
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	moveq	#0,d5
	move.w	d4,d1
	bsr.w	vramadrset
	move.w	d1,d4
	moveq	#0,d5
	moveq	#32-1,d6		*22-1
	di
	bsr.w	hblockwrt2
	ei
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts

mapwrt3:
	moveq	#-$10,d4
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	moveq	#0,d5
	move.w	d4,d1
	bsr.w	vramadrset2
	move.w	d1,d4
	moveq	#0,d5
	moveq	#32-1,d6		*22-1
	di
	bsr.w	hblockwrt2
	ei
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts

mapwrt2d:
*	moveq	#-$10,d4
	moveq	#0,d4
	moveq	#32-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	moveq	#0,d5
	move.w	d4,d1
*	bsr.w	vramadrset
	bsr.w	vramadrset1d2
	move.w	d1,d4
	moveq	#0,d5
	moveq	#32-1,d6		*22-1
	di
	bsr.w	hblockwrts3
	ei
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts


	ifnz	0
mapwrt_z1:
	moveq	#0,d4
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	lea	zone1wrttbl,a0
	move.w	scrb_v_posit,d0
	add.w	d4,d0
	andi.w	#$0f0,d0
	bsr.w	mapwrt_sub
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
zone1wrttbl:
	dc.b	0,0,0,0,6,6,6,4,4,4,0,0,0,0,0,0
;;;	even
mapwrt_z3:
	moveq	#-$10,d4
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	lea	zone0dwrttbl+1,a0
	move.w	scrb_v_posit,d0
	add.w	d4,d0
	andi.w	#$3f0,d0
	bsr.w	mapwrt_sub
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
mapwrt_z6:
	moveq	#-$10,d4
	moveq	#16-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	lea	zone6wrttbl+1,a0
	move.w	scrb_v_posit,d0
	add.w	d4,d0
	andi.w	#$1f0,d0
	bsr.w	mapwrt_sub
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
mapwrt_tbl:
	dc.w	scrb_h_posit&$ffff
	dc.w	scrb_h_posit&$ffff
	dc.w	scrc_h_posit&$ffff
	dc.w	scrz_h_posit&$ffff
mapwrt_sub:
	lsr.w	#4,d0
	move.b	(a0,d0.w),d0
	movea.w	mapwrt_tbl(pc,d0.w),a3
	beq.b	?jump3
	moveq	#-$10,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset
	movem.l	(sp)+,d4-d5		;reg. pop
	di
	bsr.w	hblockwrt
	ei
	rts
*	bra.b	?jump4
?jump3:
	moveq	#0,d5
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	vramadrset1
	movem.l	(sp)+,d4-d5		;reg. pop
	moveq	#32-1,d6
	bsr.w	hblockwrt1
?jump4:
	rts
	endif
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
; map init
mapinit:
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	add.w	d0,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	lea	mapinittbl,a2
	lea	0(a2,d0.w),a2
	move.l	a2,-(sp)	;reg. push
					;stage fix cg set
*	svram	$000*$20
*	move.l	(a2)+,a0
*	bsr.w	bitdev
	addq.w	#4,a2
					;stage block data set
	move.l	(a2)+,d0
	andi.l	#$00ffffff,d0
	movea.l	d0,a0
	lea	blockwk,a1
	jsr	unlze	;@@@	bsr.w	unlze

	cmpi.b	#$07,stageno		;hill top check
	bne.b	?test3

	lea	blockwk+304*8,a1
	lea	zonec00blk,a0
	jsr	unlze	;@@@	bsr.w	unlze
?test3:
	tst.w	dualmode		; dual mode check
	beq.b	?test2
	lea	blockwk,a1
	move.w	#$300*8/2-1,d2
?loop0:
	move.w	(a1),d0
	move.w	d0,d1
	andi.w	#$f800,d0
	andi.w	#$07ff,d1
	lsr.w	#1,d1
	or.w	d1,d0
	move.w	d0,(a1)+
	dbra	d2,?loop0
?test2:
					;stage map data set
	move.l	(a2)+,d0
	andi.l	#$00ffffff,d0
	movea.l	d0,a0
	lea	mapwk,a1
	jsr	unlze	;@@@	bsr.w	unlze
					;stage map work set
	bsr.w	mapset

	movea.l	(sp)+,a2	;reg. pop
					;stage sprite cg set
*	moveq	#0,d0
*	move.b	(a2),d0
*	beq.b	?jump2
*	bsr.w	alldevset
*?jump2:
	addq.w	#4,a2
					;stage sprite cg set
	moveq	#0,d0
	move.b	(a2),d0
	beq.b	?jumpe2
	jsr	divdevset	;@@@	bsr.w	divdevset
?jumpe2:
	addq.w	#4,a2

	moveq	#0,d0
	move.b	(a2),d0
	jsr	colorset2	;@@@	bsr.w	colorset2		; color set
	rts

;------------------------------------------------------------------------------
*	move.l	a0,blockadr		; block map address set
*	lea	blockwk,a1
*	move.w	#$0000,d0
*	bsr.w	mapdevr

*	moveq	#0,d1
*	moveq	#0,d2
*	move.w	(a0)+,d0
*	lea	0(a0,d0.w),a1
*	lea	mapwk,a2
*	lea	mapwk+$8000,a3
*?loop:
*	bsr.w	Decompact
*	tst.w	d0
*	bmi.b	?loop
*	bsr.w	testcnv
*	bra.b	?test20
*?test10:
*	lea	mapwk,a1
*	move.w	#$8000/2-1,d0
*?loop2:
*	move.w	(a0)+,(a1)+
*	dbra	d0,?loop2
*?test20:
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
mapset:
	ifnz	1
	moveq	#0,d0
	move.w	stageno,d0
	ror.b	#1,d0
	lsr.w	#6,d0
	lea	zonemaptbl,a0
	move.w	(a0,d0.w),d0
	lea	(a0,d0.l),a0
	lea	mapwka,a1
	jmp	unlze	;@@@	bra.w	unlze
	endif

	lea	mapwka,a3
	move.w	#$1000/4-1,d1
	moveq	#0,d0
?loop:
	move.l	d0,(a3)+
	dbra	d1,?loop

	lea	mapwka,a3
	moveq	#0,d1
	bsr.w	mapset2
	lea	mapwkb,a3
	moveq	#2,d1
mapset2:
*	tst.b	stageno
*	beq.b	mapset3

	moveq	#0,d0
	move.w	stageno,d0
	ror.b	#1,d0
	lsr.w	#5,d0
	add.w	d1,d0
	lea	zonemaptbl,a1
	move.w	(a1,d0.w),d0
	lea	(a1,d0.l),a1
	moveq	#0,d1
	move.w	d1,d2
	move.b	(a1)+,d1		; hsize
	move.b	(a1)+,d2		; vsize
	move.l	d1,d5
	addq.l	#1,d5
	moveq	#0,d3
	move.w	#128,d3
	divu	d5,d3
	subq.w	#1,d3
?loop:
	move.l	a3,a0
	move.w	d3,d4
?loop1:
	move.l	a1,-(sp)
	move.w	d1,d0
?loop2:
	move.b	(a1)+,(a0)+
	dbra	d0,?loop2
	movea.l	(sp)+,a1
	dbra	d4,?loop1
	lea	(a1,d5.w),a1
	lea	256(a3),a3
	dbra	d2,?loop
	rts
 
	ifnz	0
mapset3:
	move.w	stageno,d0
	lsl.b	#6,d0
	lsr.w	#5,d0
	move.w	d0,d2
	add.w	d0,d0
	add.w	d2,d0
	add.w	d1,d0
	lea	zonemaptbl,a1
	move.w	(a1,d0.w),d0
	lea	(a1,d0.w),a1
	moveq	#0,d1
	move.w	d1,d2
	move.b	(a1)+,d1		; hsize
	move.b	(a1)+,d2		; vsize
?loop:
	move.w	d1,d0
	move.l	a3,a0
?loop2:
	move.b	(a1)+,d3
	subq.b	#1,d3
	bcc.b	?jump2
	moveq	#0,d3
	move.b	d3,(a0)+
	move.b	d3,(a0)+
	move.b	d3,254(a0)
	move.b	d3,255(a0)
	bra.b	?jump3
?jump2:
	lsl.b	#2,d3
	addq.b	#1,d3
	move.b	d3,(a0)+
	addq.b	#1,d3
	move.b	d3,(a0)+
	addq.b	#1,d3
	move.b	d3,254(a0)
	addq.b	#1,d3
	move.b	d3,255(a0)
?jump3:
	dbra	d0,?loop2
	lea	512(a3),a3
	dbra	d2,?loop
	rts
	endif
;------------------------------------------------------------------------------
testcnv:
	lea	$fe0000,a1
	lea	$fe0080,a2
	lea	mapwk,a3
	move.w	#$40-1,d1
?loop2:
	bsr.w	?sub
	bsr.w	?sub
	dbra	d1,?loop2

	lea	$fe0000,a1
	lea	$ff0000,a2
	move.w	#$80/2-1,d1
?loops:
	move.w	#$000,(a2)+
	dbra	d1,?loops
	move.w	#$7f80/2-1,d1
?loops2:
	move.w	(a1)+,(a2)+
	dbra	d1,?loops2
	rts

	lea	$fe0000,a1
	lea	mapwk,a3
	moveq	#$80/4-1,d0
?loop7:
	move.l	(a1)+,(a3)+
	dbra	d0,?loop7
	moveq	#0,d7
	lea	$fe0000,a1
	move.w	#$100-1,d5
?loop6:
	lea	mapwk,a3
	move.w	d7,d6
?loop3:
	movem.l	a1-a3,-(sp)
	move.w	#$80/2-1,d0
?loop4:
	cmp.w	(a1)+,(a3)+
	bne.b	?jump3
	dbra	d0,?loop4
	movem.l	(sp)+,a1-a3
	adda.w	#$80,a1	;@@@	addi.w	#$80,a1
	dbra	d5,?loop6
	bra.b	?jump4
?jump3:
	movem.l	(sp)+,a1-a3
	adda.w	#$80,a3	;@@@	addi.w	#$80,a3
	dbra	d6,?loop3
?jump:
	moveq	#$80/4-1,d0
?loop5:
	move.l	(a1)+,(a3)+
	dbra	d0,?loop5
	addq.l	#1,d7
	dbra	d5,?loop6
?jump4:
	bra.b	?jump4
?sub:
	moveq	#8-1,d0
?loop:
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	dbra	d0,?loop
	adda.w	#$80,a1	;@@@	addi.w	#$80,a1
	adda.w	#$80,a2	;@@@	addi.w	#$80,a2
	rts

;;;	align
;------------------------------------------------------------------------------
	end













































	ifnz	0
hblockwrt:
	bra.w	hblockwrts
	moveq	#22-1,d6
hblockwrt2:
	tst.w	dualmode		; dual mode check
	bne.b	hblockwrt2d
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	move.l	d1,d0
	bsr.w	blockwrt
	move.b	d1,d4
	addq.b	#$04,d1
	andi.b	#$7f,d1
*	andi.b	#$80,d4
*	or.b	d4,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d5
	dbra	d6,?loop
	rts
hblockwrt2d:
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	move.l	d1,d0
	bsr.w	blockwrtd
	move.b	d1,d4
	addq.b	#$04,d1
	andi.b	#$7f,d1
*	andi.b	#$80,d4
*	or.b	d4,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d5
	dbra	d6,?loop
	rts

hblockwrt1:
	bra.w	hblockwrts1
	tst.w	dualmode		; dual mode check
	bne.b	hblockwrt1d
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset1
	move.l	d1,d0
	bsr.w	blockwrt
	move.b	d1,d4
	addq.b	#$04,d1
	andi.b	#$7f,d1
*	andi.b	#$80,d4
*	or.b	d4,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d5
	dbra	d6,?loop
	rts
hblockwrt1d:
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset1
	move.l	d1,d0
	bsr.w	blockwrtd
	move.b	d1,d4
	addq.b	#$04,d1
	andi.b	#$7f,d1
*	andi.b	#$80,d4
*	or.b	d4,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d5
	dbra	d6,?loop
	rts




vblockwrt:
	moveq	#16-1,d6
vblockwrt2:
	tst.w	dualmode		; dual mode check
	bne.b	vblockwrtd

	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	move.l	d1,d0
	bsr.w	blockwrt
	addi.w	#$100,d1
	andi.w	#%0000111111111111,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts

vblockwrtd:
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	move.l	d1,d0
	bsr.w	blockwrtd
	addi.w	#$80,d1			;	addi.w	#$100,d1
	andi.w	#%0000111111111111,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
	endif


	ifnz	0
	move.w	d0,d3
	move.l	hscrollwork,d0
	move.b	systemtimer+3,d1
	andi.w	#00,d1
	bne.b	?jump
	jsr	random
	swap	d0
	move.l	d0,hscrollwork
?jump:
	swap	d2
	move.w	#21-1,d1
?loop3:
	add.l	d0,d0
	spl	d2
	ext.w	d2
	add.w	d2,d2
	add.w	d3,d2
	move.l	d2,(a1)+
	dbra	d1,?loop3
	move.l	d2,d0
	swap	d2
	endif



zone1set:
	tst.w	dualmode		; dual mode check
	bne.w	zone1set1

	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.l	d4,d1
	asl.l	#1,d4
	add.l	d1,d4
	moveq	#0,d6
	bsr.w	scrollz_h		*éRÇP
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	moveq	#0,d6
	bsr.w	scrollc_h		*éRÇQ

	lea	hscrollbuff,a1
	move.w	scra_v_posit,d0
	andi.w	#$07ff,d0
	lsr.w	#5,d0
	neg.w	d0
	addi.w	#$20,d0
	bpl.b	?jump2
	moveq	#0,d0
?jump2:
	move.w	d0,d4
	move.w	d0,vscroll+2

	move.w	scra_h_posit,d0
	cmpi.b	#advamd,gmmode
	bne.b	?jump3
	moveq	#0,d0
?jump3:
	neg.w	d0
	swap	d0

	lea	hscrollwork,a2
	addi.l	#$10000,(a2)+
	addi.l	#$0c000,(a2)+
	addi.l	#$08000,(a2)+

	move.w	hscrollwork+0,d0
	add.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#2*16-1,d1
	sub.w	d4,d1
	bcs.b	?jump4
?loop00:
	move.l	d0,(a1)+
	dbra	d1,?loop00
?jump4:
	move.w	hscrollwork+4,d0
	add.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#1*16-1,d1
?loop01:
	move.l	d0,(a1)+
	dbra	d1,?loop01
	move.w	hscrollwork+8,d0
	add.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#1*16-1,d1
?loop02:
	move.l	d0,(a1)+
	dbra	d1,?loop02
	move.w	#3*16-1,d1
	move.w	scrz_h_posit,d0
	neg.w	d0
?loop1:
	move.l	d0,(a1)+
	dbra	d1,?loop1
	move.w	#2*16+8-1,d1
	move.w	scrc_h_posit,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2
	move.w	scrc_h_posit,d0
	move.w	scra_h_posit,d2
	sub.w	d0,d2			*$0000~$2000
	ext.l	d2
	asl.l	#8,d2
	divs	#104,d2
	ext.l	d2
	asl.l	#8,d2
	moveq	#0,d3
	move.w	d0,d3
	move.w	#72-1,d1		*#104-1,d1
	add.w	d4,d1
?loop3:
	move.w	d3,d0
	neg.w	d0
	move.l	d0,(a1)+
	swap	d3
	add.l	d2,d3
	swap	d3
	dbra	d1,?loop3
	rts
;------------------------------------------------------------------------------
; dual mode only
zone1set1:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.l	d4,d1
	asl.l	#1,d4
	add.l	d1,d4
	moveq	#0,d6
	bsr.w	scrollz_h		*éRÇP
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	moveq	#0,d6
	bsr.w	scrollc_h		*éRÇQ

	lea	hscrollbuff,a1
	move.w	scra_v_posit,d0
	andi.w	#$07ff,d0
	lsr.w	#5,d0
	neg.w	d0
	addi.w	#$20,d0
	bpl.b	?jump2
	moveq	#0,d0
?jump2:
	andi.w	#$fffe,d0
	move.w	d0,d4
	lsr.w	#1,d4
	move.w	d0,vscroll+2
	andi.l	#$fffefffe,vscroll

	move.w	scra_h_posit,d0
	cmpi.b	#advamd,gmmode
	bne.b	?jump3
	moveq	#0,d0
?jump3:
	neg.w	d0
	swap	d0

	lea	hscrollwork,a2
	addi.l	#$10000,(a2)+
	addi.l	#$0c000,(a2)+
	addi.l	#$08000,(a2)+

	move.w	hscrollwork+0,d0
	add.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#2*08-1,d1
	sub.w	d4,d1
	bcs.b	?jump4
?loop00:
	move.l	d0,(a1)+
	dbra	d1,?loop00
?jump4:
	move.w	hscrollwork+4,d0
	add.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#1*08-1,d1
?loop01:
	move.l	d0,(a1)+
	dbra	d1,?loop01
	move.w	hscrollwork+8,d0
	add.w	scrz_h_posit,d0
	neg.w	d0
	move.w	#1*08-1,d1
?loop02:
	move.l	d0,(a1)+
	dbra	d1,?loop02
	move.w	#3*08-1,d1
	move.w	scrz_h_posit,d0
	neg.w	d0
?loop1:
	move.l	d0,(a1)+
	dbra	d1,?loop1
	move.w	#2*08+8-1,d1
	move.w	scrc_h_posit,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2
	move.w	scrc_h_posit,d0
	move.w	scra_h_posit,d2
	sub.w	d0,d2			*$0000~$2000
	ext.l	d2
	asl.l	#8,d2
	divs	#104,d2
	ext.l	d2
	asl.l	#8,d2
	add.l	d2,d2		;\\\
	moveq	#0,d3
	move.w	d0,d3
	move.w	#72/2-1,d1		*#104-1,d1
	add.w	d4,d1
?loop3:
	move.w	d3,d0
	neg.w	d0
	move.l	d0,(a1)+
	swap	d3
	add.l	d2,d3
	swap	d3
	dbra	d1,?loop3

zone1set2:
	move.w	sc2a_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.l	d4,d1
	asl.l	#1,d4
	add.l	d1,d4
*	moveq	#0,d6
*	bsr.w	sc2ollz_h		*éRÇP
	add.l	d4,sc2z_h_posit
	move.w	sc2a_hz,d4
	ext.l	d4
	asl.l	#7,d4
*	moveq	#0,d6
*	bsr.w	sc2ollc_h		*éRÇQ
	add.l	d4,sc2c_h_posit

	lea	hscrollbuff+28*8/2*4,a1
	move.w	sc2a_v_posit,d0
	andi.w	#$07ff,d0
	lsr.w	#5,d0
	neg.w	d0
	addi.w	#$20,d0
	bpl.b	?jump2
	moveq	#0,d0
?jump2:
	andi.w	#$fffe,d0
	move.w	d0,d4
	lsr.w	#1,d4
	move.w	d0,vscroll3+2
	subi.w	#$e0,vscroll3+2
	move.w	sc2a_v_posit,vscroll3
	subi.w	#$e0,vscroll3
	andi.l	#$fffefffe,vscroll3

	move.w	sc2a_h_posit,d0
	cmpi.b	#advamd,gmmode
	bne.b	?jump3
	moveq	#0,d0
?jump3:
	neg.w	d0
	swap	d0

*	lea	hscrollwork,a2
*	addi.l	#$10000,(a2)+
*	addi.l	#$0c000,(a2)+
*	addi.l	#$08000,(a2)+

	move.w	hscrollwork+0,d0
	add.w	sc2z_h_posit,d0
	neg.w	d0
	move.w	#2*08-1,d1
	sub.w	d4,d1
	bcs.b	?jump4
?loop00:
	move.l	d0,(a1)+
	dbra	d1,?loop00
?jump4:
	move.w	hscrollwork+4,d0
	add.w	sc2z_h_posit,d0
	neg.w	d0
	move.w	#1*08-1,d1
?loop01:
	move.l	d0,(a1)+
	dbra	d1,?loop01
	move.w	hscrollwork+8,d0
	add.w	sc2z_h_posit,d0
	neg.w	d0
	move.w	#1*08-1,d1
?loop02:
	move.l	d0,(a1)+
	dbra	d1,?loop02
	move.w	#3*08-1,d1
	move.w	sc2z_h_posit,d0
	neg.w	d0
?loop1:
	move.l	d0,(a1)+
	dbra	d1,?loop1
	move.w	#2*08+8-1,d1
	move.w	sc2c_h_posit,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2
	move.w	sc2c_h_posit,d0
	move.w	sc2a_h_posit,d2
	sub.w	d0,d2			*$0000~$2000
	ext.l	d2
	asl.l	#8,d2
	divs	#104,d2
	ext.l	d2
	asl.l	#8,d2
	add.l	d2,d2		;\\\
	moveq	#0,d3
	move.w	d0,d3
	move.w	#72/2-1,d1		*#104-1,d1
	add.w	d4,d1
?loop3:
	move.w	d3,d0
	neg.w	d0
	move.l	d0,(a1)+
	swap	d3
	add.l	d2,d3
	swap	d3
	dbra	d1,?loop3
	rts

	ifnz	0

	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#7,d5
	bsr.w	scrollb_hv
	move.w	scrb_v_posit,vscroll+2

	lea	zone2settbl,a3
	lea	awasintbl,a2
	move.b	waterdirec,d2
	move.b	d2,d3
	addi.w	#$80,waterdirec
	add.w	scrb_v_posit,d2
	andi.w	#$ff,d2
	add.w	scra_v_posit,d3
	andi.w	#$ff,d3

	lea	hscrollbuff,a1
	move.w	#28*8-1,d1
	move.w	scra_h_posit,d0
	neg.w	d0
	move.w	d0,d6
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
	move.w	waterposi,d4
	move.w	scra_v_posit,d5
?loop:
	cmp.w	d4,d5
	bge.b	?loop2
	move.l	d0,(a1)+
	addq.w	#1,d5
	addq.b	#1,d2
	addq.b	#1,d3
	dbra	d1,?loop
	rts
?loop2:
	move.b	(a3,d3.w),d4
	ext.w	d4
	add.w	d6,d4
	move.w	d4,(a1)+
	move.b	(a2,d2.w),d4
	ext.w	d4
	add.w	d0,d4
	move.w	d4,(a1)+
	addq.b	#1,d2
	addq.b	#1,d3
	dbra	d1,?loop2
	rts

zone2settbl:
	dc.b	$01,$01,$02,$02,$03,$03,$03,$03,$02,$02,$01,$01,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$ff,$ff,$fe,$fe,$fd,$fd,$fd,$fd,$fe,$fe,$ff,$ff,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$01,$01,$02,$02,$03,$03,$03,$03,$02,$02,$01,$01,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	endif
