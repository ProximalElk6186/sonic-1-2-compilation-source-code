;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	kamere,kamerepat
	xref	actionsub,frameout,speedset2,patchg,dualmodesub
	xref	emycol_d,actwkchk,speedset,frameoutchk

kamere_time	equ	$30
kamere_flag	equ	$32

*	globals	on
;------------------------------------------------------------------------------
kamere:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	kamere_move_tbl(pc,d0.w),d1
	jmp	kamere_move_tbl(pc,d1.w)
kamere_move_tbl:
	dc.w	kamereinit-kamere_move_tbl
	dc.w	kameremove-kamere_move_tbl
	dc.w	kameredie-kamere_move_tbl
kamereinit:
	addq.b	#word,r_no0(a0)
	move.l	#kamerepat,patbase(a0)
	move.w	#$049b,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$28/2,sprhsize(a0)
	move.b	#16,sprvs(a0)
	move.b	#08,sprhs(a0)
*	move.b	#12,colino(a0)
kameremove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	kameremove_tbl(pc,d0.w),d1
	jsr	kameremove_tbl(pc,d1.w)
	lea	kamerechg,a1
	bsr.w	patchg
	bra.w	frameoutchk
kameremove_tbl:
	dc.w	kamere_0-kameremove_tbl
	dc.w	kamere_1-kameremove_tbl
	dc.w	kamere_2-kameremove_tbl
	dc.w	kamere_3-kameremove_tbl
	dc.w	kamere_4-kameremove_tbl
kamere_0:	;wait
	bset.b	#cd_right,cddat(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.s	.jump
	neg.w	d0
	bclr.b	#cd_right,cddat(a0)
.jump:
	cmpi.w	#$80,d0
	bcc.s	.end
	addq.b	#word,r_no1(a0)
	move.b	#1,mstno(a0)
	tst.b	userflag(a0)
	beq.s	.end
	move.w	#$249b,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#word*4,r_no1(a0)
	move.b	#4,mstno(a0)
.end:
	rts
kamere_1:	;syutugen
	cmpi.b	#4,patno(a0)
	bcc.s	.jump1
	bset.b	#cd_right,cddat(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.s	.jump0
	bclr.b	#cd_right,cddat(a0)
.jump0:
	rts
.jump1:
	cmpi.b	#1,patno(a0)
	bne.s	.jump3
	move.b	#12,colino(a0)
.jump3:
	bsr.w	speedset
	bsr.w	emycol_d
	tst.w	d1
	bpl.s	.end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no1(a0)
	move.b	#2,mstno(a0)
	btst.b	#5,sproffset(a0)
	beq.s	.jump2
	addq.b	#1,mstno(a0)
.jump2:
	move.b	#13,colino(a0)
	move.w	#$200,xspeed(a0)		*#$180,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	bne.s	.end
	neg.w	xspeed(a0)
.end:
	rts
kamere_2:	;move
	bsr.w	speedset2
	bsr.w	emycol_d
	cmpi.w	#-8,d1
	blt.s	.jump2
	cmpi.w	#12,d1
	bge.s	.jump2
	add.w	d1,yposi(a0)
	rts
.jump2:
	addq.b	#word,r_no1(a0)
	rts
kamere_3:	;move2
	bsr.w	speedset2
	rts
kamere_4:	;tama
	cmpi.b	#1,patno(a0)
	bne.s	.jump0
	move.b	#12,colino(a0)
.jump0:
	cmpi.b	#2,patno(a0)
	bne.s	.end
	tst.b	kamere_flag(a0)
	bne.s	.end
	move.b	#1,kamere_flag(a0)
	bsr.w	actwkchk
	bne.s	.worknai		;z=0:ok	z=1:no
	move.b	#htama_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	subq.w	#8,yposi(a1)
	move.w	#$200,xspeed(a1)
	move.w	#$14,d0
	btst.b	#cd_right,cddat(a0)
	bne.s	.jump1
	neg.w	d0
	neg.w	xspeed(a1)
.jump1:
	add.w	d0,xposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	#1,userflag(a1)
.worknai:
.end:
	rts

kameredie:
	bra.w	frameout
;------------------------------------------------------------------------------
kamerechg:
	dc.w	kamerechg0-kamerechg,kamerechg1-kamerechg
	dc.w	kamerechg2-kamerechg,kamerechg3-kamerechg
	dc.w	kamerechg4-kamerechg
kamerechg0:
	dc.b	16-1	;timer
	dc.b	10,-1
kamerechg1:
	dc.b	20-1	;timer
	dc.b	00,01,03,04,05,-2,01
kamerechg2:
	dc.b	03-1	;timer
	dc.b	06,07,-1
kamerechg3:
	dc.b	03-1	;timer
	dc.b	08,09,-1
kamerechg4:
	dc.b	20-1	;timer
	dc.b	00,01,01,02,01,01,00,-4
	even
;------------------------------------------------------------------------------
kamerepat:
	dc.w	kameresp0-kamerepat
	dc.w	kameresp1-kamerepat
	dc.w	kameresp2-kamerepat
	dc.w	kameresp3-kamerepat
	dc.w	kameresp4-kamerepat
	dc.w	kameresp5-kamerepat
	dc.w	kameresp6-kamerepat
	dc.w	kameresp7-kamerepat
	dc.w	kameresp8-kamerepat
	dc.w	kameresp9-kamerepat
	dc.w	kameresp10-kamerepat

kameresp0:
; K01              Ｈサイズ 040 Ｖサイズ 040
	dc.b	00,$03

	spno	$ec,$0d,$0000,$ec
	spno	$f4,$00,$0008,$0c
	spno	$fc,$0e,$0009,$f4

kameresp1:
; K02              Ｈサイズ 040 Ｖサイズ 040
	dc.b	00,$03

	spno	$ec,$06,$0015,$ec
	spno	$ec,$09,$001b,$fc
	spno	$fc,$0a,$0021,$fc

kameresp2:
; K03              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$03

	spno	$ec,$06,$002a,$ec
	spno	$ec,$09,$001b,$fc
	spno	$fc,$0a,$0021,$fc

kameresp3:
; K04              Ｈサイズ 040 Ｖサイズ 040
	dc.b	00,$04

	spno	$ec,$06,$0030,$ec
	spno	$ec,$09,$001b,$fc
	spno	$fc,$09,$0036,$fc
	spno	$0c,$00,$003c,$0c

kameresp4:
; K05              Ｈサイズ 040 Ｖサイズ 024
	dc.b	00,$03

	spno	$f4,$0d,$003d,$ec
	spno	$fc,$00,$0020,$0c
	spno	$04,$08,$0045,$fc

kameresp5:
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0d,$0048,$ec
	spno	$f8,$01,$0050,$0c

kameresp6:
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	00,$02+1

	spno	$f8,$0d,$0048,$ec
	spno	$f8,$01,$0050,$0c
; K07              Ｈサイズ 008 Ｖサイズ 008
	spno	$fe,$00,$0052,$14

kameresp7:
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	00,$02+1

	spno	$f8,$0d,$0048,$ec
	spno	$f8,$01,$0050,$0c
; K08              Ｈサイズ 016 Ｖサイズ 008
	spno	$fe,$04,$0053,$14

kameresp8:
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	00,$02+1

	spno	$f8,$0d,$0048,$ec
	spno	$f8,$01,$0050,$0c
; K07              Ｈサイズ 008 Ｖサイズ 008
	spno	$fe,$00,$e052,$14

kameresp9:
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	00,$02+1

	spno	$f8,$0d,$0048,$ec
	spno	$f8,$01,$0050,$0c
; K08              Ｈサイズ 016 Ｖサイズ 008
	spno	$fe,$04,$e053,$14

kameresp10:
	dc.b	00,$00

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
