	list off
	include	equ.lib
	include macro.lib
	list on

	.public	advasp0,advasp1,patchg
	.extern	actionsub,frameout

;------------------------------------------------------------------------------
advasp0:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	advasp00_move_tbl(pc,d0.w),d1
	jmp	advasp00_move_tbl(pc,d1.w)
advasp00_move_tbl:
	dc.w	advasp00init-advasp00_move_tbl
	dc.w	advasp00move-advasp00_move_tbl
	dc.w	advasp00die-advasp00_move_tbl
	dc.w	advasp00erase-advasp00_move_tbl
advasp00init:
	addq.b	#word,r_no0(a0)
	move.w	#$0f0,hposi(a0)
	move.w	#$096+09*8,vposi(a0)
	move.l	#sonicsppat,patbase(a0)
	move.w	#$2300,sproffset(a0)
	move.b	#1,sprpri(a0)
	move.b	#30-1,pattimm(a0)
	lea	sonicspchg,a1
	bsr.w	patchg
advasp00move:
	subq.b	#1,pattimm(a0)
	bpl.b	?end
	addq.b	#word,r_no0(a0)
	bra.w	actionsub
?end:
	rts
advasp00die:
	subi.w	#$8,vposi(a0)
	cmp.w	#$096,vposi(a0)
	bne.b	?end
*	move.b	#00,pattim(a0)
	addq.b	#word,r_no0(a0)
?end:
	bra.w	actionsub
	rts
advasp00erase:
	lea	sonicspchg,a1
	bsr.w	patchg
	bra.w	actionsub
	rts
;------------------------------------------------------------------------------
advasp1:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	advasp1_move_tbl(pc,d0.w),d1
	jsr	advasp1_move_tbl(pc,d1.w)
	bra.w	actionsub
advasp1_move_tbl:
	dc.w	advasp1init-advasp1_move_tbl
	dc.w	advasp1move-advasp1_move_tbl
	dc.w	advasp1move2-advasp1_move_tbl
advasp1init:
	addq.b	#word,r_no0(a0)
	move.w	#$0d0,hposi(a0)
	move.w	#$130,vposi(a0)
	move.l	#advasppat,patbase(a0)
	move.w	#$0200,sproffset(a0)
	cmpi.b	#2,patno(a0)
	bcs.b	advasp1move
	addq.b	#word,r_no0(a0)
	cmpi.b	#3,patno(a0)
	bne.b	advasp1move2
	move.w	#$2510,sproffset(a0)
	move.w	#$170,hposi(a0)
	move.w	#$0f8,vposi(a0)
advasp1move2:
	rts
advasp1move:
	lea	advaspchg,a1
	bra.w	patchg
;------------------------------------------------------------------------------
sonicspchg:
	dc.w	sonicchg00-sonicspchg
sonicchg00:
	dc.b	07	;timer
	dc.b	00,01,02,03,04,05,06,07,-2,2

;------------------------------------------------------------------------------
advaspchg:
	dc.w	advchg00-advaspchg
advchg00:
	dc.b	32-1	;timer
	dc.b	00,01,-1

;------------------------------------------------------------------------------
patchg:
	moveq	#0,d0
	move.b	mstno(a0),d0
	cmp.b	mstno+1(a0),d0
	beq.b	?jump
	move.b	d0,mstno+1(a0)
	move.b	#0,patcnt(a0)
	move.b	#0,pattim(a0)
?jump:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	add.w	d0,d0
	adda.w	(a1,d0.w),a1
	move.b	(a1),pattim(a0)
	;
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	1(a1,d1.w),d0
	bmi.b	?sub
?subend:
	move.b	d0,d1
	andi.b	#$1f,d0
	move.b	d0,patno(a0)
	move.b	cddat(a0),d0
*	andi.b	#3,d0
*	lsr.b	#5,d1
	rol.b	#3,d1
	eor.b	d0,d1
	andi.b	#3,d1
	andi.b	#$fc,actflg(a0)
	or.b	d1,actflg(a0)
	addq.b	#1,patcnt(a0)
?end:
	rts
?sub:
	addq.b	#1,d0
	bne.b	?sub2
;-1
	move.b	#0,patcnt(a0)
	move.b	1(a1),d0
	bra.b	?subend
?sub2:
	addq.b	#1,d0
	bne.b	?sub3
;-2
	move.b	2(a1,d1.w),d0
	sub.b	d0,patcnt(a0)
	sub.b	d0,d1
	move.b	1(a1,d1.w),d0
	bra.b	?subend
?sub3:
	addq.b	#1,d0
	bne.b	?sub4
;-3
	move.b	2(a1,d1.w),mstno(a0)
?sub4:
	addq.b	#1,d0
	bne.b	?sub5
;-4
	addq.b	#word,r_no0(a0)
?sub5:
	addq.b	#1,d0
	bne.b	?sub6
;-5
	move.b	#0,patcnt(a0)
	clr.b	r_no1(a0)
?sub6:
	addq.b	#1,d0
	bne.b	?sub7
;-6
	addq.b	#word,r_no1(a0)
?sub7:
	rts
;------------------------------------------------------------------------------
advasppat:
	dc.w	advasp00-advasppat
	dc.w	advasp01-advasppat
	dc.w	advasp02-advasppat
	dc.w	advasp03-advasppat
advasp01	equ	$
; PRESS            Ｈサイズ 144 Ｖサイズ 008
	dc.b	$06
advasp00	equ	$
	dc.b	$00,$0c,$00,$f0,$00
	dc.b	$00,$00,$00,$f3,$20
	dc.b	$00,$00,$00,$f3,$30
	dc.b	$00,$0c,$00,$f4,$38
	dc.b	$00,$08,$00,$f8,$60
	dc.b	$00,$08,$00,$fb,$78

advasp02	equ	$
	dc.b	10*3

	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80
	dc.b	$b8,$0f,$00,$00,$80

	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80
	dc.b	$d8,$0f,$00,$00,$80

	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80
	dc.b	$f8,$0f,$00,$00,$80

advasp03	equ	$
; TM.DS            Ｈサイズ 016 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$04,$00,$00,$f8

sonicsppat:
	dc.w	sonicsp0-sonicsppat
	dc.w	sonicsp1-sonicsppat
	dc.w	sonicsp2-sonicsppat
	dc.w	sonicsp3-sonicsppat
	dc.w	sonicsp4-sonicsppat
	dc.w	sonicsp5-sonicsppat
	dc.w	sonicsp6-sonicsppat
	dc.w	sonicsp7-sonicsppat

;
;	マップ　テーブル
;
sonicsp0	equ	$
; S01              Ｈサイズ 072 Ｖサイズ 096
	dc.b	$0a

	dc.b	$08,$08,$00,$00,$08
	dc.b	$10,$0f,$00,$03,$08
	dc.b	$10,$0f,$00,$13,$28
	dc.b	$30,$0e,$00,$23,$08
	dc.b	$30,$0e,$00,$2f,$28
	dc.b	$48,$0d,$00,$3b,$00
	dc.b	$48,$09,$00,$43,$20
	dc.b	$48,$00,$00,$49,$38
	dc.b	$58,$0c,$00,$4a,$08
	dc.b	$58,$00,$00,$4e,$28

sonicsp1	equ	$
; S02              Ｈサイズ 080 Ｖサイズ 096
	dc.b	$0a+$05

	dc.b	$10+$38,$0e,$01,$bd,$00+$20
	dc.b	$00+$38,$05,$01,$c9,$18+$20
	dc.b	$08+$38,$00,$01,$cd,$10+$20
	dc.b	$10+$38,$00,$01,$ce,$20+$20
	dc.b	$28+$38,$00,$01,$cf,$00+$20

	dc.b	$10,$0e,$00,$4f,$08
	dc.b	$10,$0e,$00,$5b,$28
	dc.b	$18,$01,$00,$67,$48
	dc.b	$28,$02,$00,$69,$00
	dc.b	$28,$0f,$00,$6c,$08
	dc.b	$28,$0f,$00,$7c,$28
	dc.b	$30,$02,$00,$8c,$48
	dc.b	$48,$0e,$00,$8f,$10
	dc.b	$48,$09,$00,$9b,$30
	dc.b	$58,$04,$00,$a1,$30

sonicsp2	equ	$
; S06              Ｈサイズ 040 Ｖサイズ 032
	dc.b	$02+$0a+$05

	dc.b	$10+$28,$0e,$01,$bd,$00+$28
	dc.b	$00+$28,$05,$01,$c9,$18+$28
	dc.b	$08+$28,$00,$01,$cd,$10+$28
	dc.b	$10+$28,$00,$01,$ce,$20+$28
	dc.b	$28+$28,$00,$01,$cf,$00+$28

	dc.b	$00+$20,$0f,$01,$a9,$00+8
	dc.b	$00+$20,$03,$01,$b9,$20+8

; S02              Ｈサイズ 080 Ｖサイズ 096
*	dc.b	$0a

	dc.b	$10,$0e,$00,$4f,$08
	dc.b	$10,$0e,$00,$5b,$28
	dc.b	$18,$01,$00,$67,$48
	dc.b	$28,$02,$00,$69,$00
	dc.b	$28,$0f,$00,$6c,$08
	dc.b	$28,$0f,$00,$7c,$28
	dc.b	$30,$02,$00,$8c,$48
	dc.b	$48,$0e,$00,$8f,$10
	dc.b	$48,$09,$00,$9b,$30
	dc.b	$58,$04,$00,$a1,$30

sonicsp3	equ	$
; S03              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0d

	dc.b	$10,$0f,$00,$a3,$08
	dc.b	$08,$08,$00,$b3,$28
	dc.b	$10,$0f,$00,$b6,$28
	dc.b	$18,$00,$00,$c6,$48
	dc.b	$20,$06,$00,$c7,$48
	dc.b	$38,$00,$00,$cd,$48
	dc.b	$30,$0d,$00,$ce,$08
	dc.b	$30,$0e,$00,$d6,$28
	dc.b	$40,$0b,$00,$e2,$10
	dc.b	$48,$08,$00,$ee,$28
	dc.b	$50,$01,$00,$f1,$08
	dc.b	$50,$04,$00,$f3,$28
	dc.b	$58,$00,$00,$f5,$28

sonicsp4	equ	$
; S04              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0b

	dc.b	$08,$0f,$00,$f6,$10
	dc.b	$08,$0b,$01,$06,$30
	dc.b	$10,$06,$01,$12,$48
	dc.b	$28,$0e,$01,$18,$18
	dc.b	$28,$0e,$01,$24,$38
	dc.b	$28,$01,$01,$30,$10
	dc.b	$40,$0e,$01,$32,$10
	dc.b	$40,$06,$01,$3e,$30
	dc.b	$40,$04,$01,$44,$40
	dc.b	$48,$00,$01,$46,$40
	dc.b	$58,$08,$01,$47,$18

sonicsp5	equ	$
; S05              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0f+$04

	dc.b	$10+$18,$0e,$01,$e4,$00+$38
	dc.b	$00+$18,$05,$01,$f0,$10+$38
	dc.b	$28+$18,$08,$01,$f4,$00+$38
	dc.b	$30+$18,$04,$01,$f7,$00+$38

	dc.b	$10,$0f,$01,$4a,$10
	dc.b	$08,$04,$01,$5a,$20
	dc.b	$00,$0b,$01,$5c,$30
	dc.b	$08,$00,$01,$68,$48
	dc.b	$18,$00,$01,$69,$48
	dc.b	$18,$05,$01,$6a,$00
	dc.b	$28,$02,$01,$6e,$08
	dc.b	$30,$0f,$01,$71,$10
	dc.b	$20,$0d,$01,$81,$30
	dc.b	$20,$01,$01,$89,$50
	dc.b	$30,$08,$01,$8b,$30
	dc.b	$38,$0e,$01,$8e,$30
	dc.b	$50,$0d,$01,$9a,$08
	dc.b	$50,$0c,$01,$a2,$28
	dc.b	$58,$08,$01,$a6,$28

sonicsp6	equ	$
; S05              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0f+$02+$04

	dc.b	$10+$18,$0e,$01,$e4,$00+$38
	dc.b	$00+$18,$05,$01,$f0,$10+$38
	dc.b	$28+$18,$08,$01,$f4,$00+$38
	dc.b	$30+$18,$04,$01,$f7,$00+$38

	dc.b	$00+$18,$0f,$01,$d0,$00+$08
	dc.b	$00+$18,$03,$01,$e0,$20+$08

	dc.b	$10,$0f,$01,$4a,$10
	dc.b	$08,$04,$01,$5a,$20
	dc.b	$00,$0b,$01,$5c,$30
	dc.b	$08,$00,$01,$68,$48
	dc.b	$18,$00,$01,$69,$48
	dc.b	$18,$05,$01,$6a,$00
	dc.b	$28,$02,$01,$6e,$08
	dc.b	$30,$0f,$01,$71,$10
	dc.b	$20,$0d,$01,$81,$30
	dc.b	$20,$01,$01,$89,$50
	dc.b	$30,$08,$01,$8b,$30
	dc.b	$38,$0e,$01,$8e,$30
	dc.b	$50,$0d,$01,$9a,$08
	dc.b	$50,$0c,$01,$a2,$28
	dc.b	$58,$08,$01,$a6,$28

sonicsp7	equ	$
; S05              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0f+$02+$05

	dc.b	$00+$18,$04,$01,$f9,$08+$30
	dc.b	$08+$18,$00,$01,$fb,$08+$30
	dc.b	$10+$18,$08,$01,$fc,$00+$30
	dc.b	$18+$18,$01,$01,$ff,$00+$30
	dc.b	$18+$18,$0b,$02,$01,$08+$30

	dc.b	$00+$18,$0f,$01,$d0,$00+$08
	dc.b	$00+$18,$03,$01,$e0,$20+$08

	dc.b	$10,$0f,$01,$4a,$10
	dc.b	$08,$04,$01,$5a,$20
	dc.b	$00,$0b,$01,$5c,$30
	dc.b	$08,$00,$01,$68,$48
	dc.b	$18,$00,$01,$69,$48
	dc.b	$18,$05,$01,$6a,$00
	dc.b	$28,$02,$01,$6e,$08
	dc.b	$30,$0f,$01,$71,$10
	dc.b	$20,$0d,$01,$81,$30
	dc.b	$20,$01,$01,$89,$50
	dc.b	$30,$08,$01,$8b,$30
	dc.b	$38,$0e,$01,$8e,$30
	dc.b	$50,$0d,$01,$9a,$08
	dc.b	$50,$0c,$01,$a2,$28
	dc.b	$58,$08,$01,$a6,$28

;------------------------------------------------------------------------------
	end
