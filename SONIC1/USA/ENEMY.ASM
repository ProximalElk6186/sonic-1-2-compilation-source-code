	list off
	include	equ.lib
	include macro.lib
	list on

	.public	enemy00,enemy01	*,advasp0,patchg
	.extern	actionsub,frameout,speedset,speedset2,fcol
	.extern	sinset

emymaxspd	equ	$0400

;------------------------------------------------------------------------------
enemy00:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	enemy00_move_tbl(pc,d0.w),d1
	jmp	enemy00_move_tbl(pc,d1.w)
enemy00_move_tbl:
	dc.w	enemy00init-enemy00_move_tbl
	dc.w	enemy00move-enemy00_move_tbl
	dc.w	enemy00die-enemy00_move_tbl
	dc.w	enemy00erase-enemy00_move_tbl
enemy00init:
	addq.b	#word,r_no0(a0)
*	move.b	#00,sprvo(a0)
*	move.b	#00,sprho(a0)
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)
	move.l	#enemypat,patbase(a0)
	move.w	#$03d0,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#2,sprpri(a0)
	move.b	#1,colicnt(a0)
	move.b	#0,mstno(a0)
	move.b	#48*2-1,pattimm(a0)
	move.b	#word*2,r_no1(a0)
enemy00move:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	emy00move_tbl(pc,d0.w),d1
	jsr	emy00move_tbl(pc,d1.w)
	lea	enemychg,a1
	bsr.w	patchg
	bra.w	actionsub
emy00move_tbl:
	dc.w	emy00_0-emy00move_tbl
	dc.w	emy00_1-emy00move_tbl
	dc.w	emy00_2-emy00move_tbl
	dc.w	emy00_3-emy00move_tbl
emy00_0:
	moveq	#0,d0
	move.w	d0,xspeed(a0)
	move.w	d0,yspeed(a0)
	bsr.w	speedset2
	bsr.w	fcol
	bclr.b	#cd_jump,cddat(a0)
	bne.b	?jump
	bsr.w	dirchk
	;
	subq.b	#1,pattimm(a0)
	bpl.b	?end
	move.b	#48*2-1,pattimm(a0)
	;
	addq.b	#word,r_no1(a0)
	move.w	#-$200,xspeed(a0)
?jump:
	move.b	#1,mstno(a0)		;jump pattern set
	move.w	#-$600,yspeed(a0)
	btst.b	#af_lrrev,actflg(a0)
	beq.b	?end
	neg.w	xspeed(a0)
?end:
	rts
emy00_1:	;jump up
	bsr.w	speedset
*	bsr.w	fcol
	;
	tst.w	yspeed(a0)
	bmi.b	?jump
	addq.b	#word,r_no1(a0)
	move.b	#2,mstno(a0)		;jump pattern set
?jump:
	rts

emy00_2:	;jump down
	bsr.w	speedset
	bsr.w	fcol
	bclr.b	#cd_jump,cddat(a0)
	bne.b	?jump
	subq.b	#word*2,r_no1(a0)
	move.b	#0,mstno(a0)		;jump pattern set
?jump:
	rts

emy00_3:
	subq.b	#1,pattimm(a0)
	bpl.b	?end
	move.b	#16,pattimm(a0)
	;
?end:
	rts
enemy00die:
enemy00erase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
enemy01:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	enemy01_move_tbl(pc,d0.w),d1
	jmp	enemy01_move_tbl(pc,d1.w)
enemy01_move_tbl:
	dc.w	enemy01init-enemy01_move_tbl
	dc.w	enemy01move-enemy01_move_tbl
	dc.w	enemy01die-enemy01_move_tbl
	dc.w	enemy01erase-enemy01_move_tbl
enemy01init:
	addq.b	#word,r_no0(a0)
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)
	move.l	#enemypat2,patbase(a0)
	move.w	#$2580,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#2,sprpri(a0)
enemy01move:
*	lea	enemychg,a1
*	bsr.w	patchg
	bra.w	actionsub
enemy01die:
enemy01erase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
advasp0:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	advasp00_move_tbl(pc,d0.w),d1
	jsr	advasp00_move_tbl(pc,d1.w)
	bra.w	actionsub
advasp00_move_tbl:
	dc.w	advasp00init-advasp00_move_tbl
	dc.w	advasp00move-advasp00_move_tbl
	dc.w	advasp00die-advasp00_move_tbl
	dc.w	advasp00erase-advasp00_move_tbl
advasp00init:
	addq.b	#word,r_no0(a0)
	move.w	#$0f8,hposi(a0)
	move.w	#$0a0+12*8,vposi(a0)
	move.l	#advasppat,patbase(a0)
	move.w	#$2100,sproffset(a0)
	move.b	#0,sprpri(a0)
	move.b	#0,mstno(a0)
	move.b	#30-1,pattimm(a0)
	move.b	#00,pattim(a0)
	lea	advaspchg,a1
	bsr.w	patchg
advasp00move:
	subq.b	#1,pattimm(a0)
	bpl.b	?end
	addq.b	#word,r_no0(a0)
?end:
	rts
advasp00die:
	subi.w	#$8,vposi(a0)
	cmp.w	#$0a0,vposi(a0)
	bne.b	?end
*	move.b	#00,pattim(a0)
	addq.b	#word,r_no0(a0)
?end:
	rts
advasp00erase:
	lea	advaspchg,a1
	bsr.w	patchg
	rts
;------------------------------------------------------------------------------
advaspchg:
	dc.w	advchg00-advaspchg
advchg00:
	dc.b	07	;timer
	dc.b	00,01,02,03,04,05,06,07,-2,2

;------------------------------------------------------------------------------
dirchk:
	andi.b	#$fc,actflg(a0)
	move.w	playerwk+xposi,d0
	cmp.w	xposi(a0),d0
	bcs.b	?jump
	or.b	#1,actflg(a0)
?jump:
	rts
;------------------------------------------------------------------------------
levermove:
	move.w	#emymaxspd,mspeed(a0)

	move.b	direc(a0),d0
	bsr.w	sinset
	muls	mspeed(a0),d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	mspeed(a0),d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	rts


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
	add.w	d0,d0
	adda.w	(a1,d0.w),a1
	;
	subq.b	#1,pattim(a0)
	bpl.b	?end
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
	andi.b	#1,d0
	andi.b	#$fc,actflg(a0)
	lsr.b	#5,d1
	eor.b	d0,d1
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
	rts
;------------------------------------------------------------------------------

;------------------------------------------------------------------------------
enemychg:
	dc.w	emychg00-enemychg,emychg01-enemychg
	dc.w	emychg02-enemychg
emychg00:
	dc.b	07	;timer
	dc.b	00,01,01,00,02,02,-1
emychg01:
	dc.b	15	;timer
	dc.b	03,-1
emychg02:
	dc.b	15	;timer
	dc.b	04,-1

;------------------------------------------------------------------------------
enemypat:
	dc.w	ewalk00-enemypat
	dc.w	ewalk01-enemypat
	dc.w	ewalk02-enemypat
	dc.w	ewalk03-enemypat
	dc.w	ewalk04-enemypat

ewalk00	equ	$
; E01              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$03

	dc.b	$ec,$08,$00,$00,$f4
	dc.b	$f4,$0d,$00,$03,$ec
	dc.b	$04,$09,$00,$0b,$f4

ewalk01	equ	$
; E02              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$03

	dc.b	$ec,$09,$00,$11,$f4
	dc.b	$fc,$0c,$00,$17,$ec
	dc.b	$04,$09,$00,$1b,$f4

ewalk02	equ	$
; E03              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$03

	dc.b	$ec,$0e,$00,$21,$f4
	dc.b	$04,$08,$00,$2d,$f4
	dc.b	$0c,$04,$00,$30,$f4

ewalk03	equ	$
; E04              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04

	dc.b	$ec,$08,$00,$32,$f4
	dc.b	$f4,$0c,$00,$35,$ec
	dc.b	$fc,$09,$00,$39,$f4
	dc.b	$0c,$04,$00,$3f,$fc

ewalk04	equ	$
; E05              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$03

	dc.b	$ec,$0e,$00,$41,$ec
	dc.b	$ec,$01,$00,$4d,$0c
	dc.b	$04,$08,$00,$4f,$ec

;------------------------------------------------------------------------------
advasppat:
	dc.w	tit00-advasppat
	dc.w	tit01-advasppat
	dc.w	tit02-advasppat
	dc.w	tit03-advasppat
	dc.w	tit04-advasppat
	dc.w	tit05-advasppat
	dc.w	tit06-advasppat
	dc.w	tit07-advasppat

;
;	マップ　テーブル
;
tit00	equ	$
; S01              Ｈサイズ 072 Ｖサイズ 096
	dc.b	$0a

	dc.b	$08,$08,$00,$00,$08
	dc.b	$10,$0f,$00,$03,$08
	dc.b	$10,$0f,$00,$13,$28
	dc.b	$30,$0f,$00,$23,$08
	dc.b	$30,$0e,$00,$33,$28
	dc.b	$48,$01,$00,$3f,$00
	dc.b	$48,$08,$00,$41,$28
	dc.b	$50,$0d,$00,$44,$08
	dc.b	$50,$04,$00,$4c,$28
	dc.b	$58,$00,$00,$4e,$28

tit01	equ	$
; S02              Ｈサイズ 080 Ｖサイズ 096
	dc.b	$0a+$05

	dc.b	$00+$38,$05,$01,$be,$18+$20
	dc.b	$08+$38,$00,$01,$c2,$10+$20
	dc.b	$10+$38,$0e,$01,$c3,$00+$20
	dc.b	$10+$38,$00,$01,$cf,$20+$20
	dc.b	$28+$38,$00,$01,$d0,$00+$20

	dc.b	$10,$0f,$00,$4f,$08
	dc.b	$10,$0f,$00,$5f,$28
	dc.b	$18,$01,$00,$6f,$48
	dc.b	$28,$02,$00,$71,$00
	dc.b	$30,$0e,$00,$74,$08
	dc.b	$30,$0e,$00,$80,$28
	dc.b	$30,$02,$00,$8c,$48
	dc.b	$48,$0e,$00,$8f,$10
	dc.b	$48,$09,$00,$9b,$30
	dc.b	$58,$04,$00,$a1,$30

tit02	equ	$
; S06              Ｈサイズ 040 Ｖサイズ 032
	dc.b	$02+$0a+$05

	dc.b	$00+$28,$05,$01,$be,$18+$28
	dc.b	$08+$28,$00,$01,$c2,$10+$28
	dc.b	$10+$28,$0e,$01,$c3,$00+$28
	dc.b	$10+$28,$00,$01,$cf,$20+$28
	dc.b	$28+$28,$00,$01,$d0,$00+$28

	dc.b	$00+$20,$0f,$01,$aa,$00+8
	dc.b	$00+$20,$03,$01,$ba,$20+8

; S02              Ｈサイズ 080 Ｖサイズ 096
*	dc.b	$0a

	dc.b	$10,$0f,$00,$4f,$08
	dc.b	$10,$0f,$00,$5f,$28
	dc.b	$18,$01,$00,$6f,$48
	dc.b	$28,$02,$00,$71,$00
	dc.b	$30,$0e,$00,$74,$08
	dc.b	$30,$0e,$00,$80,$28
	dc.b	$30,$02,$00,$8c,$48
	dc.b	$48,$0e,$00,$8f,$10
	dc.b	$48,$09,$00,$9b,$30
	dc.b	$58,$04,$00,$a1,$30

tit03	equ	$
; S03              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0e

	dc.b	$10,$0f,$00,$a3,$08
	dc.b	$08,$0b,$00,$b3,$28
	dc.b	$10,$00,$00,$bf,$40
	dc.b	$18,$04,$00,$c0,$40
	dc.b	$20,$08,$00,$c2,$40
	dc.b	$28,$0f,$00,$c5,$28
	dc.b	$28,$05,$00,$d5,$48
	dc.b	$38,$00,$00,$d9,$48
	dc.b	$30,$0d,$00,$da,$08
	dc.b	$40,$08,$00,$e2,$10
	dc.b	$48,$0e,$00,$e5,$10
	dc.b	$48,$04,$00,$f1,$30
	dc.b	$50,$00,$00,$f3,$30
	dc.b	$50,$01,$00,$f4,$08

tit04	equ	$
; S04              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0b

	dc.b	$08,$0f,$00,$f6,$10
	dc.b	$08,$0b,$01,$06,$30
	dc.b	$10,$07,$01,$12,$48
	dc.b	$28,$0f,$01,$1a,$10
	dc.b	$28,$0b,$01,$2a,$30
	dc.b	$30,$05,$01,$36,$48
	dc.b	$40,$00,$01,$3a,$48
	dc.b	$48,$0d,$01,$3b,$10
	dc.b	$48,$08,$01,$43,$30
	dc.b	$50,$04,$01,$46,$30
	dc.b	$58,$08,$01,$48,$18

tit05	equ	$
; S05              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0f+$04

	dc.b	$00+$18,$05,$01,$e5,$18+$30
	dc.b	$10+$18,$0e,$01,$e9,$08+$30
	dc.b	$28+$18,$05,$01,$f5,$08+$30
	dc.b	$28+$18,$00,$01,$f9,$18+$30

	dc.b	$10,$0f,$01,$4b,$10
	dc.b	$08,$0c,$01,$5b,$20
	dc.b	$08,$04,$01,$5f,$40
	dc.b	$00,$08,$01,$61,$30
	dc.b	$10,$0b,$01,$64,$30
	dc.b	$18,$00,$01,$70,$48
	dc.b	$20,$05,$01,$71,$48
	dc.b	$18,$05,$01,$75,$00
	dc.b	$28,$02,$01,$79,$08
	dc.b	$30,$0f,$01,$7c,$10
	dc.b	$30,$0b,$01,$8c,$30
	dc.b	$38,$02,$01,$98,$48
	dc.b	$50,$0d,$01,$9b,$08
	dc.b	$50,$09,$01,$a3,$28
	dc.b	$50,$00,$01,$a9,$40

tit06	equ	$
; S05              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0f+$02+$04

	dc.b	$00+$18,$05,$01,$e5,$18+$30
	dc.b	$10+$18,$0e,$01,$e9,$08+$30
	dc.b	$28+$18,$05,$01,$f5,$08+$30
	dc.b	$28+$18,$00,$01,$f9,$18+$30

	dc.b	$00+$18,$0f,$01,$d1,$00+$08
	dc.b	$00+$18,$03,$01,$e1,$20+$08

	dc.b	$10,$0f,$01,$4b,$10
	dc.b	$08,$0c,$01,$5b,$20
	dc.b	$08,$04,$01,$5f,$40
	dc.b	$00,$08,$01,$61,$30
	dc.b	$10,$0b,$01,$64,$30
	dc.b	$18,$00,$01,$70,$48
	dc.b	$20,$05,$01,$71,$48
	dc.b	$18,$05,$01,$75,$00
	dc.b	$28,$02,$01,$79,$08
	dc.b	$30,$0f,$01,$7c,$10
	dc.b	$30,$0b,$01,$8c,$30
	dc.b	$38,$02,$01,$98,$48
	dc.b	$50,$0d,$01,$9b,$08
	dc.b	$50,$09,$01,$a3,$28
	dc.b	$50,$00,$01,$a9,$40

tit07	equ	$
; S05              Ｈサイズ 088 Ｖサイズ 096
	dc.b	$0f+$02+$05

	dc.b	$00+$18,$04,$01,$fa,$08+$30
	dc.b	$08+$18,$00,$01,$fc,$08+$30
	dc.b	$10+$18,$08,$01,$fd,$00+$30
	dc.b	$18+$18,$01,$02,$00,$00+$30
	dc.b	$18+$18,$0b,$02,$02,$08+$30

	dc.b	$00+$18,$0f,$01,$d1,$00+$08
	dc.b	$00+$18,$03,$01,$e1,$20+$08

	dc.b	$10,$0f,$01,$4b,$10
	dc.b	$08,$0c,$01,$5b,$20
	dc.b	$08,$04,$01,$5f,$40
	dc.b	$00,$08,$01,$61,$30
	dc.b	$10,$0b,$01,$64,$30
	dc.b	$18,$00,$01,$70,$48
	dc.b	$20,$05,$01,$71,$48
	dc.b	$18,$05,$01,$75,$00
	dc.b	$28,$02,$01,$79,$08
	dc.b	$30,$0f,$01,$7c,$10
	dc.b	$30,$0b,$01,$8c,$30
	dc.b	$38,$02,$01,$98,$48
	dc.b	$50,$0d,$01,$9b,$08
	dc.b	$50,$09,$01,$a3,$28
	dc.b	$50,$00,$01,$a9,$40




*------------------------------------------------------
*tit06	equ	$
; S07              Ｈサイズ 040 Ｖサイズ 048
	dc.b	$05

	dc.b	$00+$28,$05,$01,$be,$18+$28
	dc.b	$08+$28,$00,$01,$c2,$10+$28
	dc.b	$10+$28,$0e,$01,$c3,$00+$28
	dc.b	$10+$28,$00,$01,$cf,$20+$28
	dc.b	$28+$28,$00,$01,$d0,$00+$28

*tit07	equ	$
; S08              Ｈサイズ 040 Ｖサイズ 032
	dc.b	$02

	dc.b	$00,$0f,$01,$d1,$00
	dc.b	$00,$03,$01,$e1,$20

*tit08	equ	$
; S09              Ｈサイズ 032 Ｖサイズ 056
	dc.b	$04

	dc.b	$00,$05,$01,$e5,$18
	dc.b	$10,$0e,$01,$e9,$08
	dc.b	$28,$05,$01,$f5,$08
	dc.b	$28,$00,$01,$f9,$18

*tit09	equ	$
; S10              Ｈサイズ 032 Ｖサイズ 056
	dc.b	$05

	dc.b	$00,$04,$01,$fa,$08
	dc.b	$08,$00,$01,$fc,$08
	dc.b	$10,$08,$01,$fd,$00
	dc.b	$18,$01,$02,$00,$00
	dc.b	$18,$0b,$02,$02,$08

;------------------------------------------------------------------------------
enemypat2:
	dc.w	emyp00-enemypat2
	dc.w	emyp01-enemypat2
	dc.w	emyp02-enemypat2
;
;	マップ　テーブル
;
emyp00	equ	$
; E1               Ｈサイズ 048 Ｖサイズ 048
	dc.b	$03

	dc.b	$e8,$0f,$00,$00,$e8
	dc.b	$e8,$07,$00,$10,$08
	dc.b	$08,$09,$00,$18,$e8

emyp01	equ	$
; E2               Ｈサイズ 048 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0f,$00,$1e,$e8
	dc.b	$f0,$07,$00,$2e,$08

emyp02	equ	$
; E3               Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$00,$00,$36,$fc


;------------------------------------------------------------------------------
	end
