	list off
	include	equ.lib
	include macro.lib
	list on

	.public	beltc
	.extern	frameout,frameout2,speedset2,sinset,patchg
	.extern	actionsub,actwkchk,rideonchk,ridechk,rideplayset,asettbl
	.extern	frameoutchk,yukafpat,kassyaspdset,atariridesub,soundset

beltcsound	equ	$2c		;2:
frameoutflag	equ	$2e		;1:
beltc_no	equ	$2f		;1:
xposi_m		equ	$30		;2:
yposi_m		equ	$32		;2:
movexposi	equ	$34		;2:
moveyposi	equ	$36		;2:
movecnt		equ	$38		;2:
movecntadd	equ	$3a		;1:
beltc_flag	equ	$3b		;1:
moveadr		equ	$3c		;4:

*	globals	on

;------------------------------------------------------------------------------
beltc:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	beltc_move_tbl(pc,d0.w),d1
	jsr	beltc_move_tbl(pc,d1.w)
beltcfoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
?jump:
	jmp	actionsub
?frameout:
	cmpi.b	#2,stageno+1
	bne.b	?jump2
*	tst.b	frameoutflag(a0)
*	beq.b	?jump2
	cmpi.w	#-$80,d0
	bcc.b	?jump
?jump2:
	move.b	beltc_no(a0),d0
	bpl.b	?end
	andi.w	#$7f,d0
	lea	beltcflag0,a2
	bclr.b	#0,(a2,d0.w)
?end:
	jmp	frameout
beltc_move_tbl:
	dc.w	beltcinit-beltc_move_tbl
	dc.w	beltcdai-beltc_move_tbl
*	dc.w	beltcride-beltc_move_tbl
beltcinit:
	move.b	userflag(a0),d0
	bmi.w	beltcinit2
	addq.b	#word,r_no0(a0)
*	move.b	#$00,userflag(a0)

	move.l	#yukafpat,patbase(a0)
	move.w	#$04df,sproffset(a0)
	move.b	#$20/2,sprhsize(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.w	d0,d1
	lsr.w	#4-1,d0
	andi.w	#$0f*2,d0
	lea	beltcpositbl(pc),a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,movecnt(a0)
	move.w	(a2)+,xposi_m(a0)
	move.l	a2,moveadr(a0)
	andi.w	#$0f,d1
	lsl.w	#2,d1
	move.b	d1,movecnt(a0)
	move.b	#4,movecntadd(a0)
	tst.b	beltcflag
	beq.b	?jump
	move.b	#1,beltc_flag(a0)
	neg.b	movecntadd(a0)
	moveq	#0,d1
	move.b	movecnt(a0),d1
	add.b	movecntadd(a0),d1
	cmp.b	movecnt+1(a0),d1
	bcs.b	?jump2
	move.b	d1,d0
	moveq	#0,d1
	tst.b	d0
	bpl.b	?jump2
	move.b	movecnt+1(a0),d1
	subq.b	#4,d1
?jump2:
	move.b	d1,movecnt(a0)
?jump:
	move.w	0(a2,d1.w),movexposi(a0)
	move.w	2(a2,d1.w),moveyposi(a0)
	tst.w	d1
	bne.b	?jump3
	move.b	#1,mstno(a0)
?jump3:
	cmpi.w	#8,d1
	bne.b	?jump4
	move.b	#0,mstno(a0)
?jump4:
	bsr.w	kassyaspdset
	bra.w	beltcdai
beltcinit2:
	move.b	d0,beltc_no(a0)
	andi.w	#$7f,d0
	lea	beltcflag0,a2
	bset.b	#0,(a2,d0.w)
	beq.b	?jump
	jmp	frameout
?jump:
	add.w	d0,d0
	andi.w	#$0f*2,d0
	addi.w	#8*4*2*2,d0
	lea	asettbl,a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d1
	movea.l	a0,a1
	bra.b	?jump2
?loop2:
	jsr	actwkchk
	bne.b	?worknai2		;z=0:ok	z=1:no
?jump2:
	move.b	#beltc_act,actno(a1)
	move.w	(a2)+,xposi(a1)
	move.w	(a2)+,yposi(a1)
	move.w	(a2)+,d0
	move.b	d0,userflag(a1)
?worknai2:
	dbra	d1,?loop2
	addq.l	#4,sp
*	move.b	#1,beltcsound(a0)
	rts
beltcdai:
*beltcride:
	comment				@
	tst.b	beltcsound(a0)
	beq.b	?jump
*	tst.b	actflg(a0)
*	bpl.b	?jump
	move.b	systemtimer+3,d0
	andi.b	#$7,d0
	bne.b	?jump
	move.w	#$bf,d0
	jsr	soundset
?jump:
					@
	lea	beltcchg,a1
	jsr	patchg
	tst.b	patno(a0)
	bne.b	?jump3
	move.w	xposi(a0),-(sp)
	bsr.w	beltcsub
	move.w	#($20+22)/2,d1
	move.w	#$0e/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	(sp)+,d4
	bra.w	atariridesub
?jump3:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump4
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
?jump4:
	bra.w	beltcsub

;------------------------------------------------------------------------------
beltcsub:
	move.w	xposi(a0),d0
	cmp.w	movexposi(a0),d0
	bne.b	?end
	move.w	yposi(a0),d0
	cmp.w	moveyposi(a0),d0
	bne.b	?end
?jump1:
	moveq	#0,d1
	move.b	movecnt(a0),d1
	add.b	movecntadd(a0),d1
	cmp.b	movecnt+1(a0),d1
	bcs.b	?jump2
	move.b	d1,d0
	moveq	#0,d1
	tst.b	d0
	bpl.b	?jump2
	move.b	movecnt+1(a0),d1
	subq.b	#4,d1
?jump2:
	move.b	d1,movecnt(a0)
	movea.l	moveadr(a0),a1
	move.w	0(a1,d1.w),movexposi(a0)
	move.w	2(a1,d1.w),moveyposi(a0)
	tst.w	d1
	bne.b	?jump3
	move.b	#1,mstno(a0)
?jump3:
	cmpi.w	#8,d1
	bne.b	?jump4
	move.b	#0,mstno(a0)
?jump4:
	bsr.w	kassyaspdset
?end:
	jmp	speedset2
;------------------------------------------------------------------------------
beltcchg:
	dc.w	beltcchg0-beltcchg,beltcchg1-beltcchg
beltcchg0:
*	dc.b	02-1	;timer
*	dc.b	00,01,02,03,04
*	dc.b	-2,01
	dc.b	01-1	;timer
	dc.b	00,01,02,03,04,03+pc_udrev,02+pc_udrev,01+pc_udrev,00+pc_udrev
	dc.b	01+pc_alrev,02+pc_alrev,03+pc_alrev,04+pc_alrev
	dc.b	03+pc_lrrev,02+pc_lrrev,01+pc_lrrev,00,-1
beltcchg1:
	dc.b	16-1	;timer
	dc.b	00,-1

*	dc.b	00,01,02,03,04,03+pc_udrev,02+pc_udrev,01+pc_udrev,00+pc_udrev
*	dc.b	03+pc_udrev,02+pc_udrev,01+pc_udrev,00+pc_udrev
*	dc.b	01+pc_alrev,02+pc_alrev,03+pc_alrev,04+pc_alrev
*	dc.b	03+pc_lrrev,02+pc_lrrev,01+pc_lrrev,00,-2,01
;------------------------------------------------------------------------------

beltcpositbl:
	dc.w	beltcposi_0-beltcpositbl
	dc.w	beltcposi_1-beltcpositbl
	dc.w	beltcposi_2-beltcpositbl
	dc.w	beltcposi_3-beltcpositbl
	dc.w	beltcposi_4-beltcpositbl
	dc.w	beltcposi_5-beltcpositbl

beltcposi_0:	*zone6 stage 1
	dc.w	4*4
	dc.w	$0e00+128
	dc.w	$0e00+020,$0300+112
	dc.w	$0e00+239,$0300+002
	dc.w	$0e00+239,$0300+064
	dc.w	$0e00+020,$0300+174
beltcposi_1:	*zone6 stage 1
	dc.w	4*4
	dc.w	$0f00+128
	dc.w	$0f00+020,$0200+224
	dc.w	$0f00+239,$0200+114
	dc.w	$0f00+239,$0200+176
	dc.w	$0f00+020,$0300+030
beltcposi_2:	*zone6 stage 1
	dc.w	4*4
	dc.w	$1000+128
	dc.w	$1000+020,$0200+112
	dc.w	$1000+239,$0200+002
	dc.w	$1000+239,$0200+064
	dc.w	$1000+020,$0200+174
beltcposi_3:	*zone6 stage 1
	dc.w	4*4
	dc.w	$0f00+128
	dc.w	$0f00+020,$0500+112
	dc.w	$0f00+239,$0500+002
	dc.w	$0f00+239,$0500+064
	dc.w	$0f00+020,$0500+174
beltcposi_4:	*zone6 stage 1
	dc.w	4*4
	dc.w	$1b00+128
	dc.w	$1b00+020,$0600+112
	dc.w	$1b00+239,$0600+002
	dc.w	$1b00+239,$0600+064
	dc.w	$1b00+020,$0600+174
beltcposi_5:	*zone6 stage 1
	dc.w	4*4
	dc.w	$1c00+128
	dc.w	$1c00+020,$0500+224
	dc.w	$1c00+239,$0500+114
	dc.w	$1c00+239,$0500+176
	dc.w	$1c00+020,$0600+030

;------------------------------------------------------------------------------
	end

	comment				@
	tst.b	patno(a0)
	bne.b	?jump3
	cmpi.b	#word,r_no0(a0)
	bne.b	?jump5
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	rideonchk
	bra.w	beltcsub
?jump5:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	ridechk
	move.w	xposi(a0),-(sp)
	bsr.w	beltcsub
	move.w	(sp)+,d2
	jmp	rideplayset
?jump3:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump4
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
	move.b	#word,r_no0(a0)
	clr.b	r_no1(a0)
?jump4:
	bra.w	beltcsub
					@
