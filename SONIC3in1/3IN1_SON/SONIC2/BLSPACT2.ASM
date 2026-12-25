;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
	include	spequ.lib
;;;	list

	xdef	play02,sptail

	xref	actionsub,patchg,sinset
	xref	dmactrset,sruncg
	xref	spplaywrtpat,shadowpat

	xref	CheckLRAccel,CalcSpeed,UpdatePosition,AdjustPosition,JumpCheck,GetDirec
	xref	CheckPatChg,SpecPatChg,CheckColi,dmacheck,PlayfieldCheck
	xref	hitmove,speedset_v,changePosition,inTheAirControle

play02:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	play02_move_tbl(pc,d0.w),d1
	jmp	play02_move_tbl(pc,d1.w)
play02_move_tbl:
	dc.w	play02init-play02_move_tbl
	dc.w	play02move-play02_move_tbl
	dc.w	play02jump-play02_move_tbl
	dc.w	0				; dummy(system reserved for player die)
	dc.w	play02fall-play02_move_tbl

play02init:
	addq.b	#word,r_no0(a0)
    ; Miles
	moveq	#0,d0
	move.w	d0,xposi_v(a0)
	move.w	#128,d1
	move.w	d1,yposi_v(a0)
	add.w	cxposi,d0
	move.w	d0,xposi(a0)
	add.w	cyposi,d1
	move.w	d1,yposi(a0)
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.l	#play2pat,patbase(a0)
	move.w	#$4300,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#REARPRI,sprpri(a0)
	move.w	#REARPOS,rad(a0)
	tst.w	playermode			; NEW BILL
	beq.s	?cnt
	move.b	#FRONTPRI,sprpri(a0)
	move.w	#FRONTPOS,rad(a0)
;;	clr.b	position_sw
?cnt						; END NEW BILL
	move.w	#$400,numofpats(a0)
	move.b	#$40,direc(a0)
	move.b	#1,foxpatno
	clr.b	colicnt(a0)
	clr.b	nodamage(a0)
	bsr	displayMiles
    ; Shadow
	move.l	#spmilesshadowwk,a1
	move.b	#sshadow_act,(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	add.w	#24,yposi(a1)
	move.l	#shadowpat,patbase(a1)
	move.w	#$623c,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.l	a0,actwkadr(a1)
    ; Tail
	move.l	#sptailwk,a1
	move.b	#sptail_act,(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	#sptailpat,patbase(a1)
	move.w	#$4316,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	sprpri(a0),sprpri(a1)
	sub.b	#1,sprpri(a1)
	move.l	a0,actwkadr(a1)
	move.l	a1,a0
	move.b	#1,tailpatno
	clr.b	nodamage(a0)
	move.l	actwkadr(a0),a0
	rts

play02move:
	tst.b	r_no1(a0)
	bne.s	play02move02
play02move01:
	bsr	AutoCheck

	lea	swdatafox,a2
	tst.w	playermode		; NEW BILL
	beq.s	?c0
	lea	swdata,a2
?c0					; END NEW BILL
	bsr	CheckLRAccel		; check left/right accel.
	bsr	CalcSpeed		; decel. based on where in loop
	moveq	#1,d0
	bsr	changePosition
	bsr	UpdatePosition		; update sonics position
	bsr	AdjustPosition
	lea	swdatafox+1,a2
	tst.w	playermode		; NEW BILL
	beq.s	?c1
	lea	swdata+1,a2
?c1					; END NEW BILL
	bsr	JumpCheck
	bsr	CheckPatChg
	lea	play2chg,a1
	bsr	SpecPatChg
	bsr	CheckColi
	bra	displayMiles		; check dma new patterm
play02move02:
	bsr	hitmove
	bsr	changePosition
	bsr	UpdatePosition
	bsr	AdjustPosition
	bra	displayMiles		; check dma new patterm

AutoCheck:
	tst.b	play_status
	bne.s	?out
	tst.w	playermode		; NEW BILL
	beq.s	?cnt
?out					; END NEW BILL
	rts
?cnt
	move.b	swdatafox,d0
	and.b	#$7f,d0
	beq.s	?chk1
	moveq	#0,d0
	moveq	#4-1,d1
	lea	playque,a1
?lp	move.l	d0,(a1)
	move.l	d0,(a1)
	dbra	d1,?lp
	move.w	#3*60,autotimer
	rts

?chk1	tst.w	autotimer
	beq.s	?chk2
	subq.w	#1,autotimer
	rts

?chk2	lea	playque+15*2,a1
	move.w	(a1),swdatafox
	rts

********************************************************************************

mtable:
	dc.l	spfoxram,spfox45ram,spfox90ram,spfoxballram

displayMiles:
	move.b	nodamage(a0),d0
	beq.s	?j1
	subq.b	#1,d0
	move.b	d0,nodamage(a0)
	and.b	#1,d0
	beq.s	?j1
	rts
?j1
	jsr	actionsub	;@@@	bsr	actionsub
;	bra.s	dmamiles		; check dma new patterm
dmamiles:
	lea	mtable(pc),a3
	lea	foxpatno,a4
	move.w	#$300*$20,d4		; dest in vdp
	moveq	#18,d1
	bra.w	dmacheck

********************************************************************************

play02jump:
	lea	swdatafox,a2
	tst.w	playermode		; NEW BILL
	beq.s	?c0
	lea	swdata,a2
?c0					; END NEW BILL
	bsr	inTheAirControle
	bsr	speedset_v
	bsr	PlayfieldCheck
	bsr	changePosition
	bsr	AdjustPosition
	bsr	GetDirec
	lea	play2chg,a1
	bsr	SpecPatChg
	bra	displayMiles		; check dma new patterm

play02fall:
	lea	swdatafox,a2
	tst.w	playermode		; NEW BILL
	beq.s	?c0
	lea	swdata,a2
?c0					; END NEW BILL
	bsr	inTheAirControle	
	bsr	speedset_v
	bsr	GetDirec
	bsr	PlayfieldCheck
	bsr	changePosition
	bsr	AdjustPosition
	bsr	CheckPatChg
	lea	play2chg,a1
	bsr	SpecPatChg
	bra	displayMiles		; check dma new patterm

********************************************************************************
********************************************************************************
;
; if fox mstno = 2, on a 90 degree
; if fox mstno = 1, on a 45 degree
; if fox mstno = 0, on level
; if fox mstno >= 3, don't display tail
;
sptail:
	move.l	actwkadr(a0),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	actflg(a1),actflg(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	mstno(a1),mstno(a0)
	move.b	sprpri(a1),d0
	subq.b	#1,d0
	move.b	d0,sprpri(a0)
	cmp.b	#3,mstno(a0)
	bcc.s	?leave
	lea	tailchg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra	displayTail
?leave
	rts

; a3 = stable for sonic / mtable for miles	NOT
; a4 = playpatno for sonic / foxpatno for miles	NOT
; d1 = offset to add to patno. 0 for sonic / 50 for miles	NOT
; d4 = dest. in vdp $2f2*$20 for sonic / $381*$20 for miles / $375 for tail

ttable:
	dc.l	sptailram,sptail45ram,sptail90ram
displayTail
	move.l	actwkadr(a0),a1
	move.b	nodamage(a1),d0
	beq.s	?j1
	and.b	#1,d0
	beq.s	?j1
	rts
?j1
	jsr	actionsub	;@@@	bsr	actionsub
;	bra	tdmacheck
tdmacheck	
	moveq	#0,d0
	move.b	patno(a0),d0
	cmp.b	tailpatno,d0
	beq.b	?end
	move.b	d0,tailpatno
	
	moveq	#0,d6
	cmp.b	#7,d0
	blt.s	?found
	addq	#4,d6
	cmp.b	#14,d0
	blt.s	?found
	addq	#4,d6
?found
	move.l	ttable(pc,d6.w),d6
	add.w	#36,d0			;36 is tail begin in spwrt
	add.w	d0,d0
	lea	spplaywrtpat,a2
	adda.w	(a2,d0.w),a2
	move.w	#$316*$20,d2

	moveq	#0,d1
	move.w	(a2)+,d1
	move.w	d1,d3
	lsr.w	#8,d3
	andi.w	#$00f0,d3
	addi.w	#$0010,d3
	andi.w	#$0fff,d1
	lsl.w	#1,d1
	add.l	d6,d1
	jsr	dmactrset
?end:
	rts

********************************************************************************
********************************************************************************

play2chg:
	dc.w	play2chg00-play2chg
	dc.w	play2chg01-play2chg
	dc.w	play2chg02-play2chg
	dc.w	play2chg03-play2chg

play2chg00:
	dc.b	4-1
	dc.b	0,1,2,3,-1
play2chg01:
	dc.b	4-1
	dc.b	4,5,6,7,8,9,10,11,-1
play2chg02:
	dc.b	4-1
	dc.b	12,13,14,15,-1
play2chg03:
	dc.b	2-1
	dc.b	16,17,-1
;;;	even

play2pat:
	dc.w	mrunsp00-play2pat,mrunsp01-play2pat
	dc.w	mrunsp02-play2pat,mrunsp03-play2pat
	dc.w	mrun45sp00-play2pat,mrun45sp01-play2pat
	dc.w	mrun45sp02-play2pat,mrun45sp03-play2pat
	dc.w	mrun45sp04-play2pat,mrun45sp05-play2pat
	dc.w	mrun45sp06-play2pat,mrun45sp07-play2pat
	dc.w	mrun90sp00-play2pat,mrun90sp01-play2pat
	dc.w	mrun90sp02-play2pat,mrun90sp03-play2pat
	dc.w	mballsp00-play2pat,mballsp01-play2pat
;
;	Map table
;
mrunsp00:
; M01              Hsize 032 Vsize 048
	dc.b	$00,$03

	spno	$e8,$0a,$8000,$f4
	spno	$00,$09,$8009,$f4
	spno	$10,$00,$800f,$f4

mrunsp01:
; M02              Hsize 032 Vsize 048
	dc.b	$00,$04

	spno	$e8,$0c,$8000,$f0
	spno	$f0,$09,$8004,$f3
	spno	$00,$0c,$800a,$f0
	spno	$08,$05,$800e,$f8

mrunsp02:
; M03              Hsize 032 Vsize 048
	dc.b	$00,$04

	spno	$e8,$0c,$8000,$f0
	spno	$f0,$09,$8004,$f3
	spno	$00,$0c,$800a,$f0
	spno	$08,$05,$800e,$f8

mrunsp03:
; M04              Hsize 032 Vsize 048
	dc.b	$00,$05

	spno	$e8,$0c,$8800,$f0
	spno	$f0,$09,$8804,$f5
	spno	$00,$0c,$800a,$f0
	spno	$08,$05,$800e,$f8
	spno	$10,$00,$8012,$08

;
;	Map table
;
mrun45sp00:
; M45R1            Hsize 048 Vsize 056
	dc.b	$00,$03

	spno	$e1,$05,$8000,$00
	spno	$f1,$0d,$8004,$f8
	spno	$01,$0d,$800c,$ec

mrun45sp01:
; M45R2            Hsize 048 Vsize 056
	dc.b	$00,$04

	spno	$e1,$01,$8000,$00
	spno	$f1,$0d,$8002,$f7
	spno	$01,$0a,$800a,$ef
	spno	$01,$01,$8013,$07

mrun45sp02:
; M45R3            Hsize 048 Vsize 056
	dc.b	$00,$05

	spno	$e8,$00,$8000,$00
	spno	$ec,$08,$8001,$f8
	spno	$f4,$0d,$8004,$f0
	spno	$f4,$00,$800c,$10
	spno	$04,$09,$800d,$f0

mrun45sp03:
; M45R4            Hsize 048 Vsize 056
	dc.b	$00,$04

	spno	$e9,$00,$8000,$01
	spno	$f1,$0f,$8001,$f0
	spno	$f9,$00,$8011,$10
	spno	$11,$04,$8012,$f0

mrun45sp04:
; M45R5            Hsize 048 Vsize 056
	dc.b	$00,$04

	spno	$e2,$05,$8000,$00
	spno	$f2,$0c,$8004,$f8
	spno	$fa,$07,$8008,$f0
	spno	$fa,$09,$8010,$00

mrun45sp05:
; M45R6            Hsize 048 Vsize 056
	dc.b	$00,$05

	spno	$e8,$00,$8000,$00
	spno	$f0,$0d,$8001,$f0
	spno	$f8,$00,$8009,$10
	spno	$00,$0d,$800a,$f0
	spno	$10,$04,$8012,$f0

mrun45sp06:
; M45R7            Hsize 048 Vsize 056
	dc.b	$00,$05

	spno	$e8,$00,$8000,$00
	spno	$f0,$0e,$8001,$f0
	spno	$f8,$00,$800d,$10
	spno	$08,$0c,$800e,$e8
	spno	$10,$04,$8012,$f0

mrun45sp07:
; M45R8            Hsize 048 Vsize 056
	dc.b	$00,$04

	spno	$e8,$00,$8000,$00
	spno	$f0,$0e,$8001,$f0
	spno	$f8,$00,$800d,$10
	spno	$08,$0d,$800e,$e8



;
;	Map table
;
mrun90sp00:
; M90R1            Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f8,$0a,$8000,$ec
	spno	$f0,$07,$8009,$04

mrun90sp01:
; M90R2            Hsize 040 Vsize 032
	dc.b	$00,$03

	spno	$f8,$05,$8000,$ec
	spno	$08,$00,$8004,$f4
	spno	$f0,$0b,$8005,$fc

mrun90sp02:
; M90R3            Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f7,$01,$8000,$ec
	spno	$f0,$0f,$8002,$f4

mrun90sp03:
; M90R4            Hsize 040 Vsize 032
	dc.b	$00,$03

	spno	$f8,$02,$8000,$ec
	spno	$f0,$02,$8003,$f4
	spno	$f0,$0b,$8006,$fc


;
;	Map table
;
mballsp00:
; M-B1             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$8000,$f0
	spno	$f0,$07,$8800,$00

mballsp01:
; M-B2             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$8000,$f0
	spno	$f0,$07,$8800,$00



********************************************************************************
tailchg:
	dc.w	tailchg0-tailchg,tailchg1-tailchg,tailchg2-tailchg
tailchg0:
	dc.b	4-1
	dc.b	0,1,2,3,4,5,6,-1
tailchg1:
	dc.b	4-1
	dc.b	7,8,9,10,11,12,13,-1
tailchg2:
	dc.b	4-1
	dc.b	14,15,16,17,18,19,20,-1
;;;	even
;-------------------------------------------------------------------------------

spt:
sptailpat:
	dc.w	mtsp00-spt,mtsp01-spt
	dc.w	mtsp02-spt,mtsp03-spt
	dc.w	mtsp04-spt,mtsp05-spt
	dc.w	mtsp06-spt
	dc.w	mt45rsp00-spt,mt45rsp01-spt
	dc.w	mt45rsp02-spt,mt45rsp03-spt
	dc.w	mt45rsp04-spt,mt45rsp05-spt
	dc.w	mt45rsp06-spt
	dc.w	mt90rsp00-spt,mt90rsp01-spt
	dc.w	mt90rsp02-spt,mt90rsp03-spt
	dc.w	mt90rsp04-spt,mt90rsp05-spt
	dc.w	mt90rsp06-spt
;
;	Map table
;
mtsp00:
; M-T1             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$fa,$06,$8000,$fa

mtsp01:
; M-T2             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$00,$0a,$8000,$f8

mtsp02:
; M-T3             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$08,$09,$8000,$f8

mtsp03:
; M-T4             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$ff,$06,$8000,$f7

mtsp04:
; M-T5             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f7,$07,$8000,$f5

mtsp05:
; M-T6             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f7,$0a,$8000,$f0

mtsp06:
; M-T7             Hsize 032 Vsize 048
	dc.b	$00,$01

	spno	$f7,$0a,$8000,$f0


;
;	Map table
;
mt45rsp00:
; M45R-T1          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00,$0a,$8000,$f4

mt45rsp01:
; M45R-T2          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$08,$09,$8000,$f3

mt45rsp02:
; M45R-T3          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00,$06,$8000,$f1

mt45rsp03:
; M45R-T4          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8,$07,$8000,$f4

mt45rsp04:
; M45R-T5          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8,$0b,$8000,$f2

mt45rsp05:
; M45R-T6          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8,$0a,$8000,$f3

mt45rsp06:
; M45R-T7          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8,$0a,$8000,$f4



;
;	Map table
;
mt90rsp00:
; M90R-T1          Hsize 040 Vsize 032
	dc.b	$00,$01

	spno	$fc,$09,$8000,$ea

mt90rsp01:
; M90R-T2          Hsize 040 Vsize 032
	dc.b	$00,$01

	spno	$f8,$0a,$8000,$ed

mt90rsp02:
; M90R-T3          Hsize 040 Vsize 032
	dc.b	$00,$01

	spno	$f8,$06,$8000,$ed

mt90rsp03:
; M90R-T4          Hsize 040 Vsize 032
	dc.b	$00,$01

	spno	$f7,$09,$8000,$ed

mt90rsp04:
; M90R-T5          Hsize 040 Vsize 032
	dc.b	$00,$01

	spno	$f5,$0d,$8000,$e5

mt90rsp05:
; M90R-T6          Hsize 040 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0a,$8000,$ed

mt90rsp06:
; M90R-T7          Hsize 040 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0a,$8000,$ed

