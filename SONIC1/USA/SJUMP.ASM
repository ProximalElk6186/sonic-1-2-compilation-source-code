	list off
	include	equ.lib
	include macro.lib
	list on

	.public	sjump,sjumppat
	.extern	frameout,frameout2,speedset2
	.extern	actionsub,atariridesub,patchg,soundset

*	globals	on

speed_m		equ	$30
;------------------------------------------------------------------------------
sjump:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	sjump_move_tbl(pc,d0.w),d1
	jsr	sjump_move_tbl(pc,d1.w)
	bsr.w	actionsub
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts
sjump_move_tbl:
	dc.w	sjumpinit-sjump_move_tbl
	dc.w	sjumpmove-sjump_move_tbl
	dc.w	sjumpmove2-sjump_move_tbl
	dc.w	sjumpmove3-sjump_move_tbl
	dc.w	sdushmove-sjump_move_tbl
	dc.w	sdushmove2-sjump_move_tbl
	dc.w	sdushmove3-sjump_move_tbl
	dc.w	sjump2move-sjump_move_tbl
	dc.w	sjump2move2-sjump_move_tbl
	dc.w	sjump2move3-sjump_move_tbl
sjumptbl:
	dc.w	-$1000	;0:
	dc.w	-$0a00	;2:
sjumpinit:
	addq.b	#word,r_no0(a0)
	move.l	#sjumppat,patbase(a0)
	move.w	#$0523,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),d0
	btst.l	#4,d0
	beq.b	?jump
	move.b	#word*4,r_no0(a0)
	move.b	#1,mstno(a0)
	move.b	#3,patno(a0)
	move.w	#$0533,sproffset(a0)
	move.b	#$10/2,sprhsize(a0)
?jump:
	btst.l	#5,d0
	beq.b	?jump1
	move.b	#word*7,r_no0(a0)
	bset.b	#1,cddat(a0)
?jump1:
	btst.l	#1,d0
	beq.b	?jump2
	bset.b	#5,sproffset(a0)
?jump2:
	andi.w	#$0f,d0
	move.w	sjumptbl(pc,d0.w),speed_m(a0)
	rts
sjumpmove:
	move.w	#($20+22)/2,d1
	move.w	#$10/2,d2
	move.w	#$10,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	tst.b	r_no1(a0)
	bne.b	?jump
	rts
?jump:
	addq.b	#word,r_no0(a0)
	addq.w	#8,yposi(a1)
	move.w	speed_m(a0),yspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#16,mstno(a1)
	move.b	#word,r_no0(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
	move.w	#$cc,d0
	jsr	soundset
sjumpmove2:
	lea	sjumpchg,a1
	bra.w	patchg
sjumpmove3:
	move.b	#1,mstno+1(a0)
	subq.b	#word*2,r_no0(a0)
	rts
sdushmove:
	move.w	#($10+22)/2,d1
	move.w	#$1c/2,d2
	move.w	#$0f,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	cmpi.b	#word,r_no0(a0)
	bne.b	?jump0
	move.b	#word*4,r_no0(a0)
?jump0:
	btst.b	#cd_push,cddat(a0)
	bne.b	?jump
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.w	speed_m(a0),xspeed(a1)
	addq.w	#8,xposi(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump2
	subi.w	#8*2,xposi(a1)
	neg.w	xspeed(a1)
?jump2:
falltimer	equ	$3e		;2: fall timer
	move.w	#1*15,falltimer(a1)
	move.w	xspeed(a1),mspeed(a1)
	bchg.b	#cd_right,cddat(a1)
	btst.b	#cd_ball,cddat(a1)
	bne.b	?jump3
	move.b	#0,mstno(a1)
?jump3:
*	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	move.w	#$cc,d0
	jsr	soundset
sdushmove2:
	lea	sjumpchg,a1
	bra.w	patchg
sdushmove3:
	move.b	#2,mstno+1(a0)
	subq.b	#word*2,r_no0(a0)
	rts
sjump2move:
	move.w	#($20+22)/2,d1
	move.w	#$10/2,d2
	move.w	#$10,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	cmpi.b	#word,r_no0(a0)
	bne.b	?jump0
	move.b	#word*7,r_no0(a0)
?jump0:
	tst.b	r_no1(a0)
	bne.b	?end
	tst.w	d4
	bmi.b	?jump
?end:
	rts
?jump:
	addq.b	#word,r_no0(a0)
	subq.w	#8,yposi(a1)
	move.w	speed_m(a0),yspeed(a1)
	neg.w	yspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
*	move.b	#16,mstno(a1)
	move.b	#word,r_no0(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
	move.w	#$cc,d0
	jsr	soundset
sjump2move2:
	lea	sjumpchg,a1
	bra.w	patchg
sjump2move3:
	move.b	#1,mstno+1(a0)
	subq.b	#word*2,r_no0(a0)
	rts

;------------------------------------------------------------------------------
sjumpchg:
	dc.w	sjumpchg0-sjumpchg,sjumpchg1-sjumpchg
sjumpchg0:
	dc.b	01-1	;timer
	dc.b	01,00,00,02,02,02,02,02,02,00,-4
sjumpchg1:
	dc.b	01-1	;timer
	dc.b	04,03,03,05,05,05,05,05,05,03,-4
;------------------------------------------------------------------------------
sjumppat:
	dc.w	sjumpsp0-sjumppat
	dc.w	sjumpsp1-sjumppat
	dc.w	sjumpsp2-sjumppat
	dc.w	sjumpsp3-sjumppat
	dc.w	sjumpsp4-sjumppat
	dc.w	sjumpsp5-sjumppat

sjumpsp0	equ	$
; JAMP1            Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0c,$00,$00,$f0
	dc.b	$00,$0c,$00,$04,$f0

sjumpsp1	equ	$
; JAMP2            Ｈサイズ 032 Ｖサイズ 008
	dc.b	$01

	dc.b	$00,$0c,$00,$00,$f0

sjumpsp2	equ	$
; JAMP3            Ｈサイズ 032 Ｖサイズ 032
	dc.b	$03

	dc.b	$e8,$0c,$00,$00,$f0
	dc.b	$f0,$05,$00,$08,$f8
	dc.b	$00,$0c,$00,$0c,$f0

sjumpsp3	equ	$
; S_JUMP1          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$00,$00,$f8

sjumpsp4	equ	$
; S_JUMP2          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$03,$00,$04,$f8

sjumpsp5	equ	$
; S_JUMP3          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$03,$00,$04,$10
	dc.b	$f8,$09,$00,$08,$f8
	dc.b	$f0,$00,$00,$00,$f8
	dc.b	$08,$00,$00,$03,$f8

;------------------------------------------------------------------------------
