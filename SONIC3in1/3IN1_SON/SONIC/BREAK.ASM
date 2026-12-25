	list off
	include	equ.lib
	include macro.lib
	list on

	.public	break,rideplayset_t,break2,break2pat
	.extern	frameout,frameout2,speedset2,sinset,speedset,soundset
	.extern	actionsub,actionsub2,actwkchk,rideonchk_t,ridechk,rideplayset
	.extern	frameoutchk,rideonchk

rideon_time	equ	$38
break_flag	equ	$3a

*	globals	on

;------------------------------------------------------------------------------
break:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	break_move_tbl(pc,d0.w),d1
	jmp	break_move_tbl(pc,d1.w)
break_move_tbl:
	dc.w	breakinit-break_move_tbl
	dc.w	breakmove-break_move_tbl
	dc.w	breakride-break_move_tbl
	dc.w	breakdie-break_move_tbl
	dc.w	breakerase-break_move_tbl
	dc.w	breakride2-break_move_tbl
breakinit:
	addq.b	#word,r_no0(a0)
*	move.l	#breakpat,patbase(a0)
*	tst.b	stageno
*	beq.b	?jump
	move.l	#break1pat,patbase(a0)
*?jump:
	move.w	#$4000,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#07,rideon_time(a0)
	move.b	#$60+8/2,sprhsize(a0)
	move.b	userflag(a0),patno(a0)
	move.b	#$70/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
breakmove:
	tst.b	break_flag(a0)
	beq.b	?jump
	tst.b	rideon_time(a0)
	beq.w	breakgo2
	subq.b	#1,rideon_time(a0)
?jump:
	move.w	#$60/2,d1			*ride on length
	lea	breaktbl,a2
	bsr.w	rideonchk_t
	bra.w	frameoutchk

breakride:
	tst.b	rideon_time(a0)
	beq.w	breakgo1
	move.b	#1,break_flag(a0)
	subq.b	#1,rideon_time(a0)
breakride2:
	move.w	#$60/2,d1			*ride on length
	bsr.w	ridechk
	move.w	#$60/2,d1			*ride on length
	lea	breaktbl,a2
	move.w	xposi(a0),d2
	bsr.w	rideplayset_t
	bra.w	frameoutchk

breakdie:
	tst.b	rideon_time(a0)
	beq.b	?jump2
	tst.b	break_flag(a0)
	bne.w	?jump
	subq.b	#1,rideon_time(a0)
	bra.w	actionsub
?jump:
	subq.b	#1,rideon_time(a0)
	bsr.w	breakride2
	lea	playerwk,a1
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump0
	tst.b	rideon_time(a0)
	bne.b	?jump1
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_push,cddat(a1)
	move.b	#1,mstno+1(a1)
?jump0:
	move.b	#0,break_flag(a0)
	move.b	#word*3,r_no0(a0)
?jump1:
	rts
?jump2:
	bsr.w	speedset
	bsr.w	actionsub
	tst.b	actflg(a0)
	bpl.b	?end
	rts
?end:
breakerase:
	bsr.w	frameout
	rts

;------------------------------------------------------------------------------
break2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	break2_move_tbl(pc,d0.w),d1
	jmp	break2_move_tbl(pc,d1.w)
break2_move_tbl:
	dc.w	break2init-break2_move_tbl
	dc.w	break2move-break2_move_tbl
	dc.w	break2ride-break2_move_tbl
	dc.w	break2die-break2_move_tbl
	dc.w	break2erase-break2_move_tbl
	dc.w	break2ride2-break2_move_tbl
break2init:
	addq.b	#word,r_no0(a0)
	move.l	#break2pat,patbase(a0)
	move.w	#$42b8,sproffset(a0)
	cmpi.b	#4-1,stageno
	bne.b	?jump
	move.w	#$44e0,sproffset(a0)
	addq.b	#2,patno(a0)
?jump:
	cmpi.b	#6-1,stageno
	bne.b	?jump2
	move.w	#$43f5,sproffset(a0)
*	addq.b	#2,patno(a0)
?jump2:
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#07,rideon_time(a0)
	move.b	#$40+8/2,sprhsize(a0)
break2move:
	tst.b	break_flag(a0)
	beq.b	?jump
	tst.b	rideon_time(a0)
	beq.w	break2go2
	subq.b	#1,rideon_time(a0)
?jump:
	move.w	#$40/2,d1			*ride on length
	bsr.w	rideonchk
	tst.b	userflag(a0)
	bpl.b	?jump2
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump2
	bclr.b	#af_lrrev,actflg(a0)
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	bcc.b	?jump2
	bset.b	#af_lrrev,actflg(a0)
?jump2:
	bra.w	frameoutchk

break2ride:
	tst.b	rideon_time(a0)
	beq.w	break2go1
	move.b	#1,break_flag(a0)
	subq.b	#1,rideon_time(a0)
break2ride2:
	move.w	#$40/2,d1			*ride on length
	bsr.w	ridechk
	move.w	xposi(a0),d2
	bsr.w	rideplayset
	bra.w	frameoutchk
break2die:
	tst.b	rideon_time(a0)
	beq.b	?jump2
	tst.b	break_flag(a0)
	bne.w	?jump
	subq.b	#1,rideon_time(a0)
	bra.w	actionsub
?jump:
	subq.b	#1,rideon_time(a0)
	bsr.w	break2ride2
	lea	playerwk,a1
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump0
	tst.b	rideon_time(a0)
	bne.b	?jump1
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_push,cddat(a1)
	move.b	#1,mstno+1(a1)
?jump0:
	move.b	#0,break_flag(a0)
	move.b	#word*3,r_no0(a0)
?jump1:
	rts
?jump2:
	bsr.w	speedset
	bsr.w	actionsub
	tst.b	actflg(a0)
	bpl.b	?end
	rts
?end:
break2erase:
	bsr.w	frameout
	rts

;------------------------------------------------------------------------------
break2go2:
	move.b	#0,break_flag(a0)
break2go1:
	lea	break2gotbl,a4
	btst.b	#0,userflag(a0)
	beq.b	?jump
	lea	break2gotbl2,a4
?jump:
	moveq	#8-1,d1
	addq.b	#1,patno(a0)
	bra.b	breakgo
breakgo2:
	move.b	#0,break_flag(a0)
breakgo1:
	lea	breakgotbl,a4
	moveq	#25-1,d1
	addq.b	#2,patno(a0)
breakgo:
	moveq	#0,d0
	move.b	patno(a0),d0
	add.w	d0,d0
	move.l	patbase(a0),a3
	adda.w	(a3,d0.w),a3
	addq.w	#1,a3
	bset.b	#af_onespr,actflg(a0)
	move.b	actno(a0),d4
	move.b	actflg(a0),d5
	movea.l	a0,a1
	bra.b	?jump
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.w	#5,a3
?jump:
	move.b	#word*3,r_no0(a1)
	move.b	d4,actno(a1)
	move.l	a3,patbase(a1)
	move.b	d5,actflg(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	sprpri(a0),sprpri(a1)
	move.b	sprhsize(a0),sprhsize(a1)
	move.b	(a4)+,rideon_time(a1)
	cmpa.l	a0,a1
	bcc.b	?jump2
	bsr.w	actionsub2
?jump2:
	dbra	d1,?loop
?worknai:
	bsr.w	actionsub
	move.w	#$b9,d0
	jmp	soundset
breakgotbl:
	dc.b	14*2,12*2,10*2,08*2	*,06*2,04*2
	dc.b	13*2,11*2,09*2,07*2,05*2,03*2
	dc.b	12*2,10*2,08*2,06*2,04*2,02*2
	dc.b	11*2,09*2,07*2,05*2,03*2,01*2
	dc.b	10*2,08*2,06*2
break2gotbl:
	dc.b	15*2,11*2,07*2,03*2
	dc.b	13*2,09*2,05*2,01*2
*	dc.b	08*2,06*2,04*2,02*2
*	dc.b	07*2,05*2,03*2,01*2
break2gotbl2:
	dc.b	11*2,15*2,13*2,09*2
	dc.b	03*2,07*2,05*2,01*2
*	dc.b	06*2,08*2,07*2,05*2
*	dc.b	02*2,04*2,03*2,01*2
;------------------------------------------------------------------------------
rideplayset_t:
	lea	playerwk,a1
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?end
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	lsr.w	#1,d0
	btst.b	#af_lrrev,actflg(a0)
	beq.b	?jump
	not.w	d0
	add.w	d1,d0
?jump:
	moveq	#0,d1
	move.b	(a2,d0.w),d1
	move.w	yposi(a0),d0
	sub.w	d1,d0
	moveq	#0,d1
	move.b	sprvs(a1),d1
	sub.w	d1,d0
	move.w	d0,yposi(a1)
	sub.w	xposi(a0),d2
	sub.w	d2,xposi(a1)
?end:
	rts
breaktbl:
	dc.b	16+16,16+16,16+16,16+16,16+16,16+16,16+16,16+16
	dc.b	17+16,17+16,18+16,18+16,19+16,19+16,20+16,20+16
	dc.b	21+16,21+16,22+16,22+16,23+16,23+16,24+16,24+16
	dc.b	25+16,25+16,26+16,26+16,27+16,27+16,28+16,28+16
	dc.b	29+16,29+16,30+16,30+16,31+16,31+16,32+16,32+16
	dc.b	32+16,32+16,32+16,32+16,32+16,32+16,32+16,32+16

;------------------------------------------------------------------------------
	comment				@
breakpat:
	dc.w	breaksp0-breakpat
	dc.w	breaksp1-breakpat
	dc.w	breaksp2-breakpat
	dc.w	breaksp3-breakpat

breaksp0	equ	$
; BREAKE_A         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$10

	dc.b	$c8,$0e,$00,$60,$10
	dc.b	$d0,$0d,$00,$6c,$f0
	dc.b	$e0,$0d,$00,$74,$10
	dc.b	$e0,$0d,$00,$7c,$f0
	dc.b	$d8,$06,$00,$84,$e0
	dc.b	$d8,$06,$00,$8a,$d0
	dc.b	$f0,$0d,$00,$90,$10
	dc.b	$f0,$0d,$00,$9c,$f0
	dc.b	$f0,$05,$00,$a4,$e0
	dc.b	$f0,$05,$00,$a8,$d0
	dc.b	$00,$0d,$00,$94,$10
	dc.b	$00,$05,$00,$ac,$00
	dc.b	$00,$0d,$00,$b0,$e0
	dc.b	$00,$05,$00,$b8,$d0
	dc.b	$10,$0d,$00,$b0,$10
	dc.b	$10,$05,$00,$bc,$00

breaksp1	equ	$
; BREAKE_B         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$10

	dc.b	$c8,$0e,$00,$60,$10
	dc.b	$d0,$0d,$00,$6c,$f0
	dc.b	$e0,$0d,$00,$74,$10
	dc.b	$e0,$0d,$00,$7c,$f0
	dc.b	$d8,$06,$00,$84,$e0
	dc.b	$d8,$06,$00,$c0,$d0
	dc.b	$f0,$0d,$00,$90,$10
	dc.b	$f0,$0d,$00,$9c,$f0
	dc.b	$f0,$05,$00,$a4,$e0
	dc.b	$f0,$05,$00,$c6,$d0
	dc.b	$00,$0d,$00,$94,$10
	dc.b	$00,$05,$00,$ac,$00
	dc.b	$00,$0d,$00,$b0,$e0
	dc.b	$00,$05,$00,$bc,$d0
	dc.b	$10,$0d,$00,$b0,$10
	dc.b	$10,$05,$00,$bc,$00

breaksp2	equ	$
; BREAKE_A         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$19

	dc.b	$c8,$06,$00,$66,$20
	dc.b	$c8,$06,$00,$60,$10
	dc.b	$d0,$05,$00,$70,$00
	dc.b	$d0,$05,$00,$6c,$f0
	dc.b	$e0,$05,$00,$78,$20
	dc.b	$e0,$05,$00,$74,$10
	dc.b	$e0,$05,$00,$80,$00
	dc.b	$e0,$05,$00,$7c,$f0
	dc.b	$d8,$06,$00,$84,$e0
	dc.b	$d8,$06,$00,$8a,$d0
	dc.b	$f0,$05,$00,$94,$20
	dc.b	$f0,$05,$00,$90,$10
	dc.b	$f0,$05,$00,$a0,$00
	dc.b	$f0,$05,$00,$9c,$f0
	dc.b	$f0,$05,$00,$a4,$e0
	dc.b	$f0,$05,$00,$a8,$d0
	dc.b	$00,$05,$00,$94,$20
	dc.b	$00,$05,$00,$94,$10
	dc.b	$00,$05,$00,$ac,$00
	dc.b	$00,$05,$00,$b0,$f0
	dc.b	$00,$05,$00,$b0,$e0
	dc.b	$00,$05,$00,$b8,$d0
	dc.b	$10,$05,$00,$b0,$20
	dc.b	$10,$05,$00,$b0,$10
	dc.b	$10,$05,$00,$bc,$00

breaksp3	equ	$
; BREAKE_B         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$19

	dc.b	$c8,$06,$00,$66,$20
	dc.b	$c8,$06,$00,$60,$10
	dc.b	$d0,$05,$00,$70,$00
	dc.b	$d0,$05,$00,$6c,$f0
	dc.b	$e0,$05,$00,$78,$20
	dc.b	$e0,$05,$00,$74,$10
	dc.b	$e0,$05,$00,$80,$00
	dc.b	$e0,$05,$00,$7c,$f0
	dc.b	$d8,$06,$00,$84,$e0
	dc.b	$d8,$06,$00,$c0,$d0
	dc.b	$f0,$05,$00,$94,$20
	dc.b	$f0,$05,$00,$90,$10
	dc.b	$f0,$05,$00,$a0,$00
	dc.b	$f0,$05,$00,$9c,$f0
	dc.b	$f0,$05,$00,$a4,$e0
	dc.b	$f0,$05,$00,$c6,$d0
	dc.b	$00,$05,$00,$94,$20
	dc.b	$00,$05,$00,$94,$10
	dc.b	$00,$05,$00,$ac,$00
	dc.b	$00,$05,$00,$b0,$f0
	dc.b	$00,$05,$00,$b0,$e0
	dc.b	$00,$05,$00,$bc,$d0
	dc.b	$10,$05,$00,$b0,$20
	dc.b	$10,$05,$00,$b0,$10
	dc.b	$10,$05,$00,$bc,$00
					@
;------------------------------------------------------------------------------
break1pat:
	dc.w	break1sp0-break1pat
	dc.w	break1sp1-break1pat
	dc.w	break1sp2-break1pat
	dc.w	break1sp3-break1pat

break1sp0	equ	$
; break1E_A         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$10

	dc.b	$c8,$0e,$00,$57,$10
	dc.b	$d0,$0d,$00,$63,$f0
	dc.b	$e0,$0d,$00,$6b,$10
	dc.b	$e0,$0d,$00,$73,$f0
	dc.b	$d8,$06,$00,$7b,$e0
	dc.b	$d8,$06,$00,$81,$d0
	dc.b	$f0,$0d,$00,$87,$10
	dc.b	$f0,$0d,$00,$8f,$f0
	dc.b	$f0,$05,$00,$97,$e0
	dc.b	$f0,$05,$00,$9b,$d0
	dc.b	$00,$0d,$00,$9f,$10
	dc.b	$00,$05,$00,$a7,$00
	dc.b	$00,$0d,$00,$ab,$e0
	dc.b	$00,$05,$00,$b3,$d0
	dc.b	$10,$0d,$00,$ab,$10
	dc.b	$10,$05,$00,$b7,$00

break1sp1	equ	$
; break1E_B         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$10

	dc.b	$c8,$0e,$00,$57,$10
	dc.b	$d0,$0d,$00,$63,$f0
	dc.b	$e0,$0d,$00,$6b,$10
	dc.b	$e0,$0d,$00,$73,$f0
	dc.b	$d8,$06,$00,$7b,$e0
	dc.b	$d8,$06,$00,$bb,$d0
	dc.b	$f0,$0d,$00,$87,$10
	dc.b	$f0,$0d,$00,$8f,$f0
	dc.b	$f0,$05,$00,$97,$e0
	dc.b	$f0,$05,$00,$c1,$d0
	dc.b	$00,$0d,$00,$9f,$10
	dc.b	$00,$05,$00,$a7,$00
	dc.b	$00,$0d,$00,$ab,$e0
	dc.b	$00,$05,$00,$b7,$d0
	dc.b	$10,$0d,$00,$ab,$10
	dc.b	$10,$05,$00,$b7,$00

break1sp2	equ	$
; break1E_A         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$19

	dc.b	$c8,$06,$00,$5d,$20
	dc.b	$c8,$06,$00,$57,$10
	dc.b	$d0,$05,$00,$67,$00
	dc.b	$d0,$05,$00,$63,$f0
	dc.b	$e0,$05,$00,$6f,$20
	dc.b	$e0,$05,$00,$6b,$10
	dc.b	$e0,$05,$00,$77,$00
	dc.b	$e0,$05,$00,$73,$f0
	dc.b	$d8,$06,$00,$7b,$e0
	dc.b	$d8,$06,$00,$81,$d0
	dc.b	$f0,$05,$00,$8b,$20
	dc.b	$f0,$05,$00,$87,$10
	dc.b	$f0,$05,$00,$93,$00
	dc.b	$f0,$05,$00,$8f,$f0
	dc.b	$f0,$05,$00,$97,$e0
	dc.b	$f0,$05,$00,$9b,$d0
	dc.b	$00,$05,$00,$8b,$20
	dc.b	$00,$05,$00,$8b,$10
	dc.b	$00,$05,$00,$a7,$00
	dc.b	$00,$05,$00,$ab,$f0
	dc.b	$00,$05,$00,$ab,$e0
	dc.b	$00,$05,$00,$b3,$d0
	dc.b	$10,$05,$00,$ab,$20
	dc.b	$10,$05,$00,$ab,$10
	dc.b	$10,$05,$00,$b7,$00

break1sp3	equ	$
; break1E_B         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$19

	dc.b	$c8,$06,$00,$5d,$20
	dc.b	$c8,$06,$00,$57,$10
	dc.b	$d0,$05,$00,$67,$00
	dc.b	$d0,$05,$00,$63,$f0
	dc.b	$e0,$05,$00,$6f,$20
	dc.b	$e0,$05,$00,$6b,$10
	dc.b	$e0,$05,$00,$77,$00
	dc.b	$e0,$05,$00,$73,$f0
	dc.b	$d8,$06,$00,$7b,$e0
	dc.b	$d8,$06,$00,$bb,$d0
	dc.b	$f0,$05,$00,$8b,$20
	dc.b	$f0,$05,$00,$87,$10
	dc.b	$f0,$05,$00,$93,$00
	dc.b	$f0,$05,$00,$8f,$f0
	dc.b	$f0,$05,$00,$97,$e0
	dc.b	$f0,$05,$00,$c1,$d0
	dc.b	$00,$05,$00,$8b,$20
	dc.b	$00,$05,$00,$8b,$10
	dc.b	$00,$05,$00,$a7,$00
	dc.b	$00,$05,$00,$ab,$f0
	dc.b	$00,$05,$00,$ab,$e0
	dc.b	$00,$05,$00,$b7,$d0
	dc.b	$10,$05,$00,$ab,$20
	dc.b	$10,$05,$00,$ab,$10
	dc.b	$10,$05,$00,$b7,$00

;------------------------------------------------------------------------------
break2pat:
	dc.w	break2sp0-break2pat	*ÇyÇnÇmÇdÇRóp
	dc.w	break2sp1-break2pat	*ÇyÇnÇmÇdÇRóp
	dc.w	break2sp2-break2pat	*ÇyÇnÇmÇdÇSóp
	dc.w	break2sp3-break2pat	*ÇyÇnÇmÇdÇSóp
*ÇyÇnÇmÇdÇRóp
break2sp0	equ	$
; BLOCK1           ÇgÉTÉCÉY 032 ÇuÉTÉCÉY 016
	dc.b	$04

	dc.b	$f8,$0d,$00,$00,$e0
	dc.b	$08,$0d,$00,$00,$e0
	dc.b	$f8,$0d,$00,$00,$00
	dc.b	$08,$0d,$00,$00,$00

break2sp1	equ	$
; BLOCK1           ÇgÉTÉCÉY 032 ÇuÉTÉCÉY 016
	dc.b	$08

	dc.b	$f8,$05,$00,$00,$e0
	dc.b	$f8,$05,$00,$00,$f0
	dc.b	$f8,$05,$00,$00,$00
	dc.b	$f8,$05,$00,$00,$10
	dc.b	$08,$05,$00,$00,$e0
	dc.b	$08,$05,$00,$00,$f0
	dc.b	$08,$05,$00,$00,$00
	dc.b	$08,$05,$00,$00,$10

*ÇyÇnÇmÇdÇSóp
break2sp2	equ	$
; BLOCK1           ÇgÉTÉCÉY 032 ÇuÉTÉCÉY 016
	dc.b	$04

	dc.b	$f8,$0d,$00,$00,$e0
	dc.b	$08,$0d,$00,$08,$e0
	dc.b	$f8,$0d,$00,$00,$00
	dc.b	$08,$0d,$00,$08,$00

break2sp3	equ	$
; BLOCK1           ÇgÉTÉCÉY 032 ÇuÉTÉCÉY 016
	dc.b	$08

	dc.b	$f8,$05,$00,$00,$e0
	dc.b	$f8,$05,$00,$04,$f0
	dc.b	$f8,$05,$00,$00,$00
	dc.b	$f8,$05,$00,$04,$10
	dc.b	$08,$05,$00,$08,$e0
	dc.b	$08,$05,$00,$0c,$f0
	dc.b	$08,$05,$00,$08,$00
	dc.b	$08,$05,$00,$0c,$10

;------------------------------------------------------------------------------
	end
