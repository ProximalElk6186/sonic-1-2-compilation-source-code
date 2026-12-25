;%X


	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.extern	colorset,sync,bitdev,boxwrt
	.extern	fadein,fadeout,soundset,fadeout1,fadein0,bgmset,colorset3
	.extern	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	.extern	action,patset,pcol,scol,scr_set,scroll,mapinit,mapwrt,colorset4
	.extern	rot,rotinit,actsetchk,sprscr,sprmapset,sinset
	.extern	divdevset,divdevset2,divdevcnt
	.extern	zone1scd,zone2scd,zone3scd,zone4scd,zone5scd,zone6scd
	.extern	clchgctr,scoreinit,divdevwkclr,mapinittbl
	.extern	ascii,marucg,scorecg,playnocg,ringcg,itemcg,yararecg
	.extern	usagicg,flickycg,tencg,zonecg
	.extern	kemuricg,bariacg,mutekicg,diefirecg
	.extern	backtocg,kiraricg,mizuhanecg,mogakicg,akuacg
*	.extern	zone4demo,zone3demo,zone5demo,zone7demo
	.extern	end0demo,end1demo,end2demo,end3demo
	.extern	end4demo,end5demo,end6demo,end7demo

falltimer	equ	$3e		;2: fall timer
*	.public	game
	globals	on

;-------------------------------------------------------
;	game
;-------------------------------------------------------
soundtblg:
	dc.b	$81,$82,$83,$84,$85,$86,$8d
game:
	bset.b	#7,gmmode
	tst.w	demoflag
	bmi.b	?jmp
	move.b	#$e0,d0			; fade out set
	bsr.w	soundset		; sound set
?jmp:
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out
	tst.w	demoflag
	bmi.b	?jmp1
	di
*	tv_off
	svram	$580*$20		;$80
	lea	zonecg,a0		; zone cg set
	bsr.w	bitdev
	ei
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#4,d0
	lea	mapinittbl,a2
	lea	0(a2,d0.w),a2
	moveq	#0,d0
	move.b	(a2),d0
	beq.b	?jump2
	bsr.w	divdevset
?jump2:
	moveq	#1,d0
	bsr.w	divdevset
?jmp1:
	memclr	actwk00,$2000/4-1
	memclr	ramf6+$28,($80-$28)/4-1
	memclr	ramf7,$100/4-1
	memclr	ramfe+$60,($0a0+$80)/4-1
	di
	bsr.w	scrinit			; screen initiarize
	lea	vdp_cmd,a6
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$85*256+%01111100,(a6)	;sprite atri. base address = 0f800h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
*	move.w	#0,dualmode		; dual mode clear
	move.w	#$80*256+%00000100,(a6)	;h_int off
*	move.w	#$92*256+$02,(a6)	;window set
	move.w	#$87*256+$20,(a6)	;back drop color = palet 2,0
	move.w	#$8a*256+$e0-1,hintposi	;h_int
	move.w	hintposi,(a6)
	cmpi.b	#2-1,stageno
	bne.b	?jump3
	move.w	#$80*256+%00010100,(a6)	;h_int on
	moveq	#0,d0
	move.b	stageno+1,d0
	add.w	d0,d0
	lea	waterpositbl,a1
	move.w	(a1,d0.w),d0
	move.w	d0,waterposi
	move.w	d0,waterposi_m
	move.w	d0,watermoveposi
	clr.b	water_flag
	clr.b	waterflag
	move.b	#$01,waterspeed
?jump3:
	move.w	#30,pl_air
	ei
	moveq	#03,d0			; game color set
	bsr.w	colorset2
	cmpi.b	#2-1,stageno
	bne.b	?jump34
	moveq	#15,d0			; water color set
	cmpi.b	#3,stageno+1
	bne.b	?jump33
	moveq	#16,d0			; water color set
?jump33:
	bsr.w	colorset3
	tst.b	plflag
	beq.b	?jump34
	move.b	waterflag_s,waterflag
?jump34:
	tst.w	demoflag
	bmi.b	?jmp2
	moveq	#0,d0
	move.b	stageno,d0
	cmpi.w	#$103,stageno
	bne.b	?jump0
	moveq	#5,d0
?jump0:
	cmpi.w	#$502,stageno
	bne.b	?jump00
	moveq	#6,d0
?jump00:
	lea	soundtblg,a1
	move.b	(a1,d0.w),d0
	bsr.w	bgmset
	move.b	#zone_act,actwk02
*	move.w	#1,actwk02+pattim
?loop2:
	move.b	#gameint3_fl,int_flg
	bsr.w	sync
	jsr	action
	jsr	patset
	bsr.w	divdevcnt

	move.w	actwk04+hposi,d0
	cmp.w	actwk04+$30,d0
	bne.b	?loop2
	tst.l	divdevwk+0
	bne.b	?loop2

	jsr	scoreinit
?jmp2:
	moveq	#03,d0			; game color set
	bsr.w	colorset

	bsr.w	scr_set
	bsr.w	scroll
	bset.b	#2,scrflaga		; scroll write flag set
	bsr.w	mapinit
*	bsr.w	changeblockset
	bsr.w	mapwrt
	jsr	scdcnv
	bsr.w	scdset
	bsr.w	watercnt

	move.b	#play00_act,playerwk
	tst.w	demoflag
	bmi.b	?jmp3
	move.b	#score_act,actwk01
?jmp3:
*	move.b	#baria_act,actwk06

	tst.b	kakureflag+2
	beq.b	?jump1
	btst.b	#6,swdata1
	beq.b	?jump1
	move.b	#1,debugflag
?jump1:
	move.w	#0,swdata
	move.w	#0,swdata1

	cmpi.b	#2-1,stageno
	bne.b	?jump6
	move.b	#water_act,actwk1e
	move.w	#$0060,actwk1e+xposi
	move.b	#water_act,actwk1f
	move.w	#$0120,actwk1f+xposi
?jump6:
	jsr	actsetchk
	jsr	action
	jsr	patset

	moveq	#0,d0
	tst.b	plflag
	bne.b	?jump7
	move.w	d0,plring
	move.l	d0,pltime
	move.b	d0,plring_f2
?jump7:
	move.b	d0,pltimeover_f
*	move.l	d0,plscore
	move.b	d0,plpower_b
	move.b	d0,plpower_m
	move.b	d0,plpower_s
	move.b	d0,plpower_a

*	move.w	d0,demoflag
	move.w	d0,editmode
	move.w	d0,gameflag
	move.w	d0,gametimer
	bsr.w	sysdirinit
	move.b	#1,plscore_f
	move.b	#1,plring_f
	move.b	#1,pltime_f

	move.w	#0,swbufcnt
*	move.b	swbuffer+1,replaycnt
*	subq.b	#1,replaycnt
*	cmpi.b	#demomd,gmmode
*	beq.b	?demo
*	move.w	#0,swbuffer
*?demo:
	lea	replaytbl,a1
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a1
	tst.w	demoflag
	bpl.b	?demoe
	lea	replaytbl2,a1
	move.w	enddemono,d0
	subq.w	#1,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a1
?demoe:
	move.b	1(a1),replaycnt
	subq.b	#1,replaycnt

	move.w	#30*60,waittimer	; 30 sec
	tst.w	demoflag
	bpl.b	?jmp4
	move.w	#09*60,waittimer	; 09 sec
	cmpi.w	#4,enddemono
	bne.b	?jmp4
	move.w	#08*60+30,waittimer	; 08.50 sec
?jmp4:
	cmpi.b	#2-1,stageno
	bne.b	?jump4
	moveq	#11,d0			; water color set
	cmpi.b	#3,stageno+1
	bne.b	?jump5
	moveq	#13,d0			; water color set
?jump5:
	bsr.w	colorset4
?jump4:
	move.w	#4-1,d1
?loop3:
	move.b	#gameint1_fl,int_flg
	bsr.w	sync
	dbra	d1,?loop3
*	tv_on
	move.w	#16*2*256+48-1,startcolor	; start color no & counter
	bsr.w	fadein0
	tst.w	demoflag
	bmi.b	?jmp5
	addq.b	#word,actwk02+r_no0
	addq.b	#word*2,actwk03+r_no0
	addq.b	#word*2,actwk04+r_no0
	addq.b	#word*2,actwk05+r_no0
	bra.b	?jmp6
?jmp5:
	moveq	#2,d0
	jsr	divdevset
	moveq	#0,d0
	move.b	stageno,d0
	addi.w	#21,d0
	jsr	divdevset
?jmp6:
	bclr.b	#7,gmmode
gameloop:
;	bsr.w	pause		;Origin. Deleted 1991/06/11.
	move.b	#gameint1_fl,int_flg
	bsr.w	sync
	addq.w	#1,gametimer

	bsr.w	swbufset

	bsr.w	watercnt
	jsr	action
	tst.w	editmode
	bne.b	?jump
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?jump2
?jump:
	bsr.w	scroll
?jump2:
	jsr	patset
	jsr	actsetchk
	bsr.w	clchgctr
	bsr.w	divdevcnt
	bsr.w	sysdircnt
	bsr.w	syspatchg
	bsr.w	clearcheck

	cmpi.b	#demomd,gmmode
	beq.b	?demo
	tst.w	gameflag
	bne.w	game
;	cmpi.b	#gamemd,gmmode		;Origin 1991/06/12
;	beq.w	gameloop		;Origin 1991/06/12
;	rts				;Origin 1991/06/12
;%X

		cmpi.b	#gamemd,gmmode	;　モードが変わっていれば、
		bne.s	?exit		;ループのトップには戻らない
		tst.b	three_timer_flag	;
		bne.s	?3work			;
	;?make_edge:
		move.w	d0,-(sp)		
		move.b	pltime_f,d0		
		or.b	pl_tm_f_buf,d0		
		move.b	d0,pl_tm_f_buf		
		move.w	(sp)+,d0		
		tst.b	pl_tm_f_buf		
		sne.b	three_timer_flag	
		beq	gameloop
	?3work:
		tst.b	pltime_f		;
		beq.s	?cmp
		addq.w	#01,three_timer
	?cmp:
		cmpi.w	#03*60*60,three_timer	;
		blt	gameloop		;
		clr.l	three_timer_flag	;
		clr.l	resetflg		;
		jmp	$200			;
	?exit:
		rts

?demo:
	tst.w	gameflag
	bne.b	gameend2
	tst.w	waittimer
	beq.b	gameend2
	cmpi.b	#demomd,gmmode
	beq.w	gameloop
*gameend:
	move.b	#logomd,gmmode
	rts
gameend2:
	cmpi.b	#demomd,gmmode
	bne.b	?jump
	move.b	#logomd,gmmode
	tst.w	demoflag
	bpl.b	?jump
	move.b	#enddemomd,gmmode
?jump:
	move.w	#01*60,waittimer	; 01 sec
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
	clr.w	fouttimer
gameloop2:
	move.b	#gameint1_fl,int_flg
	bsr.w	sync

	bsr.w	swbufset

	jsr	action
	jsr	patset
	jsr	actsetchk

	subq.w	#1,fouttimer
	bpl.b	?jump
	move.w	#2,fouttimer
	bsr.w	fadeout1
?jump:
	tst.w	waittimer
	bne.b	gameloop2
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
watercnt:
	cmpi.b	#2-1,stageno
	bne.b	?end
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?plydie
	bsr.w	watercoli
	bsr.w	mizucoli
	bsr.w	watercntsub
?plydie:
	clr.b	waterflag
	moveq	#0,d0
	move.b	sysdirec0,d0
	lsr.w	#1,d0
	add.w	waterposi_m,d0
	move.w	d0,waterposi

	move.w	waterposi,d0
	sub.w	scra_v_posit,d0
	bcc.b	?jump
	tst.w	d0
	bpl.b	?jump
	move.b	#$df,hintposi+1
	move.b	#1,waterflag
*	move.w	waterposi,d0
*	addi.w	#$100,d0
*	sub.w	scra_v_posit,d0
*	bcc.b	?jump0
*	move.b	#$df,hintposi+1
*	clr.b	waterflag
*	rts
*?jump0:
?jump:
	cmpi.w	#$df,d0
	bcs.b	?jump2
	move.w	#$df,d0
?jump2:
	move.b	d0,hintposi+1
?end:
	rts
waterpositbl:
	dc.w	$00b8,$0328,$0900,$0228
watercntsub:
	moveq	#0,d0
	move.b	stageno+1,d0
	add.w	d0,d0
	move.w	watertbl(pc,d0.w),d0
	jsr	watertbl(pc,d0.w)
	moveq	#0,d1
	move.b	waterspeed,d1
	move.w	watermoveposi,d0
	sub.w	waterposi_m,d0
	beq.b	?jump2
	bcc.b	?jump
	neg.w	d1
?jump:
	add.w	d1,waterposi_m
?jump2:
*	btst.b	#2,swdata2+0
*	beq.b	?jump4
*	tst.w	waterposi_m
*	beq.b	?jump4
*	subq.w	#1,waterposi_m
*?jump4:
*	btst.b	#3,swdata2+0
*	beq.b	?jump5
*	cmpi.w	#$800,waterposi_m
*	beq.b	?jump5
*	addq.w	#1,waterposi_m
*?jump5:
	rts
watertbl:
	dc.w	water1chk-watertbl
	dc.w	water2chk-watertbl
	dc.w	water3chk-watertbl
	dc.w	water4chk-watertbl
;------------------------------------------------------
water1chk:
	move.w	scra_h_posit,d0
	move.b	water_flag,d2
	bne.b	water1chk2
	move.w	#$0b8,d1
	cmpi.w	#$0600,d0
	bcs.b	?end
	move.w	#$108,d1
	cmpi.w	#$200,playerwk+yposi
	bcs.b	?jump
	cmpi.w	#$0c00,d0
	bcs.b	?end
	move.w	#$318,d1
	cmpi.w	#$1080,d0
	bcs.b	?end
	move.b	#$80,switchflag+05
	move.w	#$5c8,d1
	cmpi.w	#$1380,d0
	bcs.b	?end
	move.w	#$3a8,d1
	cmp.w	waterposi_m,d1
	bne.b	?end
	move.b	#1,water_flag
?end:
	move.w	d1,watermoveposi
	rts
?jump:
*	move.w	#$108,d1
	cmpi.w	#$0c80,d0
	bcs.b	?end
	move.w	#$0e8,d1
	cmpi.w	#$1500,d0
	bcs.b	?end
	move.w	#$108,d1
	bra.b	?end
water1chk2:
	subq.b	#1,d2
	bne.b	water1chk3
	cmpi.w	#$2e0,playerwk+yposi
	bcc.b	?end
	move.w	#$3a8,d1
	cmpi.w	#$1300,d0
	bcs.b	?jump
	move.w	#$108,d1
	move.b	#2,water_flag
?jump:
	move.w	d1,watermoveposi
?end:
water1chk3:
	rts
;------------------------------------------------------
water2chk:
	move.w	scra_h_posit,d0
	move.w	#$328,d1
	cmpi.w	#$0500,d0
	bcs.b	?end
	move.w	#$3c8,d1
	cmpi.w	#$0b00,d0
	bcs.b	?end
	move.w	#$428,d1
?end:
	move.w	d1,watermoveposi
	rts
;------------------------------------------------------
water3chk:
	move.w	scra_h_posit,d0
	move.b	water_flag,d2
	bne.b	water3chk2
	move.w	#$900,d1
	cmpi.w	#$0600,d0
	bcs.b	?end
	cmpi.w	#$3c0,playerwk+yposi
	bcs.b	?end
	cmpi.w	#$600,playerwk+yposi
	bcc.b	?end
	move.w	#$4c8,d1
	move.b	#$4b,mapwka+02*128+06
	move.b	#1,water_flag
	move.w	#$b7,d0
	bsr.w	soundset
?end:
	move.w	d1,watermoveposi
	move.w	d1,waterposi_m
	rts
water3chk2:
	subq.b	#1,d2
	bne.b	water3chk3
	move.w	#$4c8,d1
	cmpi.w	#$0770,d0
	bcs.b	?end
	move.w	#$308,d1
	cmpi.w	#$1400,d0
	bcs.b	?end
	cmpi.w	#$508,watermoveposi
	beq.b	?jump
	cmpi.w	#$600,playerwk+yposi
	bcc.b	?jump
	cmpi.w	#$280,playerwk+yposi
	bcc.b	?end
?jump:
	move.w	#$508,d1
	move.w	d1,waterposi_m
	cmpi.w	#$1770,d0
	bcs.b	?end
	move.b	#2,water_flag
?end:
	move.w	d1,watermoveposi
	rts
water3chk3:
	subq.b	#1,d2
	bne.b	water3chk4
	move.w	#$508,d1
*	cmpi.w	#$520,playerwk+yposi
*	bcc.b	?end
	cmpi.w	#$1860,d0		*$1900
	bcs.b	?end
	move.w	#$188,d1
	cmpi.w	#$1af0,d0
	bcc.b	?jump
	cmp.w	waterposi_m,d1
	bne.b	?end
?jump:
	move.b	#3,water_flag
?end:
	move.w	d1,watermoveposi
	rts
water3chk4:
	subq.b	#1,d2
	bne.b	water3chk5
	move.w	#$188,d1
	cmpi.w	#$1af0,d0
	bcs.b	?end
	move.w	#$900,d1
	cmpi.w	#$1bc0,d0
	bcs.b	?end
	move.b	#4,water_flag
	move.w	#$608,watermoveposi
	move.w	#$7c0,waterposi_m
	move.b	#$01,switchflag+08
	rts
?end:
	move.w	d1,watermoveposi
	move.w	d1,waterposi_m
	rts
water3chk5:
	cmpi.w	#$1e00,d0
	bcs.b	?end
	move.w	#$128,watermoveposi
?end:
	rts
;------------------------------------------------------
water4chk:
	move.w	#$228,d1
	cmpi.w	#$0f00,scra_h_posit
	bcs.b	?end
	move.w	#$4c8,d1
?end:
	move.w	d1,watermoveposi
	rts
;------------------------------------------------------
watercoli:
	tst.w	editmode
	bne.w	?end
	lea	watercolitbl+8,a2
	moveq	#0,d0
	move.b	stageno+1,d0
	lsl.w	#3,d0
	adda.w	d0,a2
	moveq	#1-1,d1
	tst.b	stageno+1
	bne.b	?jump
	moveq	#2-1,d1
	subq.w	#8,a2
?jump:
	lea	playerwk,a1
?loop:
	move.w	xposi(a1),d0
	cmp.w	(a2),d0
	bcs.w	?jump2
	cmp.w	4(a2),d0
	bcc.w	?jump2
	move.w	yposi(a1),d2
	cmp.w	2(a2),d2
	bcs.b	?jump2
	cmp.w	6(a2),d2
	bcc.b	?jump2

	move.b	systemtimer+3,d0
	andi.b	#$3f,d0
	bne.b	?jump02
	move.w	#$d0,d0
	jsr	soundset
?jump02:
	tst.b	waterstop
	bne.w	?end
	cmpi.b	#word*2,r_no0(a1)
	bcc.b	?jump3
	move.b	#1,watercoliflag
	subi.w	#$80,d0
	cmp.w	(a2),d0
	bcc.b	?jump01
	moveq	#2,d0
	cmpi.b	#1,stageno+1
	bne.b	?jump00
	neg.w	d0
?jump00:
	add.w	d0,yposi(a1)
?jump01:
	addi.w	#$004,xposi(a1)
	move.w	#$400,xspeed(a1)
	move.w	#$000,yspeed(a1)
	move.b	#15,mstno(a1)
	bset.b	#cd_jump,cddat(a1)

	btst.b	#0,swdata+0
	beq.b	?jump0
	subq.w	#1,yposi(a1)
?jump0:
	btst.b	#1,swdata+0
	beq.b	?jump1
	addq.w	#1,yposi(a1)
?jump1:
	rts
?jump2:
	addq.w	#8,a2
	dbra	d1,?loop
	tst.b	watercoliflag
	beq.b	?end
	move.b	#00,mstno(a1)
?jump3:
	clr.b	watercoliflag
?end:
	rts

watercolitbl:
	dc.w	$0a80,$0300,$0c10,$0380	;stage 1	b00
	dc.w	$0f80,$0100,$1410,$0180	;stage 1	1000

	dc.w	$0460,$0400,$0710,$0480	;stage 2	4c0

	dc.w	$0a20,$0600,$1610,$06e0	;stage 3	aa0

	dc.w	$0c80,$0600,$13d0,$0680	;stage 4	d00
;------------------------------------------------------
mizucoli:
	lea	playerwk,a1
	btst.b	#cd_walk,cddat(a1)
	bne.b	?end
	move.w	yposi(a1),d0
	lsr.w	#1,d0
	andi.w	#$0380,d0
	move.b	xposi(a1),d1
	andi.w	#$007f,d1
	add.w	d1,d0
	lea	mapwka,a2
	move.b	(a2,d0.w),d0
	lea	mizutbl+7(pc),a2
	moveq	#7-1,d1
?loop:
	cmp.b	-(a2),d0
	dbeq	d1,?loop
	beq.b	?jump
?end:
	tst.b	mizuflag
	beq.b	?end2
	move.w	#05,falltimer(a1)
	clr.b	mizuflag
?end2:
	rts
?jump:
	cmpi.w	#3,d1
	bcc.b	?jump2
	nop
?jump2:
	bclr.b	#cd_right,cddat(a1)
	move.b	mizuflagtbl(pc,d1.w),d0
	move.b	d0,mspeed(a1)
	bpl.b	?jump3
	bset.b	#cd_left,cddat(a1)
?jump3:
	clr.b	mspeed+1(a1)
	move.b	#27,mstno(a1)
	move.b	#1,mizuflag
	move.b	systemtimer+3,d0
	andi.b	#$1f,d0			*$3f,d0
	bne.b	?jump4
	move.w	#$d0,d0
	jsr	soundset
?jump4:
	rts
mizuflagtbl:
	dc.b	$0a,$f5,$0a,$f6,$f5,$f4,$0b
*	dc.b	$06,$f9,$06,$fa,$f9,$f8,$07
*	dc.b	$06,$f9,$f9,$06,$fa,$f9,$f8,$07
mizutbl:
	dc.b	$02,$07
	dc.b	$03,$4c,$4b,$08,$04
*	dc.b	$02,$07,$4d
*	dc.b	$03,$4c,$4b,$08,$04

;------------------------------------------------------------------------------
swbuffer	equ	$80000
swbufset:
	tst.w	demoflag
	bne.b	replay
*	cmpi.b	#demomd,gmmode
*	beq.b	replay
	rts
	lea	swbuffer,a1
	move.w	swbufcnt,d0
	adda.w	d0,a1

	move.b	swdata1,d0
	cmp.b	(a1),d0
	bne.b	?jump
	addq.b	#1,1(a1)
	cmp.b	#$ff,1(a1)
	beq.b	?jump
	rts
?jump:
	move.b	d0,2(a1)
	move.b	#0,3(a1)
	addq.w	#2,swbufcnt
	andi.w	#$3ff,swbufcnt
	rts
;------------------------------------------------------------------------------
replay:
	tst.b	swdata1+0
	bpl.b	?jump
	tst.w	demoflag
	bmi.b	?jump
	move.b	#advamd,gmmode
?jump:
*	lea	swbuffer,a1
*	lea	swbufdat,a1
	lea	replaytbl,a1
	moveq	#0,d0
	move.b	stageno,d0
	cmpi.b	#spgamemd,gmmode
	bne.b	?jump0
	moveq	#6,d0
?jump0:
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a1

	tst.w	demoflag
	bpl.b	?jump1
	lea	replaytbl2,a1
	move.w	enddemono,d0
	subq.w	#1,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a1
?jump1:
	move.w	swbufcnt,d0
	adda.w	d0,a1
	move.b	(a1),d0
	lea	swdata1,a0
	move.b	d0,d1
	move.b	(a0),d2			; switch data read (old)
	eor.b	d2,d0
	move.b	d1,(a0)+		; switch data set
	and.b	d1,d0
	move.b	d0,(a0)+		; switch data set (edge)

	subq.b	#1,replaycnt
	bcc.b	?jump2
	move.b	3(a1),replaycnt
	addq.w	#2,swbufcnt
?jump2:
	rts
replaytbl:
	dc.l	zone0demo
	dc.l	zone0demo
	dc.l	zone1demo
	dc.l	zone1demo
	dc.l	zone2demo
	dc.l	zone2demo
	dc.l	zone6demo
	dc.l	zone6demo

*	dc.l	swbuffer
replaytbl2:
	dc.l	end0demo
	dc.l	end1demo
	dc.l	end2demo
	dc.l	end3demo
	dc.l	end4demo
	dc.l	end5demo
	dc.l	end6demo
	dc.l	end7demo

;------------------------------------------------------------------------------
swbufdat:
	dc.w	$008B,$0837,$0042,$085C,$006A,$085F,$002F,$082C
	dc.w	$0021,$0803,$2830,$0808,$002E,$0815,$000F,$0846
	dc.w	$001A,$08FF,$08CA,$0000,$0000,$0000,$0000,$0000

;------------------------------------------------------------------------------
scdset:
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#2,d0
	move.l	scdsettbl(pc,d0.w),scdadr
	rts
scdsettbl:
	dc.l	zone1scd
	dc.l	zone2scd
	dc.l	zone3scd
	dc.l	zone4scd
	dc.l	zone5scd
	dc.l	zone6scd
;------------------------------------------------------------------------------
sysdirec	equ	0
sysdirspd	equ	2
sysdirinit:
	lea	sysdirflag,a1
	lea	sysdirinittbl,a2
	moveq	#16*2+1-1,d1
?loop:
	move.w	(a2)+,(a1)+
	dbra	d1,?loop
	rts
sysdirinittbl:
	dc.b	%00000000,%01111100
	dc.w	$0080,$0000,$0080,$0000,$0080,$0000,$0080,$0000
	dc.w	$0080,$0000,$0080,$0000,$0080,$0000,$0080,$0000
	dc.w	$0080,$0000,$50f0,$011e,$2080,$00b4,$3080,$010e
	dc.w	$5080,$01c2,$7080,$0276,$0080,$0000,$0080,$0000

*SD:FFFE80  9712  0062  7D60  FF44   1FCA  00B2  2F6F  010B   ...b}`.D.J.2/o..
*SD:FFFE90  4EB9  01BD  6E03  026F   0BAE  006A  0BAE  006A   N9.=n..o...j...j

*SD:FFFE80  9772  0060  7CA2  FF42   207E  00B4  307D  010E   .r.`|".B ~.40}..
*SD:FFFE90  507B  01C2  7079  0276   0C1A  006C  0C1A  006C   P{.Bpy.v...l...l
sysdircnt:
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?end
	lea	sysdirflag,a1
	lea	sysdirtbl,a2
	move.w	(a1)+,d3
	moveq	#16-1,d1
?loop:
	move.w	(a2)+,d2
	move.w	(a2)+,d4
	btst.l	d1,d3
	bne.b	?jump
	move.w	sysdirspd(a1),d0
	add.w	d2,d0
	move.w	d0,sysdirspd(a1)
	add.w	d0,sysdirec(a1)
	cmp.b	sysdirec(a1),d4
	bhi.b	?jump2
	bset.l	d1,d3
	bra.b	?jump2
?jump:
	move.w	sysdirspd(a1),d0
	sub.w	d2,d0
	move.w	d0,sysdirspd(a1)
	add.w	d0,sysdirec(a1)
	cmp.b	sysdirec(a1),d4
	bls.b	?jump2
	bclr.l	d1,d3
?jump2:
	addq.w	#4,a1
	dbra	d1,?loop
	move.w	d3,sysdirflag
?end:
	rts
sysdirtbl:
	dc.w	$0002,$0020/2		* 0:yuka
	dc.w	$0002,$0030/2		* 1:yuka
	dc.w	$0002,$0040/2		* 2:yuka & dai2
	dc.w	$0002,$0060/2		* 3:yuka
	dc.w	$0004,$0040/2		* 4:ochi
	dc.w	$0008,$0010/2		* 5:fblock
	dc.w	$0008,$0080/2		* 6:buranko & shima
	dc.w	$0004,$0080/2		* 7:dai2
	dc.w	$0002,$00a0/2		* 8:pedal
	dc.w	$0002,$00a0/2		* 9:pedal
	dc.w	$0002,$0040/2		*10:dai2
	dc.w	$0003,$0060/2		*11:dai2
	dc.w	$0005,$00a0/2		*12:dai2
	dc.w	$0007,$00e0/2		*13:dai2
	dc.w	$0002,$0020/2		*14:
	dc.w	$0002,$0020/2		*15:

;------------------------------------------------------------------------------
syspatchg:
*toge hashi
	subq.b	#1,sys_pattim
	bpl.b	?jump
	move.b	#12-1,sys_pattim
	subq.b	#1,sys_patno
	andi.b	#7,sys_patno
?jump:
*ring
	subq.b	#1,sys_pattim2
	bpl.b	?jump2
	move.b	#8-1,sys_pattim2
	addq.b	#1,sys_patno2
	andi.b	#3,sys_patno2
?jump2:
*signal
	subq.b	#1,sys_pattim3
	bpl.b	?jump3
	move.b	#8-1,sys_pattim3
	addq.b	#1,sys_patno3
	cmpi.b	#6,sys_patno3
	bcs.b	?jump3
	move.b	#0,sys_patno3
?jump3:
*flyring
	tst.b	sys_pattim4
	beq.b	?jump4
	moveq	#0,d0
	move.b	sys_pattim4,d0
	add.w	sys_ringtimer,d0
	move.w	d0,sys_ringtimer
	rol.w	#7,d0
	andi.w	#3,d0
	move.b	d0,sys_patno4
	subq.b	#1,sys_pattim4
?jump4:
	rts
;------------------------------------------------------------------------------
clearcheck:
	tst.w	editmode
	bne.w	?jump2
	cmpi.b	#2,stageno+1
	beq.b	?jump2
?jump:
	move.w	scra_h_posit,d0
	move.w	scralim_right,d1
	subi.w	#$100,d1
	cmp.w	d1,d0
	blt.b	?jump2
	tst.b	pltime_f
	beq.b	?jump2
	cmp.w	scralim_left,d1
	beq.b	?jump2
	move.w	d1,scralim_left
	moveq	#18,d0
	bra.w	divdevset2
?jump2:
	rts
;------------------------------------------------------------------------------
zone0demo:
	dc.b	$00,$4A,$08,$61,$28,$0B,$08,$47,$28,$07,$08,$3B,$28,$08,$08,$D1
	dc.b	$28,$10,$08,$0A,$00,$0E,$20,$12,$28,$04,$08,$1F,$00,$0B,$06,$05
	dc.b	$04,$05,$00,$04,$20,$0B,$28,$0E,$08,$20,$00,$05,$20,$02,$28,$12
	dc.b	$08,$0F,$00,$0F,$08,$0B,$00,$00,$20,$0E,$28,$04,$08,$0B,$00,$1A
	dc.b	$08,$0C,$00,$06,$20,$12,$28,$07,$08,$77,$28,$00,$20,$0C,$24,$04
	dc.b	$20,$07,$28,$06,$08,$04,$00,$0F,$08,$39,$00,$11,$08,$0D,$28,$0A
	dc.b	$08,$50,$28,$0F,$08,$05,$00,$14,$08,$FF,$08,$56,$00,$FF,$00,$3F
	dc.b	$08,$00,$28,$0E,$08,$17,$00,$17,$08,$05,$00,$00,$00,$00,$00,$00

zone1demo:
	dc.b	$00,$09,$08,$78,$00,$06,$08,$06,$00,$03,$20,$05,$28,$11,$08,$0D
	dc.b	$00,$2B,$08,$02,$29,$07,$09,$02,$00,$07,$05,$0F,$00,$08,$08,$0D
	dc.b	$28,$07,$08,$0B,$00,$28,$08,$00,$09,$02,$29,$02,$28,$04,$08,$12
	dc.b	$00,$09,$08,$00,$29,$02,$28,$04,$08,$09,$00,$0F,$08,$0C,$00,$0E
	dc.b	$09,$00,$29,$08,$09,$02,$08,$18,$00,$09,$28,$00,$29,$0A,$09,$12
	dc.b	$08,$00,$00,$18,$29,$10,$09,$10,$08,$03,$00,$2F,$05,$06,$00,$09
	dc.b	$08,$00,$09,$01,$29,$12,$09,$00,$08,$05,$00,$24,$08,$00,$09,$00
	dc.b	$29,$09,$28,$06,$08,$0A,$00,$2A,$08,$1B,$00,$17,$04,$05,$00,$0C
	dc.b	$08,$20,$00,$04,$20,$03,$00,$0E,$09,$04,$01,$00,$00,$1E,$08,$05
	dc.b	$00,$01,$20,$06,$29,$01,$05,$07,$00,$13,$08,$05,$00,$15,$20,$01
	dc.b	$28,$02,$29,$04,$09,$01,$08,$00,$00,$07,$08,$0B,$00,$19,$08,$0B
	dc.b	$28,$06,$08,$05,$00,$12,$08,$11,$00,$0C,$20,$02,$28,$04,$08,$04
	dc.b	$00,$15,$08,$0C,$00,$14,$20,$04,$28,$00,$08,$02,$00,$18,$08,$03
	dc.b	$00,$2C,$20,$02,$28,$07,$08,$04,$00,$24,$06,$48,$04,$47,$00,$0A
	dc.b	$04,$07,$00,$14,$04,$44,$05,$00,$04,$00,$00,$15,$08,$15,$0A,$01
	dc.b	$00,$08,$04,$02,$05,$14,$00,$01,$05,$01,$25,$0D,$05,$1B,$00,$07
	dc.b	$08,$23,$09,$00,$00,$07,$05,$22,$25,$0B,$05,$52,$00,$06,$08,$26
	dc.b	$09,$01,$01,$00,$00,$00,$01,$00,$05,$17,$25,$08,$05,$1A,$00,$0C
	dc.b	$08,$06,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

zone2demo:
	dc.b	$00,$11,$08,$37,$28,$04,$08,$0A,$00,$12,$08,$0B,$00,$1F,$08,$1B
	dc.b	$00,$09,$08,$20,$00,$14,$04,$16,$24,$00,$20,$0F,$00,$13,$04,$17
	dc.b	$06,$04,$02,$00,$00,$24,$08,$0D,$00,$46,$08,$77,$00,$60,$08,$17
	dc.b	$00,$16,$04,$03,$00,$22,$08,$19,$28,$02,$20,$01,$00,$26,$20,$09
	dc.b	$00,$3A,$20,$23,$00,$03,$08,$01,$00,$29,$04,$13,$00,$19,$04,$1B
	dc.b	$00,$91,$08,$21,$00,$19,$04,$04,$00,$67,$04,$23,$00,$0A,$08,$05
	dc.b	$00,$87,$08,$21,$00,$2C,$08,$27,$00,$0F,$08,$35,$28,$08,$08,$45
	dc.b	$28,$09,$08,$31,$00,$99,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

zone6demo:
	dc.b	$00,$26,$04,$05,$00,$2A,$08,$1B,$00,$06,$04,$09,$00,$06,$20,$01
	dc.b	$28,$01,$29,$02,$09,$00,$08,$08,$00,$06,$08,$07,$00,$49,$08,$0B
	dc.b	$00,$02,$20,$03,$00,$0D,$08,$1D,$00,$13,$08,$06,$00,$21,$08,$21
	dc.b	$00,$06,$08,$36,$00,$1E,$08,$1A,$00,$06,$20,$00,$28,$04,$08,$19
	dc.b	$00,$04,$04,$11,$00,$1F,$04,$0D,$00,$0C,$04,$1E,$05,$01,$04,$00
	dc.b	$00,$09,$08,$0C,$00,$06,$04,$05,$05,$01,$04,$87,$24,$07,$04,$04
	dc.b	$00,$04,$08,$0D,$09,$14,$08,$04,$00,$03,$04,$17,$24,$13,$04,$0A
	dc.b	$00,$04,$09,$09,$08,$02,$00,$06,$04,$18,$24,$0B,$20,$04,$00,$02
	dc.b	$04,$2E,$05,$01,$04,$00,$00,$13,$20,$14,$00,$04,$08,$19,$00,$10
	dc.b	$20,$1D,$24,$07,$04,$0E,$00,$0B,$20,$1B,$24,$05,$04,$17,$24,$00
	dc.b	$20,$18,$24,$05,$04,$0B,$00,$08,$20,$1F,$24,$01,$04,$08,$00,$0B
	dc.b	$20,$12,$28,$07,$29,$0C,$20,$00,$04,$18,$00,$1A,$08,$00,$09,$07
	dc.b	$08,$09,$09,$31,$08,$00,$00,$07,$20,$08,$24,$15,$04,$08,$00,$27
	dc.b	$20,$09,$24,$12,$04,$0E,$24,$0E,$04,$0A,$00,$09,$08,$16,$28,$00
	dc.b	$20,$0F,$28,$04,$29,$1B,$09,$05,$29,$0C,$09,$00,$08,$07,$00,$A0
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
	end


;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
	comment				@
changeblockset:
	cmpi.b	#3-1,stageno
	beq.b	?zone3
	cmpi.b	#6-1,stageno
	beq.b	?zone6
	cmpi.b	#7-1,stageno
	beq.b	?zone7
	tst.b	stageno
	bne.b	?end
?zone1:
?zone7:
	lea	blockwk+$190*8,a1
	lea	changeblk1,a0
	move.w	#$27*8/2-1,d1
?zone1loop:
	move.w	(a0)+,(a1)+
	dbra	d1,?zone1loop
?end:
	rts
?zone3:
	lea	blockwk+$168*8,a1	*($300-12)*8,a1
	lea	changeblk3,a0
	move.w	#12*8/2-1,d1
?zone3loop:
	move.w	(a0)+,(a1)+
	dbra	d1,?zone3loop
	rts
?zone6:
	lea	blockwk+$254*8,a1	*($300-06)*8,a1
	lea	changeblk6,a0
	move.w	#6*8/2-1,d1
?zone6loop:
	move.w	(a0)+,(a1)+
	dbra	d1,?zone6loop
	rts

changeblk1:
c	defl	$03a0
	dc.w	$4001+c,$4002+c,$4003+c,$4004+c	; $0000
	dc.w	$4005+c,$4006+c,$4007+c,$4008+c	; $0001
	dc.w	$4009+c,$400a+c,$400b+c,$400c+c	; $0002
	dc.w	$400d+c,$400e+c,$400f+c,$4010+c	; $0003
	dc.w	$4011+c,$4012+c,$4013+c,$4014+c	; $0004
	dc.w	$4015+c,$4016+c,$4017+c,$4018+c	; $0005
	dc.w	$4019+c,$401a+c,$401b+c,$401c+c	; $0006
	dc.w	$401d+c,$401e+c,$401f+c,$4020+c	; $0007
	dc.w	$4021+c,$4022+c,$4023+c,$4024+c	; $0008
	dc.w	$6000+c,$6000+c,$6000+c,$6000+c	; $0009
	dc.w	$6000+c,$6000+c,$6000+c,$6000+c	; $000a

c	defl	$0340
	dc.w	$000000,$000000,$6000+c,$6004+c	; $0000
	dc.w	$000000,$000000,$6008+c,$600c+c	; $0001
	dc.w	$6001+c,$6005+c,$6002+c,$6006+c	; $0002
	dc.w	$6009+c,$600d+c,$600a+c,$600e+c	; $0003
	dc.w	$6003+c,$6007+c,$004358,$004359	; $0004
	dc.w	$600b+c,$600f+c,$00435a,$00435b	; $0005

c	defl	$0380
	dc.w	$6000+c,$6004+c,$6001+c,$6005+c	; $0000
	dc.w	$6008+c,$600c+c,$6009+c,$600d+c	; $0001
	dc.w	$6002+c,$6006+c,$6003+c,$6007+c	; $0002
	dc.w	$600a+c,$600e+c,$600b+c,$600f+c	; $0003

c	defl	$0390
	dc.w	$6000+c,$6004+c,$6001+c,$6005+c	; $0000
	dc.w	$6008+c,$600c+c,$6009+c,$600d+c	; $0001
	dc.w	$6002+c,$6006+c,$6003+c,$6007+c	; $0002
	dc.w	$600a+c,$600e+c,$600b+c,$600f+c	; $0003

c	defl	$4378		*$c7b8
	dc.w	$0000+c,$0001+c,$0002+c,$0003+c	; $000a
	dc.w	$0004+c,$0005+c,$0006+c,$0007+c	; $000b

c	defl	$035c-1		*$079c-1
	dc.w	$2001+c,$2002+c,$2003+c,$2004+c	; $0000
	dc.w	$2005+c,$2006+c,$2007+c,$2008+c	; $0001
	dc.w	$2009+c,$200a+c,$200b+c,$200c+c	; $0002
	dc.w	$200d+c,$200e+c,$200f+c,$2010+c	; $0003

c	defl	$035c-1		*$07ac-17
	dc.w	$000000,$000000,$6011+c,$6012+c	; $0004
	dc.w	$000000,$000000,$6013+c,$000000	; $0005
	dc.w	$6014+c,$6015+c,$6016+c,$6017+c	; $0006
	dc.w	$6018+c,$000000,$6019+c,$000000	; $0007
	dc.w	$601a+c,$601b+c,$004358,$004359	; $0008
	dc.w	$601c+c,$000000,$00435a,$00435b	; $0009

c	defl	$c378		*$c7b8
	dc.w	$0000+c,$0001+c,$0002+c,$0003+c	; $000a
	dc.w	$0004+c,$0005+c,$0006+c,$0007+c	; $000b

changeblk3:
c	defl	$62d2
d	defl	$02f2
	dc.w	$004238,$004234,$6000+d,$6003+d	; $0000
	dc.w	$6001+d,$6004+d,$6002+d,$6005+d	; $0001
	dc.w	$8000+c,$8004+c,$8001+c,$8005+c	; $0000
	dc.w	$8008+c,$800c+c,$8009+c,$800d+c	; $0001
	dc.w	$8002+c,$8006+c,$8003+c,$8007+c	; $0002
	dc.w	$800a+c,$800e+c,$800b+c,$800f+c	; $0003
	dc.w	$8010+c,$8012+c,$8011+c,$8013+c	; $0004
	dc.w	$8014+c,$8016+c,$8015+c,$8017+c	; $0005
	dc.w	$0018+c,$001c+c,$0019+c,$001d+c	; $0006
	dc.w	$081c+c,$0818+c,$081d+c,$0819+c	; $0007
	dc.w	$001a+c,$001e+c,$001b+c,$001f+c	; $0008
	dc.w	$081e+c,$081a+c,$081f+c,$081b+c	; $0009

changeblk6:
c	defl	$6448
	dc.w	$0000+c,$0001+c,$0002+c,$0003+c	; $0000
	dc.w	$0004+c,$0005+c,$0006+c,$0007+c	; $0001
	dc.w	$0008+c,$0009+c,$000a+c,$000b+c	; $0002
	dc.w	$000c+c,$000d+c,$000e+c,$000f+c	; $0003
	dc.w	$0010+c,$0011+c,$0012+c,$0013+c	; $0004
	dc.w	$0014+c,$0015+c,$0016+c,$0017+c	; $0005
					@
;------------------------------------------------------------------------------
zscrtestmv:
	rts
	btst.b	#0,swdata1+0
	beq.b	?jump4
	tst.b	hintposi+1
	beq.b	?jump4
	subq.b	#1,hintposi+1
?jump4:
	btst.b	#1,swdata1+0
	beq.b	?jump5
	cmpi.b	#$df,hintposi+1
	beq.b	?jump5
	addq.b	#1,hintposi+1
?jump5:
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
	comment				@
numactset2:
	lea	numacttbl2,a0
	lea	actwk10,a1
	move.w	#$0c-1,d1
?loop:
	move.b	#act04_act,(a1)
	move.w	(a0)+,hposi(a1)
	move.w	(a0)+,vposi(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
	rts
numacttbl2:
	dc.w	$158,$148,$160,$148
	dc.w	$168,$148,$170,$148

	dc.w	$180,$148,$188,$148
	dc.w	$190,$148,$198,$148

	dc.w	$158,$098,$160,$098
	dc.w	$168,$098,$170,$098

;------------------------------------------------------------------------------
numactset:
	lea	numacttbl,a0
	lea	actwk0a,a1
	move.w	#$34-1,d1
?loop:
	move.b	#act04_act,(a1)
	move.w	(a0)+,hposi(a1)
	move.w	(a0)+,vposi(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
	rts
numacttbl:
	dc.w	$158,$090,$160,$090
	dc.w	$168,$090,$170,$090

	dc.w	$180,$090,$188,$090
	dc.w	$190,$090,$198,$090

	dc.w	$158,$0a0,$160,$0a0
	dc.w	$168,$0a0,$170,$0a0

	dc.w	$180,$0a0,$188,$0a0
	dc.w	$190,$0a0,$198,$0a0

	dc.w	$158,$0a8,$160,$0a8
	dc.w	$168,$0a8,$170,$0a8

	dc.w	$180,$0a8,$188,$0a8
	dc.w	$190,$0a8,$198,$0a8

	dc.w	$158,$0b0,$160,$0b0
	dc.w	$168,$0b0,$170,$0b0

	dc.w	$180,$0b0,$188,$0b0
	dc.w	$190,$0b0,$198,$0b0

	dc.w	$158,$0b8,$160,$0b8
	dc.w	$168,$0b8,$170,$0b8

	dc.w	$180,$0b8,$188,$0b8
	dc.w	$190,$0b8,$198,$0b8


	dc.w	$100,$098,$108,$098
	dc.w	$110,$098,$118,$098

	dc.w	$128,$098,$130,$098
	dc.w	$138,$098,$140,$098

	dc.w	$128,$0a8,$130,$0a8
	dc.w	$138,$0a8,$140,$0a8


*	dc.w	$108,$0b0,$110,$0b0
*	dc.w	$128,$0b0,$130,$0b0

*	dc.w	$138,$0a8,$140,$0a8
*	dc.w	$138,$098,$140,$098

*	dc.w	$128,$090,$130,$090
*	dc.w	$108,$090,$110,$090

*	dc.w	$0f8,$098,$10a,$098
*	dc.w	$0f8,$0a8,$100,$0a8

*	dc.w	$118,$0a0,$120,$0a0

*	dc.w	$150,$0a0,$158,$0a0

					@
	comment				@
testactset:
	lea	testacttbl,a0
*	lea	testacttbl2,a0
	lea	actwk30,a1
	move.w	#80-1,d1
	move.w	#40-1,d1
	move.w	#48-1,d1
?loop:
	move.b	#act06_act,(a1)
	move.w	(a0)+,xposi(a1)
	move.w	(a0)+,yposi(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
	rts
testacttbl:
	dc.w	-$90,-$70,-$70,-$70,-$50,-$70,-$30,-$70,-$10,-$70
	dc.w	$010,-$70,$030,-$70,$050,-$70,$070,-$70,$090,-$70
	dc.w	-$90,-$50,$090,-$50
	dc.w	-$90,-$30,$090,-$30
	dc.w	-$90,-$10,$090,-$10

	dc.w	-$90,$010,$090,$010
	dc.w	-$90,$030,$090,$030
	dc.w	-$90,$050,$090,$050
	dc.w	-$90,$070,-$70,$070,-$50,$070,-$30,$070,-$10,$070
	dc.w	$010,$070,$030,$070,$050,$070,$070,$070,$090,$070

	dc.w	-$50,-$50,-$50,-$30,-$50,-$10,-$30,-$10
	dc.w	$050,$010,$050,$030,$050,$050,$030,$010

	dc.w	-$b0,-$10,-$d0,-$10,-$f0,-$10,-$110,-$10
	dc.w	$0b0,$010,$0d0,$010,$0f0,$010,$110,$010



	dc.w	-$90,-$70,-$70,-$70,-$50,-$70,-$30,-$70,-$10,-$70
	dc.w	$010,-$70,$030,-$70,$050,-$70,$070,-$70,$090,-$70
	dc.w	-$90,-$50,-$70,-$50,-$50,-$50,-$30,-$50,-$10,-$50
	dc.w	$010,-$50,$030,-$50,$050,-$50,$070,-$50,$090,-$50
	dc.w	-$90,-$30,-$70,-$30,-$50,-$30,-$30,-$30,-$10,-$30
	dc.w	$010,-$30,$030,-$30,$050,-$30,$070,-$30,$090,-$30
	dc.w	-$90,-$10,-$70,-$10,-$50,-$10,-$30,-$10,-$10,-$10
	dc.w	$010,-$10,$030,-$10,$050,-$10,$070,-$10,$090,-$10

	dc.w	-$90,$010,-$70,$010,-$50,$010,-$30,$010,-$10,$010
	dc.w	$010,$010,$030,$010,$050,$010,$070,$010,$090,$010
	dc.w	-$90,$030,-$70,$030,-$50,$030,-$30,$030,-$10,$030
	dc.w	$010,$030,$030,$030,$050,$030,$070,$030,$090,$030
	dc.w	-$90,$050,-$70,$050,-$50,$050,-$30,$050,-$10,$050
	dc.w	$010,$050,$030,$050,$050,$050,$070,$050,$090,$050
	dc.w	-$90,$070,-$70,$070,-$50,$070,-$30,$070,-$10,$070
	dc.w	$010,$070,$030,$070,$050,$070,$070,$070,$090,$070


*	dc.w	-$90,$020,-$70,$020,-$50,$020,-$30,$020,-$10,$020
*	dc.w	$010,$020,$030,$020,$050,$020,$070,$020,$090,$020
testacttbl2:
	dc.w	-$0a0,$0020,-$080,$0020,-$060,$0020,-$040,$0020
	dc.w	-$020,$0020,-$000,$0020,$0020,$0020,$0040,$0020
	dc.w	$0060,$0020,$0080,$0020,$00a0,$0020
	dc.w	-$040,-$040,$0040,-$040,-$040,$0040,$0040,$0040
	dc.w	$0000,-$060

					@
*	end

;------------------------------------------------------------------------------
	comment				@
windowset:
	lea	windowwk,a0
	move.w	windowcnt,d2
	move.w	#$91*256,d3
	move.w	#256-1,d7
?loop:
	move.w	d2,d0
	bsr.w	sinset
	asr.w	#4,d0
	bpl.b	?jump
	moveq	#0,d0
?jump:
	andi.w	#$1f,d0
	move.b	d0,d3
	move.w	d3,(a0)+
	addq.w	#2,d2
	dbra	d7,?loop
	addq.w	#2,windowcnt
	rts
					@
	comment				@
testmapset:
	cmpi.b	#6,stageno
	bne.b	?end
	bsr.w	?sub2
	lea	$ff0900,a1
	bsr.b	?sub
	lea	$ff3380,a1
?sub:
	lea	?tbl,a0
	move.w	#32-1,d1
?loop:
	move.w	(a0)+,(a1)+
	dbra	d1,?loop
?end:
	rts
?sub2:
	lea	$ff0000,a1
	lea	?tbl2,a0
	move.w	#12-1,d1
?loop2:
	move.w	(a0)+,d0
	ori.w	#$2000,(a1,d0.w)
	dbra	d1,?loop2
	rts
?tbl:
	dc.w	$2024,$2808,$2808,$2808,$207B,$0000,$0000,$0000
	dc.w	$2024,$2808,$207b,$0000,$0000,$0000,$0000,$0000
*	dc.w	$3024,$3008,$3008,$3008,$307B,$0000,$0000,$0000
*	dc.w	$3024,$3808,$307b,$0000,$0000,$0000,$0000,$0000

	dc.w	$30c7,$30c7,$30c7,$30c7,$30c7,$0000,$0000,$0000
	dc.w	$3024,$3808,$307b,$0000,$0000,$0000,$0000,$0000
?tbl2:
	dc.w	$517e,$519e,$51be
	dc.w	$5360,$5362,$5364
	dc.w	$5380,$5382,$5384
	dc.w	$53a0,$53a2,$53a4
					@
;------------------------------------------------------------------------------
asciiset:
	rts
	svram	$4f0*$20
	lea	ascii,a0
	move.w	#$0a*$20/2-1,d1
	bsr.b	?loop
	lea	ascii,a0
	adda.w	#$11*$20,a0
	move.w	#$06*$20/2-1,d1
?loop:
	move.w	(a0)+,vdp_data
	dbra	d1,?loop
	rts

	moveq	#0,d0
	move.b	(a0)+,d0
	ror.w	#1,d0
	lsr.b	#3,d0
	rol.w	#1,d0
	move.b	asciitbl(pc,d0.w),d2
	lsl.w	#8,d2
	moveq	#0,d0
	move.b	(a0)+,d0
	ror.w	#1,d0
	lsr.b	#3,d0
	rol.w	#1,d0
	move.b	asciitbl(pc,d0.w),d2
	move.w	d2,vdp_data
	dbra	d1,?loop
	rts
asciitbl:
	dc.b	$00,$06,$60,$66

;------------------------------------------------------------------------------
	comment				@
?jump00:
	cmp.w	scralim_right,d0
	blt.b	?jump2
?jump0:
	move.w	d0,scralim_left
	clr.b	plpower_m		************TEST
	clr.b	pltime_f
	move.b	#stclear_act,actwk17
	moveq	#16,d0
	bsr.w	divdevset2
	move.b	#1,bonus_f
	moveq	#0,d0
	move.b	pltime+1,d0
	mulu	#60,d0
	moveq	#0,d1
	move.b	pltime+2,d1
	add.w	d1,d0
	divu	#15,d0
	moveq	#20,d1
	cmp.w	d1,d0
	bcs.b	?jump
	move.w	d1,d0
?jump:
	add.w	d0,d0
	move.w	timebonustbl(pc,d0.w),timebonus
	move.w	plring,d0
	mulu	#10,d0
	move.w	d0,ringbonus
	move.w	#$8e,d0			; zone clear bgm set
	jsr	bgmset			; bgm set
?jump2:
	rts
timebonustbl:
	dc.w	5000,1000,500,400,300,300,200,200,100,100,100,100
	dc.w	50,50,50,50,10,10,10,10,0
					@
;------------------------------------------------------------------------------
	comment			@
	; set character
	svram	$6ca*$20		;$36
	lea	scorecg,a0		; score cg set
	bsr.w	bitdev
	svram	$7d4*$20		;$0c
	lea	playnocg,a0		; player no cg set
	bsr.w	bitdev
	svram	$7b2*$20		;$0e
	lea	ringcg,a0		; ring cg set
	bsr.w	bitdev
	svram	$680*$20		;$3c
	lea	itemcg,a0		; item cg set
	bsr.w	bitdev
*	svram	$5a0*$20		;$60
*	lea	yararecg,a0		; yarare set
*	bsr.w	bitdev
	svram	$540*$20		;$12
	lea	usagicg,a0		; usagi set
	bsr.w	bitdev
	svram	$552*$20		;$0e
	lea	flickycg,a0		; flicky set
	bsr.w	bitdev
	svram	$797*$20		;$09
	lea	tencg,a0		; ten set
	bsr.w	bitdev
	svram	$570*$20		;$10
	lea	kemuricg,a0		; kemuri set
	bsr.w	bitdev
*	svram	$580*$20		;$20
*	lea	bariacg,a0		; baria set
*	bsr.w	bitdev
	svram	$7a0*$20		;$12
	lea	mutekicg,a0		; muteki set
	bsr.w	bitdev
				@

	comment			@
kemuricg:	dc.w	$0010
bariacg:	dc.w	$0020
mutekicg:	dc.w	$0012
diefirecg:	dc.w	$0003

backtocg:	dc.w	$003b
kiraricg:	dc.w	$0003

mizuhanecg:	dc.w	$8023
mogakicg:	dc.w	$800f
akuacg:		dc.w	$0024
9e				@

*	ldirvm	ascii,$79c*$20,$28*$20/2

	comment				@
	cmpi.b	#demomd,gmmode
	beq.b	?jump3
	move.w	#0,swbufcnt
	lea	swbuffer,a1
	move.w	#$400/2-1,d0
?loop:
	move.w	#0,(a1)+
	dbra	d0,?loop
	bra.w	?jump4
?jump3:
	move.b	swbuffer+1,replaycnt
					@
	move.l	#$00000000,scra_h_posit
	move.l	#$00200000,scra_v_posit
	move.l	#$00000000,scrb_h_posit
	move.l	#$00200000,scrb_v_posit
	move.l	#$00000000,scrc_h_posit
	move.l	#$00200000,scrc_v_posit
	move.l	#$00000000,scrz_h_posit
	move.l	#$00200000,scrz_v_posit

	move.b	swbufdat+1,replaycnt
	move.w	#18*60,waittimer	; 18 sec
