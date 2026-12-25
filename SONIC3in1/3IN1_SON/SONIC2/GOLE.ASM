;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	gole,golepat,goleset
	xref	frameoutchk,patchg,divdevset,divdevset2,actwkchk,dmactrset
	xref	actionsub,soundset,ringpat,bgmset,dualmodesub,dualmodesub2
	xref	golecg2

goletimer	equ	$30
goletimer2	equ	$32
golecnt		equ	$34
golemstno	equ	$36

playerflag	equ	$2a		;1: playerflag
plpower		equ	$2b		;1: player power

plpower_bb	equ	0		; player power baria
plpower_mb	equ	1		; player power muteki
plpower_sb	equ	2		; player power speedup
plpower_ab	equ	3		; player power akuarangu
;------------------------------------------------------------------------------
gole:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	gole_move_tbl(pc,d0.w),d1
	jsr	gole_move_tbl(pc,d1.w)
	lea	golechg,a1
	bsr.w	patchg
	bsr.w	golewrt
	bra.w	frameoutchk
gole_move_tbl:
	dc.w	goleinit-gole_move_tbl
	dc.w	golemove-gole_move_tbl
goleinit:
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	move.l	#golepat2,patbase(a0)
	move.w	#$05e8,sproffset(a0)
	move.b	#-1,golepatno
	moveq	#0,d1
	move.w	#$1020,d1
	move.w	#$7fc*$20,d4
	moveq	#0,d5
	bsr.w	golewrt3
	bra.b	?jump2
?jumpd:
	cmpi.w	#$401,stageno
	beq.b	?jump
	tst.b	stageno+1
	beq.b	?jump
	move.w	#0,xposi(a0)		;frameout
	rts
?jump:
	move.l	#golepat,patbase(a0)
	move.w	#$0434,sproffset(a0)
?jump2:
	addq.b	#word,r_no0(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	#$3c3c,vstime
golemove:
	tst.b	pltime_f
	beq.w	?jump
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	bcs.b	?jump
	cmpi.w	#$20,d0
	bcc.b	?jump
	move.w	#$cf,d0
	jsr	bgmset
	clr.b	pltime_f
	move.w	#$0001,mstno(a0)
	move.w	#0,goletimer(a0)
	move.w	scralim_right,scralim_left
	move.b	#word,r_no1(a0)

	cmpi.b	#12,vstime
	bhi.b	?jump00
	move.w	nowbgm,d0
	jsr	bgmset
?jump00:
	tst.b	golemstno(a0)
	bne.w	?end
	move.b	#3,golemstno(a0)
	cmpi.w	#2,playermode
	bne.b	?jump0
	move.b	#4,golemstno(a0)
?jump0:
	tst.w	dualmode		; dual mode check
	beq.w	?end
	move.w	#$3c3c,vstime
	move.w	#$d3,d0
	jsr	soundset
*	cmpi.w	#$0009,pl2time
*	bcc.b	?end
*	move.l	#$00090000,pl2time
	bra.b	?end
?jump:
	tst.w	dualmode		; dual mode check
	beq.b	?end
	tst.b	pl2time_f
	beq.b	?end
	lea	playerwk2,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	bcs.b	?end
	cmpi.w	#$20,d0
	bcc.b	?end
	move.w	#$cf,d0
	jsr	bgmset
	clr.b	pl2time_f
	move.w	#$0001,mstno(a0)
	move.w	#0,goletimer(a0)
	move.w	scralim2_right,scralim2_left
	move.b	#word,r_no1(a0)

	cmpi.b	#12,vstime
	bhi.b	?jump01
	move.w	nowbgm,d0
	jsr	bgmset
?jump01:
	tst.b	golemstno(a0)
	bne.b	?end
	move.b	#4,golemstno(a0)
	tst.w	dualmode		; dual mode check
	beq.b	?end
	move.w	#$3c3c,vstime
	move.w	#$d3,d0
	jsr	soundset
*	cmpi.w	#$0009,pltime
*	bcc.b	?end
*	move.l	#$00090000,pltime
?end:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	golemove_tbl(pc,d0.w),d1
	jmp	golemove_tbl(pc,d1.w)
golemove_tbl:
	dc.w	golewait-golemove_tbl
	dc.w	goleroll-golemove_tbl
	dc.w	golesetsub-golemove_tbl
	dc.w	goledual-golemove_tbl
golewait:
	rts
goleroll:
	subq.w	#1,goletimer(a0)
	bpl.b	?jump
	move.w	#1*60,goletimer(a0)
	addq.b	#1,mstno(a0)
	cmpi.b	#3,mstno(a0)
	bne.b	?jump
	move.b	#word*2,r_no1(a0)
	move.b	golemstno(a0),mstno(a0)
	tst.w	dualmode		; dual mode check
	beq.b	?jump
	move.b	#word*3,r_no1(a0)
?jump:
	subq.w	#1,goletimer2(a0)
	bpl.b	?jump2
	move.w	#12-1,goletimer2(a0)
	moveq	#0,d0
	move.b	golecnt(a0),d0
	addq.b	#2,golecnt(a0)
	andi.b	#$0e,golecnt(a0)
	lea	golepositbl(pc,d0.w),a2
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#ring_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	xposi(a0),d0
	move.w	d0,xposi(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	yposi(a0),d0
	move.w	d0,yposi(a1)
	move.l	#ringpat,patbase(a1)
	move.w	#$26bc,sproffset(a1)
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#2,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
?worknai:
?jump2:
	rts
golepositbl:
	dc.b	-$18,-$10,$008,$008,-$10,$000,$018,-$08
	dc.b	$000,-$08,$010,$000,-$18,$008,$018,$010	*,-$08,$008
;;;	even

golesetsub:
	tst.w	editmode
	bne.w	goleend
	btst.b	#cd_walk,playerwk+cddat
	bne.b	?jump
	move.b	#1,plautoflag
	move.w	#$0800,swdata
?jump:
	tst.b	playerwk+actno
	beq.b	?jump2
	move.w	playerwk+xposi,d0
	move.w	scralim_right,d1
	addi.w	#$128,d1
	cmp.w	d1,d0
	bcs.w	goleend
?jump2:
	move.b	#0,r_no1(a0)
goleset:
*	tst.b	actwk17
*	bne.b	?jump2
*	move.w	scralim_right,scralim_left
	lea	playerwk,a1
	clr.b	plpower(a1)		*player power clear
	clr.b	pltime_f

	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#stclear_act,(a1)
?worknai:
	moveq	#38,d0
;--------------------------------------- hamano
	cmpi.w	#2,playermode
	bne.s	?jmp
	moveq	#66,d0
?jmp:
;---------------------------------------
	jsr	divdevset2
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
;--------------------------------------- hamano
	clr.w	h_tscore
	clr.w	p_bonus
	tst.w	ringsuu
	bne.s	?noperfect
	move.w	#5000,p_bonus
?noperfect:
;---------------------------------------
	move.w	#$9a,d0			; zone clear bgm set
	jsr	bgmset			; sound set
*	move.w	#$fc,d0			; speed nomal
*	jsr	soundset		; sound set
?jump2:
goleend:
	rts
timebonustbl:
	dc.w	5000,5000,1000,500,400,400,300,300,200,200,200,200
	dc.w	100,100,100,100,50,50,50,50,0
*	dc.w	5000,1000,500,400,300,300,200,200,100,100,100,100
*	dc.w	50,50,50,50,10,10,10,10,0
;;;	even

goledual:
	subq.w	#1,goletimer(a0)
	bpl.b	?jump
	tst.b	pltimeover_f
	bne.b	?jump
	tst.b	pl2timeover_f
	bne.b	?jump
	tst.b	pltime_f
	bne.b	?jump
	tst.b	pl2time_f
	bne.b	?jump
	move.b	#0,plflag
	move.b	#0,pl2flag
	move.b	#resultmd,gmmode
	move.w	#0,resultno
?jump:
	rts
;------------------------------------------------------------------------------
golewrt:
	tst.w	dualmode		; dual mode check
	beq.b	golewrtend
	moveq	#0,d0
	move.b	patno(a0),d0
	cmp.b	golepatno,d0
	beq.b	golewrtend
	move.b	d0,golepatno
	lea	golewrtpat,a2
	add.w	d0,d0
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d5		;read counter
	subq.w	#1,d5
	bmi.b	golewrtend
	move.w	#$5e8*$20,d4
golewrt2:
golewrtloop:
	moveq	#0,d1
	move.w	(a2)+,d1
golewrt3:
	move.w	d1,d3
	lsr.w	#8,d3
	andi.w	#$00f0,d3
	addi.w	#$0010,d3
	andi.w	#$0fff,d1
	lsl.l	#5,d1
	addi.l	#golecg2,d1
	move.w	d4,d2
	add.w	d3,d4
	add.w	d3,d4
	jsr	dmactrset
	dbra	d5,golewrtloop
golewrtend:
	rts

;------------------------------------------------------------------------------
golechg:
	dc.w	golechg0-golechg,golechg1-golechg
	dc.w	golechg2-golechg,golechg3-golechg
	dc.w	golechg4-golechg
golechg0:
	dc.b	16-1	;timer
	dc.b	02,-1
golechg1:
	dc.b	02-1	;timer
	dc.b	02,03,04,05,01,03,04,05,00,03,04,05,-1
golechg2:
	dc.b	02-1	;timer
	dc.b	02,03,04,05,01,03,04,05,00,03,04,05,-1
golechg3:
	dc.b	16-1	;timer
	dc.b	00,-1
golechg4:
	dc.b	16-1	;timer
	dc.b	01,-1
;;;	even
;------------------------------------------------------------------------------
golepat:
	dc.w	golesp00-golepat
	dc.w	golesp01-golepat
	dc.w	golesp02-golepat
	dc.w	golesp03-golepat
	dc.w	golesp04-golepat
	dc.w	golesp05-golepat

golesp00:
; SONIC            Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0b,$0022,$e8
	spno	$f0,$0b,$002e,$00

; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0020,$fc

golesp01:
; MILES            Hsize 048 Vsize 032
	dc.b	$00,$04

	spno	$f0,$03,$003a,$e8
	spno	$f0,$0f,$003e,$f0
	spno	$f0,$03,$083a,$10
; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0020,$fc

golesp02:
; EGGMAN           Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0b,$0000,$e8
	spno	$f0,$0b,$0800,$00

; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0020,$fc

golesp03:
; KAN1             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$000c,$f0
; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0020,$fc

golesp04:
; KAN2             Hsize 008 Vsize 032
	dc.b	$00,$02

	spno	$f0,$03,$001c,$fc
; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0020,$fc

golesp05:
; KAN1             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$080c,$f0
; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0020,$fc

;------------------------------------------------------------------------------
golepat2:
	dc.w	golesp10-golepat2
	dc.w	golesp11-golepat2
	dc.w	golesp12-golepat2
	dc.w	golesp13-golepat2
	dc.w	golesp14-golepat2
	dc.w	golesp15-golepat2

golesp10:
; SONIC            Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0b,$0000,$e8
	spno	$f0,$0b,$000c,$00
; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0214,$fc

golesp11:
; MILES            Hsize 048 Vsize 032
	dc.b	$00,$04

	spno	$f0,$03,$0000,$e8
	spno	$f0,$0f,$0004,$f0
	spno	$f0,$03,$0814,$10
; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0214,$fc

golesp12:
; EGGMAN           Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0b,$0000,$e8
	spno	$f0,$0b,$0800,$00

; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0214,$fc

golesp13:
; KAN1             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$0000,$f0

; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0214,$fc

golesp14:
; KAN2             Hsize 008 Vsize 032
	dc.b	$00,$02

	spno	$f0,$03,$0000,$fc
; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0214,$fc

golesp15:
; KAN1             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$0800,$f0
; KAN3             Hsize 008 Vsize 016
	spno	$10,$01,$0214,$fc

;------------------------------------------------------------------------------
golewrtpat:
	dc.w	golespw00-golewrtpat
	dc.w	golespw01-golewrtpat
	dc.w	golespw02-golewrtpat
	dc.w	golespw03-golewrtpat
	dc.w	golespw04-golewrtpat
	dc.w	golespw05-golewrtpat
golespw00:
; SONIC            Hsize 048 Vsize 032
	dc.b	$00,$02

	dc.b	$b0,$22
	dc.b	$b0,$2e

golespw01:
; MILES            Hsize 048 Vsize 032
	dc.b	$00,$03

	dc.b	$30,$3a
	dc.b	$f0,$3e
	dc.b	$30,$3a

golespw02:
; EGGMAN           Hsize 048 Vsize 032
	dc.b	$00,$02

	dc.b	$b0,$00
	dc.b	$b0,$00

golespw03:
golespw05:
; KAN1             Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$f0,$0c

golespw04:
; KAN2             Hsize 008 Vsize 032
	dc.b	$00,$01

	dc.b	$30,$1c

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
