;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	item,item2,itempat
	xref	actionsub,frameout,patchg,speedset2,soundset,bgmset
	xref	speedset,emycol_d,atariridechk2,rideplayset2
	xref	dualmodesub,frameoutchk,actwkchk,togedamegesub

plmaxspd	equ	$c00
pladdspd	equ	$018
plretspd	equ	$080

plmaxspds	equ	$a00
pladdspds	equ	$030
plretspds	equ	$100

nocolitimer	equ	$30
mutekitimer	equ	$32
speeduptimer	equ	$34

aircnt		equ	$28		;1: air
playerflag	equ	$2a		;1: playerflag
plpower		equ	$2b		;1: player power
rideactwkno	equ	$3d		;1: ride action work no

plpower_bb	equ	0		; player power baria
plpower_mb	equ	1		; player power muteki
plpower_sb	equ	2		; player power speedup
plpower_ab	equ	3		; player power akuarangu

actwkadr	equ	$3e

colichgflag	equ	$34

tuboflag	equ	$30
tuboflag2	equ	$34

baneflag	equ	$36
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
	bsr.w	dualmodesub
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
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	move.b	#09,mstno(a0)
?jumpd:
itemmove:
	move.b	r_no1(a0),d0
	beq.b	?jump0
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.w	?jump0
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	clr.b	r_no1(a0)
?jump0:
	move.w	#($1e+22)/2,d1		;xsize
	move.w	#$1e/2,d2		;ysize
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.w	itemsub
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	bsr.w	itemsub1
itemmove2:
	lea	itemchg,a1
	bsr.w	patchg
itemmove3:
	bra.w	frameoutchk

itemsub:
	btst.b	d6,cddat(a0)
	bne.b	itemsub2
	cmpi.b	#2,mstno(a1)
	bne.w	atariridechk2
	rts
itemsub1:
	btst.b	d6,cddat(a0)
	bne.b	itemsub2
	tst.w	dualmode		; dual mode check
	beq.w	atariridechk2
	cmpi.b	#2,mstno(a1)
	bne.w	atariridechk2
	rts
itemsub2:
	move.w	d1,d2
	add.w	d2,d2
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	?jump
	cmp.w	d2,d0
	bcs.b	?jump2
?jump:
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	d6,cddat(a0)
?end:
	moveq	#0,d4
	rts
?jump2:
	move.w	d4,d2
	bsr.w	rideplayset2
	moveq	#0,d4
	rts


itemget:
	move.b	cddat(a0),d0
	andi.b	#$78,d0
	beq.b	?jump2
	move.b	d0,d1
	andi.b	#$28,d1
	beq.b	?jump
	andi.b	#$d7,playerwk+cddat	;cd_rideon & cd_push clear
	ori.b	#$02,playerwk+cddat	;cd_jump set
?jump:
	andi.b	#$50,d0
	beq.b	?jump2
	andi.b	#$d7,playerwk2+cddat	;cd_rideon & cd_push clear
	ori.b	#$02,playerwk2+cddat	;cd_jump set
?jump2:
	clr.b	cddat(a0)
	addq.b	#word,r_no0(a0)
	move.b	#$00,colino(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#item2_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	mstno(a0),mstno(a1)
	move.w	actwkadr(a0),actwkadr(a1)
?worknai:
	bsr.w	actwkchk
	bne.b	?worknai2		;z=0:ok	z=1:no
	move.b	#bakuhatu_act,actno(a1)
	addq.b	#word,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
?worknai2:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	bset.b	#0,2(a2,d0.w)
	move.b	#10,mstno(a0)
	bra.w	actionsub
;------------------------------------------------------------------------------
item2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	item2_move_tbl(pc,d0.w),d1
	jmp	item2_move_tbl(pc,d1.w)
item2_move_tbl:
	dc.w	item2init-item2_move_tbl
	dc.w	item2move-item2_move_tbl
	dc.w	item2die-item2_move_tbl
item2init:
	addq.b	#word,r_no0(a0)
	move.w	#$8680,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra+af_onespr_d,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	#-$300,yspeed(a0)
	moveq	#0,d0
	move.b	mstno(a0),d0
	tst.w	dualmode		; dual mode check
	beq.b	?jump
	move.w	gametimer,d0
	andi.w	#$0007,d0
	addq.w	#1,d0
	tst.w	itemflag
	beq.b	?jump00
	moveq	#8,d0
?jump00:
	cmpi.w	#8,d0
	bne.b	?jump0
	move.b	pltime_f,d1
	add.b	pl2time_f,d1
	cmpi.b	#2,d1
	beq.b	?jump0
	moveq	#7,d0
?jump0:
	move.b	d0,mstno(a0)
?jump:
	addq.b	#1,d0
	move.b	d0,patno(a0)
	move.l	#itempat,a1
	add.b	d0,d0
	adda.w	(a1,d0.w),a1
	addq.w	#2,a1
	move.l	a1,patbase(a0)
item2move:
	bsr.b	?sub
	bra.w	actionsub
?sub:
	tst.w	yspeed(a0)
	bpl.w	?jump
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.w	#30-1,pattim(a0)
	;
	movea.w	actwkadr(a0),a1
	lea	plitem,a2
	cmpi.w	#playerwk.and.$ffff,a1	;@@@	cmpi.w	#playerwk,a1
	beq.b	?jump2
	lea	pl2item,a2
?jump2:
	moveq	#0,d0
	move.b	mstno(a0),d0
	add.w	d0,d0
	move.w	item2tbl(pc,d0.w),d0
	jmp	item2tbl(pc,d0.w)
item2tbl:
	dc.w	item2_00-item2tbl	*kara
	dc.w	item2_01-item2tbl	*sonic
	dc.w	item2_02-item2tbl	*mile
	dc.w	item2_03-item2tbl	*eggman
	dc.w	item2_04-item2tbl	*ring
	dc.w	item2_05-item2tbl	*kutu
	dc.w	item2_06-item2tbl	*baria
	dc.w	item2_07-item2tbl	*muteki
	dc.w	item2_08-item2tbl	*jump
	dc.w	item2_09-item2tbl	*hatena

item2_00:
item2_03:
*hazure
	addq.w	#1,(a2)			;plitem or pl2item add

	bra.w	togedamegesub

item2_01:
*1up
	addq.w	#1,plitem		;plitem add
	addq.b	#1,pl_suu
	addq.b	#1,pl_suu_f
	move.w	#$98,d0
	jmp	bgmset

item2_02:
*mile
	addq.w	#1,pl2item		;plitem add
	addq.b	#1,pl2_suu
	addq.b	#1,pl2_suu_f
	move.w	#$98,d0
	jmp	bgmset

item2_04:
*ring
	addq.w	#1,(a2)			;plitem or pl2item add
	lea	plring,a2
	lea	plring_f,a3
	lea	plring_f2,a4
	lea	plring_t,a5
	cmpi.w	#playerwk.and.$ffff,a1	;@@@	cmpi.w	#playerwk,a1
	beq.b	?jump0
	lea	pl2ring,a2
	lea	pl2ring_f,a3
	lea	pl2ring_f2,a4
	lea	pl2ring_t,a5
?jump0:
	addi.w	#10,(a5)		;plring_t
	cmpi.w	#999,(a5)		;plring_t
	bcs.s	?jump3
	move.w	#999,(a5)
?jump3:
	addi.w	#10,(a2)		;plring
	cmpi.w	#999,(a2)		;plring
	bcs.s	?jump4
	move.w	#999,(a2)
?jump4:
	ori.b	#1,(a3)			;plring_f
*	cmpi.w	#50,plring
*	bcs.b	?jump
*	bset.b	#0,(a4)			;plring_f2
*	beq.b	?jump2
	cmpi.w	#100,(a2)		;plring
	bcs.b	?jump
	bset.b	#1,(a4)			;plring_f2
	beq.b	?jump2
	cmpi.w	#200,(a2)		;plring
	bcs.b	?jump
	bset.b	#2,(a4)			;plring_f2
	beq.b	?jump2
?jump:
	move.w	#$b5,d0
	jmp	bgmset
?jump2:
	cmpi.w	#playerwk.and.$ffff,a1	;@@@	cmpi.w	#playerwk,a1
	beq.w	item2_01
	bra.w	item2_02
item2_05:
*speed up
	addq.w	#1,(a2)			;plitem or pl2item add
	bset.b	#plpower_sb,plpower(a1)	*player power speedup
	move.w	#20*60,speeduptimer(a1)
	cmpi.w	#playerwk.and.$ffff,a1	;@@@	cmpi.w	#playerwk,a1
	bne.b	?jump
	cmpi.w	#2,playermode
	beq.b	?jump
	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
	bra.b	?jump2
?jump:
	move.w	#plmaxspd,pl2maxspdwk
	move.w	#pladdspd,pl2addspdwk
	move.w	#plretspd,pl2retspdwk
?jump2:
	move.w	#$fb,d0			*sound speed up
	jmp	bgmset

item2_06:
*baria
	addq.w	#1,(a2)			;plitem or pl2item add
	bset.b	#plpower_bb,plpower(a1)	*player power baria
	move.w	#$af,d0
	jsr	bgmset
	tst.b	actwkadr+1(a0)
	bne.b	?2p
?1p:
	move.b	#baria_act,actwk86
	move.w	a1,actwk86+actwkadr
	rts
?2p:
	move.b	#baria_act,actwk87
	move.w	a1,actwk87+actwkadr
	rts

item2_07:
*muteki
	addq.w	#1,(a2)			;plitem or pl2item add
	tst.b	ssonicflag
	bne.b	?end
	bset.b	#plpower_mb,plpower(a1)	*player power muteki
	move.w	#20*60,mutekitimer(a1)
	tst.b	bossstart
	bne.b	?jump
	cmpi.b	#10+2,aircnt(a1)
	bls.b	?jump
	move.w	#$97,d0
	jsr	bgmset
?jump:
	tst.b	actwkadr+1(a0)
	bne.b	?2p
?1p:
	move.b	#muteki_act,actwk88
	move.w	a1,actwk88+actwkadr
	rts
?2p:
	move.b	#muteki_act,actwk8c
	move.w	a1,actwk8c+actwkadr
?end:
	rts

item2_08:
*posi change
	addq.w	#1,(a2)			;plitem or pl2item add

	cmpi.b	#word*3,playerwk+r_no0	; game over ?
	bcc.b	?jump00
	cmpi.b	#word*3,playerwk2+r_no0	; game over ?
	bcs.b	?jump0
?jump00:
	rts
?jump0:
	lea	?tbl,a3
	moveq	#18-1,d2
?loop:
	movea.w	(a3)+,a1
	movea.w	(a3)+,a2
	move.w	(a3)+,d1
?loop2:
	move.w	(a1),d0
	move.w	(a2),(a1)+
	move.w	d0,(a2)+
	dbra	d1,?loop2
	dbra	d2,?loop
	move.b	#1,playerwk+mstno+1
	move.b	#1,playerwk2+mstno+1
	move.b	#0,playerwk+patno
	move.b	#0,playerwk2+patno
	move.b	#-1,playpatno
	move.b	#-1,foxpatno
	move.b	#-1,tailpatno
	lea	actsetno1,a1
	lea	actsetno2,a2
	moveq	#3-1,d1
?loop3:
	move.b	(a1),d0
	move.b	(a2),(a1)+
	move.b	d0,(a2)+
	dbra	d1,?loop3
	subi.w	#$180,scra_v_posit
	subi.w	#$180,sc2a_v_posit

	move.w	playerwk+sproffset,d0
	andi.w	#$7fff,playerwk+sproffset
	tst.w	playerwk2+sproffset
	bpl.b	?jump
	ori.w	#$8000,playerwk+sproffset
?jump:
	andi.w	#$7fff,playerwk2+sproffset
	tst.w	d0
	bpl.b	?jump1
	ori.w	#$8000,playerwk2+sproffset
?jump1:
	move.b	#1,limmoveflag

	lea	actwk10,a1
	moveq	#96-1+16,d1
?loop4:
	cmpi.b	#rollc_act,(a1)
	beq.b	?jump2
	cmpi.b	#colichg_act,(a1)
	bne.b	?jump3
?jump2:
	move.b	colichgflag(a1),d0
	move.b	colichgflag+1(a1),colichgflag(a1)
	move.b	d0,colichgflag+1(a1)
?jump3:
	cmpi.b	#tubo0c_act,(a1)
	bne.b	?jump4
	move.l	tuboflag(a1),d0
	move.l	tuboflag2(a1),tuboflag(a1)
	move.l	d0,tuboflag2(a1)
?jump4:
	cmpi.b	#bane_act,(a1)
	bne.b	?jump5
	move.b	baneflag(a1),d0
	move.b	baneflag+1(a1),baneflag(a1)
	move.b	d0,baneflag+1(a1)
?jump5:
	lea	actwide(a1),a1
	dbra	d1,?loop4

	lea	playerwk,a1
	move.b	#baria_act,actwk86
	move.w	a1,actwk86+actwkadr
	move.b	#muteki_act,actwk88
	move.w	a1,actwk88+actwkadr

	btst.b	#cd_ball,cddat(a1)
	bne.b	?jump6
	move.b	#19,sprvs(a1)
	move.b	#09,sprhs(a1)
?jump6:
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump7
	moveq	#0,d0
	move.b	rideactwkno(a1),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a2
	bclr.b	#cd_rideon2,cddat(a2)
	bset.b	#cd_rideon,cddat(a2)
?jump7:
	lea	playerwk2,a1
	move.b	#baria_act,actwk87
	move.w	a1,actwk87+actwkadr
	move.b	#muteki_act,actwk8c
	move.w	a1,actwk8c+actwkadr

	btst.b	#cd_ball,cddat(a1)
	bne.b	?jump8
	move.b	#15,sprvs(a1)
	move.b	#09,sprhs(a1)
?jump8:
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump9
	moveq	#0,d0
	move.b	rideactwkno(a1),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a2
	bclr.b	#cd_rideon,cddat(a2)
	bset.b	#cd_rideon2,cddat(a2)
?jump9:
	move.b	#64,colorstop
	move.b	#1,actionstop
	move.w	#$ec,d0
	jmp	bgmset
?tbl:
	dc_3w	playerwk+xposi,playerwk2+xposi,$38/2-1	;1
	dc_3w	asetposi,asetposi2,$02/2-1		;2
	dc_3w	flagworkcnt,flagworkcnt2,$02/2-1	;3
	dc_3w	asetadr,asetadrf,$08/2-1		;4
	dc_3w	plmaxspdwk,pl2maxspdwk,$06/2-1		;5
	dc_3w	ringwkadr_s,ringwkadr2_s,$04/2-1	;6
	dc_3w	bamperwkadr_s,bamperwkadr2_s,$08/2-1	;7
	dc_3w	scra_h_posit,sc2a_h_posit,$20/2-1	;8
	dc_3w	scrahposit,sc2ahposit,$02/2-1		;9
	dc_3w	scralim_left,scralim2_left,$08/2-1	;10
	dc_3w	scrollwait,scrollwait2,$04/2-1		;11
	dc_3w	scra_vline,sc2a_vline,$02/2-1		;12
	dc_3w	scra_h_count,sc2a_h_count,$08/2-1	;13
	dc_3w	scrflaga,sc2flaga,$08/2-1		;14
	dc_3w	scra_h_posiw,sc2a_h_posiw,$20/2-1	;15
	dc_3w	scrflagaw,sc2flagaw,$08/2-1		;16
	dc_3w	scra_hz,sc2a_hz,$04/2-1			;17
	dc_3w	playposiwk,playposiwk2,$100/2-1		;18
*	dc_3w	actwk86,actwk87,$40/2-1			;19
*	dc_3w	actwk88,actwk8c,$100/2-1		;20

;;;	dc.w	playerwk+xposi,playerwk2+xposi,$38/2-1	;1	@@@
;;;	dc.w	asetposi,asetposi2,$02/2-1		;2
;;;	dc.w	asetadr,asetadrf,$08/2-1		;4
;;;	dc.w	plmaxspdwk,pl2maxspdwk,$06/2-1		;5
;;;	dc.w	flagworkcnt,flagworkcnt2,$02/2-1	;3
;;;	dc.w	ringwkadr_s,ringwkadr2_s,$04/2-1	;6
;;;	dc.w	bamperwkadr_s,bamperwkadr2_s,$08/2-1	;7
;;;	dc.w	scra_h_posit,sc2a_h_posit,$20/2-1	;8
;;;	dc.w	scrahposit,sc2ahposit,$02/2-1		;9
;;;	dc.w	scralim_left,scralim2_left,$08/2-1	;10
;;;	dc.w	scrollwait,scrollwait2,$04/2-1		;11
;;;	dc.w	scra_vline,sc2a_vline,$02/2-1		;12
;;;	dc.w	scra_h_count,sc2a_h_count,$08/2-1	;13
;;;	dc.w	scrflaga,sc2flaga,$08/2-1		;14
;;;	dc.w	scra_h_posiw,sc2a_h_posiw,$20/2-1	;15
;;;	dc.w	scrflagaw,sc2flagaw,$08/2-1		;16
;;;	dc.w	scra_hz,sc2a_hz,$04/2-1			;17
;;;	dc.w	playposiwk,playposiwk2,$100/2-1		;18
;;;*	dc.w	actwk86,actwk87,$40/2-1			;19
;;;*	dc.w	actwk88,actwk8c,$100/2-1		;20

item2_09:
*hatena
	addq.w	#1,(a2)			;plitem or pl2item add
	rts

	ifnz	0
*super sonic
	move.b	#1,clchgflagss
	move.b	#15,clchgtimss		; color change timer
	move.b	#1,ssonicflag
	move.b	#$81,playerwk+playerflag
	move.b	#31,playerwk+mstno
	move.b	#ssfx_act,actwk81
	move.w	#plmaxspds,plmaxspdwk
	move.w	#pladdspds,pladdspdwk
	move.w	#plretspds,plretspdwk
	move.w	#0,playerwk+mutekitimer
	bset.b	#plpower_mb,plpower(a1)	*player power muteki
	move.w	#$df,d0
	jsr	soundset
	move.w	#$96,d0
	jmp	bgmset
	endif

item2die:
	subq.w	#1,pattim(a0)
	bmi.w	frameout
	bra.w	actionsub
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
itemchg:
	dc.w	itemchg0-itemchg	*kara
	dc.w	itemchg1-itemchg	*sonic
	dc.w	itemchg2-itemchg	*mile
	dc.w	itemchg3-itemchg	*eggman
	dc.w	itemchg4-itemchg	*ring
	dc.w	itemchg5-itemchg	*kutu
	dc.w	itemchg6-itemchg	*baria
	dc.w	itemchg7-itemchg	*muteki
	dc.w	itemchg8-itemchg	*jump
	dc.w	itemchg9-itemchg	*hatena
	dc.w	itemchg10-itemchg	*kowareru
itemchg0:
	dc.b	02-1	;timer
	dc.b	00,01,-1
itemchg1:	;sonic
	dc.b	02-1	;timer
	dc.b	00,02,02,01,02,02,-1
itemchg2:	;mile
	dc.b	02-1	;timer
	dc.b	00,03,03,01,03,03,-1
itemchg3:	;eggman
	dc.b	02-1	;timer
	dc.b	00,04,04,01,04,04,-1
itemchg4:	;ring
	dc.b	02-1	;timer
	dc.b	00,05,05,01,05,05,-1
itemchg5:	;kutu
	dc.b	02-1	;timer
	dc.b	00,06,06,01,06,06,-1
itemchg6:	;baria
	dc.b	02-1	;timer
	dc.b	00,07,07,01,07,07,-1
itemchg7:	;muteki
	dc.b	02-1	;timer
	dc.b	00,08,08,01,08,08,-1
itemchg8:	;hatena
	dc.b	02-1	;timer
	dc.b	00,09,09,01,09,09,-1
itemchg9:	;jump
	dc.b	02-1	;timer
	dc.b	00,10,10,01,10,10,-1
itemchg10:	;kowareru
	dc.b	03-1	;timer
	dc.b	00,01,11,-2,01
;;;	even
;------------------------------------------------------------------------------
itempat:
	dc.w	itemsp00-itempat
	dc.w	itemsp01-itempat
	dc.w	itemsp02-itempat
	dc.w	itemsp03-itempat
	dc.w	itemsp04-itempat
	dc.w	itemsp05-itempat
	dc.w	itemsp06-itempat
	dc.w	itemsp07-itempat
	dc.w	itemsp08-itempat
	dc.w	itemsp09-itempat
	dc.w	itemsp10-itempat
	dc.w	itemsp11-itempat

itemsp00:
; MONITER1         Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$ef,$0f,$0000,$f0

itemsp01:
; NOIZE1           Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$0018,$f8
	spno	$ef,$0f,$0000,$f0

itemsp02:
; SONIC            Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$0154,$f8
	spno	$ef,$0f,$0000,$f0

itemsp03:
; MILE             Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$001c,$f8
	spno	$ef,$0f,$0000,$f0

itemsp04:
; EGGMAN           Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$0020,$f8
	spno	$ef,$0f,$0000,$f0

itemsp05:
; RING             Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$2024,$f8
	spno	$ef,$0f,$0000,$f0

itemsp06:
; KUTU             Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$0028,$f8
	spno	$ef,$0f,$0000,$f0

itemsp07:
; BARIA            Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$002c,$f8
	spno	$ef,$0f,$0000,$f0

itemsp08:
; MUTEKI           Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$0030,$f8
	spno	$ef,$0f,$0000,$f0

itemsp09:
; JAMP             Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$0038,$f8
	spno	$ef,$0f,$0000,$f0

itemsp10:
; HATENA           Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f5,$05,$0034,$f8
	spno	$ef,$0f,$0000,$f0

itemsp11:
; MONITER2         Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$ff,$0d,$0010,$f0

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
