	list off
	include	equ.lib
	include macro.lib
	list on

	.public	pata,patapat,yukafpat
	.extern	frameout,frameoutchk,atariridesub
	.extern	actionsub,patchg,soundset

patatimer	equ	$30
patatimer_m	equ	$32
pataflag	equ	$34
pataand		equ	$36

*	globals	on
;------------------------------------------------------------------------------
pata:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	pata_move_tbl(pc,d0.w),d1
	jmp	pata_move_tbl(pc,d1.w)
pata_move_tbl:
	dc.w	patainit-pata_move_tbl
	dc.w	patamove-pata_move_tbl
	dc.w	patamove2-pata_move_tbl
patainit:
	addq.b	#word,r_no0(a0)
	move.l	#patapat,patbase(a0)
	move.w	#$4492,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$100/2,sprhsize(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	mulu	#60,d0
	move.w	d0,patatimer_m(a0)
	tst.b	userflag(a0)
	bpl.b	?jump
	addq.b	#word,r_no0(a0)
	move.l	#yukafpat,patbase(a0)
	move.w	#$04df,sproffset(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#2,mstno(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.w	d0,d1
	andi.w	#$0f,d0
	mulu	#6,d0
	move.w	d0,patatimer(a0)
	move.w	d0,patatimer_m(a0)
	andi.w	#$70,d1
	addi.w	#$10,d1
	lsl.w	#2,d1
	subq.w	#1,d1
	move.w	d1,pataand(a0)
	bra.b	patamove2
?jump:
patamove:
	subq.w	#1,patatimer(a0)
	bpl.b	?jump2
	move.w	patatimer_m(a0),patatimer(a0)
	bchg.b	#0,mstno(a0)
	tst.b	actflg(a0)
	bpl.b	?jump2
	move.w	#$bb,d0
	jsr	soundset
?jump2:
	lea	patachg,a1
	jsr	patchg
	tst.b	patno(a0)
	bne.b	?jump3
	move.w	#($80+22)/2,d1
	move.w	#$18/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	bra.w	frameoutchk
?jump3:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump4
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
?jump4:
	bra.w	frameoutchk

patamove2:
	move.w	gametimer,d0
	and.w	pataand(a0),d0
*	andi.w	#$3f,d0
	bne.b	?jump1
	move.b	#1,pataflag(a0)
?jump1:
	tst.b	pataflag(a0)
	beq.b	?jump2
	subq.w	#1,patatimer(a0)
	bpl.b	?jump2
	move.w	patatimer_m(a0),patatimer(a0)
	clr.b	pataflag(a0)
	bchg.b	#0,mstno(a0)
*	move.w	#$bb,d0
*	jsr	soundset
?jump2:
	lea	patachg,a1
	jsr	patchg
	tst.b	patno(a0)
	bne.b	?jump3
	move.w	#($20+22)/2,d1
	move.w	#$0e/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
*	cmpi.b	#word,r_no0(a0)
*	bne.b	?jump0
*	move.b	#word*2,r_no0(a0)
*?jump0:
	bra.w	frameoutchk
?jump3:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump4
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
?jump4:
	bra.w	frameoutchk
;------------------------------------------------------------------------------
patachg:
	dc.w	patachg0-patachg,patachg1-patachg
	dc.w	patachg2-patachg,patachg3-patachg
patachg0:
	dc.b	04-1	;timer
	dc.b	00,01,02,-2,01
patachg1:
	dc.b	04-1	;timer
	dc.b	02,01,00,-2,01
patachg2:
	dc.b	02-1	;timer
	dc.b	00,01,02,03,04,03+pc_udrev,02+pc_udrev,01+pc_udrev,00+pc_udrev
	dc.b	01+pc_alrev,02+pc_alrev,03+pc_alrev,04+pc_alrev
	dc.b	03+pc_lrrev,02+pc_lrrev,01+pc_lrrev,00,-2,01
*	dc.b	06-1	;timer
*	dc.b	00,01,02,01+pc_udrev,00+pc_udrev,-2,01
patachg3:
	dc.b	02-1	;timer
	dc.b	00,01,02,03,04,03+pc_udrev,02+pc_udrev,01+pc_udrev,00+pc_udrev
	dc.b	01+pc_alrev,02+pc_alrev,03+pc_alrev,04+pc_alrev
	dc.b	03+pc_lrrev,02+pc_lrrev,01+pc_lrrev,00,-2,01
*	dc.b	06-1	;timer
*	dc.b	00+pc_udrev,01+pc_alrev,02+pc_lrrev,01+pc_lrrev,00,-2,01
;------------------------------------------------------------------------------
patapat:
	dc.w	patasp0-patapat
	dc.w	patasp1-patapat
	dc.w	patasp2-patapat

patasp0	equ	$
; YUKA_D1          Ｈサイズ 064 Ｖサイズ 024
	dc.b	$04

	dc.b	$f4,$0e,$00,$00,$e0-32
	dc.b	$f4,$0e,$08,$00,$00-32+$100

	dc.b	$f4,$0e,$00,$00,$e0+32-$100
	dc.b	$f4,$0e,$08,$00,$00+32

patasp1	equ	$
; YUKA_D2          Ｈサイズ 064 Ｖサイズ 072
	dc.b	$08

	dc.b	$dc+22,$0f,$00,$0c,$e0-10-32
	dc.b	$04+22,$0f,$18,$0c,$00-10-32+$100
	dc.b	$ec+22-$100,$0a,$00,$1c,$00-10-32+$100
	dc.b	$fc+22-$100,$0a,$18,$1c,$e8-10-32

	dc.b	$dc+22,$0f,$08,$0c,$e0+10+32+32-$100
	dc.b	$04+22,$0f,$10,$0c,$00+10+32-32
	dc.b	$ec+22-$100,$0a,$08,$1c,$00+10+32-24
	dc.b	$fc+22-$100,$0a,$10,$1c,$e8+10+32+24-$100

patasp2	equ	$
; YUKA_D3          Ｈサイズ 024 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0+32-$100,$0b,$00,$25,$f4-32-32
	dc.b	$00+32,$0b,$10,$25,$f4-32-32

	dc.b	$e0+32-$100,$0b,$00,$25,$f4+32+32-$100
	dc.b	$00+32,$0b,$10,$25,$f4+32+32-$100

;------------------------------------------------------------------------------
yukafpat:
	dc.w	yukafsp0-yukafpat
	dc.w	yukafsp1-yukafpat
	dc.w	yukafsp2-yukafpat
	dc.w	yukafsp3-yukafpat
	dc.w	yukafsp4-yukafpat

yukafsp0	equ	$
; YUKA_F1          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$05,$00,$00,$f0
	dc.b	$f8,$05,$08,$00,$00

yukafsp1	equ	$
; YUKA_F4          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0d,$00,$14,$f0
	dc.b	$00,$0d,$00,$1c,$f0

yukafsp2	equ	$
; YUKA_F2          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$09,$00,$04,$f0
	dc.b	$00,$09,$00,$0a,$f8

yukafsp3	equ	$
; YUKA_F5          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$09,$00,$24,$f0
	dc.b	$00,$09,$00,$2a,$f8

yukafsp4	equ	$
; YUKA_F3          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$05,$00,$10,$f8
	dc.b	$00,$05,$10,$10,$f8

;------------------------------------------------------------------------------
	end

