;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
	include	spequ.lib
;;;	list

	xdef	play01,sshadow,shadowpat

	xdef	CheckLRAccel,CalcSpeed,UpdatePosition,AdjustPosition,JumpCheck,GetDirec
	xdef	CheckPatChg,SpecPatChg,CheckColi,dmacheck,PlayfieldCheck
	xdef	hitmove,speedset_v,changePosition,inTheAirControle

	xref	actionsub,patchg,sinset,soundset2,soundset
	xref	dmactrset,sruncg,spitemactwkchk

********************************************************************************
********************************************************************************

r_init	equ	0
r_move	equ	2
r_jump	equ	4
r_fall	equ	8

play01:
	bsr	updateque
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	play01_move_tbl(pc,d0.w),d1
	jmp	play01_move_tbl(pc,d1.w)
play01_move_tbl:
	dc.w	play01init-play01_move_tbl
	dc.w	play01move-play01_move_tbl
	dc.w	play01jump-play01_move_tbl
	dc.w	0				; dummy(system reserved for player die)
	dc.w	play01fall-play01_move_tbl

********************************************************************************
********************************************************************************

updateque:
	lea	playque+16*2,a1
	moveq	#15-1,d0
?lp	move.w	-4(a1),-(a1)
	dbra	d0,?lp
	move.w	swdata,-(a1)
	rts

********************************************************************************
********************************************************************************

play01init:
	move.b	#r_move,r_no0(a0)

	moveq	#0,d0
	move.l	d0,xposi_v(a0)
	move.w	#128,d1
	move.w	d1,yposi_v(a0)
	move.w	d0,yposi_v+2(a0)
	add.w	cxposi,d0
	move.w	d0,xposi(a0)
	add.w	cyposi,d1
	move.w	d1,yposi(a0)

	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.l	#playpat,patbase(a0)
	move.w	#$22e5,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#FRONTPRI,sprpri(a0)
	move.w	#FRONTPOS,rad(a0)
	clr.b	position_sw
	move.w	#$400,numofpats(a0)
	move.b	#$40,direc(a0)
	move.b	#1,playpatno
	clr.b	pausetimer(a0)
	bclr.b	#cd_pause,cddat(a0)
	clr.b	colicnt(a0)
	clr.b	nodamage(a0)

	move.l	#spsonicshadowwk,a1
	move.b	#sshadow_act,(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	add.w	#24,yposi(a1)
	move.l	#shadowpat,patbase(a1)
	move.w	#$623c,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.l	a0,actwkadr(a1)
	bra	displaySonic

********************************************************************************
********************************************************************************

play01move:
	tst.b	r_no1(a0)
	bne.s	play01move02
play01move01:
;;;	bsr	CheckRunFaster		; speed-up frame rate
	lea	swdata,a2
	bsr	CheckLRAccel		; check left/right accel.
	bsr	CalcSpeed		; decel. based on where in loop
	bsr	changePosition
	bsr	UpdatePosition		; update sonics position
	bsr	AdjustPosition
	bsr	JumpCheckSonic
	bsr	CheckPatChg
	lea	playchg,a1
	bsr	SpecPatChg
	bsr	CheckColi
	bra	displaySonic
play01move02:
	bsr	hitmove		
	bsr	changePosition
	bsr	UpdatePosition
	bsr	AdjustPosition
	bra	displaySonic
		
********************************************************************************
********************************************************************************

NODAMAGETIME	equ	30

hitmove:
	moveq	#0,d0
	move.b	direchold(a0),d0
	add.b	#8,d0
	move.b	d0,direchold(a0)
	bne.s	?cnt
	move.b	#0,r_no1(a0)
	move.b	#NODAMAGETIME,nodamage(a0)
?cnt	
	add.b	direc(a0),d0
	and.b	#$fc,actflg(a0)
	sub.b	#$10,d0
	lsr.b	#5,d0
	add.w	d0,d0
	move.b	tbl(pc,d0.w),patno(a0)
	move.b	tbl+1(pc,d0.w),d0
	or.b	d0,actflg(a0)
	
	move.b	direchold(a0),d0
	sub.b	#8,d0
	bne.s	?done

	move.b	d0,colicnt(a0)
	cmpa.l	#spsonicwk,a0
	bne.s	?miles
	tst.w	plring
	beq.s	?done
	bra.s	?join
?miles	tst.w	pl2ring
	beq.s	?done
?join
	jsr	spitemactwkchk	;@@@	bsr	spitemactwkchk
	bne.s	?done
	move.l	a0,actwkadr(a1)
	move.b	#sprngfly_act,(a1)
?done
	rts

; patno,flip/flop
tbl:
	dc.b	$04,$01,$00,$00,$04,$00,$0c,$00
	dc.b	$04,$02,$00,$02,$04,$03,$0c,$01

********************************************************************************
********************************************************************************


stable:
	dc.l	spsrunram,spsrun45ram,spsrun90ram,spsballram

displaySonic:
	move.b	nodamage(a0),d0
	beq.s	?j1
	subq.b	#1,d0
	move.b	d0,nodamage(a0)
	and.b	#1,d0
	beq.s	?j1
	rts
?j1
	jsr	actionsub	;@@@	bsr	actionsub
;	bra.s	dmasonic		; check dma new patterm
dmasonic:
	lea	stable(pc),a3
	lea	playpatno,a4
	move.w	#$2e5*$20,d4		; dest in vdp
	moveq	#0,d1
;	bra	dmacheck
;-------------------------------------------------------------------------------
;
; a3 = stable for sonic / mtable for miles
; a4 = playpatno for sonic / foxpatno for miles
; d1 = offset to add to patno. 0 for sonic / 50 for miles
; d4 = dest. in vdp $2f2*$20 for sonic / $381*$20 for miles

dmacheck	
	moveq	#0,d0
	move.b	patno(a0),d0
	cmp.b	(a4),d0
	beq.b	?end
	move.b	d0,(a4)
	
	moveq	#0,d6
	cmp.b	#4,d0
	blt.s	?found
	addq	#4,d6
	cmp.b	#12,d0
	blt.s	?found
	addq	#4,d6
	cmp.b	#16,d0
	blt.s	?found
	addq.b	#4,d6
?found
	move.l	0(a3,d6.w),d6
	add.w	d1,d0
	add.w	d0,d0
	lea	spplaywrtpat,a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d5		;read counter
	subq.w	#1,d5
	bmi.b	?end

?loop:
	moveq	#0,d1
	move.w	(a2)+,d1
	move.w	d1,d3
	lsr.w	#8,d3
	andi.w	#$00f0,d3
	addi.w	#$0010,d3
	andi.w	#$0fff,d1
	lsl.w	#1,d1
	add.l	d6,d1
	move.w	d4,d2
	add.w	d3,d4
	add.w	d3,d4
	jsr	dmactrset
	dbra	d5,?loop
?end:
	rts

********************************************************************************
********************************************************************************

pljump		equ	$780		;*$700

JumpCheckSonic:
	lea	swdata+1,a2
JumpCheck:
	move.b	(a2),d0
	andi.b	#$70,d0			; a or b or c button check
	beq.w	?end
	move.w	#pljump,d2
	moveq	#0,d0

	move.b	direc(a0),d0
	addi.b	#$80,d0
	jsr	sinset
	muls	d2,d1
	asr.l	#8,d1
	add.w	d1,xspeed(a0)
	muls	d2,d0
	asr.l	#7,d0
	add.w	d0,yspeed(a0)

	bset.b	#cd_ball,cddat(a0)
	move.b	#r_jump,r_no0(a0)
	move.b	#3,mstno(a0)
	moveq	#0,d0
	move.b	d0,pattim(a0)
	move.b	d0,patcnt(a0)
	move.b	d0,colicnt(a0)
	tst.b	play_status		; NEW BILL
	bne.s	?switch
	tst.w	playermode		
	bne.s	?sound			; END NEW BILL
?switch
	not.b	position_sw
 IFNZ 0
	cmpa.l	#spsonicwk,a0
	bne.s	?miles
	st	position_sw
	bra.s	?join
?miles
	clr.b	position_sw
?join
 ENDIF
?sound
	move.w	#$a0,d0
	jsr	soundset
?end
	rts

********************************************************************************
********************************************************************************

play01jump:
	lea	swdata,a2
	bsr	inTheAirControle
	bsr	speedset_v
	bsr	GetDirec
	bsr	PlayfieldCheck
	bsr	changePosition
	bsr	AdjustPosition
	lea	playchg,a1
	bsr	SpecPatChg
	bra	displaySonic

********************************************************************************
********************************************************************************

play01fall:
	lea	swdata,a2
	bsr	inTheAirControle
	bsr	speedset_v
	bsr	GetDirec
	bsr	PlayfieldCheck
	bsr	changePosition
	bsr	AdjustPosition
	bsr	CheckPatChg
	lea	playchg,a1
	bsr	SpecPatChg
	bra	displaySonic

********************************************************************************
********************************************************************************
speedset_v
	move.l	xposi_v(a0),d2
	move.l	yposi_v(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	addi.w	#$0038*3,yspeed(a0)
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi_v(a0)
	move.l	d3,yposi_v(a0)
	rts

********************************************************************************

AIRACCEL	equ	$40

inTheAirControle:
	move.b	(a2),d0
	btst	#2,d0
	bne.s	?left
	btst	#3,d0
	bne	?right
?nutral
	rts
?left
	sub.w	#AIRACCEL,xspeed(a0)
	rts
?right
	add.w	#AIRACCEL,xspeed(a0)
	rts


********************************************************************************

GetDirec:
; return tan(@) value

	moveq	#0,d2
	moveq	#0,d3
	move.w	yposi_v(a0),d2
	bmi.s	?j80
	move.w	xposi_v(a0),d3
	bmi.s	?j40
	cmp.w	d2,d3
	bcs.s	?j20
	bne.s	?j00
	tst.w	d3
	bne.s	?j00
	move.b	#$40,direc(a0)
	rts
?j00
	lsl.l	#5,d2
	divu	d3,d2
	move.b	d2,direc(a0)
	rts
?j20
	lsl.l	#5,d3
	divu	d2,d3
	sub.w	#$40,d3
	neg.w	d3
	move.b	d3,direc(a0)
	rts
?j40
	neg.w	d3
	cmp.w	d2,d3
	bcc.s	?j60
	lsl.l	#5,d3
	divu	d2,d3
	add.w	#$40,d3
	move.b	d3,direc(a0)
	rts
?j60
	lsl.l	#5,d2
	divu	d3,d2
	sub.w	#$80,d2
	neg.w	d2
	move.b	d2,direc(a0)
	rts
?j80
	neg.w	d2
	move.w	xposi_v(a0),d3
	bpl.s	?jc0
	neg.w	d3
	cmp.w	d2,d3
	bcs.s	?ja0
	lsl.l	#5,d2
	divu	d3,d2
	add.w	#$80,d2
	move.b	d2,direc(a0)
	rts
?ja0
	lsl.l	#5,d3
	divu	d2,d3
	sub.w	#$c0,d3
	neg.w	d3
	move.b	d3,direc(a0)
	rts
?jc0
	cmp.w	d2,d3
	bcc.s	?je0
	lsl.l	#5,d3
	divu	d2,d3
	add.w	#$c0,d3
	move.b	d3,direc(a0)
	rts
?je0
	lsl.l	#5,d2
	divu	d3,d2
	sub.w	#$100,d2
	neg.w	d2
	move.b	d2,direc(a0)
	rts

********************************************************************************
********************************************************************************

GetShadowDir:
;	for shadow direction set by player's position

	moveq	#0,d6
	moveq	#0,d0
	move.w	xposi_v(a1),d0
	bpl.s	?j1
	st	d6
	neg.w	d0
?j1
	lsl.l	#7,d0
	divu	rad(a1),d0
	move.b	sdirdat(pc,d0.w),d0
	tst.b	d6
	bne.s	?j2
	sub.b	#$80,d0
	neg.b	d0
?j2
	tst.w	yposi_v(a1)
	bpl.s	?j3
	neg.b	d0
?j3
	move.b	d0,direc(a0)
	rts

sdirdat
	dc.b	$40+$00,$40+$00,$40+$00,$40+$00,$40+$01,$40+$01,$40+$01,$40+$02
	dc.b	$40+$02,$40+$02,$40+$03,$40+$03,$40+$03,$40+$04,$40+$04,$40+$04
	dc.b	$40+$05,$40+$05,$40+$05,$40+$06,$40+$06,$40+$06,$40+$07,$40+$07
	dc.b	$40+$07,$40+$08,$40+$08,$40+$08,$40+$08,$40+$09,$40+$09,$40+$09
	dc.b	$40+$0A,$40+$0A,$40+$0A,$40+$0B,$40+$0B,$40+$0B,$40+$0C,$40+$0C
	dc.b	$40+$0C,$40+$0D,$40+$0D,$40+$0D,$40+$0E,$40+$0E,$40+$0E,$40+$0F
	dc.b	$40+$0F,$40+$10,$40+$10,$40+$10,$40+$11,$40+$11,$40+$11,$40+$12
	dc.b	$40+$12,$40+$12,$40+$13,$40+$13,$40+$13,$40+$14,$40+$14,$40+$14
	dc.b	$40+$15,$40+$15,$40+$16,$40+$16,$40+$16,$40+$17,$40+$17,$40+$17
	dc.b	$40+$18,$40+$18,$40+$19,$40+$19,$40+$19,$40+$1A,$40+$1A,$40+$1B
	dc.b	$40+$1B,$40+$1B,$40+$1C,$40+$1C,$40+$1D,$40+$1D,$40+$1E,$40+$1E
	dc.b	$40+$1E,$40+$1F,$40+$1F,$40+$20,$40+$20,$40+$21,$40+$21,$40+$22
	dc.b	$40+$22,$40+$23,$40+$23,$40+$24,$40+$24,$40+$25,$40+$25,$40+$26
	dc.b	$40+$26,$40+$27,$40+$27,$40+$28,$40+$28,$40+$29,$40+$2A,$40+$2A
	dc.b	$40+$2B,$40+$2C,$40+$2C,$40+$2D,$40+$2E,$40+$2E,$40+$2F,$40+$30
	dc.b	$40+$31,$40+$32,$40+$33,$40+$34,$40+$35,$40+$37,$40+$38,$40+$3A
	dc.b	$40+$40
;;;	even

********************************************************************************
********************************************************************************

PlayfieldCheck:
;	in jumping, field out check

	move.w	yposi_v(a0),d0
	ble.s	?out
	muls	d0,d0
	move.w	xposi_v(a0),d1
	muls	d1,d1
	add.w	d1,d0
	move.w	rad(a0),d1
	mulu	d1,d1
	cmp.l	d1,d0
	bcs.s	?out
	move.b	#r_move,r_no0(a0)
	bclr	#cd_ball,cddat(a0)
	moveq	#0,d0
	move.w	d0,xspeed(a0)
	move.w	d0,yspeed(a0)
	move.w	d0,mspeed(a0)
	move.b	d0,pausetimer(a0)
	bset.b	#cd_pause,cddat(a0)
	bsr	UpdatePosition
	bsr	AdjustPosition
?out	
	rts

********************************************************************************
********************************************************************************

CheckColi:
;	check hit report

	tst.b	colicnt(a0)
	beq.s	?not
	clr.b	colicnt(a0)
	tst.b	nodamage(a0)
	bne.s	?not
	clr.b	mspeed(a0)

	cmpa.l	#spsonicwk,a0
	bne.s	?miles
	st	position_sw
	tst.w	plring
	beq.s	?h1
	bra.s	?join
?miles
	clr.b	position_sw
	tst.w	pl2ring
	beq.s	?h1
?join
	move.w	#$c6,d0		; ring spread sound
	jsr	soundset
?h1
	move.b	#word,r_no1(a0)
	clr.b	direchold(a0)
?not
	rts

********************************************************************************
********************************************************************************
changePosition:
;	on hit,position change front and rear
	tst.w	playermode		; NEW BILL
	bne.s	?not			; END NEW

	move.w	rad(a0),d0
	cmpa.l	#spsonicwk,a0
	bne.s	?cp1
	tst.b	position_sw
	beq.s	?tofront
	bra.s	?torear
?cp1
	tst.b	position_sw
	bne.s	?tofront
?torear
	cmp.w	#REARPOS,d0
	beq.s	?not
	addq.w	#1,d0
	bra.s	?pr
?tofront
	cmp.w	#FRONTPOS,d0
	beq.s	?not
	subq.w	#1,d0
?pr
	move.w	d0,rad(a0)
	cmp.w	#(REARPOS-FRONTPOS)/2+FRONTPOS,d0
	bcc.s	?pr1
	move.b	#FRONTPRI,sprpri(a0)
	rts
?pr1
	move.b	#REARPRI,sprpri(a0)
?not
	rts

********************************************************************************
********************************************************************************
cpm	macro	cpm1,cpm2
	dc.b	cpm1,cpm2
	endm

 ; mstno,cddat
checktable:
	cpm	$01,$01		; 0
	cpm	$00,$00		; 1
	cpm	$01,$00		; 2
	cpm	$02,$00		; 3
	cpm	$01,$02		; 4
	cpm	$00,$02		; 5
	cpm	$01,$03		; 6
	cpm	$02,$01		; 7
	

CheckPatChg:
	btst	#cd_ball,cddat(a0)
	beq.s	?cnt
	move.b	#3,mstno(a0)
	andi.b	#$fc,cddat(a0)
	rts
?cnt
	moveq	#0,d0
	move.b	direc(a0),d0
	sub.b	#$10,d0
	lsr.b	#5,d0
	move.b	d0,d1
	add.w	d0,d0
	move.b	checktable(pc,d0.w),d2
	cmp.b	mstno(a0),d2			; NEEDS TO BE HERE
	bne.s	?c1				; NEEDS TO BE HERE
	cmp.b	patdir(a0),d1
	beq.s	?out
?c1
	move.b	d1,patdir(a0)
	move.b	d2,mstno(a0)
	move.b	checktable+1(pc,d0.w),d0
	and.b	#$fc,cddat(a0)
	or.b	d0,cddat(a0)
	cmp.b	#1,d1
	beq.s	?found
	cmp.b	#5,d1
	bne.s	?out
?found
	move.w	#$400,numofpats(a0)
?out
	rts
	
********************************************************************************
********************************************************************************

; input:
; a1 = playchg for sonic / play2chg for sonic2

SpecPatChg:
	moveq	#0,d0
	move.b	mstno(a0),d0
	cmp.b	mstno+1(a0),d0
	beq.b	?jump
	move.b	#0,patcnt(a0)
	move.b	d0,mstno+1(a0)
	move.b	#0,pattim(a0)
?jump:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	add.w	d0,d0
	adda.w	(a1,d0.w),a1
	move.b	numOfWaits,d0
	lsr.b	#1,d0
	move.b	d0,pattim(a0)
	cmp.b	#0,mstno(a0)
	bne.s	?here
	sub.b	#1,numofpats+1(a0)
	bgt.s	?here
	bchg	#cd_left,cddat(a0)
	bchg	#af_lrrev,actflg(a0)
	move.b	numofpats(a0),numofpats+1(a0)
	;
?here	moveq	#0,d1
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

LRACCEL	equ	$60
MAXLRSPEED	equ	$600
PAUSETIME	equ	30

CheckLRAccel:
	move.w	mspeed(a0),d2
	move.b	(a2),d0
	btst	#2,d0
	bne.s	?left
	btst	#3,d0
	bne	?right
?nutral
	bset.b	#cd_pause,cddat(a0)
	bne.s	?n0
	move.b	#PAUSETIME,pausetimer(a0)
?n0
	move.b	direc(a0),d0
	bmi.s	?n1
	sub.b	#$38,d0
	cmp.b	#$10,d0
	bcc.s	?n1
	move.w	d2,d1
	asr.w	#3,d1
	sub.w	d1,d2			; 7/8 speed
	bra.s	?n2
?n1
	move.w	d2,d1
	asr.w	#3,d1
	sub.w	d1,d2			; 15/16 speed
?n2
	move.w	d2,mspeed(a0)
	move.b	pausetimer(a0),d0
	beq.s	?n3
	subq.b	#1,d0
	move.b	d0,pausetimer(a0)
?n3
	rts
?left
	add.w	#LRACCEL,d2
	cmp.w	#MAXLRSPEED,d2
	ble.s	?ret
	move.w	#MAXLRSPEED,d2
	bra.s	?ret
?right
	sub.w	#LRACCEL,d2
	cmp.w	#-MAXLRSPEED,d2
	bge.s	?ret
	move.w	#-MAXLRSPEED,d2
?ret
	move.w	d2,mspeed(a0)
	bclr.b	#cd_pause,cddat(a0)
	clr.b	pausetimer(a0)
	rts

********************************************************************************
********************************************************************************

SPGRAVITY	equ	LRACCEL-$10
FALLIN		equ	$100

CalcSpeed:
;	in the rolling mode gravity facter calcurate

	tst.b	pausetimer(a0)
	bne.s	?p
	move.b	direc(a0),d0
	jsr	sinset		; return d0:sin, d1:cos
	muls	#SPGRAVITY,d1
	asr.l	#8,d1
	add.w	d1,mspeed(a0)
?p
	move.b	direc(a0),d0
	bpl.s	?f2
	add.b	#4,d0
	cmp.b	#$88,d0
	bcs.s	?f2
	move.w	mspeed(a0),d0
	bpl.s	?f1
	neg.w	d0
?f1
	cmp.w	#FALLIN,d0
	bcc.s	?f2
	move.b	#r_fall,r_no0(a0)
?f2
	rts

********************************************************************************
********************************************************************************

    ; Uses d2,d3

UpdatePosition:
	moveq	#0,d0
	moveq	#0,d1
	move.w	mspeed(a0),d2
	bpl.s	?cnt
	neg.w	d2
	lsr.w	#8,d2
	sub.b	d2,direc(a0)
	bra.s	?join
?cnt
	lsr.w	#8,d2
	add.b	d2,direc(a0)
?join
	move.b	direc(a0),d0
	jsr	sinset

	muls	rad(a0),d1
	asr.l	#8,d1
	move.w	d1,xposi_v(a0)
	muls	rad(a0),d0
	asr.l	#8,d0
	move.w	d0,yposi_v(a0)
	rts

AdjustPosition:
	move.w	xposi_v(a0),d0
	muls	#$10000/320,d0
	asr.l	#8,d0
	add.w	cxposi,d0
	move.w	d0,xposi(a0)
	move.w	yposi_v(a0),d0
	add.w	cyposi,d0
	move.w	d0,yposi(a0)
	rts
	

********************************************************************************
********************************************************************************

sstm	macro	sstm1,sstm2,sstm3,sstm4,sstm5
	dc.w	sstm1,sstm2,sstm3
	dc.b	sstm4,sstm5
	endm

sshadow:
	move.l	actwkadr(a0),a1
	cmpa.l	#spsonicwk,a1
	bne.s	?here
	move.l	#spsonicwk,a1
	bsr.s	?shadow
	jmp	actionsub	;@@@	bra	actionsub
?here
	move.l	#spmileswk,a1
	bsr.s	?shadow
	bsr	foxPosAdj
	jmp	actionsub	;@@@	bra	actionsub
?shadow
	cmp.b	#r_move,r_no0(a1)
	beq.w	?j1
?jump
	bsr	GetShadowDir
	move.b	direc(a0),d0
	jsr	sinset
	muls	rad(a1),d1
	muls	#$10000/320,d1
	swap	d1
	add.w	cxposi,d1
	move.w	d1,xposi(a0)
	muls	rad(a1),d0
	asr.l	#8,d0
	add.w	cyposi,d0
	move.w	d0,yposi(a0)
	bra.w	?top
?j1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	direc(a1),direc(a0)
?top
	moveq	#0,d0
	move.b	direc(a0),d0
	sub.b	#$10,d0
	lsr.b	#5,d0
	move.b	d0,d1
	lsl.w	#3,d0

	lea	?sstbl(pc),a2
	add.w	d0,a2
	move.w	(a2)+,sproffset(a0)
	move.w	(a2)+,d0
	add.w	d0,xposi(a0)
	move.w	(a2)+,d0
	add.w	d0,yposi(a0)
	move.b	(a2)+,patno(a0)
	move.b	actflg(a0),d0
	and.b	#$fc,d0
	or.b	(a2)+,d0
	move.b	d0,actflg(a0)

	tst.b	direc(a0)		; in upper field ?
	bpl.s	?ret

	cmp.b	#3,d1
	beq.s	?found
	cmp.b	#7,d1
	bne.s	?out
?found
	add.b	#3,patno(a0)
?out
	move.w	cyposi,d1
	sub.w	yposi(a0),d1
	add.w	d1,d1
	add.w	d1,yposi(a0)
?ret
	rts

?sstbl:
	sstm	$6262,020,020,$01,$01
	sstm	$623c,000,024,$00,$00
	sstm	$6262,-20,020,$01,$00
	sstm	$629c,-20,000,$02,$00
	sstm	$6262,-20,-20,$07,$00
	sstm	$623c,000,-24,$09,$00
	sstm	$6262,020,-20,$07,$01
	sstm	$629c,020,000,$02,$01

foxPosAdj:
	cmpi.b	#1,mstno(a1)
	bne.s	?not
	move.b	cddat(a1),d1
	and.w	#3,d1
	cmp.b	#2,d1
	bcc.s	?not
	move.b	fadjdat(pc,d1),d0
	ext.w	d0
	add.w	d0,xposi(a0)
	subi.w	#4,yposi(a0)
?not
	rts
fadjdat
	dc.b	4,-4

********************************************************************************
********************************************************************************

playchg:
	dc.w	playchg00-playchg	; 0°	run
	dc.w	playchg01-playchg	; 45°	run
	dc.w	playchg02-playchg	; 90°	run
	dc.w	playchg03-playchg	; ball
	dc.w	playchg04-playchg	; hit

playchg00:
	dc.b	4-1
	dc.b	0,1,2,3,-1
playchg01:
	dc.b	4-1
	dc.b	4,5,6,7,8,9,10,11,-1
playchg02:
	dc.b	4-1
	dc.b	12,13,14,15,-1
playchg03:
	dc.b	2-1
	dc.b	16,17,-1
playchg04:
	dc.b	4-1
	dc.b	0,4,12,4,0,4,12,4,-1

;;;	even

********************************************************************************

playpat:
	dc.w	srunsp00-playpat,srunsp01-playpat
	dc.w	srunsp02-playpat,srunsp03-playpat
	dc.w	srun45sp00-playpat,srun45sp01-playpat
	dc.w	srun45sp02-playpat,srun45sp03-playpat
	dc.w	srun45sp04-playpat,srun45sp05-playpat
	dc.w	srun45sp06-playpat,srun45sp07-playpat
	dc.w	srun90sp00-playpat,srun90sp01-playpat
	dc.w	srun90sp02-playpat,srun90sp03-playpat
	dc.w	nsbsp00-playpat,nsbsp01-playpat

;
;	Map table
;
srunsp00:
; S01              Hsize 048 Vsize 056
	dc.b	$00,$03

	spno	$e4,$0f,$8000,$f0
	spno	$04,$0a,$8010,$f0
	spno	$04,$01,$8019,$08

srunsp01:
; S02              Hsize 048 Vsize 056
	dc.b	$00,$03

	spno	$e4,$0a,$8000,$f2
	spno	$fc,$0d,$8009,$f0
	spno	$0c,$05,$8011,$f7

srunsp02:
; S03              Hsize 048 Vsize 056
	dc.b	$00,$03

	spno	$e4,$0e,$8000,$f0
	spno	$fc,$0d,$800c,$f0
	spno	$0c,$09,$8014,$f0

srunsp03:
; S04              Hsize 048 Vsize 056
	dc.b	$00,$03

	spno	$e4,$0a,$8800,$f6
	spno	$fc,$0d,$8009,$f0
	spno	$0c,$09,$8011,$f8


;
;	Map table
;
srun45sp00:
; S45R1            Hsize 056 Vsize 056
	dc.b	$00,$04

	spno	$e4,$0a,$8000,$ec
	spno	$e4,$03,$8009,$04
	spno	$ec,$01,$800d,$0c
	spno	$fc,$0e,$800f,$e4

srun45sp01:
; S45R2            Hsize 056 Vsize 056
	dc.b	$00,$05

	spno	$e4,$09,$8000,$f4
	spno	$ec,$01,$8006,$0c
	spno	$f4,$0d,$8008,$ec
	spno	$04,$0d,$8010,$e6		; e4
	spno	$14,$00,$8018,$ee		; ec

srun45sp02:
; S45R3            Hsize 056 Vsize 056
	dc.b	$00,$05

	spno	$e4,$04,$8000,$fb		; fc
	spno	$ec,$0e,$8002,$ec
	spno	$ec,$02,$800e,$0c
	spno	$04,$06,$8011,$e7		; e4
	spno	$04,$05,$8017,$f7		; f4

srun45sp03:
; S45R4            Hsize 056 Vsize 056
	dc.b	$00,$05

	spno	$e4,$04,$8000,$fc
	spno	$ec,$0f,$8002,$ec
	spno	$ec,$02,$8012,$0c
	spno	$04,$00,$8015,$e4
	spno	$0c,$05,$8016,$ea		; ec

srun45sp04:
; S45R5            Hsize 056 Vsize 056
	dc.b	$00,$04

	spno	$e4,$05,$8000,$fc
	spno	$ec,$03,$8004,$0c
	spno	$f4,$0e,$8008,$ec
	spno	$0c,$05,$8014,$ec


srun45sp05:
; S45R6            Hsize 056 Vsize 056
	dc.b	$00,$05

	spno	$e4,$05,$8000,$fc
	spno	$ec,$02,$8004,$0c
	spno	$f4,$0d,$8007,$ec
	spno	$04,$0d,$800f,$e8		; e4
	spno	$ec,$00,$8017,$f4


srun45sp06:
; S45R7            Hsize 056 Vsize 056
	dc.b	$00,$05

	spno	$e4,$09,$8000,$fb		; fc
	spno	$f4,$01,$8006,$0e		; 0c
	spno	$f4,$0d,$8008,$ee		; ec
	spno	$04,$0d,$8010,$e7		; ec
	spno	$14,$00,$8018,$ef		; f4
srun45sp07:
; S45R8            Hsize 056 Vsize 056
	dc.b	$00,$06

	spno	$e4,$00,$8000,$02		; 04
	spno	$ec,$0d,$8001,$f4
	spno	$fc,$00,$8009,$0c
	spno	$04,$01,$800a,$e4
	spno	$fc,$07,$800c,$ec
	spno	$fc,$06,$8014,$fc
;
;	Map table
;
srun90sp00:
; S90R1            Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f0,$06,$8000,$e8
	spno	$08,$00,$8006,$f0
	spno	$f0,$0f,$8007,$f8
srun90sp01:
; S90R2            Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f0,$06,$8000,$e8
	spno	$f1,$03,$8006,$f8
	spno	$f0,$0b,$800a,$00
srun90sp02:
; S90R3            Hsize 048 Vsize 048
	dc.b	$00,$03
 
	spno	$f1,$02,$8000,$e8
	spno	$f0,$02,$8003,$f0
	spno	$f0,$0f,$8006,$f8
srun90sp03:
; S90R4            Hsize 048 Vsize 048
	dc.b	$00,$03

	spno	$f8,$06,$8000,$e8
	spno	$ef,$03,$8006,$f8
	spno	$f0,$0b,$800a,$00


;
;	Map table
;
nsbsp00:
; S-B1             Hsize 048 Vsize 040
	dc.b	$00,$04

	spno	$ec,$07,$8000,$f0
	spno	$0c,$04,$8008,$f0
	spno	$ec,$07,$8800,$00
	spno	$0c,$04,$8808,$00

nsbsp01:
; S-B2             Hsize 048 Vsize 040
	dc.b	$00,$04

	spno	$ec,$07,$8000,$f0
	spno	$0c,$04,$8008,$f0
	spno	$ec,$07,$8800,$00
	spno	$0c,$04,$8808,$00


spa:
shadowpat:
	dc.w	shadowsp09-spa,shadow45sp09-spa,shadow90sp09-spa	; 100	
	dc.w	shadowsp08-spa,shadow45sp08-spa,shadow90sp08-spa	; 90	
	dc.w	shadowsp07-spa,shadow45sp07-spa,shadow90sp07-spa	; 80	
	dc.w	shadowsp06-spa,shadow45sp06-spa,shadow90sp06-spa	; 70	
	dc.w	shadowsp05-spa,shadow45sp05-spa,shadow90sp05-spa	; 60	
	dc.w	shadowsp04-spa,shadow45sp04-spa,shadow90sp04-spa	; 50	
	dc.w	shadowsp03-spa,shadow45sp03-spa,shadow90sp03-spa	; 40	
	dc.w	shadowsp02-spa,shadow45sp02-spa,shadow90sp02-spa	; 30	
	dc.w	shadowsp01-spa,shadow45sp01-spa,shadow90sp01-spa	; 20	
	dc.w	shadowsp00-spa,shadow45sp00-spa,shadow90sp00-spa	; 10	

;
;	Map table
;
shadowsp00:
; 10               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8000,$fc

shadowsp01:
; 20               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8001,$fc

shadowsp02:
; 30               Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$8002,$f8

shadowsp03:
; 40               Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$8004,$f8

shadowsp04:
; 50               Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$8006,$f8

shadowsp05:
; 60               Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$8008,$f4

shadowsp06:
; 70               Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$800b,$f4

shadowsp07:
; 80               Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$800e,$f0

shadowsp08:
; 90               Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$8016,$f0

shadowsp09:
; 100              Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$801e,$f0

;
;	Map table
;
shadow45sp00:
; 45R-10           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8000,$fc

shadow45sp01:
; 45R-20           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8001,$fc

shadow45sp02:
; 45R-30           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8002,$fc

shadow45sp03:
; 45R-40           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8003,$f8

shadow45sp04:
; 45R-50           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$8007,$f8

shadow45sp05:
; 45R-60           Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$05,$800b,$fc

shadow45sp06:
; 45R-70           Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$800f,$f4

shadow45sp07:
; 45R-80           Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$8018,$f4

shadow45sp08:
; 45R-90           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0a,$8021,$f8
shadow45sp09:
; 45R100           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$802a,$f0
;
;	Map table
;
shadow90sp00:
; 90R-10           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8000,$fc

shadow90sp01:
; 90R-20           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8001,$fc

shadow90sp02:
; 90R-30           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$8002,$fc

shadow90sp03:
; 90R-40           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$8004,$fc

shadow90sp04:
; 90R-50           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$8006,$fc

shadow90sp05:
; 90R-60           Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$8008,$fc

shadow90sp06:
; 90R-70           Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$800b,$fc

shadow90sp07:
; 90R-80           Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$800e,$fc

shadow90sp08:
; 90R-90           Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$8011,$fc
shadow90sp09:
; 90R-100          Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$8015,$fc



	include	spwrt.lib
