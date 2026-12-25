	list off
	include	equ.lib
	include macro.lib
	list on

	.public	plawa,baria,backto,mizuhane,awasintbl,plairset
	.extern	actionsub,frameout,patchg,soundset,playdieset,jumpcolsub
	.extern	speedset2,random,sinset,actwkchk,awapat,bgmset,speedset

pldietimer	equ	$2c
plawacoliflag	equ	$2e
xposi_m		equ	$30
plawacounter	equ	$32
plawacounter2	equ	$34
plawaflag	equ	$36
plawatimer	equ	$38
plawatimer2	equ	$3a
plawatbladr	equ	$3c

dietimer	equ	$3a		;2: die timer
jumpflag	equ	$3c		;1: jumpflag
falltimer	equ	$3e		;2: fall timer
*	globals	on
;------------------------------------------------------------------------------
plawa:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	plawa_move_tbl(pc,d0.w),d1
	jmp	plawa_move_tbl(pc,d1.w)
plawa_move_tbl:
	dc.w	plawainit-plawa_move_tbl
	dc.w	plawamove-plawa_move_tbl
	dc.w	plawamove2-plawa_move_tbl
	dc.w	plawamove3-plawa_move_tbl
	dc.w	plawamove4-plawa_move_tbl
	dc.w	plawamaster-plawa_move_tbl
	dc.w	plawamove5-plawa_move_tbl
	dc.w	plawamove3-plawa_move_tbl
	dc.w	plawamove4-plawa_move_tbl
plawainit:
	addq.b	#word,r_no0(a0)
	move.l	#awapat,patbase(a0)
	move.w	#$8348,sproffset(a0)
	move.b	#af_scra+$80,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	userflag(a0),d0
	bpl.b	?jump
	addq.b	#word*4,r_no0(a0)
	move.l	#plawapat,patbase(a0)
	move.w	#$0440,sproffset(a0)
	andi.w	#$7f,d0
*	move.b	d0,plawacounter(a0)
	move.b	d0,plawacounter+1(a0)
	bra.w	plawamaster
?jump:
	move.b	d0,mstno(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	#-$88,yspeed(a0)
plawamove:
	lea	plawachg,a1
	jsr	patchg
plawamove2:
	move.w	waterposi,d0
	cmp.w	yposi(a0),d0
	bcs.b	?jump
?jump0:
	move.b	#word*3,r_no0(a0)
	addq.b	#7,mstno(a0)
	cmpi.b	#6+7,mstno(a0)
	beq.b	plawamove3
*	move.w	#$a348,sproffset(a0)
*	move.w	#$c2,d0
*	jsr	soundset
	bra.b	plawamove3
?jump:
*	move.b	direc(a0),d0
*	addq.b	#2,direc(a0)
*	jsr	sinset
*	asr.w	#6,d0

*	moveq	#0,d1
*	move.b	direc(a0),d1
*	lea	playposiwk,a1
*	move.b	d0,1(a1,d1.w)

	tst.b	watercoliflag
	beq.b	?jump2
	addq.w	#4,xposi_m(a0)
?jump2:
	move.b	direc(a0),d0
	addq.b	#1,direc(a0)
	andi.w	#$7f,d0
	lea	awasintbl,a1
	move.b	(a1,d0.w),d0
	ext.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)

	bsr.b	plawasub
	jsr	speedset2
	tst.b	actflg(a0)
	bpl.b	?frameout
	jmp	actionsub
?frameout:
	jmp	frameout
plawamove3:
	bsr.b	plawasub
	lea	plawachg,a1
	jsr	patchg
	jmp	actionsub
plawamove4:
	jmp	frameout
plawamove5:
	cmpi.w	#10+2,pl_air
	bhi.b	?frameout
	subq.w	#1,plawatimer(a0)
	bne.b	?jump2
*	move.w	#$a348,sproffset(a0)
	move.b	#word*7,r_no0(a0)
	addq.b	#7,mstno(a0)
*	move.w	#$c2,d0
*	jsr	soundset
	bra.b	plawamove3
?jump2:
	lea	plawachg,a1
	jsr	patchg
	tst.b	actflg(a0)
	bpl.b	?frameout
	jmp	actionsub
?frameout:
	jmp	frameout
plawasub:
	tst.w	plawatimer(a0)
	beq.b	?jump2
	subq.w	#1,plawatimer(a0)
	bne.b	?jump2
	cmpi.b	#7,mstno(a0)
	bcc.b	?jump2
	move.w	#15,plawatimer(a0)
	clr.w	yspeed(a0)
*	move.w	#$a348,sproffset(a0)
	move.b	#af_nomal+$80,actflg(a0)
	move.w	xposi(a0),d0
	sub.w	scra_h_posit,d0
	addi.w	#$80,d0
	move.w	d0,hposi(a0)
	move.w	yposi(a0),d0
	sub.w	scra_v_posit,d0
	addi.w	#$80,d0
	move.w	d0,vposi(a0)
	move.b	#word*6,r_no0(a0)
?jump2:
	rts
awasintbl:
	dc.b	$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$02,$02,$02,$02,$02
	dc.b	$02,$02,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03
	dc.b	$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$02
*	dc.b	$04,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$02
	dc.b	$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00
	dc.b	$00,$FF,$FF,$FF,$FF,$FF,$FE,$FE,$FE,$FE,$FE,$FD,$FD,$FD,$FD,$FD
	dc.b	$FD,$FD,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC
	dc.b	$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FD
	dc.b	$FD,$FD,$FD,$FD,$FD,$FD,$FE,$FE,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$FF
*91/05/15 y.naka
	dc.b	$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$02,$02,$02,$02,$02
	dc.b	$02,$02,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03
	dc.b	$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$02
*	dc.b	$04,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$02
	dc.b	$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00
	dc.b	$00,$FF,$FF,$FF,$FF,$FF,$FE,$FE,$FE,$FE,$FE,$FD,$FD,$FD,$FD,$FD
	dc.b	$FD,$FD,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC
	dc.b	$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FD
	dc.b	$FD,$FD,$FD,$FD,$FD,$FD,$FE,$FE,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$FF
;------------------------------------------------------------------------------
plawamaster:
	tst.w	pldietimer(a0)
	bne.w	?pldie
	cmpi.b	#word*3,playerwk+r_no0
	bcc.w	?end
	btst.b	#cd_water,playerwk+cddat
	beq.w	?end
	subq.w	#1,plawatimer(a0)
	bpl.w	?jump
	move.w	#60-1,plawatimer(a0)
	move.w	#1,plawaflag(a0)
	jsr	random
	andi.w	#$01,d0
	move.b	d0,plawacounter2(a0)
	move.w	pl_air,d0
	cmpi.w	#25,d0
	beq.b	?jmp
	cmpi.w	#20,d0
	beq.b	?jmp
	cmpi.w	#15,d0
	beq.b	?jmp
	cmpi.w	#12,d0
	bhi.b	?jmp3
	bne.b	?jmp0
	move.w	#$92,d0
	jsr	bgmset
?jmp0:
	subq.b	#1,plawacounter(a0)
	bpl.b	?jmp3
	move.b	plawacounter+1(a0),plawacounter(a0)
	bset.b	#7,plawaflag(a0)
	bra.b	?jmp3
?jmp:
	move.w	#$c2,d0
	jsr	soundset
?jmp3:
	subq.w	#1,pl_air
	bcc.w	?jump0
	bsr.w	plairset
	move.b	#$81,playerflag
	move.w	#$b2,d0
	jsr	soundset
	move.b	#10,plawacounter2(a0)
	move.w	#1,plawaflag(a0)
	move.w	#2*60,pldietimer(a0)

	movea.l	a0,-(sp)
	lea	playerwk,a0
	bsr.w	jumpcolsub
	move.b	#23,mstno(a0)
	bset.b	#cd_jump,cddat(a0)
	bset.b	#7,sproffset(a0)
	move.w	#00000,yspeed(a0)
	move.w	#00000,xspeed(a0)
	move.w	#00000,mspeed(a0)
	move.b	#1,scroll_start
	movea.l	(sp)+,a0
	rts
?pldie:
	subq.w	#1,pldietimer(a0)
*	bne.b	?jump
	bne.b	?pldie2
*	move.w	#1,gameflag
	move.b	#word*3,playerwk+r_no0
	comment				@
	movea.l	a0,-(sp)
	lea	playerwk,a0
	move.b	#word*4,r_no0(a0)
	move.w	#2*60,dietimer(a0)
*	movea.l	a0,-(sp)
*	lea	playerwk,a0
*	move.b	#word*3,r_no0(a0)
*	bsr.w	jumpcolsub
*	bset.b	#cd_jump,cddat(a0)
*	bset.b	#7,sproffset(a0)
*	clr.w	xspeed(a0)
*	clr.w	yspeed(a0)
*	clr.w	mspeed(a0)
	movea.l	(sp)+,a0
					@
	rts
?pldie2:
	movea.l	a0,-(sp)
	lea	playerwk,a0
	jsr	speedset2
	addi.w	#$0010,yspeed(a0)
	movea.l	(sp)+,a0
	bra.b	?jump

?jump0:
	bra.b	?jump2
?jump:
	tst.w	plawaflag(a0)
	beq.w	?jump99
	subq.w	#1,plawatimer2(a0)
	bpl.w	?jump99
?jump2:
	jsr	random
	andi.w	#$0f,d0
	move.w	d0,plawatimer2(a0)
	jsr	actwkchk
	bne.w	?worknai		;z=0:ok	z=1:no
	move.b	#plawa_act,actno(a1)
	move.w	playerwk+xposi,xposi(a1)
	moveq	#6,d0
	btst.b	#cd_right,playerwk+cddat
	beq.b	?jump3
	neg.w	d0
	move.b	#$40,direc(a1)
?jump3:
	add.w	d0,xposi(a1)
	move.w	playerwk+yposi,yposi(a1)
	move.b	#6,userflag(a1)
	tst.w	pldietimer(a0)
	beq.w	?jump6
	andi.w	#7,plawatimer2(a0)
	addi.w	#0,plawatimer2(a0)
*	move.w	playerwk+xposi,xposi(a1)
	move.w	playerwk+yposi,d0
	subi.w	#12,d0
	move.w	d0,yposi(a1)
	jsr	random
	move.b	d0,direc(a1)
	move.w	gametimer,d0
	andi.b	#3,d0
	bne.b	?jump5
	move.b	#14,userflag(a1)
	bra.b	?jump5
?jump6:
	btst.b	#7,plawaflag(a0)
	beq.b	?jump5
	move.w	pl_air,d2
	lsr.w	#1,d2
	jsr	random
	andi.w	#3,d0
	bne.b	?jump4
	bset.b	#6,plawaflag(a0)
	bne.b	?jump5
	move.b	d2,userflag(a1)
	move.w	#28,plawatimer(a1)
?jump4:
	tst.b	plawacounter2(a0)
	bne.b	?jump5
	bset.b	#6,plawaflag(a0)
	bne.b	?jump5
	move.b	d2,userflag(a1)
	move.w	#28,plawatimer(a1)
?jump5:
*?worknai:
	subq.b	#1,plawacounter2(a0)
	bpl.b	?jump99
	clr.w	plawaflag(a0)
?jump99:
*	cmpi.w	#30,pl_air
*	bcc.b	?end
*	move.w	playerwk+xposi,d0
*	addi.w	#$0000,d0
*	move.w	d0,xposi(a0)
*	move.w	playerwk+yposi,d0
*	addi.w	#$0000,d0
*	move.w	d0,yposi(a0)
*	move.b	playerwk+cddat,cddat(a0)
*	jmp	actionsub
?end:
?worknai:
	rts

plairset:
	cmpi.w	#10+2,pl_air
	bhi.b	?jump2
	move.w	#$82,d0
	cmpi.w	#$103,stageno
	bne.b	?jump
	move.w	#$86,d0
?jump:
	tst.b	plpower_m		*player power muteki
	beq.b	?jump1
	move.w	#$87,d0
?jump1:
	tst.b	bossstart
	beq.b	?jump3
	move.w	#$8c,d0			; boss bgm set
?jump3:
	jsr	bgmset
?jump2:
	move.w	#30,pl_air
	clr.b	actwk0d+plawacounter
*	move.b	actwk0d+plawacounter+1,actwk0d+plawacounter
	rts
;------------------------------------------------------------------------------
plawachg:
	dc.w	plawachg0-plawachg,plawachg1-plawachg
	dc.w	plawachg2-plawachg,plawachg3-plawachg
	dc.w	plawachg4-plawachg,plawachg5-plawachg
	dc.w	plawachg6-plawachg,plawachg7-plawachg
	dc.w	plawachg8-plawachg,plawachg9-plawachg
	dc.w	plawachg10-plawachg,plawachg11-plawachg
	dc.w	plawachg12-plawachg,plawachg13-plawachg
	dc.w	plawachg14-plawachg
plawachg0:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,09,13,-4
plawachg1:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,12,18,-4
plawachg2:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,12,17,-4
plawachg3:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,11,16,-4
plawachg4:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,09,15,-4
plawachg5:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,10,14,-4
plawachg6:
	dc.b	15-1	;timer
	dc.b	00,01,02,-4
plawachg7:
	dc.b	08-1	;timer
	dc.b	22,13,22,13,22,13,-4
plawachg8:
	dc.b	08-1	;timer
	dc.b	22,18,22,18,22,18,-4
plawachg9:
	dc.b	08-1	;timer
	dc.b	22,17,22,17,22,17,-4
plawachg10:
	dc.b	08-1	;timer
	dc.b	22,16,22,16,22,16,-4
plawachg11:
	dc.b	08-1	;timer
	dc.b	22,15,22,15,22,15,-4
plawachg12:
	dc.b	08-1	;timer
	dc.b	22,14,22,14,22,14,-4
plawachg13:
	dc.b	15-1	;timer
	dc.b	-4
plawachg14:
	dc.b	15-1	;timer
	dc.b	01,02,03,04,-4
;------------------------------------------------------------------------------
plawapat:
	dc.w	plawasp0-plawapat
plawasp0	equ	$
; S01              Ｈサイズ 032 Ｖサイズ 024
	dc.b	$01

	dc.b	$e8,$0e,$00,$00,$f2

;------------------------------------------------------------------------------
mutekino	equ	$30
;------------------------------------------------------------------------------
baria:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	baria_move_tbl(pc,d0.w),d1
	jmp	baria_move_tbl(pc,d1.w)
baria_move_tbl:
	dc.w	bariainit-baria_move_tbl
	dc.w	bariamove-baria_move_tbl
	dc.w	mutekimove-baria_move_tbl
bariainit:
	addq.b	#word,r_no0(a0)
	move.l	#bariapat,patbase(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
	tst.b	mstno(a0)
	bne.b	?muteki
	move.w	#$0541,sproffset(a0)
	rts
?muteki:
	addq.b	#word,r_no0(a0)
	move.w	#$055c,sproffset(a0)
	rts
bariamove:
	tst.b	plpower_m
	bne.b	?jump
	tst.b	plpower_b
	beq.b	?end
	move.w	playerwk+xposi,xposi(a0)
	move.w	playerwk+yposi,yposi(a0)
	move.b	playerwk+cddat,cddat(a0)
	lea	bariachg,a1
	jsr	patchg
	jmp	actionsub
?jump:
	rts
?end:
	jmp	frameout
mutekimove:
	tst.b	plpower_m
	beq.b	?end
	move.w	plposiwkadr,d0
	move.b	mstno(a0),d1
	subq.b	#1,d1
	bra.b	?jump0

	lsl.b	#4,d1
	add.b	#4,d1
	sub.b	d1,d0
	move.b	mutekino(a0),d1
	sub.b	d1,d0
	addq.b	#4,d1
	andi.b	#4*4-1,d1
	move.b	d1,mutekino(a0)
	bra.b	?jump2
?jump0:
	lsl.b	#3,d1
	move.b	d1,d2
	add.b	d1,d1
	add.b	d2,d1
	add.b	#4,d1
	sub.b	d1,d0
	move.b	mutekino(a0),d1
	sub.b	d1,d0
	addq.b	#4,d1
	cmpi.b	#6*4,d1
	bcs.b	?jump
	moveq	#0,d1
?jump:
	move.b	d1,mutekino(a0)
?jump2:
	lea	playposiwk,a1
	lea	(a1,d0.w),a1
	move.w	(a1)+,xposi(a0)
	move.w	(a1)+,yposi(a0)
	move.b	playerwk+cddat,cddat(a0)
	lea	bariachg,a1
	jsr	patchg
	jmp	actionsub
?end:
	jmp	frameout
;------------------------------------------------------------------------------
backtotimer	equ	$30
backto:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	backto_move_tbl(pc,d0.w),d1
	jmp	backto_move_tbl(pc,d1.w)
backto_move_tbl:
	dc.w	backtoinit-backto_move_tbl
	dc.w	backtomove-backto_move_tbl
	dc.w	backtoend-backto_move_tbl
backtoinit:
	tst.l	divdevwk+0
	beq.b	?jump
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.l	#backtopat,patbase(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$70/2,sprhsize(a0)
	move.w	#$0541,sproffset(a0)
	move.w	#02*60,backtotimer(a0)
backtomove:
	move.w	playerwk+xposi,xposi(a0)
	move.w	playerwk+yposi,yposi(a0)
	move.b	playerwk+cddat,cddat(a0)
	lea	backtochg,a1
	jsr	patchg
	cmpi.b	#2,patno(a0)
	bne.b	?jump
	tst.b	playerwk+actno
	beq.b	?jump
	move.b	#0,playerwk+actno
	move.w	#$a8,d0
	jsr	soundset
?jump:
	jmp	actionsub
backtoend:
	subq.w	#1,backtotimer(a0)
	bne.b	?jump
	move.b	#play00_act,playerwk+actno
	jmp	frameout
?jump:
	rts
;------------------------------------------------------------------------------
mizuhane:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	mizuhane_move_tbl(pc,d0.w),d1
	jmp	mizuhane_move_tbl(pc,d1.w)
mizuhane_move_tbl:
	dc.w	mizuhaneinit-mizuhane_move_tbl
	dc.w	mizuhanemove-mizuhane_move_tbl
	dc.w	mizuhaneend-mizuhane_move_tbl
mizuhaneinit:
	addq.b	#word,r_no0(a0)
	move.l	#mizuhanepat,patbase(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
	move.w	#$4259,sproffset(a0)
	move.w	playerwk+xposi,xposi(a0)
mizuhanemove:
	move.w	waterposi,yposi(a0)
	lea	mizuhanechg,a1
	jsr	patchg
*	move.w	#$aa,d0
*	jsr	soundset
	jmp	actionsub
mizuhaneend:
	jmp	frameout
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
bariachg:
	dc.w	bariachg0-bariachg
	dc.w	bariachg1-bariachg
	dc.w	bariachg2-bariachg
	dc.w	bariachg3-bariachg
	dc.w	bariachg4-bariachg
bariachg0:
	dc.b	02-1	;timer
	dc.b	01,00,02,00,03,00,-1
bariachg1:
	dc.b	06-1	;timer
	dc.b	04,05,06,07,-1
bariachg2:
	dc.b	01-1	;timer
	dc.b	04,04,00,04,04,00,05,05,00,05,05,00
	dc.b	06,06,00,06,06,00,07,07,00,07,07,00,-1
bariachg3:
	dc.b	01-1	;timer
	dc.b	04,04,00,04,00,00,05,05,00,05,00,00
	dc.b	06,06,00,06,00,00,07,07,00,07,00,00,-1
bariachg4:
	dc.b	01-1	;timer
	dc.b	04,00,00,04,00,00,05,00,00,05,00,00
	dc.b	06,00,00,06,00,00,07,00,00,07,00,00,-1

;------------------------------------------------------------------------------
bariapat:
	dc.w	bariasp0-bariapat
	dc.w	bariasp1-bariapat
	dc.w	bariasp2-bariapat
	dc.w	bariasp3-bariapat
	dc.w	mutekisp0-bariapat
	dc.w	mutekisp1-bariapat
	dc.w	mutekisp2-bariapat
	dc.w	mutekisp3-bariapat

bariasp1	equ	$
; B01              Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$00,$e8
	dc.b	$e8,$0a,$00,$09,$00
bariasp0	equ	$
	dc.b	$00,$0a,$10,$00,$e8
	dc.b	$00,$0a,$10,$09,$00

bariasp2	equ	$
; B02              Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$08,$12,$e8+1
	dc.b	$e8,$0a,$00,$12,$00
	dc.b	$00,$0a,$18,$12,$e8+1
	dc.b	$00,$0a,$10,$12,$00

bariasp3	equ	$
; B03              Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$08,$09,$e8
	dc.b	$e8,$0a,$08,$00,$00
	dc.b	$00,$0a,$18,$09,$e8
	dc.b	$00,$0a,$18,$00,$00

;------------------------------------------------------------------------------
*mutekipat:
*	dc.w	mutekisp0-mutekipat
*	dc.w	mutekisp1-mutekipat
*	dc.w	mutekisp2-mutekipat
*	dc.w	mutekisp3-mutekipat
mutekisp0	equ	$
; 1                Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$00,$e8
	dc.b	$e8,$0a,$00,$09,$00
	dc.b	$00,$0a,$18,$09,$e8
	dc.b	$00,$0a,$18,$00,$00

mutekisp1	equ	$
; 2                Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$08,$09,$e8
	dc.b	$e8,$0a,$08,$00,$00
	dc.b	$00,$0a,$10,$00,$e8
	dc.b	$00,$0a,$10,$09,$00

mutekisp2	equ	$
; 3                Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$00,$12,$e8
	dc.b	$e8,$0a,$00,$1b,$00
	dc.b	$00,$0a,$18,$1b,$e8
	dc.b	$00,$0a,$18,$12,$00

mutekisp3	equ	$
; 4                Ｈサイズ 048 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0a,$08,$1b,$e8
	dc.b	$e8,$0a,$08,$12,$00
	dc.b	$00,$0a,$10,$12,$e8
	dc.b	$00,$0a,$10,$1b,$00

;------------------------------------------------------------------------------
backtochg:
	dc.w	backtochg0-backtochg
backtochg0:
	dc.b	06-1	;timer
	dc.b	00,01,00,01,00,07,01,07,02,07,03,07,04,07,05,07,06,07,-4
;------------------------------------------------------------------------------
backtopat:
	dc.w	backtosp0-backtopat
	dc.w	backtosp1-backtopat
	dc.w	backtosp2-backtopat
	dc.w	backtosp3-backtopat
	dc.w	backtosp4-backtopat
	dc.w	backtosp5-backtopat
	dc.w	backtosp6-backtopat
	dc.w	backtosp7-backtopat
backtosp0	equ	$
; 1                Ｈサイズ 032 Ｖサイズ 040
	dc.b	$03

	dc.b	$fc-4,$00,$00,$00,$08
	dc.b	$04-4,$04,$00,$01,$00
	dc.b	$0c-4,$00,$10,$00,$08

backtosp1	equ	$
; 2                Ｈサイズ 032 Ｖサイズ 048
	dc.b	$03

	dc.b	$f0,$0d,$00,$03,$f0
	dc.b	$00,$0c,$00,$0b,$f0
	dc.b	$08,$0d,$10,$03,$f0

backtosp2	equ	$
; 3                Ｈサイズ 040 Ｖサイズ 056
	dc.b	$05

	dc.b	$e4,$0e,$00,$0f,$f4
	dc.b	$ec,$02,$00,$1b,$ec
	dc.b	$fc,$0c,$00,$1e,$f4
	dc.b	$04,$0e,$10,$0f,$f4
	dc.b	$04,$01,$10,$1b,$ec

backtosp3	equ	$
; 4                Ｈサイズ 080 Ｖサイズ 048
	dc.b	$09

	dc.b	$f0,$08,$00,$22,$e0+$18
	dc.b	$f8,$0e,$00,$25,$d8+$18
	dc.b	$10,$08,$00,$31,$d8+$18
	dc.b	$00,$05,$00,$34,$10
	dc.b	$f8,$00,$08,$25,$10
	dc.b	$f0,$00,$18,$36,$00+$18
	dc.b	$f8,$00,$18,$25,$08+$18
	dc.b	$00,$00,$08,$25,$10+$18
	dc.b	$f8,$00,$00,$25,$18+$18

backtosp4	equ	$
; 5                Ｈサイズ 088 Ｖサイズ 048
	dc.b	$12

	dc.b	$00,$00,$18,$25,$d4+$1c
	dc.b	$f8,$04,$00,$38,$dc+$1c
	dc.b	$f0,$00,$00,$26,$08
	dc.b	$00,$00,$00,$25,$00
	dc.b	$08,$00,$18,$25,$dc+$1c
	dc.b	$10,$00,$10,$26,$00
	dc.b	$08,$00,$10,$38,$08
	dc.b	$f8,$00,$00,$29,$10
	dc.b	$00,$00,$00,$26,$10
	dc.b	$00,$00,$00,$2d,$18
	dc.b	$08,$00,$08,$26,$18
	dc.b	$08,$00,$00,$29,$04+$1c
	dc.b	$f8,$00,$00,$26,$04+$1c
	dc.b	$f8,$00,$00,$2d,$0c+$1c
	dc.b	$00,$00,$00,$3a,$0c+$1c
	dc.b	$f8,$00,$18,$26,$14+$1c
	dc.b	$00,$00,$10,$25,$1c+$1c
	dc.b	$f8,$00,$10,$25,$24+$1c

backtosp5	equ	$
; 6                Ｈサイズ 104 Ｖサイズ 048
	dc.b	$11

	dc.b	$f8,$00,$08,$25,$00
	dc.b	$f0,$00,$00,$38,$10
	dc.b	$10,$00,$08,$25,$00
	dc.b	$00,$00,$18,$25,$10
	dc.b	$08,$00,$10,$25,$18
	dc.b	$f8,$00,$18,$25,$20
	dc.b	$00,$00,$10,$26,$04+$24
	dc.b	$f8,$00,$10,$25,$0c+$24
	dc.b	$00,$00,$00,$25,$0c+$24
	dc.b	$08,$00,$08,$25,$0c+$24
	dc.b	$00,$00,$08,$26,$14+$24
	dc.b	$08,$00,$00,$29,$14+$24
	dc.b	$f8,$00,$08,$26,$1c+$24
	dc.b	$00,$00,$00,$2d,$1c+$24
	dc.b	$f8,$00,$08,$25,$24+$24
	dc.b	$00,$00,$00,$25,$24+$24
	dc.b	$00,$00,$10,$25,$2c+$24

backtosp6	equ	$
; 7                Ｈサイズ 112 Ｖサイズ 040
	dc.b	$09

	dc.b	$fc,$00,$08,$26,$08+$28
	dc.b	$04,$00,$08,$25,$00+$28
	dc.b	$04,$00,$10,$27,$10+$28
	dc.b	$04,$00,$08,$26,$18+$28
	dc.b	$fc,$00,$10,$25,$18+$28
	dc.b	$fc,$00,$10,$26,$20+$28
	dc.b	$0c,$00,$08,$27,$20+$28
	dc.b	$04,$00,$18,$26,$28+$28
	dc.b	$04
backtosp7	equ	$
	dc.b	$00,$08,$27,$30+$28

;------------------------------------------------------------------------------
mizuhanechg:
	dc.w	mizuhanechg0-mizuhanechg
mizuhanechg0:
	dc.b	05-1	;timer
	dc.b	00,01,02,-4
;------------------------------------------------------------------------------
mizuhanepat:
	dc.w	mizuhanesp0-mizuhanepat
	dc.w	mizuhanesp1-mizuhanepat
	dc.w	mizuhanesp2-mizuhanepat
mizuhanesp0	equ	$
; P_S1             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$00-$0e+$100,$04,$00,$6d,$f8
	dc.b	$08-$0e+$100,$0c,$00,$6f,$f0

mizuhanesp1	equ	$
; P_S2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0-$0e,$00,$00,$73,$f8
	dc.b	$f8-$0e,$0e,$00,$74,$f0

mizuhanesp2	equ	$
; P_S3             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0-$0e,$0f,$00,$80,$f0


	comment				@
mizuhanesp0	equ	$
; S01              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$00-$0e+$100,$04,$00,$00,$f8
	dc.b	$08-$0e+$100,$0c,$00,$02,$f0

mizuhanesp1	equ	$
; S02              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0-$0e,$00,$00,$06,$f8
	dc.b	$f8-$0e,$0e,$00,$07,$f0

mizuhanesp2	equ	$
; S03              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0-$0e,$0f,$00,$13,$f0
					@
;------------------------------------------------------------------------------
