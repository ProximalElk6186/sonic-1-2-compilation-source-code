	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.public efectwrt
	.extern	takicg,himawaricg,hanacg,yogancg1,yogancg2,efirecg,bomcg
	.extern	bigringcg

;
;	efect write
;
efectwrt:
	tst.w	pauseflag
	bne.b	?end
	lea	vdp_data,a6
	bsr.w	ringwrt
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	move.w	efecttbl(pc,d0.w),d0
	jmp	efecttbl(pc,d0.w)
?end:
	rts
efecttbl:
	dc.w	efstage1-efecttbl
	dc.w	efstage2-efecttbl
	dc.w	efstage3-efecttbl
	dc.w	efstage4-efecttbl
	dc.w	efstage5-efecttbl
	dc.w	efstage6-efecttbl
	dc.w	efstage7-efecttbl
efstage1:
	subq.b	#1,takitimer
	bpl.b	?jump
	move.b	#6-1,takitimer
	;
	lea	takicg,a1
	move.b	takicnt,d0
	addq.b	#1,takicnt
	andi.w	#1,d0
	beq.b	?jump0
*	lea	takicg+$100(pc),a1
	lea	$100(a1),a1
?jump0:
	svram	$378*$20		*$7b8*$20
	move.w	#8-1,d1
	bra.w	efectwrtsub
?jump:
	subq.b	#1,himatimer
	bpl.b	?jump2
	move.b	#16-1,himatimer
	;
	lea	himawaricg,a1
	move.b	himacnt,d0
	addq.b	#1,himacnt
	andi.w	#1,d0
	beq.b	?jump1
*	lea	himawaricg+$200(pc),a1
	lea	$200(a1),a1
?jump1:
	svram	$35c*$20		*$79c*$20
	move.w	#16-1,d1
	bra.w	efectwrtsub
?jump2:
	subq.b	#1,hanatimer
	bpl.b	?jump4
	move.b	#8-1,hanatimer
	;
	move.b	hanacnt,d0
	addq.b	#1,hanacnt
	andi.w	#3,d0
	move.b	hanatbl(pc,d0.w),d0
	btst.l	#0,d0
	bne.b	?jump3
	move.b	#128-1,hanatimer
?jump3:
	lsl.w	#7,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	svram	$36c*$20		*$7ac*$20
	lea	hanacg,a1
	lea	(a1,d0.w),a1
	move.w	#12-1,d1
	bsr.w	efectwrtsub
?jump4:
	rts
hanatbl:
	dc.b	0,1,2,1

efstage3:
	subq.b	#1,yogantimer
	bpl.b	?jump
	move.b	#20-1,yogantimer
	;
	lea	yogancg1,a1
	moveq	#0,d0
	move.b	yogancnt,d0
	addq.b	#1,d0
	cmpi.b	#3,d0
	bne.b	?jump0
	moveq	#0,d0
?jump0:
	move.b	d0,yogancnt
	mulu	#8*32,d0
	adda.w	d0,a1
	svram	($2d2+16)*$20
	move.w	#8-1,d1
	bsr.w	efectwrtsub
?jump:
	subq.b	#1,yogantimer2
	bpl.b	?jump1
	move.b	#02-1,yogantimer2
	moveq	#0,d0
	move.b	yogancnt,d0
	lea	yogancg2,a4
	ror.w	#7,d0
	adda.w	d0,a4
	svram	$2d2*$20
	moveq	#0,d3
	move.b	yoganposi,d3
	addq.b	#1,yoganposi
	move.b	sysdirec2,d3
*	lsr.w	#1,d3
	move.w	#04-1,d2
?loop:
	move.w	d3,d0
	add.w	d0,d0
	andi.w	#$1e,d0
	lea	bytewrt,a3
	move.w	(a3,d0.w),d0
	lea	(a3,d0.w),a3
*	move.w	bytewrt(pc,d0.w),d0
*	lea	bytewrt(pc,d0.w),a3
	movea.l	a4,a1
	move.w	#32-1,d1
	jsr	(a3)
	addq.w	#4,d3
	dbra	d2,?loop
	rts
*	bra.w	yoganinit
?jump1:
	subq.b	#1,bakyuratimer
	bpl.w	?jump3
	move.b	#8-1,bakyuratimer
	;
	comment				@
	lea	ufocg,a1
	moveq	#0,d0
	move.b	bakyuracnt,d0
	addq.b	#1,d0
	cmpi.b	#5,d0
	bne.b	?jump2
	moveq	#0,d0
?jump2:
	move.b	d0,bakyuracnt
	mulu	#8*32,d0
	adda.w	d0,a1
	svram	$2ea*$20
	move.w	#08-1,d1
	bsr.w	efectwrtsub
					@
	;
	lea	efirecg,a1
	moveq	#0,d0
	move.b	efirecnt,d0
	addq.b	#1,efirecnt
	andi.b	#3,efirecnt
	mulu	#6*32,d0
	adda.w	d0,a1
	svram	$2f2*$20
	move.w	#06-1,d1
	bra.w	efectwrtsub
?jump3:
	rts
efstage6:
	tst.b	bomtimer_m
	beq.b	?jump
	subq.b	#1,bomtimer_m
	bra.b	?jump2
?jump:
	subq.b	#1,bomtimer
	bpl.b	?jump2
	move.b	#8-1,bomtimer
	;
	lea	bomcg,a1
	svram	$448*$20
	move.b	bomcnt,d0
	addq.b	#1,bomcnt
	andi.w	#7,d0
	beq.b	?jump0
	subq.w	#1,d0
	mulu	#12*32,d0
	lea	(a1,d0.w),a1
	move.w	#12-1,d1
	bra.w	efectwrtsub
?jump0:
	move.b	#60*3,bomtimer_m
?jump1:
	move.w	#6-1,d1
	bsr.w	efectwrtsub
	lea	bomcg,a1
	move.w	#6-1,d1
	bra.w	efectwrtsub
?jump2:
	tst.b	bomtimer2_m
	beq.b	?jump3
	subq.b	#1,bomtimer2_m
	bra.b	?end
?jump3:
	subq.b	#1,bomtimer2
	bpl.b	?end
	move.b	#8-1,bomtimer2
	;
	lea	bomcg,a1
	svram	$454*$20
	move.b	bomcnt2,d0
	addq.b	#1,bomcnt2
	andi.w	#7,d0
	beq.b	?jump4
	subq.w	#1,d0
	mulu	#12*32,d0
	lea	(a1,d0.w),a1
	move.w	#12-1,d1
	bra.w	efectwrtsub
?jump4:
	move.b	#60*2,bomtimer2_m
	bra.b	?jump1
?end:
	rts
efstage7:
	subq.b	#1,himatimer
	bpl.b	?jump2
	move.b	#8-1,himatimer
	;
	lea	himawaricg,a1
	lea	ram90+$400,a2
	move.b	himacnt,d0
	addq.b	#1,himacnt
	andi.w	#1,d0
	beq.b	?jump1
	lea	$200(a1),a1
	lea	$200(a2),a2
?jump1:
	svram	$35c*$20		*$79c*$20
	move.w	#16-1,d1
	bsr.w	efectwrtsub
	movea.l	a2,a1
	svram	$390*$20
	move.w	#16-1,d1
	bra.w	efectwrtsub
?jump2:
	subq.b	#1,hanatimer
	bpl.b	?jump4
	move.b	#8-1,hanatimer
	;
	move.b	hanacnt,d0
	addq.b	#1,hanacnt
	andi.w	#7,d0
	move.b	?hanatbl(pc,d0.w),d0
*	btst.l	#0,d0
*	bne.b	?jump3
*	move.b	#128-1,hanatimer
*?jump3:
	lsl.w	#7,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	svram	$36c*$20		*$7ac*$20
	lea	hanacg,a1
	lea	(a1,d0.w),a1
	move.w	#12-1,d1
	bra.w	efectwrtsub
?hanatbl:
	dc.b	0,0,0,1,2,2,2,1
?jump4:
	subq.b	#1,hanabtimer
	bpl.b	?jump6
	move.b	#15-1,hanabtimer
	;
	move.b	hanabcnt,d0
	addq.b	#1,hanabcnt
	andi.w	#3,d0
	move.b	?hanatbl2(pc,d0.w),d0
	lsl.w	#8,d0
	add.w	d0,d0
	svram	$380*$20		*$7ac*$20
	lea	ram90+$800,a1
	lea	(a1,d0.w),a1
	move.w	#16-1,d1
	bra.w	efectwrtsub
?hanatbl2:
	dc.b	0,1,2,1
?jump6:
	subq.b	#1,hanactimer
	bpl.b	?jump8
	move.b	#12-1,hanactimer
	;
	move.b	hanaccnt,d0
	addq.b	#1,hanaccnt
	andi.w	#3,d0
	move.b	?hanatbl2(pc,d0.w),d0
	lsl.w	#8,d0
	add.w	d0,d0
	svram	$340*$20		*$7ac*$20
	lea	ram90+$e00,a1
	lea	(a1,d0.w),a1
	move.w	#16-1,d1
	bra.w	efectwrtsub
?jump8:
	rts

efstage2:
efstage4:
efstage5:
	rts

efectwrtsub:
?loop:
	move.l	(a1)+,(a6)
	move.l	(a1)+,(a6)
	move.l	(a1)+,(a6)
	move.l	(a1)+,(a6)
	move.l	(a1)+,(a6)
	move.l	(a1)+,(a6)
	move.l	(a1)+,(a6)
	move.l	(a1)+,(a6)
	dbra	d1,?loop
	rts

bytewrt:
	dc.w	bytewrt0-bytewrt,bytewrt1-bytewrt
	dc.w	bytewrt2-bytewrt,bytewrt3-bytewrt
	dc.w	bytewrt4-bytewrt,bytewrt5-bytewrt
	dc.w	bytewrt6-bytewrt,bytewrt7-bytewrt
	dc.w	bytewrt8-bytewrt,bytewrt9-bytewrt
	dc.w	bytewrta-bytewrt,bytewrtb-bytewrt
	dc.w	bytewrtc-bytewrt,bytewrtd-bytewrt
	dc.w	bytewrte-bytewrt,bytewrtf-bytewrt
********************************
	comment				@
yoganinit:
	lea	yogancg2,a0
	lea	$ff0000,a1
	move.w	#3-1,d1
?loop:
	move.w	#32-1,d2
?loop2:
	move.l	(a0),(a1)+
	move.l	$80(a0),(a1)+
	move.l	$100(a0),(a1)+
	move.l	$180(a0),(a1)+
	addq.w	#4,a0
	dbra	d2,?loop2
	adda.w	#$200-$80,a0
	dbra	d1,?loop
	nop
	nop
	nop
	rts
					@
********************************
bytewrt0:
	move.l	(a1),(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt0
	rts
bytewrt1:
	move.l	$2(a1),d0
	move.b	$1(a1),d0
	ror.l	#8,d0
	move.l	d0,(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt1
	rts
bytewrt2:
	move.l	$2(a1),(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt2
	rts
bytewrt3:
	move.l	$4(a1),d0
	move.b	$3(a1),d0
	ror.l	#8,d0
	move.l	d0,(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt3
	rts
bytewrt4:
	move.l	$4(a1),(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt4
	rts
bytewrt5:
	move.l	$6(a1),d0
	move.b	$5(a1),d0
	ror.l	#8,d0
	move.l	d0,(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt5
	rts
bytewrt6:
	move.l	$6(a1),(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt6
	rts
bytewrt7:
	move.l	$8(a1),d0
	move.b	$7(a1),d0
	ror.l	#8,d0
	move.l	d0,(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt7
	rts
bytewrt8:
	move.l	$8(a1),(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt8
	rts
bytewrt9:
	move.l	$a(a1),d0
	move.b	$9(a1),d0
	ror.l	#8,d0
	move.l	d0,(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrt9
	rts
bytewrta:
	move.l	$a(a1),(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrta
	rts
bytewrtb:
	move.l	$c(a1),d0
	move.b	$b(a1),d0
	ror.l	#8,d0
	move.l	d0,(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrtb
	rts
bytewrtc:
	move.l	$c(a1),(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrtc
	rts
bytewrtd:
	move.l	$c(a1),d0
	rol.l	#8,d0
	move.b	$0(a1),d0
	move.l	d0,(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrtd
	rts
bytewrte:
	move.w	$e(a1),(a6)
	move.w	$0(a1),(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrte
	rts
bytewrtf:
	move.l	$0(a1),d0
	move.b	$f(a1),d0
	ror.l	#8,d0
	move.l	d0,(a6)
	lea	$10(a1),a1
	dbra	d1,bytewrtf
	rts

;------------------------------------------------------------------------------
ringwrt:
	tst.w	bigringcnt
	bne.b	?jump
	rts
?jump:
*	move.w	#$c40,bigringcnt
*14*7=98 $62 $c40
	subi.w	#14*32,bigringcnt
	lea	bigringcg,a1
	moveq	#0,d0
	move.w	bigringcnt,d0
	lea	(a1,d0.w),a1
	addi.w	#$400*$20,d0
	lsl.l	#2,d0
	lsr.w	#2,d0
	ori.w	#$4000,d0
	swap	d0
	move.l	d0,4(a6)
	move.w	#14-1,d1
	bra.w	efectwrtsub
;------------------------------------------------------------------------------
	end

	move.l	(a1)+,d0
	move.l	(a1)+,d1
	move.l	(a1)+,d2
	move.l	(a1)+,d3

	rol.l	#8,d0
	rol.l	#8,d1
	rol.l	#8,d2
	rol.l	#8,d3
	move.b	d0,d4
	move.b	d1,d0
	move.b	d2,d1
	move.b	d3,d2
	move.b	d4,d3

	move.w	$2(a1),d0
	swap	d0
	move.b	$1(a1),d0
	ror.l	#8,d0
	move.b	$4(a1),d0

	move.l	$2(a1),d0
	move.l	$6(a1),d1
	move.l	$a(a1),d2
	move.w	$e(a1),d3
	swap	d3
	move.w	$0(a1),d3


bytewrt:
	dc.w	bytewrt0-bytewrt,bytewrt1-bytewrt
	dc.w	bytewrt2-bytewrt,bytewrt3-bytewrt
	dc.w	bytewrt4-bytewrt,bytewrt5-bytewrt
	dc.w	bytewrt6-bytewrt,bytewrt7-bytewrt
	dc.w	bytewrt8-bytewrt,bytewrt9-bytewrt
	dc.w	bytewrta-bytewrt,bytewrtb-bytewrt
	dc.w	bytewrtc-bytewrt,bytewrtd-bytewrt
	dc.w	bytewrte-bytewrt,bytewrtf-bytewrt
bytewrt1:
 	move.b	$2(a1),(a6)
 	move.b	$1(a1),(a6)
 	move.b	$4(a1),(a6)
 	move.b	$3(a1),(a6)

 	move.b	$6(a1),(a6)
 	move.b	$5(a1),(a6)
 	move.b	$8(a1),(a6)
 	move.b	$7(a1),(a6)
 	move.b	$a(a1),(a6)
 	move.b	$9(a1),(a6)
 	move.b	$c(a1),(a6)
 	move.b	$b(a1),(a6)
 	move.b	$e(a1),(a6)
 	move.b	$d(a1),(a6)
 	move.b	(a1),(a6)
 	move.b	$f(a1),(a6)
	rts
bytewrt2:
	move.w	$2(a1),(a6)
 	move.l	$4(a1),(a6)
 	move.l	$8(a1),(a6)
 	move.l	$c(a1),(a6)
 	move.w	(a1),(a6)
	rts
bytewrt3:
 	move.b	$4(a1),(a6)
 	move.b	$3(a1),(a6)
 	move.b	$6(a1),(a6)
 	move.b	$5(a1),(a6)
 	move.b	$8(a1),(a6)
 	move.b	$7(a1),(a6)
 	move.b	$a(a1),(a6)
 	move.b	$9(a1),(a6)
 	move.b	$c(a1),(a6)
 	move.b	$b(a1),(a6)
 	move.b	$e(a1),(a6)
 	move.b	$d(a1),(a6)
 	move.b	(a1),(a6)
 	move.b	$f(a1),(a6)
 	move.b	$2(a1),(a6)
 	move.b	$1(a1),(a6)
	rts
bytewrt4:
 	move.l	$4(a1),(a6)
 	move.l	$8(a1),(a6)
 	move.l	$c(a1),(a6)
 	move.l	(a1),(a6)
	rts
bytewrt5:
 	move.b	$6(a1),(a6)
 	move.b	$5(a1),(a6)
 	move.b	$8(a1),(a6)
 	move.b	$7(a1),(a6)
 	move.b	$a(a1),(a6)
 	move.b	$9(a1),(a6)
 	move.b	$c(a1),(a6)
 	move.b	$b(a1),(a6)
 	move.b	$e(a1),(a6)
 	move.b	$d(a1),(a6)
 	move.b	(a1),(a6)
 	move.b	$f(a1),(a6)
 	move.b	$2(a1),(a6)
 	move.b	$1(a1),(a6)
 	move.b	$4(a1),(a6)
 	move.b	$3(a1),(a6)
	rts

