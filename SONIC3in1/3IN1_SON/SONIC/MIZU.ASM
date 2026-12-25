	list off
	include	equ.lib
	include macro.lib
	list on

	.public	mizu,mizupat
	.extern	frameoutchk,patchg,speedset2
	.extern	actionsub,soundset,sinset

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
	ori.b	#af_scra,actflg(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	userflag(a0),d0
	bpl.b	?jump
	bset.b	#7,sproffset(a0)
?jump:
	andi.b	#$0f,d0
	move.b	d0,patno(a0)
	cmpi.b	#09,d0
	bne.b	mizumove2
	clr.b	sprpri(a0)
	subq.b	#word,r_no0(a0)
	btst.b	#6,userflag(a0)
	beq.b	?jump2
	move.b	#word*3,r_no0(a0)
?jump2:
	btst.b	#5,userflag(a0)
	beq.b	?jump3
	move.b	#word*4,r_no0(a0)
?jump3:
mizumove:
	lea	mizuchg,a1
	jsr	patchg
mizumove2:
	bra.w	frameoutchk
mizumove3:
	move.w	waterposi,d0
	subi.w	#$10,d0
	move.w	d0,yposi(a0)
	bra.b	mizumove
mizumove4:
	bclr.b	#7,sproffset(a0)
	cmpi.b	#$07,mapwka+02*128+06
	bne.b	?jump
	bset.b	#7,sproffset(a0)
?jump:
	bra.b	mizumove

;------------------------------------------------------------------------------
mizuchg:
	dc.w	mizuchg0-mizuchg
mizuchg0:
	dc.b	06-1	;timer
	dc.b	09,10,11,-1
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

mizusp0	equ	$
; TATE             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$00,$00,$f8

mizusp1	equ	$
; YOKO             Ｈサイズ 024 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$04,$00,$08,$fc
	dc.b	$00,$08,$00,$0a,$f4

mizusp2	equ	$
; K_1              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$00,$00,$08,$00
	dc.b	$00,$04,$00,$0d,$f8

mizusp3	equ	$
; K_2              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$01,$00,$0f,$00

mizusp4	equ	$
; K_3              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$00,$00,$08,$00
	dc.b	$00,$04,$00,$0d,$f8

mizusp5	equ	$
; K_4              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$01,$00,$11,$00

mizusp6	equ	$
; K_5              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$01,$00,$13,$00

mizusp7	equ	$
; TATE2            Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$00,$15,$f8

mizusp8	equ	$
; 2_MIZU           Ｈサイズ 048 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0c,$00,$1d,$f8-2
	dc.b	$00,$0c,$00,$21,$e8

mizusp9	equ	$
; SHIBUKI1         Ｈサイズ 048 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0b,$00,$25,$e8
	dc.b	$f0,$0b,$00,$31,$00

mizusp10	equ	$
; SHIBUKI2         Ｈサイズ 048 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0b,$00,$3d,$e8
	dc.b	$f0,$0b,$00,$49,$00

mizusp11	equ	$
; SHIBUKI3         Ｈサイズ 048 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0b,$00,$55,$e8
	dc.b	$f0,$0b,$00,$61,$00

;------------------------------------------------------------------------------
	end

