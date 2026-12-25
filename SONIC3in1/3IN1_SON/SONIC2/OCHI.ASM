;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	ochi,ochipat,nobi,nobipat,breakgosubt
	xref	frameout,frameout2,speedset2,sinset,emycol_d,soundset
	xref	actionsub,actwkchk2,atariridesub,dualmodesub,frameoutchk

xposi_m		equ	$30
yposi_m		equ	$32
ochitimer	equ	$34
ochiflag	equ	$36

*	globals	on

;------------------------------------------------------------------------------
ochi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ochi_move_tbl(pc,d0.w),d1
	jmp	ochi_move_tbl(pc,d1.w)
ochi_move_tbl:
	dc.w	ochiinit-ochi_move_tbl
	dc.w	ochimove-ochi_move_tbl
ochiinit:
	addq.b	#word,r_no0(a0)
	move.l	#ochipat,patbase(a0)
	move.w	#$2000,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#$40/2,sprvsize(a0)
	move.b	#4,sprpri(a0)

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	addq.b	#word,r_no0(a1)
	addq.b	#word,r_no1(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$30,yposi(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#$20/2,sprvsize(a1)
	move.b	#4,sprpri(a1)
	move.b	#1,patno(a1)
?worknai:

ochimove:
	move.w	xposi(a0),-(sp)
	bsr.w	ochikind
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	(sp)+,d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

ochikind:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	ochikindtbl(pc,d0.w),d1
	jmp	ochikindtbl(pc,d1.w)
ochikindtbl:
	dc.w	ochi_no-ochikindtbl		;0
	dc.w	ochi_wt-ochikindtbl		;2
	dc.w	ochi_wave-ochikindtbl		;4
	dc.w	ochi_dm-ochikindtbl		;6
ochi_wt:
	tst.w	editmode
	bne.b	?jump2
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcc.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#16*8,d0
	bcc.b	?jump2
	move.b	#word*2,r_no1(a0)
	move.w	#8,ochitimer(a0)
?jump2:
ochi_no:
	rts
ochi_wave:
	move.w	ochitimer(a0),d0
	subq.w	#1,d0
	bcc.b	?jump
	addq.b	#word,r_no1(a0)
	rts
?jump:
	move.w	d0,ochitimer(a0)
	move.b	ochi_wave_tbl(pc,d0.w),d0
	ext.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	rts
ochi_wave_tbl:
	dc.b	$00,$01,$ff,$01,$00,$ff,$00,$01

ochi_dm:
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0038,yspeed(a0)
	bsr.w	emycol_d
	tst.w	d1
	bpl.w	?jump2
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#2,patno(a0)
	clr.b	r_no1(a0)
?jump2:
	rts
;------------------------------------------------------------------------------
ochipat:
	dc.w	ochi0fsp00-ochipat
	dc.w	ochi0fsp01-ochipat
	dc.w	ochi0fsp02-ochipat
ochi0fsp00:
; OCHIHASI         Hsize 064 Vsize 104
	dc.b	$00,$06

	spno	$e0,$05,$005d,$e0
	spno	$e0,$05,$085d,$10
	spno	$e0,$0d,$0061,$f0
	spno	$f0,$0d,$0069,$f0
	spno	$00,$0d,$0069,$f0
	spno	$10,$0d,$0071,$f0

ochi0fsp01:
; OCHIHASI         Hsize 064 Vsize 104
	dc.b	$00,$03

	spno	$f0,$0d,$0069,$f0
	spno	$00,$0d,$0079,$f0
	spno	$10,$04,$0081,$f0

ochi0fsp02:
; OCHIHASI         Hsize 064 Vsize 104
	dc.b	$00,$04

; NEMOTO           Hsize 032 Vsize 016
	spno	$09,$0d,$208b,$f0

	spno	$f0,$0d,$0069,$f0
	spno	$00,$0d,$0079,$f0
	spno	$10,$04,$0081,$f0

;------------------------------------------------------------------------------
nobitimer	equ	$34
;------------------------------------------------------------------------------
nobi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	nobi_move_tbl(pc,d0.w),d1
	jmp	nobi_move_tbl(pc,d1.w)
nobi_move_tbl:
	dc.w	nobiinit-nobi_move_tbl
	dc.w	nobimove-nobi_move_tbl
	dc.w	nobimove2-nobi_move_tbl
nobiinit:
	addq.b	#word,r_no0(a0)
	move.l	#nobipat,patbase(a0)
	move.w	#$2000,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#$30/2,sprvsize(a0)
	move.b	#4,sprpri(a0)
nobimove:
	move.w	xposi(a0),-(sp)
	bsr.w	nobikind
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	(sp)+,d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	bne.w	?jump2
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?jump2:
	lea	nobispdtbl,a4
	lea	nobitimertbl,a2
	addq.b	#7,patno(a0)
	bsr.w	breakgosubt
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	bsr.b	?sub
	lea	playerwk2,a1
	addq.b	#1,d6
	bsr.b	?sub
	bra.w	nobimove2
?sub:
	bclr.b	d6,cddat(a0)
	beq.b	?end
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
?end:
	rts


nobikind:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	nobikindtbl(pc,d0.w),d1
	jmp	nobikindtbl(pc,d1.w)
nobikindtbl:
	dc.w	nobi_wt-nobikindtbl		;0
	dc.w	nobi_up-nobikindtbl		;2
	dc.w	nobi_no-nobikindtbl		;4
nobi_wt:
	tst.w	editmode
	bne.b	?jump2
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcc.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#8*8,d0
	bcc.b	?jump2
	move.b	#word,r_no1(a0)
?jump2:
nobi_no:
	rts
nobi_up:
	subq.w	#1,nobitimer(a0)
	bcc.b	?jump
	move.w	#4-1,nobitimer(a0)
	subq.w	#4,yposi(a0)
	addq.b	#4,sprvsize(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#6,patno(a0)
	bne.b	?jump
	move.b	#word*2,r_no1(a0)
?jump:
	rts

nobimove2:
	tst.b	breaktimer(a0)
	beq.b	?jump
	subq.b	#1,breaktimer(a0)
	bra.b	?jump2
?jump:
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
?jump2:
	tst.b	actflg(a0)
	bpl.w	frameout_	;@@@	bpl.w	frameout
	jmp	actionsub	;@@@	bra.w	actionsub
nobitimertbl:
	dc.b	00*1,00*1,00*1,00*1,04*1,04*1,08*1,08*1
	dc.b	12*1,12*1,16*1,16*1,20*1,20*1
nobispdtbl:
	dc.w	-$200/1,-$200*1,$0200/1,-$200*1
	dc.w	-$1c0/1,-$1c0*1,$01c0/1,-$1c0*1
	dc.w	-$180/1,-$180*1,$0180/1,-$180*1
	dc.w	-$140/1,-$140*1,$0140/1,-$140*1
	dc.w	-$100/1,-$100*1,$0100/1,-$100*1
	dc.w	-$0c0/1,-$0c0*1,$00c0/1,-$0c0*1
	dc.w	-$080/1,-$080*1,$0080/1,-$080*1
;------------------------------------------------------------------------------
breaktimer	equ	$3f
;------------------------------------------------------------------------------
breakgosubt:
	moveq	#0,d0
	move.b	patno(a0),d0
	add.w	d0,d0
	move.l	patbase(a0),a3
	adda.w	(a3,d0.w),a3
	move.w	(a3)+,d1
	subq.w	#1,d1
	bset.b	#af_onespr,actflg(a0)
	move.b	actno(a0),d4
	move.b	actflg(a0),d5
	movea.l	a0,a1
	bra.b	?jump
?loop:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.w	#8,a3
?jump:
	move.b	#word*2,r_no0(a1)
	move.b	d4,actno(a1)
	move.l	a3,patbase(a1)
	move.b	d5,actflg(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	sprpri(a0),sprpri(a1)
	move.b	sprhsize(a0),sprhsize(a1)
	move.w	(a4)+,xspeed(a1)
	move.w	(a4)+,yspeed(a1)
	move.b	(a2)+,breaktimer(a1)
	dbra	d1,?loop
?worknai:
	move.w	#$cb,d0			*b9,d0
	jmp	soundset
;------------------------------------------------------------------------------
nobipat:
	dc.w	nobihasisp00-nobipat
	dc.w	nobihasisp01-nobipat
	dc.w	nobihasisp02-nobipat
	dc.w	nobihasisp03-nobipat
	dc.w	nobihasisp04-nobipat
	dc.w	nobihasisp05-nobipat
	dc.w	nobihasisp06-nobipat
	dc.w	nobihasisp10-nobipat
	dc.w	nobihasisp11-nobipat
	dc.w	nobihasisp12-nobipat
	dc.w	nobihasisp13-nobipat
	dc.w	nobihasisp14-nobipat
	dc.w	nobihasisp15-nobipat
	dc.w	nobihasisp16-nobipat
nobihasisp00:
; NOBI             Hsize 064 Vsize 048
	dc.b	$00,$06

; NEMOTO           Hsize 032 Vsize 016
	spno	$10,$0d,$208b,$f0

	spno	$e8,$05,$005d,$e0
	spno	$e8,$05,$085d,$10
	spno	$e8,$0d,$0061,$f0
	spno	$f8,$0d,$0069,$f0
	spno	$08,$0d,$0083,$f0

nobihasisp01:
; NOBI             Hsize 064 Vsize 056
	dc.b	$00,$07

; NEMOTO           Hsize 032 Vsize 016
	spno	$14,$0d,$208b,$f0

	spno	$e4,$05,$005d,$e0
	spno	$e4,$05,$085d,$10
	spno	$e4,$0d,$0061,$f0
	spno	$f4,$0d,$0069,$f0
	spno	$fc,$0d,$0069,$f0
	spno	$0c,$0d,$0083,$f0

nobihasisp02:
; NOBI             Hsize 064 Vsize 064
	dc.b	$00,$07

; NEMOTO           Hsize 032 Vsize 016
	spno	$18,$0d,$208b,$f0

	spno	$e0,$05,$005d,$e0
	spno	$e0,$05,$085d,$10
	spno	$e0,$0d,$0061,$f0
	spno	$f0,$0d,$0069,$f0
	spno	$00,$0d,$0069,$f0
	spno	$10,$0d,$0083,$f0

nobihasisp03:
; NOBI             Hsize 064 Vsize 072
	dc.b	$00,$08

; NEMOTO           Hsize 032 Vsize 016
	spno	$1c,$0d,$208b,$f0

	spno	$dc,$05,$005d,$e0
	spno	$dc,$05,$085d,$10
	spno	$dc,$0d,$0061,$f0
	spno	$ec,$0d,$0069,$f0
	spno	$fc,$0d,$0069,$f0
	spno	$04,$0d,$0069,$f0
	spno	$14,$0d,$0083,$f0

nobihasisp04:
; NOBI             Hsize 064 Vsize 080
	dc.b	$00,$08

; NEMOTO           Hsize 032 Vsize 016
	spno	$20,$0d,$208b,$f0

	spno	$d8,$05,$005d,$e0
	spno	$d8,$05,$085d,$10
	spno	$d8,$0d,$0061,$f0
	spno	$e8,$0d,$0069,$f0
	spno	$f8,$0d,$0069,$f0
	spno	$08,$0d,$0069,$f0
	spno	$18,$0d,$0083,$f0

nobihasisp05:
; NOBI             Hsize 064 Vsize 088
	dc.b	$00,$09

; NEMOTO           Hsize 032 Vsize 016
	spno	$24,$0d,$208b,$f0

	spno	$d4,$05,$005d,$e0
	spno	$d4,$05,$085d,$10
	spno	$d4,$0d,$0061,$f0
	spno	$e4,$0d,$0069,$f0
	spno	$f4,$0d,$0069,$f0
	spno	$04,$0d,$0069,$f0
	spno	$0c,$0d,$0069,$f0
	spno	$1c,$0d,$0083,$f0

nobihasisp06:
; NOBI             Hsize 064 Vsize 096
	dc.b	$00,$09

; NEMOTO           Hsize 032 Vsize 016
	spno	$28,$0d,$208b,$f0

	spno	$d0,$05,$005d,$e0
	spno	$d0,$05,$085d,$10
	spno	$d0,$0d,$0061,$f0
	spno	$e0,$0d,$0069,$f0
	spno	$f0,$0d,$0069,$f0
	spno	$00,$0d,$0069,$f0
	spno	$10,$0d,$0069,$f0
	spno	$20,$0d,$0083,$f0

;------------------------------------------------------------------------------
nobihasisp10:
; NOBI             Hsize 064 Vsize 048
	dc.b	$00,$08

	spno	$e8,$05,$005d,$e0
	spno	$e8,$05,$085d,$10
	spno	$e8,$05,$0061,$f0
	spno	$e8,$05,$0065,$00
	spno	$f8,$05,$0069,$f0
	spno	$f8,$05,$006d,$00
	spno	$08,$05,$0083,$f0
	spno	$08,$05,$0087,$00

nobihasisp11:
; NOBI             Hsize 064 Vsize 056
	dc.b	$00,$0a

	spno	$e4,$05,$005d,$e0
	spno	$e4,$05,$085d,$10
	spno	$e4,$05,$0061,$f0
	spno	$e4,$05,$0065,$00
	spno	$f4,$05,$0069,$f0
	spno	$f4,$05,$006d,$00
	spno	$fc,$05,$0069,$f0
	spno	$fc,$05,$006d,$00
	spno	$0c,$05,$0083,$f0
	spno	$0c,$05,$0087,$00

nobihasisp12:
; NOBI             Hsize 064 Vsize 064
	dc.b	$00,$0a

	spno	$e0,$05,$005d,$e0
	spno	$e0,$05,$085d,$10
	spno	$e0,$05,$0061,$f0
	spno	$e0,$05,$0065,$00
	spno	$f0,$05,$0069,$f0
	spno	$f0,$05,$006d,$00
	spno	$00,$05,$0069,$f0
	spno	$00,$05,$006d,$00
	spno	$10,$05,$0083,$f0
	spno	$10,$05,$0087,$00

nobihasisp13:
; NOBI             Hsize 064 Vsize 072
	dc.b	$00,$0c

	spno	$dc,$05,$005d,$e0
	spno	$dc,$05,$085d,$10
	spno	$dc,$05,$0061,$f0
	spno	$dc,$05,$0065,$00
	spno	$ec,$05,$0069,$f0
	spno	$ec,$05,$006d,$00
	spno	$fc,$05,$0069,$f0
	spno	$fc,$05,$006d,$00
	spno	$04,$05,$0069,$f0
	spno	$04,$05,$006d,$00
	spno	$14,$05,$0083,$f0
	spno	$14,$05,$0087,$00

nobihasisp14:
; NOBI             Hsize 064 Vsize 080
	dc.b	$00,$0c

	spno	$d8,$05,$005d,$e0
	spno	$d8,$05,$085d,$10
	spno	$d8,$05,$0061,$f0
	spno	$d8,$05,$0065,$00
	spno	$e8,$05,$0069,$f0
	spno	$e8,$05,$006d,$00
	spno	$f8,$05,$0069,$f0
	spno	$f8,$05,$006d,$00
	spno	$08,$05,$0069,$f0
	spno	$08,$05,$006d,$00
	spno	$18,$05,$0083,$f0
	spno	$18,$05,$0087,$00

nobihasisp15:
; NOBI             Hsize 064 Vsize 088
	dc.b	$00,$0e

	spno	$d4,$05,$005d,$e0
	spno	$d4,$05,$085d,$10
	spno	$d4,$05,$0061,$f0
	spno	$d4,$05,$0065,$00
	spno	$e4,$05,$0069,$f0
	spno	$e4,$05,$006d,$00
	spno	$f4,$05,$0069,$f0
	spno	$f4,$05,$006d,$00
	spno	$04,$05,$0069,$f0
	spno	$04,$05,$006d,$00
	spno	$0c,$05,$0069,$f0
	spno	$0c,$05,$006d,$00
	spno	$1c,$05,$0083,$f0
	spno	$1c,$05,$0087,$00

nobihasisp16:
; NOBI             Hsize 064 Vsize 096
	dc.b	$00,$0e

	spno	$d0,$05,$005d,$e0
	spno	$d0,$05,$085d,$10
	spno	$d0,$05,$0061,$f0
	spno	$d0,$05,$0065,$00
	spno	$e0,$05,$0069,$f0
	spno	$e0,$05,$006d,$00
	spno	$f0,$05,$0069,$f0
	spno	$f0,$05,$006d,$00
	spno	$00,$05,$0069,$f0
	spno	$00,$05,$006d,$00
	spno	$10,$05,$0069,$f0
	spno	$10,$05,$006d,$00
	spno	$20,$05,$0083,$f0
	spno	$20,$05,$0087,$00

;------------------------------------------------------------------------------
frameout_:			;@@@
	jmp	frameout	;@@@
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
