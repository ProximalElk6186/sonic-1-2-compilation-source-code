;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	ele,elepat
	xref	frameout,frameoutchk,dualmodesub
	xref	actionsub,patchg,soundset

eletimer	equ	$30
eletimer_m	equ	$32
eleand		equ	$34

*	globals	on
;------------------------------------------------------------------------------
ele:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ele_move_tbl(pc,d0.w),d1
	jmp	ele_move_tbl(pc,d1.w)
ele_move_tbl:
	dc.w	eleinit-ele_move_tbl
	dc.w	elemove-ele_move_tbl
eleinit:
	addq.b	#word,r_no0(a0)
	move.l	#elepat,patbase(a0)
	move.w	#$047e,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$50/2,sprhsize(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#4,d0
	subq.w	#1,d0
	move.w	d0,eleand(a0)
elemove:
	move.w	gametimer,d0
	and.w	eleand(a0),d0
	bne.s	.jump2
	move.b	#1,mstno(a0)
	tst.b	actflg(a0)
	bpl.s	.jump2
	move.w	#$b1,d0
	jsr	soundset
.jump2:
	lea	elechg,a1
	jsr	patchg
	move.b	#$00,colino(a0)
	cmpi.b	#4,patno(a0)
	bne.s	.jump3
	move.b	#$80+36,colino(a0)
.jump3:
	bra.w	frameoutchk

;------------------------------------------------------------------------------
elechg:
	dc.w	elechg0-elechg,elechg1-elechg
elechg0:
	dc.b	08-1	;timer
	dc.b	00,-1
elechg1:
	dc.b	01-1	;timer
	dc.b	01,01,01,02,03,03,04,04,04,05,05,05,00,-3,00
	even
;------------------------------------------------------------------------------
elepat:
	dc.w	elesp0-elepat
	dc.w	elesp1-elepat
	dc.w	elesp2-elepat
	dc.w	elesp3-elepat
	dc.w	elesp4-elepat
	dc.w	elesp5-elepat

elesp0:
; ELE_A            Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$02

	spno	$f8,$04,$6000,$f8
	spno	$00,$06,$4002,$f8

elesp1:
	dc.b	00,$03
; ELE_B            Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$0008,$f8
; ELE_A            Ｈサイズ 016 Ｖサイズ 032
	spno	$f8,$04,$6000,$f8
	spno	$00,$06,$4002,$f8

elesp2:
	dc.b	00,$05
; ELE_B            Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$0008,$f8
; ELE_A            Ｈサイズ 016 Ｖサイズ 032
	spno	$f8,$04,$6000,$f8
	spno	$00,$06,$4002,$f8
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$000c,$08
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$080c,$d8+4

elesp3:
	dc.b	00,$04
; ELE_A            Ｈサイズ 016 Ｖサイズ 032
	spno	$f8,$04,$6000,$f8
	spno	$00,$06,$4002,$f8
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$000c,$08
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$080c,$d8+4

elesp4:
	dc.b	00,$06
; ELE_A            Ｈサイズ 016 Ｖサイズ 032
	spno	$f8,$04,$6000,$f8
	spno	$00,$06,$4002,$f8
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$100c,$08
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$180c,$d8+4
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$000c,$28-4
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$080c,$b8+8

elesp5:
	dc.b	00,$04
; ELE_A            Ｈサイズ 016 Ｖサイズ 032
	spno	$f8,$04,$6000,$f8
	spno	$00,$06,$4002,$f8
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$100c,$28-4
; ELE_C            Ｈサイズ 032 Ｖサイズ 016
	spno	$f6,$0d,$180c,$b8+8

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end

