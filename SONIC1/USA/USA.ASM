	list off
	include	equ.lib
	include macro.lib
	list on

	.public	usa,kabecolchk
*	.public	usa,usapat,kabecolchk
	.extern	actionsub,frameout,speedset2,patchg
	.extern	emycol_d,actwkchk,speedset,frameoutchk,emycol_l,emycol_r

*	globals	on
;------------------------------------------------------------------------------
usa:
	rts

	comment				@
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	usa_move_tbl(pc,d0.w),d1
	jmp	usa_move_tbl(pc,d1.w)
usa_move_tbl:
	dc.w	usainit-usa_move_tbl
	dc.w	usawait-usa_move_tbl
	dc.w	usamove-usa_move_tbl
	dc.w	usadie-usa_move_tbl
usainit:
	addq.b	#word,r_no0(a0)
	move.l	#usapat,patbase(a0)
	move.w	#$0448,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	#20,sprvs(a0)
	move.b	#2,colino(a0)
	tst.b	userflag(a0)
	beq.b	?end
	move.w	#$300,d2
	bra.b	usawaitsub
?end:
usawait:
	move.w	#$e0,d2
usawaitsub:
	move.w	#$100,d1
	bset.b	#af_lrrev,actflg(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.b	?jump
	neg.w	d0
	neg.w	d1
	bclr.b	#af_lrrev,actflg(a0)
?jump:
	cmp.w	d2,d0
	bcc.b	?end
	move.w	d1,xspeed(a0)
	addq.b	#word,r_no0(a0)
?end:
usamove:
	bsr.w	speedset
	move.b	#1,patno(a0)
	tst.w	yspeed(a0)
	bmi.b	?jump
	move.b	#0,patno(a0)
	bsr.w	emycol_d
	tst.w	d1
	bpl.b	?jump
	move.w	(a1),d0
	andi.w	#$3ff,d0
	cmpi.w	#$2d2,d0
	bcs.b	?jump0
	addq.b	#word,r_no0(a0)
	bra.b	?jump
?jump0:
	add.w	d1,yposi(a0)
	move.w	#-$400,yspeed(a0)
?jump:
	bsr.w	kabecolchk
	beq.b	?jump2
	neg.w	xspeed(a0)
	bchg.b	#af_lrrev,actflg(a0)
	bchg.b	#cd_right,cddat(a0)
?jump2:
	bra.w	frameoutchk
usadie:
	bsr.w	speedset
	bsr.w	actionsub
	tst.b	actflg(a0)
	bpl.w	frameout
	rts
					@

kabecolchk:
	move.w	gametimer,d0
	add.w	d7,d0
	andi.w	#3,d0
	bne.b	?end
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	tst.w	xspeed(a0)
	bmi.b	?leftchk
?rightchk:
	bsr.w	emycol_r
	tst.w	d1
	bpl.b	?end
?atari:
	moveq	#1,d0
	rts
?leftchk:
	not.w	d3
	bsr.w	emycol_l
	tst.w	d1
	bmi.b	?atari
?end:
	moveq	#0,d0
	rts
;------------------------------------------------------------------------------
	comment				@
usapat:
	dc.w	usasp0-usapat
	dc.w	usasp1-usapat

usasp0	equ	$
; U01              Ｈサイズ 024 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$0b,$00,$00,$f4
	dc.b	$0c,$08,$00,$0c,$f4

usasp1	equ	$
; U02              Ｈサイズ 024 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$0b,$00,$0f,$f4
	dc.b	$0c,$04,$00,$1b,$fc-1

					@
;------------------------------------------------------------------------------
	end
