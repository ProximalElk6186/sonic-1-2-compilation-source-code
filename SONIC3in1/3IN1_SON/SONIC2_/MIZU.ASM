;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	mizu,mizupat
	xref	frameoutchk,patchg,speedset2
	xref	actionsub,soundset,sinset,dualmodesub

*	globals	on
;------------------------------------------------------------------------------
mizu:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	mizu_move_tbl(pc,d0.w),d1
	jmp	mizu_move_tbl(pc,d1.w)
mizu_move_tbl:
	dc.w	mizuinit-mizu_move_tbl
	dc.w	mizumove-mizu_move_tbl
	dc.w	mizumove2-mizu_move_tbl
	dc.w	mizumove3-mizu_move_tbl
	dc.w	mizumove4-mizu_move_tbl
mizuinit:
	addq.b	#word*2,r_no0(a0)
	move.l	#mizupat,patbase(a0)
	move.w	#$4259,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	userflag(a0),d0
	bpl.s	.jump
	bset.b	#7,sproffset(a0)
.jump:
	andi.b	#$0f,d0
	move.b	d0,patno(a0)
	cmpi.b	#09,d0
	bne.s	mizumove2
	clr.b	sprpri(a0)
	subq.b	#word,r_no0(a0)
	btst.b	#6,userflag(a0)
	beq.s	.jump2
	move.b	#word*3,r_no0(a0)
.jump2:
	btst.b	#5,userflag(a0)
	beq.s	.jump3
	move.b	#word*4,r_no0(a0)
.jump3:
mizumove:
	lea	mizuchg,a1
	jsr	patchg
mizumove2:
	bra.w	frameoutchk
mizumove3:
	move.w	waterposi,d0
	subi.w	#$10,d0
	move.w	d0,yposi(a0)
	bra.s	mizumove
mizumove4:
	bclr.b	#7,sproffset(a0)
	cmpi.b	#$07,mapwka+02*256+06
	bne.s	.jump
	bset.b	#7,sproffset(a0)
.jump:
	bra.s	mizumove

;------------------------------------------------------------------------------
mizuchg:
	dc.w	mizuchg0-mizuchg
mizuchg0:
	dc.b	06-1	;timer
	dc.b	09,10,11,-1
	even
;------------------------------------------------------------------------------
mizupat:
	dc.w	mizusp0-mizupat
	dc.w	mizusp1-mizupat
	dc.w	mizusp2-mizupat
	dc.w	mizusp3-mizupat
	dc.w	mizusp4-mizupat
	dc.w	mizusp5-mizupat
	dc.w	mizusp6-mizupat
	dc.w	mizusp7-mizupat
	dc.w	mizusp8-mizupat
	dc.w	mizusp9-mizupat
	dc.w	mizusp10-mizupat
	dc.w	mizusp11-mizupat

mizusp0:
; TATE             Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$01

	spno	$f0,$07,$0000,$f8

mizusp1:
; YOKO             Ｈサイズ 024 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$04,$0008,$fc
	spno	$00,$08,$000a,$f4

mizusp2:
; K_1              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$00,$0008,$00
	spno	$00,$04,$000d,$f8

mizusp3:
; K_2              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$01,$000f,$00

mizusp4:
; K_3              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$00,$0008,$00
	spno	$00,$04,$000d,$f8

mizusp5:
; K_4              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$01,$0011,$00

mizusp6:
; K_5              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$01,$0013,$00

mizusp7:
; TATE2            Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$01

	spno	$f0,$07,$0015,$f8

mizusp8:
; 2_MIZU           Ｈサイズ 048 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0c,$001d,$f8-2
	spno	$00,$0c,$0021,$e8

mizusp9:
; SHIBUKI1         Ｈサイズ 048 Ｖサイズ 032
	dc.b	00,$02

	spno	$f0,$0b,$0025,$e8
	spno	$f0,$0b,$0031,$00

mizusp10:
; SHIBUKI2         Ｈサイズ 048 Ｖサイズ 032
	dc.b	00,$02

	spno	$f0,$0b,$003d,$e8
	spno	$f0,$0b,$0049,$00

mizusp11:
; SHIBUKI3         Ｈサイズ 048 Ｖサイズ 032
	dc.b	00,$02

	spno	$f0,$0b,$0055,$e8
	spno	$f0,$0b,$0061,$00

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end

