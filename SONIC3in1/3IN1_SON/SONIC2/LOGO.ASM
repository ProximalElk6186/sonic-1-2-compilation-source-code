
;;;	addsym
;;;	nolist
	include	equ.lib
	include	y_equ.lib
	include	macro.lib
;;;	list

	xref	colorset2,sync,boxwrt,soundset,lclchg,bgmset
	xref	scrinit,bitdev,fadeout,mapdevr,divdevwkclr
	xref	voiceinit,action,patset
	xref	logocg,logomap,linecg,msonic_cg

	xdef	logo


box128	macro	box1281,box1282,box1283,box1284
	lea	(box1281),a1
	move.l	#(($3fff&(box1282))+$4000)*$10000+(($1c000&(box1282)).shr.14),d0
	moveq	#(box1283)-1,d1
	moveq	#(box1284)-1,d2
	bsr	boxwrt_128
	endm

sb_base		equ	$a000	;SCROLL B BASE ADDRESS
;-------------------------------------------------------
;	logo
;-------------------------------------------------------


logo:
	move.b	#$fd,d0			; sound clr set
	bsr.w	bgmset			; sound set
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out

	memclr	ramf7,$100/4-1
	memclr	actwk00,$2000/4-1
	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000101,(a6)	;scroll_b base address = 0a000h
	move.w	#$87*256+$00,(a6)	;back drop color = palet 0,0
	move.w	#$8b*256+%00000011,(a6)	;h_scroll & v_scroll is all
	move.w	#$8c*256+%10000001,(a6)	;none interres
	move.w	#(($80+16)*256)+%00000011,(a6)	;yoko 128 cells

	clr.b	waterflag
	clr.w	dualmode
	di
	tv_off

	bsr.w	scrinit			; screen initiarize
	filldma	$c000,$2000,$0000,1

	; set character
	svram	$0020			;title cg set
	lea	logocg,a0
	bsr.w	bitdev

	svram	line_vram*$20		;title cg set
	lea	linecg,a0
	bsr.w	bitdev

	svram	logosonic_vram*$20	;title cg set
	lea	msonic_cg,a0
	bsr.w	bitdev

	lea	workram,a1
	lea	logomap,a0
	move.w	#$0000,d0
	bsr.w	mapdevr

*SEGABACK         Ｈサイズ 192 Ｖサイズ 064
*SEGA             Ｈサイズ 320 Ｖサイズ 224
	box128	workram,sb_base,40,28
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bmi.b	?jumpus
	lea	actwk02,a1
	move.b	#y_tm_act,(a1)
	move.b	#tm_ia,userflag(a1)
?jumpus:

	moveq	#00,d0			; logo color set
	bsr.w	colorset2

	move.w	#-10,clchgcnt		; color change counter
	move.w	#0,clchgtim
	move.w	#0,logocnt
	move.w	#0,logotimer

	lea	actwk01,a1
	move.b	#y_logosonic_act,(a1)
	move.b	#logosonic_ia,userflag(a1)

	move.w	#4*60,waittimer	; 03 sec

	tv_on


	*************************************************
	*						*
	*	LOOP					*
	*						*
	*************************************************
logoloop2:
	move.b	#logoint_fl,int_flg
	bsr.w	sync

	jsr	action	;@@@	bsr	action
	jsr	patset

;	andi.b	#%10000000,swdata1+1	; player1 switch data
;	bne.b	logoend

	tst.b	logotimer
	beq.b	logoloop2

	move.b	#$fa,d0			; voice set
	bsr.w	soundset		; sound set
	move.b	#logoint_fl,int_flg
	bsr.w	sync
	move.w	#3*60,waittimer		; 3?0 sec
logoloop:
	move.b	#stopint_fl,int_flg
	bsr.w	sync
	tst.w	waittimer
	beq.b	logoend
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	beq.b	logoloop
logoend:
	clr.w	logotimer
	clr.w	logocnt
	move.b	#advamd,gmmode
*	move.b	#logomd,gmmode
	rts



*********************************************************
*							*
*	BOX WRITE					*
*							*
*********************************************************
hsize		set	32*2*4*10000h	;b_scroll hsize (32cell*4)
boxwrt_128:
	lea	vdp_data,a6
	move.l	#hsize,d4
?loop0:
	move.l	d0,4(a6)		;address set up
	move.w	d1,d3
?loop1:
	move.w	(a1)+,(a6)		;h_write
	dbra	d3,?loop1
	add.l	d4,d0			;next line address set
	dbra	d2,?loop0
	rts









*	include	c:apa0?mc2

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end





	ifnz	0

;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xref	colorset2,sync,boxwrt,soundset,lclchg,bgmset
	xref	scrinit,bitdev,fadeout,mapdevr,divdevwkclr
	xref	voiceinit
	xref	logocg,logomap
	xdef	logo

;-------------------------------------------------------
;	logo
;-------------------------------------------------------

logo:
	move.b	#$fd,d0			; sound clr set
	bsr.w	bgmset			; sound set
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out

	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$87*256+$00,(a6)	;back drop color = palet 0,0
	move.w	#$8b*256+%00000000,(a6)	;h_scroll & v_scroll is all
	move.w	#$8c*256+%10000001,(a6)	;none interres
	clr.b	waterflag
	di
	tv_off

	bsr.w	scrinit			; screen initiarize

	; set character
	svram	$0000			;title cg set
	lea	logocg,a0
	bsr.w	bitdev
	lea	workram,a1
	lea	logomap,a0
	move.w	#$0000,d0
	bsr.w	mapdevr

*SEGABACK         Ｈサイズ 192 Ｖサイズ 064
*SEGA             Ｈサイズ 320 Ｖサイズ 224
	boxset	workram,scrbbase+10*64*2+08*2,24,08
	boxset	workram+24*8*2,scrabase+00*64*2+00*2,40,28
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bmi.b	?jumpus
	boxset	workram+24*8*2+40*28*2,scrabase+10*64*2+29*2,03,02
?jumpus:

*	boxset	workram,scrabase+12*64*2+14*2,12,04
*	boxset	workram,scrabase+10*64*2+08*2,24,08

	moveq	#00,d0			; logo color set
	bsr.w	colorset2

	move.w	#-10,clchgcnt		; color change counter
	move.w	#0,clchgtim
	move.w	#0,logocnt
	move.w	#0,logotimer

	move.w	#03*60,waittimer	; 03 sec

	tv_on
logoloop2:
	move.b	#logoint_fl,int_flg
	bsr.w	sync
*	andi.b	#%10000000,swdata1+1	; player1 switch data
*	bne.b	logoend
	bsr.w	lclchg
	bne.b	logoloop2
*	bsr.w	voiceinit
	move.b	#$fa,d0			; voice set
	bsr.w	soundset		; sound set
	move.b	#logoint_fl,int_flg
	bsr.w	sync
	move.w	#3*60,waittimer		; 3?0 sec
logoloop:
	move.b	#stopint_fl,int_flg
	bsr.w	sync
	tst.w	waittimer
	beq.b	logoend
	andi.b	#%10000000,swdata1+1	; player1 switch data
	beq.b	logoloop
logoend:
	move.b	#advamd,gmmode
	rts

	end

logoloop2:
*	move.b	#logoint_fl,int_flg
*	bsr.w	sync

*	subq.w	#1,logotimer
*	bpl.b	logoloop2
*	move.w	#1,logotimer
*	bsr.w	logoset
*	addq.w	#4,logocnt
*	cmpi.w	#4*6,logocnt
*	bne.b	logoloop2

logoset:
	move.w	logocnt,d0
	lea	logotbl,a0
	adda.w	d0,a0
	move.l	(a0),a1
	svreg	scrabase+00*64*2+00*2,d0
	moveq	#40-1,d1
	moveq	#28-1,d2
	di
	bsr.w	boxwrt
	ei
	rts
logotbl:
	dc.l	logomap1
	dc.l	logomap2
	dc.l	logomap3
	dc.l	logomap4
	dc.l	logomap5
	dc.l	logomap6

*	include	c:apa0?mc2

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

	endif
