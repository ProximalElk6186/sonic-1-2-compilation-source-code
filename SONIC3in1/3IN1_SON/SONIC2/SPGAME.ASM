;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xref	colorset,sync,bitdev,boxwrt,fadein,fadeout,soundset,fadeout1
	xref	colorset2,scrinit,bitdevr,pause,random,mapdevr,alldevset,bgmset
	xref	action,patset,sprscr,sprmapset,sinset,divdevset2,divdevset
	xref	tilemap,fish1map,fish2map,fish3map,bird1map,bird2map,bird3map
	xref	spawamap,swbufset,replaytbl,zonecg,divdevcnt,scoreinit
	xref	flashin,flashout,flashout1
	xdef	spgame,spbgcnt

;-------------------------------------------------------
;special stage game mode
;-------------------------------------------------------
spgame:
spbgcnt:
	move.b	#logomd,gmmode
	rts

	ifnz	0

	move.w	#$ca,d0
	bsr.w	soundset		; sound set
	bsr.w	flashout		; flash out
	di
	lea	vdp_cmd,a6
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
*	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
*	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$8a*256+$b0-1,hintposi	;h_int
*	move.w	#$82*256+%00100000,(a6)	;scroll_a base address = 08000h
*	move.w	#$84*256+%00000110,(a6)	;scroll_b base address = 0c000h
	move.w	#$90*256+%00010001,(a6)	;a,b_scroll (v_64,h_64)
	tv_off

	bsr.w	scrinit			; screen initiarize
	ei
	filldma	$0280*$20,$7000,$0000,1

	bsr.w	spmapset

	moveq	#20,d0
	bsr.w	alldevset

	memclr	ramd0,$2000/4-1
	memclr	ramf7,$100/4-1
	memclr	ramfe+$60,$0a0/4-1
	memclr	spbgscrwk,$200/4-1
	clr.b	waterflag
	clr.w	gameflag

	moveq	#22,d0			; special stage color set
	bsr.w	colorset

	jsr	sprmapset

	move.l	#$00000000,scra_h_posit
	move.l	#$00000000,scra_v_posit
	move.b	#play01_act,playerwk
	bsr.w	spbgcnt

	clr.w	rotdir
	move.w	#$040,rotspd

	move.w	#$89,d0			; special game bgm set
	bsr.w	bgmset			; bgm set

	move.w	#0,swbufcnt
	lea	replaytbl,a1
*	moveq	#0,d0
*	move.b	stageno,d0
	moveq	#6,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a1
	move.b	1(a1),replaycnt
	subq.b	#1,replaycnt
*	tst.w	demoflag
*	bne.b	?demo
*	move.w	#0,(a1)
?demo:
	clr.w	plring
	clr.b	plring_f2
	move.w	#0,editmode
	move.w	#30*60,waittimer	; 30 sec

	tst.b	kakureflag+2
	beq.b	?jump1
	btst.b	#6,swdata1
	beq.b	?jump1
	move.b	#1,debugflag
?jump1:
	tv_on
	bsr.w	flashin			; flash in
spgameloop:
	bsr.w	pause
	move.b	#gameint2_fl,int_flg
	bsr.w	sync

	bsr.w	swbufset
	move.w	swdata1,swdata
	jsr	action
	jsr	patset
	jsr	sprscr
	bsr.w	spbgscr

	tst.w	demoflag
	beq.b	?jump
	tst.w	waittimer
	beq.w	spgameend2
?jump:
	cmpi.b	#spgamemd,gmmode
	beq.w	spgameloop
spgameend:
	tst.w	demoflag
	bne.w	spgameend3
	move.b	#gamemd,gmmode
	cmpi.w	#$503,stageno
	bcs.b	?jump
	clr.w	stageno
?jump:
	move.w	#01*60,waittimer	; 01 sec
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
	clr.w	fouttimer
spgameloop2:
	move.b	#contint_fl,int_flg
	bsr.w	sync

	bsr.w	swbufset
	move.w	swdata1,swdata
	jsr	action
	jsr	patset
	jsr	sprscr
	bsr.w	spbgscr

	subq.w	#1,fouttimer
	bpl.b	?jump
	move.w	#2,fouttimer
	bsr.w	flashout1
?jump:
	tst.w	waittimer
	bne.b	spgameloop2
	di
	lea	vdp_cmd,a6
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	bsr.w	scrinit			; screen initiarize
*	svram	$580*$20		;$80
*	lea	zonecg,a0		; zone cg set
*	bsr.w	bitdev
	jsr	scoreinit
	ei
	moveq	#22,d0			; special stage color set
	bsr.w	colorset2
	moveq	#0,d0
	bsr.w	divdevset2
	moveq	#27,d0
	bsr.w	divdevset
	move.b	#1,plscore_f
	move.b	#1,bonus_f
	move.w	plring,d0
	mulu	#10,d0
	move.w	d0,ringbonus
	move.w	#$8e,d0			; zone clear bgm set
	jsr	soundset		; sound set
	memclr	actwk00,$2000/4-1
*	move.b	#spclear_act,actwk17
spgameloop3:
	bsr.w	pause
	move.b	#gameint3_fl,int_flg
	bsr.w	sync
	jsr	action
	jsr	patset
	bsr.w	divdevcnt
	tst.w	gameflag
	beq.b	spgameloop3
	tst.l	divdevwk+0
	bne.b	spgameloop3
	move.w	#$ca,d0
	bsr.w	soundset		; sound set
	bsr.w	flashout		; flash out
*	bsr.w	flashin			; flash in
	rts
spgameend2:
	move.b	#logomd,gmmode
	rts
spgameend3:
	cmpi.b	#gamemd,gmmode
	beq.b	spgameend2
	rts
;------------------------------------------------------------------------------
*$23b
*$280	tile
*$300	fish_1
*$380	fish_2
*$400	fish_3
*$480	bird_1
*$500	bird_2
*$580	bird_3
*$600	awa
*$680	awa
*$700	kumo
spmapset:
	lea	workram,a1
*	lea	tilemap,a0
	move.w	#$4051,d0
	bsr.w	mapdevr
	svreg	$280*$20+00*64*2+00*2,d3
	lea	workram+8*8*2,a2
	moveq	#7-1,d7
?loop:
	move.l	d3,d0
	moveq	#4-1,d6
	moveq	#0,d4
	cmpi.w	#4-1,d7
	bcc.b	?loop2
	moveq	#1,d4
?loop2:
	moveq	#8-1,d5
?loop3:
	movea.l	a2,a1
	eor.b	#$01,d4
	bne.b	?jump
	cmpi.w	#7-1,d7
	bne.b	?jump2
	lea	workram,a1
?jump:
	movem.l	d0-d4,-(sp)
	moveq	#08-1,d1
	moveq	#08-1,d2
	bsr.w	boxwrt
	movem.l	(sp)+,d0-d4
?jump2:
	addi.l	#$00100000,d0
	dbra	d5,?loop3
	addi.l	#$03800000,d0
	eor.b	#$01,d4
	dbra	d6,?loop2
	addi.l	#$10000000,d3
	bpl.b	?jump3
	swap	d3
	addi.l	#$0000c000,d3
	swap	d3
?jump3:
	adda.w	#8*8*2,a2
	dbra	d7,?loop

	lea	workram,a1
*	lea	spawamap,a0
	move.w	#$4000,d0
	bsr.w	mapdevr
	lea	workram,a1
	svreg	$600*$20+00*64*2+00*2,d0
	moveq	#64-1,d1
	moveq	#32-1,d2
	bsr.w	boxwrt
	lea	workram,a1
	svreg	$680*$20+00*64*2+00*2,d0
	moveq	#64-1,d1
	moveq	#64-1,d2
	bsr.w	boxwrt
	rts

	ifnz	0
	comment				@
spmap	macro	spmap1,spmap2
	dc.l	(spmap1),(($3fff&(spmap2))+$4000)*$10000+(($1c000&(spmap2)).shr.14)
	endm
*$244
*$280	tile
*$300	fish_1
*$380	fish_2
*$400	fish_3
*$480	bird_1
*$500	bird_2
*$580	bird_3
*$600	awa
*$680	awa
*$700	kumo
spmapset:
	lea	spmaptbl,a2
	moveq	#7-1,d7
?loop:
	lea	workram,a1
	movea.l	(a2)+,a0
	move.w	#$6000,d0
	bsr.w	mapdevr
	lea	workram,a1
	move.l	(a2)+,d0
	moveq	#40-1,d1
	moveq	#28-1,d2
	bsr.w	boxwrt
	dbra	d7,?loop
	lea	workram,a1
*	lea	spawamap,a0
	move.w	#$4000,d0
	bsr.w	mapdevr
	lea	workram,a1
	svreg	$600*$20+00*64*2+00*2,d0
	moveq	#64-1,d1
	moveq	#32-1,d2
	bsr.w	boxwrt
	lea	workram,a1
	svreg	$680*$20+00*64*2+00*2,d0
	moveq	#64-1,d1
	moveq	#64-1,d2
	bsr.w	boxwrt
	rts
spmaptbl:
	spmap	tilemap ,$280*$20+00*64*2+00*2
	spmap	fish1map,$300*$20+00*64*2+00*2
	spmap	fish2map,$380*$20+00*64*2+00*2
	spmap	fish3map,$400*$20+00*64*2+00*2
	spmap	bird1map,$480*$20+00*64*2+00*2
	spmap	bird2map,$500*$20+00*64*2+00*2
	spmap	bird3map,$580*$20+00*64*2+00*2
					@
	endif
;------------------------------------------------------------------------------
;special stage controle
spbgcnt:
*	cmpi.b	#spgamemd,gmmode
*	bne.w	?end
	tst.w	pauseflag
	bne.b	?end
	subq.w	#1,spbgtim
	bpl.b	?end
	lea	vdp_cmd,a6
	move.w	spbgno,d0
	addq.w	#1,spbgno
	andi.w	#$1f,d0
	lsl.w	#2,d0
	lea	spbgcnttbl,a0
	adda.w	d0.w,a0
	move.b	(a0)+,d0
	bpl.b	?jump0
	move.w	#512-1,d0
?jump0:
	move.w	d0,spbgtim
	moveq	#0,d0
	move.b	(a0)+,d0
	move.w	d0,spbgflag
	lea	bgscratbl,a1
	lea	(a1,d0.w),a1
	move.w	#$82*256+%00000000,d0	;scroll_a base address = 00000h
	move.b	(a1)+,d0
	move.w	d0,(a6)
	move.b	(a1),vscroll
	move.w	#$84*256+%00000000,d0	;scroll_b base address = 00000h
	move.b	(a0)+,d0
	move.w	d0,(a6)
	svsram	$0000
	move.l	vscroll,vdp_data
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.b	?jump
	lea	spbgcolortbl,a1
	adda.w	d0,a1
	lea	colorwk+(07+16*2)*2,a2
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
?end:
	rts
?jump:
	move.w	spbgcol,d1
	cmpi.w	#$8a,d0
	bcs.b	?jump1
	addq.w	#1,d1
?jump1:
	mulu	#21*2,d1
	lea	spbgcolortbl2,a1
	adda.w	d1,a1
	andi.w	#$7f,d0
	bclr.l	#0,d0
	beq.b	?jump3
?jump2:
	lea	colorwk+(07+16*3)*2,a2
	move.l	(a1),(a2)+
	move.l	4(a1),(a2)+
	move.l	8(a1),(a2)+
?jump3:
	adda.w	#6*2,a1
	lea	colorwk+(13+16*2)*2,a2
	cmp.w	#5*2,d0
	bcs.b	?jump4
	sub.w	#5*2,d0
	lea	colorwk+(13+16*3)*2,a2
?jump4:
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	adda.w	d0,a1
	move.l	(a1)+,(a2)+
	move.w	(a1)+,(a2)+
	rts

spbgcnttbl:
	dc.b	003,00*2,%00000111,09*2+$80
	dc.b	003,00*2,%00000111,08*2+$80
	dc.b	003,00*2,%00000111,07*2+$80
	dc.b	003,00*2,%00000111,06*2+$80
	dc.b	003,00*2,%00000111,05*2+$80+1
	dc.b	003,00*2,%00000111,00*2+$80
	dc.b	003,00*2,%00000111,01*2+$80
	dc.b	003,00*2,%00000111,02*2+$80
	dc.b	003,00*2,%00000111,03*2+$80
	dc.b	003,00*2,%00000111,04*2+$80

	dc.b	007,04*2,%00000111,00*6*2
	dc.b	007,05*2,%00000111,01*6*2
	dc.b	255,06*2,%00000111,02*6*2
	dc.b	255,06*2,%00000111,02*6*2
	dc.b	007,05*2,%00000111,01*6*2
	dc.b	007,04*2,%00000111,00*6*2

	dc.b	003,00*2,%00000110,04*2+$80
	dc.b	003,00*2,%00000110,03*2+$80
	dc.b	003,00*2,%00000110,02*2+$80
	dc.b	003,00*2,%00000110,01*2+$80
	dc.b	003,00*2,%00000110,00*2+$80+1
	dc.b	003,00*2,%00000110,05*2+$80
	dc.b	003,00*2,%00000110,06*2+$80
	dc.b	003,00*2,%00000110,07*2+$80
	dc.b	003,00*2,%00000110,08*2+$80
	dc.b	003,00*2,%00000110,09*2+$80

	dc.b	007,01*2,%00000110,03*6*2
	dc.b	007,02*2,%00000110,04*6*2
	dc.b	255,03*2,%00000110,05*6*2
	dc.b	255,03*2,%00000110,05*6*2
	dc.b	007,02*2,%00000110,04*6*2
	dc.b	007,01*2,%00000110,03*6*2
;;;	even
bgscratbl:
*$280	tile
	dc.b	%00010000,$01	;scroll_a base address = 04000h
*$300	fish_1
	dc.b	%00011000,$00	;scroll_a base address = 06000h
*$380	fish_2
	dc.b	%00011000,$01	;scroll_a base address = 06000h
*$400	fish_3
	dc.b	%00100000,$00	;scroll_a base address = 08000h
*$480	bird_1
	dc.b	%00100000,$01	;scroll_a base address = 08000h
*$500	bird_2
	dc.b	%00101000,$00	;scroll_a base address = 0a000h
*$580	bird_3
	dc.b	%00101000,$01	;scroll_a base address = 0a000h
*$600	awa
*	dc.b	%00000110,$00	;scroll_b base address = 0c000h
*$700	kumo
*	dc.b	%00000111,$00	;scroll_b base address = 0e000h
;;;	even
spbgcolortbl:
*$28
	dc.w	$0400,$0600,$0620,$0624,$0664,$0666
	dc.w	$0600,$0820,$0a64,$0a68,$0aa6,$0aaa
	dc.w	$0800,$0c42,$0e86,$0eca,$0eec,$0eee	;kumo

	dc.w	$0400,$0420,$0620,$0620,$0864,$0666
	dc.w	$0420,$0620,$0842,$0842,$0a86,$0aaa
	dc.w	$0620,$0842,$0a64,$0c86,$0ea8,$0eee	;awa
;;;	even
spbgcolortbl2:
*$31
	dc.w	$0eea,$0ee0,$0aa0,$0880,$0660,$0440	;fish & bird
*$38 & $3b
	dc.w	$0ee0,$0aa0,$0440
	dc.w	$0aa0,$0aa0,$0aa0
	dc.w	$0860,$0860,$0860
	dc.w	$0640,$0640,$0640
	dc.w	$0400,$0400,$0400

	dc.w	$0aec,$06ea,$04c6,$02a4,$0082,$0060	;fish & bird
	dc.w	$06ea,$04c6,$0060
	dc.w	$04c6,$04c6,$04c6
	dc.w	$0484,$0484,$0484
	dc.w	$0442,$0442,$0442
	dc.w	$0400,$0400,$0400

	dc.w	$0ecc,$0e8a,$0c68,$0a46,$0824,$0602	;fish & bird
	dc.w	$0e8a,$0c68,$0602
	dc.w	$0c68,$0c68,$0c68
	dc.w	$0846,$0846,$0846
	dc.w	$0624,$0624,$0624
	dc.w	$0400,$0400,$0400

	dc.w	$0aec,$08ca,$06a8,$0486,$0264,$0042	;fish & bird
	dc.w	$08ca,$06a8,$0042
	dc.w	$06a8,$06a8,$06a8
	dc.w	$0684,$0684,$0684
	dc.w	$0442,$0442,$0442
	dc.w	$0400,$0400,$0400

	dc.w	$0eec,$0cca,$0aa8,$0886,$0664,$0442	;fish & bird
	dc.w	$0cca,$0aa8,$0442
	dc.w	$0aa8,$0aa8,$0aa8
	dc.w	$0864,$0864,$0864
	dc.w	$0642,$0642,$0642
	dc.w	$0400,$0400,$0400
;;;	even
;------------------------------------------------------------------------------
*spbgscrwk	equ	ram80+$400

spbgscr:
*	lea	spbgscrwk,a3
*	lea	spbgscrtbl,a2
	move.w	spbgflag,d0
	bne.b	?jump
	move.w	#0,scrb_v_posit
	move.w	scrb_v_posit,vscroll+2
?jump:
	cmpi.w	#4*2,d0
	bcc.b	spbgscr1
	cmpi.w	#3*2,d0			* fish
	bne.b	?jump2
	addq.w	#1,scrz_h_posit
	addq.w	#1,scrb_v_posit
	move.w	scrb_v_posit,vscroll+2
?jump2:
	moveq	#0,d0
	move.w	scrb_h_posit,d0
	neg.w	d0
	swap	d0
	lea	spbgscrtbl3,a1
	lea	spbgscrwk,a3
	moveq	#10-1,d3
?loop:
	move.w	2(a3),d0
	bsr.w	sinset
	moveq	#0,d2
	move.b	(a1)+,d2
	muls	d2,d0
	asr.l	#8,d0
	move.w	d0,(a3)+
	move.b	(a1)+,d2
	ext.w	d2
	add.w	d2,(a3)+
	dbra	d3,?loop

	lea	spbgscrwk,a3
	lea	spbgscrtbl,a2
	bra.b	spbgscr2
spbgscr1:
	cmpi.w	#6*2,d0			* bird
	bne.b	?jump
	subq.w	#1,scrz_h_posit
*	addq.w	#1,scrb_h_posit

*	move.w	scrb_h_posit,d0
*	neg.w	d0
	lea	spbgscrwk2,a3
	move.l	#$00018000,d2
	moveq	#07-1,d1
?loop:
	move.l	(a3),d0
	sub.l	d2,d0
	move.l	d0,(a3)+
	subi.l	#$00002000,d2
	dbra	d1,?loop
?jump:
	lea	spbgscrwk2,a3
	lea	spbgscrtbl2,a2
spbgscr2:
	lea	hscrollbuff,a1
*	lea	spbgscrtbl,a2
*	lea	spbgscrwk,a3
	move.w	scrz_h_posit,d0
	neg.w	d0
	swap	d0
	moveq	#0,d3
	move.b	(a2)+,d3
	move.w	scrb_v_posit,d2
	neg.w	d2
	andi.w	#$0ff,d2
	lsl.w	#2,d2
?loop:
	move.w	(a3)+,d0
	addq.w	#2,a3
	moveq	#0,d1
	move.b	(a2)+,d1
	subq.w	#1,d1
?loop2:
	move.l	d0,(a1,d2.w)
	addq.w	#4,d2
	andi.w	#$3fc,d2
	dbra	d1,?loop2
	dbra	d3,?loop
	rts

spbgscrtbl:
	dc.b	10-1,5*8,3*8,2*8,5*8,3*8,2*8,6*8,3*8,1*8,2*8
spbgscrtbl2:
	dc.b	07-1,6*8,6*8,6*8,5*8,3*8,3*8,3*8
spbgscrtbl3:
	dc.b	2*8/2,02
	dc.b	1*8/2,-01
	dc.b	1*4/2,03
	dc.b	2*8/2,-01
	dc.b	1*8/2,02
	dc.b	1*4/2,03
	dc.b	2*8/2,-03
	dc.b	1*8/2,02
	dc.b	1*4/2,03
	dc.b	1*4/2,-01
	endif

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
