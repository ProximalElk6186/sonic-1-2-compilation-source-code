;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	hashi,hashi08pat,hashi00pat
	xref	frameout,frameout2,speedset2,sinset,rideonchk2
	xref	actionsub,actwkchk2,dualmodesub,actionsub3

yposi_m		equ	$3c
rideon_time	equ	$3e
rideon_no	equ	$3f
rideon_no2	equ	$3b
hashisuu	equ	userflag

hashi_actwk	equ	$30
hashi_actwk2	equ	$34

*	globals	on

;------------------------------------------------------------------------------
hashi:
	btst.b	#af_manyspr,actflg(a0)
	bne.w	?jump
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	hashi_move_tbl(pc,d0.w),d1
	jmp	hashi_move_tbl(pc,d1.w)
?jump:
	move.w	#$300/2,d0
	bra.w	actionsub3
hashi_move_tbl:
	dc.w	hashiinit-hashi_move_tbl
	dc.w	hashimove-hashi_move_tbl
	dc.w	hashimove2-hashi_move_tbl
	dc.w	hashimove3-hashi_move_tbl
hashiinit:
	addq.b	#word,r_no0(a0)
	move.l	#hashi00pat,patbase(a0)
	move.w	#$43b6,sproffset(a0)
	move.b	#3,sprpri(a0)
	cmpi.b	#$08,stageno		;hidden palace
	bne.b	?jump0
	addq.b	#word*2,r_no0(a0)
	move.l	#hashi08pat,patbase(a0)
	move.w	#$6300,sproffset(a0)
?jump0:
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
*	move.b	#3,sprpri(a0)
	move.b	#$100/2,sprhsize(a0)
	move.w	yposi(a0),d2
	move.w	d2,yposi_m(a0)
	move.w	xposi(a0),d3
	lea	hashisuu(a0),a2
	moveq	#0,d1
	move.b	(a2),d1
	move.w	d1,d0
	lsr.w	#1,d0
	lsl.w	#4,d0
	sub.w	d0,d3
*	subq.b	#1,d1
*	bcs.b	?end
	swap	d1
	move.w	#8,d1
	bsr.b	hashiinitsub
	move.w	sprpositbl+4*6(a1),d0
	subq.w	#8,d0
	move.w	d0,xposi(a1)
	move.l	a1,hashi_actwk(a0)
	swap	d1
	subq.w	#8,d1
	bls.b	?end
	move.w	d1,d4
	bsr.b	hashiinitsub
	move.l	a1,hashi_actwk2(a0)
	move.w	d4,d0
	add.w	d0,d0
	add.w	d4,d0
	move.w	sprpositbl(a1,d0.w),d0
	subq.w	#8,d0
	move.w	d0,xposi(a1)
?end:
	bra.b	hashimove
hashiinitsub:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	actflg(a0),actflg(a1)
	bset.b	#af_manyspr,actflg(a1)
	move.b	#$80/2,sprhsize_ms(a1)

	move.b	d1,manysprcnt(a1)
	subq.b	#1,d1
	lea	sprpositbl(a1),a2
?loop:
	move.w	d3,(a2)+
	move.w	d2,(a2)+
	move.w	#0,(a2)+
	addi.w	#$10,d3
	dbra	d1,?loop
?worknai:
	rts
hashimove:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	bne.b	?rideon
	tst.b	rideon_time(a0)
	beq.b	?jump4
	subq.b	#4,rideon_time(a0)
	bra.b	?jump3
?rideon:
	andi.b	#$10,d0
	beq.b	?jump2
	move.b	rideon_no(a0),d0
	sub.b	rideon_no2(a0),d0
	beq.b	?jump2
	bcc.b	?jump
	addq.b	#1,rideon_no(a0)
	bra.b	?jump2
?jump:
	subq.b	#1,rideon_no(a0)
?jump2:
	cmpi.b	#$40,rideon_time(a0)
	beq.b	?jump3
	addq.b	#4,rideon_time(a0)
?jump3:
	bsr.w	hashiposiset
?jump4:
	moveq	#0,d1
	move.b	hashisuu(a0),d1
	lsl.w	#3,d1
	move.w	d1,d2
	addq.w	#8,d1
	add.w	d2,d2
	moveq	#8,d3
	move.w	xposi(a0),d4
	bsr.w	hashiridechksub
hashifoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	rts
?frameoutd:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	rts
*	bra.w	actionsub
?frameout:
	movea.l	hashi_actwk(a0),a1
	bsr.w	frameout2
	cmpi.b	#8,hashisuu(a0)
	bls.b	?end
	movea.l	hashi_actwk2(a0),a1
	bsr.w	frameout2
?end:
	bra.w	frameout

hashimove2:
	bra.w	actionsub

hashimove3:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	bne.b	?rideon
	tst.b	rideon_time(a0)
	beq.b	?jump4
	subq.b	#4,rideon_time(a0)
	bra.b	?jump3
?rideon:
	andi.b	#$10,d0
	beq.b	?jump2
	move.b	rideon_no(a0),d0
	sub.b	rideon_no2(a0),d0
	beq.b	?jump2
	bcc.b	?jump
	addq.b	#1,rideon_no(a0)
	bra.b	?jump2
?jump:
	subq.b	#1,rideon_no(a0)
?jump2:
	cmpi.b	#$40,rideon_time(a0)
	beq.b	?jump3
	addq.b	#4,rideon_time(a0)
?jump3:
	bsr.w	hashiposiset
?jump4:
	moveq	#0,d1
	move.b	hashisuu(a0),d1
	lsl.w	#3,d1
	move.w	d1,d2
	addq.w	#8,d1
	add.w	d2,d2
	moveq	#8,d3
	move.w	xposi(a0),d4
	bsr.w	hashiridechksub
	bsr.w	hashiflash
	bra.w	hashifoutchk

;------------------------------------------------------------------------------
hashiridechksub:
; d1 = x length
; d2 = x length
; d3 = y offset
; d4 = xposi
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	moveq	#rideon_no2,d5
	movem.l	d1-d4,-(sp)
	bsr.b	?sub
	movem.l	(sp)+,d1-d4
	lea	playerwk,a1
	subq.b	#1,d6
	moveq	#rideon_no,d5
?sub:
	btst.b	d6,cddat(a0)
	beq.b	?jump3
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump
	moveq	#0,d0
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	?jump
	cmp.w	d2,d0
	bcs.b	?jump2
?jump:
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	d6,cddat(a0)
?end:
	moveq	#0,d4
	rts
?jump2:
	lsr.w	#4,d0
	move.b	d0,(a0,d5.w)

	movea.l	hashi_actwk(a0),a2
	cmpi.w	#8,d0
	bcs.b	?jump22
	movea.l	hashi_actwk2(a0),a2
	subi.w	#8,d0
?jump22:
	add.w	d0,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	move.w	sprpositbl+2(a2,d0.w),d0

	subq.w	#8,d0
	moveq	#0,d1
	move.b	sprvs(a1),d1
	sub.w	d1,d0
	move.w	d0,yposi(a1)
	moveq	#0,d4
	rts
?jump3:
	move.w	d1,-(sp)
	jsr	rideonchk2	;@@@	bsr.w	rideonchk2
	move.w	(sp)+,d1
	btst.b	d6,cddat(a0)
	beq.b	?jump4
	moveq	#0,d0
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	lsr.w	#4,d0
	move.b	d0,(a0,d5.w)
?jump4:
	rts

;------------------------------------------------------------------------------
hashiflash:
	moveq	#0,d0
	tst.w	playerwk+xspeed
	bne.b	?jmp
	move.b	systemtimer+3,d0
	andi.w	#$001c,d0
	lsr.w	#1,d0
?jmp:
	moveq	#0,d2
	move.b	?tbl+1(pc,d0.w),d2
	swap	d2
	move.b	?tbl(pc,d0.w),d2
	moveq	#0,d0
	tst.w	playerwk2+xspeed
	bne.b	?jmp1
	move.b	systemtimer+3,d0
	andi.w	#$001c,d0
	lsr.w	#1,d0
?jmp1:
	moveq	#0,d6
	move.b	?tbl+1(pc,d0.w),d6
	swap	d6
	move.b	?tbl(pc,d0.w),d6
	bra.b	?jmp2
?tbl:
	dc.b	1,2,1,2,1,2,1,2,0,1,0,0,0,0,0,1
?jmp2:
	moveq	#-2,d3
	moveq	#-2,d4
	move.b	cddat(a0),d0
	andi.b	#$08,d0
	beq.b	?jump00
	move.b	rideon_no(a0),d3
?jump00:
	move.b	cddat(a0),d0
	andi.b	#$10,d0
	beq.b	?jump0
	move.b	rideon_no2(a0),d4
?jump0:
	movea.l	hashi_actwk(a0),a1
	lea	actwide+5(a1),a2
	lea	sprpositbl+5(a1),a1

	moveq	#0,d1
	move.b	hashisuu(a0),d1
	subq.b	#1,d1
	moveq	#0,d5
?loop:
	moveq	#0,d0
	subq	#1,d3
	cmp.b	d3,d5
	bne.b	?jump
	move.w	d2,d0
?jump:
	addq	#2,d3
	cmp.b	d3,d5
	bne.b	?jump2
	move.w	d2,d0
?jump2:
	subq	#1,d3

	subq	#1,d4
	cmp.b	d4,d5
	bne.b	?jump3
	move.w	d6,d0
?jump3:
	addq	#2,d4
	cmp.b	d4,d5
	bne.b	?jump4
	move.w	d6,d0
?jump4:
	subq	#1,d4

	cmp.b	d3,d5
	bne.b	?jump5
	swap	d2
	move.w	d2,d0
	swap	d2
?jump5:
	cmp.b	d4,d5
	bne.b	?jump6
	swap	d6
	move.w	d6,d0
	swap	d6
?jump6:
	move.b	d0,(a1)			;patno
	addq.w	#1,d5
	addq.w	#6,a1
	cmp.w	a2,a1
	bne.b	?jump7
	movea.l	hashi_actwk2(a0),a1
	lea	sprpositbl+5(a1),a1
?jump7:
	dbra	d1,?loop
	rts

;------------------------------------------------------------------------------
hashiposiset:
	move.b	rideon_time(a0),d0
	jsr	sinset	;@@@	bsr.w	sinset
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
	lea	hashitbl-16*8,a5
	move.b	(a5,d3.w),d5
	andi.w	#$0f,d3
	lsl.w	#4,d3
	lea	(a4,d3.w),a3

	movea.l	hashi_actwk(a0),a1
	lea	actwide+2(a1),a2
	lea	sprpositbl+2(a1),a1
?loop:
	moveq	#0,d0
	move.b	(a3)+,d0
	addq.w	#1,d0
	mulu	d5,d0
	mulu	d4,d0
	swap	d0
	add.w	yposi_m(a0),d0
	move.w	d0,(a1)
	addq.w	#6,a1
	cmp.w	a2,a1
	bne.b	?jump
	movea.l	hashi_actwk2(a0),a1
	lea	sprpositbl+2(a1),a1
?jump:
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
	move.b	-(a3),d0
	addq.w	#1,d0
	mulu	d5,d0
	mulu	d4,d0
	swap	d0
	add.w	yposi_m(a0),d0
	move.w	d0,(a1)
	addq.w	#6,a1
	cmp.w	a2,a1
	bne.b	?jump2
	movea.l	hashi_actwk2(a0),a1
	lea	sprpositbl+2(a1),a1
?jump2:
	dbra	d2,?loop2
?end:
	rts
hashitbl:
*	dc.b	00,00,00,00,00,00,00,00,00,00,00,00,00,00,00,00
*	dc.b	02,00,00,00,00,00,00,00,00,00,00,00,00,00,00,00
*	dc.b	02,02,00,00,00,00,00,00,00,00,00,00,00,00,00,00
*	dc.b	02,04,02,00,00,00,00,00,00,00,00,00,00,00,00,00

*	dc.b	02,04,04,02,00,00,00,00,00,00,00,00,00,00,00,00
*	dc.b	02,04,06,04,02,00,00,00,00,00,00,00,00,00,00,00
*	dc.b	02,04,06,06,04,02,00,00,00,00,00,00,00,00,00,00
*	dc.b	02,04,06,08,06,04,02,00,00,00,00,00,00,00,00,00

	dc.b	02,04,06,08,08,06,04,02,00,00,00,00,00,00,00,00
	dc.b	02,04,06,08,10,08,06,04,02,00,00,00,00,00,00,00
	dc.b	02,04,06,08,10,10,08,06,04,02,00,00,00,00,00,00
	dc.b	02,04,06,08,10,12,10,08,06,04,02,00,00,00,00,00

	dc.b	02,04,06,08,10,12,12,10,08,06,04,02,00,00,00,00
	dc.b	02,04,06,08,10,12,14,12,10,08,06,04,02,00,00,00
	dc.b	02,04,06,08,10,12,14,14,12,10,08,06,04,02,00,00
	dc.b	02,04,06,08,10,12,14,16,14,12,10,08,06,04,02,00

	dc.b	02,04,06,08,10,12,14,16,16,14,12,10,08,06,04,02
;;;	even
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
;;;	even
;------------------------------------------------------------------------------
hashi08pat:
	dc.w	hashi08sp00-hashi08pat
	dc.w	hashi08sp01-hashi08pat
	dc.w	hashi08sp02-hashi08pat
	dc.w	hashi08sp03-hashi08pat
	dc.w	hashi08sp04-hashi08pat
	dc.w	hashi08sp05-hashi08pat

hashi08sp00:
; BALL_1           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

hashi08sp01:
; BALL_2           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

hashi08sp02:
; BALL_3           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0008,$f8

hashi08sp03:
; POST_1           Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$000c,$fc

hashi08sp04:
; POST_2           Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$000f,$fc

hashi08sp05:
; POST_3           Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$0012,$fc

;------------------------------------------------------------------------------
hashi00pat:
	dc.w	hashi00sp00-hashi00pat
	dc.w	hashi00sp01-hashi00pat

hashi00sp00:
; HASHI2           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

hashi00sp01:
; HASHI1           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

;------------------------------------------------------------------------------
;;;@@@
;;;	[[ use file : bgspr.asm ]]
;;;@@@	dclwb	hashi00pat,$43b6,01,$08/2,1	;02: hashi00 pole
;;;	dc.l	(hashi00pat)+(01*$1000000)
;;;	dc.l	hashi00pat_0
	global	hashi00pat_0
hashi00pat_0	equ	(hashi00pat)+(01*$1000000)

;;;@@@	dclwb	hashi08pat,$6300,03,$08/2,1	;00: hashi08 pole
;;;	dc.l	(hashi08pat)+(03*$1000000)
;;;	dc.l	hashi08pat_0
	global	hashi08pat_0
hashi08pat_0	equ	(hashi08pat)+(03*$1000000)

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
