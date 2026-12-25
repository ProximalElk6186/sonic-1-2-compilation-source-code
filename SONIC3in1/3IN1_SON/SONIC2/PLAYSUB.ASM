;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	plawa,baria,muteki,plefect,awasintbl,plairset,ssfx
	xref	actionsub,frameout,patchg,soundset,playdieset,jumpcolsub,dualmodesub
	xref	speedset2,random,sinset,actwkchk,awapat,bgmset,speedset,actionsub3
	xref	plefectcg,dmactrset,awanocg,awapat2,dualmodesub2

pldietimer	equ	$2c
patno_aw	equ	$2e
xposi_m		equ	$30
plawacounter	equ	$32
plawacounter2	equ	$34
plawaflag	equ	$36
plawatimer	equ	$38
plawatimer2	equ	$3a
playerwkadr	equ	$3c

aircnt		equ	$28		;1: air
dashmode	equ	$39		;1: dash mode
dietimer	equ	$3a		;2: die timer
jumpflag	equ	$3c		;1: jumpflag
plpower		equ	$2b		;1: player power

plpower_bb	equ	0		; player power baria
plpower_mb	equ	1		; player power muteki
plpower_sb	equ	2		; player power speedup
plpower_ab	equ	3		; player power akuarangu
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
	dc.w	plawamove6-plawa_move_tbl
	dc.w	plawamove4-plawa_move_tbl
plawainit:
	addq.b	#word,r_no0(a0)
	move.l	#awapat,patbase(a0)
	tst.b	playerwkadr+3(a0)
	beq.b	?jump0
	move.l	#awapat2,patbase(a0)
?jump0:
	move.w	#$855b,sproffset(a0)
	move.b	#af_scra+$80,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	userflag(a0),d0
	bpl.b	?jump
	addq.b	#word*4,r_no0(a0)
	andi.w	#$7f,d0
*	move.b	d0,plawacounter(a0)
	move.b	d0,plawacounter+1(a0)
	bra.w	plawamaster
?jump:
	move.b	d0,mstno(a0)
*	bsr.w	dualmodesub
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
	bcs.b	plawamove3
	move.b	#6+7,mstno(a0)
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
plawamove6:
	movea.l	playerwkadr(a0),a2
	cmpi.b	#10+2,aircnt(a2)
	bhi.b	plawamove4
plawamove3:
	bsr.b	plawasub
	lea	plawachg,a1
	jsr	patchg
	jmp	actionsub
plawamove4:
	jmp	frameout
plawamove5:
	movea.l	playerwkadr(a0),a2
	cmpi.b	#10+2,aircnt(a2)
	bhi.b	?frameout
	subq.w	#1,plawatimer(a0)
	bne.b	?jump2
	move.b	#word*7,r_no0(a0)
	addq.b	#7,mstno(a0)
*	move.w	#$c2,d0
*	jsr	soundset
	bra.b	plawamove3
?jump2:
	lea	plawachg,a1
	jsr	patchg
	bsr.w	plawawrt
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
*91/05/15 y?naka
	dc.b	$00,$00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$02,$02,$02,$02,$02
	dc.b	$02,$02,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03
	dc.b	$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$02
*	dc.b	$04,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$02
	dc.b	$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00
	dc.b	$00,$FF,$FF,$FF,$FF,$FF,$FE,$FE,$FE,$FE,$FE,$FD,$FD,$FD,$FD,$FD
	dc.b	$FD,$FD,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC
	dc.b	$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FC,$FD
	dc.b	$FD,$FD,$FD,$FD,$FD,$FD,$FE,$FE,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$FF
;;;	even
;------------------------------------------------------------------------------
plawawrt:
	moveq	#0,d1
	move.b	patno(a0),d1
	cmpi.b	#8,d1
	bcs.b	?end
	cmpi.b	#14,d1
	bcc.b	?end
	cmp.b	patno_aw(a0),d1
	beq.b	?end
	move.b	d1,patno_aw(a0)
	subq.w	#8,d1
	move.w	d1,d0
	add.w	d1,d1
	add.w	d0,d1
	lsl.w	#6,d1
	addi.l	#awanocg,d1
	move.w	#$49c*$20,d2
	tst.b	playerwkadr+3(a0)
	beq.b	?jump
	move.w	#$48c*$20,d2
?jump:
	move.w	#$0060,d3
	jsr	dmactrset
?end:
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
playerflag	equ	$2a		;1: playerflag
plawamaster:
	movea.l	playerwkadr(a0),a2

	tst.w	pldietimer(a0)
	bne.w	?pldie
	cmpi.b	#word*3,r_no0(a2)
	bcc.w	?end
	btst.b	#cd_water,cddat(a2)
	beq.w	?end
	subq.w	#1,plawatimer(a0)
	bpl.w	?jump
	move.w	#60-1,plawatimer(a0)
	move.w	#1,plawaflag(a0)
	jsr	random
	andi.w	#$01,d0
	move.b	d0,plawacounter2(a0)
	moveq	#0,d0
	move.b	aircnt(a2),d0
	cmpi.w	#25,d0
	beq.b	?jmp
	cmpi.w	#20,d0
	beq.b	?jmp
	cmpi.w	#15,d0
	beq.b	?jmp
	cmpi.w	#12,d0
	bhi.b	?jmp3
	bne.b	?jmp0
	tst.b	playerwkadr+3(a0)
	bne.b	?jmp0
	move.w	#$9f,d0
	jsr	bgmset
?jmp0:
	subq.b	#1,plawacounter(a0)
	bpl.b	?jmp3
	move.b	plawacounter+1(a0),plawacounter(a0)
	bset.b	#7,plawaflag(a0)
	bra.b	?jmp3
?jmp:
	tst.b	playerwkadr+3(a0)
	bne.b	?jmp3
	move.w	#$c2,d0			;po pooo n
	jsr	soundset
?jmp3:
	subq.b	#1,aircnt(a2)
	bcc.w	?jump0
	move.b	#$81,playerflag(a2)
	move.w	#$b2,d0			;gobo gobo sound
	jsr	soundset
	move.b	#10,plawacounter2(a0)
	move.w	#1,plawaflag(a0)
	move.w	#2*60,pldietimer(a0)
	movea.l	a2,a1
	bsr.w	plairset

	move.l	a0,-(sp)
	movea.l	a2,a0
	bsr.w	jumpcolsub
	move.b	#23,mstno(a0)
	bset.b	#cd_jump,cddat(a0)
	bset.b	#7,sproffset(a0)
	move.w	#00000,yspeed(a0)
	move.w	#00000,xspeed(a0)
	move.w	#00000,mspeed(a0)
	movea.l	(sp)+,a0
	cmpa.w	#playerwk.and.$ffff,a2	;@@@	cmpa.w	#playerwk,a2
	bne.b	?jmp4
	move.b	#1,scroll_start
?jmp4:
	rts
?pldie:
	subq.w	#1,pldietimer(a0)
	bne.b	?pldie2
	move.b	#word*3,r_no0(a2)
	rts
?pldie2:
	move.l	a0,-(sp)
	movea.l	a2,a0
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
	addq.w	#8,d0
	move.w	d0,plawatimer2(a0)
	jsr	actwkchk
	bne.w	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	move.w	xposi(a2),xposi(a1)
	moveq	#6,d0
	btst.b	#cd_right,cddat(a2)
	beq.b	?jump3
	neg.w	d0
	move.b	#$40,direc(a1)
?jump3:
	add.w	d0,xposi(a1)
	move.w	yposi(a2),yposi(a1)
	move.l	playerwkadr(a0),playerwkadr(a1)
	move.b	#6,userflag(a1)
	tst.w	pldietimer(a0)
	beq.w	?jump6
	andi.w	#7,plawatimer2(a0)
	addi.w	#0,plawatimer2(a0)
*	move.w	xposi(a2),xposi(a1)
	move.w	yposi(a2),d0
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
	moveq	#0,d2
	move.b	aircnt(a2),d2
	cmpi.b	#12,d2
	bcc.b	?jump5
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
?end:
?worknai:
	rts

plairset:
	cmpi.b	#10+2,aircnt(a1)
	bhi.b	?jump2
	cmpi.w	#playerwk.and.$ffff,a1	;@@@	cmpi.w	#playerwk,a1
	bne.b	?jump2
	move.w	nowbgm,d0
	btst.b	#plpower_mb,plpower(a1)	*player power muteki
	beq.b	?jump1
	move.w	#$97,d0
?jump1:
	tst.b	ssonicflag
	beq.w	?jump0
	move.w	#$96,d0
?jump0:
	tst.b	bossstart
	beq.b	?jump3
	move.w	#$93,d0			; boss bgm set
?jump3:
	jsr	bgmset
?jump2:
	move.b	#30,aircnt(a1)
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
	dc.b	00,01,02,03,04,08,08,-4
plawachg1:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,09,09,-4
plawachg2:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,10,10,-4
plawachg3:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,11,11,-4
plawachg4:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,12,12,-4
plawachg5:
	dc.b	06-1	;timer
	dc.b	00,01,02,03,04,13,13,-4
plawachg6:
	dc.b	15-1	;timer
	dc.b	00,01,02,-4
plawachg7:
	dc.b	08-1	;timer
	dc.b	16,08,16,08,16,08,-4
plawachg8:
	dc.b	08-1	;timer
	dc.b	16,09,16,09,16,09,-4
plawachg9:
	dc.b	08-1	;timer
	dc.b	16,10,16,10,16,10,-4
plawachg10:
	dc.b	08-1	;timer
	dc.b	16,11,16,11,16,11,-4
plawachg11:
	dc.b	08-1	;timer
	dc.b	16,12,16,12,16,12,-4
plawachg12:
	dc.b	08-1	;timer
	dc.b	16,13,16,13,16,13,-4
plawachg13:
	dc.b	15-1	;timer
	dc.b	-4
plawachg14:
	dc.b	15-1	;timer
	dc.b	01,02,03,04,-4
;;;	even
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
baria:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	baria_move_tbl(pc,d0.w),d1
	jmp	baria_move_tbl(pc,d1.w)
baria_move_tbl:
	dc.w	bariainit-baria_move_tbl
	dc.w	bariamove-baria_move_tbl
bariainit:
	addq.b	#word,r_no0(a0)
	move.l	#bariapat,patbase(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.w	#$04be,sproffset(a0)
	bsr.w	dualmodesub
bariamove:
	movea.w	actwkadr(a0),a2
	btst.b	#plpower_mb,plpower(a2)	*player power muteki
	bne.b	?jump2
	btst.b	#plpower_bb,plpower(a2)	*player power baria
	beq.b	?end
	move.w	xposi(a2),xposi(a0)
	move.w	yposi(a2),yposi(a0)
	move.b	cddat(a2),cddat(a0)
	andi.w	#$7fff,sproffset(a0)
	tst.w	sproffset(a2)
	bpl.b	?jump
	ori.w	#$8000,sproffset(a0)
?jump:
	lea	bariachg,a1
	jsr	patchg
	jmp	actionsub
?jump2:
	rts
?end:
	jmp	frameout
;------------------------------------------------------------------------------
;r_no0_ms	equ	$0a		;1: routin no 0
;sprhsize_ms	equ	$0e		;1: sprite hsize
;manysprcnt	equ	$0f		;1: many sprite counter
;sprpositbl	equ	$10		;48:6*8	xposi,yposi,actflg,patno

mutekicnt	equ	$1a		;$0b
mutekicnt2	equ	$04

jumpdirec	equ	$2b		;1: jump direction

muteki:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	muteki_move_tbl(pc,d0.w),d1
	jmp	muteki_move_tbl(pc,d1.w)
muteki_move_tbl:
	dc.w	mutekiinit-muteki_move_tbl
	dc.w	mutekimove0-muteki_move_tbl
	dc.w	mutekimove1-muteki_move_tbl
mutekitbl:
	dc.l	pctbl1
	dc.w	$000b
	dc.l	pctbl2
	dc.w	$160d
	dc.l	pctbl3
	dc.w	$2c0d
mutekiinit:
	moveq	#0,d2
	lea	mutekitbl-6(pc),a2
	lea	(a0),a1
	moveq	#4-1,d1
?loop:
	move.b	actno(a0),actno(a1)
	move.b	#word*2,r_no0_ms(a1)
	move.l	#mutekipat,patbase(a1)
	move.w	#$04de,sproffset(a1)
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	bset.b	#af_manyspr,actflg(a1)
	move.b	#$20/2,sprhsize_ms(a1)
	move.b	#2,manysprcnt(a1)
	move.w	actwkadr(a0),actwkadr(a1)
	move.b	d2,$36(a1)
	addq.w	#1,d2
	move.l	(a2)+,$30(a1)
	move.w	(a2)+,$34(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
	move.b	#word*1,r_no0_ms(a0)
	move.b	#4,$34(a0)
mutekimove0:
	movea.w	actwkadr(a0),a1
	btst.b	#plpower_mb,plpower(a1)	*player power muteki
	beq.w	frameout

	move.w	xposi(a1),d0
	move.w	d0,xposi(a0)
	move.w	yposi(a1),d1
	move.w	d1,yposi(a0)
	lea	sprpositbl(a0),a2

	lea	pctbl0(pc),a3
	moveq	#0,d5
?jmp0:
	move.w	$38(a0),d2
	move.b	(a3,d2.w),d5
	bpl.s	?jmp1
	clr.w	$38(a0)
	bra.s	?jmp0
?jmp1:
	addq.w	#1,$38(a0)

	lea	maru_tbl0(pc),a6
	move.b	$34(a0),d6
	jsr	get_maru(pc)
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	d5,(a2)+
	addi.w	#$20,d6
	jsr	get_maru(pc)
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	d5,(a2)+

	moveq	#$12,d0
	btst	#0,cddat(a1)
	beq.s	?jmp2
	neg.w	d0
?jmp2:
	add.b	d0,$34(a0)

	move.w	#$100/2,d0
	bra.w	actionsub3
mutekimove1:
	movea.w	actwkadr(a0),a1
	btst.b	#plpower_mb,plpower(a1)	*player power muteki
	beq.w	frameout

	cmpi.w	#2,playermode
	beq.s	?miles
	lea	plposiwkadr,a5
	lea	playposiwk,a6
	tst.b	actwkadr+1(a0)
	beq.s	?son
?miles:
	lea	plposiwkadr2,a5
	lea	playposiwk2,a6
?son:
	move.b	$36(a0),d1
	lsl.b	#2,d1
	move.w	d1,d2
	add.w	d1,d1
	add.w	d2,d1
	move.w	(a5),d0
	sub.b	d1,d0
	lea	(a6,d0.w),a2
	move.w	(a2)+,d0
	move.w	(a2)+,d1

	move.w	d0,xposi(a0)
	move.w	d1,yposi(a0)
	lea	sprpositbl(a0),a2

	movea.l	$30(a0),a3
?jmp0:
	move.w	$38(a0),d2
	move.b	(a3,d2.w),d5
	bpl.s	?jmp1
	clr.w	$38(a0)
	bra.s	?jmp0
?jmp1:
	swap	d5
	add.b	$35(a0),d2
	move.b	(a3,d2.w),d5
	addq.w	#1,$38(a0)

	lea	maru_tbl0(pc),a6
	move.b	$34(a0),d6
	jsr	get_maru(pc)
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	d5,(a2)+
	addi.w	#$20,d6
	swap	d5
	jsr	get_maru(pc)
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	d5,(a2)+

	moveq	#2,d0
	btst	#0,cddat(a1)
	beq.s	?jmp2
	neg.w	d0
?jmp2:
	add.b	d0,$34(a0)

	move.w	#$100/2,d0
	bra.w	actionsub3
get_maru:
	andi.w	#$3e,d6
	move.b	(a6,d6.w),d2
	move.b	1(a6,d6.w),d3
	ext.w	d2
	ext.w	d3
	add.w	d0,d2
	add.w	d1,d3
	rts

maru_tbl0:
	dc.b	$0F,$00,$0F,$03,$0E,$06,$0D,$08,$0B,$0B,$08,$0D,$06,$0E,$03,$0F
	dc.b	$00,$10,$FC,$0F,$F9,$0E,$F7,$0D,$F4,$0B,$F2,$08,$F1,$06,$F0,$03
	dc.b	$F0,$00,$F0,$FC,$F1,$F9,$F2,$F7,$F4,$F4,$F7,$F2,$F9,$F1,$FC,$F0
	dc.b	$FF,$F0,$03,$F0,$06,$F1,$08,$F2,$0B,$F4,$0D,$F7,$0E,$F9,$0F,$FC
pctbl0:
	dc.b	8,5,7,6,6,7,5,8,6,7,7,6,-1
pctbl1:
	dc.b	8,7,6,5,4,3,4,5,6,7,-1
	dc.b	3,4,5,6,7,8,7,6,5,4
pctbl2:
	dc.b	8,7,6,5,4,3,2,3,4,5,6,7,-1
	dc.b	2,3,4,5,6,7,8,7,6,5,4,3
pctbl3:
	dc.b	7,6,5,4,3,2,1,2,3,4,5,6,-1
	dc.b	1,2,3,4,5,6,7,6,5,4,3,2
;;;	even

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
bariachg:
	dc.w	bariachg0-bariachg
bariachg0:
	dc.b	01-1	;timer
	dc.b	05,00,05,01,05,02,05,03,05,04,-1
;;;	even
;------------------------------------------------------------------------------
bariapat:
	dc.w	bariasp00-bariapat
	dc.w	bariasp01-bariapat
	dc.w	bariasp02-bariapat
	dc.w	bariasp03-bariapat
	dc.w	bariasp04-bariapat
	dc.w	bariasp05-bariapat

bariasp00:
; B_1              Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f0
	spno	$f0,$05,$0800,$00
	spno	$00,$05,$1000,$f0
	spno	$00,$05,$1800,$00

bariasp01:
; B_2              Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0004,$f0
	spno	$f0,$05,$0804,$00
	spno	$00,$05,$1004,$f0
	spno	$00,$05,$1804,$00

bariasp02:
; B_3              Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0008,$f0
	spno	$f0,$05,$0808,$00
	spno	$00,$05,$1008,$f0
	spno	$00,$05,$1808,$00

bariasp03:
; B_4              Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$000c,$f0
	spno	$f0,$05,$080c,$00
	spno	$00,$05,$100c,$f0
	spno	$00,$05,$180c,$00

bariasp04:
; B_5              Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0010,$f0
	spno	$f0,$05,$0810,$00
	spno	$00,$05,$1010,$f0
	spno	$00,$05,$1810,$00

bariasp05:
; B_0              Hsize 048 Vsize 064
	dc.b	$00,$04

	spno	$e0,$0b,$0014,$e8
	spno	$e0,$0b,$0814,$00
	spno	$00,$0b,$1014,$e8
	spno	$00,$0b,$1814,$00


;------------------------------------------------------------------------------
mutekipat:
	dc.w	mutekisp00-mutekipat
	dc.w	mutekisp01-mutekipat
	dc.w	mutekisp02-mutekipat
	dc.w	mutekisp03-mutekipat
	dc.w	mutekisp04-mutekipat
	dc.w	mutekisp05-mutekipat
	dc.w	mutekisp06-mutekipat
	dc.w	mutekisp07-mutekipat
	dc.w	mutekisp08-mutekipat
mutekisp00:
	dc.b	$00,$00
mutekisp01:
; 1                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0000,$fc

mutekisp02:
; 2                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0002,$fc

mutekisp03:
; 3                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0004,$fc

mutekisp04:
; 4                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0006,$fc

mutekisp05:
; 5                Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0008,$fc

mutekisp06:
; 6                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000a,$f8

mutekisp07:
; 7                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000e,$f8

mutekisp08:
; 8                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0012,$f0

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
patno_w		equ	$30
plefecttimer	equ	$32
plorfox		equ	$34
cgwrtadr	equ	$3c
actwkadr	equ	$3e
;------------------------------------------------------------------------------
plefect:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	plefect_move_tbl(pc,d0.w),d1
	jmp	plefect_move_tbl(pc,d1.w)
plefect_move_tbl:
	dc.w	plefectinit-plefect_move_tbl
	dc.w	plefectmove-plefect_move_tbl
	dc.w	plefectframeout-plefect_move_tbl
	dc.w	plefectmove2-plefect_move_tbl
plefectinit:
	addq.b	#word,r_no0(a0)
	move.l	#plefectpat,patbase(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
	move.w	#$049c,sproffset(a0)
	move.w	#playerwk.and.$ffff,actwkadr(a0)	;@@@	move.w	#playerwk,actwkadr(a0)
	move.w	#$49c*$20,cgwrtadr(a0)
	cmpa.w	#actwk84.and.$ffff,a0	;@@@	cmpa.w	#actwk84,a0
	beq.b	?end
	move.b	#1,plorfox(a0)
	cmpi.w	#2,playermode
	beq.b	?end
	move.w	#$048c,sproffset(a0)
	move.w	#playerwk2.and.$ffff,actwkadr(a0)	;@@@	move.w	#playerwk2,actwkadr(a0)
	move.w	#$48c*$20,cgwrtadr(a0)
?end:
	bsr.w	dualmodesub
plefectmove:
	movea.w	actwkadr(a0),a2
	moveq	#0,d0
	move.b	mstno(a0),d0
	add.w	d0,d0
	move.w	plefectmove_tbl(pc,d0.w),d1
	jmp	plefectmove_tbl(pc,d1.w)
plefectmove_tbl:
	dc.w	plefect0-plefectmove_tbl
	dc.w	plefect1-plefectmove_tbl	;exit sfx
	dc.w	plefect2-plefectmove_tbl	;spin dash sfx
	dc.w	plefect3-plefectmove_tbl	;stop sfx
plefect1:
	move.w	waterposi,yposi(a0)
	tst.b	mstno+1(a0)
	bne.b	plefectsub
	move.w	xposi(a2),xposi(a0)
	move.b	#0,cddat(a0)
	andi.w	#$7fff,sproffset(a0)
	bra.b	plefectsub
plefect2:
	cmpi.b	#10+2,aircnt(a2)
	bcs.b	plefecte
	cmpi.b	#word*2,r_no0(a2)
	bcc.b	plefecte
	tst.b	dashmode(a2)
	beq.b	plefecte
	move.w	xposi(a2),xposi(a0)
	move.w	yposi(a2),yposi(a0)
	move.b	cddat(a2),cddat(a0)
	andi.b	#1,cddat(a0)
	tst.b	plorfox(a0)
	beq.b	?jump2
	subi.w	#4,yposi(a0)
?jump2:
	tst.b	mstno+1(a0)
	bne.b	plefectsub
	andi.w	#$7fff,sproffset(a0)
	tst.w	sproffset(a2)
	bpl.b	plefectsub
	ori.w	#$8000,sproffset(a0)
	bra.b	plefectsub
plefect3:
	cmpi.b	#10+2,aircnt(a2)
	bcs.b	plefecte
*	tst.b	mstno+1(a0)
*	bne.b	?jump
*	andi.w	#$7fff,sproffset(a0)
*	tst.w	sproffset(a2)
*	bpl.b	?jump
*	ori.w	#$8000,sproffset(a0)
*?jump:
plefect0:
plefectsub:
	lea	plefectchg,a1
	jsr	patchg
	bsr.w	plefectwrt
	jmp	actionsub
plefecte:
	move.b	#0,mstno(a0)
	rts
plefectframeout:
	bra.w	frameout
plefectmove2:
	movea.w	actwkadr(a0),a2
	cmpi.b	#13,mstno(a2)
	beq.b	?jump
	move.b	#word,r_no0(a0)
	move.b	#0,plefecttimer(a0)
	rts
?jump:
	subq.b	#1,plefecttimer(a0)
	bpl.b	?end
	move.b	#4-1,plefecttimer(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	move.w	xposi(a2),xposi(a1)
	move.w	yposi(a2),yposi(a1)
	addi.w	#16,yposi(a1)
	tst.b	plorfox(a0)
	beq.b	?jump2
	subi.w	#4,yposi(a1)
?jump2:
	move.b	#0,cddat(a1)
	move.b	#3,mstno(a1)
	addq.b	#word,r_no0(a1)
	move.l	patbase(a0),patbase(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	#1,sprpri(a1)
	move.b	#$08/2,sprhsize(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.w	actwkadr(a0),actwkadr(a1)
	andi.w	#$7fff,sproffset(a1)
	tst.w	sproffset(a2)
	bpl.b	?worknai
	ori.w	#$8000,sproffset(a1)
?worknai:
?end:
	bsr.b	plefectwrt
	rts
;------------------------------------------------------------------------------
plefectwrt:
	moveq	#0,d0
	move.b	patno(a0),d0
	cmp.b	patno_w(a0),d0
	beq.b	plefectwrtend
	move.b	d0,patno_w(a0)
	lea	plefectwrtpat,a2
	add.w	d0,d0
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d5		;read counter
	subq.w	#1,d5
	bmi.b	plefectwrtend
*	move.w	#$49c*$20,d4
	move.w	cgwrtadr(a0),d4
plefectwrt2:
?loop:
	moveq	#0,d1
	move.w	(a2)+,d1
	move.w	d1,d3
	lsr.w	#8,d3
	andi.w	#$00f0,d3
	addi.w	#$0010,d3
	andi.w	#$0fff,d1
	lsl.l	#5,d1
	addi.l	#plefectcg,d1
	move.w	d4,d2
	add.w	d3,d4
	add.w	d3,d4
	jsr	dmactrset
	dbra	d5,?loop
plefectwrtend:
	rts
;------------------------------------------------------------------------------
plefectchg:
	dc.w	plefectchg0-plefectchg
	dc.w	plefectchg1-plefectchg
	dc.w	plefectchg2-plefectchg
	dc.w	plefectchg3-plefectchg
plefectchg0:
	dc.b	32-1	;timer
	dc.b	00,-1
plefectchg1:
	dc.b	04-1	;timer
	dc.b	01,02,03,04,05,06,07,08,09,-3,00
plefectchg2:
	dc.b	02-1	;timer
	dc.b	10,11,12,13,14,15,16,-1
plefectchg3:
	dc.b	04-1	;timer
	dc.b	17,18,19,20,-4
;;;	even
;------------------------------------------------------------------------------
plefectpat:
	dc.w	plefectsp00-plefectpat
	dc.w	exitsp00-plefectpat
	dc.w	exitsp01-plefectpat
	dc.w	exitsp02-plefectpat
	dc.w	exitsp03-plefectpat
	dc.w	exitsp04-plefectpat
	dc.w	exitsp05-plefectpat
	dc.w	exitsp06-plefectpat
	dc.w	exitsp07-plefectpat
	dc.w	exitsp08-plefectpat
	dc.w	spinsfxsp00-plefectpat
	dc.w	spinsfxsp01-plefectpat
	dc.w	spinsfxsp02-plefectpat
	dc.w	spinsfxsp03-plefectpat
	dc.w	spinsfxsp04-plefectpat
	dc.w	spinsfxsp05-plefectpat
	dc.w	spinsfxsp06-plefectpat
	dc.w	stopfxsp00-plefectpat
	dc.w	stopfxsp01-plefectpat
	dc.w	stopfxsp02-plefectpat
	dc.w	stopfxsp03-plefectpat
	dc.w	plefectsp00-plefectpat
plefectsp00:
	dc.b	$00,$00
exitsp00:
; S01              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00-$0e,$0d,$0000,$f0

exitsp01:
; S02              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-$0e,$0f,$0000,$f0

exitsp02:
; S03              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-$0e,$0f,$0000,$f0

exitsp03:
; S04              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-$0e,$0f,$0000,$f0

exitsp04:
; S05              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-$0e,$0f,$0000,$f0

exitsp05:
; S06              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0-$0e,$0f,$0000,$f0

exitsp06:
; S07              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00-$0e,$0d,$0000,$f0

exitsp07:
; S08              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00-$0e,$0d,$0000,$f0

exitsp08:
; S09              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00-$0e,$0d,$0000,$f0

spinsfxsp00:
; S_SFX1           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00+4,$0d,$0000,$f0-16

spinsfxsp01:
; S_SFX2           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00+4,$0d,$0000,$f0-16

spinsfxsp02:
; S_SFX3           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00+4,$0d,$0000,$f0-16

spinsfxsp03:
; S_SFX4           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0+4,$01,$0000,$f8-16
	spno	$00+4,$0d,$0002,$f0-16

spinsfxsp04:
; S_SFX5           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0+4,$05,$0000,$f8-16
	spno	$00+4,$0d,$0004,$f0-16

spinsfxsp05:
; S_SFX6           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0+4,$09,$0000,$f0-16
	spno	$00+4,$0d,$0006,$f0-16

spinsfxsp06:
; S_SFX7           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0+4,$09,$0000,$f0-16
	spno	$00+4,$0d,$0006,$f0-16

stopfxsp00:
; ST01             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

stopfxsp01:
; ST02             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

stopfxsp02:
; ST03             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0008,$f8

stopfxsp03:
; ST04             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000c,$f8
;------------------------------------------------------------------------------
plefectwrtpat:
	dc.w	plefectwsp00-plefectwrtpat
	dc.w	exitwsp00-plefectwrtpat
	dc.w	exitwsp01-plefectwrtpat
	dc.w	exitwsp02-plefectwrtpat
	dc.w	exitwsp03-plefectwrtpat
	dc.w	exitwsp04-plefectwrtpat
	dc.w	exitwsp05-plefectwrtpat
	dc.w	exitwsp06-plefectwrtpat
	dc.w	exitwsp07-plefectwrtpat
	dc.w	exitwsp08-plefectwrtpat
	dc.w	spinsfxwsp00-plefectwrtpat
	dc.w	spinsfxwsp01-plefectwrtpat
	dc.w	spinsfxwsp02-plefectwrtpat
	dc.w	spinsfxwsp03-plefectwrtpat
	dc.w	spinsfxwsp04-plefectwrtpat
	dc.w	spinsfxwsp05-plefectwrtpat
	dc.w	spinsfxwsp06-plefectwrtpat
	dc.w	stopfxwsp00-plefectwrtpat
	dc.w	stopfxwsp01-plefectwrtpat
	dc.w	stopfxwsp02-plefectwrtpat
	dc.w	stopfxwsp03-plefectwrtpat
	dc.w	stopfxwsp04-plefectwrtpat
plefectwsp00:
	dc.b	$00,$00

exitwsp00:
; S01              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$70,$00

exitwsp01:
; S02              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$f0,$08

exitwsp02:
; S03              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$f0,$18

exitwsp03:
; S04              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$f0,$28

exitwsp04:
; S05              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$f0,$38

exitwsp05:
; S06              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$f0,$48

exitwsp06:
; S07              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$70,$58

exitwsp07:
; S08              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$70,$60

exitwsp08:
; S09              Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$70,$68

spinsfxwsp00:
; S_SFX1           Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$70,$00+$70

spinsfxwsp01:
; S_SFX2           Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$70,$08+$70

spinsfxwsp02:
; S_SFX3           Hsize 032 Vsize 032
	dc.b	$00,$01

	dc.b	$70,$10+$70

spinsfxwsp03:
; S_SFX4           Hsize 032 Vsize 032
	dc.b	$00,$02

	dc.b	$10,$18+$70
	dc.b	$70,$1a+$70

spinsfxwsp04:
; S_SFX5           Hsize 032 Vsize 032
	dc.b	$00,$02

	dc.b	$30,$22+$70
	dc.b	$70,$26+$70

spinsfxwsp05:
; S_SFX6           Hsize 032 Vsize 032
	dc.b	$00,$02

	dc.b	$50,$2e+$70
	dc.b	$70,$34+$70

spinsfxwsp06:
; S_SFX7           Hsize 032 Vsize 032
	dc.b	$00,$02

	dc.b	$50,$3c+$70
	dc.b	$70,$42+$70

stopfxwsp00:
stopfxwsp01:
stopfxwsp02:
stopfxwsp03:
	dc.b	$00,$00
stopfxwsp04:
; ST01             Hsize 016 Vsize 016
	dc.b	$00,$01

	dc.b	$f0,$00+$ba

;------------------------------------------------------------------------------
ssfxflag	equ	$30
ssfxflag2	equ	$31
;------------------------------------------------------------------------------
ssfx:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ssfx_move_tbl(pc,d0.w),d1
	jmp	ssfx_move_tbl(pc,d1.w)
ssfx_move_tbl:
	dc.w	ssfxinit-ssfx_move_tbl
	dc.w	ssfxmove-ssfx_move_tbl
ssfxinit:
	addq.b	#word,r_no0(a0)
	move.l	#ssfxpat,patbase(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.w	#$05f2,sproffset(a0)
	bsr.w	dualmodesub
	btst.b	#7,playerwk+sproffset
	beq.b	?jump
	bset.b	#7,sproffset(a0)
?jump:
ssfxmove:
	tst.b	ssonicflag
	beq.b	?end
	tst.b	ssfxflag(a0)
	beq.b	?jump3
	subq.b	#1,pattim(a0)
	bpl.b	?jump0
	move.b	#1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#6,patno(a0)
	bcs.b	?jump0
	move.b	#0,patno(a0)
	move.b	#0,ssfxflag(a0)
	move.b	#1,ssfxflag2(a0)
	rts
?jump0:
	tst.b	ssfxflag2(a0)
	bne.b	?jump2
?jump1:
	move.w	playerwk+xposi,xposi(a0)
	move.w	playerwk+yposi,yposi(a0)
?jump2:
	jmp	actionsub
?jump3:
	tst.b	playerwk+playerflag
	bne.b	?jump5
	move.w	playerwk+mspeed,d0
	bpl.b	?jump4
	neg.w	d0
?jump4:
	cmpi.w	#$800,d0
	bcs.b	?jump5
	move.b	#0,patno(a0)
	move.b	#1,ssfxflag(a0)
	bra.b	?jump1
?jump5:
	move.b	#0,ssfxflag(a0)
	move.b	#0,ssfxflag2(a0)
	rts
?end:
	jmp	frameout
;------------------------------------------------------------------------------
ssfxpat:
	dc.w	ssfxsp00-ssfxpat
	dc.w	ssfxsp01-ssfxpat
	dc.w	ssfxsp02-ssfxpat
	dc.w	ssfxsp01-ssfxpat
	dc.w	ssfxsp00-ssfxpat
	dc.w	ssfxsp03-ssfxpat
ssfxsp00:
; S_F1             Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$f8,$00,$0000,$f8
	spno	$f8,$00,$0800,$00
	spno	$00,$00,$1000,$f8
	spno	$00,$00,$1800,$00

ssfxsp01:
; S_F2             Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$f0,$05,$0001,$f0
	spno	$f0,$05,$0801,$00
	spno	$00,$05,$1001,$f0
	spno	$00,$05,$1801,$00

ssfxsp02:
; S_F3             Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$e8,$0a,$0005,$e8
	spno	$e8,$0a,$0805,$00
	spno	$00,$0a,$1005,$e8
	spno	$00,$0a,$1805,$00

ssfxsp03:
	dc.b	$00,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

plefectsp0:
; P_S1             Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$02

	spno	$00-$0e+$100,$04,$006d,$f8
	spno	$08-$0e+$100,$0c,$006f,$f0

plefectsp1:
; P_S2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$02

	spno	$f0-$0e,$00,$0073,$f8
	spno	$f8-$0e,$0e,$0074,$f0

plefectsp2:
; P_S3             Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$01

	spno	$f0-$0e,$0f,$0080,$f0




;r_no0_ms	equ	$0a		;1: routin no 0
;sprhsize_ms	equ	$0e		;1: sprite hsize
;manysprcnt	equ	$0f		;1: many sprite counter
;sprpositbl	equ	$10		;48:6*8	xposi,yposi,actflg,patno

mutekicnt	equ	$1a		;$0b
mutekicnt2	equ	$04

jumpdirec	equ	$2b		;1: jump direction

muteki:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	muteki_move_tbl(pc,d0.w),d1
	jmp	muteki_move_tbl(pc,d1.w)
muteki_move_tbl:
	dc.w	mutekiinit-muteki_move_tbl
	dc.w	mutekimove-muteki_move_tbl
mutekiinit:
	addq.b	#word,r_no0_ms(a0)
	move.l	#mutekipat,patbase(a0)
	move.w	#$04de,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	bset.b	#af_manyspr,actflg(a0)
	move.b	#$20/2,sprhsize_ms(a0)
	move.b	#8,manysprcnt(a0)
mutekimove:
	lea	playerwk,a1
	btst.b	#plpower_mb,plpower(a1)	*player power muteki
	beq.w	frameout
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),d6
	lea	mutekitbl,a2
	move.b	direc(a1),d1
*	move.w	#$00,d1
	btst.l	#cd_jump,d6
	beq.b	?jump00
*	move.b	jumpdirec(a1),d1	; jump direction
	move.w	#$c0,d1
	tst.w	yspeed(a1)
	bmi.b	?jump000
	subi.w	#$80,d1
?jump000:
*	subi.b	#$40,d1
	moveq	#0,d6
?jump00:
	andi.b	#1,d6
	beq.b	?jump
	neg.w	d1
?jump:
	addi.b	#$10,d1
	lsr.b	#3,d1
	andi.w	#$1c,d1
	lea	(a2,d1.w),a2
	subq.w	#8,d1
	andi.w	#$10,d1
	bne.b	?jump1
	eori.b	#1,d6
?jump1:
	move.b	gametimer+1,d0
	andi.b	#1,d0
	lea	mutekitbl_a,a3
	beq.b	?jump2
	lea	mutekitbl_b,a3
	addq.w	#2,a2
?jump2:
	move.w	xposi(a1),d4
	move.b	(a2)+,d1
	ext.w	d1
	andi.b	#1,d6
	beq.b	?jump0
	neg.w	d1
?jump0:
	add.w	d1,d4
	move.w	yposi(a1),d5
	move.b	(a2)+,d1
	ext.w	d1
	add.w	d1,d5

	moveq	#0,d0
	move.b	mutekicnt(a0),d0
	addq.b	#6,d0
	cmpi.b	#20*6,d0
	bcs.b	?jump3
	moveq	#0,d0
?jump3:
	move.b	d0,mutekicnt(a0)
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	lea	(a3,d0.w),a3
	lea	sprpositbl(a0),a2
	moveq	#0,d0
	moveq	#6-1,d1
?loop:
	move.b	(a3)+,d0		;patno
	move.b	(a3)+,d2		;xoffset
	ext.w	d2
	andi.b	#1,d6
	beq.b	?jump4
	neg.w	d2
?jump4:
	add.w	d4,d2
	move.b	(a3)+,d3		;yoffset
	ext.w	d3
	add.w	d5,d3
	move.w	d2,(a2)+		;xposi set
	move.w	d3,(a2)+		;yposi set
	addq.w	#1,a2
	move.b	d0,(a2)+		;patno set
	dbra	d1,?loop

	move.w	xposi(a1),d4
	move.w	yposi(a1),d5

	moveq	#0,d0
	move.b	mutekicnt2(a0),d0
	addq.b	#2*3,d0
	cmpi.b	#27*2*3,d0
	bcs.b	?jump5
	moveq	#0,d0
?jump5:
	move.b	d0,mutekicnt2(a0)
	lea	mutekitbl_c,a3
	lea	(a3,d0.w),a3
	moveq	#2-1,d1
?loop2:
	move.b	(a3)+,d0		;patno
	move.b	(a3)+,d2		;xoffset
	ext.w	d2
	andi.b	#1,d6
	beq.b	?jump6
	neg.w	d2
?jump6:
	add.w	d4,d2
	move.b	(a3)+,d3		;yoffset
	ext.w	d3
	add.w	d5,d3
	move.w	d2,(a2)+		;xposi set
	move.w	d3,(a2)+		;yposi set
	addq.w	#1,a2
	move.b	d0,(a2)+		;patno set
	dbra	d1,?loop2

	move.w	#$100/2,d0
	bra.w	actionsub3

mutekitbl:
	dc.b	000,000,000,000
	dc.b	000,-08,000,-16
	dc.b	004,-16,004,-32		;008,-16,016,-32
	dc.b	000,-08,000,-16
	dc.b	000,000,000,000
	dc.b	000,008,000,016
	dc.b	004,016,004,032
	dc.b	000,008,000,016

	ifnz	0
	dc.b	-08,000,-16,000
	dc.b	-08,-08,-16,-16
	dc.b	008,-08,016,-16		;008,-16,016,-32
	dc.b	008,-08,016,-16
	dc.b	008,000,016,000
	dc.b	008,008,016,016
	dc.b	-08,016,-16,032
	dc.b	-08,008,-16,016
	endif

mutekitbl_a:
	dc.b	2,-08,-07,5,-27,-07,4,-26,008,2,-24,-03,0,000,000,0,000,000
	dc.b	3,-09,-07,2,-08,007,6,-28,-07,5,-27,008,3,-25,-03,0,000,000
	dc.b	4,-10,-07,3,-09,007,5,-29,-06,6,-28,009,4,-26,-04,0,000,000
	dc.b	5,-11,-07,4,-10,008,4,-30,-05,5,-29,009,5,-27,-04,0,000,000
	dc.b	6,-12,-07,5,-11,008,2,-08,-03,3,-31,-04,4,-30,010,6,-28,-05
	dc.b	5,-13,-06,6,-12,009,3,-09,-03,2,-32,-03,3,-31,010,5,-29,-05
	dc.b	4,-14,-05,5,-13,009,4,-10,-04,1,-33,000,2,-32,011,4,-30,-06
	dc.b	3,-15,-04,4,-14,010,5,-11,-04,2,-08,002,1,-33,011,3,-31,-06
	dc.b	2,-16,-03,3,-15,010,6,-12,-05,3,-09,002,2,-32,-06,0,000,000
	dc.b	1,-17,000,2,-16,011,5,-13,-05,4,-10,003,1,-33,-06,0,000,000

	dc.b	1,-18,000,1,-17,011,4,-14,-06,5,-11,003,2,-08,014,0,000,000
	dc.b	1,-19,001,1,-18,012,3,-15,-06,6,-12,003,3,-09,014,0,000,000
	dc.b	1,-19,003,1,-19,013,2,-16,-06,5,-13,002,4,-10,013,0,000,000
	dc.b	1,-20,005,1,-20,013,1,-17,-06,4,-14,002,5,-11,013,2,-08,-11
	dc.b	1,-21,007,1,-21,013,1,-18,-07,3,-15,002,6,-12,012,3,-09,-11
	dc.b	1,-22,008,1,-22,013,1,-19,-08,2,-16,001,5,-13,012,4,-10,-11
	dc.b	1,-23,009,1,-23,013,1,-20,-08,1,-17,001,4,-14,011,5,-11,-11
	dc.b	1,-21,-09,1,-18,000,3,-15,010,5,-12,-10,2,-24,-07,0,000,000
	dc.b	1,-22,-09,1,-19,000,2,-16,010,4,-13,-10,3,-25,-07,2,-24,007
	dc.b	1,-23,-10,1,-20,000,1,-17,009,3,-14,-10,4,-26,-07,3,-25,007

mutekitbl_b:
	dc.b	1,-26,000,1,-25,011,4,-22,-06,5,-19,003,2,-16,014,0,000,000
	dc.b	1,-27,001,1,-26,012,3,-23,-06,6,-20,003,3,-15,014,0,000,000
	dc.b	1,-27,003,1,-27,003,2,-24,-06,5,-21,002,4,-18,013,0,000,000
	dc.b	1,-28,005,1,-28,013,1,-25,-06,4,-22,002,5,-19,013,2,-16,-11
	dc.b	1,-29,007,1,-29,013,1,-26,-07,3,-23,002,6,-20,012,3,-17,-11
	dc.b	1,-30,008,1,-30,013,1,-27,-08,2,-24,001,5,-21,012,4,-18,-11
	dc.b	1,-31,009,1,-31,013,1,-28,-08,1,-25,001,4,-22,011,5,-19,-11
	dc.b	1,-29,-09,1,-26,000,3,-23,010,5,-20,-10,2,-24,002,0,000,000
	dc.b	1,-30,-09,1,-27,000,2,-24,010,4,-21,-10,3,-25,002,2,-24,014
	dc.b	1,-31,-10,1,-28,000,1,-25,009,3,-22,-10,4,-26,003,3,-25,014

	dc.b	2,-16,-07,5,-27,003,4,-26,013,2,-24,-11,0,000,000,0,000,000
	dc.b	3,-17,-07,2,-16,007,6,-28,003,5,-27,013,3,-25,-11,0,000,000
	dc.b	4,-18,-07,3,-17,007,5,-29,002,6,-28,012,4,-26,-11,0,000,000
	dc.b	5,-19,-07,4,-18,008,4,-30,002,5,-29,012,5,-27,-11,0,000,000
	dc.b	6,-20,-07,5,-19,008,2,-16,-03,3,-31,002,4,-30,011,6,-28,-10
	dc.b	5,-21,-06,6,-20,009,3,-17,-03,2,-32,001,3,-31,010,5,-29,-10
	dc.b	4,-22,-05,5,-21,009,4,-18,-03,1,-33,001,2,-32,010,4,-30,-10
	dc.b	3,-23,-04,4,-22,010,5,-19,-04,2,-16,002,1,-33,009,3,-31,-09
	dc.b	2,-24,-03,3,-23,010,6,-20,-05,3,-17,002,2,-32,-09,0,000,000
	dc.b	1,-25,000,2,-24,011,5,-21,-05,4,-18,003,1,-33,-08,0,000,000

mutekitbl_c:
	dc.b	4,008,009,4,-04,001
	dc.b	5,008,009,5,-04,001
	dc.b	6,008,009,6,-04,001
	dc.b	7,008,009,7,-04,001
	dc.b	8,008,009,8,-04,001
	dc.b	7,008,009,7,-04,001
	dc.b	6,008,009,6,-04,001
	dc.b	5,008,009,5,-04,001
	dc.b	4,008,009,4,-04,001
	dc.b	4,-07,-09,4,011,-04
	dc.b	5,-07,-09,5,011,-04
	dc.b	6,-07,-09,6,011,-04
	dc.b	7,-07,-09,7,011,-04
	dc.b	8,-07,-09,8,011,-04
	dc.b	7,-07,-09,7,011,-04
	dc.b	6,-07,-09,6,011,-04
	dc.b	5,-07,-09,5,011,-04
	dc.b	4,-07,-09,4,011,-04
	dc.b	4,003,-15,4,-12,009
	dc.b	5,003,-15,5,-12,009
	dc.b	6,003,-15,6,-12,009
	dc.b	7,003,-15,7,-12,009
	dc.b	8,003,-15,8,-12,009
	dc.b	7,003,-15,7,-12,009
	dc.b	6,003,-15,6,-12,009
	dc.b	5,003,-15,5,-12,009
	dc.b	4,003,-15,4,-12,009
