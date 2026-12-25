	list off
	include	equ.lib
	include macro.lib
	list on

	.public	hashi,rideonchk,ridechk,rideonchk_t,rideonchk_h,hashipat
	.public	rideonset,rideonchk2,ridechk2
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk,jumpcolsub

yposi_m		equ	$3c
rideon_time	equ	$3e
rideon_no	equ	$3f
hashisuu	equ	userflag

rideactwkno	equ	$3d		;1: ride action work no

*	globals	on

;------------------------------------------------------------------------------
hashi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	hashi_move_tbl(pc,d0.w),d1
	jmp	hashi_move_tbl(pc,d1.w)
hashi_move_tbl:
	dc.w	hashiinit-hashi_move_tbl
	dc.w	hashimove-hashi_move_tbl
	dc.w	hashiride-hashi_move_tbl
	dc.w	hashidie-hashi_move_tbl
	dc.w	hashierase-hashi_move_tbl
	dc.w	hashimove2-hashi_move_tbl
hashiinit:
	addq.b	#word,r_no0(a0)
	move.l	#hashipat,patbase(a0)
	move.w	#$438e,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$100/2,sprhsize(a0)
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	move.b	actno(a0),d4
	lea	hashisuu(a0),a2
	moveq	#0,d1
	move.b	(a2),d1
	move.b	#0,(a2)+
	move.w	d1,d0
	lsr.w	#1,d0
	lsl.w	#4,d0
	sub.w	d0,d3
	subq.b	#2,d1
	bcs.b	?end
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.b	#1,hashisuu(a0)
	cmp.w	xposi(a0),d3
	bne.b	?jump
	addi.w	#$10,d3
	move.w	d2,yposi(a0)
	move.w	d2,yposi_m(a0)
	move.w	a0,d5
	subi.w	#actwk.and.$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
	addq.b	#1,hashisuu(a0)
?jump:
	move.w	a1,d5
	subi.w	#actwk.and.$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
	move.b	#word*5,r_no0(a1)
	move.b	d4,actno(a1)
	move.w	d2,yposi(a1)
	move.w	d2,yposi_m(a1)
	move.w	d3,xposi(a1)
	move.l	#hashipat,patbase(a1)
	move.w	#$438e,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
	addi.w	#$10,d3
	dbra	d1,?loop
?end:
?worknai:
hashimove:
	bsr.b	?sub
	tst.b	rideon_time(a0)
	beq.b	?jump2
	subq.b	#4,rideon_time(a0)
	bsr.w	hashiposiset
?jump2:
	bsr.w	actionsub
	bra.w	hashifoutchk
?sub:
	moveq	#0,d1
	move.b	hashisuu(a0),d1
	lsl.w	#3,d1
	move.w	d1,d2
	addq.w	#8,d1
	add.w	d2,d2
rideonchk2:
	lea	playerwk,a1
	tst.w	yspeed(a1)
	bmi.w	rideonchkend
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	rideonchkend
	cmp.w	d2,d0
	bcc.w	rideonchkend
	bra.b	rideonchk1
rideonchk:
	lea	playerwk,a1
	tst.w	yspeed(a1)
	bmi.w	rideonchkend
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	rideonchkend
	add.w	d1,d1
	cmp.w	d1,d0
	bcc.w	rideonchkend
rideonchk1:
	move.w	yposi(a0),d0
	subq.w	#8,d0
rideonchk3:
	move.w	yposi(a1),d2
	move.b	sprvs(a1),d1
	ext.w	d1
	add.w	d2,d1
	addq.w	#4,d1
	sub.w	d1,d0
	bhi.w	rideonchkend
	cmpi.w	#-$10,d0
	bcs.w	rideonchkend
	tst.b	playerflag
	bmi.w	rideonchkend
	cmpi.b	#word*3,r_no0(a1)
	bcc.w	rideonchkend
	add.w	d0,d2
	addq.w	#4-1,d2
	move.w	d2,yposi(a1)
	addq.b	#word,r_no0(a0)
rideonset:
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump
	moveq	#0,d0
	move.b	rideactwkno(a1),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a2
	bclr.b	#cd_rideon,cddat(a2)
	clr.b	r_no1(a2)
	cmpi.b	#word*2,r_no0(a2)
	bne.b	?jump
	subq.b	#word,r_no0(a2)
?jump:
	move.w	a0,d0
	subi.w	#actwk.and.$ffff,d0
	lsr.w	#6,d0
	andi.w	#$007f,d0
	move.b	d0,rideactwkno(a1)
	move.b	#0,direc(a1)
	move.w	#0,yspeed(a1)
*n1/24	asr.w	xspeed(a1)
*4/23	move.w	xspeed(a1),d0
*4/23	asr.w	#2,d0
*4/23	sub.w	d0,xspeed(a1)
	move.w	xspeed(a1),mspeed(a1)
	btst.b	#cd_jump,cddat(a1)
	beq.b	?jump2
	movea.l	a0,-(sp)
	movea.l	a1,a0
	jsr	jumpcolsub
	movea.l	(sp)+,a0
?jump2:
	bset.b	#cd_rideon,cddat(a1)
	bset.b	#cd_rideon,cddat(a0)
rideonchkend:
	rts

rideonchk_t:
	lea	playerwk,a1
	tst.w	yspeed(a1)
	bmi.w	rideonchkend
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	rideonchkend
	add.w	d1,d1
	cmp.w	d1,d0
	bcc.b	rideonchkend
	btst.b	#af_lrrev,actflg(a0)
	beq.b	?jump
	not.w	d0
	add.w	d1,d0
?jump:
	lsr.w	#1,d0
	moveq	#0,d3
	move.b	(a2,d0.w),d3
	move.w	yposi(a0),d0
	sub.w	d3,d0
	bra.w	rideonchk3

rideonchk_h:
	lea	playerwk,a1
	tst.w	yspeed(a1)
	bmi.w	rideonchkend
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	rideonchkend
	add.w	d1,d1
	cmp.w	d1,d0
	bcc.w	rideonchkend
	move.w	yposi(a0),d0
	sub.w	d3,d0
	bra.w	rideonchk3

hashiride:
	bsr.b	?sub
	bsr.w	actionsub
	bra.w	hashifoutchk
?sub:
	moveq	#0,d1
	move.b	hashisuu(a0),d1
	lsl.w	#3,d1
	move.w	d1,d2
	addq.w	#8,d1
	bsr.b	ridechk2
	bcc.b	?end
	lsr.w	#4,d0
	move.b	d0,rideon_no(a0)
	move.b	rideon_time(a0),d0
	cmpi.b	#$40,d0
	beq.b	?jump2
	addq.b	#4,rideon_time(a0)
?jump2:
	bsr.w	hashiposiset
	bsr.w	hashirideplayset
?end:
	rts

ridechk:
	move.w	d1,d2
ridechk2:
	add.w	d2,d2
	lea	playerwk,a1
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	?jump
	cmp.w	d2,d0
	bcs.b	?end
?jump:
	bclr.b	#cd_rideon,cddat(a1)
*	subq.b	#word,r_no0(a0)
	move.b	#word,r_no0(a0)
	bclr.b	#cd_rideon,cddat(a0)
?end:
	rts

hashirideplayset:
	moveq	#0,d0
	move.b	rideon_no(a0),d0
	move.b	hashisuu+1(a0,d0.w),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a2
	lea	playerwk,a1
	move.w	yposi(a2),d0
	subq.w	#8,d0
	moveq	#0,d1
	move.b	sprvs(a1),d1
	sub.w	d1,d0
	move.w	d0,yposi(a1)
	rts

hashiposiset:
	move.b	rideon_time(a0),d0
	bsr.w	sinset
	move.w	d0,d4
	lea	hashitbl2,a4
	moveq	#0,d0
	move.b	hashisuu(a0),d0
	lsl.w	#4,d0
	moveq	#0,d3
	move.b	rideon_no(a0),d3
	move.w	d3,d2
	add.w	d0,d3
	moveq	#0,d5
	lea	hashitbl,a5
	move.b	(a5,d3.w),d5
	andi.w	#$0f,d3
	lsl.w	#4,d3
	lea	(a4,d3.w),a3
	lea	hashisuu+1(a0),a2
?loop:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a1
	moveq	#0,d0
	move.b	(a3)+,d0
	addq.w	#1,d0
	mulu	d5,d0
	mulu	d4,d0
	swap	d0
	add.w	yposi_m(a1),d0
	move.w	d0,yposi(a1)
	dbra	d2,?loop

	moveq	#0,d0
	move.b	hashisuu(a0),d0
	moveq	#0,d3
	move.b	rideon_no(a0),d3
	addq.b	#1,d3
	sub.b	d0,d3
	neg.b	d3
	bmi.b	?end
	move.w	d3,d2
	lsl.w	#4,d3
	lea	(a4,d3.w),a3
	adda.w	d2,a3
	subq.w	#1,d2
	bcs.b	?end
?loop2:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a1
	moveq	#0,d0
	move.b	-(a3),d0
	addq.w	#1,d0
	mulu	d5,d0
	mulu	d4,d0
	swap	d0
	add.w	yposi_m(a1),d0
	move.w	d0,yposi(a1)
	dbra	d2,?loop2
?end:
	rts
hashitbl:
	dc.b	00,00,00,00,00,00,00,00,00,00,00,00,00,00,00,00
	dc.b	02,00,00,00,00,00,00,00,00,00,00,00,00,00,00,00
	dc.b	02,02,00,00,00,00,00,00,00,00,00,00,00,00,00,00
	dc.b	02,04,02,00,00,00,00,00,00,00,00,00,00,00,00,00

	dc.b	02,04,04,02,00,00,00,00,00,00,00,00,00,00,00,00
	dc.b	02,04,06,04,02,00,00,00,00,00,00,00,00,00,00,00
	dc.b	02,04,06,06,04,02,00,00,00,00,00,00,00,00,00,00
	dc.b	02,04,06,08,06,04,02,00,00,00,00,00,00,00,00,00

	dc.b	02,04,06,08,08,06,04,02,00,00,00,00,00,00,00,00
	dc.b	02,04,06,08,10,08,06,04,02,00,00,00,00,00,00,00
	dc.b	02,04,06,08,10,10,08,06,04,02,00,00,00,00,00,00
	dc.b	02,04,06,08,10,12,10,08,06,04,02,00,00,00,00,00

	dc.b	02,04,06,08,10,12,12,10,08,06,04,02,00,00,00,00
	dc.b	02,04,06,08,10,12,14,12,10,08,06,04,02,00,00,00
	dc.b	02,04,06,08,10,12,14,14,12,10,08,06,04,02,00,00
	dc.b	02,04,06,08,10,12,14,16,14,12,10,08,06,04,02,00

	dc.b	02,04,06,08,10,12,14,16,16,14,12,10,08,06,04,02
hashitbl2:
	dc.b	$ff,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$B5,$ff,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$7E,$DB,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$61,$B5,$EC,$ff,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$4A,$93,$CD,$F3,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$3E,$7E,$B0,$DB,$F6,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$38,$6D,$9D,$C5,$E4,$F8,$FF,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$31,$61,$8E,$B5,$D4,$EC,$FB,$ff,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$2B,$56,$7E,$A2,$C1,$DB,$EE,$FB,$FF,$00,$00,$00,$00,$00,$00,$00
	dc.b	$25,$4A,$73,$93,$B0,$CD,$E1,$F3,$FC,$FF,$00,$00,$00,$00,$00,$00
	dc.b	$1F,$44,$67,$88,$A7,$BD,$D4,$E7,$F4,$FD,$FF,$00,$00,$00,$00,$00
	dc.b	$1F,$3E,$5C,$7E,$98,$B0,$C9,$DB,$EA,$F6,$FD,$FF,$00,$00,$00,$00
	dc.b	$19,$38,$56,$73,$8E,$A7,$BD,$D1,$E1,$EE,$F8,$FE,$FF,$00,$00,$00
	dc.b	$19,$38,$50,$6D,$83,$9D,$B0,$C5,$D8,$E4,$F1,$F8,$FE,$FF,$00,$00
	dc.b	$19,$31,$4A,$67,$7E,$93,$A7,$BD,$CD,$DB,$E7,$F3,$F9,$FE,$FF,$00
	dc.b	$19,$31,$4A,$61,$78,$8E,$A2,$B5,$C5,$D4,$E1,$EC,$F4,$FB,$FE,$ff

hashifoutchk:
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
	lea	hashisuu(a0),a2
	move.b	(a2)+,d2
	subq.b	#1,d2
	bcs.b	?end
?loop:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a1
	cmp.w	a0,d0
	beq.b	?jump
	bsr.w	frameout2
?jump:
	dbra	d2,?loop
?end:
	bsr.w	frameout
	rts

hashidie:
hashierase:
	bsr.w	frameout
	rts
hashimove2:
	bsr.w	actionsub
	rts
;------------------------------------------------------------------------------
hashipat:
	dc.w	hashisp-hashipat
	dc.w	hashisp2-hashipat
	dc.w	hashisp3-hashipat

hashisp	equ	$
; HASHI_A          Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

hashisp2	equ	$
; HASHI_B          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$04,$00,$04,$f0
	dc.b	$00,$0c,$00,$06,$f0

hashisp3	equ	$
; HASHI_C          Ｈサイズ 016 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$04,$00,$08,$f8

;------------------------------------------------------------------------------
	end

	comment				@
ridespeedset:
	lea	playerwk,a1
	move.l	xposi(a0),d3
	move.l	d3,d1
	swap	d1
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d3,xposi(a0)
	swap	d3
	sub.w	d1,d3
	add.w	d3,xposi(a1)
	move.l	yposi(a0),d2
	move.l	d2,d1
	swap	d1
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.l	d2,yposi(a0)
	swap	d2
	sub.w	d1,d2
	add.w	d2,yposi(a1)
	rts

haship:
	lea	$ff0000,a2
	lea	$ff0200,a3
	moveq	#1,d3
	moveq	#16-1,d1
?loop:
	move.l	#$00004000,d0
	divu	d3,d0
	move.w	d0,d4
	moveq	#16-1,d2
?loop2:
	movem.l	d0-d1,-(sp)
	lsr.w	#8,d0
	move.w	d0,(a2)+
	bsr.w	sinset
	move.w	d0,(a3)+
	movem.l	(sp)+,d0-d1
	add.w	d4,d0
	dbra	d2,?loop2
	addq.b	#1,d3
	dbra	d1,?loop

?jump:
	nop
	bra	?jump
	rts



	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	sprvs(a0),d0
	addq.w	#8,d0
	moveq	#0,d1
	move.b	hashisuu(a0),d1
	lsl.w	#4,d1
	cmp.w	d1,d0			*#8*2,d0
	bcc.b	?end
	move.l	yposi(a1),d2
	move.w	yspeed(a1),d1
	add.w	#$0038,d1
	ext.l	d1
	asl.l	#8,d1
	add.l	d1,d2
	swap	d2
	moveq	#0,d1
	move.b	sprvs(a1),d1
	move.w	yposi(a0),d0
	sub.w	d1,d0
	subq.w	#8,d0
	sub.w	d2,d0
	bhi.b	?end
	cmpi.w	#-$10,d0
	bcs.b	?end
	tst.w	yspeed(a1)
	bmi.b	?end
	add.w	d0,d2
	move.w	d2,yposi(a1)
	move.b	#0,direc(a1)
	move.w	#0,yspeed(a1)
	move.w	xspeed(a1),mspeed(a1)
	btst.b	#cd_jump,cddat(a1)
	beq.b	?jump3
	movea.l	a0,-(sp)
	movea.l	a1,a0
	jsr	jumpcolsub
	movea.l	(sp)+,a0
?jump3:
	bset.b	#cd_rideon,cddat(a1)

	move.w	#$0000,xspeed(a0)
	move.w	#$0000,rideon_time(a0)
	addq.b	#word,r_no0(a0)
?end:
	rts

	lea	playerwk,a1
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	sprvs(a0),d0
	addq.w	#8,d0
	moveq	#0,d1
	move.b	hashisuu(a0),d1
	lsl.w	#4,d1
	cmp.w	d1,d0
	bcc.b	?jump
	lsr.w	#4,d0
	move.b	d0,rideon_no(a0)
	move.b	rideon_time(a0),d0
	cmpi.b	#$40,d0
	beq.b	?jump2
	addq.b	#4,rideon_time(a0)
?jump2:
	bsr.w	hashiposiset
	bsr.w	hashirideplayset
	rts
?jump:
	bclr.b	#cd_rideon,cddat(a1)
	subq.b	#word,r_no0(a0)
?end:
	rts

					@

