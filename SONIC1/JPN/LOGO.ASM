	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.extern	colorset2,sync,boxwrt,soundset,lclchg
	.extern	scrinit,bitdev,fadeout,mapdevr,divdevwkclr
	.extern	voiceinit
	.extern	logocg,logomap
	.public	logo

;-------------------------------------------------------
;	logo
;-------------------------------------------------------

logo:
	move.b	#$e4,d0			; sound clr set
	bsr.w	soundset		; sound set
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out

	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$87*256+$00,(a6)	;back drop color = palet 0,0
	move.w	#$8b*256+%00000000,(a6)	;h_scroll & v_scroll is all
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

*	move.w	#03*60,waittimer	; 03 sec

	tv_on
logoloop2:
	move.b	#logoint_fl,int_flg
	bsr.w	sync
*	andi.b	#%10000000,swdata1+1	; player1 switch data
*	bne.b	logoend
	bsr.w	lclchg
	bne.b	logoloop2
*	bsr.w	voiceinit
	move.b	#$e1,d0			; voice set
	bsr.w	soundset		; sound set
	move.b	#stopint_fl,int_flg
	bsr.w	sync
	move.w	#30,waittimer	; 0.5 sec
logoloop:
	move.b	#logoint_fl,int_flg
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

*	include	c:apa0.mc2

	end
