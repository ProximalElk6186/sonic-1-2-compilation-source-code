	list off
	include	equ.lib
	include macro.lib
	list on

	.public	elev,elevpat
	.extern	frameout,frameout2,speedset2,sinset,emycol_r
	.extern	actionsub,actwkchk,rideonchk,ridechk,rideplayset

yposi_m		equ	$30
xposi_m		equ	$32
length		equ	$34
lenspeed	equ	$38
lenflag		equ	$3a
length_m	equ	$3c
elevtimer	equ	$3c
elevtimer_m	equ	$3e

*	globals	on

;------------------------------------------------------------------------------
elev:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	elev_move_tbl(pc,d0.w),d1
	jsr	elev_move_tbl(pc,d1.w)
elevfoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
elev_move_tbl:
	dc.w	elevinit-elev_move_tbl
	dc.w	elevmove-elev_move_tbl
	dc.w	elevride-elev_move_tbl
	dc.w	elevmaster-elev_move_tbl
elevinittbl:
	dc.b	$50/2,0
elevinittbl2:
	dc.b	16,1,32,1,52,1
	dc.b	16,3,32,3,52,3
	dc.b	20,1,36,1,44,1
	dc.b	20,3,36,3,44,3
	dc.b	32,5,32,7,48,9
elevinit:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	bpl.b	?jump
	addq.b	#word*2,r_no0(a0)
	andi.w	#$7f,d0
	mulu	#6,d0
	move.w	d0,elevtimer(a0)
	move.w	d0,elevtimer_m(a0)
	addq.l	#4,sp
	rts
?jump:
	lsr.w	#3,d0
	andi.w	#$1e,d0
	lea	elevinittbl(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2)+,patno(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	andi.w	#$1e,d0
	lea	elevinittbl2(pc,d0.w),a2
	move.b	(a2)+,d0
	lsl.w	#2,d0		* *8/2
	move.w	d0,length_m(a0)
	move.b	(a2)+,userflag(a0)
	move.l	#elevpat,patbase(a0)
*	move.w	#$4480,sproffset(a0)
	move.w	#$4000,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
elevmove:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	rideonchk
	bra.w	elevkind
elevride:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	ridechk
	move.w	xposi(a0),-(sp)
	bsr.w	elevkind
	move.w	(sp)+,d2
	tst.b	actno(a0)
	beq.b	?end
	jmp	rideplayset
?end:
	rts
elevkind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	add.w	d0,d0
	move.w	elevkindtbl(pc,d0.w),d1
	jmp	elevkindtbl(pc,d1.w)
elevkindtbl:
	dc.w	elev_n-elevkindtbl		;0
	dc.w	elev_wt-elevkindtbl		;1*
	dc.w	elev_um-elevkindtbl		;2
	dc.w	elev_wt-elevkindtbl		;3*
	dc.w	elev_dm-elevkindtbl		;4
	dc.w	elev_wt-elevkindtbl		;5*
	dc.w	elev_ru-elevkindtbl		;6
	dc.w	elev_wt-elevkindtbl		;7*
	dc.w	elev_ld-elevkindtbl		;8
	dc.w	elev_up-elevkindtbl		;9
elev_n:
	rts
elev_wt:
	cmpi.b	#word*2,r_no0(a0)
	bne.b	?end
	addq.b	#1,userflag(a0)
?end:
	rts
elev_um:
	bsr.w	elevsub
	move.w	length(a0),d0
	neg.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts
elev_dm:
	bsr.w	elevsub
	move.w	length(a0),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts
elev_ru:
	bsr.w	elevsub
	move.w	length(a0),d0
	asr.w	#1,d0
	neg.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	move.w	length(a0),d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	rts
elev_ld:
	bsr.w	elevsub
	move.w	length(a0),d0
	asr.w	#1,d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	move.w	length(a0),d0
	neg.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	rts
elev_up:
	bsr.w	elevsub
	move.w	length(a0),d0
	neg.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	tst.b	userflag(a0)
	beq.w	?jump
	rts
?jump:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump2
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
*	bclr.b	#cd_rideon,cddat(a0)
*	clr.b	r_no1(a0)
?jump2:
	bra.w	frameout
elevsub:
	move.w	lenspeed(a0),d0
	tst.b	lenflag(a0)
	bne.b	?jump2
	cmpi.w	#$800,d0
	bcc.b	?jump3
	addi.w	#16,d0
	bra.b	?jump3
?jump2:
	tst.w	d0
	beq.b	?jump3
	subi.w	#16,d0
?jump3:
	move.w	d0,lenspeed(a0)
	ext.l	d0
	asl.l	#8,d0
	add.l	length(a0),d0
	move.l	d0,length(a0)
	swap	d0
	move.w	length_m(a0),d2
	cmp.w	d2,d0
	bls.b	?jump4
	move.b	#1,lenflag(a0)
?jump4:
	add.w	d2,d2
	cmp.w	d2,d0
	bne.b	?end
	clr.b	userflag(a0)
?end:
	rts

elevmaster:
	subq.w	#1,elevtimer(a0)
	bne.b	?end
	move.w	elevtimer_m(a0),elevtimer(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#elev_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#$0e,userflag(a1)
?worknai:
?end:
	addq.l	#4,sp
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts

;------------------------------------------------------------------------------
elevpat:
	dc.w	elevsp0-elevpat
elevsp0	equ	$
; EL               Ｈサイズ 080 Ｖサイズ 032
	dc.b	$03

	dc.b	$f8,$0f,$00,$41,$d8
	dc.b	$f8,$0f,$00,$41,$f8
	dc.b	$f8,$07,$00,$41,$18

;------------------------------------------------------------------------------
	end
