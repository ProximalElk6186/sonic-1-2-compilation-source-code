	list off
	include	equ.lib
	include macro.lib
	list on

	.public	thashi
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk,rideonchk2,ridechk2	*,hashirideplayset

patno_m		equ	$3e
rideon_no	equ	$3f
thashisuu	equ	userflag

*	globals	on

;------------------------------------------------------------------------------
thashi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	thashi_move_tbl(pc,d0.w),d1
	jmp	thashi_move_tbl(pc,d1.w)
thashi_move_tbl:
	dc.w	thashiinit-thashi_move_tbl
	dc.w	thashimove-thashi_move_tbl
	dc.w	thashiride-thashi_move_tbl
	dc.w	thashidie-thashi_move_tbl
	dc.w	thashimove2-thashi_move_tbl
thashiinit:
	addq.b	#word,r_no0(a0)
*	move.l	#thashipat,patbase(a0)
*	tst.b	stageno
*	beq.b	?jump0
	move.l	#thashipat2,patbase(a0)
*?jump0:
	move.w	#$4398,sproffset(a0)
	move.b	#cd_die,cddat(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	move.b	actno(a0),d4
	lea	thashisuu(a0),a2
	moveq	#0,d1
	move.b	(a2),d1
	move.b	#0,(a2)+
	move.w	d1,d0
	lsr.w	#1,d0
	lsl.w	#4,d0
	sub.w	d0,d3
	subq.b	#2,d1
	bcs.b	?end
	moveq	#0,d6
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.b	#1,thashisuu(a0)
	move.w	a1,d5
	subi.w	#actwk.and.$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
	move.b	#word*4,r_no0(a1)
	move.b	d4,actno(a1)
	move.w	d2,yposi(a1)
	move.w	d3,xposi(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	#$4398,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	d6,patno_m(a1)
	addq.b	#1,d6
	andi.b	#7,d6
	addi.w	#$10,d3
	cmp.w	xposi(a0),d3
	bne.b	?jump
	move.b	d6,patno_m(a0)
	addq.b	#1,d6
	andi.b	#7,d6
	addi.w	#$10,d3
	addq.b	#1,thashisuu(a0)
?jump:
	dbra	d1,?loop
?end:
?worknai:
thashimove:
thashiride:
*	tst.b	stageno
*	bne.b	?jump
*	moveq	#0,d1
*	move.b	thashisuu(a0),d1
*	lsl.w	#3,d1
*	move.w	d1,d2
*	addq.w	#8,d1
*	add.w	d2,d2
*	bsr.w	rideonchk2
*?jump:
	bsr.w	thashipatchg
	bsr.w	actionsub
	bra.w	thashifoutchk

	comment				@
thashiride:
	moveq	#0,d1
	move.b	thashisuu(a0),d1
	lsl.w	#3,d1
	move.w	d1,d2
	addq.w	#8,d1
	bsr.w	ridechk2
*	cmpi.b	#word*2,r_no0(a1)
*	bne.b	?jump
*	move.b	#word*1,r_no0(a0)
*?jump:
	bsr.w	thashipatchg
	bsr.w	actionsub
	bra.w	thashifoutchk
					@
thashipatchg:
	move.b	sys_patno,d0
	move.b	#0,colino(a0)
	add.b	patno_m(a0),d0
	andi.b	#7,d0
	move.b	d0,patno(a0)
	bne.b	?end
	move.b	#$84,colino(a0)
?end:
	rts

	comment				@
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#12-1,pattim(a0)
	move.b	#0,colino(a0)
	subq.b	#1,patno(a0)
	andi.b	#7,patno(a0)
	bne.b	?end
	move.b	#$84,colino(a0)
	move.b	#0,colino(a0)
?end:
	rts
					@
thashifoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	rts
?frameout:
	moveq	#0,d2
	lea	thashisuu(a0),a2
	move.b	(a2)+,d2
	subq.b	#2,d2
	bcs.b	?end
?loop:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a1
	bsr.w	frameout2
	dbra	d2,?loop
?end:
thashidie:
	bsr.w	frameout
	rts

thashimove2:
	bsr.w	thashipatchg
	bra.w	actionsub
;------------------------------------------------------------------------------
	comment				@
thashipat:
	dc.w	thashisp00-thashipat
	dc.w	thashisp01-thashipat
	dc.w	thashisp02-thashipat
	dc.w	thashisp03-thashipat
	dc.w	thashisp04-thashipat
	dc.w	thashisp05-thashipat
	dc.w	thashisp06-thashipat
	dc.w	thashisp07-thashipat

thashisp00	equ	$
; TOGE_H1          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0-2,$06,$00,$00,$f8

thashisp01	equ	$
; TOGE_H2          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0-2,$06,$00,$06,$f8

thashisp02	equ	$
; TOGE_H3          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8-2,$05,$00,$0c,$f8

thashisp03	equ	$
; TOGE_H4          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8-2,$06,$00,$10,$f8

thashisp04	equ	$
; TOGE_H5          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8-2,$06,$00,$16,$f8

thashisp05	equ	$
; TOGE_H6          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8-2,$06,$00,$1c,$f8

thashisp06	equ	$
; TOGE_H7          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8-2,$05,$00,$22,$f8

thashisp07	equ	$
; TOGE_H8          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0-2,$06,$00,$26,$f8
					@
;------------------------------------------------------------------------------
thashipat2:
	dc.w	thashisp0-thashipat2
	dc.w	thashisp1-thashipat2
	dc.w	thashisp2-thashipat2
	dc.w	thashisp3-thashipat2
	dc.w	thashisp4-thashipat2
	dc.w	thashisp5-thashipat2
	dc.w	thashisp6-thashipat2
	dc.w	thashisp7-thashipat2

thashisp0	equ	$
; TOGE_H1          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$01,$00,$00,$f8+4

thashisp1	equ	$
; TOGE_H2          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0+5,$05,$00,$02,$f8

thashisp2	equ	$
; TOGE_H3          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8,$05,$00,$06,$f8

thashisp3	equ	$
; TOGE_H4          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$fb-0,$05,$00,$0a,$f8

thashisp4	equ	$
; TOGE_H5          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$00,$01,$00,$0e,$f8+4

thashisp5	equ	$
; TOGE_H6          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$08-4,$00,$00,$10,$f8+5

thashisp7	equ	$
; TOGE_H7          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0+4		*,$00,$00,$11,$f8+5
thashisp6	equ	$
	dc.b	$00,$00,$11,$f8+5

;------------------------------------------------------------------------------
	end
