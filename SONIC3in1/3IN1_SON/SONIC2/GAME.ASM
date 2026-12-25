;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xref	colorset,sync,bitdev,boxwrt,ringctr,bamperctr,ham_set_zone_cg
	xref	fadein,fadeout,soundset,fadeout1,fadein0,bgmset,colorset3
	xref	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	xref	action,patset,pcol,scol,scr_set,scroll,mapinit,mapwrt,colorset4
	xref	rot,rotinit,actsetchk,sprscr,sprmapset,sinset,efectwrt,efectblockset
	xref	divdevset,divdevset2,divdevcnt,unlze,dmactrset,alldevset

	xref	zone00scd,zone01scd,zone02scd,zone03scd,zone04scd,zone05scd
	xref	zone06scd,zone07scd,zone08scd,zone09scd,zone0ascd,zone0bscd
	xref	zone0cscd,zone0dscd,zone0escd,zone0fscd,zone10scd
	xref	zone00scdb,zone01scdb,zone02scdb,zone03scdb,zone04scdb,zone05scdb
	xref	zone06scdb,zone07scdb,zone08scdb,zone09scdb,zone0ascdb,zone0bscdb
	xref	zone0cscdb,zone0dscdb,zone0escdb,zone0fscdb,zone10scdb

	xref	clchgctr,scoreinit,divdevwkclr,mapinittbl
	xref	ascii
	xref	usagicg,flickycg,tencg,zonecg
	xref	kemuricg,bariacg,mutekicg,diefirecg
	xref	backtocg,kiraricg,mizuhanecg,mogakicg,akuacg
*	xref	zone4demo,zone3demo,zone5demo,zone7demo
	xref	end0demo,end1demo,end2demo,end3demo
	xref	end4demo,end5demo,end6demo,end7demo
	xref	zonec00cg,zone101cg

falltimer	equ	$2e		;2: fall timer
	xdef	game
	xdef	sysdircnt,sysdirinit,syspatchg,swbufset,replaytbl
;	globals	on

;-------------------------------------------------------
;	game
;-------------------------------------------------------
soundtblg:
	dc.b	$82		;00  EMERALD HILL
	dc.b	$82		;01   .......
	dc.b	$85		;02   .......
	dc.b	$84		;03   .......
	dc.b	$85		;04   .......
	dc.b	$85		;05  METOROPOLIS
	dc.b	$8f		;06   .......
	dc.b	$86		;07  HILL TOP
	dc.b	$90		;08   .......
	dc.b	$8d		;09   .......
	dc.b	$84		;0a  OIL OCEAN
	dc.b	$8b		;0b  MISTIC CAVE
	dc.b	$89		;0c  CASINO NIGHT
	dc.b	$8e		;0d  CHEMICAL PLANT
	dc.b	$8a		;0e   .......
	dc.b	$87		;0f  NEO GREEN HILL
	dc.b	$8d		;10   .......
;;;	even
* not used bgm  81 83 84 8a 8c 8d
* 81 result
* 83 dust hill (interress)
* 84 oil ocean
* 88 casino night (interress)
* 8a death egg
* 8c green hill (interress)
* 8d sky chase
soundtblgd:
	dc.b	$8c		;00  EMERALD HILL
	dc.b	$82		;01   .......
	dc.b	$85		;02   .......
	dc.b	$84		;03   .......
	dc.b	$85		;04   .......
	dc.b	$85		;05  METOROPOLIS
	dc.b	$8f		;06   .......
	dc.b	$86		;07  HILL TOP
	dc.b	$90		;08   .......
	dc.b	$8d		;09   .......
	dc.b	$84		;0a  OIL OCEAN
	dc.b	$83		;0b  MISTIC CAVE
	dc.b	$88		;0c  CASINO NIGHT
	dc.b	$8e		;0d  CHEMICAL PLANT
	dc.b	$8a		;0e   .......
	dc.b	$87		;0f  NEO GREEN HILL
	dc.b	$8d		;10   .......
;;;	even

game:
	bset.b	#7,gmmode
	tst.w	demoflag
	bmi.b	?jmp
	move.b	#$f9,d0			; fade out set
	bsr.w	soundset		; sound set
?jmp:
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out
	tst.w	demoflag
	bmi.b	?jmp1
	di
*	tv_off
*	svram	$580*$20		;$80
*	lea	zonecg,a0		; zone cg set
*	bsr.w	bitdev
	bsr.w	scrinit			; screen initiarize
	jsr	ham_set_zone_cg		;*******************************
*	filldma	$a000,$1000,$0000,1
	ei
	moveq	#0,d0
	move.w	d0,gametimer
	move.b	stageno,d0
	add.w	d0,d0
	add.w	d0,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	lea	mapinittbl,a2
	lea	0(a2,d0.w),a2
	moveq	#0,d0
	move.b	(a2),d0
	beq.b	?jump2
	bsr.w	divdevset
?jump2:
	moveq	#1,d0
	bsr.w	divdevset
	bsr.w	playermodesub
	moveq	#6,d0
	tst.w	dualmode		; dual mode check
	bne.b	?jump21
	cmpi.w	#2,playermode
	bne.b	?jump23
	addq.w	#1,d0
?jump21:
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bpl.b	?jump22
	addq.w	#2,d0
?jump22:
	bsr.w	divdevset
?jump23:
?jmp1:
	memclr	pbuffer,$400/4-1
	memclr	actwk00,$2400/4-1
	memclr	ramf6+$28,($80-$28)/4-1
	memclr	ramf7,$100/4-1
	memclr	ramfe+$60,$050/4-1
	memclr	rame0+$700,$100/4-1	;ita0cwk clear
*	di
*	bsr.w	scrinit			; screen initiarize
*	filldma	$a000,$1000,$0000,1

	cmpi.w	#$0d01,stageno		;chemical plant
	beq.b	?jumpw
	cmpi.b	#$0f,stageno		;neo green hill
	beq.b	?jumpw
	cmpi.b	#$08,stageno		;hidden palace
	bne.b	?jumpw2
?jumpw:
	move.b	#1,watermode
	move.w	#0,dualmode
?jumpw2:

	lea	vdp_cmd,a6
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$85*256+%01111100,(a6)	;sprite atri. base address = 0f800h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	move.w	#$80*256+%00000100,(a6)	;h_int off
*	move.w	#$92*256+$02,(a6)	;window set
	move.w	#$87*256+$20,(a6)	;back drop color = palet 2,0
	move.w	#$8c*256+%10000001,(a6)	;none interres

	tst.b	kakureflag+2
	beq.b	?jump1
	btst.b	#5,swdata1
	beq.b	?shade2
?shade:
	move.w	#$8c*256+%10001001,(a6)	;shade
?shade2:
	btst.b	#6,swdata1
	beq.b	?jump1
	move.b	#1,debugflag
?jump1:
	move.w	#$8a*256+$e0-1,hintposi	;h_int
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	move.w	#$8a*256+$e0/2-1-04,hintposi	;h_int
	move.w	#$80*256+%00010100,(a6)	;h_int on
	move.w	#$8c*256+%10000111,(a6)	;interres
?jumpd:
	move.w	hintposi,(a6)
	clr.w	dmactrbuf
	move.l	#dmactrbuf,dmactradr

	tst.b	watermode
	beq.b	?jump3
	move.w	#$80*256+%00010100,(a6)	;h_int on
	moveq	#0,d0
	move.w	stageno,d0
	subi.w	#$800,d0
	ror.b	#1,d0
	lsr.w	#6,d0
	andi.w	#$fffe,d0
	lea	waterpositbl,a1
	move.w	(a1,d0.w),d0
	move.w	d0,waterposi
	move.w	d0,waterposi_m
	move.w	d0,watermoveposi
	clr.b	water_flag
	clr.b	waterflag
	move.b	#$01,waterspeed
?jump3:
*	ei
	moveq	#03,d0			; game color set
	bsr.w	colorset2
	tst.b	watermode
	beq.b	?jump34
	moveq	#21,d0			; water 08 color set
	cmpi.b	#$08,stageno
	beq.b	?jump30
	moveq	#22,d0			; water 0d color set
	cmpi.b	#$0d,stageno
	beq.b	?jump30
	moveq	#23,d0			; water 0f color set
?jump30:
	bsr.w	colorset3
	tst.b	plflag
	beq.b	?jump34
	move.b	waterflag_s,waterflag
?jump34:
	tst.w	demoflag
	bmi.b	?jmp2
	moveq	#0,d0
	move.b	stageno,d0
	lea	soundtblg,a1
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd2
	lea	soundtblgd,a1
?jumpd2:
	move.b	(a1,d0.w),d0
	move.w	d0,nowbgm
	bsr.w	bgmset
;*******************************************************
	move.b	#zone_act,actwk02
?loop2:
	move.b	#gameint3_fl,int_flg
	bsr.w	sync
	jsr	action
	jsr	patset
	bsr.w	divdevcnt

	move.w	actwk02+hposi,d0
	cmp.w	actwk02+$30,d0
	bne.b	?loop2
	tst.l	divdevwk+0
	bne.b	?loop2

	move.b	#gameint3_fl,int_flg
	bsr.w	sync
;*******************************************************
	jsr	scoreinit
?jmp2:
	moveq	#03,d0			; game color set
	bsr.w	colorset

	bsr.w	scr_set
	jsr	scroll	;@@@	bsr.w	scroll

	clr.w	vscroll					; ham
	move.w	#-$e0,vscroll3				; ham
	lea	hscrollbuff,a1
	moveq	#0,d0
	move.w	#$400/4-1,d1
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop

	bsr.w	zonecgwrt
*	bset.b	#2,scrflaga		; scroll write flag set
	jsr	mapinit	;@@@	bsr.w	mapinit
	jsr	efectblockset
	jsr	mapwrt	;@@@	bsr.w	mapwrt
	jsr	scdcnv
	bsr.w	scdset
	bsr.w	watercnt

	bsr.w	playersetsub
	move.w	#0,swdata
	move.w	#0,swdatafox
	move.w	#0,swdata1
	move.w	#0,swdata2
	move.b	#1,plautoflag
	move.b	#1,pl2autoflag
	move.b	#0,ringctrflag

	tst.b	watermode
	beq.b	?jump6
	move.b	#water_act,actwk0e
	move.w	#$0060,actwk0e+xposi
	move.b	#water_act,actwk0f
	move.w	#$0120,actwk0f+xposi
?jump6:
	cmpi.b	#$0d,stageno
	bne.b	?jump51
	move.b	#hashira_act,actwk0d
?jump51:
	cmpi.b	#$0a,stageno
	bne.b	?jump5
	move.b	#oilg_act,actwk0e
?jump5:
	moveq	#0,d0
	tst.b	plflag
	bne.b	?jump7
	move.w	d0,plring
	move.l	d0,pltime
	move.b	d0,plring_f2
	move.w	d0,pl2ring
	move.l	d0,pl2time
	move.b	d0,pl2ring_f2
?jump7:
	move.b	d0,pltimeover_f
	move.b	d0,pl2timeover_f
	move.b	d0,slotwk
	move.w	d0,slot_sts
	move.w	d0,editmode
	move.w	d0,gameflag
	move.b	d0,colorstop
	move.b	d0,actionstop
	move.w	d0,plring_t
	move.w	d0,pl2ring_t
	move.w	d0,plitem
	move.w	d0,pl2item
	move.w	d0,vstime
	bsr.w	sysdirinit
	move.b	#1,plscore_f
	move.b	#1,plring_f
	move.b	#1,pltime_f
	move.b	#1,pl2time_f

	jsr	actsetchk
	jsr	ringctr
	jsr	bamperctr
	jsr	action
	jsr	patset
	jsr	efectwrt	;@@@	bsr.w	efectwrt
	bsr.w	clearchkflagset

*	move.w	#$0004,plposiwkadr
*	move.w	#$0000,playposiwk

	move.w	#0,swbufcnt
	move.w	#0,swbufcnt2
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
*	lea	swbuffer,a1
	move.b	1(a1),replaycnt
*	subq.b	#1,replaycnt

	tst.b	stageno
	bne.b	?demoe3
*	lea	swbuffer2,a1
	lea	zone01demo,a1
	move.b	1(a1),replaycnt2
*	subq.b	#1,replaycnt2
?demoe3:

	move.w	#27*60+20,waittimer	; 30 sec
	tst.w	demoflag
	bpl.b	?jmp4
	move.w	#09*60,waittimer	; 09 sec
	cmpi.w	#4,enddemono
	bne.b	?jmp4
	move.w	#08*60+30,waittimer	; 08?50 sec
?jmp4:
	tst.b	watermode
	beq.b	?jump4
	moveq	#21,d0			; water 08 color set
	cmpi.b	#$08,stageno
	beq.b	?jump40
	moveq	#22,d0			; water 0d color set
	cmpi.b	#$0d,stageno
	beq.b	?jump40
	moveq	#23,d0			; water 0f color set
?jump40:
	bsr.w	colorset4
?jump4:
;******************************************************* ham
	move.w	#-1,actwk02+$3e
	move.b	#word*7,actwk07+r_no0
	move.w	#10,actwk07+$34
?loop3:
	move.b	#gameint3_fl,int_flg
	bsr.w	sync
	jsr	action
	jsr	patset
	bsr.w	divdevcnt

	tst.b	actwk05+actno
	bne.b	?loop3
;*******************************************************
		lea	actwk02,a1			; ham
		move.b	#word*11,actwide*0+r_no0(a1)
		move.w	#45,actwide*0+pattim(a1)
		move.b	#word*11,actwide*1+r_no0(a1)
		move.w	#45,actwide*1+pattim(a1)

		tst.b	actwide*2+actno(a1)
		beq.s	?tmp
		move.b	#word*11,actwide*2+r_no0(a1)
		move.w	#45,actwide*2+pattim(a1)
	?tmp:

	move.b	#0,plautoflag
	move.b	#0,pl2autoflag
	move.b	#1,ringctrflag

	bclr.b	#7,gmmode
gameloop:
	bsr.w	pause
	move.b	#gameint1_fl,int_flg
	bsr.w	sync
	addq.w	#1,gametimer

	bsr.w	swbufset

	bsr.w	watercnt
	jsr	action
	tst.w	gameflag
	bne.w	game

*	tst.w	editmode
*	bne.b	?jump
*	cmpi.b	#word*3,playerwk+r_no0
*	bcc.b	?jump2
*?jump:
	jsr	scroll	;@@@	bsr.w	scroll
?jump2:
	bsr.w	waterposiset
	jsr	ringctr
	cmpi.b	#$0c,stageno
	bne.b	?jumpc
	jsr	bamperctr
?jumpc:
	jsr	efectwrt	;@@@	bsr.w	efectwrt
	bsr.w	clchgctr
	bsr.w	divdevcnt
	bsr.w	sysdircnt
	bsr.w	syspatchg
	bsr.w	clearcheck
?loop:
*	tst.w	hintflag
*	bne.b	?loop
	jsr	patset
	jsr	actsetchk

	cmpi.b	#demomd,gmmode
	beq.b	?demo
	cmpi.b	#gamemd,gmmode
	beq.w	gameloop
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
*	tst.w	demoflag
*	bpl.b	?jump
*	move.b	#enddemomd,gmmode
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
playermodesub:
	cmpi.b	#demomd+$80,gmmode
	beq.b	?jump
	tst.w	dualmode		; dual mode check
	bne.b	?jump
	move.w	playermodes,playermode
	rts
?jump:
	move.w	#0,playermode
	rts

playersetsub:
	move.w	playermode,d0
	bne.b	?soniconly
?jump:
	move.b	#play00_act,playerwk
	move.b	#plefect_act,actwk84
	cmpi.b	#$06,stageno
	beq.b	?jumpp
	cmpi.b	#$0e,stageno
	beq.b	?jumpp
	cmpi.b	#$10,stageno
	beq.b	?jumpp
	move.b	#play20_act,playerwk2
	move.w	playerwk+xposi,playerwk2+xposi
	move.w	playerwk+yposi,playerwk2+yposi
	subi.w	#$20,playerwk2+xposi
	addi.w	#$04,playerwk2+yposi
	move.b	#plefect_act,actwk85
?jumpp:
	rts
?soniconly:
	subq.w	#1,d0
	bne.b	?milesonly
	move.b	#play00_act,playerwk
	move.b	#plefect_act,actwk84
	rts
?milesonly:
	move.b	#play20_act,playerwk
	move.b	#plefect_act,actwk85
	addi.w	#$04,playerwk+yposi
	rts
;------------------------------------------------------------------------------
waterposiset:
	tst.b	watermode
	beq.b	?end
	move.w	scra_h_posit,d1
*	andi.w	#$ffe0,d1
	btst.b	#0,gametimer+1
	beq.b	?jump
	addi.w	#32,d1
?jump:
	move.w	d1,d0
	addi.w	#$0060,d0
	move.w	d0,actwk0e+xposi
	addi.w	#$0120,d1
	move.w	d1,actwk0f+xposi
?end:
	rts
watercnt:
	tst.b	watermode
	beq.b	?end
	tst.b	scroll_start
	bne.b	?plydie
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?plydie
*	bsr.w	watercoli
*	bsr.w	mizucoli
	bsr.w	watercntsub
?plydie:
	clr.b	waterflag
	moveq	#0,d0
	cmpi.b	#$0f,stageno
	beq.b	?jump00
	move.b	sysdirec0,d0
	lsr.w	#1,d0
?jump00:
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
	cmpi.b	#$0a,stageno
	bne.b	?end2
	bsr.w	mizucoli
?end2:
	cmpi.b	#$06,stageno
	bne.b	?end3
	bsr.w	watercoli
?end3:
	rts
waterpositbl:
	dc.w	$0600,$0600	;zone08
	dc.w	$0600,$0600	;zone09
	dc.w	$0600,$0600	;zone0a
	dc.w	$0600,$0600	;zone0b
	dc.w	$0600,$0600	;zone0c
	dc.w	$0600,$0710	;zone0d
	dc.w	$0600,$0600	;zone0e
	dc.w	$0410,$0510	;zone0f

watercntsub:
	moveq	#0,d0
	move.w	stageno,d0
	subi.w	#$800,d0
	ror.b	#1,d0
	lsr.w	#6,d0
	andi.w	#$fffe,d0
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
	dc.w	water80chk-watertbl,water81chk-watertbl
	dc.w	water90chk-watertbl,water91chk-watertbl
	dc.w	watera0chk-watertbl,watera1chk-watertbl
	dc.w	waterb0chk-watertbl,waterb1chk-watertbl
	dc.w	waterc0chk-watertbl,waterc1chk-watertbl
	dc.w	waterd0chk-watertbl,waterd1chk-watertbl
	dc.w	watere0chk-watertbl,watere1chk-watertbl
	dc.w	waterf0chk-watertbl,waterf1chk-watertbl
;------------------------------------------------------
water80chk:
water81chk:
water90chk:
water91chk:
watera0chk:
watera1chk:
waterb0chk:
waterb1chk:
waterc0chk:
waterc1chk:
waterd0chk:
watere0chk:
watere1chk:
waterf0chk:
waterf1chk:
	rts
waterd1chk:
	cmpi.w	#$1de0,scra_h_posit
	bcs.b	?end
	move.w	#$0510,watermoveposi
?end:
	rts


	ifnz	0
	btst.b	#0,swdata2+0
	beq.b	?jump4
	tst.w	watermoveposi
	beq.b	?jump4
	subq.w	#1,watermoveposi
?jump4:
	btst.b	#1,swdata2+0
	beq.b	?jump5
	cmpi.w	#$700,watermoveposi
	beq.b	?jump5
	addq.w	#1,watermoveposi
?jump5:
	rts
	endif

;--------------------------------------
watercoli:
	tst.w	editmode
	bne.w	?end
	lea	watercolitbl,a2
	moveq	#2-1,d1
	lea	playerwk,a1
?loop:
	move.w	xposi(a1),d0
	cmp.w	(a2),d0
	bcs.w	?jump2
	cmp.w	4(a2),d0
	bcc.w	?jump2
	move.w	yposi(a1),d2
	cmp.w	2(a2),d2
	bcs.w	?jump2
	cmp.w	6(a2),d2
	bcc.b	?jump2

*	move.b	systemtimer+3,d0
*	andi.b	#$3f,d0
*	bne.b	?jump02
*	move.w	#$d0,d0
*	jsr	soundset
*?jump02:
	tst.b	waterstop
	bne.w	?end
	cmpi.b	#word*2,r_no0(a1)
	bcc.b	?jump3
	move.b	#1,watercoliflag
*	subi.w	#$80,d0
*	cmp.w	(a2),d0
*	bcc.b	?jump01
*	moveq	#2,d0
*	cmpi.b	#1,stageno+1
*	bne.b	?jump00
*	neg.w	d0
*?jump00:
*	add.w	d0,yposi(a1)
*?jump01:
	subi.w	#$004,xposi(a1)
	move.w	#-$400,xspeed(a1)
	move.w	#$000,yspeed(a1)
	move.b	#15,mstno(a1)
	bset.b	#cd_jump,cddat(a1)

	btst.b	#0,swdata1+0
	beq.b	?jump0
	subq.w	#1,yposi(a1)
?jump0:
	btst.b	#1,swdata1+0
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
	dc.w	$1510,$0400,$1af0,$0580	;zone06 stage 1
	dc.w	$20f0,$0618,$2500,$0680	;zone06 stage 1

;------------------------------------------------------
mizuflag	equ	$2b		;1: mizu flag (plpower bit7)

mizucoli:
	lea	playerwk,a1
	move.b	swdata,d2
	bsr.b	?sub
	lea	playerwk2,a1
	move.b	swdatafox,d2
?sub:
	btst.b	#cd_walk,cddat(a1)
	bne.b	?end
	move.w	yposi(a1),d0
	add.w	d0,d0
	andi.w	#$0f00,d0
	move.w	xposi(a1),d1
	lsr.w	#7,d1
	andi.w	#$007f,d1
	add.w	d1,d0
	lea	mapwka,a2
	move.b	(a2,d0.w),d0
*	move.b	d0,debugwork+1

	lea	mizutbl+32(pc),a2
	moveq	#32-1,d1
?loop:
	cmp.b	-(a2),d0
	dbeq	d1,?loop
	beq.b	?jump
?end:
	tst.b	mizuflag(a1)
	bpl.b	?end2
	move.w	#05,falltimer(a1)
	andi.b	#$7f,mizuflag(a1)
?end2:
	rts
?jump:
	lea	mizuflagtbl,a2
	move.b	(a2,d1.w),d0
*	move.b	d0,debugwork+3
	beq.b	?flat
	move.b	mspeed(a1),d1
	tst.b	d0
	bpl.b	?plus
?minus:
	cmp.b	d0,d1
	ble.b	?jump2
	subi.w	#$40,mspeed(a1)
	bra.b	?jump2
?plus:
	cmp.b	d0,d1
	bge.b	?jump2
	addi.w	#$40,mspeed(a1)
?jump2:
	bclr.b	#cd_right,cddat(a1)
	tst.b	d1
	bpl.b	?jump3
	bset.b	#cd_left,cddat(a1)
?jump3:
*	move.b	d1,mspeed(a1)
*	clr.b	mspeed+1(a1)
	move.b	#27,mstno(a1)
	ori.b	#$80,mizuflag(a1)
	move.b	systemtimer+3,d0
	andi.b	#$1f,d0			*$3f,d0
	bne.b	?jump4
	move.w	#$f0,d0
	jsr	soundset
?jump4:
	rts
?flat:
	move.w	#$04,d1
*	move.w	#$02,d3
	move.w	mspeed(a1),d0
	btst.l	#2,d2			; left lever check
	beq.b	?flat0
*?left:
	move.b	#00,mstno(a1)
	bset.b	#cd_left,cddat(a1)
	sub.w	d1,d0
	tst.w	d0
	bpl.b	?flat0
	sub.w	d1,d0
?flat0:
	btst.l	#3,d2			; right lever check
	beq.b	?flat1
*?right:
	move.b	#00,mstno(a1)
	bclr.b	#cd_right,cddat(a1)
	add.w	d1,d0
	tst.w	d0
	bmi.b	?flat1
	add.w	d1,d0
?flat1:

	move.w	#$04,d1
	tst.w	d0
	beq.b	?flat2
	bmi.b	?left
?right:
	sub.w	d1,d0
	bhi.b	?right2
	move.w	#0,d0
	move.b	#05,mstno(a1)			;stand pattern set
?right2:
	bra.b	?flat2
?left:
	add.w	d1,d0
	bhi.b	?left2
	move.w	#0,d0
	move.b	#05,mstno(a1)			;stand pattern set
?left2:
?flat2:
	move.w	d0,mspeed(a1)
	ori.b	#$80,mizuflag(a1)
?flat3:
	rts



	ifnz	0

	tst.b	mizuflag(a1)
	bpl.b	?jump2

	tst.w	mspeed(a1)
	bpl.b	?jump1
	tst.b	d0
	bpl.b	?jump3
	bra.b	?jump2
?jump1:
	tst.b	d0
	bmi.b	?jump3
?jump2:
	bclr.b	#cd_right,cddat(a1)
	move.b	d0,mspeed(a1)
	tst.b	d0
	bpl.b	?jump3
	bset.b	#cd_left,cddat(a1)
?jump3:
	endif



fmspd	equ	$00	;$04
rmspd	equ	$08
lmspd	equ	-$08
mizuflagtbl:
	dc.b	lmspd,lmspd,lmspd,rmspd,rmspd,fmspd
	dc.b	fmspd,fmspd,lmspd,lmspd,fmspd,rmspd
	dc.b	rmspd,rmspd,fmspd,rmspd,rmspd,rmspd
	dc.b	fmspd,lmspd,fmspd,fmspd,lmspd,rmspd
	dc.b	lmspd,lmspd,lmspd,rmspd,rmspd
	dc.b	rmspd,lmspd,lmspd

*	dc.b	$0a,$f5,$0a,$f6,$f5,$f4,$0b
*	dc.b	$06,$f9,$06,$fa,$f9,$f8,$07
*	dc.b	$06,$f9,$f9,$06,$fa,$f9,$f8,$07
;;;	even
mizutbl:
	dc.b	$2f,$30,$31,$33,$35,$38
	dc.b	$3a,$3c,$63,$64,$83,$90
	dc.b	$91,$93,$a1,$a3,$bd,$c7
	dc.b	$c8,$ce,$d7,$d8,$e6,$eb
	dc.b	$ec,$ed,$f1,$f2,$f3
	dc.b	$f4,$fa,$fd

*	dc.b	$02,$07
*	dc.b	$03,$4c,$4b,$08,$04

*	dc.b	$02,$07,$4d
*	dc.b	$03,$4c,$4b,$08,$04
;;;	even
;------------------------------------------------------------------------------
swbuffer	equ	$fe8000
swbuffer2	equ	$fec000
swbufset:
	tst.w	demoflag
	bne.w	replay
*	cmpi.b	#demomd,gmmode
*	beq.b	replay
	rts
	lea	replaytbl,a1
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a1

*	lea	swbuffer,a1
	move.w	swbufcnt,d0
	adda.w	d0,a1

	move.b	swdata1,d0
	cmp.b	(a1),d0
	bne.b	?jump
	addq.b	#1,1(a1)
	cmp.b	#$ff,1(a1)
	beq.b	?jump
	bra.b	?jump2
?jump:
	move.b	d0,2(a1)
	move.b	#0,3(a1)
	addq.w	#2,swbufcnt
	andi.w	#$3ff,swbufcnt
?jump2:
	cmpi.b	#$00,stageno
	bne.b	?jump4
	lea	swbuffer2,a1
	move.w	swbufcnt2,d0
	adda.w	d0,a1

	move.b	swdata2,d0
	cmp.b	(a1),d0
	bne.b	?jump3
	addq.b	#1,1(a1)
	cmp.b	#$ff,1(a1)
	beq.b	?jump3
	bra.b	?jump4
?jump3:
	move.b	d0,2(a1)
	move.b	#0,3(a1)
	addq.w	#2,swbufcnt2
	andi.w	#$3ff,swbufcnt2
?jump4:
	rts
;------------------------------------------------------------------------------
replay:
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	beq.b	?jump
	tst.w	demoflag
	bmi.b	?jump
	move.b	#advamd,gmmode
?jump:
*	lea	zone08demo,a1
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

	ifnz	0
	tst.w	demoflag
	bpl.b	?jump1
	lea	replaytbl2,a1
	move.w	enddemono,d0
	subq.w	#1,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a1
?jump1:
	endif

	move.w	swbufcnt,d0
	adda.w	d0,a1
	move.b	(a1),d0
	lea	swdata1,a0
	move.b	d0,d1
*	move.b	(a0),d2			; switch data read (old)
	moveq	#0,d2
	eor.b	d2,d0
	move.b	d1,(a0)+		; switch data set
	and.b	d1,d0
	move.b	d0,(a0)+		; switch data set (edge)

	subq.b	#1,replaycnt
	bcc.b	?jump2
	move.b	3(a1),replaycnt
	addq.w	#2,swbufcnt
?jump2:
	cmpi.b	#$00,stageno
	bne.b	?jump4
	lea	zone01demo,a1
*	lea	swbuffer2,a1
	move.w	swbufcnt2,d0
	adda.w	d0,a1
	move.b	(a1),d0
	lea	swdata2,a0
	move.b	d0,d1
*	move.b	(a0),d2			; switch data read (old)
	moveq	#0,d2
	eor.b	d2,d0
	move.b	d1,(a0)+		; switch data set
	and.b	d1,d0
	move.b	d0,(a0)+		; switch data set (edge)

	subq.b	#1,replaycnt2
	bcc.b	?jump3
	move.b	3(a1),replaycnt2
	addq.w	#2,swbufcnt2
?jump3:
	rts
?jump4:
	move.w	#0,swdata2
	rts
replaytbl:
	ifnz	1
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone00demo
	dc.l	zone0cdemo
	dc.l	zone0ddemo
	dc.l	zone00demo
	dc.l	zone0fdemo
	dc.l	zone00demo
	endif
	ifnz	0
	dc.l	swbuffer+00*$400
	dc.l	swbuffer+01*$400
	dc.l	swbuffer+02*$400
	dc.l	swbuffer+03*$400
	dc.l	swbuffer+04*$400
	dc.l	swbuffer+05*$400
	dc.l	swbuffer+06*$400
	dc.l	swbuffer+07*$400
	dc.l	swbuffer+08*$400
	dc.l	swbuffer+09*$400
	dc.l	swbuffer+10*$400
	dc.l	swbuffer+11*$400
	dc.l	swbuffer+12*$400
	dc.l	swbuffer+13*$400
	dc.l	swbuffer+14*$400
	dc.l	swbuffer+15*$400
	dc.l	swbuffer+16*$400
	endif

replaytbl2:
*	dc.l	end0demo
*	dc.l	end1demo
*	dc.l	end2demo
*	dc.l	end3demo
*	dc.l	end4demo
*	dc.l	end5demo
*	dc.l	end6demo
*	dc.l	end7demo

;------------------------------------------------------------------------------
swbufdat:
	dc.w	$008B,$0837,$0042,$085C,$006A,$085F,$002F,$082C
	dc.w	$0021,$0803,$2830,$0808,$002E,$0815,$000F,$0846
	dc.w	$001A,$08FF,$08CA,$0000,$0000,$0000,$0000,$0000

;------------------------------------------------------------------------------
scdset:
	ifnz	0

	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#2,d0
*	move.l	scdsettbl(pc,d0.w),scdadr

	move.l	#zonescdwk,scdadr

	move.l	scdsettbl(pc,d0.w),a1
	lea	zonescdwk,a2
	bsr.b	?sub
	move.l	scdsettblb(pc,d0.w),a1
	lea	zonescdwkb,a2
?sub:
	move.w	#768-1,d1
	moveq	#0,d2
?loop:
	move.b	(a1)+,d2
	move.w	d2,(a2)+
	dbra	d1,?loop
	rts

	endif

	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#2,d0
	move.l	#zonescdwk,scdadr
	move.w	d0,-(sp)
	move.l	scdsettbl(pc,d0.w),a0
	lea	zonescdwk,a1
	bsr.w	unlze
	move.w	(sp)+,d0
	move.l	scdsettblb(pc,d0.w),a0
	lea	zonescdwkb,a1
	bra.w	unlze

scdsettbl:
	dc.l	zone00scd
	dc.l	zone01scd
	dc.l	zone02scd
	dc.l	zone03scd
	dc.l	zone04scd
	dc.l	zone05scd
	dc.l	zone06scd
	dc.l	zone07scd
	dc.l	zone08scd
	dc.l	zone09scd
	dc.l	zone0ascd
	dc.l	zone0bscd
	dc.l	zone0cscd
	dc.l	zone0dscd
	dc.l	zone0escd
	dc.l	zone0fscd
	dc.l	zone10scd
scdsettblb:
	dc.l	zone00scdb
	dc.l	zone01scdb
	dc.l	zone02scdb
	dc.l	zone03scdb
	dc.l	zone04scdb
	dc.l	zone05scdb
	dc.l	zone06scdb
	dc.l	zone07scdb
	dc.l	zone08scdb
	dc.l	zone09scdb
	dc.l	zone0ascdb
	dc.l	zone0bscdb
	dc.l	zone0cscdb
	dc.l	zone0dscdb
	dc.l	zone0escdb
	dc.l	zone0fscdb
	dc.l	zone10scdb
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
	dc.b	%00000000,%01111101
	dc.w	$0080,$0000,$0080,$0000,$0080,$0000,$0080,$0000
	dc.w	$0080,$0000,$0080,$0000,$0080,$0000,$0080,$0000
	dc.w	$0080,$0000,$3848,$00ee,$2080,$00b4,$3080,$010e
	dc.w	$5080,$01c2,$7080,$0276,$0080,$0000,$4000,$00fe

*SD:FFFE80  9712  0062  7D60  FF44   1FCA  00B2  2F6F  010B   ..?b}`.D.J?2/o..
*SD:FFFE90  4EB9  01BD  6E03  026F   0BAE  006A  0BAE  006A   N9.=n.?o..?j..?j

*SD:FFFE80  9772  0060  7CA2  FF42   207E  00B4  307D  010E   ?r.`|.B ~?40}..
*SD:FFFE90  507B  01C2  7079  0276   0C1A  006C  0C1A  006C   P{.Bpy?v..?l..?l
sysdircnt:
	tst.w	dualmode		; dual mode check
	bne.b	?jumpd
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?end
?jumpd:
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
*	cmpi.w	#8-1,d1
*	bne.b	?jump2
*	nop
*	nop
*	nop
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
	dc.w	$0002,$0070/2		* 8:crank
	dc.w	$0002,$0070/2		* 9:crank
	dc.w	$0002,$0040/2		*10:dai2
	dc.w	$0003,$0060/2		*11:dai2
	dc.w	$0005,$00a0/2		*12:dai2
	dc.w	$0007,$00e0/2		*13:dai2
	dc.w	$0002,$0080/2		*14:dai_pedal
	dc.w	$0002,$0080/2		*15:dai_pedal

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
clearchkflagset:
	move.w	#0,clearchkflag
	tst.w	dualmode		; dual mode check
	bne.b	?jumpd
	cmpi.w	#$0001,stageno+0
	beq.w	?end
	cmpi.w	#$0500,stageno+0
	beq.w	?end
	cmpi.w	#$0600,stageno+0
	beq.w	?end
	cmpi.w	#$0701,stageno+0
	beq.w	?end
	cmpi.w	#$0a01,stageno+0
	beq.w	?end
	cmpi.w	#$0b01,stageno+0
	beq.b	?end
	cmpi.w	#$0c01,stageno+0
	beq.b	?end
	cmpi.w	#$0d01,stageno+0
	beq.b	?end
	cmpi.w	#$0e00,stageno+0
	beq.b	?end
	cmpi.w	#$0f01,stageno+0
	beq.b	?end
	cmpi.w	#$1000,stageno+0
	beq.b	?end
?jumpd:
	move.w	#1,clearchkflag
?end:
	rts
clearcheck:
	tst.w	clearchkflag
	beq.b	?end
	tst.w	editmode
	bne.b	?end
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
	tst.w	dualmode		; dual mode check
	bne.b	?jumpd
	moveq	#39,d0
	bra.w	divdevset2
?jump2:
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	move.w	sc2a_h_posit,d0
	move.w	scralim2_right,d1
	subi.w	#$100,d1
	cmp.w	d1,d0
	blt.b	?jump3
	tst.b	pl2time_f
	beq.b	?jump3
	cmp.w	scralim2_left,d1
	beq.b	?jump3
	move.w	d1,scralim2_left
?jump3:
?jumpd:
?end:
	rts
;------------------------------------------------------------------------------
zone00demo:
	include	.\bin\demo00tb.inc	;@@@	incbin	demo00tblf.bin
;;;	even
zone01demo:
	include	.\bin\demo01tb.inc	;@@@	incbin	demo01tblf.bin
;;;	even
zone0cdemo:
	include	.\bin\demo0ctb.inc	;@@@	incbin	demo0ctblf.bin
;;;	even
zone0ddemo:
	include	.\bin\demo0dtb.inc	;@@@	incbin	demo0dtblf.bin
;;;	even
zone0fdemo:
	include	.\bin\demo0ftb.inc	;@@@	incbin	demo0ftblf.bin
;;;	even

	ifnz	0
zone00demo:
	incbin	demo00tbl?bin
;;;	even
zone01demo:
	incbin	demo01tbl?bin
;;;	even
zone07demo:
	incbin	demo07tbl?bin
;;;	even
zone08demo:
	incbin	demo08tbl?bin
;;;	even
zone0ddemo:
	incbin	demo0dtbl?bin
;;;	even
	endif
;------------------------------------------------------------------------------
zonecgwrt:
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	add.w	d0,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	lea	mapinittbl,a2
	lea	0(a2,d0.w),a2
	move.l	(a2)+,d0
	andi.l	#$00ffffff,d0
	movea.l	d0,a0
	lea	workram,a1
	bsr.w	unlze
	move.w	a1,d3
	cmpi.b	#7,stageno		;hill top
	bne.b	?jump
	lea	zonec00cg,a0
	lea	workram+$1fc*$20,a1
	bsr.w	unlze
	move.w	#($1fc+$182)*$20,d3
?jump:
	cmpi.b	#6,stageno		;sky fortress
	bne.b	?jump2
	lea	zone101cg,a0
	lea	workram+$307*$20,a1
	bsr.w	unlze
	move.w	#($307+$72)*$20,d3
?jump2:
	cmpi.b	#$0e,stageno		;death egg
	bne.b	?jump3
	move.w	#$326*$20,d3
?jump3:
	move.w	d3,d7
	andi.w	#$fff,d3
	lsr.w	#1,d3
	rol.w	#4,d7
	andi.w	#$000f,d7
*	moveq	#8-1,d7
?loop:
	move.w	d7,d2
	lsl.w	#7,d2
	lsl.w	#5,d2
	move.l	#$00ffffff,d1
	move.w	d2,d1
	jsr	dmactrset

	move.w	d7,-(sp)
	move.b	#gameint3_fl,int_flg
	bsr.w	sync
	bsr.w	divdevcnt
	move.w	(sp)+,d7

	move.w	#$80*$20/2,d3

	dbra	d7,?loop
	rts

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end


	ifnz	0
water1chk:
	rts

	btst.b	#0,swdata2+0
	beq.b	?jump4
	tst.w	watermoveposi
	beq.b	?jump4
	subq.w	#1,watermoveposi
?jump4:
	btst.b	#1,swdata2+0
	beq.b	?jump5
	cmpi.w	#$700,watermoveposi
	beq.b	?jump5
	addq.w	#1,watermoveposi
?jump5:
	rts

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
*	rts

	btst.b	#0,swdata2+0
	beq.b	?jump4
	tst.w	watermoveposi
	beq.b	?jump4
	subq.w	#1,watermoveposi
?jump4:
	btst.b	#1,swdata2+0
	beq.b	?jump5
	cmpi.w	#$700,watermoveposi
	beq.b	?jump5
	addq.w	#1,watermoveposi
?jump5:
	rts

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
	rts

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
	move.b	#$4b,mapwka+02*256+06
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
	rts

	move.w	#$228,d1
	cmpi.w	#$0f00,scra_h_posit
	bcs.b	?end
	move.w	#$4c8,d1
?end:
	move.w	d1,watermoveposi
	rts
;------------------------------------------------------
	endif
