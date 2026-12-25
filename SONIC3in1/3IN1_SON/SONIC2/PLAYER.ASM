;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	play00,playwrt,patchgmain,jumpcolchk,jumpcolsub,ballset
	xdef	play00diesub,playposiwkset,playwrtsub
	xref	actionsub,frameout,speedset,speedset2,fcol,pcol,plairset,dualmodesub
	xref	soundset,scroll,sinset,playpat,atan,playcg,sqr,bgmset
	xref	playwrtpat,playdieset,plycol_d,actwkchk,divdevset,plycol_d1
	xref	dircolj,dircolm,dircol_u,dircol_d,dircol_l,dircol_r
	xref	dircol_u2,dircol_d2,dircol_l2,dircol_r2,edit,dmactrset,plycol_ds
	xref	jumpcolsub2

rom		equ	1

plmaxspd	equ	$600		;*$c00		;$800
pladdspd	equ	$00c		;*$018		;$00c
*pladdspd2	equ	$00c*2		;*$018*2		;$00c*2
plretspd	equ	$080		;*$040		*$080		;$040

plmaxspds	equ	$a00
pladdspds	equ	$030
plretspds	equ	$100

plstaspd	equ	$080
pljump		equ	$680		;nomal
pljumps		equ	$800		;super sonic
pljump_w	equ	$380		;water


aircnt		equ	$28		;1: air
sloopflag	equ	$29		;1: sloopflag
playerflag	equ	$2a		;1: playerflag
*jumpdirec	equ	$2b		;1: jump direction
plpower		equ	$2b		;1: player power
mizuflag	equ	$2b		;1: mizu flag (plpower bit7)
direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer

nocolitimer	equ	$30
mutekitimer	equ	$32
speeduptimer	equ	$34

footdir		equ	$36		;2: foot direction
fcolflag	equ	$38		;1: foot colition flag
ballmode	equ	$39		;1: ball mode
dashmode	equ	$39		;1: dash mode
dietimer	equ	$3a		;2: die timer
dashtimer	equ	$3a		;2: dash timer
jumpflag	equ	$3c		;1: jumpflag
rideactwkno	equ	$3d		;1: ride action work no
*rideonwk	equ	$3e		;1: ride on flag
*hitcolwk	equ	$3f		;1: hit colition flag

plawacounter	equ	$32
*------------------------------------------------------------------------------
play00:
	tst.w	editmode
	beq.b	?jump
	jmp	edit
?jump:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	play00_move_tbl(pc,d0.w),d1
	jmp	play00_move_tbl(pc,d1.w)
play00_move_tbl:
	dc.w	play00init-play00_move_tbl
	dc.w	play00move-play00_move_tbl
	dc.w	play00damage-play00_move_tbl
	dc.w	play00die-play00_move_tbl
	dc.w	play00erase-play00_move_tbl
	dc.w	play00finchk-play00_move_tbl
*------------------------------------------------------------------------------
play00init:
	addq.b	#word,r_no0(a0)
	move.b	#19,sprvs(a0)
	move.b	#09,sprhs(a0)		;09
	move.l	#playpat,patbase(a0)
	move.b	#2,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#af_scra,actflg(a0)

	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
	tst.b	plflag
	bne.b	?jump
	move.w	#$0780,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#rideonflag,rideonwk(a0)
	move.b	#hitcolflag,hitcolwk(a0)
	move.w	xposi(a0),plxposi_s
	move.w	yposi(a0),plyposi_s
	move.w	sproffset(a0),plsproffset_s
	move.w	rideonwk(a0),plrideonwk_s
?jump:
	move.b	#0,direccnt(a0)
	move.b	#4,direcspd(a0)
	move.b	#0,ssonicflag
	move.b	#30,aircnt(a0)

	subi.w	#$20,xposi(a0)
	addi.w	#$04,yposi(a0)
	move.w	#0,plposiwkadr
	move.w	#$40-1,d2
?loop:
	bsr.w	playposiwkset
	subq.w	#4,a1
	move.l	#0,(a1)
	dbra	d2,?loop
	addi.w	#$20,xposi(a0)
	subi.w	#$04,yposi(a0)
*------------------------------------------------------------------------------
	ifnz	0
*cddat assign
cd_right	equ	0	* 0 = right	1 = left
cd_left		equ	0	* 0 = right	1 = left
cd_walk		equ	1	* 0 = walk	1 = jump
cd_jump		equ	1	* 0 = walk	1 = jump
cd_ball		equ	2	* 0 = walk	1 = ball
cd_rideon	equ	3	* 0 = nomal	1 = sprite ride on
cd_ballj	equ	4	* 0 = nomal	1 = ball jump
cd_push		equ	5	* 0 = nomal	1 = push
cd_water	equ	6	* 0 = nomal	1 = water
cd_die		equ	7	* 0 = nomal	1 = die
	endif
play00move:
	ifnz	rom
	tst.w	debugflag
	beq.b	?jump
	btst.b	#4,swdata1+1
	beq.b	?jump
	move.w	#1,editmode
	clr.b	plautoflag
	rts
?jump:
	endif

	tst.b	plautoflag
	bne.b	?jump0
	move.w	swdata1,swdata
?jump0:
	btst.b	#0,playerflag(a0)
	bne.b	?jump1
	moveq	#0,d0
	move.b	cddat(a0),d0
	andi.w	#2+4,d0
	move.w	play00move_tbl(pc,d0.w),d1
	jsr	play00move_tbl(pc,d1.w)
?jump1:
	cmpi.w	#$ff00,scralim_up
	bne.b	?jump3
	andi.w	#$7ff,yposi(a0)
?jump3:
	bsr.b	playpowercnt
	bsr.w	ssonicctr
	bsr.w	playposiwkset
	bsr.w	plwaterchk
	move.b	dirstk+0,footdir(a0)
	move.b	dirstk+2,footdir+1(a0)
	tst.b	watercoliflag
	beq.b	?jump2
	tst.b	mstno(a0)
	bne.b	?jump2
	move.b	mstno+1(a0),mstno(a0)
?jump2:
	bsr.w	playpatchg
	tst.b	playerflag(a0)
	bmi.b	?jump4
	jsr	pcol
?jump4:
	bra.w	playwrt

play00move_tbl:
	dc.w	play00walk-play00move_tbl	*walk
	dc.w	play00jump-play00move_tbl	*jump
	dc.w	ball00walk-play00move_tbl	*ball walk
	dc.w	ball00jump-play00move_tbl	*ball jump
playpowercnt:
plpower_bb	equ	0		; player power baria
plpower_mb	equ	1		; player power muteki
plpower_sb	equ	2		; player power speedup
plpower_ab	equ	3		; player power akuarangu

	move.w	nocolitimer(a0),d0
	beq.b	?jump
	subq.w	#1,nocolitimer(a0)
	lsr.w	#3,d0
	bcc.b	?end
?jump:
	jsr	actionsub
?end:
plcnt_muteki:
	btst.b	#plpower_mb,plpower(a0)	*player power muteki
	beq.b	?end
	tst.w	mutekitimer(a0)
	beq.b	?end
*	bra.b	?end
	subq.w	#1,mutekitimer(a0)
	bne.b	?end
	tst.b	bossstart
	bne.b	?jump
	cmpi.b	#10+2,aircnt(a0)
	bcs.b	?jump
	move.w	nowbgm,d0
	jsr	bgmset
?jump:
	bclr.b	#plpower_mb,plpower(a0)	*player power muteki
?end:
plcnt_speedup:
	btst.b	#plpower_sb,plpower(a0)	*player power speedup
	beq.b	?end
	tst.w	speeduptimer(a0)
	beq.b	?end
	subq.w	#1,speeduptimer(a0)
	bne.b	?end
	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
	tst.b	ssonicflag
	beq.b	?jumps
	move.w	#plmaxspds,plmaxspdwk
	move.w	#pladdspds,pladdspdwk
	move.w	#plretspds,plretspdwk
?jumps:
	bclr.b	#plpower_sb,plpower(a0)	*player power speedup
	move.w	#$fc,d0			*sound speed down
	jmp	bgmset
?end:
	rts
*------------------------------------------------------------------------------
playposiwkset:
	move.w	plposiwkadr,d0
	lea	playposiwk,a1
	lea	(a1,d0.w),a1
	move.w	xposi(a0),(a1)+
	move.w	yposi(a0),(a1)+
	addq.b	#4,plposiwkadr+1
	lea	playmovewk,a1
	lea	(a1,d0.w),a1
	move.w	swdata,(a1)+
	move.w	cddat(a0),(a1)+
	;
	rts

	ifnz	0
	move.w	plposiwkadr1,d0
	subq.b	#4,d0
	lea	playposiwk1,a1
	lea	(a1,d0.w),a2
	move.w	xposi(a0),d1
	swap	d1
	move.w	yposi(a0),d1
	cmp.l	(a2),d1
	beq.b	?end
	addq.b	#4,d0
	lea	(a1,d0.w),a2
	move.w	xposi(a0),(a2)+
	move.w	yposi(a0),(a2)
	addq.b	#4,plposiwkadr1+1
?end:
	rts
	endif
*------------------------------------------------------------------------------
plwaterchk:
	tst.b	watermode
	bne.b	?jump
?end:
	rts
?jump:
	move.w	waterposi,d0
	cmp.w	yposi(a0),d0
	bge.b	?jump2
	bset.b	#cd_water,cddat(a0)
	bne.b	?end
	movea.l	a0,a1
	bsr.w	plairset
	move.b	#plawa_act,actwk82
	move.b	#$81,actwk82+userflag
	move.l	a0,actwk82+$3c
	move.w	#plmaxspd/2,plmaxspdwk
	move.w	#pladdspd/2,pladdspdwk
	move.w	#plretspd/2,plretspdwk
	tst.b	ssonicflag
	beq.b	?jumps
	move.w	#plmaxspds/2,plmaxspdwk
	move.w	#pladdspds/2,pladdspdwk
	move.w	#plretspds/2,plretspdwk
?jumps:
	asr.w	xspeed(a0)
	asr.w	yspeed(a0)
	asr.w	yspeed(a0)
	beq.b	?end
	move.w	#$100,actwk84+mstno
	move.w	#$aa,d0			*water se
	jmp	soundset
?jump2:
	bclr.b	#cd_water,cddat(a0)
	beq.b	?end
	movea.l	a0,a1
	bsr.w	plairset
	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
	tst.b	ssonicflag
	beq.b	?jumps2
	move.w	#plmaxspds,plmaxspdwk
	move.w	#pladdspds,pladdspdwk
	move.w	#plretspds,plretspdwk
?jumps2:
	cmpi.b	#word*2,r_no0(a0)
	beq.b	?jump3
	asl.w	yspeed(a0)
?jump3:
	tst.w	yspeed(a0)
	beq.w	?end
	move.w	#$100,actwk84+mstno
	movea.l	a0,a1
	bsr.w	plairset
	cmpi.w	#-$1000,yspeed(a0)
	bgt.b	?jump4
	move.w	#-$1000,yspeed(a0)
?jump4:
	move.w	#$aa,d0			*water se
	jmp	soundset
*------------------------------------------------------------------------------
*プレイヤーの歩き
play00walk:
	move.b	swdata+1,d0
	andi.b	#$70,d0
	bne.b	?jump
	cmpi.b	#10,mstno(a0)
	beq.b	?end
	cmpi.b	#11,mstno(a0)
	beq.b	?end
	cmpi.b	#5,mstno(a0)		;stand pattern
	bne.b	?jump
	cmpi.b	#30,patcnt(a0)
	bcs.b	?jump
	move.b	swdata+0,d0
	andi.b	#$7f,d0
	beq.b	?end
	move.b	#10,mstno(a0)
	cmpi.b	#172,patcnt(a0)
	bcs.b	?end
	move.b	#11,mstno(a0)
	bra.b	?end
?jump:
	bsr.w	dashchk			* dash check
	bsr.w	jumpchk			* jump check
	bsr.w	keispd			* keisya speed set
	bsr.w	levermove
	bsr.w	ballchk			* ball check
	bsr.w	limitchk
	jsr	speedset2
	bsr.w	fcol
	bsr.w	fallchk
?end:
	ifnz	0
	move.w	mspeed(a0),d0
	bpl.b	?jump2
	neg.w	d0
?jump2:
	cmpi.w	#$800,d0
	bcc.b	?jump3
	bsr.w	plycol_ds
	tst.w	d1
	bmi.w	playdieset_	;@@@	bmi.w	playdieset
?jump3:
	endif
	rts

*------------------------------------------------------------------------------
*プレイヤーのジャンプ
play00jump:
	bsr.w	jumpchk2		* jump check
	bsr.w	jumpmove
	bsr.w	limitchk
	jsr	speedset
	btst.b	#cd_water,cddat(a0)
	beq.b	?jump
	subi.w	#$0028,yspeed(a0)
?jump:
	bsr.w	direcchg
	bsr.w	jumpcolchk		* jump colition check
*	bsr.w	rollatackchk
	rts

*------------------------------------------------------------------------------
*ボールのプレイヤーの歩き
ball00walk:
	tst.b	ballmode(a0)
	bne.b	?jump
	bsr.w	jumpchk			* jump check
?jump:
	bsr.w	keispd2			* keisya speed set
	bsr.w	balllmove
	bsr.w	limitchk
	jsr	speedset2
	bsr.w	fcol
	bsr.w	fallchk

	ifnz	0
	move.w	mspeed(a0),d0
	bpl.b	?jump2
	neg.w	d0
?jump2:
	cmpi.w	#$800,d0
	bcc.b	?jump3
	bsr.w	plycol_ds
	tst.w	d1
	bmi.w	playdieset_	;@@@	bmi.w	playdieset
?jump3:
	endif
	rts

*------------------------------------------------------------------------------
*ボールのプレイヤーのジャンプ
ball00jump:
	bsr.w	jumpchk2		* jump check
	bsr.w	jumpmove
	bsr.w	limitchk
	jsr	speedset
	btst.b	#cd_water,cddat(a0)
	beq.b	?jump
	subi.w	#$0028,yspeed(a0)
?jump:
	bsr.w	direcchg
	bsr.w	jumpcolchk		* jump colition check
	rts

*------------------------------------------------------------------------------
*プレイヤーが歩き状態のレバーのチェック
levermove:
	move.w	plmaxspdwk,d6
	move.w	pladdspdwk,d5
	move.w	plretspdwk,d4
	;
	tst.b	mizuflag(a0)
	bmi.w	?jump7
	tst.w	falltimer(a0)
	bne.w	?jump4
	btst.b	#2,swdata		; left lever
	beq.b	?jump
	bsr.w	plwalk_l
?jump:
	btst.b	#3,swdata		; right lever
	beq.b	?jump0
	bsr.w	plwalk_r
?jump0:
	move.b	direc(a0),d0
	addi.b	#$20,d0
	andi.b	#$c0,d0
	bne.w	?jump4
	tst.w	mspeed(a0)
	bne.w	?jump4
	bclr.b	#cd_push,cddat(a0)
	move.b	#05,mstno(a0)			;stand pattern set

	btst.b	#cd_rideon,cddat(a0)
	beq.w	?fixedgecheck
?spriteedgecheck:
	moveq	#0,d0
	move.b	rideactwkno(a0),d0
	lsl.w	#6,d0
	lea	actwk,a1
	lea	(a1,d0.w),a1
	tst.b	cddat(a1)
	bmi.w	?jump2
	moveq	#0,d1
	move.b	sprhsize(a1),d1			*ride on length
	move.w	d1,d2
	add.w	d2,d2
	subq.w	#2,d2
	add.w	xposi(a0),d1
	sub.w	xposi(a1),d1
	tst.b	ssonicflag
	bne.w	?jumps0
	cmpi.w	#2,d1
	blt.b	?leftedges
	cmp.w	d2,d1
	bge.b	?rightedges
	bra.w	?jump2
?jumps0:
	cmpi.w	#2,d1
	blt.w	?rideonlefts
	cmp.w	d2,d1
	bge.w	?rideonrights
	bra.w	?jump2

?rightedges:
	btst.b	#cd_right,cddat(a0)
	bne.b	?leftdirs

	move.b	#06,mstno(a0)

	addq.w	#8-2,d2
	cmp.w	d2,d1
	blt.w	?jump4

	move.b	#12,mstno(a0)
	bra.w	?jump4
?leftdirs:
	move.b	#29,mstno(a0)

	addq.w	#8-2,d2
	cmp.w	d2,d1
	blt.w	?jump4

	move.b	#30,mstno(a0)
	bclr.b	#cd_right,cddat(a0)

	bra.w	?jump4
?leftedges:
	btst.b	#cd_right,cddat(a0)
	beq.b	?rightdirs

	move.b	#06,mstno(a0)

	cmpi.w	#-4,d1
	bge.w	?jump4

	move.b	#12,mstno(a0)
	bra.w	?jump4
?rightdirs:
	move.b	#29,mstno(a0)

	cmpi.w	#-4,d1
	bge.w	?jump4

	move.b	#30,mstno(a0)
	bset.b	#cd_right,cddat(a0)

	bra.w	?jump4

?fixedgecheck:
	jsr	plycol_d
	cmpi.w	#12,d1
	blt.w	?jump2
	tst.b	ssonicflag
	bne.w	?jumps
	cmpi.b	#3,footdir(a0)
	bne.b	?jump11
?rightedge:
	btst.b	#cd_right,cddat(a0)
	bne.b	?leftdir

	move.b	#06,mstno(a0)

	move.w	xposi(a0),d3
	subq.w	#6,d3
	jsr	plycol_d1
	cmpi.w	#12,d1
	blt.w	?jump4

	move.b	#12,mstno(a0)
	bra.w	?jump4
?leftdir:
	move.b	#29,mstno(a0)

	move.w	xposi(a0),d3
	subq.w	#6,d3
	jsr	plycol_d1
	cmpi.w	#12,d1
	blt.w	?jump4

	move.b	#30,mstno(a0)
	bclr.b	#cd_right,cddat(a0)

	bra.w	?jump4
?jump11:
	cmpi.b	#3,footdir+1(a0)
	bne.b	?jump2
?leftedge:
	btst.b	#cd_right,cddat(a0)
	beq.b	?rightdir

	move.b	#06,mstno(a0)

	move.w	xposi(a0),d3
	addq.w	#6,d3
	jsr	plycol_d1
	cmpi.w	#12,d1
	blt.w	?jump4

	move.b	#12,mstno(a0)
	bra.w	?jump4
?rightdir:
	move.b	#29,mstno(a0)

	move.w	xposi(a0),d3
	addq.w	#6,d3
	jsr	plycol_d1
	cmpi.w	#12,d1
	blt.w	?jump4

	move.b	#30,mstno(a0)
	bset.b	#cd_left,cddat(a0)

	bra.w	?jump4

?jumps:
	cmpi.b	#3,footdir(a0)
	bne.b	?jumps11
?rideonrights:
	bclr.b	#cd_right,cddat(a0)
	bra.b	?jumps1
?jumps11:
	cmpi.b	#3,footdir+1(a0)
	bne.b	?jump2
?rideonlefts:
	bset.b	#cd_left,cddat(a0)
?jumps1:
	move.b	#06,mstno(a0)
	bra.b	?jump4

?jump2:
	btst.b	#0,swdata		; up lever
	beq.b	?jump3
	move.b	#07,mstno(a0)
*	btst.b	#0,swdata+1
*	beq.b	?jump21
*	move.w	#0,levertimer
*?jump21:
	addq.w	#1,levertimer
	cmpi.w	#2*60,levertimer
	bcs.b	?jump41
	move.w	#2*60,levertimer
	cmpi.w	#$c8,scra_vline
	beq.b	?jump6
	addq.w	#2,scra_vline
	bra.b	?jump6
?jump3:
	btst.b	#1,swdata		; down lever
	beq.b	?jump4
	move.b	#08,mstno(a0)
*	btst.b	#1,swdata+1
*	beq.b	?jump31
*	move.w	#0,levertimer
*?jump31:
	addq.w	#1,levertimer
	cmpi.w	#2*60,levertimer
	bcs.b	?jump41
	move.w	#2*60,levertimer
	cmpi.w	#$08,scra_vline
	beq.b	?jump6
	subq.w	#2,scra_vline
	bra.b	?jump6
?jump4:
	move.w	#0,levertimer
?jump41:
	cmpi.w	#$60,scra_vline
	beq.b	?jump6
	bcc.b	?jump5
	addq.w	#4,scra_vline
?jump5:
	subq.w	#2,scra_vline
?jump6:

*** no lever ***
	tst.b	ssonicflag
	beq.w	?jumpns
	move.w	#pladdspd,d5
?jumpns:
	move.b	swdata,d0
	andi.b	#$0c,d0
	bne.b	?jump7
	move.w	mspeed(a0),d0
	beq.b	?jump7
	bmi.b	?left
?right:
	sub.w	d5,d0			*	subi.w	#pladdspd,d0
	bcc.b	?right2
	move.w	#0,d0
?right2:
	move.w	d0,mspeed(a0)
	bra.b	?jump7
?left:
	add.w	d5,d0			*	addi.w	#pladdspd,d0
	bcc.b	?left2
	move.w	#0,d0
?left2:
	move.w	d0,mspeed(a0)

?jump7:
	move.b	direc(a0),d0
	jsr	sinset
	muls	mspeed(a0),d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	mspeed(a0),d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
*	bsr.w	lmovecol
*	rts
*------------------------------------------------------------------------------
lmovecol:
	move.b	direc(a0),d0
	addi.b	#$40,d0
	bmi.b	lmovecole
	move.b	#$40,d1
	tst.w	mspeed(a0)
	beq.b	lmovecole
	bmi.b	lmovecol1
	neg.w	d1
lmovecol1:
	move.b	direc(a0),d0
	add.b	d1,d0
	move.w	d0,-(sp)
	bsr.w	dircolm
	move.w	(sp)+,d0
	tst.w	d1
	bpl.b	lmovecole
*	move.w	#0,mspeed(a0)
	asl.w	#8,d1
	addi.b	#$20,d0
	andi.b	#$c0,d0
	beq.b	?down
	cmpi.b	#$40,d0
	beq.b	?left
	cmpi.b	#$80,d0
	beq.b	?up
?right:
*	cmpi.w	#$600,xspeed(a0)
*	bge.b	kabedamage
	add.w	d1,xspeed(a0)
	bset.b	#cd_push,cddat(a0)
	move.w	#0,mspeed(a0)
	rts
?up:
	sub.w	d1,yspeed(a0)
	rts
?left:
*	cmpi.w	#-$600,xspeed(a0)
*	ble.b	kabedamage
	sub.w	d1,xspeed(a0)
	bset.b	#cd_push,cddat(a0)
	move.w	#0,mspeed(a0)
	rts
?down:
	add.w	d1,yspeed(a0)
lmovecole:
	rts

	ifnz	0
kabedamage:
	move.b	#word*2,r_no0(a0)
	bsr.w	jumpcolsub
	bset.b	#cd_jump,cddat(a0)
	move.w	#-$200,d0
	tst.w	xspeed(a0)
	bpl.b	?jump
	neg.w	d0
?jump:
	move.w	d0,xspeed(a0)		*-$200
	move.w	#-$400,yspeed(a0)	*-$440

	move.w	#00000,mspeed(a0)
	move.b	#10,mstno(a0)
	move.b	#1,r_no1(a0)
*	move.w	#2*60,nocolitimer(a0)
	move.w	#$a3,d0
	jsr	soundset
	rts
	endif

*------------------------------------------------------------------------------
plwalk_l:
	move.w	mspeed(a0),d0
	beq.b	?left
	bpl.b	?right
?left:
	bset.b	#cd_left,cddat(a0)
	bne.b	?left1
	bclr.b	#cd_push,cddat(a0)
	move.b	#1,mstno+1(a0)
?left1:
	sub.w	d5,d0			*	subi.w	#pladdspd,d0
	move.w	d6,d1
	neg.w	d1
	cmp.w	d1,d0			*	cmpi.w	#-plmaxspd,d0
	bgt.b	?left2
	add.w	d5,d0
	cmp.w	d1,d0			*	cmpi.w	#-plmaxspd,d0
	ble.b	?left2
	move.w	d1,d0			*	move.w	#-plmaxspd,d0
?left2:
	move.w	d0,mspeed(a0)
	move.b	#0,mstno(a0)
	rts
?right:
	sub.w	d4,d0			*	subi.w	#plretspd,d0
	bcc.b	?right2
	move.w	#-plstaspd,d0
?right2:
	move.w	d0,mspeed(a0)
	move.b	direc(a0),d0
	addi.b	#$20,d0
	andi.b	#$c0,d0
	bne.b	?end
	cmpi.w	#$400,d0
	blt.b	?end
	move.b	#13,mstno(a0)
	bclr.b	#cd_right,cddat(a0)
	move.w	#$a4,d0
	jsr	soundset
	cmpi.b	#10+2,aircnt(a0)
	bcs.b	?end
	move.b	#word*3,actwk84+r_no0
	move.b	#21,actwk84+patno
?end:
	rts

*------------------------------------------------------------------------------
plwalk_r:
	move.w	mspeed(a0),d0
	bmi.b	?left
?right:
	bclr.b	#cd_right,cddat(a0)
	beq.b	?right1
	bclr.b	#cd_push,cddat(a0)
	move.b	#1,mstno+1(a0)
?right1:
	add.w	d5,d0			*	addi.w	#pladdspd,d0
	cmp.w	d6,d0			*	cmpi.w	#plmaxspd,d0
	blt.b	?right2
	sub.w	d5,d0
	cmp.w	d6,d0			*	cmpi.w	#plmaxspd,d0
	bge.b	?right2
	move.w	d6,d0			*	move.w	#plmaxspd,d0
?right2:
	move.w	d0,mspeed(a0)
	move.b	#0,mstno(a0)
	rts
?left:
	add.w	d4,d0			*	addi.w	#plretspd,d0
	bcc.b	?left2
	move.w	#plstaspd,d0
?left2:
	move.w	d0,mspeed(a0)
	move.b	direc(a0),d0
	addi.b	#$20,d0
	andi.b	#$c0,d0
	bne.b	?end
	cmpi.w	#-$400,d0
	bgt.b	?end
	move.b	#13,mstno(a0)
	bset.b	#cd_left,cddat(a0)
	move.w	#$a4,d0
	jsr	soundset
	cmpi.b	#10+2,aircnt(a0)
	bcs.b	?end
	move.b	#word*3,actwk84+r_no0
	move.b	#21,actwk84+patno
?end:
	rts

*------------------------------------------------------------------------------
*ボールが歩き状態のレバーのチェック
balllmove:
	move.w	plmaxspdwk,d6
	asl.w	#1,d6
	move.w	pladdspdwk,d5
	asr.w	#1,d5
*	move.w	plretspdwk,d4
*	asr.w	#2,d4
	move.w	#$80/4,d4
	;
	tst.b	mizuflag(a0)
	bmi.w	?jump7
	tst.w	falltimer(a0)
	bne.b	?jump2
	btst.b	#2,swdata		; left lever
	beq.b	?jump
	bsr.w	ballwalk_l
?jump:
	btst.b	#3,swdata		; right lever
	beq.b	?jump2
	bsr.w	ballwalk_r
?jump2:
	move.w	mspeed(a0),d0
	beq.b	?jump5
	bmi.b	?left
?right:
	sub.w	d5,d0			*	subi.w	#pladdspd/2,d0
	bcc.b	?right2
	move.w	#0,d0
?right2:
*	cmpi.w	#$0fc0,d0
*	ble.b	?right3
*	move.w	#$0fc0,d0
*?right3:
	move.w	d0,mspeed(a0)
	bra.b	?jump5
?left:
	add.w	d5,d0			*	addi.w	#pladdspd/2,d0
	bcc.b	?left2
	move.w	#0,d0
?left2:
*	cmpi.w	#-$0fc0,d0
*	bge.b	?left3
*	move.w	#-$0fc0,d0
*?left3:
	move.w	d0,mspeed(a0)
?jump5:
	tst.w	mspeed(a0)
	bne.b	?jump7
	tst.b	ballmode(a0)
	bne.b	?jump6
	bclr.b	#cd_ball,cddat(a0)
	move.b	#19,sprvs(a0)
	move.b	#09,sprhs(a0)
	move.b	#05,mstno(a0)
	subq.w	#19-14,yposi(a0)
	bra.b	?jump7
?jump6:
	move.w	#$400,mspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump7
	neg.w	mspeed(a0)
?jump7:
	cmpi.w	#$60,scra_vline
	beq.b	?jump72
	bcc.b	?jump71
	addq.w	#4,scra_vline
?jump71:
	subq.w	#2,scra_vline
?jump72:
	move.b	direc(a0),d0
	jsr	sinset
	muls	mspeed(a0),d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	muls	mspeed(a0),d1
	asr.l	#8,d1
	cmpi.w	#$1000,d1
	ble.b	?jump8
	move.w	#$1000,d1
?jump8:
	cmpi.w	#-$1000,d1
	bge.b	?jump9
	move.w	#-$1000,d1
?jump9:
	move.w	d1,xspeed(a0)
	bra.w	lmovecol
*------------------------------------------------------------------------------
ballwalk_l:
	move.w	mspeed(a0),d0
	beq.b	?left
	bpl.b	?right
?left:
	bset.b	#cd_left,cddat(a0)
	move.b	#2,mstno(a0)
	rts
?right:
	sub.w	d4,d0			*	subi.w	#plretspd/4,d0
	bcc.b	?right2
	move.w	#-plstaspd,d0
?right2:
	move.w	d0,mspeed(a0)
?end:
	rts
*------------------------------------------------------------------------------
ballwalk_r:
	move.w	mspeed(a0),d0
	bmi.b	?left
?right:
	bclr.b	#cd_right,cddat(a0)
	move.b	#2,mstno(a0)
	rts
?left:
	add.w	d4,d0			*	addi.w	#plretspd/4,d0
	bcc.b	?left2
	move.w	#plstaspd,d0
?left2:
	move.w	d0,mspeed(a0)
?end:
	rts
*------------------------------------------------------------------------------
*プレイヤーがジャンプ状態のレバーのチェック
jumpmove:
	move.w	plmaxspdwk,d6
	move.w	pladdspdwk,d5
	asl.w	#1,d5
	;
	btst.b	#cd_ballj,cddat(a0)
	bne.b	jumpmove2
	move.w	xspeed(a0),d0
	btst.b	#2,swdata		; left lever
	beq.b	?jump2
	bset.b	#cd_left,cddat(a0)
	sub.w	d5,d0			*	subi.w	#pladdspd2,d0
	move.w	d6,d1
	neg.w	d1
	cmp.w	d1,d0			*	cmpi.w	#-plmaxspd,d0
	bgt.b	?jump2
	move.w	d1,d0			*	move.w	#-plmaxspd,d0
?jump2:
	btst.b	#3,swdata		; right lever
	beq.b	?jump4
	bclr.b	#cd_right,cddat(a0)
	add.w	d5,d0			*	addi.w	#pladdspd2,d0
	cmp.w	d6,d0			*	cmpi.w	#plmaxspd,d0
	blt.b	?jump4
	move.w	d6,d0			*	move.w	#plmaxspd,d0
?jump4:
	move.w	d0,xspeed(a0)
jumpmove2:
	cmpi.w	#$60,scra_vline
	beq.b	?jump6
	bcc.b	?jump5
	addq.w	#4,scra_vline
?jump5:
	subq.w	#2,scra_vline
?jump6:
	cmpi.w	#$fc00,yspeed(a0)
	bcs.b	?end
	move.w	xspeed(a0),d0
	move.w	d0,d1
	asr.w	#5,d1
	beq.b	?end
	bmi.b	?left
?right:
	sub.w	d1,d0
	bcc.b	?right2
	move.w	#0,d0
?right2:
	move.w	d0,xspeed(a0)
	rts
?left:
	sub.w	d1,d0
	bcs.b	?left2
	move.w	#0,d0
?left2:
	move.w	d0,xspeed(a0)
?end:
	rts

*------------------------------------------------------------------------------
*スクロールのリミットチェック
limitchk:
	move.l	xposi(a0),d1
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d1
	swap	d1
	move.w	scralim_left,d0
	addi.w	#$10,d0
	cmp.w	d1,d0
	bhi.b	?jump2
	move.w	scralim_right,d0
	addi.w	#$128,d0
	tst.b	bossstart
	bne.b	?jump0
	addi.w	#$40,d0
?jump0:
	cmp.w	d1,d0
	bls.b	?jump
?jump3:
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	blt.b	?jump1
	rts
?jump1:
	jmp	playdieset	;@@@	bra.w	playdieset

	ifnz	0
	cmpi.w	#$1001,stageno
	bne.w	playdieset_	;@@@	bne.w	playdieset
	cmpi.w	#$2000,xposi(a0)
	bcs.w	playdieset_	;@@@	bcs.w	playdieset
	clr.b	plflag
	move.w	#1,gameflag
	move.w	#$103,stageno
	rts
	endif
?jump:
?jump2:
	move.w	d0,xposi(a0)
	move.w	#$0000,xposi+2(a0)
	move.w	#$0000,xspeed(a0)
	move.w	#$0000,mspeed(a0)
	bra.b	?jump3

*------------------------------------------------------------------------------
*ボールのチェック
ballchk:
	tst.b	mizuflag(a0)
	bmi.b	?end
	move.w	mspeed(a0),d0
	bpl.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#$0080,d0
	bcs.b	?end
	move.b	swdata+0,d0
	andi.b	#$c,d0			; left & right lecer check
	bne.b	?end
	btst.b	#1,swdata+0		; down lever
	bne.b	ballset
?end:
	rts
ballset:
	btst.b	#cd_ball,cddat(a0)
	beq.b	?change
	rts
?change:
	bset.b	#cd_ball,cddat(a0)
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.b	#2,mstno(a0)
	addq.w	#19-14,yposi(a0)
	move.w	#$be,d0			*$a1,d0
	jsr	soundset
	tst.w	mspeed(a0)
	bne.b	?end
	move.w	#$200,mspeed(a0)
?end:
	rts

*------------------------------------------------------------------------------
*ジャンプのチェック
jumpchk:
*$02f9~$036d	$0074
*$f8c8 $f900 $f938 $f970 $f9a8 $f9e0 $fa18 $fa50 $fa88 $fac0 $faf8 $fb30 $fb68
*$fba0 $fbd8 $fc10 $fc48 $fc80 $fcb8 $fcf0 $fd28 $fd60 $fd98 $fdd0 $fe08 $fe40
*$fe78 $feb0 $fee8 $ff20 $ff58 $ff90 $ffc8 $0000 $0038 $0070 $00a8 $00e0 $0118

	move.b	swdata+1,d0
	andi.b	#$70,d0			; a or b or c button check
	beq.w	?end

	moveq	#0,d0
	move.b	direc(a0),d0
	addi.b	#$80,d0
	bsr.w	dircolj
	cmpi.w	#6,d1
	blt.w	?end

	move.w	#pljump,d2
	tst.b	ssonicflag
	beq.b	?jumps
	move.w	#pljumps,d2
?jumps:
	btst.b	#cd_water,cddat(a0)
	beq.b	?jump0
	move.w	#pljump_w,d2
?jump0:
	moveq	#0,d0
	move.b	direc(a0),d0
	subi.b	#$40,d0
	jsr	sinset
	muls	d2,d1
	asr.l	#8,d1
	add.w	d1,xspeed(a0)
	muls	d2,d0
	asr.l	#8,d0
	add.w	d0,yspeed(a0)

	bset.b	#cd_jump,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	addq.l	#4,sp
	move.b	#1,jumpflag(a0)
	clr.b	fcolflag(a0)

	move.w	#$a0,d0
	jsr	soundset

	move.b	#19,sprvs(a0)
	move.b	#09,sprhs(a0)
*	tst.b	actwk17
*	bne.b	?jump3
	btst.b	#cd_ball,cddat(a0)
	bne.b	?jump
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.b	#2,mstno(a0)
	bset.b	#cd_ball,cddat(a0)
	addq.w	#19-14,yposi(a0)
?end:
	rts
*?jump3:
*	move.b	#19,mstno(a0)
*	rts
?jump:
	bset.b	#cd_ballj,cddat(a0)
	rts

jumpchk2:
	tst.b	jumpflag(a0)
	beq.b	?jump
	move.w	#-$0400,d1
	btst.b	#cd_water,cddat(a0)
	beq.b	?jump0
	move.w	#-$0200,d1
?jump0:
*	cmpi.w	#-$0400,yspeed(a0)	*	$fc00<=yspeed
*	bge.b	?end
	cmp.w	yspeed(a0),d1
	ble.b	?end
	move.b	swdata+0,d0
	andi.b	#$70,d0			; a or b or c button check
	bne.b	?end
*	move.w	#-$0400,yspeed(a0)
	move.w	d1,yspeed(a0)
?end:
	tst.b	yspeed(a0)
	beq.b	?ssonicchk
	rts
?jump:
	tst.b	ballmode(a0)
	bne.b	?end2
	cmpi.w	#-$0fc0,yspeed(a0)
	bge.b	?end2
	move.w	#-$0fc0,yspeed(a0)
?end2:
	rts
?ssonicchk:
	tst.b	ssonicflag
	bne.b	?ssonicchk2
	cmpi.b	#7,chaoscnt+1
	bne.b	?ssonicchk2
	cmpi.w	#50,plring
	bcs.b	?ssonicchk2
	tst.b	pltime_f
	beq.b	?ssonicchk2
*super sonic
	move.b	#1,clchgflagss
	move.b	#15,clchgtimss		; color change timer
	move.b	#1,ssonicflag
	move.b	#$81,playerflag(a0)
	move.b	#31,mstno(a0)
	move.b	#ssfx_act,actwk81
	move.w	#plmaxspds,plmaxspdwk
	move.w	#pladdspds,pladdspdwk
	move.w	#plretspds,plretspdwk
	move.w	#0,mutekitimer(a0)
	bset.b	#plpower_mb,plpower(a0)	*player power muteki
	move.w	#$df,d0
	jsr	soundset
	move.w	#$96,d0
	jmp	bgmset
?ssonicchk2:
	rts

ssonicctr:
	tst.b	ssonicflag
	beq.w	?end
	tst.b	pltime_f
	beq.b	?jump3
	subq.w	#1,ssonictimer
	bpl.w	?end
	move.w	#60,ssonictimer
	tst.w	plring
	beq.b	?jump3
	ori.b	#$01,plring_f
	cmpi.w	#1,plring
	beq.b	?jump
	cmpi.w	#10,plring
	beq.b	?jump
	cmpi.w	#100,plring
	bne.b	?jump2
?jump:
	ori.b	#$80,plring_f
?jump2:
	subq.w	#1,plring
	bne.b	?end
?jump3:
	move.b	#2,clchgflagss
	move.w	#5*8,clchgcntss
	move.b	#0,ssonicflag
	move.b	#1,mstno+1(a0)
	move.w	#1,mutekitimer(a0)
	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
	btst.b	#cd_water,cddat(a0)
	beq.b	?end
	move.w	#plmaxspd/2,plmaxspdwk
	move.w	#pladdspd/2,pladdspdwk
	move.w	#plretspd/2,plretspdwk
?end:
	rts

*------------------------------------------------------------------------------
dashchk:
	tst.b	dashmode(a0)
	bne.b	dashchk2
	cmpi.b	#08,mstno(a0)
	bne.b	?end
	move.b	swdata+1,d0
	andi.b	#$70,d0			; a or b or c button check
	beq.w	?end

	move.b	#9,mstno(a0)
	move.w	#$e0,d0
	jsr	soundset
	addq.l	#4,sp
	move.b	#1,dashmode(a0)
	move.w	#0,dashtimer(a0)
	cmpi.b	#10+2,aircnt(a0)
	bcs.b	?jump
	move.b	#2,actwk84+mstno
?jump:
	bsr.w	limitchk
	bsr.w	fcol
?end:
	rts
dashchk2:
	move.b	swdata+0,d0
*	andi.b	#$70,d0
	btst	#1,d0	;@@@	btst.b	#1,d0
	bne.w	?jump

	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.b	#2,mstno(a0)
	addq.w	#19-14,yposi(a0)

	move.b	#0,dashmode(a0)
*	move.w	#$2000,scrollwait
	moveq	#0,d0
	move.b	dashtimer(a0),d0
	add.w	d0,d0
*	move.w	#$900,mspeed(a0)
	move.w	?tbl(pc,d0.w),mspeed(a0)
	tst.b	ssonicflag
	beq.b	?jumps
*	move.w	#$c00,mspeed(a0)
	move.w	?tbls(pc,d0.w),mspeed(a0)
?jumps:
	move.w	mspeed(a0),d0
	subi.w	#$800,d0
	add.w	d0,d0
	andi.w	#$1f00,d0
	neg.w	d0
	addi.w	#$2000,d0
	move.w	d0,scrollwait

	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	neg.w	mspeed(a0)
?jump0:
	bset.b	#cd_ball,cddat(a0)
	move.b	#0,actwk84+mstno
	move.w	#$bc,d0
	jsr	soundset
	bra.b	?end
?tbl:
	dc.w	$800,$880,$900,$980,$a00,$a80,$b00,$b80,$c00
?tbls:
	dc.w	$b00,$b80,$c00,$c80,$d00,$d80,$e00,$e80,$f00
?jump:
	tst.w	dashtimer(a0)
	beq.b	?jump2
	move.w	dashtimer(a0),d0
	lsr.w	#5,d0
	sub.w	d0,dashtimer(a0)
	bcc.b	?jump2
	move.w	#0,dashtimer(a0)
?jump2:
	move.b	swdata+1,d0
	andi.b	#$70,d0			; a or b or c button check
	beq.w	?end
	move.w	#$900,mstno(a0)
	move.w	#$e0,d0
	jsr	soundset
	addi.w	#$200,dashtimer(a0)
	cmpi.w	#$800,dashtimer(a0)
	bcs.b	?end
	move.w	#$800,dashtimer(a0)
?end:
	addq.l	#4,sp

	cmpi.w	#$60,scra_vline
	beq.b	?jump72
	bcc.b	?jump71
	addq.w	#4,scra_vline
?jump71:
	subq.w	#2,scra_vline
?jump72:
	bsr.w	limitchk
	bsr.w	fcol
	rts
*------------------------------------------------------------------------------
*傾斜スピードのセット
keispd:
*	move.b	swdata,d0
*	andi.b	#$40,d0			; a button check
*	bne.b	?end
*	btst.b	#cd_ball,cddat(a0)
*	bne.b	keispd2
		move.b	direc(a0),d0
		addi.b	#$60,d0
		cmpi.b	#$c0,d0
		bcc.b	?end
	move.b	direc(a0),d0
	jsr	sinset
	muls	#$0020,d0		*#$002a,d0	;$0038
	asr.l	#8,d0
	tst.w	mspeed(a0)
	beq.b	?end
	bmi.b	?jump3
	tst.w	d0
	beq.b	?jump2
	add.w	d0,mspeed(a0)
*	bcs.b	?jump2
*	bset.b	#cd_jump,cddat(a0)
?jump2:
	rts
?jump3:
	add.w	d0,mspeed(a0)
*	bcc.b	?jump4
*	bset.b	#cd_jump,cddat(a0)
?jump4:
?end:
	rts
keispd2:
		move.b	direc(a0),d0
		addi.b	#$60,d0
		cmpi.b	#$c0,d0
		bcc.b	?end

	move.b	direc(a0),d0
	jsr	sinset
	muls	#$0050,d0		*	muls	$0020,d0
	asr.l	#8,d0			*	asr.l	#7,d0
	tst.w	mspeed(a0)
	bmi.b	?jump3
	tst.w	d0
	bpl.b	?jump2
	asr.l	#2,d0
?jump2:
	add.w	d0,mspeed(a0)
	rts
?jump3:
	tst.w	d0
	bmi.b	?jump4
	asr.l	#2,d0
?jump4:
	add.w	d0,mspeed(a0)
?end:
	rts

*------------------------------------------------------------------------------
*プレイヤーが落下するかのチェック
fallchk:
	nop
	tst.b	fcolflag(a0)
	bne.b	?end
	tst.w	falltimer(a0)
	bne.b	?jump
	move.b	direc(a0),d0
	addi.b	#$20,d0
	andi.b	#$c0,d0
	beq.b	?end
*	addi.b	#$40-1,d0
*	cmpi.b	#$80-1,d0
*	bcs.b	?end
*	move.w	yspeed(a0),d0
*	cmpi.w	#$000,d0
*	blt.b	?end
	move.w	mspeed(a0),d0
	bpl.b	?jump2
	neg.w	d0
?jump2:
	cmpi.w	#$280,d0
	bcc.b	?end
	clr.w	mspeed(a0)		*3/12 naka
	bset.b	#cd_jump,cddat(a0)
	move.w	#1*30,falltimer(a0)
?end:
	rts
?jump:
	subq.w	#1,falltimer(a0)
	rts

*------------------------------------------------------------------------------
*------------------------------------------------------------------------------
*ジャンプ中にディレクションを０に戻す
*direccnt	equ	$2c		;1: direction counter
*direcspd	equ	$2d		;1: direction speed
direcchg:
	move.b	direc(a0),d0
	beq.b	?jump4
	bpl.b	?jump2
	addq.b	#2,d0
	bcc.b	?jump
	moveq	#0,d0
?jump:
	bra.b	?jump3
?jump2:
	subq.b	#2,d0
	bcc.b	?jump3
	moveq	#0,d0
?jump3:
	move.b	d0,direc(a0)
?jump4:
	move.b	direc+1(a0),d0
	beq.b	?end
	tst.w	mspeed(a0)
	bmi.b	?jump6
?jump40:
	move.b	direcspd(a0),d1
	add.b	d1,d0
	bcc.b	?jump5
	subq.b	#1,direccnt(a0)
	bcc.b	?jump5
	move.b	#0,direccnt(a0)
	moveq	#0,d0
?jump5:
	bra.b	?jump7
?jump6:
	tst.b	sloopflag(a0)
	bne.b	?jump40
	move.b	direcspd(a0),d1
	sub.b	d1,d0
	bcc.b	?jump7
	subq.b	#1,direccnt(a0)
	bcc.b	?jump7
	move.b	#0,direccnt(a0)
	moveq	#0,d0
?jump7:
	move.b	d0,direc+1(a0)
?end:
	rts

*------------------------------------------------------------------------------
*ジャンプ時のコリジョンチェック
jumpdotmax	equ	-8
jumpcolchk:
	move.l	#zonescdwk,scdadr
	cmpi.b	#rideonflag,rideonwk(a0)
	beq.b	?jump1
	move.l	#zonescdwkb,scdadr
?jump1:
*	moveq	#hitcolflag,d5		; hit colition flag
	move.b	hitcolwk(a0),d5

	move.w	xspeed(a0),d1
	move.w	yspeed(a0),d2
	jsr	atan
*	move.b	d0,jumpdirec(a0)	; jump direction
*	move.b	d0,debugwork
	subi.b	#$40-$20,d0
*	move.b	d0,debugwork+1
	andi.b	#$c0,d0
*	move.b	d0,debugwork+2
*	cmpi.b	#$00,d0
*	beq.w	jumpcol_d
	cmpi.b	#$40,d0
	beq.w	jumpcol_l
	cmpi.b	#$80,d0
	beq.w	jumpcol_u
	cmpi.b	#$c0,d0
	beq.w	jumpcol_r
*down check
jumpcol_d:
	bsr.w	dircol_l2
	tst.w	d1
	bpl.b	?jump2
	sub.w	d1,xposi(a0)
	move.w	#0,xspeed(a0)
?jump2:
	bsr.w	dircol_r2
	tst.w	d1
	bpl.b	?jump3
	add.w	d1,xposi(a0)
	move.w	#0,xspeed(a0)
?jump3:
	bsr.w	dircol_d
*	move.b	d1,debugwork+3
	tst.w	d1
	bpl.b	?end

	move.b	yspeed(a0),d2
	addq.b	#8,d2
	neg.b	d2
	cmp.b	d2,d1
	bge.b	?jump
	cmp.b	d2,d0
	blt.b	?end
?jump:
	add.w	d1,yposi(a0)
	move.b	d3,direc(a0)
	bsr.w	jumpcolsubb
*	move.b	#0,mstno(a0)
	move.b	d3,d0
	addi.b	#$20,d0
	andi.b	#$40,d0
	bne.b	?jump4
	move.b	d3,d0
	addi.b	#$10,d0
	andi.b	#$20,d0
	beq.b	?jump6
	asr.w	yspeed(a0)
	bra.b	?jump5
?jump6:
	move.w	#0,yspeed(a0)
	move.w	xspeed(a0),mspeed(a0)
	rts
?jump4:
	move.w	#0,xspeed(a0)
	cmpi.w	#$0fc0,yspeed(a0)
	ble.b	?jump5
	move.w	#$0fc0,yspeed(a0)
?jump5:
	move.w	yspeed(a0),mspeed(a0)
	tst.b	d3
	bpl.b	?end
	neg.w	mspeed(a0)
?end:
	rts

*left check
jumpcol_l:
	bsr.w	dircol_l2
	tst.w	d1
	bpl.b	?jump2
	sub.w	d1,xposi(a0)
*	move.b	d3,direc(a0)
*	bclr.b	#cd_walk,cddat(a0)
	move.w	#0,xspeed(a0)
	move.w	yspeed(a0),mspeed(a0)
	rts
?jump2:
	bsr.w	dircol_u
	tst.w	d1
	bpl.b	?jump3
	sub.w	d1,yposi(a0)
	tst.w	yspeed(a0)
	bpl.b	?jump5
	move.w	#0,yspeed(a0)
*	btst.b	#cd_ball,cddat(a0)
*	beq.b	?jump5
*	move.b	d3,direc(a0)
*	bclr.b	#cd_walk,cddat(a0)
*	move.w	xspeed(a0),mspeed(a0)
*	neg.w	mspeed(a0)
?jump5:
	rts
?jump3:
	tst.w	yspeed(a0)
	bmi.b	?jump4
	bsr.w	dircol_d
	tst.w	d1
	bpl.b	?jump4
*	move.b	yspeed(a0),d0
*	addq.b	#8,d0
*	neg.b	d0
*	cmp.b	d0,d1
*	cmpi.w	#jumpdotmax,d1
*	blt.b	?jump4
	add.w	d1,yposi(a0)
	move.b	d3,direc(a0)
	bsr.w	jumpcolsubb
*	move.b	#0,mstno(a0)
	move.w	#0,yspeed(a0)
	move.w	xspeed(a0),mspeed(a0)
?jump4:
	rts

*up check
jumpcol_u:
	bsr.w	dircol_l2
	tst.w	d1
	bpl.b	?jump2
	sub.w	d1,xposi(a0)
	move.w	#0,xspeed(a0)
?jump2:
	bsr.w	dircol_r2
	tst.w	d1
	bpl.b	?jump3
	add.w	d1,xposi(a0)
	move.w	#0,xspeed(a0)
?jump3:
	bsr.w	dircol_u
	tst.w	d1
	bpl.b	?end
	sub.w	d1,yposi(a0)
	move.b	d3,d0
	addi.b	#$20,d0
	andi.b	#$40,d0
	bne.b	?jump4
	move.w	#0,yspeed(a0)
	rts
?jump4:
	move.b	d3,direc(a0)
	bsr.w	jumpcolsubb
	move.w	yspeed(a0),mspeed(a0)
	tst.b	d3
	bpl.b	?end
	neg.w	mspeed(a0)
?end:
	rts

*right check
jumpcol_r:
	bsr.w	dircol_r2
	tst.w	d1
	bpl.b	?jump2
	add.w	d1,xposi(a0)
*	move.b	d3,direc(a0)
*	bclr.b	#cd_walk,cddat(a0)
	move.w	#0,xspeed(a0)
	move.w	yspeed(a0),mspeed(a0)
	rts
?jump2:
	bsr.w	dircol_u
	tst.w	d1
	bpl.b	?jump3
	sub.w	d1,yposi(a0)
	tst.w	yspeed(a0)
	bpl.b	?jump5
	move.w	#0,yspeed(a0)
*	btst.b	#cd_ball,cddat(a0)
*	beq.b	?jump5
*	move.b	d3,direc(a0)
*	bclr.b	#cd_walk,cddat(a0)
*	move.w	xspeed(a0),mspeed(a0)
*	neg.w	mspeed(a0)
?jump5:
	rts
?jump3:
	tst.w	yspeed(a0)
	bmi.b	?jump4
	bsr.w	dircol_d
	tst.w	d1
	bpl.b	?jump4
*	move.b	yspeed(a0),d0
*	addq.b	#8,d0
*	neg.b	d0
*	cmp.b	d0,d1
*	cmpi.w	#jumpdotmax,d1
*	blt.b	?jump4
	add.w	d1,yposi(a0)
	move.b	d3,direc(a0)
	bsr.w	jumpcolsubb
*	move.b	#0,mstno(a0)
	move.w	#0,yspeed(a0)
	move.w	xspeed(a0),mspeed(a0)
?jump4:
	rts
jumpcolsubb:
	tst.b	ballmode(a0)
	bne.b	jumpcolsubb2
	move.b	#0,mstno(a0)
jumpcolsub:
	cmpi.b	#play00_act,actno(a0)
	bne.w	jumpcolsub2
	btst.b	#cd_ball,cddat(a0)
	beq.b	?jump
	bclr.b	#cd_ball,cddat(a0)
	move.b	#19,sprvs(a0)
	move.b	#09,sprhs(a0)
	move.b	#0,mstno(a0)
	subq.w	#19-14,yposi(a0)
?jump:
*	move.w	#0,falltimer(a0)	*3/12 naka
jumpcolsubb2:
	bclr.b	#cd_walk,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_ballj,cddat(a0)
	move.b	#0,jumpflag(a0)
	move.w	#0,emyscorecnt
	move.b	#0,direc+1(a0)
	move.b	#0,sloopflag(a0)
	move.b	#0,direccnt(a0)
	move.w	#0,levertimer
	cmpi.b	#20,mstno(a0)		*hang pattern
	bne.b	?end
	move.b	#0,mstno(a0)
?end:
	rts

;------------------------------------------------------------------------------
play00damage:
	ifnz	rom
	tst.w	debugflag
	beq.b	?jump0
	btst.b	#4,swdata1+1
	beq.b	?jump0
	move.w	#1,editmode
	clr.b	plautoflag
	rts
?jump0:
	endif

	tst.b	r_no1(a0)
	bmi.w	play00damage2
	jsr	speedset2
	addi.w	#$0030,yspeed(a0)
	btst.b	#cd_water,cddat(a0)
	beq.b	?jump
	subi.w	#$0020,yspeed(a0)
?jump:
	cmpi.w	#$ff00,scralim_up
	bne.b	?jump1
	andi.w	#$7ff,yposi(a0)
?jump1:
	bsr.w	?sub
	bsr.w	limitchk
	bsr.w	playposiwkset
	bsr.w	patchgmain
	bsr.w	playwrt
	jmp	actionsub
?sub:
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	blt.w	playdieset_	;@@@	blt.w	playdieset
	bsr.w	jumpcolchk		* jump colition check
*	bsr.w	jumpcol_d
	btst.b	#cd_jump,cddat(a0)
	bne.b	?end
	moveq	#0,d0
	move.w	d0,yspeed(a0)
	move.w	d0,xspeed(a0)
	move.w	d0,mspeed(a0)
	move.b	d0,playerflag(a0)
*	tst.b	r_no1(a0)
*	beq.b	?jump2
*	move.b	#-1,r_no1(a0)
*	move.b	#11,mstno(a0)
*	rts
*?jump2:
	move.b	#0,mstno(a0)
	subq.b	#word,r_no0(a0)
	move.w	#2*60,nocolitimer(a0)
	move.b	#0,dashmode(a0)
?end:
	rts
play00damage2:
*	cmpi.b	#11,mstno(a0)
*	bne.b	?jump
*	move.b	swdata1+1,d0
*	andi.b	#$7f,d0
*	beq.b	?jump2
*?jump:
	subq.b	#word,r_no0(a0)
	move.b	#0,r_no1(a0)
*?jump2:
	bsr.w	playposiwkset
	bsr.w	patchgmain
	bsr.w	playwrt
	jmp	actionsub

*------------------------------------------------------------------------------
play00die:
	ifnz	rom
	tst.w	debugflag
	beq.b	?jump4
	btst.b	#4,swdata1+1
	beq.b	?jump4
	move.w	#1,editmode
	clr.b	plautoflag
	rts
?jump4:
	endif
	bsr.w	play00diesub
	jsr	speedset
	bsr.w	playposiwkset
	bsr.w	patchgmain
	bsr.w	playwrt
	jmp	actionsub
play00diesub:
	move.b	#1,scrollstop
?sub:
	move.b	#0,dashmode(a0)
	move.w	scralim_down,d0
	addi.w	#$00e0+$20,d0
	cmp.w	yposi(a0),d0
	bge.w	?end

	move.b	#word*4,r_no0(a0)
	move.w	#1*60,dietimer(a0)

*	move.w	#-$38,yspeed(a0)
	addq.b	#1,pl_suu_f
	subq.b	#1,pl_suu
	bne.b	?jump
	move.w	#0,dietimer(a0)
	move.b	#gameover_act,actwk02
	move.b	#gameover_act,actwk03
	move.b	#1,actwk03+patno
	move.w	a0,actwk02+$3e
	clr.b	pltimeover_f
?jump0:
	clr.b	pltime_f
	clr.b	pl2time_f
	move.b	#word*4,r_no0(a0)
	move.w	#$9b,d0
	jsr	bgmset
*	move.w	#$fc,d0			*sound speed down
*	jsr	soundset
	moveq	#3,d0			; gameover set
	jmp	divdevset
?jump:
	tst.b	pltimeover_f
	beq.b	?jump5
	move.w	#0,dietimer(a0)
	move.b	#gameover_act,actwk02
	move.b	#gameover_act,actwk03
	move.b	#2,actwk02+patno
	move.b	#3,actwk03+patno
	move.w	a0,actwk02+$3e
	bra.b	?jump0
?jump5:
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	move.b	#0,scrollstop
	move.b	#word*5,r_no0(a0)
	move.w	plxposi_s,xposi(a0)
	move.w	plyposi_s,yposi(a0)
	move.w	plsproffset_s,sproffset(a0)
	move.w	plrideonwk_s,rideonwk(a0)
	clr.w	plring
	clr.b	plring_f2
*	tst.b	plflag
*	beq.b	?jump6
*	move.w	plring_s,plring
*	move.b	plring_f2_s,plring_f2
*?jump6:
	move.b	#$00,playerflag(a0)
	move.b	#05,mstno(a0)
	move.w	#$0000,xspeed(a0)
	move.w	#$0000,yspeed(a0)
	move.w	#$0000,mspeed(a0)
	move.b	#2,cddat(a0)
	move.w	#0,falltimer(a0)
	move.w	#0,dietimer(a0)
?jumpd:
?end:
	rts

*------------------------------------------------------------------------------
play00erase:
	tst.w	dietimer(a0)
	beq.b	?end
	subq.w	#1,dietimer(a0)
	bne.b	?end
	move.w	#1,gameflag
?end:
	rts
;------------------------------------------------------------------------------
play00finchk:
	tst.w	scra_hz
	bne.b	?jump
	tst.w	scra_vz
	bne.b	?jump
	move.b	#word*1,r_no0(a0)
?jump:
	bsr.w	patchgmain
	bsr.w	playwrt
	jmp	actionsub
*------------------------------------------------------------------------------
*プレイヤーパターンチェンジ
playpatchg:
patchgmain:
	lea	playchg,a1
	tst.b	ssonicflag
	beq.b	?jumps
	lea	sschg,a1
?jumps:
	moveq	#0,d0
	move.b	mstno(a0),d0
	cmp.b	mstno+1(a0),d0
	beq.b	?jump
	move.b	d0,mstno+1(a0)
	move.b	#0,patcnt(a0)
	move.b	#0,pattim(a0)
	bclr.b	#cd_push,cddat(a0)
?jump:
	add.w	d0,d0
	adda.w	(a1,d0.w),a1
	;
	move.b	(a1),d0
	bmi.b	playrunchg	*走りパターン 高速走りパターン 回転パターン
	move.b	cddat(a0),d1		*現在のプレイヤーの方向は？
	andi.b	#1,d1			*　（右向きか左向きか）
	andi.b	#$fc,actflg(a0)
	or.b	d1,actflg(a0)
	subq.b	#1,pattim(a0)
	bpl.b	patchgend
	move.b	d0,pattim(a0)
patchgmain2:
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	1(a1,d1.w),d0
	cmpi.b	#$f0,d0
	bcc.b	patchgsub
patchgsubend:
	move.b	d0,patno(a0)
	addq.b	#1,patcnt(a0)
patchgend:
	rts
patchgsub:
	addq.b	#1,d0
	bne.b	?sub2
;-1
	move.b	#0,patcnt(a0)
	move.b	1(a1),d0
	bra.b	patchgsubend
?sub2:
	addq.b	#1,d0
	bne.b	?sub3
;-2
	move.b	2(a1,d1.w),d0
	sub.b	d0,patcnt(a0)
	sub.b	d0,d1
	move.b	1(a1,d1.w),d0
	bra.b	patchgsubend
?sub3:
	addq.b	#1,d0
	bne.b	?sub4
;-3
	move.b	2(a1,d1.w),mstno(a0)
?sub4:
	rts

;------------------------------------------------------------------------------
playrunchg:
	addq.b	#1,d0
	bne.w	playrunchg2

	moveq	#0,d0
	move.b	direc+1(a0),d0
	bne.w	playrunchg1
	moveq	#0,d1
	move.b	direc(a0),d0
	bmi.b	?jump
	beq.b	?jump
	subq.b	#1,d0
?jump:
	move.b	cddat(a0),d2
	andi.b	#1,d2
	bne.b	?jump2
	not.b	d0
?jump2:
	addi.b	#$10,d0
	bpl.b	?jump3
	moveq	#3,d1
?jump3:
	andi.b	#$fc,actflg(a0)
	eor.b	d1,d2
	or.b	d2,actflg(a0)
	btst.b	#cd_push,cddat(a0)
	bne.w	playrunchg3
	lsr.b	#5-1,d0
	andi.b	#3*2,d0
* 0 = 0ﾟ 2 = 45ﾟ 4 = 90ﾟ 6 = 135ﾟ
*走りパターン		UDLR 0ﾟ		06 07 08 09 10 11	０
*			UDLR 45ﾟ	12 13 14 15 16 17
*			UDLR 90ﾟ	18 19 20 21 22 23
*			UDLR 135ﾟ	24 25 26 27 28 29
*高速走りパターン	UDLR 0ﾟ		30 31 32 33		１
*			UDLR 45ﾟ	34 35 36 37
*			UDLR 90ﾟ	38 39 40 41
*			UDLR 135ﾟ	42 43 44 45
	move.w	mspeed(a0),d2
	bpl.b	?jump4
	neg.w	d2
?jump4:
	tst.b	mizuflag(a0)
	bpl.w	?jump42
	add.w	d2,d2
?jump42:
	tst.b	ssonicflag
	bne.b	?jumps

	lea	plchg01,a1		*高速走りパターン
	cmpi.w	#$0600,d2
	bcc.b	?jump5
	lea	plchg00,a1		*走りパターン
	add.b	d0,d0
?jump5:
	add.b	d0,d0
	move.b	d0,d3
	*
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	1(a1,d1.w),d0
	cmpi.b	#$ff,d0
	bne.b	?jump8
	move.b	#0,patcnt(a0)
	move.b	1(a1),d0
?jump8:
	move.b	d0,patno(a0)
	add.b	d3,patno(a0)

	subq.b	#1,pattim(a0)
	bpl.b	?end
	neg.w	d2
	addi.w	#$0800,d2
	bpl.b	?jump7
	moveq	#0,d2
?jump7:
	lsr.w	#8,d2
	move.b	d2,pattim(a0)
	addq.b	#1,patcnt(a0)
?end:
	rts

?jumps:
	lea	sschg01,a1		*高速走りパターン
	cmpi.w	#$0800,d2
	bcc.b	?jumps5
	lea	sschg00,a1		*走りパターン
	add.b	d0,d0
	add.b	d0,d0
	bra.b	?jumps6
?jumps5:
	lsr.b	#1,d0
?jumps6:
	move.b	d0,d3
	*
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	1(a1,d1.w),d0
	cmpi.b	#$ff,d0
	bne.b	?jumps8
	move.b	#0,patcnt(a0)
	move.b	1(a1),d0
?jumps8:
	move.b	d0,patno(a0)
	add.b	d3,patno(a0)
	move.b	gametimer+1,d1
	andi.b	#3,d1
	bne.b	?jumps9
	cmpi.b	#181,patno(a0)
	bcc.b	?jumps9
	addi.b	#32,patno(a0)
?jumps9:
	subq.b	#1,pattim(a0)
	bpl.b	?ends
	neg.w	d2
	addi.w	#$0800,d2
	bpl.b	?jumps7
	moveq	#0,d2
?jumps7:
	lsr.w	#8,d2
*	lsr.w	#1,d2
	move.b	d2,pattim(a0)
	addq.b	#1,patcnt(a0)
?ends:
	rts

playrunchg1:
;shuttle loop
	move.b	direc+1(a0),d0
	moveq	#0,d1
	move.b	cddat(a0),d2
	andi.b	#1,d2
	bne.b	?left
?right:
	andi.b	#$fc,actflg(a0)
*	eor.b	d1,d2
*	moveq	#0,d2
*	or.b	d2,actflg(a0)

	addi.b	#$16/2,d0
	divu	#$16,d0
	addi.b	#95,d0
	move.b	d0,patno(a0)
	move.b	#0,pattim(a0)
	rts
?left:
	andi.b	#$fc,actflg(a0)
	tst.b	sloopflag(a0)
	beq.b	?jump
	ori.b	#1,actflg(a0)
	addi.b	#$16/2,d0
	bra.b	?jump2
?jump:
*	moveq	#3,d2
*	eor.b	d1,d2
	ori.b	#3,actflg(a0)

	neg.b	d0
	addi.b	#$16/2+$16*6,d0
?jump2:
	divu	#$16,d0
	addi.b	#95,d0
	move.b	d0,patno(a0)
	move.b	#0,pattim(a0)
	rts

playrunchg2:
	subq.b	#1,pattim(a0)
	bpl.w	patchgend
	addq.b	#1,d0
	bne.b	playrunchg3
*回転パターン		LR		46 47 48 49 50		２
*			LR		46 47 50 48 49 50	３
	move.w	mspeed(a0),d2
	bpl.b	?jump
	neg.w	d2
?jump:
*	tst.b	dashmode(a0)
*	beq.b	?jump1
*	move.w	#$800,d2
*?jump1:
	lea	plchg03,a1		*高速回転パターン
	cmpi.w	#$0600,d2
	bcc.b	?jump2
	lea	plchg02,a1		*回転パターン
?jump2:
	neg.w	d2
	addi.w	#$0400,d2
	bpl.b	?jump3
	moveq	#0,d2
?jump3:
	lsr.w	#8,d2
	move.b	d2,pattim(a0)
	move.b	cddat(a0),d1		*現在のプレイヤーの方向は？
	andi.b	#1,d1			*　（右向きか左向きか）
	andi.b	#$fc,actflg(a0)
	or.b	d1,actflg(a0)
	bra.w	patchgmain2

playrunchg3:
*押し歩きパターン	LR		69 70 71 72		４
	subq.b	#1,pattim(a0)
	bpl.w	patchgend

	move.w	mspeed(a0),d2
	bmi.b	?jump
	neg.w	d2
?jump:
	addi.w	#$0800,d2
	bpl.b	?jump3
	moveq	#0,d2
?jump3:
	lsr.w	#8-2,d2
	move.b	d2,pattim(a0)
	lea	plchg04,a1		*押し歩きパターン
	tst.b	ssonicflag
	beq.b	?jumps
	lea	sschg04,a1
?jumps:
	move.b	cddat(a0),d1		*現在のプレイヤーの方向は？
	andi.b	#1,d1			*　（右向きか左向きか）
	andi.b	#$fc,actflg(a0)
	or.b	d1,actflg(a0)
	bra.w	patchgmain2

;------------------------------------------------------------------------------
*1312551355152213551355135513551655135513666135551655513555135555  by M.Yumie
playchg:
	dc.w	plchg00-playchg,plchg01-playchg,plchg02-playchg,plchg03-playchg
	dc.w	plchg04-playchg,plchg05-playchg,plchg06-playchg,plchg07-playchg
	dc.w	plchg08-playchg,plchg09-playchg,plchg10-playchg,plchg11-playchg
	dc.w	plchg12-playchg,plchg13-playchg,plchg14-playchg,plchg15-playchg
	dc.w	plchg16-playchg,plchg17-playchg,plchg18-playchg,plchg19-playchg
	dc.w	plchg20-playchg,plchg21-playchg,plchg22-playchg,plchg23-playchg
	dc.w	plchg24-playchg,plchg25-playchg,plchg26-playchg,plchg27-playchg
	dc.w	plchg28-playchg,plchg29-playchg,plchg30-playchg,sschg31-playchg
	dc.w	plchg32-playchg,plchg33-playchg

*RUN PATTERN		UDLR 0ﾟ		06 07 08 09 10 11	０
plchg00:	;nomal	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	15,16,17,18,19,20,13,14,-1
*FAST RUN PATTERN	UDLR 0ﾟ		30 31 32 33		１
plchg01:	;fast	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	45,46,47,48,-1,-1,-1,-1,-1
*ROLL PATTERN		LR		46 47 48 49 50		２
plchg02:	;ball nomal
	dc.b	-2	;timer
	dc.b	61,65,62,65,63,65,64,65,-1
*FAST ROLL PATTERN	LR		46 47 50 48 49 50	３
plchg03:	;ball fast
	dc.b	-2	;timer
	dc.b	61,65,62,65,63,65,64,65,-1

*PUSH WALK PATTERN	LR		69 70 71 72		４
plchg04:	;push walk
	dc.b	-3	;timer
	dc.b	72,73,74,75,-1,-1,-1,-1,-1

*STAND PATTERN		LR		01 02 03 04		５
plchg05:	;stop
	dc.b	06-1	;timer
	dc.b	01,01,01,01,01,01,01,01,01,01
	dc.b	01,01,01,01,01,01,01,01,01,01
	dc.b	01,01,01,01,01,01,01,01,01,01
	dc.b	02,03,03,03,03,03
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	06,06,06,06,06,06,06,06,06,06
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	06,06,06,06,06,06,06,06,06,06
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	06,06,06,06,06,06,06,06,06,06
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	04,04,04,05,05,05
	dc.b	06,06,06,06,06,06,06,06,06,06
;160+30
	dc.b	07,08,08,08,09,09,09,-2,06

*BARANS PATTERN		LR		58 59			６
plchg06:	;barans
	dc.b	10-1	;timer
	dc.b	204,205,206,205,-1
*LOOK UP PATTERN	LR		05			７
plchg07:	;look up
	dc.b	06-1	;timer
	dc.b	11,12,-2,01
*SIT DOWN PATTERN	LR		57			８
plchg08:	;sit down
	dc.b	06-1	;timer
	dc.b	76,77,-2,01

*SPIN PATTERN
plchg09:	;spin
	dc.b	01-1	;timer
	dc.b	66,67,66,68,66,69,66,70,66,71,-1
*STAND 1 PATTERN
plchg10:	;stand 1 pattern
	dc.b	02-1	;timer
	dc.b	02,-3,00
*STAND 2 PATTERN
plchg11:	;stand 2 pattern
	dc.b	04-1	;timer
	dc.b	10,-3,00
*BARANS PATTERN		LR		58 59			６
plchg12:	;barans
	dc.b	04-1	;timer
	dc.b	200,201,202,203,-1
*STOP PATTERN		LR		55 56			１３
plchg13:	;move stop
	dc.b	06-1	;timer
	dc.b	210,211,212,213,-3,00

*FLY FALL PATTERN	LR		60 63			１４
plchg14:	;fly fall
	dc.b	08-1	;timer
	dc.b	84,89,-1
*FLY FALL PATTERN	LR		60 61 83 62 84		１５
plchg15:	;fly fall
	dc.b	08-1	;timer
	dc.b	84,85,86,87,88,-1
*SPRING JUMP PATTERN	LR		64			１６
plchg16:	;spring jump
	dc.b	48-1	;timer
	dc.b	91,-3,00

*TUKAMARU PATTERN	LR		65 66			１７
plchg17:	;tukamu
	dc.b	02-1	;timer
	dc.b	80,81,-1
*ITEM GET PATTERN	LR		67 67+A 67+B		１８
plchg18:	;item get
	dc.b	16-1	;timer
	dc.b	67,67,67,-2,01
*ZONE CLEAR PATTERN	LR		67 68			１９
plchg19:	;zone clear
	dc.b	16-1	;timer
	dc.b	67,68,-2,01
*HANG PATTERN		LR		73			２０
plchg20:	;hang
	dc.b	20-1	;timer
	dc.b	107,108,-1
*IKI WO SUU PATTERN	LR		74			２１
plchg21:	;iki wo suu
	dc.b	12-1	;timer
	dc.b	90,90,17,18,-3,00
*FIRE DAMAGE PATTERN	LR		75 78 79 80 81 82	２２
plchg22:	;fire damage
	dc.b	32	;timer
	dc.b	94,-1
*WATER DAMAGE PATTERN	LR		76 78 79 80 81 82	２３
plchg23:	;water damage
	dc.b	32	;timer
	dc.b	93,-1
*USUALLY DAMAGE PATTERN	LR		77 78 79 80 81 82	２４
plchg24:	;nomal damage
	dc.b	32	;timer
	dc.b	92,-1
*DIE PATTERN		LR			78 79 80 81 82		２５
plchg25:	;damage
*	dc.b	03	;timer
*	dc.b	78,79,80,81,82,00,-2,01
*DAMAGE PATTERN		LR		85			２６
plchg26:	;damage
	dc.b	64	;timer
	dc.b	78,-1
*SLIDE PATTERN		LR			85 87			２７
plchg27:	;suberu
	dc.b	10-1	;timer
	dc.b	78,79,-1
*KIERU PATTERN
plchg28:	;kieru
	dc.b	120-1	;timer
	dc.b	00,-3,00
*BARANS PATTERN		LR		58 59			６
plchg29:	;barans
	dc.b	20-1	;timer
	dc.b	208,209,-1
*BARANS PATTERN		LR		58 59			６
plchg30:	;barans
	dc.b	04-1	;timer
	dc.b	207,200,201,202,203,-2,04
plchg32:	;sleep for continue
	dc.b	10-1	;timer
	dc.b	08,09,-1
plchg33:	;continue
	dc.b	04-1	;timer
	dc.b	07,-3,00

*	dc.b	16	;timer
*	dc.b	01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20
*	dc.b	21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40
*	dc.b	41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60
*	dc.b	61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80
*	dc.b	81,82,-1
;;;	even

sschg:
	dc.w	sschg00-sschg,sschg01-sschg,plchg02-sschg,plchg03-sschg
	dc.w	sschg04-sschg,sschg05-sschg,sschg06-sschg,plchg07-sschg
	dc.w	sschg08-sschg,plchg09-sschg,plchg10-sschg,plchg11-sschg
	dc.w	plchg12-sschg,plchg13-sschg,plchg14-sschg,plchg15-sschg
	dc.w	plchg16-sschg,plchg17-sschg,plchg18-sschg,plchg19-sschg
	dc.w	plchg20-sschg,plchg21-sschg,plchg22-sschg,plchg23-sschg
	dc.w	plchg24-sschg,plchg25-sschg,plchg26-sschg,plchg27-sschg
	dc.w	plchg28-sschg,plchg29-sschg,plchg30-sschg,sschg31-sschg

*RUN PATTERN		UDLR 0ﾟ		06 07 08 09 10 11	０
sschg00:	;nomal	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	119,120,121,122,123,124,117,118,-1
*FAST RUN PATTERN	UDLR 0ﾟ		30 31 32 33		１
sschg01:	;fast	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	181,185,-1,-1,-1,-1,-1,-1,-1
*PUSH WALK PATTERN	LR		69 70 71 72		４
sschg04:	;push walk
	dc.b	-3	;timer
	dc.b	189,190,191,192,-1,-1,-1,-1,-1

*STAND PATTERN		LR		01 02 03 04		５
sschg05:	;stop
	dc.b	08-1	;timer
	dc.b	114,115,116,115,-1

*BARANS PATTERN		LR		58 59			６
sschg06:	;barans
	dc.b	10-1	;timer
	dc.b	194,195,196,195,197,198,199,198,-1

*SIT DOWN PATTERN	LR		57			８
sschg08:	;sit down
	dc.b	06-1	;timer
	dc.b	193,-1
*HENSHIN PATTERN
sschg31:	;henshin pattern
	dc.b	03-1	;timer
	dc.b	109,109,110,110,111,112,113,112,113,112,113,112,113,-3,00

;;;	even
;------------------------------------------------------------------------------
playwrt:
	moveq	#0,d0
	move.b	patno(a0),d0
playwrtsub:
	cmp.b	playpatno,d0
	beq.b	?end
	move.b	d0,playpatno
*	cmpi.b	#108,d0
*	beq.b	?jump
	lea	playwrtpat,a2
	add.w	d0,d0
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d5		;read counter
	subq.w	#1,d5
	bmi.b	?end
	move.w	#$780*$20,d4
?loop:
	moveq	#0,d1
	move.w	(a2)+,d1
	move.w	d1,d3
	lsr.w	#8,d3
	andi.w	#$00f0,d3
	addi.w	#$0010,d3
	andi.w	#$0fff,d1
	lsl.l	#5,d1
	addi.l	#playcg,d1
	move.w	d4,d2
	add.w	d3,d4
	add.w	d3,d4
	jsr	dmactrset
	dbra	d5,?loop
?end:
	rts
*?jump:
*wrttest:
*	move.l	#$27ff0,d1
*	move.w	#$780*$20,d2
*	move.w	#$10,d3
*	jsr	dmactrset
*	rts

	ifnz	0
playwrtchk:
	moveq	#0,d0
	move.w	#213,d6
?loop2:
	moveq	#0,d4
	lea	playwrtpat,a2
	move.w	d6,d1
	add.w	d1,d1
	adda.w	(a2,d1.w),a2
	move.w	(a2)+,d5		;read counter
	subq.w	#1,d5
	bmi.b	?end
?loop:
	moveq	#0,d1
	move.w	(a2)+,d1
	move.w	d1,d3
	lsr.w	#8,d3
	lsr.w	#4,d3
	andi.w	#$000f,d3
	addi.w	#$0001,d3
	add.w	d3,d4
	dbra	d5,?loop
?end:
	cmp.w	d4,d0
	bcc.b	?jump
	move.w	d4,d0
	move.b	d6,patno(a0)
	move.l	d6,d7
?jump:
	dbra	d6,?loop2
	nop
	nop
playbreak:
	nop
	nop
	rts
	endif

playdieset_:			;@@@
	jmp	playdieset	;@@@

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
