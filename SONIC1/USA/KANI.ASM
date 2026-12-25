	list off
	include	equ.lib
	include macro.lib
	list on

	.public	kani,kanipat
	.extern	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	.extern	emycol_d,emycol_d2,actwkchk,frameoutchk

kani_time	equ	$30
kani_flag	equ	$32

*	globals	on
;------------------------------------------------------------------------------
kani:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	kani_move_tbl(pc,d0.w),d1
	jmp	kani_move_tbl(pc,d1.w)
kani_move_tbl:
	dc.w	kaniinit-kani_move_tbl
	dc.w	kanimove-kani_move_tbl
	dc.w	kanidie-kani_move_tbl
	dc.w	ktamainit-kani_move_tbl
	dc.w	ktamamove-kani_move_tbl
kaniinit:
	move.b	#16,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.l	#kanipat,patbase(a0)
	move.w	#$0400,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#6,colino(a0)
	move.b	#$2a/2,sprhsize(a0)
*	bset.b	#cd_jump,cddat(a0)
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.b	d3,direc(a0)
	move.w	#0,yspeed(a0)
*	bsr.w	jumpcolchk
*	btst.b	#cd_jump,cddat(a0)
*	bne.b	?end
	addq.b	#word,r_no0(a0)
?end:
	rts
kanimove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	kanimove_tbl(pc,d0.w),d1
	jsr	kanimove_tbl(pc,d1.w)
	lea	kanichg,a1
	bsr.w	patchg
	bra.w	frameoutchk
kanimove_tbl:
	dc.w	kani_0-kanimove_tbl
	dc.w	kani_1-kanimove_tbl
kani_0:	;wait
	subq.w	#1,kani_time(a0)
	bpl.b	?jump
	tst.b	actflg(a0)
	bpl.b	?jump0
	bchg.b	#1,kani_flag(a0)
	bne.b	?shot
?jump0:
	addq.b	#word,r_no1(a0)
	move.w	#16*4*2-1,kani_time(a0)
	move.w	#$080,xspeed(a0)
	bsr.w	kanisub
	addq.b	#3,d0
	move.b	d0,mstno(a0)
	bchg.b	#cd_right,cddat(a0)
	bne.b	?jump
	neg.w	xspeed(a0)
?jump:
	rts
?shot:
	move.w	#60-1,kani_time(a0)
	move.b	#6,mstno(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#kani_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	subi.w	#$10,xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	#-$100,xspeed(a1)
?worknai:
	bsr.w	actwkchk
	bne.b	?worknai2		;z=0:ok	z=1:no
	move.b	#kani_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	addi.w	#$10,xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	#$0100,xspeed(a1)
?worknai2:
	rts

kani_1:	;move
	subq.w	#1,kani_time(a0)
	bmi.b	?jump2
	bsr.w	speedset2
	bchg.b	#0,kani_flag(a0)
	bne.b	?jump1
	move.w	xposi(a0),d3
	addi.w	#16,d3
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	subi.w	#16*2,d3
?jump:
	jsr	emycol_d2
	cmpi.w	#-8,d1
	blt.b	?jump2
	cmpi.w	#12,d1
	bge.b	?jump2
	rts
?jump1:
	jsr	emycol_d
	add.w	d1,yposi(a0)
	move.b	d3,direc(a0)
	bsr.w	kanisub
	addq.b	#3,d0
	move.b	d0,mstno(a0)
	rts
?jump2:
	subq.b	#word,r_no1(a0)
	move.w	#60-1,kani_time(a0)
	move.w	#$000,xspeed(a0)
	bsr.w	kanisub
	move.b	d0,mstno(a0)
	rts
kanisub:
	moveq	#0,d0
	move.b	direc(a0),d3
	bmi.b	?jump2
	cmpi.b	#$06,d3
	bcs.b	?jump
	moveq	#1,d0
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump
	moveq	#2,d0
?jump:
	rts
?jump2:
	cmpi.b	#-$06,d3
	bhi.b	?jump3
	moveq	#2,d0
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump3
	moveq	#1,d0
?jump3:
	rts

kanidie:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
ktamainit:
	addq.b	#word,r_no0(a0)
	move.l	#kanipat,patbase(a0)
	move.w	#$0400,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$87,colino(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	#-$400,yspeed(a0)
	move.b	#7,mstno(a0)
ktamamove:
	lea	kanichg,a1
	bsr.w	patchg
	bsr.w	speedset
	bsr.w	actionsub
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	bcs.b	?end
	rts
?end:
	bra.w	frameout
;------------------------------------------------------------------------------
kanichg:
	dc.w	kanichg0-kanichg,kanichg1-kanichg
	dc.w	kanichg2-kanichg,kanichg3-kanichg
	dc.w	kanichg4-kanichg,kanichg5-kanichg
	dc.w	kanichg6-kanichg,kanichg7-kanichg
kanichg0:
	dc.b	16-1	;timer
	dc.b	00,-1
kanichg1:
	dc.b	16-1	;timer
	dc.b	02,-1
kanichg2:
	dc.b	16-1	;timer
	dc.b	02+pc_lrrev,-1
kanichg3:
	dc.b	16-1	;timer
	dc.b	01,01+pc_lrrev,00,-1
kanichg4:
	dc.b	16-1	;timer
	dc.b	01+pc_lrrev,03,02,-1
kanichg5:
	dc.b	16-1	;timer
	dc.b	01,03+pc_lrrev,02+pc_lrrev,-1
kanichg6:
	dc.b	16-1	;timer
	dc.b	04,-1
kanichg7:
	dc.b	02-1	;timer
	dc.b	05,06,-1
;------------------------------------------------------------------------------
kanipat:
	dc.w	kanisp0-kanipat
	dc.w	kanisp1-kanipat
	dc.w	kanisp2-kanipat
	dc.w	kanisp3-kanipat
	dc.w	kanisp4-kanipat
	dc.w	kanisp5-kanipat
	dc.w	kanisp6-kanipat

kanisp0	equ	$
; K01              Ｈサイズ 048 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$09,$00,$00,$e8
	dc.b	$f0,$09,$08,$00,$00
	dc.b	$00,$05,$00,$06,$f0
	dc.b	$00,$05,$08,$06,$00

kanisp1	equ	$
; K02              Ｈサイズ 048 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$09,$00,$0a,$e8
	dc.b	$f0,$09,$00,$10,$00
	dc.b	$00,$05,$00,$16,$f0
	dc.b	$00,$09,$00,$1a,$00

kanisp2	equ	$
; K03              Ｈサイズ 048 Ｖサイズ 040
	dc.b	$04

	dc.b	$ec,$09,$00,$00,$e8
	dc.b	$ec,$09,$08,$00,$00
	dc.b	$fc,$05,$08,$06,$00
	dc.b	$fc,$06,$00,$20,$f0

kanisp3	equ	$
; K04              Ｈサイズ 048 Ｖサイズ 040
	dc.b	$04

	dc.b	$ec,$09,$00,$0a,$e8
	dc.b	$ec,$09,$00,$10,$00
	dc.b	$fc,$09,$00,$26,$00
	dc.b	$fc,$06,$00,$2c,$f0

kanisp4	equ	$
; K05              Ｈサイズ 048 Ｖサイズ 032
	dc.b	$06

	dc.b	$f0,$04,$00,$32,$f0
	dc.b	$f0,$04,$08,$32,$00
	dc.b	$f8,$09,$00,$34,$e8
	dc.b	$f8,$09,$08,$34,$00
	dc.b	$08,$04,$00,$3a,$f0
	dc.b	$08,$04,$08,$3a,$00

kanisp5	equ	$
; K06              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$3c,$f8

kanisp6	equ	$
; K07              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$40,$f8

;------------------------------------------------------------------------------
	end
