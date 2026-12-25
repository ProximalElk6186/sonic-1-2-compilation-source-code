;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
	include	spequ.lib
;;;	list

	xdef	bspring,spbomb,sprngfly
	xdef	spgoal,spchkpt,InitGetMessage,MakeMessage,MakeToGoMessage

	xref	actionsub,sinset,frameout,shadowpat,spplaywrtpat,dmactrset
	xref	random,speedset,patchg,flashout,spnumpat,atan
	xref	cycle17,drop08,GetRingCount,spitemactwkchk,spitemactwkchk2
	xref	bgmset,soundset

dist		equ	$30	;4
ringptr		equ	$34
shadowptr	equ	$34
shadowdieflag	equ	$2a
shadowoffset	equ	$2b
speed		equ	$38	;2
seekflag	equ	$2a
hoffset		equ	$3a
voffset		equ	$3b

********************************************************************************
spbomb:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spbomb_move_tbl(pc,d0.w),d1
	jmp	spbomb_move_tbl(pc,d1.w)
spbomb_move_tbl:
	dc.w	spbombinit-spbomb_move_tbl
	dc.w	spbombmove-spbomb_move_tbl
	dc.w	spshadow-spbomb_move_tbl
	dc.w	spexplode-spbomb_move_tbl
spbombinit:
	addq.b	#word,r_no0(a0)
	move.w	#$0080-1,xposi(a0)	
	move.w	#$0058,yposi(a0)	
	move.l	#spbombpat,patbase(a0)
	move.w	#$238a,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#2,colino(a0)
	move.b	#-1,bombpatno

	tst.b	direc(a0)
	bmi.s	spbombmove
	bsr	getashadow

spbombmove:
	bsr	CheckSpeed
	bsr	UpdateItemPosi
	lea	spbombchg,a1
	bsr	ItemPatChg
	tst.b	actflg(a0)
	bpl.s	?cnt
	bsr	explodecheck
	bra	actionsub_	;@@@	bra	actionsub
?cnt
	rts

	xref	soundset2

SD_BOMBEXP	equ	$cb
RINGRANGE	equ	10
BOMBRANGE	equ	8

explodecheck:
	move.w	#BOMBRANGE,d6
	bsr	CheckColiToPly
	bcc.s	?out
	move.b	#1,colicnt(a1)		; to player hit info set
	move.w	#SD_BOMBEXP,d0			; explosion sound
	jsr	soundset2
	move.b	#word*3,r_no0(a0)
	move.b	#0,patcnt(a0)
	move.b	#0,pattim(a0)

	move.l	shadowptr(a0),d0
	beq.s	?out
	move.l	#0,shadowptr(a0)
	move.l	d0,a1
	st	shadowdieflag(a1)
?out
	rts


spexplode:
	move.b	#10,mstno(a0)
	move.w	#$42b5,sproffset(a0)
	bsr	CheckPriSwitch
	bsr	CheckSpeed
	bsr	UpdateItemPosi
	lea	spbombchg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra	actionsub_	;@@@	bra	actionsub

CheckPriSwitch:
	cmp.w	#4,dist(a0)
	bcc.s	?out
	move.b	#1,sprpri(a0)
?out
	rts
********************************************************************************

bspring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spring_move_tbl(pc,d0.w),d1
	jmp	spring_move_tbl(pc,d1.w)
spring_move_tbl:
	dc.w	springinit-spring_move_tbl
	dc.w	springmove-spring_move_tbl
	dc.w	spshadow-spring_move_tbl
	dc.w	spglint-spring_move_tbl
springinit:
	addq.b	#word,r_no0(a0)

	move.w	#$0080-1,xposi(a0)	
	move.w	#$0058,yposi(a0)	
	move.l	#springpat,patbase(a0)
	move.w	#$6322,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#1,colino(a0)

	tst.b	direc(a0)
	bmi.s	springmove
	bsr	getashadow

springmove:
	bsr	CheckSpeed
	bsr	UpdateItemPosi
	bsr	ringPickChk
	lea	springchg,a1
	bsr	ItemPatChg
	tst.b	actflg(a0)
	bmi	actionsub_	;@@@	bmi	actionsub
	rts

spglint:
	move.b	#10,mstno(a0)
	move.w	#$477f,sproffset(a0)
	bsr	CheckPriSwitch
	bsr	CheckSpeed
	bsr	UpdateItemPosi
	lea	springchg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra	actionsub_	;@@@	bra	actionsub

***********************************************************************************
ringPickChk:
	move.w	#RINGRANGE,d6
	bsr	CheckColiToPly
	bcc.s	?ret
;;	bset	#cd_die,cddat(a0)
;;	bne.s	?ret
	cmpa.l	#spsonicwk,a1
	bne.s	?miles
	addq.w	#1,plring
	bra.s	?join
?miles	addq.w	#1,pl2ring
?join
	addq.b	#1,ringcount+2(a1)
	cmp.b	#10,ringcount+2(a1)
	blt.s	?out
	addq.b	#1,ringcount+1(a1)
	move.b	#0,ringcount+2(a1)
	cmp.b	#10,ringcount+1(a1)
	blt.s	?out
	addq.b	#1,ringcount(a1)
	move.b	#0,ringcount+1(a1)
?out
	move.b	#word*3,r_no0(a0)
	move.l	shadowptr(a0),d0
	beq.s	?sound
	move.l	#0,shadowptr(a0)
	move.l	d0,a1
	st	shadowdieflag(a1)
?sound
	move.w	#$b5,d0			; ring get sound
	jsr	soundset2
?ret
	rts


********************************************************************************


	IFNZ	0

spcolitable
	dc.b	$00,$00			; dummy
	dc.b	$0c,$0c			; ring
	dc.b	$0a,$0a			; bomb
	dc.b	$18,$10			; enemy

	ENDIF

CheckColiToPly:
;	check collision to player
;	if detected, return CY (a1 is player work)

	cmp.b	#8,mstno(a0)
	bne.s	?not
	tst.b	colino(a0)
	beq.s	?not
	lea	spsonicwk,a2
	lea	spmileswk,a3
	move.w	rad(a2),d0
	cmp.w	rad(a3),d0
	bcs.s	?j1
	move.l	a3,a1
	bsr	cctp
	bcs.s	?ret
	move.l	a2,a1
	bra	cctp
?j1
	move.l	a2,a1
	bsr	cctp
	bcs.s	?ret
	move.l	a3,a1
	bra	cctp
?not
	move	#0,ccr
?ret
	rts

cctp:
	tst.b	(a1)			; NEW BILL
	beq.s	?not			; END NEW
	cmp.b	#word,r_no0(a1)		; normal moving ?
	bne.s	?not
	tst.b	r_no1(a1)
	bne.s	?not			; hitting ?
	move.b	direc(a1),d0
	move.b	direc(a0),d1
	move.b	d1,d2
	add.b	d6,d1
	bcs.s	?round
	sub.b	d6,d2
	bcs.s	?rnd2
	cmp.b	d1,d0
	bcc.s	?not
	cmp.b	d2,d0
	bcc.s	?found
	bra.s	?not
?round
	sub.b	d6,d2
?rnd2
	cmp.b	d1,d0
	bcs.s	?found
	cmp.b	d2,d0
	bcc.s	?found
?not
	move	#0,ccr
	rts
?found
	clr.b	colino(a0)
	move	#1,ccr		; carry set
	rts

************************************************************************

CheckSpeed:
	btst	#cd_die,cddat(a0)
	bne.s	?frameout
	cmp.b	#4,btimer			; 4
	bne.s	?cnt
	sub.l	#$cccc,dist(a0)
	ble.s	?frameout
	bra.s	?join
?cnt
	sub.l	#$cccd,dist(a0)			;$cccd*5 = about 4
	ble.s	?frameout
?join
	cmp.b	#10,mstno(a0)
	beq.s	?done
	move.w	dist(a0),d0
	cmp.w	#29,d0
	ble.s	?ok
	moveq	#30,d0
?ok
	move.b	intervalTable(pc,d0.w),mstno(a0)
?done
	rts
?frameout
	move.l	(sp)+,d0
	move.l	shadowptr(a0),d0
	beq	frameout_	;@@@	beq	frameout
	move.l	d0,a1
	st	shadowdieflag(a1)
frameout_:	jmp	frameout	;@@@	bra.w	frameout
	

intervalTable:	
	dc.b	$09,$09,$09,$08,$08,$07,$07,$06
	dc.b	$06,$05,$05,$04,$04,$03,$03,$03
	dc.b	$02,$02,$02,$01,$01,$01,$01,$01
	dc.b	$01,$01,$01,$01,$01,$01,$00
;;;	even

UpdateItemPosi:
	move.w	d7,-(sp)
	moveq	#0,d2
	moveq	#0,d3
	moveq	#0,d4
	moveq	#0,d5
	moveq	#0,d6
	moveq	#0,d7
	
	move.l	itemTablePointer,a1
	move.w	dist(a0),d0			; if dist is > max dist
	beq.w	?noshow
	cmp.w	(a1)+,d0			; don't display item
	bgt.w	?noshow
	subq	#1,d0
	add.w	d0,d0				; *6
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0	

	tst.b	bgflipped
	bne.w	?flipped

	move.b	4(a1,d0.w),d6			; angle 1
	move.b	5(a1,d0.w),d7			; angle 2
	beq.s	?nocheck			; if 0, no check
	move.b	direc(a0),d1			; if our angle is between
	cmp.b	d6,d1				; angle1 and angle2, don't
	bcs.s	?nocheck			; display this item.
	cmp.b	d7,d1
	bcs.s	?noshow
?nocheck
	move.b	0(a1,d0.w),d2			; x_center
	move.b	2(a1,d0.w),d4			; x_radius
	move.b	3(a1,d0.w),d5			; y_radius
	move.b	1(a1,d0.w),d3			; y_center
?join	
	bpl.s	?c0				; y_center can be neg.
	cmp.b	#72,d3				; if y < -72, then it 
	bcs.s	?c0				; is a pos. number,
	ext.w	d3				; otherwise it's neg.
?c0				
	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr	sinset
	muls	d4,d1
	muls	d5,d0
	asr.l	#8,d0
	asr.l	#8,d1
	add.w	d2,d1
	add.w	d3,d0
	move.w	d1,xposi(a0)
	move.w	d0,yposi(a0)
    ; Update 
	move.l	shadowptr(a0),d0
	beq.s	?skip
	move.l	d0,a1
	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr	sinset
	move.w	d4,d7				; xrad
	lsr.w	#2,d7
	add.w	d7,d4
	muls	d4,d1
	move.w	d5,d7
	asr.w	#2,d7
	add.w	d7,d5
	muls	d5,d0
	asr.l	#8,d0
	asr.l	#8,d1
	add.w	d2,d1
	add.w	d3,d0
	move.w	d1,xposi(a1)
	move.w	d0,yposi(a1)
?skip
	ori.b	#$80,actflg(a0)			; do display
?out
	move.w	(sp)+,d7
	rts
?noshow
	andi.b	#$7f,actflg(a0)			; don't display
	bra.s	?out

?flipped
	move.b	#$80,d1
	move.b	4(a1,d0.w),d6			; angle 1	low becomes high
	move.b	5(a1,d0.w),d7			; angle 2	high becomes low
	beq.s	?nc2
	sub.w	d1,d6
	sub.w	d1,d7
	neg.w	d6
	neg.w	d7
	move.b	direc(a0),d1			; if our angle is between
	cmp.b	d7,d1				; angle1 and angle2, don't
	bcs.s	?nc2				; display this item.
	cmp.b	d6,d1
	bcs.s	?noshow
?nc2
	move.b	0(a1,d0.w),d2			; x_center
	move.b	2(a1,d0.w),d4			; x_radius
	move.b	3(a1,d0.w),d5			; y_radius
	sub.w	#$100,d2			; adjust x_center for flip
	neg.w	d2
	move.b	1(a1,d0.w),d3			; y_center
	bra.w	?join



getashadow:
	jsr	spitemactwkchk2	;@@@	bsr	spitemactwkchk2
	bne.w	?out
?found
	move.l	a0,ringptr(a1)
	move.b	(a0),(a1)
	move.b	#word*2,r_no0(a1)
	move.l	#shadowpat,patbase(a1)
	move.w	#$623c,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#5,sprpri(a1)
	move.b	direc(a0),d0
	cmp.b	#$10,d0
	bgt.s	?c0
	bset	#af_lrrev,actflg(a1)
	move.b	#2,shadowoffset(a1)
	move.l	a1,shadowptr(a0)
	rts
?c0	cmpi.b	#$30,d0
	bgt.s	?c1
	bset	#af_lrrev,actflg(a1)
	move.b	#1,shadowoffset(a1)
	move.l	a1,shadowptr(a0)
	rts
?c1	cmpi.b	#$50,d0
	bgt.s	?c2
	move.b	#0,shadowoffset(a1)
	move.l	a1,shadowptr(a0)
	rts
?c2	cmpi.b	#$70,d0
	bgt.s	?c3
	move.b	#1,shadowoffset(a1)
	move.l	a1,shadowptr(a0)
	rts
?c3	move.b	#2,shadowoffset(a1)
	move.l	a1,shadowptr(a0)
?out
	rts

shadowoffsets:
	dc.w	0,24,20,20,20,0

spshadow:
	tst.b	shadowdieflag(a0)
	bne.w	?frameout
	move.l	ringptr(a0),a1			; our associated object
	tst.b	actflg(a1)
	bmi.s	?cnt
	rts
?cnt
	moveq	#9,d0
	sub.b	mstno(a1),d0
	add.b	#1,d0
	cmp.b	#10,d0
	bne.s	?here
	move.w	#9,d0
?here
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	moveq	#0,d1
	move.b	shadowoffset(a0),d1
	beq.s	?zero
	cmp.b	#1,d1
	beq.s	?one
?two	add.w	d1,d0
	move.w	#$629c,sproffset(a0)
	bra.s	?out
?one	add.w	d1,d0
	move.w	#$6262,sproffset(a0)
	bra.s	?out
?zero	add.w	d1,d0
	move.w	#$623c,sproffset(a0)
?out	move.b	d0,patno(a0)
	bra.w	actionsub_	;@@@	bra.w	actionsub

?frameout
	jmp	frameout	;@@@	bra	frameout
ItemPatChg:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	moveq	#0,d0
	move.b	mstno(a0),d0
	add.w	d0,d0
	adda.w	(a1,d0.w),a1
	move.b	(a1),pattim(a0)
	;
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	1(a1,d1.w),d0
	bpl.s	?subend
	move.b	#0,patcnt(a0)
	move.b	1(a1),d0
?subend:
	andi.b	#$7f,d0
	move.b	d0,patno(a0)
	move.b	cddat(a0),d1
	andi.b	#$03,d1
	andi.b	#$fc,actflg(a0)
	or.b	d1,actflg(a0)

	addq.b	#1,patcnt(a0)
?end:
	rts

********************************************************************************
********************************************************************************
	
eventbl:
	dc.b	$38,$48,$2a,$56,$1c,$64,$0e,$72,$00,$80
oddtbl:
	dc.b	$40,$30,$50,$20,$60,$10,$70,$00,$80
;;;	even

sprngfly:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	sprngfly_move_tbl(pc,d0.w),d1
	jmp	sprngfly_move_tbl(pc,d1.w)
sprngfly_move_tbl:
	dc.w	sprngflyinit-sprngfly_move_tbl
	dc.w	sprngflymove-sprngfly_move_tbl

sprngflyinit:
	move.l	actwkadr(a0),a3
	moveq	#0,d1
	move.b	ringcount+1(a3),d1
	beq.s	?moreorless
	sub.b	#1,ringcount+1(a3)
	move.w	#10,d1
	bra.s	?even
?moreorless
	move.b	ringcount(a3),d1
	beq.s	?less
	sub.b	#1,ringcount(a3)
	move.b	#9,ringcount+1(a3)
	move.w	#10,d1
	bra.s	?even
?less
	move.b	ringcount+2(a3),d1
	beq.s	springflymake
	move.b	#0,ringcount+2(a3)
	btst	#0,d1
	beq.s	?even
?odd	
	lea	oddtbl,a2
	bra.s	springflymake
?even
	lea	eventbl,a2

springflymake:
	cmp.b	#play01_act,(a3)
	bne.s	?miles
	sub.w	d1,plring
	bra.s	?join
?miles
	sub.w	d1,pl2ring
?join

		move.w	d1,d2
		subq	#1,d2
		bmi.w	frameout_	;@@@		bmi.s	frameout
		move.l	a0,a1
		bra.s	?in
?loop		jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
		bne.s	?next
?in
		move.b	#sprngfly_act,(a1)
		move.b	#word,r_no0(a1)
		move.l	#springpat,patbase(a1)
		move.w	#$6322,sproffset(a1)
		move.b	#af_scra,actflg(a1)
		move.b	#5,sprpri(a1)
		move.b	#0,colino(a1)
		move.b	#8,mstno(a1)
		move.w	xposi(a3),xposi(a1)
		move.w	yposi(a3),yposi(a1)
		move.b	direc(a3),d0
		add.b	#$40,d0		
		add.b	(a2)+,d0

	jsr	sinset
	muls	#$400,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a1)
	muls	#$1000,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a1)
?next
		dbra	d2,?loop
?done
		rts	

sprngflymove:
	jsr	speedset	;@@@	bsr	speedset
	add.w	#$80,yspeed(a0)
	bsr	prichange
	tst.w	xposi(a0)
	bmi.w	frameout_	;@@@	bmi.w	frameout
	cmp.w	#256,xposi(a0)
	bcc.w	frameout_	;@@@	bcc.w	frameout
	cmp.w	#224,yposi(a0)
	bgt.w	frameout_	;@@@	bgt.w	frameout
	lea	springchg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra	actionsub_	;@@@	bra	actionsub

prichange:
	tst.w	yspeed(a0)
	bmi.w	?out
	move.b	#0,sprpri(a0)
	move.b	#9,mstno(a0)
?out
	rts


subaring:

	rts

********************************************************************************
********************************************************************************

ringcolorset:
	move.w	rct(pc,d0.w),colorwk+59*2
	move.w	rct+2(pc,d0.w),colorwk+60*2
	move.w	rct+4(pc,d0.w),colorwk+61*2
	rts
rct:
	dc.w	$0ee,$088,$044
	dc.w	$0ee,$0cc,$088

spchkpt:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spchkpt_move_tbl(pc,d0.w),d1
	jmp	spchkpt_move_tbl(pc,d1.w)
spchkpt_move_tbl:
	dc.w	spchkptinit-spchkpt_move_tbl
	dc.w	spchkptmove-spchkpt_move_tbl
	dc.w	ShowMessage-spchkpt_move_tbl
	dc.w	sphand-spchkpt_move_tbl
	dc.w	ZoomMessage-spchkpt_move_tbl
	dc.w	waitchkpt-spchkpt_move_tbl
	dc.w	waitchkpt2-spchkpt_move_tbl
	dc.w	toGoMessageNUM-spchkpt_move_tbl
	dc.w	toGoMessageRING-spchkpt_move_tbl
	dc.w	toGoMessageTOGO-spchkpt_move_tbl
	dc.w	toGoMessageS-spchkpt_move_tbl

********************************************************************************
flago	equ	$3a

spchkptinit:
	tst.b	tubeCycle
	bne.s	?minit
	move.l	displayedFrame,a1
	cmp.l	#cycle17,a1
	blt.s	?out
	cmp.l	#drop08,a1
	bge.s	?out
	moveq	#1*6,d0
	bsr	ringcolorset
	st	ringCycle
	moveq	#$7-1,d0
?loop
	jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
	bne.s	?cnt
	move.b	#spchkpt_act,(a1)
	move.b	#word,r_no0(a1)
	move.l	#springpat,patbase(a1)
	move.w	#$6322,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#5,sprpri(a1)
	move.b	d0,whichball(a1)
	move.w	#0,dist(a1)
	move.b	#-1,patno(a1)
?cnt
	dbra	d0,?loop
	bra	frameout_	;@@@	bra	frameout
?out
	rts

?minit:
	sf	tubeCycle
	tst.b	play_status
	bne	frameout_	;@@@	bne	frameout
	sf	flashPause
	sf	readyToGo		; enable
	move.w	#0,flashCount
	move.b	#0,flago(a0)
;;	bsr	MakeToGoMessage
	bra	frameout_	;@@@	bra	frameout

******************************************************************

RINGTOPX	equ	104
TOGOENDX	equ	RINGTOPX+8*11

ringLetters
	dc.b	LR,LI,LN,LG,-1
;togoLetters			@@@
	dc.b	LX,LO,LG
	dc.b	LO,LT,-1
	dc.b	LS,-1
;;;	even
togoXpos
	dc.w	TOGOENDX
	dc.w	TOGOENDX-8*1
	dc.w	TOGOENDX-8*2
	dc.w	TOGOENDX-8*4
	dc.w	TOGOENDX-8*5
	dc.w	TOGOENDX-8*7

MakeToGoMessage
;					make count display
	st	readyToGo		; display disable
	jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
	bne	?done
	move.l	#spnumpat,patbase(a1)
	move.w	#$41fa,sproffset(a1)
	move.b	#spchkpt_act,(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#1,sprpri(a1)
	bset	#af_manyspr,actflg(a1)
	move.b	#0,manysprcnt(a1)
	move.b	#word*7,r_no0(a1)

	lea	sprpositbl(a1),a2
	move.w	#90,d1				; xposi
	move.w	#56,d2				; yposi
	moveq	#0,d0
	moveq	#3-1,d3
?num
	move.w	d1,(a2)+
	move.w	d2,(a2)+
	move.w	d0,(a2)+
	subq	#8,d1
	dbra	d3,?num
;					make RING display
	lea	ringLetters(pc),a3
	move.w	#RINGTOPX,d1			; top X pos.
	move.w	#56,d2			;     Y pos.
?ring1
	move.b	(a3)+,d0
	bmi.s	?togo

	jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
	bne.s	?done

	bsr.s	togosub
	move.b	#word*8,r_no0(a1)
	move.w	d1,xposi(a1)
	move.w	d2,yposi(a1)
	move.b	d0,patno(a1)
	addq	#8,d1
	bra.s	?ring1
;                              		make TO GO display
?togo
	lea	togoXpos(pc),a2
;	lea	togoLetters(pc),a3
;	move.w	#56,d2			;     Y pos.
?togo1
	move.b	(a3)+,d0
	bmi.s	?rings

	jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
	bne.s	?done

	bsr.s	togosub
	move.b	#word*9,r_no0(a1)
	move.w	(a2)+,xposi_v(a1)
	move.w	d2,yposi(a1)
	move.b	d0,patno(a1)
	bra.s	?togo1
?rings
;                              		make S display
	move.b	(a3)+,d0

	jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
	bne.s	?done

	bsr.s	togosub
	move.b	#word*10,r_no0(a1)
	move.w	(a2)+,xposi(a1)
	move.w	d2,yposi(a1)
	move.b	d0,patno(a1)
?done
	rts
togosub
	move.b	#spchkpt_act,(a1)
	move.l	#cppat,patbase(a1)
	move.w	#$41a2,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#1,sprpri(a1)
 	rts

************************************************************
toGoMessageNUM
;	XX rings to to! message display controle

	move.b	readyToGo,flashPause
	bne.s	?done
	bsr.s	updatecount
 	bra	toGoMessageRING
?done
	rts

updatecount
	move.w	plring,d0
	cmp.w	#1,playermode
	blt.s	?f0
	beq.s	?compare
	move.w	pl2ring,d0
	bra.s	?compare
?f0
	add.w	pl2ring,d0
?compare
	sub.w	numneeded,d0
	neg.w	d0
	bgt.s	?show
	moveq	#0,d0
	moveq	#1,d2
	add.w	#1,flashCount
	cmp.w	#12,flashCount
	bcs.s	?end1
	st	flashPause
	bra.s	?end1
?show
	moveq	#0,d1
	move.w	d0,d1
	moveq	#0,d0
	cmp.w	#100,d1
	blt.s	?10
?100
	add.w	#$100,d0
	sub.w	#100,d1
	bgt.s	?100
?10
	divu	#10,d1
	lsl.w	#4,d1
	or.b	d1,d0
	swap	d1
	or.b	d1,d0
	move.w	#0,flashCount
	sf	flashPause
?end1
	moveq	#1,d2
	lea	sprpositbl(a0),a1
	move.w	d0,togoRings
	move.w	d0,d1
	and.w	#$f,d1
	move.b	d1,5(a1)
	lsr.w	#4,d0
	beq.s	?end2
	addq.w	#1,d2
	move.w	d0,d1
	and.w	#$f,d1
	move.b	d1,11(a1)
	lsr.w	#4,d0
	beq.s	?end2
	addq.w	#1,d2
	and.w	#$f,d0
	move.b	d0,17(a1)
?end2
	move.b	d2,manysprcnt(a0)
?done
	rts

toGoMessageRING
;	XX ring message display

	tst.b	stopFlash
;;	bne	frameout
	bne	?done

	tst.b	flashPause
	bne.s	?done

	move.b	systemtimer+3,d0
	and.b	#7,d0
	cmp.b	#6,d0
;	beq.s	?done
;	eor.b	#1,flago(a0)
	bcs	actionsub_	;@@@	bcs	actionsub
?done
	rts

toGoMessageTOGO
;	to go! message display

	moveq	#0,d0
	cmpi.w	#2,togoRings
	bcc.s	?j1
	moveq	#-8,d0
?j1
	add.w	xposi_v(a0),d0
	move.w	d0,xposi(a0)
	bra.s	toGoMessageRING

toGoMessageS
;	s message display

	moveq	#0,d0
	cmpi.w	#2,togoRings
	bcc.s	toGoMessageRING
;;	tst.b	stopFlash
;;	bne	frameout
	rts

********************************************************************************
patnotable:
	dc.b	0,1,1,1,2,4,6,8,9,-1

spchkptmove:
	cmp.b	#4,btimer			;4
	bne.s	?done
	move.w	patcounter(a0),d0
	move.b	patnotable(pc,d0.w),patno(a0)
	bmi.w	?next
	add.w	#1,patcounter(a0)

	moveq	#0,d0
	move.b	whichball(a0),d0
	add.w	d0,d0
	add.w	dist(a0),d0
	move.b	?offtable(pc,d0.w),xposi+1(a0)
	move.b	?offtable+1(pc,d0.w),yposi+1(a0)
	add.w	#14,dist(a0)
	bra	actionsub_	;@@@	bra	actionsub
?done
	tst.b	patno(a0)
	bpl.w	actionsub_	;@@@	bpl.w	actionsub
	rts
?offtable:
	dc.b	-10,-10,112,94,118,88,126,86,136,88,142,94,-10,-10
	dc.b	-10,-10,109,90,116,84,126,80,138,84,146,90,-10,-10
	dc.b	-10,-10,106,88,114,80,126,76,140,80,148,88,-10,-10
	dc.b	-10,-10,104,86,112,76,126,72,142,76,150,86,-10,-10
	dc.b	98,94,102,80,112,70,126,66,142,70,152,80,156,94
	dc.b	92,90,98,74,112,62,126,56,142,62,156,74,162,90
	dc.b	84,84,90,62,106,48,126,42,148,48,164,62,170,84
	dc.b	66,74,76,40,98,18,126,10,156,18,178,40,188,74
	dc.b	22,38,40,-4,-20,-20,-20,-20,-20,-20,214,-4,232,38


?next
	; CHEKCK TO SEE IF WE HAVE ENOUGH RINGS
	; IF NO, DISPLAY BUMMER MESSAGE AND FADE TO WHITE
	; IF YES, DISPLAY GOOD MESSAGE, THEN DISPLAY NEW
	; GET RING MESSAGE

	cmp.w	#232,xposi(a0)
	bne	frameout_	;@@@	bne	frameout

	moveq	#0,d0
	bsr	ringcolorset
	sf	ringCycle
	st	stopFlash

	tst.b	play_status
	beq.w	?normalmode
?versusmode
	move.w	#$a1,d0
	jsr	soundset

	add.b	#$10,emblemFlag
	moveq	#0,d6

	add.b	#1,spstageno+1

	move.w	#SONICWINSMESSAGE,d0
	move.w	plring,d2
	cmp.w	pl2ring,d2
	bgt.s	?display
	beq.s	?tie
?mileswins
	sub.b	#$10,emblemFlag
	add.b	#1,emblemFlag
	move.w	#MILESWINSMESSAGE,d0
	tst.b	mdstatus
	bpl.s	?cc
	move.w	#TAILSWINMESSAGE,d0
?cc
	move.w	#$2000,d6
?display
	move.w	#128,d3
	bsr	makehand
	add.w	d6,sproffset(a1)
	add.w	d6,sproffset(a2)
	bsr	MakeMessage
	bra	frameout_	;@@@	bra	frameout

?tie	sub.b	#$10,emblemFlag
	move.w	#TIEMESSAGE,d0
	bsr	MakeMessage
	cmp.b	#3,spstageno+1
	beq.s	?death
	move.w	#70,timer(a0)
	move.b	#word*5,r_no0(a0)
	rts
?death
	bsr	saveclearrings
	move.w	#70,timer(a0)
	move.b	#word*6,r_no0(a0)
	rts

?normalmode
	move.w	#BUMMERMESSAGE,d1
	move.w	#$ed,d0			; d0
	move.w	plring,d2
	add.w	pl2ring,d2
	cmp.w	numneeded,d2
	blt.s	?bummer
	move.w	#COOLMESSAGE,d1
	move.w	#$a1,d0			;a1
?bummer
	jsr	soundset
	move.w	d1,d0
	bsr	InitChkPtMessage2
	bra	frameout_	;@@@	bra	frameout

********************************************************************************
waitchkpt:
	sub.w	#1,timer(a0)
	beq.s	?cnt
	rts
?cnt
	move.w	#MOSTWINSMESSAGE,d0
	bsr	MakeMessage
	bra	frameout_	;@@@	bra	frameout

waitchkpt2:
	sub.w	#1,timer(a0)
	beq.s	?cnt
	rts
?cnt
	st	killme
	bra	killram

********************************************************************************
yposi_m		equ	$30

sphand:
	cmp.b	#21,patno(a0)
	bne.s	?here
	move.w	yposi_m(a0),d0
	tst.b	cycleflag(a0)
	bne.s	?add
	sub.w	#1,yposi(a0)
	sub.w	#4,d0
	cmp.w	yposi(a0),d0
	blt.s	?here
	add.w	#1,d0
	move.w	d0,yposi(a0)
	st	cycleflag(a0)
	bra.s	?here
?add	add.w	#1,yposi(a0)
	add.w	#4,d0
	cmp.w	yposi(a0),d0
	bgt.s	?here
	sub.w	#1,d0
	move.w	d0,yposi(a0)
	sf	cycleflag(a0)	
?here
	sub.w	#1,timer(a0)
	bne.w	actionsub_	;@@@	bne.w	actionsub

	tst.b	killflag(a0)
	beq.s	?next
?die
	move.w	#$f9,d0		; fade out
	jsr	bgmset
	move.w	#$30,timer(a0)
	move.b	#word*6,r_no0(a0)
	rts
?next
	cmp.b	#21,patno(a0)
	bne	frameout_	;@@@	bne	frameout
	tst.w	yposi_m(a0)
	beq	frameout_	;@@@	beq	frameout
	tst.b	play_status
	beq.s	?cnt

	bsr	saveclearrings

	cmp.b	#3,spstageno+1
	beq.s	?die
;;	bne.s	?here2
;;	add.b	#1,spstageno
;;	bra.s	?die
?here2

	move.w	#MOSTWINSMESSAGE,d0
	bsr	MakeMessage
	bra	frameout_	;@@@	bra	frameout
?cnt
	bsr	InitGetMessage
	bra	frameout_	;@@@	bra	frameout


saveclearrings
	lea	specialring00,a3
	moveq	#0,d0
	move.b	spstageno+1,d0
	subq	#1,d0				; already incremented the counter
	add.w	d0,d0
	add.w	d0,d0
	move.w	plring,0(a3,d0.w)
	move.w	pl2ring,2(a3,d0.w)
	move.w	#0,plring
	move.w	#0,pl2ring

	moveq	#0,d0
	move.w	d0,spsonicwk+ringcount
	move.b	d0,spsonicwk+ringcount+2
	move.w	d0,spmileswk+ringcount
	move.b	d0,spmileswk+ringcount+2

	rts
********************************************************************************

; in d3 = xposi
makehand:
	move.w	#72,d4
	tst.b	play_status
	beq.s	?cnt
	move.w	#28,d4
?cnt
    ; Emblem
	jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
	bne.w	?out
	move.b	#spchkpt_act,(a1)
	move.b	#word*3,r_no0(a1)
	move.l	#cppat,patbase(a1)
	move.w	#$21a2,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#1,sprpri(a1)
	move.w	d3,xposi(a1)
	move.w	d4,yposi(a1)
	move.w	#70,timer(a1)
	move.b	#20,patno(a1)
	move.l	a1,a2
    ; Hand
	jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
	bne.s	?out
	move.b	#spchkpt_act,(a1)
	move.b	#word*3,r_no0(a1)
	move.l	#cppat,patbase(a1)
	move.w	#$21a2,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#0,sprpri(a1)
	move.w	d3,xposi(a1)
	move.w	d4,yposi(a1)
	move.w	d4,yposi_m(a1)
	move.w	#70,timer(a1)
	move.b	#21,patno(a1)
	cmp.w	#BUMMERMESSAGE,d0
	bne.s	?out
	st	killflag(a1)
	bset	#1,actflg(a1)
?out
	rts

********************************************************************************

ShowMessage:
	sub.w	#1,timer(a0)
	bne.w	actionsub_	;@@@	bne.w	actionsub
	cmp.b	#19,patno(a0)
	bgt.w	frameout_	;@@@	bgt.w	frameout

	move.b	#word*4,r_no0(a0)	; zoom routine
	move.w	#8,mspeed(a0)		; speed to zoom away
	move.w	xposi(a0),d1
	sub.w	#128,d1
	move.w	yposi(a0),d2
	sub.w	#112,d2
?c0
	jsr	atan	;@@@	bsr	atan
	move.b	d0,direc(a0)
	bra	actionsub_	;@@@	bra	actionsub

ZoomMessage:
	moveq	#0,d0
	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr	sinset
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
	bra	actionsub_	;@@@	bra	actionsub

********************************************************************************

InitNumbers:
	jsr	spitemactwkchk2	;@@@	bsr	spitemactwkchk2
	bne.s	?done

	move.b	d0,patno(a1)
	move.l	#spnumpat,patbase(a1)
	move.w	#$41fa,sproffset(a1)
	move.b	#spchkpt_act,(a1)
	move.b	#word*2,r_no0(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#1,sprpri(a1)
	move.w	d1,xposi(a1)
	move.w	d2,yposi(a1)
	move.w	#70,timer(a1)
?done
	rts

; d0 = message number to be displayed
; d1 = xposi
; d2 = yposi

InitMessage:
	lea	wordTable(pc),a3
	add.w	0(a3,d0.w),a3
?loop
	move.b	(a3)+,d0
	bmi.s	?done

	jsr	spitemactwkchk2	;@@@	bsr	spitemactwkchk2
	bne.s	?done

	move.b	d0,patno(a1)
	move.l	#cppat,patbase(a1)
	move.w	#$41a2,sproffset(a1)
	move.b	#spchkpt_act,(a1)
	move.b	#word*2,r_no0(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#1,sprpri(a1)
	move.w	d1,xposi(a1)
	move.w	d2,yposi(a1)
	move.w	#70,timer(a1)
	addq	#8,d1
	bra.s	?loop

?done
	rts

wordTable:
	dc.w	getLetters-wordTable,ringsLetters-wordTable
	dc.w	coolLetters-wordTable,notLetters-wordTable
	dc.w	enoughLetters-wordTable,playerLetters-wordTable
	dc.w	mostLetters-wordTable,winsLetters-wordTable
	dc.w	sonicLetters-wordTable,milesLetters-wordTable
	dc.w	tieLetters-wordTable,winLetters-wordTable
	dc.w	twiceLetters-wordTable,allLetters-wordTable
	dc.w	exLetters-wordTable,dotLetters-wordTable
	dc.w	vsLetters-wordTable,tailsLetters-wordTable

getLetters
	dc.b	LG,LE,LT,-1
ringsLetters:
	dc.b	LR,LI,LN,LG,LS,-1
coolLetters:
	dc.b	LC,LO,LO,LL,LX,-1
notLetters:
	dc.b	LN,LO,LT,-1
enoughLetters:
	dc.b	LE,LN,LO,LU,LG,LH,-1
playerLetters:
	dc.b	LP,LL,LA,LY,LE,LR,-1
mostLetters:
	dc.b	LM,LO,LS,LT,-1
winsLetters:
	dc.b	LW,LI,LN,LS,LX,-1
sonicLetters:
	dc.b	LS,LO,LN,LI,LC,-1
milesLetters:
	dc.b	LM,LI,LL,LE,LS,-1
tieLetters:
	dc.b	LT,LI,LE,LX,-1
winLetters:
	dc.b	LW,LI,LN,-1
twiceLetters:
	dc.b	LT,LW,LI,LC,LE,-1
allLetters:
	dc.b	LA,LL,LL,LX,-1
exLetters:
	dc.b	LX,-1
dotLetters:
	dc.b	LD,LD,LD,-1
vsLetters:
	dc.b	LV,-1
tailsLetters:
	dc.b	LT,LA,LI,LL,LS,-1
;;;	even
    ;
;--------------------------------------------------------------------------------

; d0 = message number to be displayed
; d1 = xposi
; d2 = yposi

InitGetMessage:
	moveq	#GETMESSAGE,d0			; GET MESSAGE = 0
	move.w	#84,d1				; x
	move.w	#108,d2				; y
	bsr	InitMessage
	jsr	GetRingCount	;@@@	bsr	GetRingCount
	move.w	d1,d4				; rings in $ format
	move.w	d2,d5				; number -1 of sprites needed
	move.w	d2,a3
	move.w	#128,d1
	cmp.w	#2,d2
	beq.s	?cnt
	sub.w	#8,d1
?cnt
	move.w	#108,d2
?loop
	move.w	d4,d6
	lsr.w	#4,d4
	and.w	#$f,d6
	move.b	d6,d0
	swap	d5
	bsr	InitNumbers
	sub.w	#8,d1
	swap	d5
	dbra	d5,?loop

	moveq	#RINGSMESSAGE,d0
	lea	messageTable2,a2
	add.w	0(a2,d0.w),a2

	move.w	#108,d2
	move.w	#132,d1
	cmp.w	#2,a3
	bne.s	?cnt2
	add.w	#8,d1
?cnt2
	moveq	#0,d0
	move.b	(a2)+,d0
	bmi.s	?done
	bsr	InitMessage
	bra.s	?cnt2
?done
	rts
;--------------------------------------------------------------------------------
InitChkPtMessage2:
	move.w	#128,d3				; xposi for makehand
	bsr	makehand
	cmp.w	#1,playermode
	ble.s	InitChkPtMessage2a
	addi.w	#$2000,sproffset(a1)
	addi.w	#$2000,sproffset(a2)

InitChkPtMessage2a:
	move.w	#116,d1				; xposi for message
	move.w	#104,d2
	lea	messageTable2,a2
	add.w	0(a2,d0.w),a2
	cmp.b	#COOLMESSAGE,d0
	beq.s	?loop
	move.w	#94,d1
?loop
	moveq	#0,d0
	move.b	(a2)+,d0
	bmi.s	?done
	cmp.b	#2,d0
	bne.s	?cnt
	move.w	#94,d1
	move.w	#126,d2
?cnt
	bsr	InitMessage			; cool/bummer
	add.w	#8,d1
	bra.s	?loop
?done
	rts

MakeMessage:
	move.w	d0,d3
	subq.w	#4*2,d3
	lsr.w	#1,d3
	moveq	#0,d1
	move.b	xtable(pc,d3.w),d1
	move.w	#72,d2

	lea	messageTable2,a2
	add.w	0(a2,d0.w),a2
?loop
	moveq	#0,d0
	move.b	(a2)+,d0
	bmi.s	?done
	bsr	InitMessage			; cool/bummer
	add.w	#8,d1
	bra.s	?loop
?done
	rts

xtable:
	dc.b	72,68,88,88,116,60,88
;;;	even

;--------------------------------------------------------------------------------

mt2:
messageTable2:
	dc.w	mv0-mt2,mv1-mt2,mv2-mt2
	dc.w	mv3-mt2,mv4-mt2,mv5-mt2
	dc.w	mv6-mt2,mv7-mt2,mv8-mt2
	dc.w	mv9-mt2,mv10-mt2,mv11-mt2
 ; GET
mv0:	dc.b	-1
 ; RINGS!
mv1:	dc.b	1*2,14*2,-1
 ; COOL
mv2:	dc.b	2*2,-1
 ; NOT ENOUGH RINGS...
mv3:	dc.b	3*2,4*2,1*2,15*2,-1
 ; PLAYER vs PLAYER
mv4:	dc.b	5*2,16*2,5*2,-1
 ; MOST RINGS WINS!
mv5:	dc.b	6*2,1*2,7*2,-1
 ; SONIC WINS!
mv6:	dc.b	8*2,7*2,-1
 ; MILES WINS!
mv7:	dc.b	9*2,7*2,-1
 ; TIE
mv8:	dc.b	10*2,-1
 ; WIN TWICE WIN ALL
mv9:	dc.b	11*2,12*2,11*2,13*2,-1
 ; TAILS WINS!
mv10:	dc.b	17*2,7*2,-1
 ; RINGS TO GO!
mv11:	dc.b	1*2,18*2,19*2,14*2,-1
;;;	even
********************************************************************************
cppat:
	dc.w	cpsp00-cppat,cpsp01-cppat,cpsp02-cppat	; G,E,T
	dc.w	cpsp03-cppat,cpsp04-cppat,cpsp05-cppat	; R,I,N
	dc.w	cpsp06-cppat,cpsp07-cppat,cpsp08-cppat	; S,C,0
	dc.w	cpsp09-cppat,cpsp10-cppat,cpsp11-cppat	; L,U,H
	dc.w	cpsp12-cppat,cpsp13-cppat,cpsp14-cppat	; P,A,Y
	dc.w	cpsp15-cppat,cpsp16-cppat,cpsp17-cppat	; M,W,!
	dc.w	cpsp18-cppat,cpsp19-cppat		; .,vs
	dc.w	cpsp20-cppat,cpsp21-cppat		; emblem,hand


cpsp00:
	dc.b	$00,$01
	spno	$f8,$01,$8004,$fc
cpsp01:
	dc.b	$00,$01
	spno	$f8,$01,$8002,$fc
cpsp02:
	dc.b	$00,$01
	spno	$f8,$01,$8014,$fc
cpsp03:
	dc.b	$00,$01
	spno	$f8,$01,$8010,$fc
cpsp04:
	dc.b	$00,$01
	spno	$f8,$01,$8008,$fc
cpsp05:
	dc.b	$00,$01
	spno	$f8,$01,$800c,$fc
cpsp06:
	dc.b	$00,$01
	spno	$f8,$01,$8012,$fc
cpsp07:
	dc.b	$00,$01
	spno	$f8,$01,$8000,$fc
cpsp08:
	dc.b	$00,$01
	spno	$f8,$01,$806a,$fc
cpsp09:
	dc.b	$00,$01
	spno	$f8,$01,$800a,$fc
cpsp10:
	dc.b	$00,$01
	spno	$f8,$01,$8016,$fc
cpsp11:
	dc.b	$00,$01
	spno	$f8,$01,$8006,$fc
  ; add $23d
cpsp12:
	dc.b	$00,$01
	spno	$f8,$01,$823d,$fc
cpsp13:
	dc.b	$00,$01
	spno	$f8,$01,$823f,$fc
cpsp14:
	dc.b	$00,$01
	spno	$f8,$01,$8241,$fc
cpsp15:
	dc.b	$00,$01
	spno	$f8,$01,$8243,$fc
cpsp16:
	dc.b	$00,$01
	spno	$f8,$01,$8245,$fc
cpsp17:
	dc.b	$00,$01
	spno	$f8,$01,$8018,$fc
cpsp18:
	dc.b	$00,$01
	spno	$f8,$01,$800e,$fc
cpsp19:
	dc.b	$00,$01
	spno	$fc,$04,$8247,$f8
cpsp20:
	dc.b	$00,$08
	spno	$e4,$03,$801a,$d0
	spno	$ec,$0f,$801e,$d8
	spno	$ec,$03,$802e,$f8
	spno	$0c,$0d,$8032,$e0
	spno	$ec,$03,$882e,$00
	spno	$0c,$0d,$8832,$00
	spno	$ec,$0f,$881e,$08
	spno	$e4,$03,$881a,$28
cpsp21:
	dc.b	$00,$04
	spno	$f0,$0b,$803a,$e8
	spno	$10,$08,$8046,$e8
	spno	$00,$0a,$8049,$00
	spno	$e8,$06,$8052,$00

********************************************************************************
********************************************************************************

ssound		equ	$3e
timer2		equ	$3c

chaoscolorset:
	add.w	d0,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	move.w	cct(pc,d0.w),colorwk+59*2
	move.w	cct+2(pc,d0.w),colorwk+60*2
	move.w	cct+4(pc,d0.w),colorwk+61*2
	rts
cct:
	dc.w	$0ee8,$0ec0,$0e80		; chaos 0	blue
	dc.w	$0e6a,$0c08,$0806		; chaos 1	purple
	dc.w	$0a6e,$000e,$000a		; chaos 2	red
	dc.w	$0eae,$0e6e,$0e4e		; chaos 3	pink
	dc.w	$0aee,$00ce,$008a		; chaos 4	yellow
	dc.w	$00ea,$00c6,$0082		; chaos 5	green
	dc.w	$0ccc,$0aaa,$0888		; chaos 6	grey

spgoal:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spgoal_move_tbl(pc,d0.w),d1
	jmp	spgoal_move_tbl(pc,d1.w)
spgoal_move_tbl:
	dc.w	spgoalinit-spgoal_move_tbl
	dc.w	spgoalmove-spgoal_move_tbl
	dc.w	spshadow-spgoal_move_tbl
	dc.w	spgoalnot-spgoal_move_tbl
	dc.w	spgoalyea-spgoal_move_tbl
;-------------------------------------------------------------------------------


spgoalinit:
	st	stopFlash
	st	final
	sub.w	#1,timer(a0)
	cmp.w	#-60,timer(a0)
	beq.s	?cnt
	rts
?cnt
	moveq	#0,d0
	move.b	spstageno,d0
	bsr	chaoscolorset

	addq.b	#word,r_no0(a0)
	move.l	#spgoalpat,patbase(a0)
	move.w	#$6174,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.w	#54,dist(a0)
	move.b	#$40,direc(a0)

	bsr	getashadow

;-------------------------------------------------------------------------------

spgoalmove:
	bsr	DoneCheck
	bsr	CheckSpeed
;;;	bsr	CheckGoalSpeed
	bsr	UpdateGoalPosi
	lea	spgoalchg,a1
	bsr	ItemPatChg
	bra	actionsub_	;@@@	bra	actionsub

UpdateGoalPosi:
	move.w	d7,-(sp)
	moveq	#0,d2
	moveq	#0,d3
	moveq	#0,d4
	moveq	#0,d5
	moveq	#0,d6
	moveq	#0,d7

	move.l	itemTablePointer,a1
	add.l	#2,a1
	move.w	dist(a0),d0			; if dist is > max dist
	subq	#1,d0
	add.w	d0,d0				; *6
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0	

	move.b	0(a1,d0.w),d2			; x_center
	move.b	1(a1,d0.w),d3			; y_center
	move.b	2(a1,d0.w),d4			; x_radius
	move.b	3(a1,d0.w),d5			; y_radius

	move.w	d5,d6
	swap	d5
	move.w	d6,d5
	move.w	d4,d6
	swap	d4
	move.w	d6,d4

	bpl.s	?c0				; y_center can be neg.
	cmp.b	#72,d3				; if y < -72, then it 
	bcs.s	?c0				; is a pos. number,
	ext.w	d3				; otherwise it's neg.
?c0				
	move.w	d4,d6
	add.w	d4,d4
	add.w	d6,d4				; *3
	lsr.w	#2,d4				; /4
	move.w	d5,d6
	add.w	d5,d5
	add.w	d6,d5				; *3
	lsr.w	#2,d5				; /4

	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr	sinset
	muls	d4,d1
	muls	d5,d0
	asr.l	#8,d0
	asr.l	#8,d1
	add.w	d2,d1
	add.w	d3,d0
	move.w	d1,xposi(a0)
	move.w	d0,yposi(a0)
	move.b	d1,hoffset(a0)
	move.b	d0,voffset(a0)

	swap	d4
	swap	d5
	move.l	shadowptr(a0),a1
	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr	sinset
	move.w	d4,d6				; xrad
	lsr.w	#2,d6
	add.w	d6,d4
	muls	d4,d1
	move.w	d5,d6
	asr.w	#2,d6
	add.w	d6,d5
	muls	d5,d0
	asr.l	#8,d0
	asr.l	#8,d1
	add.w	d2,d1
	add.w	d3,d0
	move.w	d1,xposi(a1)
	move.w	d0,yposi(a1)
	move.w	(sp)+,d7
	rts

;-------------------------------------------------------------------------------

DoneCheck:
	cmp.b	#3,mstno(a0)
	bcs.s	?out
	tst.b	ssound(a0)
	bne.s	?cnt
	move.w	#$f9,d0		; fade out
	jsr	bgmset
	st	ssound(a0)
?cnt
	cmp.b	#6,mstno(a0)
	bcs.s	?out

	move.w	plring,d2
	add.w	pl2ring,d2
	cmp.w	numneeded,d2
	blt.s	?die

	cmp.b	#9,mstno(a0)
	bcs.s	?out
	move.w	#100-1,timer(a0)	
	move.b	#word*4,r_no0(a0)
	move.w	#$9d,d0		; emerald
	jsr	bgmset
?out
	rts
?die
	move.l	#0,frameRate
	move.b	#word*3,r_no0(a0)
	move.w	#80-1,timer(a0)
	move.w	#BUMMERMESSAGE,d0
	bsr	InitChkPtMessage2a			; bummer


	rts
;-------------------------------------------------------------------------------
spgoalnot:
	sub.w	#1,timer(a0)
	bpl.w	actionsub_	;@@@	bpl.w	actionsub
	st	killme
	bra	killram

;-------------------------------------------------------------------------------
spgoalyea:
	sub.w	#1,timer(a0)
	bpl.s	?hover
	moveq	#0,d0
	move.b	spstageno,d0
	lea	chaosflag,a0
	st	0(a0,d0.w)
	st	chaoscnt
	add.b	#1,spstageno
	add.b	#1,chaoscnt+1
	st	killme
	bsr	killram
	move.l	(sp)+,d0
	rts
?hover
	add.b	#1,timer2(a0)
	moveq	#0,d0
	moveq	#0,d2
	move.b	voffset(a0),d2
	move.b	timer2(a0),d0
	lsr.w	#2,d0
	and.w	#3,d0
	add.b	tbl(pc,d0.w),d2
	move.w	d2,yposi(a0)
	bra.w	actionsub_	;@@@	bra.w	actionsub
tbl:
	dc.b	-1,0,1,0

;-------------------------------------------------------------------------------
killram:
	move.l	#$ffb000,a1
	move.w	#$2000/16-1,d0
	moveq	#0,d1
?loop
	move.l	d1,(a1)+		
	move.l	d1,(a1)+
	move.l	d1,(a1)+		
	move.l	d1,(a1)+		
	dbra	d0,?loop

	memclr	sprbuf,80*8/4		;sprite data ram clear

	rts
;-------------------------------------------------------------------------------
CheckGoalSpeed:
	cmp.b	#$b,btimer
	bcs.s	?cnt
	sub.l	#$4445,dist(a0)
	bra.s	?join
?cnt
	sub.l	#$4444,dist(a0)			;$ about 4
?join
	move.w	dist(a0),d0
	cmp.w	#29,d0
	ble.s	?ok
	moveq	#30,d0
?ok
	lea	intervalTable,a1
	move.b	0(a1,d0.w),mstno(a0)
	rts

********************************************************************************

spgoalchg:
	dc.w	spgoalchg00-spgoalchg,spgoalchg01-spgoalchg
	dc.w	spgoalchg02-spgoalchg,spgoalchg03-spgoalchg
	dc.w	spgoalchg04-spgoalchg,spgoalchg05-spgoalchg
	dc.w	spgoalchg06-spgoalchg,spgoalchg07-spgoalchg
	dc.w	spgoalchg08-spgoalchg,spgoalchg09-spgoalchg

spgoalchg00:
	dc.b	12-1
	dc.b	0,-1
spgoalchg01:
	dc.b	12-1
	dc.b	1,-1
spgoalchg02:
	dc.b	12-1
	dc.b	2,-1
spgoalchg03:
	dc.b	12-1
	dc.b	3,-1
spgoalchg04:
	dc.b	12-1
	dc.b	4,-1
spgoalchg05:
	dc.b	12-1
	dc.b	5,-1
spgoalchg06:
	dc.b	12-1
	dc.b	6,-1
spgoalchg07:
	dc.b	12-1
	dc.b	7,-1
spgoalchg08:
	dc.b	12-1
	dc.b	8,-1
spgoalchg09:
	dc.b	12-1
	dc.b	9,-1

spgoalpat:
	dc.w	emeraldsp00-spgoalpat,emeraldsp01-spgoalpat
	dc.w	emeraldsp02-spgoalpat,emeraldsp03-spgoalpat
	dc.w	emeraldsp04-spgoalpat,emeraldsp05-spgoalpat
	dc.w	emeraldsp06-spgoalpat,emeraldsp07-spgoalpat
	dc.w	emeraldsp08-spgoalpat,emeraldsp09-spgoalpat

;
;	Map table
;
emeraldsp00:
; E_10             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8000,$fc

emeraldsp01:
; E_20             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8001,$fc

emeraldsp02:
; E_30             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8002,$fc

emeraldsp03:
; E_40             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8003,$f8

emeraldsp04:
; E_50             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8007,$f8

emeraldsp05:
; E_60             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$800b,$f8

emeraldsp06:
; E_70             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$800f,$f8

emeraldsp07:
; E_80             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$8013,$f4

emeraldsp08:
; E_90             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$801c,$f4

emeraldsp09:
; E_100            Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$8025,$f4


********************************************************************************
********************************************************************************

springchg:
	dc.w	springchg00-springchg,springchg01-springchg
	dc.w	springchg02-springchg,springchg03-springchg
	dc.w	springchg04-springchg,springchg05-springchg
	dc.w	springchg06-springchg,springchg07-springchg
	dc.w	springchg08-springchg,springchg09-springchg
	dc.w	springchg10-springchg

springchg00:
	dc.b	6-1
	dc.b	0,10,20,10,-1
springchg01:
	dc.b	6-1
	dc.b	1,11,21,11,-1
springchg02:
	dc.b	6-1
	dc.b	2,12,22,12,-1
springchg03:
	dc.b	6-1
	dc.b	3,13,23,13,-1
springchg04:
	dc.b	6-1
	dc.b	4,14,24,14,-1
springchg05:
	dc.b	6-1
	dc.b	5,15,25,15,-1
springchg06:
	dc.b	6-1
	dc.b	6,16,26,16,-1
springchg07:
	dc.b	6-1
	dc.b	7,17,27,17,-1
springchg08:
	dc.b	6-1
	dc.b	8,18,28,18,-1
springchg09:
	dc.b	6-1
	dc.b	9,19,29,19,-1
springchg10:
	dc.b	2-1
	dc.b	30,31,32,-1
;;;	even

springpat:
	dc.w	ringsp00-springpat,ringsp01-springpat
	dc.w	ringsp02-springpat,ringsp03-springpat
	dc.w	ringsp04-springpat,ringsp05-springpat
	dc.w	ringsp06-springpat,ringsp07-springpat
	dc.w	ringsp08-springpat,ringsp09-springpat
	dc.w	ringsp10-springpat,ringsp11-springpat
	dc.w	ringsp12-springpat,ringsp13-springpat
	dc.w	ringsp14-springpat,ringsp15-springpat
	dc.w	ringsp16-springpat,ringsp17-springpat
	dc.w	ringsp18-springpat,ringsp19-springpat
	dc.w	ringsp20-springpat,ringsp21-springpat
	dc.w	ringsp22-springpat,ringsp23-springpat
	dc.w	ringsp24-springpat,ringsp25-springpat
	dc.w	ringsp26-springpat,ringsp27-springpat
	dc.w	ringsp28-springpat,ringsp29-springpat

	dc.w	glintsp0-springpat,glintsp1-springpat
	dc.w	glintsp2-springpat

;
;	Map table for special stage rings
;
ringsp00:
; A10              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8000,$fc

ringsp01:
; A20              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8001,$fc

ringsp02:
; A30              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8002,$fc

ringsp03:
; A40              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8003,$f8

ringsp04:
; A50              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8007,$f8

ringsp05:
; A60              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$800b,$f8

ringsp06:
; A70              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$800f,$f8

ringsp07:
; A80              Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$8013,$f4

ringsp08:
; A90              Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$801c,$f4

ringsp09:
; A100             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$8025,$f4

ringsp10:
; B10              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$802e,$fc

ringsp11:
; B20              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$802f,$fc

ringsp12:
; B30              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8030,$fc

ringsp13:
; B40              Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$8031,$fc

ringsp14:
; B50              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8033,$f8

ringsp15:
; B60              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8037,$f8

ringsp16:
; B70              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$803b,$f8

ringsp17:
; B80              Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$803f,$f8

ringsp18:
; B90              Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$8045,$f8

ringsp19:
; B100             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$804b,$f4

ringsp20:
; C10              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8054,$fc

ringsp21:
; C20              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8055,$fc

ringsp22:
; C30              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8056,$fc

ringsp23:
; C40              Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$8057,$fc

ringsp24:
; C50              Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$8059,$fc

ringsp25:
; C60              Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$805b,$fc

ringsp26:
; C70              Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$805d,$fc

ringsp27:
; C80              Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$805f,$fc

ringsp28:
; C90              Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$8062,$fc

ringsp29:
; C100             Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$8065,$fc

;
;	Map table
;
glintsp0:
; GLINT2?1         Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$8000,$f0
	spno	$f8,$05,$8008,$00

glintsp1:
; GLINT2?2         Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0e,$800c,$f0
	spno	$08,$00,$8018,$f8

glintsp2:
; GLINT2?3         Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$02,$8019,$f0
	spno	$f8,$0a,$801c,$f8



;-------------------------------------------------------------------------------
spbombchg:
	dc.w	spbombchg00-spbombchg,spbombchg01-spbombchg
	dc.w	spbombchg02-spbombchg,spbombchg03-spbombchg
	dc.w	spbombchg04-spbombchg,spbombchg05-spbombchg
	dc.w	spbombchg06-spbombchg,spbombchg07-spbombchg
	dc.w	spbombchg08-spbombchg,spbombchg09-spbombchg
	dc.w	spbombchg10-spbombchg

spbombchg00:
	dc.b	12-1
	dc.b	0,-1
spbombchg01:
	dc.b	12-1
	dc.b	1,-1
spbombchg02:
	dc.b	12-1
	dc.b	2,-1
spbombchg03:
	dc.b	12-1
	dc.b	3,-1
spbombchg04:
	dc.b	12-1
	dc.b	4,-1
spbombchg05:
	dc.b	12-1
	dc.b	5,-1
spbombchg06:
	dc.b	12-1
	dc.b	6,-1
spbombchg07:
	dc.b	12-1
	dc.b	7,-1
spbombchg08:
	dc.b	12-1
	dc.b	8,-1
spbombchg09:
	dc.b	12-1
	dc.b	9,-1
spbombchg10:
	dc.b	3-1
	dc.b	10,11,12,-1
;;;	even

spbombpat:
	dc.w	bomsp00-spbombpat,bomsp01-spbombpat
	dc.w	bomsp02-spbombpat,bomsp03-spbombpat
	dc.w	bomsp04-spbombpat,bomsp05-spbombpat
	dc.w	bomsp06-spbombpat,bomsp07-spbombpat
	dc.w	bomsp08-spbombpat,bomsp09-spbombpat
	dc.w	bangsp00-spbombpat,bangsp01-spbombpat
	dc.w	bangsp02-spbombpat
;
;	Map table for special stage bomb
;
bomsp00:
; B10              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8000,$fc

bomsp01:
; B20              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8001,$fc

bomsp02:
; B30              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8002,$f8

bomsp03:
; B40              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8006,$f8

bomsp04:
; B50              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$800a,$f8

bomsp05:
; B60              Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$800e,$f4

bomsp06:
; B70              Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$8017,$f4

bomsp07:
; B80              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$8020,$f0

bomsp08:
; B90              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$8030,$f0

bomsp09:
; B100             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$8040,$f0



;
;	Map table
;
bangsp00:
; BANG1            Hsize 032 Vsize 032
	dc.b	$00,$01
	spno	$f0,$0f,$8000,$f0

bangsp01:
; BANG2            Hsize 032 Vsize 032
	dc.b	$00,$02
	spno	$e8,$0f,$8010,$e8
	spno	$e8,$0f,$8010,$f8

bangsp02:
; BANG3            Hsize 032 Vsize 032
	dc.b	$00,$03
	spno	$e0,$0f,$8020,$d8
	spno	$d8,$0f,$9020,$f0
	spno	$e0,$0f,$8820,$08


;;	include	spitem.lib


actionsub_:			;@@@
	jmp	actionsub	;@@@
