	list	off
	include	equ.lib
	include	macro.lib
	list	on

;-------------------------------------------------------
;	scroll
;-------------------------------------------------------

	.extern	bitdev,bitdevr,colorset,colorset2,soundset,boxwrt,bgmset
	.extern	alldevset,divdevset,divdevset2,playload
	.extern	mapinittbl,zonemaptbl,scrchk,unlze,mapdevr
*	.public scr_set,scroll,scrollwrt,mapwrt,vramadrset,mapinit,mapset
*	.public	playset,mapwrt2,scrollwrtadva
	globals	on

*********************************************************************** 
**		  set scroll limit etc.    for stage start.	     ** 
*********************************************************************** 
scr_set:
	moveq 	#00,d0 
	move.b	d0,scrh_flag
	move.b	d0,scrv_flag
	move.b	d0,scr_die
	move.b	d0,scr_timer
	move.b	d0,zone_flag
	move.w	stageno,d0
;0000_0111
;0000_0001
	lsl.b	#6,d0
	lsr.w	#4,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	lea	scr_dir_tbl(pc,d0.w),a0
	move.w	(a0)+,d0
	move.w	d0,scrar_no 
	move.l	(a0)+,d0
	move.l	d0,scralim_left
	move.l	d0,scralim_n_left
*	cmp.w	scralim_left,d0
*	bne.b	scr_set1_1
*	move.b	#$01,scrh_flag
*scr_set1_1:
	move.l	(a0)+,d0
	move.l	d0,scralim_up
	move.l	d0,scralim_n_up
*	cmp.w	scralim_up,d0
*	bne.b	scr_set1_2
*	move.b	#$01,scrv_flag
*scr_set1_2:
	move.w	scralim_left,d0
	addi.w	#$180+$c0,d0
	move.w	d0,scra_h_keep
	move.w	#$1010,scra_h_count

	move.w	(a0)+,d0
	move.w	d0,scra_vline
	bra.w	playposiset

;------------------------------------------------------ 
;  zone init set				   0
;    zone scroll data. 	       direction 3 + 1	4 = no check
;--------------------------------------------------2--- 
scr_dir_tbl:
	;	direct;lim,l;lim,r;lim,u;lim,d;vline;

;zone 1
	dc.w	$0004,$0000,$24bf,$0000,$0300,$0060	; zone 4 stage 1
	dc.w	$0004,$0000,$1ebf,$0000,$0300,$0060	; zone 4 stage 2
	dc.w	$0004,$0000,$2960,$0000,$0300,$0060	; zone 4 stage 3
	dc.w	$0004,$0000,$2abf,$0000,$0300,$0060	; zone 4 stage 4
*	dc.w	$0004,$0000,$1cbf,$0080,$0200,$0060	; zone 1 stage 1
*	dc.w	$0004,$0000,$1cbf,$0080,$0200,$0060	; zone 1 stage 2
*	dc.w	$0004,$0000,$1fbf,$0080,$0200,$0060	; zone 1 stage 3
*	dc.w	$0004,$0000,$1fbf,$0080,$0200,$0060	; zone 1 stage 4
;zone 2
	dc.w	$0004,$0000,$19bf,$0000,$0530,$0060	; zone 2 stage 1
	dc.w	$0004,$0000,$10af,$0000,$0720,$0060	; zone 2 stage 2
	dc.w	$0004,$0000,$202f,$ff00,$0800,$0060	; zone 2 stage 3
	dc.w	$0004,$0000,$20bf,$0000,$0720,$0060	; zone 2 stage 4
;zone 3
	dc.w	$0004,$0000,$17bf,$0000,$01d0,$0060	; zone 3 stage 1
	dc.w	$0004,$0000,$17bf,$0000,$0520,$0060	; zone 3 stage 2
	dc.w	$0004,$0000,$1800,$0000,$0720,$0060	; zone 3 stage 3
	dc.w	$0004,$0000,$16bf,$0000,$0720,$0060	; zone 3 stage 4
;zone 4
	dc.w	$0004,$0000,$1fbf,$0000,$0640,$0060	; zone 4 stage 1
	dc.w	$0004,$0000,$1fbf,$0000,$0640,$0060	; zone 4 stage 2
	dc.w	$0004,$0000,$2000,$0000,$06c0,$0060	; zone 4 stage 3
	dc.w	$0004,$0000,$3ec0,$0000,$0720,$0060	; zone 4 stage 4
;zone 5
	dc.w	$0004,$0000,$22c0,$0000,$0420,$0060	; zone 5 stage 1
	dc.w	$0004,$0000,$28c0,$0000,$0520,$0060	; zone 5 stage 2
	dc.w	$0004,$0000,$2c00,$0000,$0620,$0060	; zone 5 stage 3
	dc.w	$0004,$0000,$2ec0,$0000,$0620,$0060	; zone 5 stage 3
;zone 6
	dc.w	$0004,$0000,$21c0,$0000,$0720,$0060	; zone 6 stage 1
	dc.w	$0004,$0000,$1e40,$ff00,$0800,$0060	; zone 6 stage 2
	dc.w	$0004,$2080,$2460,$0510,$0510,$0060	; zone 6 stage 3
	dc.w	$0004,$0000,$3ec0,$0000,$0720,$0060	; zone 6 stage 4
;ending
	dc.w	$0004,$0000,$0500,$0110,$0110,$0060	; ending
	dc.w	$0004,$0000,$0dc0,$0110,$0110,$0060	; ending
	dc.w	$0004,$0000,$2fff,$0000,$0320,$0060	; test zone
	dc.w	$0004,$0000,$2fff,$0000,$0320,$0060	; test zone

endplpositbl:
	dc.w	$0050,$03b0
	dc.w	$0ea0,$046c
	dc.w	$1750,$00bd
	dc.w	$0a00,$062c
	dc.w	$0bb0,$004c
	dc.w	$1570,$016c
	dc.w	$01b0,$072c
	dc.w	$1400,$02ac

playposiset:
	tst.b	plflag
	beq.b	?jump
	jsr	playload
	move.w	playerwk+xposi,d1
	move.w	playerwk+yposi,d0
	bra.b	?jump2
?jump:
	move.w	stageno,d0
	lsl.b	#6,d0
	lsr.w	#4,d0
	lea	playpositbl(pc,d0.w),a1
	tst.w	demoflag
	bpl.b	?jump1
	move.w	enddemono,d0
	subq.w	#1,d0
	lsl.w	#2,d0
	lea	endplpositbl(pc,d0.w),a1
?jump1:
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
	subi.w	#$60,d0
	bcc.b	?jump4
	moveq	#0,d0
?jump4:
	cmp.w	scralim_down,d0
	blt.b	?jump5
	move.w	scralim_down,d0
?jump5:
	move.w	d0,scra_v_posit

	bsr.w	scrbinit

	moveq	#0,d0
	move.b	stageno,d0
	lsl.b	#2,d0
	move.l	playmapnotbl(pc,d0.w),loopmapno

	bra.w	hscrollset

playpositbl:
	dc.w	$0050,$03b0,$0050,$00fc,$0050,$03b0,$0080,$00a8	;zone1
	dc.w	$0060,$006c,$0050,$00ec,$0050,$02ec,$0b80,$0000	;zone2
	dc.w	$0030,$0266,$0030,$0266,$0030,$0166,$0080,$00a8	;zone3
	dc.w	$0040,$02cc,$0040,$014c,$0040,$014c,$0080,$00a8	;zone4
	dc.w	$0030,$03bd,$0030,$01bd,$0030,$00ec,$0080,$00a8	;zone5
	dc.w	$0030,$048c,$0030,$074c,$2140,$05ac,$0080,$00a8	;zone6
	dc.w	$0620,$016b,$0ee0,$016c,$0080,$00a8,$0080,$00a8	;test stage

playmapnotbl:
	dc.b	$b5,$7f,$1f,$20
	dc.b	$7f,$7f,$7f,$7f
	dc.b	$7f,$7f,$7f,$7f
	dc.b	$aa,$b4,$7f,$7f
	dc.b	$7f,$7f,$7f,$7f
	dc.b	$7f,$7f,$7f,$7f
	dc.b	$7f,$7f,$7f,$7f

hscrollset:
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#3,d0
	lea	hscrolltbl(pc,d0.w),a1
	lea	hscrollwk,a2
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	rts
hscrolltbl:
	dc.w	07*16,16*16,16*16,16*16	;zone1
	dc.w	128*16,16*16,16*16,0*16	;zone2
	dc.w	128*16,16*16,16*16,0*16	;zone3
	dc.w	128*16,16*16,16*16,0*16	;zone4
	dc.w	128*16,16*16,16*16,0*16	;zone5
	dc.w	128*16,16*16,16*16,0*16	;zone6
	dc.w	07*16,16*16,16*16,16*16	;zone7
;------------------------------------------------------------------------------
scrbinit:
	tst.b	plflag
	bne.b	?jump
	move.w	d0,scrb_v_posit
	move.w	d0,scrc_v_posit
	move.w	d1,scrb_h_posit
	move.w	d1,scrc_h_posit
	move.w	d1,scrz_h_posit
?jump:
	moveq	#0,d2
	move.b	stageno,d2
	add.w	d2,d2
	move.w	scrbinittbl(pc,d2.w),d2
	jmp	scrbinittbl(pc,d2.w)
scrbinittbl:
	dc.w	zone1init-scrbinittbl
	dc.w	zone2init-scrbinittbl
	dc.w	zone3init-scrbinittbl
	dc.w	zone4init-scrbinittbl
	dc.w	zone5init-scrbinittbl
	dc.w	zone6init-scrbinittbl
	dc.w	zone7init-scrbinittbl
;------------------------------------------------------------------------------
zone1init:
	bra.w	zone1set
zone2init:
	asr.l	#1,d0
*	addi.w	#$c0,d0
	move.w	d0,scrb_v_posit
	rts
zone3init:
	rts
zone4init:
	asr.l	#1,d0
	addi.w	#$c0,d0
	move.w	d0,scrb_v_posit
	rts
zone5init:
	asl.l	#4,d0		*16
	move.l	d0,d2
	asl.l	#1,d0		*32
	add.l	d2,d0
	asr.l	#8,d0
	move.w	d0,scrb_v_posit
	move.w	d0,scrc_v_posit
	rts
zone6init:
	asl.l	#4,d0		*16
*	move.l	d0,d2
	asl.l	#1,d0		*32
*	add.l	d2,d0
	asr.l	#8,d0
	move.w	d0,scrb_v_posit
	rts
zone7init:
	move.w	#$001e,scrb_v_posit
	move.w	#$001e,scrc_v_posit
	rts
	move.w	#$00a8,scrb_h_posit
	move.w	#$001e,scrb_v_posit
*	move.w	#$00e0,scrc_h_posit
	move.w	#$ffc0,scrc_h_posit
	move.w	#$001e,scrc_v_posit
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

*	tst.b	scrh_flag
*	bne	scroll_hh
	bsr	scroll_h	      ; h control.(left & right)
scroll1:
*	tst.b	scrv_flag
*	bne	scroll_vv
	bsr	scroll_v	      ; v control.(up	& down )
scroll2:
	bsr.w	scrchk
scroll_end:
	move.w	scra_h_posit,hscroll
	move.w	scra_v_posit,vscroll
	move.w	scrb_h_posit,hscroll+2
	move.w	scrb_v_posit,vscroll+2
	move.w	scrz_h_posit,hscroll3
	move.w	scrz_v_posit,vscroll3

	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	move.w	scrsettbl(pc,d0.w),d0
	jmp	scrsettbl(pc,d0.w)
scrsettbl:
	dc.w	zone1set-scrsettbl
	dc.w	zone2set-scrsettbl
	dc.w	zone3set-scrsettbl
	dc.w	zone4set-scrsettbl
	dc.w	zone5set-scrsettbl
	dc.w	zone6set-scrsettbl
	dc.w	zone1set-scrsettbl
;------------------------------------------------------------------------------
zone1set:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#5,d4
	move.l	d4,d1
	asl.l	#1,d4
	add.l	d1,d4
*	move.w	scrb_vz,d5
*	ext.l	d5
*	asl.l	#8,d5
	moveq	#0,d5
	bsr.w	scrollb_hv
	bsr.w	scrollc_hv

	lea	hscrollbuff,a1
	move.w	scra_v_posit,d0
	andi.w	#$07ff,d0
	lsr.w	#5,d0
	neg.w	d0
*	addi.w	#$40,d0
*	addi.w	#$30,d0
	addi.w	#$4c/2,d0
	move.w	d0,scrc_v_posit
	move.w	d0,d4
	bsr.w	scrollb_v
	move.w	scrb_v_posit,vscroll+2
	move.w	#7*16-1,d1
	sub.w	d4,d1
	move.w	scra_h_posit,d0

	cmpi.b	#advamd,gmmode
	bne.b	?jump
*	tst.w	demoflag
*	beq.b	?jump
	moveq	#0,d0
?jump:
	neg.w	d0
	swap	d0
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	move.w	#2*16+8-1,d1
	move.w	scrc_h_posit,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2
	move.w	scrc_h_posit,d0
	addi.w	#$0000,d0
	move.w	scra_h_posit,d2
	addi.w	#$fe00,d2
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
zone2set:
	move.w	scra_hz,d4
	ext.l	d4
*	asl.l	#6,d4
	asl.l	#7,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#7,d5
*	asl.l	#4,d5		*16
*	move.l	d5,d1
*	asl.l	#1,d5		*32
*	add.l	d1,d5
	bsr.w	scrollb_hv
*	andi.w	#$03ff,scrb_v_posit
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
	move.w	waterposi,d0
	sub.w	scra_v_posit,d0
	rts

;------------------------------------------------------------------------------
zone3set:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.l	d4,d1
	asl.l	#1,d4
	add.l	d1,d4
*	move.w	scra_vz,d5
*	ext.l	d5
*	asl.l	#8,d5
*	asl.l	#6,d5
*	move.l	d5,d1
*	asl.l	#1,d5
*	add.l	d1,d5
	moveq	#0,d5
	bsr.w	scrollb_hv
	move.w	#$200,d0
	move.w	scra_v_posit,d1
	sub.w	#$1c8,d1
	bcs.b	?jump
	move.w	d1,d2
	add.w	d1,d1
	add.w	d2,d1
	asr.w	#2,d1
	add.w	d1,d0
?jump:
	move.w	d0,scrc_v_posit
	bsr.w	scrollb_v
	move.w	scrb_v_posit,vscroll+2
*	bsr.w	scrollc_hv
	lea	hscrollbuff,a1
*	move.w	scra_v_posit,d0
*	move.w	d0,scrb_v_posit
*	move.w	d0,scrc_v_posit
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
zone4set:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#7,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#7,d5		*16
	bsr.w	scrollb_hv2
	move.w	scrb_v_posit,vscroll+2
*	lea	hscrollbuff,a1
*	move.w	#28*8-1,d1
*	move.w	scra_h_posit,d0
*	neg.w	d0
*	swap	d0
*	move.w	scrb_h_posit,d0
*	neg.w	d0
*?loop:
*	move.l	d0,(a1)+
*	dbra	d1,?loop
	bsr.w	?sub
	lea	hscrollwork,a2
	move.w	scrb_v_posit,d0
	move.w	d0,d2
	subi.w	#$c0,d0
	andi.w	#$3f0,d0
	lsr.w	#3,d0
	lea	(a2,d0.w),a2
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
?sub:
	lea	hscrollwork,a1
	move.w	scra_h_posit,d2
	neg.w	d2
	move.w	d2,d0
	asr.w	#3,d0
	sub.w	d2,d0			*$0000~$2000
	ext.l	d0
	asl.l	#4,d0
	divs	#24+4,d0
	ext.l	d0
	asl.l	#4,d0
	asl.l	#8,d0
	moveq	#0,d3
	move.w	d2,d3
	move.w	#24-1+4,d1
?loop1:
	move.w	d3,(a1)+
	swap	d3
	add.l	d0,d3
	swap	d3
	dbra	d1,?loop1
	move.w	d2,d0
	asr.w	#3,d0
	move.w	#5-1,d1
?loop2:
	move.w	d0,(a1)+
	dbra	d1,?loop2
	move.w	d2,d0
	asr.w	#2,d0
	move.w	#5-1,d1
?loop3:
	move.w	d0,(a1)+
	dbra	d1,?loop3
	move.w	d2,d0
	asr.w	#1,d0
	move.w	#30-1,d1
?loop4:
	move.w	d0,(a1)+
	dbra	d1,?loop4
	rts

;------------------------------------------------------------------------------
zone5set:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#4,d5		*16
	move.l	d5,d1
	asl.l	#1,d5		*32
	add.l	d1,d5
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
zone6set:
	move.w	scra_hz,d4
	ext.l	d4
	asl.l	#6,d4
	move.w	scra_vz,d5
	ext.l	d5
	asl.l	#4,d5		*16
*	move.l	d5,d1
	asl.l	#1,d5		*32
*	add.l	d1,d5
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

	comment				@
	lea	hscrollbuff,a1
	lea	hscrollwk,a2

	move.w	scra_h_posit,d0
	neg.w	d0
	swap	d0
	moveq	#0,d3
	move.b	hintposi+1,d3
	addq.w	#1,d3

	move.w	scrb_v_posit,d2		*$20
	move.w	(a2)+,d1		*$b0
	sub.w	d2,d1
	ble.b	?jump2
	sub.w	d3,d1
	bls.b	?jump
	moveq	#0,d1
?jump:
	add.w	d3,d1
	move.w	d1,d4
	subq.w	#1,d1
	move.w	scrb_h_posit,d0
	neg.w	d0
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	move.w	d4,d1
?jump2:
	move.w	d1,d4
	cmp.w	d3,d4
	beq.b	?jump4
	move.w	(a2)+,d1		$0100
	add.w	d4,d1

	sub.w	d3,d1
	bcs.b	?jump3
	moveq	#0,d1
?jump3:
	add.w	d3,d1
	sub.w	d4,d1
	bls.b	?jump4
	subq.w	#1,d1
	move.w	scrc_h_posit,d0
	neg.w	d0
?loop2:
	move.l	d0,(a1)+
	dbra	d1,?loop2
?jump4:
	move.w	#$100,d1
	sub.w	d3,d1
	subq.w	#1,d1
	move.w	scrz_h_posit,d0
	neg.w	d0
?loop3:
	move.l	d0,(a1)+
	dbra	d1,?loop3
	rts
hscrolltbl:
	dc.w	07*16,16*16,16*16,16*16
					@

;------------------------------------------------------ 
*******************************************************************************
scroll_h:
	move.w	scra_h_posit,d4
	bsr.b	scrh_move
	move.w	scra_h_posit,d0
	andi.w	#$0010,d0
	move.b	scra_h_count,d1
	eor.b	d1,d0
	bne.b	?end
	eori.b	#$0010,scra_h_count
	move.w	scra_h_posit,d0
	sub.w	d4,d0
	bpl.b	?jump
	bset.b	#2,scrflaga	; scroll write flag set
	rts
?jump:
	bset.b	#3,scrflaga	; scroll write flag set
?end:
	rts
scrh_move:
	move.w	playerwk+xposi,d0
	sub.w	scra_h_posit,d0
*	subi.w	#$00a0,d0
	sub.w	#$90,d0			*$90
	bcs.b	left_check
	sub.w	#$10,d0			*$20
	bcc.b	right_check
scrl_h_end:
	clr.w	scra_hz
	rts
*	move.w	d0,d1
*	beq.w	scrl_h_end
*	bmi.b	left_check
right_check:
	cmpi.w	#$10,d0
	bcs.b	?jump
	move.w	#$10,d0
?jump:
	add.w	scra_h_posit,d0
	cmp.w	scralim_right,d0
	blt.b	check_ok
	move.w	scralim_right,d0
check_ok:
	move.w	d0,d1
	sub.w	scra_h_posit,d1
	asl.w	#8,d1
	move.w	d0,scra_h_posit
	move.w	d1,scra_hz
	rts
left_check:
	add.w	scra_h_posit,d0
	cmp.w	scralim_left,d0
	bgt.b	check_ok
	move.w	scralim_left,d0
	bra.b	check_ok
hs_move:
	tst.w	d0
	bpl.b	hs_plus
	move.w	#-2,d0
	bra.b	left_check
hs_plus:
	move.w	#02,d0
	bra.b	right_check
*******************************************************************************
scroll_v:
	moveq	#0,d1
	move.w	playerwk+yposi,d0
	sub.w	scra_v_posit,d0
	btst.b	#cd_ball,playerwk+cddat
	beq.b	?jump1
	subq.w	#5,d0
?jump1:
	btst.b	#cd_walk,playerwk+cddat
	beq.b	?jump2
	addi.w	#$20,d0
	sub.w	scra_vline,d0
	bcs.b	sv_move_main2
	subi.w	#$40,d0
	bcc.b	sv_move_main2
	tst.b	limmoveflag
	bne.b	sv_move_sub2
	bra.b	sv_end
?jump2:
*普通　$60 上　$08　下　$c8
	sub.w	scra_vline,d0
	bne.b	sv_move_main
	tst.b	limmoveflag
	bne.b	sv_move_sub2
sv_end:
	clr.w	scra_vz
	rts
sv_move_main:
	cmpi.w	#$60,scra_vline
	bne.b	sv_move_main1
*プレイヤー歩き
	move.w	playerwk+mspeed,d1
	bpl.b	?jump
	neg.w	d1
?jump:
	cmpi.w	#$800,d1
	bcc.b	sv_move_main2
	move.w	#$0600,d1
	cmpi.w	#$0006,d0
	bgt.b	sv_move_plus
	cmpi.w	#-$006,d0
	blt.b	sv_move_minus
	bra.b	sv_move_sub
sv_move_main1:
*上や下を見たとき
	move.w	#$0200,d1
	cmpi.w	#$0002,d0
	bgt.b	sv_move_plus
	cmpi.w	#-$002,d0
	blt.b	sv_move_minus
	bra.b	sv_move_sub

sv_move_main2:
*プレイヤージャンプ
	move.w	#$1000,d1
	cmpi.w	#$0010,d0
	bgt.b	sv_move_plus
	cmpi.w	#-$010,d0
	blt.b	sv_move_minus
	bra.b	sv_move_sub
sv_move_sub2:
	moveq	#0,d0
	move.b	d0,limmoveflag
sv_move_sub:
	moveq	#0,d1
	move.w	d0,d1			; 2dot move
	add.w	scra_v_posit,d1		; data set d1
	tst.w	d0
	bpl.w	scrv_down_ch
	bra	scrv_up_ch
sv_move_minus:
	neg.w	d1
*	move.w	#-$0400,d1
	ext.l	d1
	asl.l	#8,d1
	add.l	scra_v_posit,d1
	swap	d1
scrv_up_ch:
	cmp.w	scralim_up,d1
	bgt.b	scrv_move
	cmpi.w	#$ff00,d1
	bgt.b	?jump
	andi.w	#$07ff,d1
	andi.w	#$07ff,playerwk+yposi
	andi.w	#$07ff,scra_v_posit
	andi.w	#$03ff,scrb_v_posit
	bra.b	scrv_move
?jump:
	move.w	scralim_up,d1
	bra.b	scrv_move
sv_move_plus:
*	move.w	#$0400,d1
	ext.l	d1
	asl.l	#8,d1
	add.l	scra_v_posit,d1
	swap	d1
scrv_down_ch:
	cmp.w	scralim_down,d1
	blt.b	scrv_move
	subi.w	#$800,d1
	bcs.b	?jump
	andi.w	#$07ff,playerwk+yposi
	subi.w	#$0800,scra_v_posit
	andi.w	#$03ff,scrb_v_posit
	bra.b	scrv_move
?jump:
	move.w	scralim_down,d1
scrv_move:
	move.w	scra_v_posit,d4
	swap	d1
	move.l	d1,d3
	sub.l	scra_v_posit,d3
	ror.l	#8,d3
	move.w	d3,scra_vz
	move.l	d1,scra_v_posit

	move.w	scra_v_posit,d0
	andi.w	#$0010,d0
	move.b	scra_v_count,d1
	eor.b	d1,d0
	bne.b	?end
	eori.b	#$0010,scra_v_count
	move.w	scra_v_posit,d0
	sub.w	d4,d0
	bpl.b	?jump
	bset.b	#0,scrflaga	; scroll write flag set
	rts
?jump:
	bset.b	#1,scrflaga	; scroll write flag set
?end:
	rts
*******************************************************************************
	comment				@
scroll_hh:
	move.w	scralim_left,d0
	moveq	#$01,d1
	sub.w	scra_h_posit,d0
	beq.b	scroll_hh_e
	bpl.b	scroll_hh_1
	moveq	#-1,d1
scroll_hh_1:
	add.w	d1,scra_h_posit
	move.w	d1,d0
scroll_hh_e:
	move.w	d0,scra_hz
	bra	scroll1
;-----------------------------------------------------------
scroll_vv:
	move.w	scralim_up,d0
*	addi.w	#$20,d0
	moveq	#$01,d1
	sub.w	scra_v_posit,d0
	beq.b	scroll_vv_e
	bpl.b	scroll_vv_1
	moveq	#-1,d1
scroll_vv_1:
	add.w	d1,scra_v_posit
	move.w	d1,d0
scroll_vv_e:
	move.w	d0,scra_vz
	bra	scroll2
					@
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
scrollb_hv2:
	move.l	scrb_h_posit,d2
	move.l	d2,d0
	add.l	d4,d0
	move.l	d0,scrb_h_posit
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
scrollb_v:
	move.w	scrb_v_posit,d3
	move.w	d0,scrb_v_posit
	move.w	d0,d1
	andi.w	#$0010,d1
	move.b	scrb_v_count,d2
	eor.b	d2,d1
	bne.b	?jump4
	eori.b	#$0010,scrb_v_count
	sub.w	d3,d0
	bpl.b	?jump3
	bset.b	#0,scrflagb	; scroll write flag set
	rts
?jump3:
	bset.b	#1,scrflagb	; scroll write flag set
?jump4:
	rts

	comment				@
scrollb_hv:
	move.w	scrb_h_posit,d2
	move.w	scrb_v_posit,d3
	move.w	scra_hz,d0
	ext.l	d0
	asl.l	#5,d0
	move.l	d0,d1
	asl.l	#1,d0
	add.l	d1,d0
*	asl.l	#6,d0
	add.l	d0,scrb_h_posit
	move.w	scrb_vz,d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,scrb_v_posit
	;
	move.w	scrb_h_posit,d0
	andi.w	#$0010,d0
	move.b	scrb_h_count,d1
	eor.b	d1,d0
	bne.b	?jump2
	eori.b	#$0010,scrb_h_count
	move.w	scrb_h_posit,d0
	sub.w	d2,d0
	bpl.b	?jump
	bset.b	#2,scrflagb	; scroll write flag set
	bra.b	?jump2
?jump:
	bset.b	#3,scrflagb	; scroll write flag set
?jump2:
	move.w	scrb_v_posit,d0
	andi.w	#$0010,d0
	move.b	scrb_v_count,d1
	eor.b	d1,d0
	bne.b	?jump4
	eori.b	#$0010,scrb_v_count
	move.w	scrb_v_posit,d0
	sub.w	d3,d0
	bpl.b	?jump3
	bset.b	#0,scrflagb	; scroll write flag set
	rts
?jump3:
	bset.b	#1,scrflagb	; scroll write flag set
?jump4:
	rts
					@
;------------------------------------------------------------------------------
scrollc_hv:
	move.w	scrc_h_posit,d2
	move.w	scrc_v_posit,d3
	move.w	scra_hz,d0
	ext.l	d0
	asl.l	#7,d0
	add.l	d0,scrc_h_posit
	;
	move.w	scrc_h_posit,d0
	andi.w	#$0010,d0
	move.b	scrc_h_count,d1
	eor.b	d1,d0
	bne.b	?jump2
	eori.b	#$0010,scrc_h_count
	move.w	scrc_h_posit,d0
	sub.w	d2,d0
	bpl.b	?jump
	bset.b	#2,scrflagc	; scroll write flag set
	bra.b	?jump2
?jump:
	bset.b	#3,scrflagc	; scroll write flag set
?jump2:
	rts
;------------------------------------------------------------------------------
	comment				@
scrollz_hv:
	move.w	scrz_h_posit,d2
	move.w	scrz_v_posit,d3
	move.w	scra_hz,d0
	ext.l	d0
	asl.l	#8,d0
	asl.l	#1,d0
	add.l	d0,scrz_h_posit
	;
	move.w	scrz_h_posit,d0
	andi.w	#$0010,d0
	move.b	scrz_h_count,d1
	eor.b	d1,d0
	bne.b	?jump2
	eori.b	#$0010,scrz_h_count
	move.w	scrz_h_posit,d0
	sub.w	d2,d0
	bpl.b	?jump
	bset.b	#2,scrflagz	; scroll write flag set
	bra.b	?jump2
?jump:
	bset.b	#3,scrflagz	; scroll write flag set
?jump2:
	rts
					@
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

*	lea	scrflagzw,a2		; scroll write flag
*	lea	scrz_h_posiw,a3
*	lea	mapwkz,a4
**	move.w	#$6000,d2		; scroll z vram address set
*	bsr.w	scrollwrtz

	lea	scrflagaw,a2		; scroll write flag
	lea	scra_h_posiw,a3
	lea	mapwka,a4
	move.w	#$4000,d2		; scroll a vram address set
scrollwrt2:
	tst.b	(a2)
	beq.b	?jump4

	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
*	bsr.w	scrollupwrt
*	moveq	#-$18,d4
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
*	bsr.w	scrolldowrt
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	hblockwrt
?jump2:
	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
*	bsr.w	scrolllewrt
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vblockwrt
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
*	bsr.w	scrollriwrt
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vblockwrt
?jump4:
	rts
scrollwrtb:
	tst.b	(a2)
	beq.w	?jump4

	bclr.b	#0,(a2)			; scroll write flag check
	beq.b	?jump1
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
	moveq	#32-1,d6
	bsr.w	hblockwrt2
?jump1:
	bclr.b	#1,(a2)			; scroll write flag check
	beq.b	?jump2
	move.w	#$0e0,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	#$0e0,d4
	moveq	#-$10,d5
	moveq	#32-1,d6
	bsr.w	hblockwrt2
?jump2:
	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
	moveq	#-$10,d4
	moveq	#-$10,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	moveq	#-$10,d5
*	moveq	#10-1,d6
	move.w	hscrollwk,d6
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d6
	blt.b	?jump3
	lsr.w	#4,d6
	cmpi.w	#16-1,d6
	bcs.b	?jump30
	moveq	#16-1,d6
?jump30:
	bsr.w	vblockwrt2
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
	moveq	#-$10,d4
	move.w	#$140,d5
	bsr.w	vramadrset
	moveq	#-$10,d4
	move.w	#$140,d5
*	moveq	#10-1,d6
	move.w	hscrollwk,d6
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d6
	blt.b	?jump4
	lsr.w	#4,d6
	cmpi.w	#16-1,d6
	bcs.b	?jump40
	moveq	#16-1,d6
?jump40:
	bsr.w	vblockwrt2
?jump4:
	rts
scrollwrtc:
	tst.b	(a2)
	beq.w	?jump4

	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
	cmpi.w	#$10,(a3)		; h scroll position
	bcs.b	?jump3
	move.w	hscrollwk,d4
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d4
	move.w	d4,-(sp)
	moveq	#-$10,d5
	bsr.w	vramadrset
	move.w	(sp)+,d4
	moveq	#-$10,d5
	move.w	hscrollwk,d6
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d6
	blt.b	?jump3
	lsr.w	#4,d6
	subi.w	#14,d6
	bcc.b	?jump3
	neg.w	d6
	bsr.w	vblockwrt2
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
	move.w	hscrollwk,d4
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d4
	move.w	d4,-(sp)
	move.w	#$140,d5
	bsr.w	vramadrset
	move.w	(sp)+,d4
	move.w	#$140,d5
	move.w	hscrollwk,d6
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d6
	blt.b	?jump4
	lsr.w	#4,d6
	subi.w	#14,d6
	bcc.b	?jump4
	neg.w	d6
	bsr.w	vblockwrt2
?jump4:
	rts
scrollwrtz:
	tst.b	(a2)
	beq.b	?jump4

	bclr.b	#2,(a2)			; scroll write flag check
	beq.b	?jump3
	move.w	#$d0,d4
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d4
	move.w	d4,-(sp)
	moveq	#-$10,d5
	bsr.w	vramadrset2
	move.w	(sp)+,d4
	moveq	#-$10,d5
	moveq	#03-1,d6
	bsr.w	vblockwrt2
?jump3:
	bclr.b	#3,(a2)			; scroll write flag check
	beq.b	?jump4
	move.w	#$d0,d4
	move.w	4(a3),d1
	andi.w	#$fff0,d1
	sub.w	d1,d4
	move.w	d4,-(sp)
	move.w	#$140,d5
	bsr.w	vramadrset2
	move.w	(sp)+,d4
	move.w	#$140,d5
	moveq	#03-1,d6
	bsr.w	vblockwrt2
?jump4:
	rts
scrollupwrt:
scrolldowrt:
scrolllewrt:
scrollriwrt:

hblockwrt:
	moveq	#22-1,d6
hblockwrt2:
	move.l	#(32*2*2)*$10000,d7
	move.l	d0,d1
?loop:
	movem.l	d4-d5,-(sp)		;reg. push
	bsr.w	mapadrset
	move.l	d1,d0
	bsr.w	blockwrt
	addq.b	#$04,d1
	andi.b	#$7f,d1
	movem.l	(sp)+,d4-d5		;reg. pop
	addi.w	#$10,d5
	dbra	d6,?loop
	rts
vblockwrt:
	moveq	#16-1,d6
vblockwrt2:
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

blockwrt:
	or.w	d2,d0
	swap	d0
*	tst.w	dualmode		; dual mode ?
*	bne.b	?jump
*	btst.l	#13,d2
*	bne.w	blkwrt_pr
*?jump:
blkwrt_nl:
	btst.b	#4,(a0)
	bne.b	blkwrt_ud
	btst.b	#3,(a0)
	bne.b	blkwrt_lr
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,(a6)		;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,(a6)		;h_write
	rts
blkwrt_lr:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d4
	eor.l	#$08000800,d4
	swap	d4
	move.l	d4,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d4
	eor.l	#$08000800,d4
	swap	d4
	move.l	d4,(a6)			;h_write
	rts
blkwrt_ud:
	btst.b	#3,(a0)
	bne.b	blkwrt_ul
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d5
	move.l	(a1)+,d4
	eor.l	#$10001000,d4
	move.l	d4,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	eor.l	#$10001000,d5
	move.l	d5,(a6)			;h_write
	rts
blkwrt_ul:
	move.l	d0,(a5)			;address set up
	move.l	(a1)+,d5
	move.l	(a1)+,d4
	eor.l	#$18001800,d4
	swap	d4
	move.l	d4,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	eor.l	#$18001800,d5
	swap	d5
	move.l	d5,(a6)			;h_write
	rts

blkwrt_pr:
	rts
	move.l	d0,(a5)			;address set up
	move.w	#$2000,d5
	move.w	(a1)+,d4
	add.w	d5,d4
	move.w	d4,(a6)			;h_write
	move.w	(a1)+,d4
	add.w	d5,d4
	move.w	d4,(a6)			;h_write
	add.l	d7,d0			;next line address set
	move.l	d0,(a5)			;address set up
	move.w	(a1)+,d4
	add.w	d5,d4
	move.w	d4,(a6)			;h_write
	move.w	(a1)+,d4
	add.w	d5,d4
	move.w	d4,(a6)			;h_write
	rts

mapadrset:
	lea	blockwk,a1		; block map work
	add.w	4(a3),d4		; v scroll position
	add.w	(a3),d5			; h scroll position
mapadrset2:
	move.w	d4,d3
	lsr.w	#1,d3
	andi.w	#$0380,d3
	lsr.w	#3,d5			; hposi
	move.w	d5,d0
	lsr.w	#5,d0
	andi.w	#$007f,d0
	add.w	d3,d0
	moveq	#-1,d3			;lea	mapwk,a0	;$ff0000
	move.b	0(a4,d0.w),d3
	beq.b	?end
	subq.b	#1,d3
	andi.w	#$7f,d3
*	ext.w	d3
	ror.w	#7,d3
	;
	add.w	d4,d4
	andi.w	#$01e0,d4
	andi.w	#$001e,d5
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
vramadrset:
	add.w	4(a3),d4		; v scroll position
	add.w	(a3),d5			; h scroll position
	andi.w	#%0000000011110000,d4	; $0010~$00f0
	andi.w	#%0000000111110000,d5	; $0010~$01f0
	lsl.w	#4,d4		; $0200~$0e00
	lsr.w	#2,d5		; $0008~$0078
	add.w	d5,d4		; $0208~$0e78
	moveq	#3,d0
	swap	d0
	move.w	d4,d0		; $0208~$0e78
	rts
vramadrset2:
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

mapwrt:
	lea	vdp_cmd,a5
	lea	vdp_data,a6
	lea	scra_h_posit,a3
	lea	mapwka,a4
	move.w	#$4000,d2		; scroll a vram address set
	bsr.b	mapwrt2
	lea	scrb_h_posit,a3
	lea	mapwkb,a4
	move.w	#$6000,d2		; scroll b vram address set
*	bsr.b	mapwrt2
*	bra.w	mapwrt4
mapwrt2:
*	moveq	#0,d4
	moveq	#-$10,d4
	moveq	#16-1,d6
mapwrt3:
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	moveq	#0,d5
	move.w	d4,d1
	bsr.w	vramadrset
	move.w	d1,d4
	moveq	#0,d5
	moveq	#32-1,d6		*22-1
	bsr.w	hblockwrt2
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts

	comment				@
mapwrt4:
	lea	scrz_h_posit,a3
*	lea	mapwkz,a4
	move.w	#$6000,d2		; scroll z vram address set
*	moveq	#-$10,d4
*	moveq	#16-1,d6
	move.w	#$0b0,d4
	moveq	#03-1,d6
?loop:
	movem.l	d4-d6,-(sp)		;reg. push
	moveq	#0,d5
	move.w	d4,d1
	bsr.w	vramadrset2
	move.w	d1,d4
	moveq	#0,d5
	moveq	#32-1,d6		*22-1
	bsr.w	hblockwrt2
	movem.l	(sp)+,d4-d6		;reg. pop
	addi.w	#$10,d4
	dbra	d6,?loop
	rts
					@
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
; map init
mapinit:
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#4,d0
	lea	mapinittbl,a2
	lea	0(a2,d0.w),a2
	move.l	a2,-(sp)	;reg. push
					;stage fix cg set
*	svram	$000*$20
*	tst.b	d0
*	bne.b	?jump0
*	svram	$1ce*$20
*?jump0:
*	move.l	(a2)+,a0
*	bsr.w	bitdev
	addq.l	#4,a2
					;stage block data set
	move.l	(a2)+,a0
;	move.l	a0,blockadr		; block map address set
	lea	blockwk,a1
	move.w	#$0000,d0
	bsr.w	mapdevr

*	lea	blockwk,a4
;	bsr.w	bitdevr
*	move.w	#$300*8/4-1,d0
*?loop0:
*	move.l	(a0)+,(a4)+
*	dbra	d0,?loop0
					;stage map data set
	move.l	(a2)+,a0
*	lea	mapwk,a4
*	bsr.w	bitdevr
	lea	mapwk,a1
	bsr.w	unlze
					;stage map work set
	bsr.w	mapset

	move.w	(a2)+,d0
*	andi.w	#$ff,d0
*	bsr.w	soundset
*	bsr.w	bgmset			; bgm set

	move.w	(a2),d0			; area 1 color
*	tst.b	stageno+1
*	beq.b	?jump0
*	move.b	(a2),d0			; area 2 color
*?jump0:
	andi.w	#$ff,d0
	cmpi.w	#$103,stageno
	bne.b	?jump0
	moveq	#12,d0
?jump0:
	cmpi.w	#$501,stageno
	beq.b	?jump2
	cmpi.w	#$502,stageno
	bne.b	?jump3
?jump2:
	moveq	#14,d0
?jump3:
	bsr.w	colorset		; color set

	movea.l	(sp)+,a2	;reg. pop
*	tst.b	stageno+1
*	beq.b	?jump
*	addq.w	#8,a2
*?jump:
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
	bsr.w	divdevset
?jumpe2:
	rts

	comment				@
	bsr.w	playset

	svram	windbase+01*64*2+09*2		;player-1 & player-2
	move.w	#$8562,d0
	tst.b	play_status			;1P or 2P  ?
	beq.b	?jump3
	addq.w	#1,d0
?jump3:
	move.w	d0,(a6)
	rts
					@
;------------------------------------------------------------------------------
	comment				@
playset:
	moveq	#0,d0
	move.b	pl_suu,d1
	cmpi.b	#2,d1
	bcs.b	?jump
	move.b	d1,d0
	subq.b	#1,d0

	cmpi.b	#5,d0
	bcs.b	?jump
	move.b	#4,d0
?jump:
	lea	vdp_data,a6
	svram	windbase+25*64*2+31*2
	move.l	#$8579857a,d2
	bsr.b	?sub
	svram	windbase+26*64*2+31*2
	move.l	#$857b857c,d2
?sub:
	moveq	#0,d3
	moveq	#4-1,d1
	sub.w	d0,d1
	bcs.b	?jump2
?loop:
	move.l	d3,(a6)
	dbra	d1,?loop
?jump2:
	move.w	d0,d1
	subq.w	#1,d1
	bcs.b	?end
?loop2:
	move.l	d2,(a6)
	dbra	d1,?loop2
?end:
	rts
					@
;------------------------------------------------------------------------------
mapset:
	lea	mapwka,a3
	move.w	#$800/4-1,d1
	moveq	#0,d0
?loop:
	move.l	d0,(a3)+
	dbra	d1,?loop

	lea	mapwka,a3
	moveq	#0,d1
	bsr.w	mapset2
	lea	mapwkb,a3
	moveq	#2,d1
*	bsr.w	mapset2
*	lea	mapwkz,a3
*	moveq	#4,d1
mapset2:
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
	move.b	(a1)+,(a0)+
	dbra	d0,?loop2
	lea	128(a3),a3
	dbra	d2,?loop
	rts
;------------------------------------------------------------------------------

	end
