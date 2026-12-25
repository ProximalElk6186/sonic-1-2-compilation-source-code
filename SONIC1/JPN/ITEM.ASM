	list off
	include	equ.lib
	include macro.lib
	list on

	.public	item,item2,itempat
	.extern	actionsub,frameout,patchg,speedset2,soundset,bgmset
	.extern	speedset,emycol_d,actwkchk,rideonset,ridechk	*,atariridechk
	.extern	rideplayset2

plmaxspd	equ	$c00
pladdspd	equ	$018
plretspd	equ	$080

nocolitimer	equ	$30
mutekitimer	equ	$32
speeduptimer	equ	$34

*	globals	on
;------------------------------------------------------------------------------
item:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	item_move_tbl(pc,d0.w),d1
	jmp	item_move_tbl(pc,d1.w)
item_move_tbl:
	dc.w	iteminit-item_move_tbl
	dc.w	itemmove-item_move_tbl
	dc.w	itemget-item_move_tbl
	dc.w	itemmove2-item_move_tbl
	dc.w	itemmove3-item_move_tbl
iteminit:
	addq.b	#word,r_no0(a0)
	move.b	#14,sprvs(a0)
	move.b	#14,sprhs(a0)
	move.l	#itempat,patbase(a0)
	move.w	#$0680,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$1e/2,sprhsize(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	bclr.b	#7,2(a2,d0.w)
	btst.b	#0,2(a2,d0.w)
	beq.b	?jump
	move.b	#word*4,r_no0(a0)
	move.b	#11,patno(a0)
	rts
?jump:
	move.b	#$46,colino(a0)
	move.b	userflag(a0),mstno(a0)
*	move.b	systemtimer+3,d0
*	andi.b	#7,d0
*	cmpi.b	#6,d0
*	bcs.b	?jump2
*	move.b	#5,d0
*?jump2:
*	addq.b	#1,d0
*	move.b	d0,mstno(a0)
itemmove:
	move.b	r_no1(a0),d0
	beq.b	?jump0
	subq.b	#word,d0
	bne.b	?jump00
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	addi.w	#22/2,d1
	bsr.w	ridechk
	btst.b	#cd_rideon,cddat(a1)
	bne.w	?jump000
	clr.b	r_no1(a0)
	bra.w	?end
?jump000:
	move.w	#$10,d3
	move.w	xposi(a0),d2
	bsr.w	rideplayset2
	bra.w	?end
?jump00:
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.w	?end
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	clr.b	r_no1(a0)
	bra.w	?end
?jump0:
	move.w	#($1e+22)/2,d1		;xsize
	move.w	#$1e/2,d2		;ysize
	bsr.w	atariridechk
	beq.w	?jump5
	tst.w	yspeed(a1)
	bmi.b	?jump1
	cmpi.b	#2,mstno(a1)
	beq.b	?jump5
?jump1:
	tst.w	d1
	bpl.b	?jump2
	sub.w	d3,yposi(a1)
	bsr.w	rideonset
	move.b	#word,r_no1(a0)
	bra.w	?end
?jump2:
	tst.w	d0
	beq.w	?jump8
	bmi.b	?jump3
	tst.w	xspeed(a1)
	bmi.b	?jump8
*	btst.b	#cd_right,cddat(a1)
*	bne.b	?jump5
	bra.b	?jump4
?jump3:
	tst.w	xspeed(a1)
	bpl.b	?jump8
*	btst.b	#cd_left,cddat(a1)
*	beq.b	?jump5
?jump4:
	sub.w	d0,xposi(a1)
	move.w	#0,mspeed(a1)
	move.w	#0,xspeed(a1)
?jump8:
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump7
	bset.b	#cd_push,cddat(a1)
	bset.b	#cd_push,cddat(a0)
	bra.b	?end
?jump5:
	btst.b	#cd_push,cddat(a0)
	beq.b	?end
	move.w	#$0001,mstno(a1)
?jump7:
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
?end:
itemmove2:
	lea	itemchg,a1
	bsr.w	patchg
itemmove3:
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

itemget:
*	move.w	#$b4,d0
*	jsr	soundset
	addq.b	#word,r_no0(a0)
	move.b	#$00,colino(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#item2_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	mstno(a0),mstno(a1)
?worknai:
	bsr.w	actwkchk
	bne.b	?worknai2		;z=0:ok	z=1:no
	move.b	#yarare_act,actno(a1)
	addq.b	#word,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
?worknai2:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	bset.b	#0,2(a2,d0.w)
	move.b	#09,mstno(a0)
	bra.w	actionsub
;------------------------------------------------------------------------------
item2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	item2_move_tbl(pc,d0.w),d1
	jsr	item2_move_tbl(pc,d1.w)
	bra.w	actionsub
item2_move_tbl:
	dc.w	item2init-item2_move_tbl
	dc.w	item2move-item2_move_tbl
	dc.w	item2die-item2_move_tbl
item2init:
	addq.b	#word,r_no0(a0)
	move.w	#$0680,sproffset(a0)
	move.b	#af_scra+af_onespr_d,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	#-$300,yspeed(a0)
	moveq	#0,d0
	move.b	mstno(a0),d0
	addq.b	#2,d0
	move.b	d0,patno(a0)
	move.l	#itempat,a1
	add.b	d0,d0
	adda.w	(a1,d0.w),a1
	addq.w	#1,a1
	move.l	a1,patbase(a0)
item2move:
	tst.w	yspeed(a0)
	bpl.w	?jump
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.w	#30-1,pattim(a0)
	;
	move.b	mstno(a0),d0
	cmpi.b	#1,d0
	bne.b	?jump2
*hazure
	rts
?jump2:
	cmpi.b	#2,d0
	bne.b	?jump3
*1up
?1up:
	addq.b	#1,pl_suu
	addq.b	#1,pl_suu_f
	move.w	#$88,d0
	jmp	bgmset
?jump3:
	cmpi.b	#3,d0
	bne.b	?jump4
*speed up
	move.b	#1,plpower_s
	move.w	#20*60,playerwk+speeduptimer
	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
	move.w	#$e2,d0			*sound speed up
	jmp	bgmset
?jump4:
	cmpi.b	#4,d0
	bne.b	?jump5
*baria
	move.b	#1,plpower_b
	move.b	#baria_act,actwk06
	move.w	#$af,d0
	jmp	bgmset
?jump5:
	cmpi.b	#5,d0
	bne.b	?jump6
*muteki
	move.b	#1,plpower_m
	move.w	#20*60,playerwk+mutekitimer
	move.b	#baria_act,actwk08
	move.b	#1,actwk08+mstno
	move.b	#baria_act,actwk09
	move.b	#2,actwk09+mstno
	move.b	#baria_act,actwk0a
	move.b	#3,actwk0a+mstno
	move.b	#baria_act,actwk0b
	move.b	#4,actwk0b+mstno
	tst.b	bossstart
	bne.b	?jump55
	cmpi.w	#10+2,pl_air
	bls.b	?jump55
	move.w	#$87,d0
	jmp	bgmset
?jump55:
	rts
?jump6:
	cmpi.b	#6,d0
	bne.b	?jump7
*kane
	addi.w	#10,plring
	ori.b	#1,plring_f
*	cmpi.w	#50,plring
*	bcs.b	?jump61
*	bset.b	#0,plring_f2
*	beq.w	?1up
	cmpi.w	#100,plring
	bcs.b	?jump61
	bset.b	#1,plring_f2
	beq.w	?1up
	cmpi.w	#200,plring
	bcs.b	?jump61
	bset.b	#2,plring_f2
	beq.w	?1up
?jump61:
	move.w	#$b5,d0
	jmp	bgmset
?jump7:
	cmpi.b	#7,d0
	bne.b	?jump8
*super
	nop
?jump8:
*akuarangu
	rts
item2die:
	subq.w	#1,pattim(a0)
	bmi.w	frameout
	rts
;------------------------------------------------------------------------------
*	comment				@
atariridechk:
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	?end
	move.w	d1,d3
	add.w	d3,d3
	cmp.w	d3,d0
	bhi.b	?end
	move.b	sprvs(a1),d3
	ext.w	d3
	add.w	d3,d2
	move.w	yposi(a1),d3
	sub.w	yposi(a0),d3
	add.w	d2,d3
	bmi.b	?end
	add.w	d2,d2
	cmp.w	d2,d3
	bcc.b	?end

	tst.b	playerflag
	bmi.b	?end
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?end
	tst.w	editmode
	bne.b	?end

	cmp.w	d0,d1
	bcc.b	?jump
	add.w	d1,d1
	sub.w	d1,d0
?jump:
	cmpi.w	#$10,d3
	bcs.b	?rideon
?jump2:
	moveq	#1,d1
	rts
?end:
	moveq	#0,d1
	rts
?rideon:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	addq.w	#4,d1
	move.w	d1,d2
	add.w	d2,d2
	add.w	xposi(a1),d1
	sub.w	xposi(a0),d1
	bmi.b	?jump2
	cmp.w	d2,d1
	bcc.b	?jump2
	moveq	#-1,d1
	rts
*					@
;------------------------------------------------------------------------------
itemchg:
	dc.w	itemchg0-itemchg	*kara
	dc.w	itemchg1-itemchg	*hazure
	dc.w	itemchg2-itemchg	*1up
	dc.w	itemchg3-itemchg	*speed up
	dc.w	itemchg4-itemchg	*baria
	dc.w	itemchg5-itemchg	*muteki
	dc.w	itemchg6-itemchg	*kane
	dc.w	itemchg7-itemchg	*super
	dc.w	itemchg8-itemchg	*akuarangu
	dc.w	itemchg9-itemchg	*kowareru
itemchg0:
	dc.b	02-1	;timer
	dc.b	00,01,02,-1
itemchg1:	*hazure
	dc.b	02-1	;timer
	dc.b	00,03,03,01,03,03,02,03,03,-1
itemchg2:	*1up
	dc.b	02-1	;timer
	dc.b	00,04,04,01,04,04,02,04,04,-1
itemchg3:	*speed up
	dc.b	02-1	;timer
	dc.b	00,05,05,01,05,05,02,05,05,-1
itemchg4:	*baria
	dc.b	02-1	;timer
	dc.b	00,06,06,01,06,06,02,06,06,-1
itemchg5:	*muteki
	dc.b	02-1	;timer
	dc.b	00,07,07,01,07,07,02,07,07,-1
itemchg6:	*kane
	dc.b	02-1	;timer
	dc.b	00,08,08,01,08,08,02,08,08,-1
itemchg7:	*super
	dc.b	02-1	;timer
	dc.b	00,09,09,01,09,09,02,09,09,-1
itemchg8:	*akuarangu
	dc.b	02-1	;timer
	dc.b	00,10,10,01,10,10,02,10,10,-1
itemchg9:	*kowareru
	dc.b	03-1	;timer
	dc.b	00,01,02,11,-2,01
;------------------------------------------------------------------------------
itempat:
	dc.w	itemsp0-itempat
	dc.w	itemsp1-itempat
	dc.w	itemsp2-itempat
	dc.w	itemsp3-itempat
	dc.w	itemsp4-itempat
	dc.w	itemsp5-itempat
	dc.w	itemsp6-itempat
	dc.w	itemsp7-itempat
	dc.w	itemsp8-itempat
	dc.w	itemsp9-itempat
	dc.w	itemsp10-itempat
	dc.w	itemsp11-itempat

itemsp0	equ	$
; A01              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$ef,$0f,$00,$00,$f0

itemsp1	equ	$
; A02              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$10,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp2	equ	$
; A03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$14,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp3	equ	$
; HAZURE           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$18,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp4	equ	$
; 1UP              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$1c,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp5	equ	$
; SPED             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$24,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp6	equ	$
; BARIA            Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$28,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp7	equ	$
; MUTEKI           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$2c,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp8	equ	$
; KANE             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$30,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp9	equ	$
; SUPER            Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$34,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp10	equ	$
; MIZU             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f5,$05,$00,$20,$f8
	dc.b	$ef,$0f,$00,$00,$f0

itemsp11	equ	$
; AITEMO2          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$01

	dc.b	$ff,$0d,$00,$38,$f0

