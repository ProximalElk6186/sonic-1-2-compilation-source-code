	list off
	include	equ.lib
	include macro.lib
	list on

	.public	kamere,kamerepat
	.extern	actionsub,frameout,speedset2,patchg
	.extern	emycol_d,actwkchk,speedset,frameoutchk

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
	bcc.b	?jump
	neg.w	d0
	bclr.b	#cd_right,cddat(a0)
?jump:
	cmpi.w	#$80,d0
	bcc.b	?end
	addq.b	#word,r_no1(a0)
	move.b	#1,mstno(a0)
	tst.b	userflag(a0)
	beq.b	?end
	move.w	#$249b,sproffset(a0)
	move.b	#word*4,r_no1(a0)
	move.b	#4,mstno(a0)
?end:
	rts
kamere_1:	;syutugen
	cmpi.b	#4,patno(a0)
	bcc.b	?jump1
	bset.b	#cd_right,cddat(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.b	?jump0
	bclr.b	#cd_right,cddat(a0)
?jump0:
	rts
?jump1:
	cmpi.b	#1,patno(a0)
	bne.b	?jump3
	move.b	#12,colino(a0)
?jump3:
	bsr.w	speedset
	bsr.w	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no1(a0)
	move.b	#2,mstno(a0)
	btst.b	#5,sproffset(a0)
	beq.b	?jump2
	addq.b	#1,mstno(a0)
?jump2:
	move.b	#13,colino(a0)
	move.w	#$200,xspeed(a0)		*#$180,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	bne.b	?end
	neg.w	xspeed(a0)
?end:
	rts
kamere_2:	;move
	bsr.w	speedset2
	bsr.w	emycol_d
	cmpi.w	#-8,d1
	blt.b	?jump2
	cmpi.w	#12,d1
	bge.b	?jump2
	add.w	d1,yposi(a0)
	rts
?jump2:
	addq.b	#word,r_no1(a0)
	rts
kamere_3:	;move2
	bsr.w	speedset2
	rts
kamere_4:	;tama
	cmpi.b	#1,patno(a0)
	bne.b	?jump0
	move.b	#12,colino(a0)
?jump0:
	cmpi.b	#2,patno(a0)
	bne.b	?end
	tst.b	kamere_flag(a0)
	bne.b	?end
	move.b	#1,kamere_flag(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#htama_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	subq.w	#8,yposi(a1)
	move.w	#$200,xspeed(a1)
	move.w	#$14,d0
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump1
	neg.w	d0
	neg.w	xspeed(a1)
?jump1:
	add.w	d0,xposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	#1,userflag(a1)
?worknai:
?end:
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

kameresp0	equ	$
; K01              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$03

	dc.b	$ec,$0d,$00,$00,$ec
	dc.b	$f4,$00,$00,$08,$0c
	dc.b	$fc,$0e,$00,$09,$f4

kameresp1	equ	$
; K02              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$03

	dc.b	$ec,$06,$00,$15,$ec
	dc.b	$ec,$09,$00,$1b,$fc
	dc.b	$fc,$0a,$00,$21,$fc

kameresp2	equ	$
; K03              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$03

	dc.b	$ec,$06,$00,$2a,$ec
	dc.b	$ec,$09,$00,$1b,$fc
	dc.b	$fc,$0a,$00,$21,$fc

kameresp3	equ	$
; K04              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04

	dc.b	$ec,$06,$00,$30,$ec
	dc.b	$ec,$09,$00,$1b,$fc
	dc.b	$fc,$09,$00,$36,$fc
	dc.b	$0c,$00,$00,$3c,$0c

kameresp4	equ	$
; K05              Ｈサイズ 040 Ｖサイズ 024
	dc.b	$03

	dc.b	$f4,$0d,$00,$3d,$ec
	dc.b	$fc,$00,$00,$20,$0c
	dc.b	$04,$08,$00,$45,$fc

kameresp5	equ	$
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0d,$00,$48,$ec
	dc.b	$f8,$01,$00,$50,$0c

kameresp6	equ	$
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$02+1

	dc.b	$f8,$0d,$00,$48,$ec
	dc.b	$f8,$01,$00,$50,$0c
; K07              Ｈサイズ 008 Ｖサイズ 008
	dc.b	$fe,$00,$00,$52,$14

kameresp7	equ	$
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$02+1

	dc.b	$f8,$0d,$00,$48,$ec
	dc.b	$f8,$01,$00,$50,$0c
; K08              Ｈサイズ 016 Ｖサイズ 008
	dc.b	$fe,$04,$00,$53,$14

kameresp8	equ	$
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$02+1

	dc.b	$f8,$0d,$00,$48,$ec
	dc.b	$f8,$01,$00,$50,$0c
; K07              Ｈサイズ 008 Ｖサイズ 008
	dc.b	$fe,$00,$e0,$52,$14

kameresp9	equ	$
; K06              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$02+1

	dc.b	$f8,$0d,$00,$48,$ec
	dc.b	$f8,$01,$00,$50,$0c
; K08              Ｈサイズ 016 Ｖサイズ 008
	dc.b	$fe,$04,$e0,$53,$14

kameresp10	equ	$
	dc.b	$00

;------------------------------------------------------------------------------
	end
