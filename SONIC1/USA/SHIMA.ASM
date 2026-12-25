	list off
	include	equ.lib
	include macro.lib
	list on

	.public	shima,shimapat2,z5daipat,z4daipat
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk,rideonchk,ridechk,rideplayset

yposi_m		equ	$2c
xposi_m		equ	$32
yposi_mm	equ	$34
dirspeed	equ	$36
rideon_time	equ	$38
shima_timer	equ	$3a
shima_flag	equ	$3c

*	globals	on

;------------------------------------------------------------------------------
shima:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	shima_move_tbl(pc,d0.w),d1
	jmp	shima_move_tbl(pc,d1.w)
shima_move_tbl:
	dc.w	shimainit-shima_move_tbl
	dc.w	shimamove-shima_move_tbl
	dc.w	shimaride-shima_move_tbl
	dc.w	shimadie-shima_move_tbl
	dc.w	shimamove2-shima_move_tbl
shimainit:
	addq.b	#word,r_no0(a0)
	move.w	#$4000,sproffset(a0)
*	move.l	#shimapat,patbase(a0)
*	move.b	#$30/2,sprhsize(a0)
*	tst.b	stageno
*	beq.b	?jump0
	move.l	#shimapat2,patbase(a0)
	move.b	#$40/2,sprhsize(a0)
*?jump0:
	cmpi.b	#5-1,stageno
	bne.b	?jump00
	move.l	#z5daipat,patbase(a0)
	move.b	#$40/2,sprhsize(a0)
?jump00:
	cmpi.b	#4-1,stageno
	bne.b	?jump01
	move.l	#z4daipat,patbase(a0)
	move.b	#$40/2,sprhsize(a0)
*	move.w	#$4480,sproffset(a0)
	move.w	#$4000,sproffset(a0)
	move.b	#3,userflag(a0)
?jump01:
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	yposi(a0),yposi_mm(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	#$0080,direc(a0)
	moveq	#0,d1
	move.b	userflag(a0),d0
	cmpi.b	#10,d0
	bne.b	?jump
	addq.b	#1,d1
	move.b	#$40/2,sprhsize(a0)
?jump:
	move.b	d1,patno(a0)
shimamove:
	tst.b	rideon_time(a0)
	beq.b	?jump
	subq.b	#4,rideon_time(a0)
?jump:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	bsr.w	rideonchk
shimamove2:
	bsr.w	shimakind
	bsr.w	shimaposiset
	bsr.w	actionsub
	bra.w	shimafoutchk

shimaride:
	cmpi.b	#$40,rideon_time(a0)
	beq.b	?jump
	addq.b	#4,rideon_time(a0)
?jump:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	bsr.w	ridechk
	move.w	xposi(a0),-(sp)
	bsr.w	shimakind
	bsr.w	shimaposiset
	move.w	(sp)+,d2
	bsr.w	rideplayset
	bsr.w	actionsub
	bra.w	shimafoutchk
	rts

shimaposiset:
	move.b	rideon_time(a0),d0
	bsr.w	sinset
	move.w	#$0400,d1
	muls	d1,d0
	swap	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts

shimakind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#15,d0
	add.w	d0,d0
	move.w	shimakindtbl(pc,d0.w),d1
	jmp	shimakindtbl(pc,d1.w)
shimakindtbl:
	dc.w	shima_n-shimakindtbl		;0
	dc.w	shima_lr-shimakindtbl		;1
	dc.w	shima_ud-shimakindtbl		;2
	dc.w	shima_d-shimakindtbl		;3
	dc.w	shima_d2-shimakindtbl		;4
	dc.w	shima_lr2-shimakindtbl		;5
	dc.w	shima_ud2-shimakindtbl		;6
	dc.w	shima_wt-shimakindtbl		;7
	dc.w	shima_up-shimakindtbl		;8
	dc.w	shima_n-shimakindtbl		;9
	dc.w	shima2_ud-shimakindtbl		;10
	dc.w	shima_ud3-shimakindtbl		;11
	dc.w	shima_ud4-shimakindtbl		;12
shima_n:
	rts
shima_lr2:
	move.w	xposi_m(a0),d0
	move.b	direc(a0),d1
	neg.b	d1
	addi.b	#$80-$40,d1
	bra.b	shima_lrs
shima_lr:
	move.w	xposi_m(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
shima_lrs:
	ext.w	d1
	add.w	d1,d0
	move.w	d0,xposi(a0)
	bra.w	shimakindsub
shima_ud4:
	move.w	yposi_mm(a0),d0
	move.b	sysdirec3,d1
	neg.b	d1
	addi.b	#$60-$30,d1
	bra.b	shima_uds
shima_ud3:
	move.w	yposi_mm(a0),d0
	move.b	sysdirec3,d1
	subi.b	#$30,d1
	bra.b	shima_uds
shima_ud2:
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	neg.b	d1
	addi.b	#$80-$40,d1
	bra.b	shima_uds
shima_ud:
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
shima_uds:
	ext.w	d1
	add.w	d1,d0
	move.w	d0,yposi_m(a0)
	bra.w	shimakindsub
shima_d:
	tst.w	shima_timer(a0)
	bne.b	?jump2
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?end
	move.w	#30,shima_timer(a0)
?end:
	rts
?jump2:
	subq.w	#1,shima_timer(a0)
	bne.b	?end
	move.w	#32,shima_timer(a0)
	addq.b	#1,userflag(a0)
	rts
shima_d2:
	tst.w	shima_timer(a0)
	beq.b	?jump2
	subq.w	#1,shima_timer(a0)
	bne.b	?jump2
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
	move.w	yspeed(a0),yspeed(a1)
?jump:
	move.b	#word*4,r_no0(a0)
?jump2:
	move.l	yposi_m(a0),d3
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d3,yposi_m(a0)
	addi.w	#$0038,yspeed(a0)
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi_m(a0),d0
	bcc.b	?end
	move.b	#word*3,r_no0(a0)
?end:
	rts
shima_wt:
	tst.w	shima_timer(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#4,d0
	tst.b	(a2,d0.w)
	beq.b	?end
	move.w	#60,shima_timer(a0)
?end:
	rts
?jump2:
	subq.w	#1,shima_timer(a0)
	bne.b	?end
	addq.b	#1,userflag(a0)
	rts
shima_up:
	subq.w	#2,yposi_m(a0)
	move.w	yposi_mm(a0),d0
	subi.w	#$200,d0
	cmp.w	yposi_m(a0),d0
	bne.b	?end
	clr.b	userflag(a0)
?end:
	rts

	comment				@
shima_ul:
	move.w	xposi_m(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
	ext.w	d1
	add.w	d1,d0
	move.w	d0,xposi(a0)
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
	ext.w	d1
	add.w	d1,d0
	move.w	d0,yposi_m(a0)
	bra.w	shimakindsub
shima_ur:
	move.w	xposi_m(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
	neg.b	d1
	ext.w	d1
	add.w	d1,d0
	move.w	d0,xposi(a0)
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
	ext.w	d1
	add.w	d1,d0
	move.w	d0,yposi_m(a0)
	bra.w	shimakindsub
					@
shima2_ud:
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
	ext.w	d1
	asr.w	#1,d1
	add.w	d1,d0
	move.w	d0,yposi_m(a0)
*	bra.w	shimakindsub

shimakindsub:
	move.b	sysdirec6,direc(a0)
	rts

	comment				@
	tst.b	r_no1(a0)
	bne.b	?jump
	move.w	dirspeed(a0),d0
	addi.w	#$0008,d0
	move.w	d0,dirspeed(a0)
	add.w	d0,direc(a0)
	cmpi.b	#$40,direc(a0)
	bcs.b	?jump2
	move.b	#1,r_no1(a0)
	bra.b	?jump2
?jump:
	move.w	dirspeed(a0),d0
	subi.w	#$0008,d0
	move.w	d0,dirspeed(a0)
	add.w	d0,direc(a0)
	cmpi.b	#$40,direc(a0)
	bcc.b	?jump2
	move.b	#0,r_no1(a0)
?jump2:
	rts
					@
shimafoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	rts
?frameout:
shimadie:
shimaerase:
	bra.w	frameout
;------------------------------------------------------------------------------
shimapat:
	dc.w	shimasp-shimapat
	dc.w	shimasp2-shimapat
shimasp	equ	$
; UKISHIMA         Ｈサイズ 048 Ｖサイズ 032
	dc.b	$02

	dc.b	$f4,$0b,$00,$3c,$e8
	dc.b	$f4,$0b,$00,$48,$00

shimasp2 equ	$
; YUKA_A           Ｈサイズ 032 Ｖサイズ 032
	dc.b	$0a

	dc.b	$f4,$0f,$00,$ca,$e0
	dc.b	$04,$0f,$00,$da,$e0
	dc.b	$24,$0f,$00,$da,$e0
	dc.b	$44,$0f,$00,$da,$e0
	dc.b	$64,$0f,$00,$da,$e0

	dc.b	$f4,$0f,$08,$ca,$00
	dc.b	$04,$0f,$08,$da,$00
	dc.b	$24,$0f,$08,$da,$00
	dc.b	$44,$0f,$08,$da,$00
	dc.b	$64,$0f,$08,$da,$00

shimapat2:
	dc.w	shimasp3-shimapat2
	dc.w	shimasp4-shimapat2

shimasp3 equ	$
; UKISHIMA         Ｈサイズ 064 Ｖサイズ 032
	dc.b	$04

	dc.b	$f4,$0b,$00,$3b,$e0
	dc.b	$f4,$07,$00,$3f,$f8
	dc.b	$f4,$07,$00,$3f,$08
	dc.b	$f4,$03,$00,$47,$18

shimasp4 equ	$
; YUKA_A           Ｈサイズ 032 Ｖサイズ 032
	dc.b	$0a

	dc.b	$f4,$0f,$00,$c5,$e0
	dc.b	$04,$0f,$00,$d5,$e0
	dc.b	$24,$0f,$00,$d5,$e0
	dc.b	$44,$0f,$00,$d5,$e0
	dc.b	$64,$0f,$00,$d5,$e0

	dc.b	$f4,$0f,$08,$c5,$00
	dc.b	$04,$0f,$08,$d5,$00
	dc.b	$24,$0f,$08,$d5,$00
	dc.b	$44,$0f,$08,$d5,$00
	dc.b	$64,$0f,$08,$d5,$00

z5daipat:
	dc.w	z5daisp0-z5daipat

z5daisp0 equ	$
; Z5DAI01          Ｈサイズ 064 Ｖサイズ 032
	dc.b	$03

	dc.b	$f4+2,$0b,$00,$49,$e0
	dc.b	$f4+2,$07,$00,$51,$f8
	dc.b	$f4+2,$0b,$00,$55,$08

z4daipat:
	dc.w	z4daisp0-z4daipat

z4daisp0 equ	$
; UP_DOWN          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f8,$0f,$00,$21,$e0
	dc.b	$f8,$0f,$00,$21,$00

;------------------------------------------------------------------------------
	end
