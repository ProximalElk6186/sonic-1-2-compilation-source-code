	list off
	include	equ.lib
	include macro.lib
	list on

	.public	ochi
	.extern	frameout,frameout2,speedset2,atariridesub
	.extern	actionsub,actwkchk2,atarichksub

yposi_m		equ	$30
rideoffset	equ	$32
ochiflag	equ	$34
ochiflag2	equ	$35
rideoffset2	equ	$36
ochitimer	equ	$38
actwkadr	equ	$3c

*	globals	on

;------------------------------------------------------------------------------
ochi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ochi_move_tbl(pc,d0.w),d1
	jsr	ochi_move_tbl(pc,d1.w)
ochifoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	bra.w	actionsub
?frameout:
	bra.w	frameout
ochi_move_tbl:
	dc.w	ochiinit-ochi_move_tbl
	dc.w	ochimove-ochi_move_tbl
	dc.w	ochimove2-ochi_move_tbl
	dc.w	ochimove3-ochi_move_tbl
	dc.w	ochimove4-ochi_move_tbl
ochiinittbl:
	dc.b	word*1,$00,0
	dc.b	word*2,$00,1
ochiinittbl2:
	dc.b	word*3,$00,2
	dc.b	word*4,$00,1
ochiinit:
	lea	ochiinittbl,a2
	moveq	#2-1,d1
	move.b	#$90/2,sprvsize(a0)
	cmpi.b	#3,userflag(a0)
	bcs.b	?jump0
	lea	ochiinittbl2,a2
	moveq	#2-1,d1
	move.b	#$70/2,sprvsize(a0)
?jump0:
	movea.l	a0,a1
	bra.b	?jump
?loop:
	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	(a2)+,r_no0(a1)
	move.b	#ochi_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	yposi(a0),d0
	move.w	d0,yposi(a1)
	move.l	#ochipat,patbase(a1)
	move.w	#$c38e,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.w	yposi(a1),yposi_m(a1)
	move.b	userflag(a0),userflag(a1)
	move.b	#$40/2,sprhsize(a1)
	move.b	#4,sprpri(a1)
	move.b	(a2)+,patno(a1)
	move.l	a0,actwkadr(a1)
	dbra	d1,?loop
	move.b	#$20/2,sprhsize(a1)
	move.b	#3,sprpri(a1)
	addq.b	#8,userflag(a1)
	andi.b	#$0f,userflag(a1)
?worknai:
	move.w	#9*16,rideoffset(a0)
*	move.b	#$70/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
ochimove:
	bsr.w	ochikind
	move.w	#($40+22)/2,d1
	move.w	#$90/2,d2
	move.w	#$49,d3
	move.w	xposi(a0),d4
	bra.w	atariridesub
ochimove2:
*tekari
	move.l	actwkadr(a0),a1
	move.w	rideoffset(a1),rideoffset(a0)
	bra.w	ochikind
ochimove3:
	bsr.w	ochikind
	move.w	#($40+22)/2,d1
	move.w	#$70/2,d2
	move.w	#$39,d3
	move.w	xposi(a0),d4
	bra.w	atariridesub
ochimove4:
*tekari
	move.l	actwkadr(a0),a1
	move.w	rideoffset(a1),rideoffset(a0)
	move.w	yposi(a1),yposi_m(a0)
	bra.w	ochikind

ochikind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	ochikindtbl(pc,d0.w),d1
	jmp	ochikindtbl(pc,d1.w)
ochikindtbl:
	dc.w	ochi_n-ochikindtbl		;0
	dc.w	ochi_ud0-ochikindtbl		;1
	dc.w	ochi_ud1-ochikindtbl		;2
	dc.w	ochi_ud2-ochikindtbl		;3
	dc.w	ochi_ud3-ochikindtbl		;4
ochi_n:
	rts
ochi_ud0:
	move.b	sysdirec4,d0
	move.w	#$40,d1
	bra.b	ochi_ud
ochi_ud1:
	move.b	sysdirec4,d0
	move.w	#$40,d1
	neg.w	d0
	add.w	d1,d0
ochi_ud:
	btst.b	#3,userflag(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
	lsr.b	#1,d0
	addi.w	#$20,d0
?jump:
	bra.w	ochi_sub

ochi_ud2:
*乗ったら少し降りる
	btst.b	#3,userflag(a0)
	beq.b	?jump
	move.b	sysdirec4,d0
	subi.w	#$10,d0
	bra.w	ochi_sub
?jump:
	btst.b	#cd_rideon,cddat(a0)
	bne.b	?rideon
	bclr.b	#0,ochiflag(a0)
	bra.b	?jump2
?rideon:
	tst.b	ochiflag(a0)
	bne.b	?jump2
	move.b	#1,ochiflag(a0)
	bset.b	#0,ochiflag2(a0)
	beq.b	?jump2
	bset.b	#7,ochiflag(a0)
	move.w	#16,rideoffset2(a0)
	move.b	#10,ochitimer(a0)
	cmpi.w	#4*16,rideoffset(a0)
	bne.b	?jump2
	move.w	#4*16,rideoffset2(a0)
?jump2:
	tst.b	ochiflag(a0)
	bpl.b	?end
	tst.b	ochitimer(a0)
	beq.b	?jump3
	subq.b	#1,ochitimer(a0)
	bne.b	?end
?jump3:
	tst.w	rideoffset(a0)
	beq.b	?jump4
	subq.w	#1,rideoffset(a0)
	subq.w	#1,rideoffset2(a0)
	bne.b	?end
?jump4:
	bclr.b	#7,ochiflag(a0)
?end:
	move.w	rideoffset(a0),d0
	bra.b	ochi_sub
ochi_ud3:
	btst.b	#3,userflag(a0)
	beq.b	?jump
	move.b	sysdirec4,d0
	subi.w	#$10,d0
	bra.b	ochi_sub
?jump:
	tst.b	ochiflag(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#4,d0
	tst.b	(a2,d0.w)
	beq.b	?end
	move.b	#1,ochiflag(a0)
?jump2:
	tst.w	rideoffset(a0)
	beq.b	?end
	subq.w	#2,rideoffset(a0)
?end:
	move.w	rideoffset(a0),d0
*	bra.b	ochi_sub
ochi_sub:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
	rts

;------------------------------------------------------------------------------
ochipat:
	dc.w	ochisp0-ochipat
	dc.w	ochisp1-ochipat
	dc.w	ochisp2-ochipat

ochisp0	equ	$
; OCHI_1           Ｈサイズ 032 Ｖサイズ 008
	dc.b	$0c

	dc.b	$b8,$0c,$00,$00,$e0
	dc.b	$b8,$0c,$08,$00,$00
	dc.b	$c0,$0f,$00,$04,$e0
	dc.b	$c0,$0f,$08,$04,$00
	dc.b	$e0,$0f,$00,$04,$e0
	dc.b	$e0,$0f,$08,$04,$00
	dc.b	$00,$0f,$00,$04,$e0
	dc.b	$00,$0f,$08,$04,$00
	dc.b	$20,$0f,$00,$04,$e0
	dc.b	$20,$0f,$08,$04,$00
	dc.b	$40,$0c,$10,$00,$e0
	dc.b	$40,$0c,$18,$00,$00

ochisp1	equ	$
; TERI             Ｈサイズ 016 Ｖサイズ 024
	dc.b	$02

	dc.b	$08,$06,$00,$14,$f0
	dc.b	$00,$06,$00,$14,$00

ochisp2	equ	$
; OCHI_1           Ｈサイズ 032 Ｖサイズ 008
	dc.b	$0a

	dc.b	$c8,$0c,$00,$00,$e0
	dc.b	$c8,$0c,$08,$00,$00
	dc.b	$d0,$0f,$00,$04,$e0
	dc.b	$d0,$0f,$08,$04,$00
	dc.b	$f0,$0f,$00,$04,$e0
	dc.b	$f0,$0f,$08,$04,$00
	dc.b	$10,$0f,$00,$04,$e0
	dc.b	$10,$0f,$08,$04,$00
	dc.b	$30,$0c,$10,$00,$e0
	dc.b	$30,$0c,$18,$00,$00

;------------------------------------------------------------------------------
	end
