;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	staff
	xref	frameout,frameout2,speedset2
	xref	actionsub,soundset,dualmodesub

*	globals	on
;------------------------------------------------------------------------------
staff:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	staff_move_tbl(pc,d0.w),d1
	jmp	staff_move_tbl(pc,d1.w)
staff_move_tbl:
	dc.w	staff_init-staff_move_tbl
	dc.w	staff_move-staff_move_tbl
staff_init:
	addq.b	#word,r_no0(a0)
	move.w	#$0120,hposi(a0)
	move.w	#$00f0,vposi(a0)
	move.l	#staffpat,patbase(a0)
	move.w	#$05a0,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.w	enddemono,d0
	move.b	d0,patno(a0)
	move.b	#af_nomal,actflg(a0)
	move.b	#0,sprpri(a0)
	cmpi.b	#advamd,gmmode
	bne.b	?jump
	move.w	#$0300,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#10,patno(a0)
	tst.b	kakureflag+3
	beq.b	?jump
	cmpi.b	#$72,swdata1
	bne.b	?jump
	move.w	#$eee,colorwk2+$20*2
	move.w	#$880,colorwk2+$21*2
	jmp	frameout
?jump:
staff_move:
	jmp	actionsub

*------------------------------------------------------------------------------
*------------------------------------------------------------------------------
staffpat:
	dc.w	staffsp00-staffpat
	dc.w	staffsp01-staffpat
	dc.w	staffsp02-staffpat
	dc.w	staffsp03-staffpat
	dc.w	staffsp04-staffpat
	dc.w	staffsp05-staffpat
	dc.w	staffsp06-staffpat
	dc.w	staffsp07-staffpat
	dc.w	staffsp08-staffpat
	dc.w	staffsp09-staffpat
	dc.w	staffsp10-staffpat

staffsp00:
; STAFF            Ｈサイズ 240 Ｖサイズ 016
	dc.b	00,$0e

	spno	$f8,$05,$002e,$88
	spno	$f8,$05,$0026,$98
	spno	$f8,$05,$001a,$a8
	spno	$f8,$01,$0046,$b8
	spno	$f8,$05,$001e,$c0
	spno	$f8,$05,$003e,$d8
	spno	$f8,$05,$000e,$e8
	spno	$f8,$05,$0004,$f8
	spno	$f8,$09,$0008,$08
	spno	$f8,$05,$002e,$28
	spno	$f8,$05,$003e,$38
	spno	$f8,$05,$0004,$48
	spno	$f8,$05,$005c,$58
	spno	$f8,$05,$005c,$68

staffsp01:
; GAME             Ｈサイズ 144 Ｖサイズ 016
	dc.b	00,$08+$08

	spno	$d8,$05,$0000,$b8-$38
	spno	$d8,$05,$0004,$c8-$38
	spno	$d8,$09,$0008,$d8-$38
	spno	$d8,$05,$000e,$f0-4-$38
	spno	$d8,$05,$0012,$08-$38+$100
	spno	$d8,$05,$0016,$18-$38+$100
	spno	$d8,$05,$0004,$28-$38+$100
	spno	$d8,$05,$001a,$38-$38
; CAROL            Ｈサイズ 136 Ｖサイズ 016
	spno	$08,$05,$001e,$bc+$0c
	spno	$08,$05,$0004,$cc+$0c
	spno	$08,$05,$0022,$dc+$0c
	spno	$08,$05,$0026,$ec+$0c
	spno	$08,$05,$0016,$fc+$0c-$100
	spno	$08,$05,$002a,$14+$0c
	spno	$08,$05,$0004,$24+$0c
	spno	$08,$05,$002e,$34+4+$0c

staffsp02:
; PROGRAM          Ｈサイズ 120 Ｖサイズ 016
	dc.b	00,$07+$03

	spno	$d8,$05,$0012,$80
	spno	$d8,$05,$0022,$90
	spno	$d8,$05,$0026,$a0
	spno	$d8,$05,$0000,$b0
	spno	$d8,$05,$0022,$c0
	spno	$d8,$05,$0004,$d0
	spno	$d8,$09,$0008,$e0
; YU2              Ｈサイズ 048 Ｖサイズ 016
	spno	$08,$05,$002a,$e8
	spno	$08,$05,$0032,$f8
	spno	$08,$05,$0036,$08

staffsp03:
; CHARA_DE         Ｈサイズ 240 Ｖサイズ 016
	dc.b	00,$0f+$09

	spno	$d8,$05,$001e,$88
	spno	$d8,$05,$003a,$98
	spno	$d8,$05,$0004,$a8
	spno	$d8,$05,$0022,$b8
	spno	$d8,$05,$0004,$c8
	spno	$d8,$05,$001e,$d8
	spno	$d8,$05,$003e,$e8
	spno	$d8,$05,$000e,$f8
	spno	$d8,$05,$0022,$08
	spno	$d8,$05,$0042,$20
	spno	$d8,$05,$000e,$30
	spno	$d8,$05,$002e,$40
	spno	$d8,$01,$0046,$50
	spno	$d8,$05,$0000,$58
	spno	$d8,$05,$001a,$68
; BIG              Ｈサイズ 128 Ｖサイズ 016
	spno	$08,$05,$0048,$c0
	spno	$08,$01,$0046,$d0
	spno	$08,$05,$0000,$d8
	spno	$08,$01,$0046,$e8
	spno	$08,$05,$002e,$f0
	spno	$08,$05,$0016,$00
	spno	$08,$05,$0004,$10
	spno	$08,$05,$001a,$20
	spno	$08,$05,$0042,$30

staffsp04:
; DESIGN           Ｈサイズ 088 Ｖサイズ 016
	dc.b	00,$06+$05+$09

	spno	$d0,$05,$0042,$a0
	spno	$d0,$05,$000e,$b0
	spno	$d0,$05,$002e,$c0
	spno	$d0,$01,$0046,$d0
	spno	$d0,$05,$0000,$d8
	spno	$d0,$05,$001a,$e8
; JINYA            Ｈサイズ 072 Ｖサイズ 016
	spno	$00,$05,$004c,$e8
	spno	$00,$01,$0046,$f8
	spno	$00,$05,$001a,$04
	spno	$00,$05,$002a,$14
	spno	$00,$05,$0004,$24
; RIE              Ｈサイズ 136 Ｖサイズ 016
	spno	$20,$05,$0012,$bc+4+$10
	spno	$20,$05,$003a,$cc+4+$10
	spno	$20,$05,$000e,$dc+4+$10
	spno	$20,$05,$001a,$ec+4+$10-$100
	spno	$20,$01,$0046,$fc+4+$10-$100
	spno	$20,$05,$0050,$04+4+$10
	spno	$20,$05,$0022,$1c+4+$10
	spno	$20,$01,$0046,$2c+4+$10
	spno	$20,$05,$000e,$34+4+$10

staffsp05:
; PRODUCE          Ｈサイズ 208 Ｖサイズ 016
	dc.b	00,$0c+$0e

	spno	$d8,$05,$002e,$98
	spno	$d8,$05,$0026,$a8
	spno	$d8,$05,$0032,$b8
	spno	$d8,$05,$001a,$c8
	spno	$d8,$05,$0054,$d8
	spno	$d8,$05,$0012,$f8
	spno	$d8,$05,$0022,$08
	spno	$d8,$05,$0026,$18
	spno	$d8,$05,$0042,$28
	spno	$d8,$05,$0032,$38
	spno	$d8,$05,$001e,$48
	spno	$d8,$05,$000e,$58
; MASATO           Ｈサイズ 248 Ｖサイズ 016
	spno	$08,$09,$0008,$84+4
	spno	$08,$05,$0004,$9c
	spno	$08,$05,$002e,$ac
	spno	$08,$05,$0004,$bc
	spno	$08,$05,$003e,$cc
	spno	$08,$05,$0026,$dc

	spno	$08,$05,$001a,$f8
	spno	$08,$05,$0004,$08
	spno	$08,$05,$0058,$18
	spno	$08,$05,$0004,$28
	spno	$08,$09,$0008,$38
	spno	$08,$05,$0032,$4c
	spno	$08,$05,$0022,$5c
	spno	$08,$05,$0004,$6c

staffsp06:
; SOUND            Ｈサイズ 216 Ｖサイズ 016
	dc.b	00,$0c+$06+$05

	spno	$d0,$05,$002e,$94+4
	spno	$d0,$05,$0026,$a4+4
	spno	$d0,$05,$0032,$b4+4
	spno	$d0,$05,$001a,$c4+4
	spno	$d0,$05,$0054,$d4+4
	spno	$d0,$05,$0012,$f4+4
	spno	$d0,$05,$0022,$04+4
	spno	$d0,$05,$0026,$14+4
	spno	$d0,$05,$0000,$24+4
	spno	$d0,$05,$0022,$34+4
	spno	$d0,$05,$0004,$44+4
	spno	$d0,$09,$0008,$54+4
; JIMITA           Ｈサイズ 088 Ｖサイズ 016
	spno	$00,$05,$004c,$d0
	spno	$00,$01,$0046,$e0
	spno	$00,$09,$0008,$e8
	spno	$00,$01,$0046,$fc
	spno	$00,$05,$003e,$04
	spno	$00,$05,$0004,$14
; MACKY            Ｈサイズ 088 Ｖサイズ 016
	spno	$20,$09,$0008,$d0
	spno	$20,$05,$0004,$e8-4
	spno	$20,$05,$001e,$f8-4
	spno	$20,$05,$0058,$08-4
	spno	$20,$05,$002a,$18-4

staffsp07:
; THANKS           Ｈサイズ 216 Ｖサイズ 016
	dc.b	00,$0d+$0e+$04

	spno	$d8,$05,$002e,$94-$14
	spno	$d8,$05,$0012,$a4-$14
	spno	$d8,$05,$000e,$b4-$14
	spno	$d8,$05,$001e,$c4-$14
	spno	$d8,$01,$0046,$d4-$14
	spno	$d8,$05,$0004,$dc-$14
	spno	$d8,$05,$0016,$ec-$14
	spno	$d8,$05,$003e,$0c-$14+$100
	spno	$d8,$05,$003a,$1c-$14
	spno	$d8,$05,$0004,$2c-$14
	spno	$d8,$05,$001a,$3c-$14
	spno	$d8,$05,$0058,$4c-$14
	spno	$d8,$05,$002e,$5c-$14
; FUJIO            Ｈサイズ 208 Ｖサイズ 016
	spno	$00,$05,$005c,$98+$20-$08
	spno	$00,$05,$0032,$a8+$20-$08
	spno	$00,$05,$004c,$b8+$20-$08
	spno	$00,$01,$0046,$c8+$20-$08
	spno	$00,$05,$0026,$d0+$20-$08

	spno	$00,$09,$0008,$e8+$20-$100-$08
	spno	$00,$01,$0046,$00+$20-4-$08
	spno	$00,$05,$001a,$08+$20-4-$08
	spno	$00,$05,$000e,$18+$20-4-$08
	spno	$00,$05,$0000,$28+$20-4-$08
	spno	$00,$01,$0046,$38+$20-4-$08
	spno	$00,$05,$002e,$40+$20-4-$08
	spno	$00,$05,$003a,$50+$20-4-$08
	spno	$00,$01,$0046,$60+$20-4-$08
; PAPA             Ｈサイズ 064 Ｖサイズ 016
	spno	$20,$05,$0012,$e0+$18
	spno	$20,$05,$0004,$f0+$18-$100
	spno	$20,$05,$0012,$00+$18
	spno	$20,$05,$0004,$10+$18

staffsp08:
; SEGA             Ｈサイズ 256 Ｖサイズ 016
	dc.b	00,$0f

	spno	$f8,$05,$0012,$80
	spno	$f8,$05,$0022,$90
	spno	$f8,$05,$000e,$a0
	spno	$f8,$05,$002e,$b0
	spno	$f8,$05,$000e,$c0
	spno	$f8,$05,$001a,$d0
	spno	$f8,$05,$003e,$e0
	spno	$f8,$05,$000e,$f0
	spno	$f8,$05,$0042,$00
	spno	$f8,$05,$0048,$18
	spno	$f8,$05,$002a,$28
	spno	$f8,$05,$002e,$40
	spno	$f8,$05,$000e,$50
	spno	$f8,$05,$0000,$60
	spno	$f8,$05,$0004,$70

staffsp09:
; TRY AGAIN        Ｈサイズ 152 Ｖサイズ 016
	dc.b	00,$08

	spno	$30,$05,$003e,$c0
	spno	$30,$05,$0022,$d0
	spno	$30,$05,$002a,$e0

	spno	$30,$05,$0004,$f8
	spno	$30,$05,$0000,$08
	spno	$30,$05,$0004,$18
	spno	$30,$01,$0046,$28
	spno	$30,$05,$001a,$30

staffsp10:
; TEAM             Ｈサイズ 152 Ｖサイズ 016
	dc.b	00,$09+$08

	spno	$e8,$05,$002e,$b4
	spno	$e8,$05,$0026,$c4
	spno	$e8,$05,$001a,$d4
	spno	$e8,$01,$0046,$e4
	spno	$e8,$05,$001e,$ec
	spno	$e8,$05,$003e,$04
	spno	$e8,$05,$000e,$14
	spno	$e8,$05,$0004,$24
	spno	$e8,$09,$0008,$34
; PRESENTS         Ｈサイズ 128 Ｖサイズ 016
	spno	$00,$05,$0012,$c0
	spno	$00,$05,$0022,$d0
	spno	$00,$05,$000e,$e0
	spno	$00,$05,$002e,$f0
	spno	$00,$05,$000e,$00
	spno	$00,$05,$001a,$10
	spno	$00,$05,$003e,$20
	spno	$00,$05,$002e,$30

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
