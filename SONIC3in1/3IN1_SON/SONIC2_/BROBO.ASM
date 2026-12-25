;	addsym
	nolist
	include	"equ.lib"
	include "macro.lib"
	list

	section	code

	xdef	brobo,brobopat
	xref	actionsub,frameout,speedset,speedset2,patchg
	xref	actwkchk2,frameoutchk,dualmodesub

brobo_time	equ	$30
brobo_flag	equ	$32
yposi_m		equ	$34
actwkadr	equ	$3c	;4:

*	globals	on
;------------------------------------------------------------------------------
brobo:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	brobo_move_tbl(pc,d0.w),d1
	jmp	brobo_move_tbl(pc,d1.w)
brobo_move_tbl:
	dc.w	broboinit-brobo_move_tbl
	dc.w	brobomove-brobo_move_tbl
	dc.w	bhimomove-brobo_move_tbl
	dc.w	btamamove-brobo_move_tbl
broboinit:
	addq.b	#word,r_no0(a0)
	move.l	#brobopat,patbase(a0)
	move.w	#$0400,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	userflag(a0),d0
	beq.s	.jump
	move.b	d0,r_no0(a0)
	rts
.jump:
	move.b	#26+$80,colino(a0)
	bchg.b	#cd_right,cddat(a0)
brobomove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	brobomove_tbl(pc,d0.w),d1
	jsr	brobomove_tbl(pc,d1.w)
	lea	brobochg,a1
	bsr.w	patchg
	bra.w	frameoutchk
brobomove_tbl:
	dc.w	brobo_0-brobomove_tbl
	dc.w	brobo_1-brobomove_tbl
	dc.w	brobo_2-brobomove_tbl
brobo_0:	;wait
	bsr.w	brobosub
	subq.w	#1,brobo_time(a0)
	bpl.s	.jump
	addq.b	#word,r_no1(a0)
	move.w	#12*8*16-1,brobo_time(a0)
	move.w	#$010,xspeed(a0)
	move.b	#1,mstno(a0)
	bchg.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	xspeed(a0)
.jump:
	rts
brobo_1:	;move
	bsr.w	brobosub
	subq.w	#1,brobo_time(a0)
	bmi.s	.jump2
	bsr.w	speedset2
	rts
.jump2:
	subq.b	#word,r_no1(a0)
	move.w	#60*3-1,brobo_time(a0)
	clr.w	xspeed(a0)
	move.b	#0,mstno(a0)
	rts
brobo_2:	;bomb
	subq.w	#1,brobo_time(a0)
	bpl.s	.jump
	move.b	#yarare2_act,actno(a0)
	move.b	#0,r_no0(a0)
.jump:
	rts

brobosub:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.s	.jump
	neg.w	d0
.jump:
	cmpi.w	#12*8,d0
	bcc.s	.end
	move.w	playerwk+yposi,d0
	sub.w	yposi(a0),d0
	bcc.s	.jump2
	neg.w	d0
.jump2:
	cmpi.w	#12*8,d0
	bcc.s	.end
	tst.w	editmode
	bne.s	.end
	move.b	#word*2,r_no1(a0)
	move.w	#9*16-1,brobo_time(a0)
	clr.w	xspeed(a0)
	move.b	#2,mstno(a0)
	bsr.w	actwkchk2
	bne.s	.worknai		;z=0:ok	z=1:no
	move.b	#brobo_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	yposi(a0),yposi_m(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	#word*2,userflag(a1)
	move.b	#3,mstno(a1)
	move.w	#$010,yspeed(a1)
	btst.b	#cd_up,cddat(a0)
	beq.s	.jump3
	neg.w	yspeed(a1)
.jump3:
	move.w	#9*16-1,brobo_time(a1)
	move.l	a0,actwkadr(a1)
.worknai:
.end:
	rts
;------------------------------------------------------------------------------
bhimomove:
	bsr.s	bhimo_0
	lea	brobochg,a1
	bsr.w	patchg
	bra.w	frameoutchk
bhimo_0:
	subq.w	#1,brobo_time(a0)
	bmi.s	.jump2
	bsr.w	speedset2
	rts
.jump2:
	clr.w	brobo_time(a0)
	clr.b	r_no0(a0)
	move.w	yposi_m(a0),yposi(a0)
	moveq	#4-1,d1
	movea.l	a0,a1
	lea	btamaspdtbl,a2
	bra.s	.jump3
.loop:
	bsr.w	actwkchk2
	bne.s	.worknai		;z=0:ok	z=1:no
.jump3:
	move.b	#brobo_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#word*3,userflag(a1)
	move.b	#4,mstno(a1)
	move.w	(a2)+,xspeed(a1)
	move.w	(a2)+,yspeed(a1)
	move.b	#24+$80,colino(a1)
	bset.b	#af_screen,actflg(a1)
.worknai:
	dbra	d1,.loop
	move.b	#word*3,r_no0(a0)
btamamove:
	bsr.w	speedset2
	addi.w	#$18,yspeed(a0)
	lea	brobochg,a1
	bsr.w	patchg
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub
btamaspdtbl:
	dc.w	-$200,-$300,-$100,-$200
	dc.w	$0200,-$300,$0100,-$200
;------------------------------------------------------------------------------
brobochg:
	dc.w	brobochg0-brobochg,brobochg1-brobochg
	dc.w	brobochg2-brobochg,brobochg3-brobochg
	dc.w	brobochg4-brobochg
brobochg0:
	dc.b	20-1	;timer
	dc.b	01,00,-1
brobochg1:
	dc.b	20-1	;timer
	dc.b	05,04,03,02,-1
brobochg2:
	dc.b	20-1	;timer
	dc.b	07,06,-1
brobochg3:
	dc.b	04-1	;timer
	dc.b	08,09,-1
brobochg4:
	dc.b	04-1	;timer
	dc.b	10,11,-1
;------------------------------------------------------------------------------
brobopat:
	dc.w	brobosp0-brobopat
	dc.w	brobosp1-brobopat
	dc.w	brobosp2-brobopat
	dc.w	brobosp3-brobopat
	dc.w	brobosp4-brobopat
	dc.w	brobosp5-brobopat
	dc.w	brobosp6-brobopat
	dc.w	brobosp7-brobopat
	dc.w	brobosp8-brobopat
	dc.w	brobosp9-brobopat
	dc.w	brobosp10-brobopat
	dc.w	brobosp11-brobopat

;
;	マップ　テーブル
;
brobosp0:
; B01              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$03

	spno	$f0+1,$0a,$0000,$f4
; B03              Ｈサイズ 024 Ｖサイズ 008
	spno	$08+1,$08,$0012,$f4
; B08              Ｈサイズ 008 Ｖサイズ 016
	spno	$e6+1,$01,$0021,$fc

brobosp1:
; B02              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$03

	spno	$f0+1,$0a,$0009,$f4
; B03              Ｈサイズ 024 Ｖサイズ 008
	spno	$08+1,$08,$0012,$f4
; B08              Ｈサイズ 008 Ｖサイズ 016
	spno	$e6+1,$01,$0021,$fc

brobosp2:
; B01              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$03

	spno	$f0+0,$0a,$0000,$f4
; B04              Ｈサイズ 024 Ｖサイズ 008
	spno	$08+0,$08,$0015,$f4
; B08              Ｈサイズ 008 Ｖサイズ 016
	spno	$e6+0,$01,$0021,$fc

brobosp3:
; B02              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$03

	spno	$f0+1,$0a,$0009,$f4
; B05              Ｈサイズ 024 Ｖサイズ 008
	spno	$08+1,$08,$0018,$f4
; B08              Ｈサイズ 008 Ｖサイズ 016
	spno	$e6+1,$01,$0021,$fc

brobosp4:
; B01              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$03

	spno	$f0+0,$0a,$0000,$f4
; B06              Ｈサイズ 024 Ｖサイズ 008
	spno	$08+0,$08,$001b,$f4
; B08              Ｈサイズ 008 Ｖサイズ 016
	spno	$e6+0,$01,$0021,$fc

brobosp5:
; B02              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$03

	spno	$f0+1,$0a,$0009,$f4
; B07              Ｈサイズ 024 Ｖサイズ 008
	spno	$08+1,$08,$001e,$f4
; B08              Ｈサイズ 008 Ｖサイズ 016
	spno	$e6+1,$01,$0021,$fc

brobosp6:
; B01              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$02

	spno	$f0+1,$0a,$0000,$f4
; B03              Ｈサイズ 024 Ｖサイズ 008
	spno	$08+1,$08,$0012,$f4

brobosp7:
; B02              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$02

	spno	$f0+1,$0a,$0009,$f4
; B03              Ｈサイズ 024 Ｖサイズ 008
	spno	$08+1,$08,$0012,$f4

brobosp8:
; B09              Ｈサイズ 008 Ｖサイズ 016
	dc.b	00,$01

	spno	$e6+1,$01,$0023,$fc

brobosp9:
; B10              Ｈサイズ 008 Ｖサイズ 016
	dc.b	00,$01

	spno	$e6+1,$01,$0025,$fc

brobosp10:
; B11              Ｈサイズ 008 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$00,$0027,$fc

brobosp11:
; B12              Ｈサイズ 008 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$00,$0028,$fc


;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
