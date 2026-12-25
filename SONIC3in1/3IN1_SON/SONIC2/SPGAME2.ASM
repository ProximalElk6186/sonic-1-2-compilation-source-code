;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
	include	spequ.lib
*	include	bonusdata.equ
	include	ham_equ.lib
;;;	list

	xref	colorset,sync,bitdev,boxwrt2,fadein,fadeout,soundset,fadeout1
	xref	colorset2,scrinit,bitdevr,pause,random,mapdevr,alldevset,bgmset
	xref	action,patset,sprscr,sprmapset,sinset,divdevset2,divdevset
	xref	tilemap,fish1map,fish2map,fish3map,bird1map,bird2map,bird3map
	xref	spawamap,swbufset,replaytbl,zonecg,divdevcnt,scoreinit
	xref	flashin,flashout,flashout1,start,actionsub,speedset2,frameout
	xref	spitemtable,spenemytable
	xref	atan,Decompact,unlze	;@@@start,,alldevset

	xref	ham_ram_cg,cg_special_stage


*	xref	sruncg,srun45cg,srun90cg,nsbcg			;sballcg
*	xref	mruncg,mrun45cg,mrun90rcg,mballcg
*	xref	mtcg,mt45rcg,mt90rcg
	xref	spramallcg
	xref	shadowcg,shadow45cg,shadow90cg
;;	xref	splightcg,startcg
	xref	nsplcg,nstrtcg
	xref	bangcg,bomcg,emeraldcg,checkpointcg,bspringcg
	
	xref	bgcellscg,botbgmap,topbgmap

	xref	testcells
	xref	bump08,bump09,bump10,bump11,bump12,bump13,bump14,bump15
	xref	bump16,bump17,bump18,bump19,bump20,bump21,bump22,bump23,bump24
	xref	cycle14,cycle15,cycle16,cycle17
	xref	drop08,drop09,drop10,drop11,drop12,drop13,drop14,drop15
	xref	drop16,drop17,drop18,drop19,drop20,drop21,drop22,drop23,drop24
	xref	intro01,intro02,intro03,intro04,intro05,intro06,intro08,intro09	;@@@,intro10
	xref	intro10,intro11,intro12
	xref	intro22,intro23,intro24,intro25,intro26,intro27,intro28
	xref	pathTableCMP,itemTableCMP

	xref	InitGetMessage,frameItemTableCMP,MakeMessage,MakeToGoMessage

	xdef	spgame,scrbcnt,spstats,spintro,springcount,spnumpat
	xdef	GetRingCount,spitemactwkchk,spitemactwkchk2


*	globals	on
;-------------------------------------------------------
;special stage game mode
;-------------------------------------------------------

BUMPSET		equ	$00
DROPSET		equ	$01
INSET		equ	$02
STRAITSET	equ	$03
OUTSET		equ	$04

FLIPBUMPSET	equ	$80
FLIPDROPSET	equ	$81
FLIPINSET	equ	$82
FLIPSTRAITSET	equ	$83
FLIPOUTSET	equ	$84


spgame:
	cmpi.b	#7,spstageno
	bcs.s	?c1
	move.b	#0,spstageno
;;	move.b	#advamd,gmmode
;;	rts
?c1
	move.w	#$ca,d0
	bsr.w	soundset		; sound set
	move.b	#$f9,d0			; fade out set
	bsr.w	bgmset			; sound set
	bsr.w	flashout		; flash out

	tst.w	dualmode
	beq.s	?hhhh
	move.w	#0,dualmode
	st	play_status		; 2 player mode
	bra.s	?jhhh
?hhhh
	sf	play_status
?jhhh

    ; Do all the special set-up here
	di
	lea	vdp_cmd,a6
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$8a*256+$e0-1,hintposi	;h_int
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000101,(a6)	;scroll_b base address = 0a000h
*	move.w	#$84*256+%00000110,(a6)	;scroll_b base address = 0c000h
	move.w	#$8c*256+%00001000,(a6)	;32 cell mode, shadow/highlight enabled
	move.w	#$90*256+%00000011,(a6)	;a,b_scroll (v_32,h_128)
	move.w	#$87*256+%00000000,(a6)	;back drop color = palet 0,0
	move.w	#$8d*256+%00111111,(a6)	;h_scroll data base address = 0fc00h
	move.w	#$85*256+%01111100,(a6)	;sprite atri. base address = 0f800h
	tv_off
	filldma	$8000,$2000,$0000,1	; scroll a
	filldma	$c000,$2000,$0000,1	; scroll a
	filldma	$a000,$2000,$0000,1	; scroll b
	filldma	$fc00,$0380,$0000,1	; hscroll
	clr.l	vscroll
	clr.l	hscroll
	clr.b	introFlag
	memclr	sprbuf,80*8/4		;sprite data ram clear
	memclr	hscrollbuff,$400/4	;h scroll buffer ram clear
	memclr	ramd0,$c00/4		;change
	memclr	pbuffer,$400/4-1
	memclr	actwk00,$2000/4-1
	ei
	lea	vdp_cmd,a6
;;;	move.w	#$8e*256+%00000010,(a6) ;auto inc. = 2
	move.w	#$8f*256+%00000010,(a6) ;auto inc. = 2	;9/24 Y.Naka $8e=>$8f

	bsr	scrollsetup
	bsr	loadcellsandtable
	move.w	#0,scriptIndex

 ; Set-up to load in sonic and bg gfx.
	moveq	#60,d0
	bsr	alldevset

; Set up sonic
	clr.b	ringctrflag
	move.l	#$00000000,scra_h_posit
	move.l	#$00000000,scra_v_posit
	move.l	#$00000000,scra_h_posi_crt
	move.l	#$00000000,scra_v_posi_crt

	cmp.w	#1,playermode
	bgt.s	?m
	move.b	#play01_act,spsonicwk		; sonic
	tst.w	playermode
	bne.s	?skip
?m
	move.b	#play02_act,spmileswk		; fox
?skip
	move.b	#spstats_act,spscorewk		; the score/etc...
	move.b	#spintro_act,spintrowk		; intro
	move.b	#springcount_act,springwk 	; the ring counters
	move.w	#128,cxposi
	move.w	#54,cyposi
; Set up bgmap
	bsr	setbgmap
	bsr	ramgfxloads

	bsr	setstage

	move.l	#$c0000,frameRate		; the number of frames per sec.
*?tl	move.b	#gameint2_fl,int_flg
*	bsr.w	sync
*	bsr.w	divdevcnt
*	tst.l	divdevwk+0
*	bne.b	?tl


    ; End

	clr.w	swdata
	clr.w	swdatafox
?introloop0
	move.b	#gameint2_fl,int_flg
	bsr.w	sync
	move.b	btimer,d0
	bne.s	?introloop0
	bsr	doit
?introloop1
	move.b	#gameint2_fl,int_flg
	bsr.w	sync
	bsr	doit
	bsr	itemupdate		; set up things for items
	bsr	itemcheck		; check for item display
	move.b	numOfWaitCount,d0
	subq	#1,d0
	bne.s	?introloop1
	
	jsr	MakeToGoMessage
	bsr	scrbcnt			; scroll b control
	jsr	action
	jsr	patset
	bsr.w	divdevcnt

	move.b	#dmaint_fl,int_flg
	bsr.w	sync

	move.w	#$92,d0
	bsr.w	bgmset			; sound set
	tv_on
	bsr.w	flashin			; flash in
?introloop
	bsr	pause
	move.w	swdata1,swdata
	move.w	swdata2,swdatafox
	cmp.b	#spgamemd,gmmode
	bne	exitspgame
	move.b	#gameint2_fl,int_flg
	bsr.w	sync
	bsr	doit
	bsr	HugPlayfield
	bsr	itemupdate		; set up things for items
	bsr	itemcheck		; check for item display
	bsr	scrbcnt			; scroll b control
	jsr	action
	jsr	patset
	bsr.w	divdevcnt

	tst.b	introFlag
	beq.s	?introloop

	moveq	#61,d0
	bsr	divdevset
?loop
	bsr	pause
	cmp.b	#spgamemd,gmmode
	bne	exitspgame
	move.b	#gameint2_fl,int_flg
	bsr.w	sync
	bsr	doit			; uncompact the map data
	bsr	HugPlayfield		; hug the playfield
	bsr	itemupdate		; set up things for items
	bsr	itemcheck		; check for item display
	bsr	scrbcnt			; scroll b control
	bsr	colorcycle
	tst.b	final
	beq.s	?here
	move.w	swdata1,d0
	and.w	#$8080,d0
	move.w	d0,swdata
	move.w	swdata2,d0
	and.w	#$8080,d0
	move.w	d0,swdatafox
	bra.s	?h2
?here	
	move.w	swdata1,swdata
	move.w	swdata2,swdatafox
?h2
	jsr	action
	tst.b	killme
	bne.s	?end
	jsr	patset
	bsr.w	divdevcnt

;;;	bsr.w	swbufset
;;;	move.w	swdata1,swdata

	bra.s	?loop
?end
*	bsr	endstuff
*?endloop
*	move.b	#stopint_fl,int_flg
*	bsr.w	sync
*	sub.b	#1,btimer
*	bne.s	?endloop	
*	move.l	(sp)+,d0
*	bra	start
*	rts
endstuff:
	and.b	#7,chaoscnt+1
	tst.b	play_status
	beq.s	?norm
	lea	specialring00,a0
	move.w	(a0)+,d0
	add.w	(a0)+,d0
	add.w	(a0)+,d0
	add.w	(a0)+,d0
	add.w	(a0)+,d0
	add.w	(a0)+,d0
	bra.s	?join
?norm
	move.w	plring,d0
	add.w	pl2ring,d0
?join
	cmp.w	totalRings,d0
	bne.s	?cnt
	st	ringperfect
?cnt
	bsr	flashout				; flashout
	tst.w	vsgameflag
	bne.w	?vsgame

	di
	lea	vdp_cmd,a6
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	move.w	#$8c*256+%10000001,(a6)	;none interres
	bsr.w	scrinit			; screen initiarize
	jsr	scoreinit	;@@@	bsr.w	scoreinit			; ham
	clr.w	dmactrbuf
	move.l	#dmactrbuf,dmactradr
	ei
	moveq	#39,d0			; special stage color set
	bsr.w	colorset2

	moveq	#0,d0
	bsr.w	divdevset2

		svreg	$20*2,d0			; hamano
		lea	spasc(pc),a0
		jsr	ham_ram_cg	;@@@		bsr.w	ham_ram_cg
		svram	($580+$10)*$20
		lea	cg_special_stage,a0
		bsr.w	bitdev

		move.w	playermode,d0
		beq.s	?hjump0
		subq.w	#1,d0
		beq.s	?clr2p
		clr.w	plring
		bra.s	?hjump0
	?clr2p:
		clr.w	pl2ring
	?hjump0:
		move.w	plring,timebonus
		move.w	pl2ring,ringbonus
		clr.w	h_tscore
		tst.b	chaoscnt
		beq.s	?hjump
		move.w	#1000,h_tscore
	?hjump:

	move.b	#1,plscore_f
	move.b	#1,bonus_f
	move.w	#$9a,d0			; zone clear bgm set
	jsr	soundset		; sound set
	memclr	pbuffer,$400/4-1
	memclr	actwk00,$2000/4-1
	move.b	#spclear_act,actwk20
?spgameloop3:
	move.b	#gameint1_fl,int_flg
	bsr.w	sync
	jsr	action
	jsr	patset
	bsr.w	divdevcnt
	tst.w	gameflag
	beq.b	?spgameloop3
	tst.l	divdevwk+0
	bne.b	?spgameloop3
	move.w	#$ca,d0
	bsr.w	soundset		; sound set
	bsr.w	flashout		; flash out

	tst.w	vsgameflag
	bne.b	?vsgame
;;	move.w	#0,swdata1
;;	move.w	#0,swdata2
	move.b	#gamemd,gmmode
	rts
?vsgame:
	move.w	#3,resultno
	move.b	#resultmd,gmmode
	rts
exitspgame:
	move.b	#$ff,kyflag		; sound pause off
	move.b	#gameint1_fl,int_flg
	bra	sync
;	rts

********************************************************************************
starTable:
	dc.w	$eee,$ccc,$aaa,$888,$888,$aaa,$ccc,$eee
colorcycle:
	move.b	systemtimer+3,d0
	and.b	#3,d0
	bne.s	?here
	move.b	starCounter1,d0
	add.b	#1,starCounter1
	and.w	#7,d0
	add.w	d0,d0
	move.w	starTable(pc,d0.w),colorwk+14*2
	move.b	starCounter2,d0
	add.b	#1,starCounter2
	and.w	#7,d0
	add.w	d0,d0
	move.w	starTable(pc,d0.w),colorwk+15*2
?here
	cmp.b	#6,spstageno
	bne.s	?ring
	cmp.b	#3,spstageno+1
	beq.w	?bgrnd	

 IFNZ 0
?tubetop
	tst.b	tubeCycle
	beq.w	?tubedonecheck
	tst.b	play_status
	bne.s	?tube
?tube
	moveq	#0,d0
	move.b	systemtimer+3,d0
	and.b	#$1,d0
	bne.s	?ring
	move.b	tubeCounter,d0
	and.b	#$3,d0
	add.b	#1,tubeCounter
	add.w	d0,d0
	move.w	?tubeTable(pc,d0.w),colorwk+55*2
 ENDIF
?ring
	tst.b	ringCycle
	beq.s	?out
	move.b	systemtimer+3,d0
	and.b	#7,d0
	bne.s	?out
	move.b	ringCCounter,d0
	add.b	#1,ringCCounter
	and.b	#$3,d0
	add.w	d0,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	move.w	?ringTable(pc,d0.w),colorwk+59*2
	move.w	?ringTable+2(pc,d0.w),colorwk+60*2
	move.w	?ringTable+4(pc,d0.w),colorwk+61*2
?out
	rts
?tubeTable:
	dc.w	$00ee,$00c0,$00ee,$00c0
?ringTable:	
	dc.w	$0ee,$0cc,$088
	dc.w	$0e0,$0c0,$080
	dc.w	$ee0,$cc0,$880
	dc.w	$e0e,$c0c,$808
 IFNZ 0
?tubedonecheck
	cmp.w	#$00ee,colorwk+55*2
	bne.w	?tube
	move.b	#7,tubeCycleMask
	move.b	#0,tubeCounter
	bra.s	?ring
 ENDIF
?bgrnd
	tst.b	final
	beq.s	?ring
	moveq	#0,d0
	move.b	systemtimer+3,d0
	and.b	#$1,d0
	bne.w	?ring
	move.w	plring,d2
	add.w	pl2ring,d2
	cmp.w	numneeded,d2
	blt.w	?ring

	lea	colorwk+1*2,a0
	move.l	a0,a1
	move.w	(a0)+,d0
	moveq	#12-1,d1
?loop
	move.w	(a0)+,(a1)+
	dbra	d1,?loop
	move.w	d0,(a1)
	rts
********************************************************************************
itemupdate:
	cmp.b	#4,btimer		; 4
	bne.s	?out
	move.l	#frameItemTable,a0
	moveq	#0,d0
	move.b	framename,d0	
	add.w	d0,d0
	add.w	0(a0,d0.w),a0
	move.l	a0,itemTablePointer
?out
	rts

dist		equ	$30

itemcheck:
	cmp.b	#4,btimer		; 4
	bne.w	?out
	moveq	#0,d0
	move.b	scriptIndex,d0
	cmp.b	itemIndex,d0
	beq.w	?out
	move.b	d0,itemIndex
	
	move.l	pathPointer,a1
	move.b	0(a1,d0.w),d3
	and.w	#$7f,d3
	lea	lengthTable,a0
	move.b	0(a0,d3.w),d3			; the current scripts length
;;	subq	#1,d3				; we've already gone 1
	add.w	d3,d3
	add.w	d3,d3				; 4 intervals per frame

	move.l	itemPointer,a0
?loop
	bsr	spitemactwkchk
	bne.s	?out			; ???
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	?special
	move.b	d0,d1
	and.b	#$40,d1
	bne.s	?bomb
	addq.w	#1,totalRings
	move.b	#bspring_act,(a1)
	add.w	d0,d0
	add.w	d0,d0
	add.w	d3,d0
	move.w	d0,dist(a1)
	move.b	(a0)+,direc(a1)
	bra.s	?loop
?bomb
	and.w	#$3f,d0
	move.b	#spbomb_act,(a1)
	add.w	d0,d0
	add.w	d0,d0
	add.w	d3,d0
	move.w	d0,dist(a1)
	move.b	(a0)+,direc(a1)
	bra.s	?loop
?special
	move.l	a0,itemPointer		
	addq.b	#1,d0
	beq.s	?out			; -1 = end of list
	addq.b	#1,d0
	beq.s	?cp			; -2 = check point
	addq.b	#1,d0
	beq.s	?goal			; -3 = goal
	st	tubeCycle		; -4 = tube color cycle (3 steps away)
	sf	stopFlash
	bra.s	?cp			; new, set the message a flashin'
?goal
	tst.b	play_status
	bne.s	?cp
	move.b	#spgoal_act,(a1)
	rts
?cp 	move.b	#spchkpt_act,(a1)
?out
	rts
********************************************************************************
********************************************************************************

 ; table for vdp write
table2
	dc.l	$40000002,$47000002,$4e000002,$55000002
	dc.l	$40000003,$47000003,$4e000003,$55000003

;		5	   5	     6	       6	 6			
;;	dc.l	$40000002,$45000002,$4a000002,$50000002,$56000002
;;	dc.l	$40000003,$45000003,$4a000003,$50000003,$56000003

;		4	   4	     5	       5	 5			
;;	dc.l	$40000002,$44000002,$48000002,$4d000002,$52000002,$57000000
;;	dc.l	$40000003,$44000003,$48000003,$4d000003,$52000003,$57000000


 ; length in frames of each of the script set
lengthTable:
	dc.b	24,24,12,16,11
;;;	even

 ; Sets-up to uncompact/write out the playfield
doit:
	moveq	#0,d0
	move.b	btimer,d0
	cmp.b	#4,d0				; 4,5
	bge.w	checkFlip

?here	;and.w	#$3,d0
	add.w	d0,d0
	add.w	d0,d0
	bne.w	?cnt

	move.l	workingFrame,displayedFrame
	move.b	framename,displayFrameName
	moveq	#0,d1
	moveq	#0,d2
	moveq	#0,d3
	moveq	#0,d4
	move.b	scriptIndex,d1
	move.b	frameIndex,d2
	move.l	pathPointer,a1
	move.b	0(a1,d1.w),d3
	and.b	#$7f,d3

	move.b	d3,displayedScript
	move.w	d3,d1
	add.w	d3,d3
	lea	SetFramesTable,a1
	add.w	0(a1,d3.w),a1
	add.w	d2,a1
	moveq	#0,d4
	move.b	(a1),d4
	move.b	d4,framename
	lsl.w	#2,d4
	lea	frameTable,a1
	move.l	0(a1,d4.w),a0
	move.l	a0,a1
	moveq	#0,d2
	move.b	(a0)+,d2
	move.b	(a0)+,d2
	move.b	(a0)+,d2
	lsl.w	#8,d2
	move.b	(a0)+,d2
	addq	#4,d2
	add.w	d2,a1
	move.l	a1,a2
	moveq	#0,d2
	move.b	(a1)+,d2
	move.b	(a1)+,d2
	move.b	(a1)+,d2
	lsl.w	#8,d2
	move.b	(a1)+,d2
	addq	#4,d2
	add.w	d2,a2
	move.b	(a2)+,d2
	move.b	(a2)+,d2
	move.b	(a2)+,d2
	move.b	(a2)+,d2

	move.l	a0,bga0save
	move.l	a0,workingFrame
	move.l	a1,bga1save
	move.l	a2,bga2save
	lea	lengthTable,a4
	move.b	0(a4,d1.w),d2
	move.b	frameIndex,lastFrameIndex
	add.b	#1,frameIndex
	cmp.b	frameIndex,d2
	bne.s	?cnt
	move.b	#0,frameIndex
	move.b	scriptIndex,lastScriptIndex
	add.b	#1,scriptIndex
?cnt		
	tst.b	bdbuffer
	beq.s	?cnt2
	add.w	#16,d0				; 16,20
?cnt2
	lea	table2,a3
	move.l	0(a3,d0.w),a3
	move.l	a3,vdp_cmd
	lea	vdp_data,a6

	bsr	checkFlip

	move.l	bga0save,a0
	move.l	bga1save,a1
	move.l	bga2save,a2
	lea	bgd2save,a3
	movem.w	(a3)+,d2-d7
	lea	CellTable,a3
	lea	RunTable,a4

;;	moveq	#0,d0
;;	move.b	btimer,d0
;;	add.w	d0,d0
;;	lea	ft,a5
;;	move.w	0(a5,d0.w),a5
	
	move.w	#-8,a5
	moveq	#0,d0

	tst.b	bgflipped
	bne.w	writemapflipped
;@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
;;;@@@	include	spcomp.lib			; the uncompact code
;@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

;	pointer,counter,bits
; bitStream	a0,d7,d6
; uniqueStream	a1,d5,d4
; runStream	a2,d3,d2
; Celltable	a3
; run table	a4
; dest.		a6
; scratch	d0,d1
;
writemap
		add.w	#1,a5
		cmp.w	#0,a5
		beq.w	done

top		moveq	#0,d1
		subq	#1,d7
		bpl.s	?c0
		move.b	(a0)+,d6
		moveq	#7,d7
?c0		add.b	d6,d6
		bcc.s	?run
?unique		subq.b	#1,d5
		bpl.s	?c1
		move.b	(a1)+,d4
		moveq	#7,d5
?c1		add.b	d4,d4
		bcc.s	?6bits
?10bits		moveq	#10,d0
		sub.b	d5,d0
		subq.b	#3,d0
		add.w	d0,d0
		move.w	?10bittable(pc,d0.w),d0
		jmp	?10bittable(pc,d0.w)
?10bittable
		dc.w	t10bit3-?10bittable,t10bit4-?10bittable
		dc.w	t10bit5-?10bittable,t10bit6-?10bittable
		dc.w	t10bit7-?10bittable,t10bit8-?10bittable
		dc.w	t10bit9-?10bittable,t10bit10-?10bittable

?6bits		moveq	#6,d0
		sub.b	d5,d0
		addq.b	#1,d0
		add.w	d0,d0
		move.w	?6bittable(pc,d0.w),d0
		jmp	?6bittable(pc,d0.w)
?6bittable
		dc.w	s6bitextra-?6bittable,s6bit0-?6bittable
		dc.w	s6bit1-?6bittable,s6bit2-?6bittable
		dc.w	s6bit3-?6bittable,s6bit4-?6bittable
		dc.w	s6bit5-?6bittable,s6bit6-?6bittable
?run
		subq.b	#1,d3
		bpl.s	?c2
		move.b	(a2)+,d2
		cmpi.b	#$ff,d2
		bne.s	?c15
		moveq	#0,d3
		bra.w	writemap
?c15		moveq	#7,d3
?c2		add.b	d2,d2
		bcc.s	?r6bits
?7bits		moveq	#7,d0
		sub.b	d3,d0
		add.b	d0,d0
		move.w	?7bittable(pc,d0.w),d0
		jmp	?7bittable(pc,d0)
?7bittable
		dc.w	v7bit0-?7bittable,v7bit1-?7bittable
		dc.w	v7bit2-?7bittable,v7bit3-?7bittable
		dc.w	v7bit4-?7bittable,v7bit5-?7bittable
		dc.w	v7bit6-?7bittable,v7bit7-?7bittable

?r6bits		moveq	#6,d0	
		sub.b	d3,d0
		addq.b	#1,d0
		add.b	d0,d0
		move.w	?r6bittable(pc,d0.w),d0
		jmp	?r6bittable(pc,d0.w)
?r6bittable
		dc.w	r6bitextra-?r6bittable,r6bit0-?r6bittable
		dc.w	r6bit1-?r6bittable,r6bit2-?r6bittable
		dc.w	r6bit3-?r6bittable,r6bit4-?r6bittable
		dc.w	r6bit5-?r6bittable,r6bit6-?r6bittable


;	pointer,counter,bits
; bitStream	a0,d7,d6
; uniqueStream	a1,d5,d4
; runStream	a2,d3,d2
; unique table	a3
; run table dat	a4
; dest.		a6
; scratch	d0,d1
;

 ; Unique routines
t10bit10:
		moveq	#0,d0
		move.b	(a1)+,d0
		lsl.w	#2,d0
		move.b	(a1)+,d4
		rol.b	#2,d4
		move.b	d4,d1
		and.b	#$3,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#6,d5
		bra.w	top
		
t10bit9:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$200,d0
		move.b	(a1)+,d1
		lsl.w	#1,d1
		or.w	d1,d0
		move.b	(a1)+,d4
		rol.b	#1,d4
		move.b	d4,d1
		and.b	#$1,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#7,d5
		bra.w	top
t10bit8:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$300,d0
		move.b	(a1)+,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#0,d5
		bra.w	top	
		
t10bit7:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$380,d0
		move.b	(a1)+,d4
		ror.b	#1,d4
		move.b	d4,d1
		and.b	#$7f,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#1,d5
		bra.w	top

t10bit6:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$3c0,d0
		move.b	(a1)+,d4
		ror.b	#2,d4
		move.b	d4,d1
		and.b	#$3f,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#2,d5
		bra.w	top
t10bit5:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$3e0,d0
		move.b	(a1)+,d4
		ror.b	#3,d4
		move.b	d4,d1
		and.b	#$1f,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#3,d5
		bra.w	top

t10bit4:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$3f0,d0
		move.b	(a1)+,d4
		ror.b	#4,d4
		move.b	d4,d1
		and.b	#$f,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#4,d5
		bra.w	top
t10bit3:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$3f8,d0
		move.b	(a1)+,d4
		rol.b	#3,d4
		move.b	d4,d1
		and.b	#$7,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#5,d5
		bra.w	top

s6bit6:	
		move.b	(a1)+,d4		
		ror.b	#2,d4
		move.b	d4,d0
		and.w	#$3f,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#2,d5
		bra.w	top	
		
s6bit5:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$20,d0
		move.b	(a1)+,d4
		ror.b	#3,d4
		move.b	d4,d1
		and.b	#$1f,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#3,d5
		bra.w	top
		
s6bit4:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$30,d0
		move.b	(a1)+,d4
		ror.b	#4,d4
		move.b	d4,d1
		and.b	#$f,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#4,d5
		bra.w	top
s6bit3:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$38,d0
		move.b	(a1)+,d4
		rol.b	#3,d4
		move.b	d4,d1
		and.b	#$7,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#5,d5
		bra.w	top

s6bit2:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$3c,d0
		move.b	(a1)+,d4
		rol.b	#2,d4
		move.b	d4,d1
		and.b	#$3,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#6,d5
		bra.w	top

s6bit1:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$3e,d0
		move.b	(a1)+,d4
		rol.b	#1,d4
		move.b	d4,d1
		and.b	#$1,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#7,d5
		bra.w	top

s6bit0:
		lsr.b	#2,d4
		and.w	#$3f,d4
		add.w	d4,d4
		move.w	0(a3,d4.w),d4
		or.w	#$6000,d4
		move.w	d4,(a6)
		moveq	#0,d5
		bra.w	top
s6bitextra:
		ror.b	#2,d4
		move.b	d4,d0
		and.w	#$3f,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		or.w	#$6000,d0
		move.w	d0,(a6)
		moveq	#1,d5
		bra.w	top

 ; Run routines
v7bit7:
		move.b	(a2)+,d2
		ror.b	#1,d2
		move.b	d2,d0
		and.w	#$7f,d0
		moveq	#1,d3
		cmp.b	#$7f,d0
		beq.w	writemap
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
v7bit6:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$40,d1
		move.b	(a2)+,d2
		ror.b	#2,d2
		move.b	d2,d0
		and.w	#$3f,d0
		or.b	d1,d0
		moveq	#2,d3
		cmp.b	#$7f,d0
		beq.w	writemap
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
v7bit5:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$60,d1
		move.b	(a2)+,d2
		ror.b	#3,d2
		move.b	d2,d0
		and.w	#$1f,d0
		or.b	d1,d0
		moveq	#3,d3
		cmp.b	#$7f,d0
		beq.w	writemap
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
	
v7bit4:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$70,d1
		move.b	(a2)+,d2
		ror.b	#4,d2
		move.b	d2,d0
		and.w	#$f,d0
		or.b	d1,d0
		moveq	#4,d3
		cmp.b	#$7f,d0
		beq.w	writemap
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
v7bit3:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$78,d1
		move.b	(a2)+,d2
		rol.b	#3,d2
		move.b	d2,d0
		and.w	#$7,d0
		or.b	d1,d0
		moveq	#5,d3
		cmp.b	#$7f,d0
		beq.w	writemap
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
v7bit2:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$7c,d1
		move.b	(a2)+,d2
		rol.b	#2,d2
		move.b	d2,d0
		and.w	#$3,d0
		or.b	d1,d0
		moveq	#6,d3
		cmp.b	#$7f,d0
		beq.w	writemap
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
v7bit1:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$7e,d1
		move.b	(a2)+,d2
		rol.b	#1,d2
		move.b	d2,d0
		and.w	#$1,d0
		or.b	d1,d0
		moveq	#7,d3
		cmp.b	#$7f,d0
		beq.w	writemap
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top

v7bit0:
		lsr.b	#1,d2
		and.w	#$7f,d2
		moveq	#0,d3
		cmp.b	#$7f,d2
		beq.w	writemap
		add.w	#64,d2
		add.w	d2,d2
		add.w	d2,d2
		move.w	0(a4,d2.w),d1		; color
		move.w	2(a4,d2.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top

r6bit6:
		move.b	(a2)+,d2		
		ror.b	#2,d2
		move.b	d2,d0
		and.w	#$3f,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#2,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
r6bit5:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$20,d0
		move.b	(a2)+,d2
		ror.b	#3,d2
		move.b	d2,d1
		and.b	#$1f,d1
		or.b	d1,d0
		moveq	#3,d3
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
r6bit4:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$30,d0
		move.b	(a2)+,d2
		ror.b	#4,d2
		move.b	d2,d1
		and.b	#$f,d1
		or.b	d1,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#4,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
r6bit3:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$38,d0
		move.b	(a2)+,d2
		rol.b	#3,d2
		move.b	d2,d1
		and.b	#$7,d1
		or.b	d1,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#5,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
r6bit2:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$3c,d0
		move.b	(a2)+,d2
		rol.b	#2,d2
		move.b	d2,d1
		and.b	#$3,d1
		or.b	d1,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#6,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
r6bit1:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$3e,d0
		move.b	(a2)+,d2
		rol.b	#1,d2
		move.b	d2,d1
		and.b	#$1,d1
		or.b	d1,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#7,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
r6bit0:
		lsr.b	#2,d2
		and.w	#$3f,d2
		add.w	d2,d2
		add.w	d2,d2
		moveq	#0,d3
		move.w	0(a4,d2.w),d1		; color
		move.w	2(a4,d2.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top
r6bitextra:
		ror.b	#2,d2
		move.b	d2,d0
		and.w	#$3f,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#1,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,(a6)
		dbra	d0,?loop
		bra.w	top

;-------------------------------------------------------------------------------
done
	cmpi.b	#3,btimer		; 3,4
	beq.s	?doneh

	move.l	a0,bga0save
	move.l	a1,bga1save
	move.l	a2,bga2save
	lea	bgd2save+12,a3
	movem.w	d2-d7,-(a3)
	rts
?doneh
;;;;	move.l	a0,bga0save
	lea	bgd2save,a2
	moveq	#0,d0
	move.w	d0,(a2)+
	move.w	d0,(a2)+
	move.w	d0,(a2)+	
	move.w	d0,(a2)+
	move.w	d0,(a2)+	
	move.w	d0,(a2)+
	rts

;-------------------------------------------------------------------------------

;	pointer,counter,bits
; bitStream	a0,d7,d6
; uniqueStream	a1,d5,d4
; runStream	a2,d3,d2
; Celltable	a3
; run table	a4
; dest.		a6
; scratch	d0,d1
;
writemapflipped
		add.w	#1,a5
		cmp.w	#0,a5
		beq.w	done

		lea	flipbuffer,a6
		swap	d0
		add.w	#$100,d0
		and.w	#$0f00,d0
		add.w	d0,a6
		swap	d0

ftop		moveq	#0,d1
		subq	#1,d7
		bpl.s	?c0
		move.b	(a0)+,d6
		moveq	#7,d7
?c0		add.b	d6,d6
		bcc.s	?run
?unique		subq.b	#1,d5
		bpl.s	?c1
		move.b	(a1)+,d4
		moveq	#7,d5
?c1		add.b	d4,d4
		bcc.s	?6bits
?10bits		move.w	#10,d0
		sub.b	d5,d0
		subq.b	#3,d0
		add.w	d0,d0
		move.w	?10bittable(pc,d0.w),d0
		jmp	?10bittable(pc,d0.w)
?10bittable
		dc.w	ft10bit3-?10bittable,ft10bit4-?10bittable
		dc.w	ft10bit5-?10bittable,ft10bit6-?10bittable
		dc.w	ft10bit7-?10bittable,ft10bit8-?10bittable
		dc.w	ft10bit9-?10bittable,ft10bit10-?10bittable

?6bits		move.w	#6,d0
		sub.b	d5,d0
		addq.b	#1,d0
		add.w	d0,d0
		move.w	?6bittable(pc,d0.w),d0
		jmp	?6bittable(pc,d0.w)
?6bittable
		dc.w	fs6bitextra-?6bittable,fs6bit0-?6bittable
		dc.w	fs6bit1-?6bittable,fs6bit2-?6bittable
		dc.w	fs6bit3-?6bittable,fs6bit4-?6bittable
		dc.w	fs6bit5-?6bittable,fs6bit6-?6bittable
?run
		subq.b	#1,d3
		bpl.s	?c2
		move.b	(a2)+,d2
		cmpi.b	#$ff,d2
		bne.s	?c15
		moveq	#0,d3
		bra.w	writemapflipped
?c15		moveq	#7,d3
?c2		add.b	d2,d2
		bcc.s	?r6bits
?7bits		move.w	#7,d0
		sub.b	d3,d0
		add.b	d0,d0
		move.w	?7bittable(pc,d0.w),d0
		jmp	?7bittable(pc,d0.w)
?7bittable
		dc.w	fv7bit0-?7bittable,fv7bit1-?7bittable
		dc.w	fv7bit2-?7bittable,fv7bit3-?7bittable
		dc.w	fv7bit4-?7bittable,fv7bit5-?7bittable
		dc.w	fv7bit6-?7bittable,fv7bit7-?7bittable

?r6bits		move.w	#6,d0	
		sub.b	d3,d0
		addq.b	#1,d0
		add.b	d0,d0
		move.w	?r6bittable(pc,d0.w),d0
		jmp	?r6bittable(pc,d0.w)
?r6bittable
		dc.w	fr6bitextra-?r6bittable,fr6bit0-?r6bittable
		dc.w	fr6bit1-?r6bittable,fr6bit2-?r6bittable
		dc.w	fr6bit3-?r6bittable,fr6bit4-?r6bittable
		dc.w	fr6bit5-?r6bittable,fr6bit6-?r6bittable


;	pointer,counter,bits
; bitStream	a0,d7,d6
; uniqueStream	a1,d5,d4
; runStream	a2,d3,d2
; unique table	a3
; run table dat	a4
; dest.		a6
; scratch	d0,d1
;

 ; Unique routines
ft10bit10:
		move.w	#0,d0
		move.b	(a1)+,d0
		lsl.w	#2,d0
		move.b	(a1)+,d4
		rol.b	#2,d4
		move.b	d4,d1
		and.b	#$3,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#6,d5
		bra.w	ftop
		
ft10bit9:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$200,d0
		move.b	(a1)+,d1
		lsl.w	#1,d1
		or.w	d1,d0
		move.b	(a1)+,d4
		rol.b	#1,d4
		move.b	d4,d1
		and.b	#$1,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#7,d5
		bra.w	ftop
ft10bit8:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$300,d0
		move.b	(a1)+,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#0,d5
		bra.w	ftop	
		
ft10bit7:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$380,d0
		move.b	(a1)+,d4
		ror.b	#1,d4
		move.b	d4,d1
		and.b	#$7f,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#1,d5
		bra.w	ftop

ft10bit6:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$3c0,d0
		move.b	(a1)+,d4
		ror.b	#2,d4
		move.b	d4,d1
		and.b	#$3f,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#2,d5
		bra.w	ftop
ft10bit5:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$3e0,d0
		move.b	(a1)+,d4
		ror.b	#3,d4
		move.b	d4,d1
		and.b	#$1f,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#3,d5
		bra.w	ftop

ft10bit4:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$3f0,d0
		move.b	(a1)+,d4
		ror.b	#4,d4
		move.b	d4,d1
		and.b	#$f,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#4,d5
		bra.w	ftop
ft10bit3:
		move.b	d4,d0
		lsl.w	#2,d0
		and.w	#$3f8,d0
		move.b	(a1)+,d4
		rol.b	#3,d4
		move.b	d4,d1
		and.b	#$7,d1
		or.b	d1,d0
		add.w	#64,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#5,d5
		bra.w	ftop

fs6bit6:	
		move.b	(a1)+,d4		
		ror.b	#2,d4
		move.b	d4,d0
		and.w	#$3f,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#2,d5
		bra.w	ftop	
		
fs6bit5:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$20,d0
		move.b	(a1)+,d4
		ror.b	#3,d4
		move.b	d4,d1
		and.b	#$1f,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#3,d5
		bra.w	ftop
		
fs6bit4:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$30,d0
		move.b	(a1)+,d4
		ror.b	#4,d4
		move.b	d4,d1
		and.b	#$f,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#4,d5
		bra.w	ftop
fs6bit3:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$38,d0
		move.b	(a1)+,d4
		rol.b	#3,d4
		move.b	d4,d1
		and.b	#$7,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#5,d5
		bra.w	ftop

fs6bit2:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$3c,d0
		move.b	(a1)+,d4
		rol.b	#2,d4
		move.b	d4,d1
		and.b	#$3,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#6,d5
		bra.w	ftop

fs6bit1:
		move.b	d4,d0
		lsr.b	#2,d0
		and.w	#$3e,d0
		move.b	(a1)+,d4
		rol.b	#1,d4
		move.b	d4,d1
		and.b	#$1,d1
		or.b	d1,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#7,d5
		bra.w	ftop

fs6bit0:
		lsr.b	#2,d4
		and.w	#$3f,d4
		add.w	d4,d4
		move.w	0(a3,d4.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#0,d5
		bra.w	ftop
fs6bitextra:
		ror.b	#2,d4
		move.b	d4,d0
		and.w	#$3f,d0
		add.w	d0,d0
		move.w	0(a3,d0.w),d0
		eor.w	#$6800,d0
		move.w	d0,-(a6)
		moveq	#1,d5
		bra.w	ftop

 ; Run routines
fv7bit7:
		move.b	(a2)+,d2
		ror.b	#1,d2
		move.b	d2,d0
		and.w	#$7f,d0
		moveq	#1,d3
		cmp.b	#$7f,d0
		beq.w	writemapflipped
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fv7bit6:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$40,d1
		move.b	(a2)+,d2
		ror.b	#2,d2
		move.b	d2,d0
		and.w	#$3f,d0
		or.b	d1,d0
		moveq	#2,d3
		cmp.b	#$7f,d0
		beq.w	writemapflipped
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fv7bit5:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$60,d1
		move.b	(a2)+,d2
		ror.b	#3,d2
		move.b	d2,d0
		and.w	#$1f,d0
		or.b	d1,d0
		moveq	#3,d3
		cmp.b	#$7f,d0
		beq.w	writemapflipped
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
	
fv7bit4:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$70,d1
		move.b	(a2)+,d2
		ror.b	#4,d2
		move.b	d2,d0
		and.w	#$f,d0
		or.b	d1,d0
		moveq	#4,d3
		cmp.b	#$7f,d0
		beq.w	writemapflipped
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fv7bit3:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$78,d1
		move.b	(a2)+,d2
		rol.b	#3,d2
		move.b	d2,d0
		and.w	#$7,d0
		or.b	d1,d0
		moveq	#5,d3
		cmp.b	#$7f,d0
		beq.w	writemapflipped
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fv7bit2:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$7c,d1
		move.b	(a2)+,d2
		rol.b	#2,d2
		move.b	d2,d0
		and.w	#$3,d0
		or.b	d1,d0
		moveq	#6,d3
		cmp.b	#$7f,d0
		beq.w	writemapflipped
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fv7bit1:
		move.b	d2,d1
		lsr.b	#1,d1
		and.b	#$7e,d1
		move.b	(a2)+,d2
		rol.b	#1,d2
		move.b	d2,d0
		and.w	#$1,d0
		or.b	d1,d0
		moveq	#7,d3
		cmp.b	#$7f,d0
		beq.w	writemapflipped
		add.w	#64,d0
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop

fv7bit0:
		lsr.b	#1,d2
		and.w	#$7f,d2
		moveq	#0,d3
		cmp.b	#$7f,d2
		beq.w	writemapflipped
		add.w	#64,d2
		add.w	d2,d2
		add.w	d2,d2
		move.w	0(a4,d2.w),d1		; color
		move.w	2(a4,d2.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop

fr6bit6:
		move.b	(a2)+,d2		
		ror.b	#2,d2
		move.b	d2,d0
		and.w	#$3f,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#2,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fr6bit5:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$20,d0
		move.b	(a2)+,d2
		ror.b	#3,d2
		move.b	d2,d1
		and.b	#$1f,d1
		or.b	d1,d0
		moveq	#3,d3
		add.w	d0,d0
		add.w	d0,d0
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fr6bit4:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$30,d0
		move.b	(a2)+,d2
		ror.b	#4,d2
		move.b	d2,d1
		and.b	#$f,d1
		or.b	d1,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#4,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fr6bit3:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$38,d0
		move.b	(a2)+,d2
		rol.b	#3,d2
		move.b	d2,d1
		and.b	#$7,d1
		or.b	d1,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#5,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fr6bit2:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$3c,d0
		move.b	(a2)+,d2
		rol.b	#2,d2
		move.b	d2,d1
		and.b	#$3,d1
		or.b	d1,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#6,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fr6bit1:
		move.b	d2,d0
		lsr.b	#2,d0
		and.w	#$3e,d0
		move.b	(a2)+,d2
		rol.b	#1,d2
		move.b	d2,d1
		and.b	#$1,d1
		or.b	d1,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#7,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fr6bit0:
		lsr.b	#2,d2
		and.w	#$3f,d2
		add.w	d2,d2
		add.w	d2,d2
		moveq	#0,d3
		move.w	0(a4,d2.w),d1		; color
		move.w	2(a4,d2.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop
fr6bitextra:
		ror.b	#2,d2
		move.b	d2,d0
		and.w	#$3f,d0
		add.w	d0,d0
		add.w	d0,d0
		moveq	#1,d3
		move.w	0(a4,d0.w),d1		; color
		move.w	2(a4,d0.w),d0		; # of times
		or.w	#$e000,d1
?loop		move.w	d1,-(a6)
		dbra	d0,?loop
		bra.w	ftop



;-------------------------------------------------------------------------------
b08	equ	0
b09	equ	1
b10	equ	2
b11	equ	3
b12	equ	4
b13	equ	5
b14	equ	6
b15	equ	7
b16	equ	8
b17	equ	9
b18	equ	10
b19	equ	11
b20	equ	12
b21	equ	13
b22	equ	14
b23	equ	15
b24	equ	16
c14	equ	17
c15	equ	18
c16	equ	19
c17	equ	20
d08	equ	21
d09	equ	22
d10	equ	23
d11	equ	24
d12	equ	25
d13	equ	26
d14	equ	27
d15	equ	28
d16	equ	29
d17	equ	30
d18	equ	31
d19	equ	32
d20	equ	33
d21	equ	34
d22	equ	35
d23	equ	36
d24	equ	37

i01	equ	38
i02	equ	39
i03	equ	40
i04	equ	41
i05	equ	42
i06	equ	43
i08	equ	44
i09	equ	45
i10	equ	46
i11	equ	47
i12	equ	48
i22	equ	49
i23	equ	50
i24	equ	51
i25	equ	52
i26	equ	53
i27	equ	54
i28	equ	55

SetFramesTable:
	dc.w	BumpSetFrames-SetFramesTable,DropSetFrames-SetFramesTable
	dc.w	In-SetFramesTable,Strait-SetFramesTable,Out-SetFramesTable

BumpSetFrames:
	dc.b	i01,i02,i03,i04,i05,i06,i01,b08,b09,b10,b11,b12,b13,b14,b15
	dc.b	b16,b17,b18,b19,b20,b21,b22,b23,b24

DropSetFrames:
	dc.b	i01,i02,i03,i04,i05,i06,i01,d08,d09,d10,d11,d12,d13,d14,d15
	dc.b	d16,d17,d18,d19,d20,d21,d22,d23,d24
In:
	dc.b	i01,i02,i03,i04,i05,i06,i01,i08,i09,i10,i11,i12
Strait:
	dc.b	c14,c15,c16,c17,c14,c15,c16,c17,c14,c15,c16,c17,c14,c15,c16,c17
Out:
	dc.b	c14,c15,c16,c17,i22,i23,i24,i25,i26,i27,i28
;;;	even		


frameTable:
	dc.l	bump08,bump09,bump10,bump11,bump12,bump13,bump14,bump15,bump16
	dc.l	bump17,bump18,bump19,bump20,bump21,bump22,bump23,bump24

	dc.l	cycle14,cycle15,cycle16,cycle17

	dc.l	drop08,drop09,drop10,drop11,drop12,drop13,drop14,drop15,drop16
	dc.l	drop17,drop18,drop19,drop20,drop21,drop22,drop23,drop24

	dc.l	intro01,intro02,intro03,intro04,intro05,intro06,intro08,intro09,intro10
	dc.l	intro11,intro12,intro22,intro23,intro24,intro25,intro26,intro27,intro28

CellTable
	include	data/bonus/newcells.inc	;@@@	incbin	data/bonus/newcells
RunTable
	include	data/bonus/RunTable.inc	;@@@	incbin	data/bonus/RunTable

 IFNZ 0
fit:
frameItemTable:
	dc.w	bump08item-fit,bump09item-fit,bump10item-fit,bump11item-fit
	dc.w	bump12item-fit,bump13item-fit,bump14item-fit,bump15item-fit
	dc.w	bump16item-fit,bump17item-fit,bump18item-fit,bump19item-fit
	dc.w	bump20item-fit,bump21item-fit,bump22item-fit,bump23item-fit
	dc.w	bump24item-fit

	dc.w	cycle14item-fit,cycle15item-fit,cycle16item-fit,cycle17item-fit

	dc.w	drop08item-fit,drop09item-fit,drop10item-fit,drop11item-fit
	dc.w	drop12item-fit,drop13item-fit,drop14item-fit,drop15item-fit
	dc.w	drop16item-fit,drop17item-fit,drop18item-fit,drop19item-fit
	dc.w	drop20item-fit,drop21item-fit,drop22item-fit,drop23item-fit
	dc.w	drop24item-fit

	dc.w	intro01item-fit,intro02item-fit,intro03item-fit,intro04item-fit
	dc.w	intro05item-fit,intro06item-fit,intro08item-fit,intro09item-fit
	dc.w	intro10item-fit,intro11item-fit,intro12item-fit,intro22item-fit
	dc.w	intro23item-fit,intro24item-fit,intro25item-fit,intro26item-fit
	dc.w	intro27item-fit,intro28item-fit

 ; temp. Will Be compacted in bonus?lib and uncompacted to ram!
	include	bump.dat
	include	drop.dat
	include	intro.dat
	include	cycle.dat
 ENDIF
;@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
ft:
	dc.w	-5,-5,-6,-6,-6,-6

********************************************************************************
********************************************************************************

checkFlip:
	move.b	bgswitch,switchlatch
	moveq	#0,d1
	move.l	bga0save,a0
	cmp.l	#cycle15,a0
	blt.s	?upchk
	cmp.l	#cycle16,a0
	bge.s	?upchk
	move.l	pathPointer,a5
	move.b	scriptIndex,d1
	move.b	0(a5,d1.w),d1
	bpl.s	?noflip

?flip
	st	bgflipped
	move.b	btimer,d0
	cmp.b	numOfWaits,d0
	blt.w	?out
	st	bgswitch
	rts

?upchk
	cmp.l	#bump21,a0
	blt.s	?downchk
	cmp.l	#bump22,a0
	bge.s	?downchk
	move.l	pathPointer,a5
	move.b	scriptIndex,d1
	move.b	0(a5,d1.w),d1
	bpl.s	?noflip
	bra.s	?flip
?downchk
	cmp.l	#drop13,a0
	blt.s	?out
	cmp.l	#drop14,a0
	bge.s	?out
	move.l	pathPointer,a5
	move.b	scriptIndex,d1
	move.b	0(a5,d1.w),d1
	bmi.s	?flip
?noflip
	sf	bgflipped
	move.b	btimer,d0
	cmp.b	numOfWaits,d0
	blt.s	?out
	sf	bgswitch
?out
	rts

********************************************************************************
********************************************************************************

scrollsetup:
	lea	hscrollbuff,a1
	lea	hscrollbuff2,a2
	moveq	#0,d0
	moveq	#0,d1
	moveq	#0,d2
	moveq	#0,d3
	move.w	#-$0100,d1
	move.w	#-$0200,d2
	move.w	#-$0300,d3
	swap	d1
	swap	d2
	swap	d3
	moveq	#256/8-1,d4
?loop
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d1,(a1)+
	move.l	d1,(a1)+
	move.l	d2,(a1)+
	move.l	d2,(a1)+
	move.l	d3,(a1)+
	move.l	d3,(a1)+

	move.l	d3,(a2)+
	move.l	d3,(a2)+
	move.l	d2,(a2)+
	move.l	d2,(a2)+
	move.l	d1,(a2)+
	move.l	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d0,(a2)+

	dbra	d4,?loop
	rts

********************************************************************************
********************************************************************************

rambuffer	equ	$ffff0000

loadcellsandtable:
    ; This is for the foreground cells
	lea	testcells,a0
	lea	rambuffer,a1		; dest
	bsr.w	unlze

	ifnz	0
	lea	testcells,a0
	move.w	(a0)+,d0
	lea	0(a0,d0.w),a1
	move.l	#rambuffer,a2		; dest
	move.l	#-1,a3
	moveq	#0,d1
	moveq	#0,d2
?loop0
	bsr	Decompact
	tst.w	d0
	bne.s	?loop0
	endif

	svram	0
	lea	vdp_data,a1
	move.l	#rambuffer,a0
	move.w	(a0)+,d0
	subq	#1,d0
?loop
	move.l	(a0),(a1)
	move.l	(a0),(a1)
	move.l	(a0),(a1)
	move.l	(a0),(a1)
	move.l	(a0),(a1)
	move.l	(a0),(a1)
	move.l	(a0),(a1)
	move.l	(a0)+,(a1)
	dbra	d0,?loop
    ; This is for the item table
	lea	frameItemTableCMP,a0
	lea	frameItemTable,a1
	bsr.w	unlze

	ifnz	0
	lea	frameItemTableCMP,a0
	move.w	(a0)+,d0
	lea	0(a0,d0.w),a1
	move.l	#frameItemTable,a2
	move.l	#-1,a3
	moveq	#0,d1
	moveq	#0,d2
?loop1
	bsr	Decompact
	tst.w	d0
	bne.s	?loop1
	endif

    ; This is for the pathdata table
	lea	pathTableCMP,a0
	lea	pathTable,a4
	bsr.w	bitdevr
 IFNZ 0
	lea	pathTableCMP,a0
	lea	pathTable,a1
	bsr.w	unlze
 ENDIF
	ifnz	0
	lea	pathTableCMP,a0
	move.w	(a0)+,d0
	lea	0(a0,d0.w),a1
	move.l	#pathTable,a2
	move.l	#-1,a3
	moveq	#0,d1
	moveq	#0,d2

?loop2
	bsr	Decompact
	tst.w	d0
	bne.s	?loop2
	endif

   ; This is for the Items
	lea	itemTableCMP,a0
	lea	itemTable,a1
	bsr.w	unlze

	ifnz	0
	lea	itemTableCMP,a0
	move.w	(a0)+,d0
	lea	0(a0,d0.w),a1
	move.l	#itemTable,a2
	move.l	#-1,a3
	moveq	#0,d1
	moveq	#0,d2

?loop3
	bsr	Decompact
	tst.w	d0
	bne.s	?loop3
	endif

	rts

********************************************************************************
********************************************************************************

SCROLLB		equ	$a000

setbgmap:
	di
	move.l	#rambuffer,a1
	lea	topbgmap,a0
	move.w	#$0700,d0
	bsr	mapdevr
	move.l	#rambuffer+32*16*2,a1
	lea	botbgmap,a0
	move.w	#$0700,d0
	bsr	mapdevr

	boxset2	rambuffer,SCROLLB+$20*0*2,32,32
	boxset2	rambuffer,SCROLLB+$20*1*2,32,32
	boxset2	rambuffer,SCROLLB+$20*2*2,32,32
	boxset2	rambuffer,SCROLLB+$20*3*2,32,32
	ei
	rts
	
********************************************************************************
********************************************************************************

rgt	macro	rgt1,rgt2
	dc.l	rgt1,rgt2
	endm

	ifnz	0
ramgfxloadtable:
	dc.w	11-1
	rgt	spsrunram,sruncg
	rgt	spsrun45ram,srun45cg
	rgt	spsrun90ram,srun90cg
	rgt	spsballram,nsbcg
	rgt	spfoxram,mruncg
	rgt	spfox45ram,mrun45cg
	rgt	spfox90ram,mrun90rcg
	rgt	spfoxballram,mballcg
	rgt	sptailram,mtcg
	rgt	sptail45ram,mt45rcg
	rgt	sptail90ram,mt90rcg
	endif

ramgfxloads:
	lea	spramallcg,a0
	lea	spsrunram,a4
	bra.w	bitdevr

	ifnz	0
	lea	ramgfxloadtable(pc),a1
	move.w	(a1)+,d0
?loop	move.l	(a1)+,a4
	move.l	(a1)+,a0
	bsr	bitdevr
	dbra	d0,?loop
	rts
	endif

********************************************************************************
********************************************************************************
scrbcnt:
	bsr	hcnt
	bsr	vcnt
	rts

;-------------------------------------------------------------------------------

R10	equ	$00
R22	equ	$02
R56	equ	$04
R01	equ	$06
R05	equ	$08
R44	equ	$0a
R46	equ	$0c
R34	equ	$0e
R03	equ	$10
R17	equ	$12
RN1	equ	$14
RNT	equ	$ff

rateTable:
	dc.w	r10-rateTable,r22-rateTable
	dc.w	r56-rateTable,r01-rateTable
	dc.w	r05-rateTable,r44-rateTable
	dc.w	r46-rateTable,r34-rateTable
	dc.w	r03-rateTable,r17-rateTable
	dc.w	rn1-rateTable

 IFNZ 0
r10:	dc.b	2,2,2,2,1,1
r22:	dc.b	3,3,4,4,4,4
r56:	dc.b	9,9,9,9,10,10
r01:	dc.b	0,0,1,0,0,0
r05:	dc.b	1,1,0,1,1,1
r44:	dc.b	7,7,8,8,7,7
r46:	dc.b	8,8,7,7,8,8
r34:	dc.b	6,6,5,6,6,5
r03:	dc.b	0,1,1,1,0,0
r17:	dc.b	3,3,3,3,3,2
rn1:	dc.b	0,0,-1,0,0,0
 ENDIF

r10:	dc.b	2,2,2,2,2
r22	set	$
	dc.b	4,4,5,4,5
r56	set	$
	dc.b	11,11,11,11,12
r01	set	$
	dc.b	0,0,1,0,0
r05	set	$
	dc.b	1,1,1,1,1
r44	set	$
	dc.b	9,9,8,9,9
r46	set	$
	dc.b	9,9,9,9,10
r34	set	$
	dc.b	7,7,6,7,7
r03	set	$
	dc.b	0,1,1,1,0
r17	set	$
	dc.b	4,3,3,3,4
rn1	set	$
	dc.b	0,0,-1,0,0

;;;r10:	dc.b	2,2,2,2,2	@@@
;;;r22:	dc.b	4,4,5,4,5
;;;r56:	dc.b	11,11,11,11,12
;;;r01:	dc.b	0,0,1,0,0
;;;r05:	dc.b	1,1,1,1,1
;;;r44:	dc.b	9,9,8,9,9
;;;r46:	dc.b	9,9,9,9,10
;;;r34:	dc.b	7,7,6,7,7
;;;r03:	dc.b	0,1,1,1,0
;;;r17:	dc.b	4,3,3,3,4
;;;rn1:	dc.b	0,0,-1,0,0

;;;	even
;-------------------------------------------------------------------------------

hcnt:
	moveq	#0,d7
	moveq	#0,d6
	moveq	#0,d0
	move.b	lastFrameIndex,d2
	move.b	displayedScript,d0
	add.w	d0,d0
	move.w	hcnttable(pc,d0.w),d0
	jmp	hcnttable(pc,d0.w)
	
hcnttable:
	dc.w	?bump-hcnttable,?drop-hcnttable
	dc.w	?in-hcnttable,?strait-hcnttable,?sout-hcnttable
?drop
?bump
?in	
	moveq	#R10,d1
	cmpi.b	#1,d2
	blt.s	?setrate
	moveq	#R22,d1
	cmpi.b	#2,d2
	blt.s	?setrate
	moveq	#R56,d1	
	cmpi.b	#10,d2
	blt.s	?setrate
	moveq	#R22,d1
	cmpi.b	#11,d2
	blt.s	?setrate
	moveq	#R10,d1
	cmpi.b	#12,d2		
	blt.s	?setrate
;;	rts
?sout
?strait
	rts

?setrate:
	moveq	#0,d0
	moveq	#0,d2
	move.b	btimer,d0
	lea	rateTable,a0
	add.w	0(a0,d1.w),a0
	move.b	0(a0,d0.w),d2

	tst.b	switchlatch
	bne.s	?hhhh
	tst.b	bgswitch
	beq.s	?same
	bra.s	?1to2
?hhhh
	tst.b	bgswitch
	bne.s	?same
?2to1
	lea	hscrollbuff+2,a1
	bra.s	?norm
?1to2
	lea	hscrollbuff2+2,a1
	neg.w	d2
	bra.s	?norm
?same
	lea	hscrollbuff+2,a1
	tst.b	bgswitch
	beq.s	?norm
	lea	hscrollbuff2+2,a1
	neg.w	d2
?norm
	move.w	#256-1,d0
?looop	sub.w	d2,(a1)+
	add.l	#2,a1
	dbra	d0,?looop
	rts	

;-------------------------------------------------------------------------------
vcnt:
;	move.w	worldYY,oldWorldYY
	move.w	vscroll+2,oldWorldYY
	moveq	#0,d7
	moveq	#0,d0
	moveq	#0,d2
	move.b	lastFrameIndex,d2
	move.b	displayedScript,d0
	add.w	d0,d0
	move.w	vcnttable(pc,d0.w),d0
	jmp	vcnttable(pc,d0.w)
	
vcnttable:
	dc.w	?bump-vcnttable,?drop-vcnttable
	dc.w	?in-vcnttable,?strait-vcnttable,?sout-vcnttable

?in
?sout
	rts
?bump
	move.b	?btable(pc,d2.w),d1
	bpl.s	?setrate
	rts
?btable
	dc.b	RNT,RNT,RNT,RNT,RNT,RNT,RNT,RNT,RNT,RNT
	dc.b	R05,R05,R22,R56,R56,R56,R56,R56,R56,R44
	dc.b	R46,R34,R17,R03
?drop
	st	d7
	move.b	?dtable(pc,d2.w),d1
	bpl.s	?setrate
	rts
?dtable
	dc.b	RNT,RNT,RNT,RNT,RNT,RNT,RNT,RNT,RNT,RNT
	dc.b	RNT,R03,R17,R34,R46,R44,R56,R56,R56,R56
	dc.b	R56,R56,R22,R10
?strait
	tst.b	final
	bne.s	?sdone
	move.b	?stable(pc,d2.w),d1
	bpl.s	?setrate
?sdone	rts
?stable
	dc.b	R01,R01,RN1,RN1,R01,R01,RN1,RN1
	dc.b	R01,R01,RN1,RN1,R01,R01,RN1,RN1
	
?setrate
	moveq	#0,d0
	moveq	#0,d2
	move.b	btimer,d0
	lea	rateTable,a0
	add.w	0(a0,d1.w),a0
	move.b	0(a0,d0.w),d2

	tst.b	d7
	bpl.s	?sub
;	add.w	d2,worldYY
	add.w	d2,vscroll+2
	rts
?sub
;	sub.w	d2,worldYY
	sub.w	d2,vscroll+2
	rts
********************************************************************************
********************************************************************************


spitemactwkchk:
	lea	spitemswk,a1
	move.w	#119-1,d5
?loop:
	tst.b	(a1)			;actno
	beq.b	?jump
	lea	actwide(a1),a1
	dbra	d5,?loop
?jump:
	rts

spitemactwkchk2:
	movea.l	a0,a1
	move.w	#(spitemswk&$ffff)+actwide*119,d5
	sub.w	a0,d5
	lsr.w	#6,d5
	subq.w	#1,d5
	bcs.b	?jump
?loop:
	tst.b	(a1)			;actno
	beq.b	?jump
	lea	actwide(a1),a1
	dbra	d5,?loop
?jump:
	rts

********************************************************************************
********************************************************************************

spstats:
	move.b	r_no0(a0),d0
	bne.w	actionsub_	;@@@	bne.w	actionsub

	move.l	#statpat,patbase(a0)
	move.w	#$01fa,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#0,sprpri(a0)
	move.b	#1,r_no0(a0)
	bset	#af_manyspr,actflg(a0)

	moveq	#0,d1				; stat index
	tst.b	play_status
	beq.s	?not2pl
	addq	#6,d1
	tst.b	mdstatus
	bpl.s	?write
	addq	#1,d1
	bra.s	?write
?not2pl
	move.w	playermode,d1
	and.w	#3,d1
	tst.b	mdstatus
	bpl.s	?write
	addq	#3,d1
?write
	add.w	d1,d1
	moveq	#0,d2
	moveq	#0,d3
	lea	stattbl,a1
	lea	sprpositbl(a0),a2
	add.w	0(a1,d1.w),a1
	move.b	(a1)+,d3
	move.b	d3,manysprcnt(a0)
	subq	#1,d3
	moveq	#0,d0				; xposi
	move.b	(a1)+,d0
?loop
	move.w	d0,0(a2,d2.w)
	move.b	(a1)+,5(a2,d2.w)
	addq	#6,d2
	dbra	d3,?loop

	rts
stattbl:
	dc.w	s0-stattbl,s1-stattbl,s2-stattbl,s3-stattbl
	dc.w	s4-stattbl,s5-stattbl,s6-stattbl,s7-stattbl

s0:	dc.b	3,128,0,1,3
s1	set	$
	dc.b	1,212,0
s2	set	$
	dc.b	1,56,1
s3	set	$
	dc.b	3,128,0,2,3
s4	set	$
	dc.b	1,212,0
s5	set	$
	dc.b	1,56,2
s6	set	$
	dc.b	2,128,0,1
s7	set	$
	dc.b	2,128,0,2		

;;;s0:	dc.b	3,128,0,1,3	@@@
;;;s1:	dc.b	1,212,0
;;;s2:	dc.b	1,56,1
;;;s3:	dc.b	3,128,0,2,3
;;;s4:	dc.b	1,212,0
;;;s5:	dc.b	1,56,2
;;;s6:	dc.b	2,128,0,1
;;;s7:	dc.b	2,128,0,2		

statpat:
	dc.w	statpat00-statpat		; Sonic Stats
	dc.w	statpat01-statpat		; Miles	Stats
	dc.w	statpat02-statpat		; Tails Stats
	dc.w	statpat03-statpat		; Total

statpat00:
	dc.b	$00,$04
    ; sonic
	spno	$10,$0c,$a000,$a0
	spno	$10,$00,$a004,$c0
    ; sonic's ring
	spno	$18,$0d,$c00a,$98
	spno	$18,$01,$c03c,$b8
statpat01:
	dc.b	$00,$04
    ; miles
	spno	$10,$0c,$c005,$38
	spno	$10,$00,$c009,$58
    ; miles' ring
	spno	$18,$0d,$c00a,$30
	spno	$18,$01,$c03c,$50
statpat02:
	dc.b	$00,$04
    ; tails
	spno	$10,$0c,$c5aa,$38
	spno	$10,$00,$c5ae,$58
    ; tails ring
	spno	$18,$0d,$c00a,$30
	spno	$18,$01,$c03c,$50
statpat03:
	dc.b	$00,$02
    ; total
	spno	$10,$0f,$c026,$ec
	spno	$10,$03,$c036,$0c
 IFNZ 0

;
;	Map table
;
label:
; TAILS            Hsize 040 Vsize 008
	dc.b	$00,$02

	spno	$00,$0c,$c5aa,$00
	spno	$00,$00,$c5ae,$20

total:
	dc.b	$00,$02
	spno	$f0,$0f,$8026,$ec
	spno	$f0,$03,$8036,$0c

;
;	Map table
;
nssp00:
; S                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$003c,$fc

emblem:
	dc.b	$00,$01
	spno	$fc,$04,$803a,$f8
 ENDIF
********************************************************************************
********************************************************************************

INTROYSTOP	equ	$48		;72

spintro:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spintro_tbl(pc,d0.w),d1
	jmp	spintro_tbl(pc,d1.w)
spintro_tbl:
	dc.w	spintroinit-spintro_tbl		;0
	dc.w	spintromove-spintro_tbl		;1
	dc.w	spintrowait-spintro_tbl		;2
	dc.w	spintrobreak-spintro_tbl	;3
	dc.w	splite-spintro_tbl		;4
	dc.w	spwaitagain-spintro_tbl		;5

;-------------------------------------------------------------------------------

spintrobreak:
	moveq	#0,d0
	move.b	direc(a0),d0
	bsr	sinset
	muls	mspeed(a0),d0
	muls	mspeed(a0),d1
	asr.w	#8,d0
	asr.w	#8,d1
	add.w	d1,xposi(a0)
	add.w	d0,yposi(a0)
	
	cmp.w	#0,xposi(a0)
	blt	frameout_	;@@@	blt	frameout
	cmp.w	#256,xposi(a0)
	bgt	frameout_	;@@@	bgt	frameout
	cmp.w	#0,yposi(a0)
	blt	frameout_	;@@@	blt	frameout
actionsub_:			;@@@
	jmp	actionsub	;@@@	bra	actionsub
 
;-------------------------------------------------------------------------------
spintroinit:
	tst.b	play_status
	beq.s	?cnt
	move.w	#PLAYERVSMESSAGE,d0
	jsr	MakeMessage	;@@@	bsr	MakeMessage
?cnt
	move.w	#128,xposi(a0)
	move.w	#-64,yposi(a0)
	move.w	#$100,yspeed(a0)
	move.l	#startpat,patbase(a0)
	move.w	#$038a,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#word,r_no0(a0)

;-------------------------------------------------------------------------------
spintromove:
	jsr	speedset2	;@@@	bsr	speedset2
	cmpi.w	#INTROYSTOP,yposi(a0)
	blt.w	actionsub_	;@@@	blt.w	actionsub
	move.w	#0,yspeed(a0)
	move.w	#INTROYSTOP,yposi(a0)
	move.b	#word*2,r_no0(a0)
	move.b	#15,timer(a0)
	jmp	actionsub	;@@@	bra	actionsub

;-------------------------------------------------------------------------------
spintrowait:
	sub.b	#1,timer(a0)
	bne	actionsub_	;@@@	bne	actionsub
;;	bra.s	makeparts

;-------------------------------------------------------------------------------
makeparts:
	moveq	#7-1,d6
	lea	startpat02,a2
	moveq	#2,d3
	move.w	#8,mspeed(a0)
	move.b	#word*3,r_no0(a0)
?loop0
	bsr	spitemactwkchk
	bne.s	?cnt
	moveq	#0,d0
	move.w	#$40/4-1,d1
?loop1
	move.l	(a0,d0.w),(a1,d0.w)
	addq.w	#4,d0
	dbra	d1,?loop1
	
	move.b	d3,patno(a1)
	addq	#1,d3
	move.w	#-40,d2
	move.w	8(a2),d1
	bsr	atan
	move.b	d0,direc(a1)
	lea	10(a2),a2
?cnt
	dbra	d6,?loop0
?end
	move.b	#word*5,r_no0(a0)
	move.w	#30,timer(a0)
	rts

;-------------------------------------------------------------------------------
spwaitagain:
	sub.w	#1,timer(a0)
	bpl.s	?done

	tst.b	play_status
	beq.s	?cnt
	move.w	#MOSTWINSMESSAGE,d0
	jsr	MakeMessage	;@@@	bsr	MakeMessage
	bra.s	?join
?cnt
	jsr	InitGetMessage	;@@@	bsr	InitGetMessage
?join
	st	introFlag
	jmp	frameout	;@@@	bra	frameout
?done	rts

frameout_:			;@@@
	jmp	frameout	;@@@

;-------------------------------------------------------------------------------

splite:
	rts

;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
startpat:
	dc.w	startpat00-startpat	; the whole thing
	dc.w	startpat01-startpat	; the light
	dc.w	startpat02-startpat	; flag
	dc.w	startpat03-startpat	; s
	dc.w	startpat04-startpat	; t
	dc.w	startpat05-startpat	; a
	dc.w	startpat06-startpat	; r
	dc.w	startpat07-startpat	; t
	dc.w	startpat08-startpat	; flag flipped
	

startpat00:
	dc.b	$00,$07
    ; left flag
	spno	$00,$0f,$a000,$b8
    ; start
	spno	$00,$07,$a010,$d8		; s
	spno	$00,$07,$a018,$e8		; t
	spno	$00,$07,$a020,$f8		; a
	spno	$00,$07,$a028,$08		; r
	spno	$00,$07,$a018,$18		; t
    ; right flag
	spno	$00,$0f,$a800,$28

startpat01:
;;	dc.b	$00,$01
;;	spno	$f8,$05,$804c,$f8		; light

startpat02:
	dc.b	$00,$01
	spno	$00,$0f,$a000,$b8		; flag
startpat03:
	dc.b	$00,$01
	spno	$00,$07,$a010,$d8		; s
startpat04:
	dc.b	$00,$01
	spno	$00,$07,$a018,$e8		; t
startpat05:
	dc.b	$00,$01
	spno	$00,$07,$a020,$f8		; a
startpat06:
	dc.b	$00,$01
	spno	$00,$07,$a028,$08		; r
startpat07:
	dc.b	$00,$01
	spno	$00,$07,$a018,$18		; t
startpat08:
	dc.b	$00,$01
	spno	$00,$0f,$a800,$28		; flag



********************************************************************************
********************************************************************************
	
spnumpat:
	dc.w	spnumpat00-spnumpat,spnumpat01-spnumpat
	dc.w	spnumpat02-spnumpat,spnumpat03-spnumpat
	dc.w	spnumpat04-spnumpat,spnumpat05-spnumpat
	dc.w	spnumpat06-spnumpat,spnumpat07-spnumpat
	dc.w	spnumpat08-spnumpat,spnumpat09-spnumpat
	dc.w	spnumpat10-spnumpat

spnumpat00:
	dc.b	$00,$01
	spno	$f8,$01,$8012,$fc
spnumpat01:
	dc.b	$00,$01
	spno	$f8,$01,$8014,$fc
spnumpat02:
	dc.b	$00,$01
	spno	$f8,$01,$8016,$fc
spnumpat03:
	dc.b	$00,$01
	spno	$f8,$01,$8018,$fc
spnumpat04:
	dc.b	$00,$01
	spno	$f8,$01,$801a,$fc
spnumpat05:
	dc.b	$00,$01
	spno	$f8,$01,$801c,$fc
spnumpat06:
	dc.b	$00,$01
	spno	$f8,$01,$801e,$fc
spnumpat07:
	dc.b	$00,$01
	spno	$f8,$01,$8020,$fc
spnumpat08:
	dc.b	$00,$01
	spno	$f8,$01,$8022,$fc
spnumpat09:
	dc.b	$00,$01
	spno	$f8,$01,$8024,$fc
 ; Emblem
spnumpat10:
	dc.b	$00,$01
	spno	$fc,$04,$803a,$f8


********************************************************************************
********************************************************************************

springcount:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	spring_tbl(pc,d0.w),d1
	jmp	spring_tbl(pc,d1.w)
spring_tbl:
	dc.w	springinit-spring_tbl
	dc.w	springupdate-spring_tbl
	dc.w	sptotalupdate-spring_tbl
	dc.w	spemblemupdate-spring_tbl

;-------------------------------------------------------------------------------
springinit:
	move.b	#word,r_no0_ms(a0)
	move.l	#spnumpat,patbase(a0)
	move.w	#$41fa,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	bset	#af_manyspr,actflg(a0)
	move.b	#2,manysprcnt(a0)

	move.w	#32,d0
	moveq	#0,d1

	lea	sprpositbl(a0),a1
	move.w	#72,(a1)
	move.w	d0,2(a1)
	move.w	d1,4(a1)
	move.w	#224,6(a1)
	move.w	d0,8(a1)
	move.w	d1,10(a1)

 ; Set up the y values
	move.w	d0,14(a1)
	move.w	d0,20(a1)
	move.w	d0,26(a1)
	move.w	d0,32(a1)

	tst.b	play_status
	bne.s	?emblem
	cmp.w	#0,playermode
	beq.s	?cnt
	sub.b	#1,manysprcnt(a0)		; reset # of sprites
	move.w	#148,(a1)			; reset xposition
	rts
?cnt
	bsr	spitemactwkchk
	bne.s	?done
	move.b	#springcount_act,(a1)
	move.b	#word*2,r_no0_ms(a1)
	move.l	#spnumpat,patbase(a1)
	move.w	#$41fa,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	bset	#af_manyspr,actflg(a1)
	move.b	#1,manysprcnt(a1)

	lea	sprpositbl(a1),a2
	move.w	#128,(a2)
	move.w	d0,2(a2)
	move.w	d1,4(a2)

 ; Set up the y values
	move.w	d0,8(a2)
	move.w	d0,14(a2)
?done
	rts	

?emblem
	bsr	spitemactwkchk
	bne.s	?done
	move.b	#springcount_act,(a1)
	move.b	#word*3,r_no0_ms(a1)
	move.l	#spnumpat,patbase(a1)
	move.w	#$41fa,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	bset	#af_manyspr,actflg(a1)
	move.b	#0,manysprcnt(a1)
	lea	sprpositbl(a1),a2

	move.w	#44,d0
	move.w	#10,d1
	move.w	d0,2(a2)
	move.w	d1,4(a2)
	move.w	d0,8(a2)
	move.w	d1,10(a2)
	move.w	d0,14(a2)
	move.w	d1,16(a2)
	rts
;-------------------------------------------------------------------------------
springupdate:
	moveq	#0,d0
	moveq	#0,d3			; the number of sprites
	moveq	#0,d5
	lea	sprpositbl(a0),a1
	move.l	a1,a2
	addq	#5,a2

	cmp.w	#2,playermode
	beq.s	?fox

	move.b	spsonicwk+ringcount,d0
	beq.s	?next
	addq	#1,d3
	move.b	d0,(a2)
	lea	6(a2),a2
?next	move.b	spsonicwk+ringcount+1,d0
	tst.b	d3			; if 100's place is set
	bne.s	?set			; set us regardless
	tst.b	d0			; otherwise, check to see
	beq.s	?next2			; if we need to be set
?set
	addq	#1,d3
	move.b	d0,(a2)
	lea	6(a2),a2
?next2	addq	#1,d3
	move.b	spsonicwk+ringcount+2,(a2)
	lea	6(a2),a2

	move.w	d3,d4
	subq	#1,d4
	move.w	#72,d1
	tst.w	playermode
	beq.s	?loop0
	add.w	#84,d1
?loop0	move.w	d1,0(a1,d5.w)
	add.w	#8,d1
	addq	#6,d5
	dbra	d4,?loop0

	cmp.w	#1,playermode
	beq.s	?done
?fox	
	moveq	#0,d0
	moveq	#0,d4
	move.b	spmileswk+ringcount,d0
	beq.s	?next3
	addq	#1,d4
	move.b	d0,(a2)
	lea	6(a2),a2
?next3	move.b	spmileswk+ringcount+1,d0
	tst.b	d4			; if 100's place is set
	bne.s	?set2	 		; set us regardless
	tst.b	d0			; otherwise, check to see
	beq.s	?next4			; if we need to be set
?set2
	addq	#1,d4
	move.b	d0,(a2)
	lea	6(a2),a2
?next4	move.b	spmileswk+ringcount+2,(a2)
	addq	#1,d4
	
	add.w	d4,d3
	subq	#1,d4
	move.w	#224,d1
	tst.w	playermode
	beq.s	?loop1
	sub.w	#68,d1
?loop1	move.w	d1,0(a1,d5.w)
	add.w	#8,d1
	addq	#6,d5
	dbra	d4,?loop1
?done
	move.b	d3,manysprcnt(a0)
	jmp	actionsub	;@@@	bra	actionsub

;-------------------------------------------------------------------------------

sptotalupdate:
	moveq	#0,d0
	moveq	#0,d1
	moveq	#0,d2
	moveq	#1,d3

	move.b	spsonicwk+ringcount+2,d0
	add.b	spmileswk+ringcount+2,d0
	move.b	spsonicwk+ringcount+1,d1
	add.b	spmileswk+ringcount+1,d1
	move.b	spsonicwk+ringcount,d2
	add.b	spmileswk+ringcount,d2

	cmp.b	#10,d0
	bcs.s	?n1
	addq	#1,d1
	sub.b	#10,d0
?n1	tst.b	d1
	beq.s	?chkhigh
	cmp.b	#10,d1
	bcs.s	?msch
	add.b	#1,d2
	sub.b	#10,d1
?msch	addq	#1,d3
	tst.b	d2
	beq.s	?write
	addq	#1,d3
	bra.s	?write
?chkhigh
	tst.b	d2
	beq.s	?write
	addq	#2,d3
?write
	lea	sprpositbl(a0),a1
	move.b	d3,manysprcnt(a0)
	cmp.b	#2,d3
	blt.s	?one
	beq.s	?two
?three
	move.w	#120,(a1)
	move.b	d2,5(a1)
	move.w	#128,6(a1)
	move.b	d1,11(a1)
	move.w	#136,12(a1)
	move.b	d0,17(a1)
	jmp	actionsub	;@@@	bra.w	actionsub
?one
	move.w	#128,(a1)
	move.b	d0,5(a1)
	jmp	actionsub	;@@@	bra.w	actionsub
?two
	move.w	#124,(a1)
	move.b	d1,5(a1)
	move.w	#132,6(a1)
	move.b	d0,11(a1)
	jmp	actionsub	;@@@	bra	actionsub
;-------------------------------------------------------------------------------
spemblemupdate:
	move.b	emblemFlag,d0
	bne.s	?cnt
	rts
?cnt
	lea	sprpositbl(a0),a1
	moveq	#0,d2
	move.b	d0,d1
	and.b	#$f0,d0
	beq.s	?miles
	addq	#1,d2
	move.w	#32,(a1)
	lea	6(a1),a1
	sub.b	#$10,d0
	beq.s	?miles
	addq	#1,d2
	move.w	#48,(a1)
	lea	6(a1),a1
	sub.b	#$10,d0
	beq.s	?miles
	addq	#1,d2
	move.w	#64,(a1)
	bra.s	?out
?miles
	and.b	#$f,d1
	beq.s	?out
	addq	#1,d2
	move.w	#128+7*8,(a1)
	lea	6(a1),a1
	sub.b	#1,d1
	beq.s	?out
	addq	#1,d2
	move.w	#128+9*8,(a1)
	lea	6(a1),a1
	sub.b	#1,d1
	beq.s	?out
	addq	#1,d2
	move.w	#128+11*8,(a1)
?out
	move.b	d2,manysprcnt(a0)
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************
********************************************************************************

HugPlayfield:
	move.b	btimer,d0
	cmp.b	numOfWaits,d0
	beq.s	?out
	rts
?out
	moveq	#0,d0
	move.b	framename,d0
	add.w	d0,d0
	lea	HugTable(pc,d0.w),a2
	move.b	(a2)+,d0

	tst.b	bgflipped
	beq.s	?norm
	neg.b	d0
?norm
	ext.w	d0
	add.w	#128,d0
	move.w	d0,cxposi
	move.b	(a2),d0
	ext.w	d0
	add.w	#54,d0
	move.w	d0,cyposi
	rts

HugTable:
	; x,y offsets from center
	; Bump
	dc.b	19,0,19,0,19,0,19,0,9,-10,0,-28,0,-28,0,-32
	dc.b	0,-36,0,-42,0,-16,0,6,0,14,0,16,0,18,0,18,9,18
	; Cycle
	dc.b	0,0,0,0,0,0,0,0
	; Drop
	dc.b	19,0,19,0,19,0,19,0,11,12,0,12,0,18,0,10,0,8,0,2
	dc.b	0,16,0,-32,0,-31,0,-30,0,-27,0,-24,0,-14
 	; Intro.
	dc.b	19,0,19,0,19,0,19,0,19,0,19,0,19,0,19,0,19,0,19,0
	dc.b	11,0,0,0,0,0,0,0,0,0,0,0,0,0,3,0
;;;	even


********************************************************************************
********************************************************************************

; spstageno : high byte = stageno, low byte = checkpoint number
; returns 
; d1 = the number of rings in correct format for InitMessage
; d2 = the number -1 of nibbles
; uses d0
;
GetRingCount:
	moveq	#0,d1
	moveq	#1,d2
	move.w	spstageno,d0
	move.b	d0,d1
	lsr.w	#8,d0
	add.w	d0,d0
	add.w	d0,d0
	add.w	d1,d0
	tst.w	playermode
	bne.s	?more
	move.b	rctable(pc,d0.w),d1
	bra.s	?join
?more
	move.b	rctable2(pc,d0.w),d1
?join
	move.w	d1,numneeded
	moveq	#0,d0
	cmp.w	#100,d1
	blt.s	?ten
	addq	#1,d2
	sub.w	#100,d1
	move.w	#$100,d0
	cmp.w	#100,d1
	blt.s	?ten
	sub.w	#100,d1
	add.w	#$100,d0
?ten
	divu	#10,d1
	lsl.w	#4,d1
	or.b	d1,d0
	swap	d1
	or.b	d1,d0
	move.w	d0,d1

	add.w	#1,spstageno		; inc. the checkpoint number
	rts

rctable:
 ; 1pl + mode
	dc.b	40,80,140,120			; stage 0
	dc.b	50,100,140,150			; stage 1
	dc.b	60,110,160,170			; stage 2
	dc.b	40,100,150,160			; stage 3
	dc.b	55,110,200,200			; stage 4
	dc.b	80,140,220,220			; stage 5
	dc.b	100,190,210,210			; stage 6

rctable2:
 ; 1pl mode
	dc.b	30,70,130,110			; stage 0
	dc.b	50,100,140,140			; stage 1
	dc.b	50,110,160,160			; stage 2
	dc.b	40,110,150,150			; stage 3
	dc.b	50,90,160,160			; stage 4
	dc.b	80,140,210,210			; stage 5
	dc.b	100,150,190,190			; stage 6

********************************************************************************
********************************************************************************

spcolormap:
	dc.w	27,28,29,30,31,32,33,34,35,36

setstage:
	clr.b	spstageno+1		; check point number
	move.b	#-1,itemIndex
	move.w	#0,plring
	move.w	#0,pl2ring
	move.b	#0,ringperfect
	move.b	#0,chaoscnt
	move.b	#4,starCounter2
	
	lea	specialring00,a2
	moveq	#0,d0
	move.w	d0,(a2)+
	move.w	d0,(a2)+
	move.w	d0,(a2)+
	move.w	d0,(a2)+
	move.w	d0,(a2)+
	move.w	d0,(a2)+

	
	moveq	#24,d0			; special stage color set 1'st 3 palettes
	bsr.w	colorset
	lea	spcolormap,a1
	moveq	#0,d0
	move.b	spstageno,d0

;;	tst.b	play_status
;;	beq.s	?cnt
;;	cmp.b	#3,d0			; TEMP **
;;	bcs.s	?temp			; TEMP **
;;	move.b	#0,d0			; TEMP **
;;?temp					; TEMP **
;;	addq	#4,d0
;;?cnt
?cnt
	add.w	d0,d0
	move.w	d0,d1

	tst.b	play_status
	beq.s	?cnt2
	cmp.b	#4,d0
	bcs.s	?cnt2
	add.w	#3*2,d0
	
?cnt2
;;	tst.b	play_status
;;	beq.s	?cnt2
;;	add.w	#2*3,d0
;;?cnt2
	move.w	0(a1,d0.w),d0
	bsr.w	colorset

	lea	itemTable,a0
	add.w	0(a0,d1.w),a0			; correct item list
	move.l	a0,itemPointer
	lea	pathTable,a0
	add.w	0(a0,d1.w),a0
	move.l	a0,pathPointer
	rts
	
;;	include	pathdata.lib

;------------------------------------------------------------------------------
spasc:
	dc.w	_A,_C,_D,_G,_H,_I,_L,_M,_P,_R,_S,_T,_U,_W,_p,EOD
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
