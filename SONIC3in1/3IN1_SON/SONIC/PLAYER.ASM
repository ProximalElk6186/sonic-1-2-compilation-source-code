	list off
	include	equ.lib
	include macro.lib
	list on

*	.public	play00,playwrt,patchgmain,jumpcolchk,jumpcolsub
	.extern	actionsub,frameout,speedset,speedset2,fcol,pcol,plairset
	.extern	soundset,scroll,sinset,playpat,atan,playcg,sqr,bgmset
	.extern	playwrtpat,playdieset,emycol_d,actwkchk,divdevset
	.extern	dircol2,dircolm,dircol_u,dircol_d,dircol_l,dircol_r
	.extern	dircol_u2,dircol_d2,dircol_l2,dircol_r2,edit
	globals	on

plmaxspd	equ	$600		*$c00		;$800
pladdspd	equ	$00c		*$018		;$00c
*pladdspd2	equ	$00c*2		*$018*2		;$00c*2
plretspd	equ	$080	*$040		*$080		;$040
plstaspd	equ	$080
pljump		equ	$680		*$700
pljump_w	equ	$380		*$700

nocolitimer	equ	$30
mutekitimer	equ	$32
speeduptimer	equ	$34

footdir		equ	$36		;2: foot direction
fcolflag	equ	$38		;1: foot colition flag
*yposi_m	equ	$38		;2: yposi master
dietimer	equ	$3a		;2: die timer
jumpflag	equ	$3c		;1: jumpflag
rideactwkno	equ	$3d		;1: ride action work no
falltimer	equ	$3e		;2: fall timer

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
*------------------------------------------------------------------------------
play00init:
	addq.b	#word,r_no0(a0)
*	move.w	#$0080,xposi(a0)
*	move.w	#$00a8,yposi(a0)	*#$00c0,yposi(a0)
*	move.b	#00,sprvo(a0)
*	move.b	#00,sprho(a0)
	move.b	#19,sprvs(a0)
	move.b	#09,sprhs(a0)		;09
	move.l	#playpat,patbase(a0)
	move.w	#$0780,sproffset(a0)
	move.b	#2,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#af_scra,actflg(a0)

	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
*------------------------------------------------------------------------------
play00move:
*	andi.w	#$07ff,yposi(a0)
*	andi.w	#$07ff,scra_v_posit

	tst.w	debugflag
	beq.b	?jump
	btst.b	#4,swdata1+1
	beq.b	?jump
	move.w	#1,editmode
	clr.b	plautoflag
	rts
?jump:
	tst.b	plautoflag
	bne.b	?jump0
	move.w	swdata1,swdata
?jump0:
	btst.b	#0,playerflag
	bne.b	?jump1
	moveq	#0,d0
	move.b	cddat(a0),d0
	andi.w	#2+4,d0
	move.w	play00move_tbl(pc,d0.w),d1
	jsr	play00move_tbl(pc,d1.w)
?jump1:
	bsr.b	playpowercnt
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
	tst.b	playerflag
	bmi.b	?jump3
	jsr	pcol
?jump3:
	bsr.w	loopchk
	bsr.w	playwrt
	rts
*	bra.w	dirsprset

play00move_tbl:
	dc.w	play00walk-play00move_tbl	*walk
	dc.w	play00jump-play00move_tbl	*jump
	dc.w	ball00walk-play00move_tbl	*ball walk
	dc.w	ball00jump-play00move_tbl	*ball jump
*	dc.w	jumpcolchk-play00move_tbl	* jump colition check
soundtbl:
	dc.b	$81,$82,$83,$84,$85,$86
playpowercnt:
*plpower_b	equ	ramfe+$2c	;1: player power baria
*plpower_m	equ	ramfe+$2d	;1: player power muteki
*plpower_s	equ	ramfe+$2e	;1: player power speedup
*plpower_a	equ	ramfe+$2f	;1: player power akuarangu
	move.w	nocolitimer(a0),d0
	beq.b	?jump
	subq.w	#1,nocolitimer(a0)
	lsr.w	#3,d0
	bcc.b	?end
?jump:
	jsr	actionsub
?end:
plcnt_muteki:
	tst.b	plpower_m		*player power muteki
	beq.b	?end
	tst.w	mutekitimer(a0)
	beq.b	?end
*	bra.b	?end
	subq.w	#1,mutekitimer(a0)
	bne.b	?end
	tst.b	bossstart
	bne.b	?jump
	cmpi.w	#10+2,pl_air
	bcs.b	?jump
	moveq	#0,d0
	move.b	stageno,d0
	cmpi.w	#$103,stageno
	bne.b	?jump0
	moveq	#5,d0
?jump0:
	lea	soundtbl,a1
	move.b	(a1,d0.w),d0
	jsr	bgmset
?jump:
	move.b	#0,plpower_m
?end:
plcnt_speedup:
	tst.b	plpower_s		*player power speedup
	beq.b	?end
	tst.w	speeduptimer(a0)
	beq.b	?end
	subq.w	#1,speeduptimer(a0)
	bne.b	?end
	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
	move.b	#0,plpower_s
	move.w	#$e3,d0			*sound speed down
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
	rts
*------------------------------------------------------------------------------
plwaterchk:
	cmpi.b	#2-1,stageno
	beq.b	?jump
?end:
	rts
?jump:
	move.w	waterposi,d0
	cmp.w	yposi(a0),d0
	bge.b	?jump2
	bset.b	#cd_water,cddat(a0)
	bne.b	?end
	bsr.w	plairset
	move.b	#plawa_act,actwk0d
	move.b	#$81,actwk0d+userflag
	move.w	#plmaxspd/2,plmaxspdwk
	move.w	#pladdspd/2,pladdspdwk
	move.w	#plretspd/2,plretspdwk
	asr.w	xspeed(a0)
	asr.w	yspeed(a0)
	asr.w	yspeed(a0)
	beq.b	?end
	move.b	#mizuhane_act,actwk0c
	move.w	#$aa,d0			*water se
	jmp	soundset
?jump2:
	bclr.b	#cd_water,cddat(a0)
	beq.b	?end
	bsr.w	plairset
	move.w	#plmaxspd,plmaxspdwk
	move.w	#pladdspd,pladdspdwk
	move.w	#plretspd,plretspdwk
	asl.w	yspeed(a0)
	beq.w	?end
	move.b	#mizuhane_act,actwk0c
	cmpi.w	#-$1000,yspeed(a0)
	bgt.b	?jump4
	move.w	#-$1000,yspeed(a0)
?jump4:
	move.w	#$aa,d0			*water se
	jmp	soundset
*------------------------------------------------------------------------------
*プレイヤーの歩き
play00walk:
	bsr.w	jumpchk			* jump check
	bsr.w	keispd			* keisya speed set
	bsr.w	levermove
	bsr.w	ballchk			* ball check
	bsr.w	limitchk
*	bsr.w	hedcolchk
	jsr	speedset2
	bsr.w	fcol
	bsr.w	fallchk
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
	bsr.w	jumpchk			* jump check
	bsr.w	keispd2			* keisya speed set
	bsr.w	balllmove
	bsr.w	limitchk
	jsr	speedset2
	bsr.w	fcol
	bsr.w	fallchk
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
	tst.b	mizuflag
	bne.w	?jump7
	tst.w	falltimer(a0)
*	bne.w	?jump2
	bne.w	?jump4
	btst.b	#2,swdata		; left lever
	beq.b	?jump
	bsr.w	plwalk_l
?jump:
	btst.b	#3,swdata		; right lever
	beq.b	?jump0
	bsr.w	plwalk_r
?jump0:
*	move.w	#$60,scra_vline
	move.b	direc(a0),d0
	addi.b	#$20,d0
	andi.b	#$c0,d0
	bne.w	?jump4
	tst.w	mspeed(a0)
	bne.w	?jump4
	bclr.b	#cd_push,cddat(a0)
	move.b	#05,mstno(a0)
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump00
?rideon:
	moveq	#0,d0
	move.b	rideactwkno(a0),d0
	lsl.w	#6,d0
	lea	actwk,a1
	lea	(a1,d0.w),a1
	tst.b	cddat(a1)
	bmi.b	?jump2
	moveq	#0,d1
	move.b	sprhsize(a1),d1			*ride on length
	move.w	d1,d2
	add.w	d2,d2
	subq.w	#4,d2
	add.w	xposi(a0),d1
	sub.w	xposi(a1),d1
	cmpi.w	#4,d1
	blt.b	?rideonleft
	cmp.w	d2,d1
	bge.b	?rideonright
	bra.b	?jump2
?jump00:
	jsr	emycol_d
	cmpi.w	#12,d1
	blt.b	?jump2
	cmpi.b	#3,footdir(a0)
	bne.b	?jump11
?rideonright:
	bclr.b	#cd_right,cddat(a0)
	bra.b	?jump1
?jump11:
	cmpi.b	#3,footdir+1(a0)
	bne.b	?jump2
?rideonleft:
	bset.b	#cd_left,cddat(a0)
?jump1:
	move.b	#06,mstno(a0)
	bra.b	?jump4
?jump2:
	btst.b	#0,swdata		; up lever
	beq.b	?jump3
	move.b	#07,mstno(a0)
	cmpi.w	#$c8,scra_vline
	beq.b	?jump6
	addq.w	#2,scra_vline
	bra.b	?jump6
?jump3:
	btst.b	#1,swdata		; down lever
	beq.b	?jump4
	move.b	#08,mstno(a0)
	cmpi.w	#$08,scra_vline
	beq.b	?jump6
	subq.w	#2,scra_vline
	bra.b	?jump6
?jump4:
	cmpi.w	#$60,scra_vline
	beq.b	?jump6
	bcc.b	?jump5
	addq.w	#4,scra_vline
?jump5:
	subq.w	#2,scra_vline
?jump6:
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
	add.w	d1,xspeed(a0)
	bset.b	#cd_push,cddat(a0)
	move.w	#0,mspeed(a0)
	rts
?up:
	sub.w	d1,yspeed(a0)
	rts
?left:
	sub.w	d1,xspeed(a0)
	bset.b	#cd_push,cddat(a0)
	move.w	#0,mspeed(a0)
	rts
?down:
	add.w	d1,yspeed(a0)
lmovecole:
	rts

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
?end:
	rts

*------------------------------------------------------------------------------
*ボールが歩き状態のレバーのチェック
balllmove:
	move.w	plmaxspdwk,d6
	asl.w	#1,d6
	move.w	pladdspdwk,d5
	asr.w	#1,d5
	move.w	plretspdwk,d4
	asr.w	#2,d4
	;
	tst.b	mizuflag
	bne.w	?jump7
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
	bclr.b	#cd_ball,cddat(a0)
	move.b	#19,sprvs(a0)
	move.b	#09,sprhs(a0)
	move.b	#05,mstno(a0)
	subq.w	#19-14,yposi(a0)
?jump7:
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
*プレイヤーの頭がつっかえるかどうかのチェック
hedcolchk:
	move.b	direc(a0),d0
	addi.b	#$20,d0
	andi.b	#$c0,d0
	bne.b	?end
	bsr.w	dircol_u
	tst.w	d1
	bpl.b	?end
	move.w	#0,mspeed(a0)
	move.w	#0,xspeed(a0)
	move.w	#0,yspeed(a0)
	move.b	#11,mstno(a0)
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
	cmpi.w	#$501,stageno
	bne.w	playdieset
	cmpi.w	#$2000,playerwk+xposi
	bcs.w	playdieset
	clr.b	plflag
	move.w	#1,gameflag
	move.w	#$103,stageno
	rts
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
	tst.b	mizuflag
	bne.b	?end
*	btst.b	#cd_ballj,cddat(a0)
*	bne.b	?end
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
	comment				@
	moveq	#0,d0
	move.b	direc(a0),d0
	addi.b	#$80,d0
	bsr.w	dircol2
	cmpi.w	#6,d1
	blt.b	?end
	bclr.b	#cd_ball,cddat(a0)
	move.b	#19,sprvs(a0)
	move.b	#09,sprhs(a0)		;05
	move.b	#0,mstno(a0)
	subq.w	#19-14,yposi(a0)
	rts
				x	@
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

*	move.b	swdata+1,d0
*	andi.b	#$10,d0			; b button check
*	beq.w	?jump2
*	bset.b	#cd_jump,cddat(a0)
*?jump2:
	move.b	swdata+1,d0
	andi.b	#$70,d0			; a or b or c button check
*	andi.b	#$60,d0			; a or c button check
	beq.w	?end
	moveq	#0,d0
	move.b	direc(a0),d0
	addi.b	#$80,d0
	bsr.w	dircol2
	cmpi.w	#6,d1
	blt.w	?end

	move.w	#pljump,d2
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

*	btst.b	#cd_ball,cddat(a0)
*	beq.b	?jump
*	bclr.b	#cd_ball,cddat(a0)
*	bset.b	#cd_ballj,cddat(a0)
*	move.b	#19,sprvs(a0)
*	move.b	#09,sprhs(a0)
*	subq.w	#19-14,yposi(a0)
*	move.b	#0,mstno(a0)
*	rts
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
	rts
?jump:
	cmpi.w	#-$0fc0,yspeed(a0)
	bge.b	?end2
	move.w	#-$0fc0,yspeed(a0)
?end2:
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
*	lea	actwk0a+actwide*$04,a1
*	bsr.w	sprnumset
	rts
?jump3:
	add.w	d0,mspeed(a0)
*	bcc.b	?jump4
*	bset.b	#cd_jump,cddat(a0)
?jump4:
*	lea	actwk0a+actwide*$04,a1
*	bsr.w	sprnumset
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
*ジャンプ中にディレクションを０に戻す
direcchg:
	move.b	direc(a0),d0
	beq.b	?end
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
?end:
	rts

*------------------------------------------------------------------------------
*ジャンプ時の回転アタックチェック
	comment				@
rollatackchk:
	cmpi.w	#$fc00,yspeed(a0)
	bcs.b	?end
*	btst.b	#cd_ballj,cddat(a0)
*	bne.b	?end
	btst.b	#cd_ball,cddat(a0)
	bne.b	?end
	bset.b	#cd_ball,cddat(a0)
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.b	#2,mstno(a0)
	addq.w	#19-14,yposi(a0)
*	move.w	#$a1,d0
*	jsr	soundset
?end:
	rts
					@
*------------------------------------------------------------------------------
*ジャンプ時のコリジョンチェック
jumpdotmax	equ	-8
jumpcolchk:
	move.w	xspeed(a0),d1
	move.w	yspeed(a0),d2
	jsr	atan
	move.b	d0,debugwork
	subi.b	#$40-$20,d0
	move.b	d0,debugwork+1
	andi.b	#$c0,d0
	move.b	d0,debugwork+2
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
	move.b	d1,debugwork+3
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
	bsr.w	jumpcolsub
	move.b	#0,mstno(a0)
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
	bsr.w	jumpcolsub
	move.b	#0,mstno(a0)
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
	bsr.w	jumpcolsub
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
	bsr.w	jumpcolsub
	move.b	#0,mstno(a0)
	move.w	#0,yspeed(a0)
	move.w	xspeed(a0),mspeed(a0)
?jump4:
	rts
jumpcolsub:
	btst.b	#cd_ballj,cddat(a0)
	beq.b	?jump0
	nop
	nop
	nop
*	move.w	#0,xspeed(a0)
*	asr.w	xspeed(a0)
?jump0:
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_walk,cddat(a0)
	bclr.b	#cd_ballj,cddat(a0)
	btst.b	#cd_ball,cddat(a0)
	beq.b	?jump
	bclr.b	#cd_ball,cddat(a0)
	move.b	#19,sprvs(a0)
	move.b	#09,sprhs(a0)
	move.b	#0,mstno(a0)
	subq.w	#19-14,yposi(a0)
?jump:
*	move.w	#0,falltimer(a0)	*3/12 naka
	move.b	#0,jumpflag(a0)
	move.w	#0,emyscorecnt
	rts


	comment				\
	bsr.w	dircol
	tst.w	d1
	bmi.b	?jump
	rts
?jump:
*	btst.b	#cd_ball,cddat(a0)
*	bne.w	jumpcolchk2

	move.w	d3,-(sp)
	bsr.w	nomove
	move.w	(sp)+,d3

	move.w	xspeed(a0),d1
	move.w	yspeed(a0),d2
	jsr	atan
	subi.b	#$40,d0
	move.b	d0,d4
	muls	d1,d1
	muls	d2,d2
	move.l	d1,d0
	add.l	d2,d0
	asr.l	#8,d0
	bsr.w	sqr
	asl.l	#4,d0
*	move.w	d0,mspeed(a0)
	exg	d0,d4

					@
	comment				@
	btst.b	#cd_ball,cddat(a0)
	bne.b	?jump2
	move.b	d3,d1
	addi.b	#$20,d1
	andi.b	#$40,d1
	beq.b	?jump2
	bclr.b	#cd_walk,cddat(a0)
	move.b	#0,direc(a0)
	move.w	#0,xspeed(a0)
	move.w	#0,yspeed(a0)
	move.w	#0,mspeed(a0)
	rts
?jump2:
					@
	bclr.b	#cd_walk,cddat(a0)
	move.b	d3,direc(a0)
	sub.b	d3,d0
	bpl.b	?jump3
	neg.b	d0
	subi.b	#$40,d3
	cmpi.b	#$08,d0
	bcc.b	?jump4
*	subi.b	#$80-$40,d3
*	bset.b	#cd_walk,cddat(a0)
	move.w	#0,xspeed(a0)
	move.w	#0,yspeed(a0)
	move.w	#0,mspeed(a0)
	rts
?jump3:
	neg.w	d4
	addi.b	#$40,d3
	cmpi.b	#$08,d0
	bcc.b	?jump4
*	addi.b	#$80-$40,d3
*	bset.b	#cd_walk,cddat(a0)
	move.w	#0,xspeed(a0)
	xmove.w	#0,yspeed(a0)
	move.w	#0,mspeed(a0)
	rts
?jump4:
	move.w	d4,mspeed(a0)
	move.b	d3,d0
	subi.b	#$40,d0
	jsr	sinset
	muls	d4,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	d4,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	rts

	comment				@
	move.b	d3,d0
	addi.b	#$20,d0
	andi.b	#$c0,d0
	move.b	d0,direc(a0)
	btst.l	#6,d0
	beq.b	?jump2
	move.l	xposi(a0),d2
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,d2
	move.l	d2,xposi(a0)
	move.w	#0,xspeed(a0)
	move.w	#0,mspeed(a0)
	rts
*?jump2:
	bsr.w	nomove
	move.w	#0,mspeed(a0)
	bclr.b	#cd_walk,cddat(a0)
	rts
?jump2:


					@
jumpcolchk2:	*ball
	move.w	d3,-(sp)
	bsr.w	nomove
	move.w	(sp)+,d3

	move.w	xspeed(a0),d1
	move.w	yspeed(a0),d2
	jsr	atan
	subi.b	#$40,d0
	move.b	d0,d4
	muls	d1,d1
	muls	d2,d2
	move.l	d1,d0
	add.l	d2,d0
	asr.l	#8,d0
	bsr.w	sqr
	asl.l	#4,d0
	exg	d0,d4

	moveq	#$0,d5
	sub.b	d3,d0
	bcs.b	?jump0
	move.b	#$80,d5
	neg.b	d0
?jump0:
	addi.b	#$40,d0
	jsr	sinset
	muls	d4,d1
	asr.l	#8,d1
	muls	d4,d0
	asr.l	#8,d0
	asr.l	#1,d0

	move.l	d0,d2
	move.l	d1,d4
	move.b	d3,d0
	subi.b	#$40,d0
	jsr	sinset
	muls	d2,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	d2,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)

	move.b	d3,d0
	add.b	d5,d0
	jsr	sinset
	muls	d4,d1
	asr.l	#8,d1
	add.w	d1,xspeed(a0)
	muls	d4,d0
	asr.l	#8,d0
	add.w	d0,yspeed(a0)

*	move.w	xspeed(a0),d1
*	move.w	yspeed(a0),d2
*	jsr	atan
*	addi.b	#$40,d0
	move.b	d3,d0
	move.b	d0,direc(a0)

*	muls	d1,d1
*	muls	d2,d2
*	move.l	d1,d0
*	add.l	d2,d0
*	asr.l	#8,d0
*	bsr.w	sqr
*	asl.l	#4,d0
*	move.w	d0,mspeed(a0)

	addi.b	#$20,d0
	move.b	d0,d1
	andi.b	#$40,d0
	bne.b	?jumpc

	move.w	xspeed(a0),d0
	tst.b	d1
	bpl.b	?jumpc0
	neg.w	d0
*?jumpc0:
	move.w	d0,mspeed(a0)
	bra.b	?jumpc2
?jumpc0:
	move.w	d0,mspeed(a0)
	bclr.b	#cd_walk,cddat(a0)
	bra.b	?jumpc2
?jumpc:
	move.w	yspeed(a0),d0
	tst.b	d1
	bpl.b	?jumpc1
	neg.w	d0
?jumpc1:
	move.w	d0,mspeed(a0)
	bclr.b	#cd_walk,cddat(a0)
?jumpc2:
	bra.b	?jump2
?jump:
	nop
	nop
	nop
*	bsr.w	fcolj
?jump2:
	rts
					\
	comment				@
*------------------------------------------------------------------------------
*プレイヤー方向スプライトのデータセット
dirsprset:
	lea	actwk10+actwide*$00,a1
	move.w	xposi(a0),d0
	bsr.w	sprnumset

	lea	actwk10+actwide*$04,a1
	move.w	yposi(a0),d0
	bsr.w	sprnumset

	lea	actwk10+actwide*$08,a1
	move.w	mspeed(a0),d0
	bsr.w	sprnumset

	rts
sprnumset:
	swap	d0
	rol.l	#4,d0
	andi.b	#$0f,d0
	move.b	d0,patno(a1)
	rol.l	#4,d0
	andi.b	#$0f,d0
	move.b	d0,patno+actwide(a1)
	rol.l	#4,d0
	andi.b	#$0f,d0
	move.b	d0,patno+actwide*2(a1)
	rol.l	#4,d0
	andi.b	#$0f,d0
	move.b	d0,patno+actwide*3(a1)
	rts
					@
	comment				@
	lea	actwk0a+actwide*$00,a1
	move.w	mspeed(a0),d0
	bsr.w	sprnumset

	bsr.w	numshift

	lea	actwk0a+actwide*$08,a1
	move.w	xspeed(a0),d0
	bsr.w	sprnumset

	lea	actwk0a+actwide*$0c,a1
	move.w	yspeed(a0),d0
	bsr.w	sprnumset

	lea	actwk0a+actwide*$28,a1
	move.w	xposi(a0),d0
	bsr.w	sprnumset

	lea	actwk0a+actwide*$2c,a1
	move.w	yposi(a0),d0
	bsr.w	sprnumset

	lea	actwk0a+actwide*$30,a1
	move.w	cddat(a0),d0
	bsr.w	sprnumset

	move.b	direc(a0),d0
	lsr.b	#3,d0
	move.b	d0,actwk08+patno

	move.w	xspeed(a0),d1
	move.w	yspeed(a0),d2
	jsr	atan
	tst.w	d0
	bmi.b	?end
	subi.b	#$40,d0
	lsr.b	#3,d0
	move.b	d0,actwk09+patno
?end:
	rts
numshift:
	lea	actwk0a+actwide*$1f,a1
	move.w	#8*3-1,d0
?loop:
	move.b	patno(a1),patno+actwide*$08(a1)
	lea	-actwide(a1),a1
	dbra	d0,?loop
	rts
					@
*------------------------------------------------------------------------------
*
;------------------------------------------------------------------------------
play00damage:
	jsr	speedset2
	addi.w	#$0030,yspeed(a0)
	btst.b	#cd_water,cddat(a0)
	beq.b	?jump
	subi.w	#$0020,yspeed(a0)
?jump:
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
	bcs.w	playdieset
	bsr.w	jumpcolchk		* jump colition check
*	bsr.w	jumpcol_d
	btst.b	#cd_jump,cddat(a0)
	bne.b	?end
	moveq	#0,d0
	move.w	d0,yspeed(a0)
	move.w	d0,xspeed(a0)
	move.w	d0,mspeed(a0)
	move.b	#0,mstno(a0)
	subq.b	#word,r_no0(a0)
	move.w	#2*60,nocolitimer(a0)
?end:
	rts
*------------------------------------------------------------------------------
play00die:
*	tst.w	dietimer(a0)
*	beq.b	?jump2
*	subq.w	#1,dietimer(a0)
*	bne.b	?jump3
*?jump2:
	bsr.w	?sub
	jsr	speedset
	bsr.w	playposiwkset
?jump3:
	bsr.w	patchgmain
	bsr.w	playwrt
	jmp	actionsub
?sub:
	move.w	scralim_down,d0
	addi.w	#$00e0+$20,d0
	cmp.w	yposi(a0),d0
	bcc.w	?end
	move.w	#-$38,yspeed(a0)
	addq.b	#word,r_no0(a0)
	clr.b	pltime_f
	addq.b	#1,pl_suu_f
	subq.b	#1,pl_suu
	bne.b	?jump
	move.w	#0,dietimer(a0)
	move.b	#gameover_act,actwk02
	move.b	#gameover_act,actwk03
	move.b	#1,actwk03+patno
	clr.b	pltimeover_f
?jump0:
	move.w	#$8f,d0
	jsr	bgmset
	moveq	#3,d0			; gameover set
	jmp	divdevset
?jump:
	move.w	#1*60,dietimer(a0)
	tst.b	pltimeover_f
	beq.b	?end
	move.w	#0,dietimer(a0)
	move.b	#gameover_act,actwk02
	move.b	#gameover_act,actwk03
	move.b	#2,actwk02+patno
	move.b	#3,actwk03+patno
	bra.b	?jump0
?end:
	rts

*	move.b	swdata+1,d0
*	andi.b	#$70,d0			; abc button check
*	beq.b	?end
*	andi.b	#$40,d0			; a button check
*	bne.b	?jump2
*	move.b	#00,mstno(a0)
*	subq.b	#word*2,r_no0(a0)
*	move.w	yposi_m(a0),yposi(a0)
*	move.w	#2*60,nocolitimer(a0)
*?end:
*	rts
*?jump2:
*	move.w	#1,gameflag
*	move.b	#advamd,gmmode
*	rts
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
*コリジョンチェンジ
;------------------------------------------------------------------------------
*コリジョンテーブル
*		vs hs hs2
*	dc.b	18,09,10		*00 nomal
*	dc.b	18,09,10		*01
*	dc.b	18,09,10		*02
*	dc.b	18,09,10		*03
*	dc.b	18,09,10		*04
*	dc.b	18,09,18		*05 walk

*	dc.b	14,07,10		*ball
*	dc.b	14,07,10		*ball

*------------------------------------------------------------------------------
*プレイヤーがループを通過出来るようにコリジョンをチェンジする
loopchk:
	cmpi.b	#4-1,stageno
	beq.b	?jump0
	tst.b	stageno
	bne.w	?end
?jump0:
	move.w	yposi(a0),d0
	lsr.w	#1,d0
	andi.w	#$0380,d0
	move.b	xposi(a0),d1
	andi.w	#$007f,d1
	add.w	d1,d0
	lea	mapwka,a1
	move.b	(a1,d0.w),d1
	cmp.b	ballmapno,d1
	beq.w	ballset
	cmp.b	ballmapno2,d1
	beq.w	ballset
	cmp.b	loopmapno,d1
	beq.b	?loop
	cmp.b	loopmapno2,d1
	beq.b	?loop2
	bclr.b	#af_loop,actflg(a0)
	rts
?loop2:
	btst.b	#cd_jump,cddat(a0)
	beq.b	?loop
	bclr.b	#af_loop,actflg(a0)
	rts
?loop:
	move.w	xposi(a0),d2
	cmpi.b	#$2c,d2			*$10
	bcc.b	?jump
	bclr.b	#af_loop,actflg(a0)
	rts
?jump:
	cmpi.b	#$e0,d2			*$f0
	bcs.b	?jump2
	bset.b	#af_loop,actflg(a0)
	rts
?jump2:
	btst.b	#af_loop,actflg(a0)
	bne.b	?jump3
	move.b	direc(a0),d1
	beq.b	?end
	cmpi.b	#$80,d1
	bhi.b	?end
	bset.b	#af_loop,actflg(a0)
	rts
?jump3:
	move.b	direc(a0),d1
	cmpi.b	#$80,d1
	bls.b	?end
	bclr.b	#af_loop,actflg(a0)
?end:
	rts

	comment				@
loopchk:
	cmpi.b	#1,stageno
	beq.b	?jump00
	tst.b	stageno
	bne.b	?end
?jump00:
	move.w	yposi(a0),d0
	lsr.w	#1,d0
	andi.w	#$0380,d0
	move.w	xposi(a0),d1
	move.w	d1,d2
	lsr.w	#8,d1
	andi.w	#$007f,d1
	add.w	d1,d0
	lea	mapwka,a1
	move.b	(a1,d0.w),d1
	cmpi.b	#71,d1			*$29,d1
	beq.b	?jump0
	cmpi.b	#79,d1			*$51,d1
	bne.b	?end
?jump0:
	cmpi.b	#$10,d2
	bcc.b	?jump
*	tst.b	loopflag
*	beq.b	?jump
		cmpi.b	#71,d1		*$29,d1
		beq.b	?end
	bra.w	loopset
?jump:
	cmpi.b	#$f0,d2
	bcs.b	?jump2
*	tst.b	loopflag
*	bne.b	?jump2
		cmpi.b	#79,d1		*$51,d1
		beq.b	?end
	bra.w	loopsetr
?jump2:
*	tst.b	loopflag
*	bne.b	?jump3
		cmpi.b	#71,d1		*$29,d1
		bne.b	?jump3
	move.b	direc(a0),d1
	beq.b	?end
	cmpi.b	#$80,d1
	bcc.b	?end
	bra.w	loopsetr
?jump3:
	move.b	direc(a0),d1
	cmpi.b	#$80,d1
	bcs.b	?end
	bra.w	loopset
?end:
	rts
loopset:
*	move.b	#0,loopflag
	move.b	#71,(a1,d0.w)		*$29,(a1,d0.w)
	rts
loopsetr:
*	move.b	#1,loopflag
	move.b	#79,(a1,d0.w)		*$51,(a1,d0.w)
	rts
					@

;------------------------------------------------------------------------------
*プレイヤーパターンチェンジ
playpatchg:
patchgmain:
	lea	playchg,a1
	moveq	#0,d0
	move.b	mstno(a0),d0
	cmp.b	mstno+1(a0),d0
	beq.b	?jump
	move.b	d0,mstno+1(a0)
	move.b	#0,patcnt(a0)
	move.b	#0,pattim(a0)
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
	bmi.b	patchgsub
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
	subq.b	#1,pattim(a0)
	bpl.b	patchgend
	addq.b	#1,d0
	bne.w	playrunchg2
	moveq	#0,d1
	move.b	direc(a0),d0
	move.b	cddat(a0),d2		*現在のプレイヤーの方向は？
	andi.b	#1,d2			*　（右向きか左向きか）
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
	lea	plchg01,a1		*高速走りパターン
	cmpi.w	#$0600,d2
	bcc.b	?jump5
	lea	plchg00,a1		*走りパターン
	move.b	d0,d1
	lsr.b	#1,d1
	add.b	d1,d0
?jump5:
	add.b	d0,d0
	move.b	d0,d3
	*
	neg.w	d2
	addi.w	#$0800,d2
	bpl.b	?jump7
	moveq	#0,d2
?jump7:
	lsr.w	#8,d2
	move.b	d2,pattim(a0)
	bsr.w	patchgmain2
	add.b	d3,patno(a0)
?end:
	rts
playrunchg2:
	addq.b	#1,d0
	bne.b	playrunchg3
*回転パターン		LR		46 47 48 49 50		２
*			LR		46 47 50 48 49 50	３
	move.w	mspeed(a0),d2
	bpl.b	?jump
	neg.w	d2
?jump:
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
	dc.w	plchg28-playchg,plchg29-playchg,plchg30-playchg

*走りパターン		UDLR 0ﾟ		06 07 08 09 10 11	０
plchg00:	;nomal	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	08,09,10,11,06,07,-1
*高速走りパターン	UDLR 0ﾟ		30 31 32 33		１
plchg01:	;fast	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	30,31,32,33,-1,-1,-1
*回転パターン		LR		46 47 48 49 50		２
plchg02:	;ball nomal
	dc.b	-2	;timer
	dc.b	46,47,48,49,50,-1,-1
*高速回転パターン	LR		46 47 50 48 49 50	３
plchg03:	;ball fast
	dc.b	-2	;timer
	dc.b	46,47,50,48,49,50,-1

*押し歩きパターン	LR		69 70 71 72		４
plchg04:	;push walk
	dc.b	-3	;timer
	dc.b	69,70,71,72,-1,-1,-1

*立ちパターン		LR		01 02 03 04		５
plchg05:	;stop
	dc.b	24-1	;timer
	dc.b	01,01,01,01,01,01,01,01,01,01
	dc.b	01,01,03,02,02,02,03,04,-2,02
*バランスパターン	LR		58 59			６
plchg06:	;barans
	dc.b	32-1	;timer
	dc.b	58,59,-1
*上向きパターン		LR		05			７
plchg07:	;look up
	dc.b	64-1	;timer
	dc.b	05,-1
*しゃがみパターン	LR		57			８
plchg08:	;sit down
	dc.b	64-1	;timer
	dc.b	57,-1

*回転バウンドパターン	UDLR 0ﾟ		51			９
plchg09:	;ball baund
	dc.b	64-1	;timer
	dc.b	51,-1
*回転バウンドパターン	UDLR 45ﾟ	52			１０
plchg10:	;ball baund
	dc.b	64-1	;timer
	dc.b	52,-1
*回転バウンドパターン	UDLR 90ﾟ	53			１１
plchg11:	;ball baund
	dc.b	64-1	;timer
	dc.b	53,-1
*回転バウンドパターン	UDLR 135ﾟ	54			１２
plchg12:	;ball baund
	dc.b	64-1	;timer
	dc.b	54,-1
*ストップパターン	LR		55 56			１３
plchg13:	;move stop
	dc.b	08-1	;timer
	dc.b	55,56,-1

*空中落下パターン	LR		60 63			１４
plchg14:	;fly fall
	dc.b	08-1	;timer
	dc.b	60,63,-1
*空中落下パターン	LR		60 61 83 62 84		１５
plchg15:	;fly fall
	dc.b	08-1	;timer
	dc.b	60,61,83,62,84,-1
*バネジャンプパターン	LR		64			１６
plchg16:	;spring jump
	dc.b	48-1	;timer
	dc.b	64,-3,00

*つかみパターン		LR		65 66			１７
plchg17:	;tukamu
	dc.b	05-1	;timer
	dc.b	65,66,-1
*アイテム取りパターン	LR		67 67+A 67+B		１８
plchg18:	;item get
	dc.b	16-1	;timer
	dc.b	67,67,67,-2,01
*ゾーンクリアパターン	LR		67 68			１９
plchg19:	;zone clear
	dc.b	16-1	;timer
	dc.b	67,68,-2,01
*スケボーパターン	LR		73			２０
plchg20:	;sukebo
	dc.b	64-1	;timer
	dc.b	73,-1
*息を吸うパターン	LR		74			２１
plchg21:	;iki wo suu
	dc.b	12-1	;timer
	dc.b	86,86,10,11,-3,00
*	dc.b	64-1	;timer
*	dc.b	74,-1
*炎のダメージパターン	LR		75 78 79 80 81 82	２２
plchg22:	;fire damage
	dc.b	32	;timer
	dc.b	75,-1
*水中のダメージパターン	LR		76 78 79 80 81 82	２３
plchg23:	;water damage
	dc.b	48-1	;timer
	dc.b	76,-1
*通常のダメージパターン	LR		77 78 79 80 81 82	２４
plchg24:	;nomal damage
	dc.b	03	;timer
	dc.b	77,-1
*死にパターン	LR			78 79 80 81 82		２５
plchg25:	;damage
	dc.b	03	;timer
	dc.b	78,79,80,81,82,00,-2,01
*ダメージパターン	LR		85			２６
plchg26:	;damage
	dc.b	03	;timer
	dc.b	85,-1
*すべるパターン	LR			85 87			２７
plchg27:	;suberu
	dc.b	08-1	;timer
	dc.b	85,87,-1
plchg28:	;kieru
	dc.b	120-1	;timer
	dc.b	00,-3,00
*空中落下パターン	LR		60 61 83 62 84		１５
plchg29:	;fly fall
	dc.b	04-1	;timer
	dc.b	60,61,83,62,84,-1
plchg30:	;continue
	dc.b	04-1	;timer
	dc.b	60,-3,00

*	dc.b	16	;timer
*	dc.b	01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20
*	dc.b	21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40
*	dc.b	41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60
*	dc.b	61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80
*	dc.b	81,82,-1

;------------------------------------------------------------------------------
playwrt:
	moveq	#0,d0
	move.b	patno(a0),d0
	cmp.b	playpatno,d0
	beq.b	playwrtend
	move.b	d0,playpatno
	lea	playwrtpat,a2
	add.w	d0,d0
	adda.w	(a2,d0.w),a2
	moveq	#0,d1
	move.b	(a2)+,d1		;read counter
	subq.b	#1,d1
	bmi.b	playwrtend
	lea	playcgwk,a3
	move.b	#1,playwrtflag
?loop:
	moveq	#0,d2
	move.b	(a2)+,d2
	move.w	d2,d0
	lsr.b	#4,d0
	lsl.w	#8,d2
	move.b	(a2)+,d2
	lsl.w	#5,d2
	lea	playcg,a1
	adda.l	d2,a1
?loop2:
	movem.l	(a1)+,d2-d6/a4-a6
	movem.l	d2-d6/a4-a6,(a3)
	lea	$20(a3),a3
	dbra	d0,?loop2
	dbra	d1,?loop
playwrtend:
	rts

;------------------------------------------------------------------------------
	end











	comment				\
	end

	include	c

*	.extern	nomove
*	bsr.w	nomove
*	move.w	#0,xspeed(a0)
*	move.w	#0,yspeed(a0)

	move.w	xspeed(a0),d1
	move.w	yspeed(a0),d2
	jsr	atan
	subi.b	#$40,d0
	addi.b	#$40,d3
	sub.b	d0,d3
	add.b	d3,d3
	add.b	d0,d3
	ext.l	d1
	muls	d1,d1
	ext.l	d2
	muls	d2,d2
	move.l	d1,d0
	add.l	d2,d0
	asr.l	#8,d0
	bsr.w	sqr
	asl.w	#4,d0
	move.w	d0,d2
	move.w	d3,d0
	addi.b	#$40,d0
	jsr	sinset
	muls	d2,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	d2,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)

	comment				@
;------------------------------------------------------------------------------
*パターンチェンジ
playpatchg:
	moveq	#0,d1
	btst.b	#cd_ball,cddat(a0)	*今はボールの状態？
	beq.b	?jump
	move.b	cddat(a0),d2		*現在のプレイヤーの方向は？
	andi.b	#1,d2			*　（右向きか左向きか）
	andi.b	#$fc,actflg(a0)
	or.b	d2,actflg(a0)
	bra.b	playpatchg2
?jump:
	cmpi.b	#14,mstno(a0)
	bcs.b	?jump0
	move.b	cddat(a0),d2		*現在のプレイヤーの方向は？
	andi.b	#1,d2			*　（右向きか左向きか）
	andi.b	#$fc,actflg(a0)
	or.b	d2,actflg(a0)
	bra.w	patchgmain
?jump0:
	move.b	direc(a0),d0
*	btst.b	#cd_ball,cddat(a0)	*今はボールの状態？
*	beq.b	?jump1
*	moveq	#0,d0
*?jump1:
	move.b	cddat(a0),d2		*現在のプレイヤーの方向は？
	andi.b	#1,d2			*　（右向きか左向きか）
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
	lsr.b	#5-1,d0
	andi.b	#3*2,d0
	move.b	d0,d1
playpatchg2:
	move.w	mspeed(a0),d0
*	beq.b	?jump3
*	bne.b	?jump
*	bclr.b	#cd_ball,cddat(a0)
*	move.b	#19,sprvs(a0)
*	move.b	#09,sprhs(a0)		;05
*	bra.b	?jump3
*?jump:
	bpl.b	?jump2
	neg.w	d0
?jump2:
	lsr.w	#8,d0
	move.b	spdpattbl(pc,d0.w),d0
	btst.b	#cd_ball,cddat(a0)
	beq.b	?jump3
?jump4:
	addi.w	#10,d0
	move.b	d0,mstno(a0)
	bra.b	patchgmain
?jump3:
	btst.b	#cd_ball,cddat(a0)	*test pro
	bne.b	?jump4			*test pro
	add.b	d1,d0
	move.b	d0,mstno(a0)
	bra.b	patchgmain
spdpattbl:
	dc.b	2,2,2,2,2,2,2,3
	dc.b	3,3,3,3,3,3,3,3
	dc.b	3,3,3,3,3,3,3,3
	dc.b	3,3,3,3,3,3,3,3
	dc.b	3,3,3,3,3,3,3,3
	dc.b	3,3,3,3,3,3,3,3
	dc.b	3,3,3,3,3,3,3,3
	dc.b	3,3,3,3,3,3,3,3
patchgmain:
	lea	playchg,a1
	moveq	#0,d0
	move.b	mstno(a0),d0
	cmp.b	mstno+1(a0),d0
	beq.b	?jump
	move.b	d0,mstno+1(a0)
	move.b	#0,patcnt(a0)
	move.b	#0,pattim(a0)
?jump:
	add.w	d0,d0
	adda.w	(a1,d0.w),a1
	;
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	(a1),d0
	bpl.b	?jump2
	move.w	mspeed(a0),d0		*0~800
	bmi.b	?jump0
	neg.w	d0
?jump0:
	addi.w	#$0800,d0
	bpl.b	?jump1
	moveq	#0,d0
?jump1:
	lsr.w	#8,d0
*	addi.w	#4,d0
?jump2:
	move.b	d0,pattim(a0)
	;
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	1(a1,d1.w),d0
	bmi.b	?sub
?subend:
	move.b	d0,patno(a0)
	addq.b	#1,patcnt(a0)
?end:
	rts
?sub:
	addq.b	#1,d0
	bne.b	?sub2
;-1
	move.b	#0,patcnt(a0)
	move.b	1(a1),d0
	bra.b	?subend
?sub2:
	addq.b	#1,d0
	bne.b	?sub3
;-2
	move.b	2(a1,d1.w),d0
	sub.b	d0,patcnt(a0)
	sub.b	d0,d1
	move.b	1(a1,d1.w),d0
	bra.b	?subend
?sub3:
	addq.b	#1,d0
	bne.b	?sub4
;-3
	move.b	2(a1,d1.w),mstno(a0)
?sub4:
	rts


;------------------------------------------------------------------------------
*1312551355152213551355135513551655135513666135551655513555135555  by M.Yumie
playchg:
	dc.w	plchg00-playchg,plchg01-playchg,plchg02-playchg,plchg03-playchg
	dc.w	plchg04-playchg,plchg05-playchg,plchg06-playchg,plchg07-playchg
	dc.w	plchg08-playchg,plchg09-playchg,plchg10-playchg,plchg11-playchg
	dc.w	plchg12-playchg,plchg13-playchg,plchg14-playchg,plchg15-playchg
	dc.w	plchg16-playchg,plchg17-playchg
plchg00:	;stop
	dc.b	23	;timer
	dc.b	01,01,01,01,01,01,01,01,01,01
	dc.b	01,01,03,02,02,02,03,04,-2,02

plchg01:	;slow
	dc.b	16	;timer
	dc.b	02,03,04,05,00,01,-1

plchg02:	;nomal	0ﾟ
	dc.b	-1	;timer
	dc.b	08,09,10,11,06,07,-1
plchg03:	;fast	0ﾟ
	dc.b	-1	;timer
	dc.b	30,31,32,33,-1

plchg04:	;nomal	45ﾟ
	dc.b	-1	;timer
	dc.b	14,15,16,17,12,13,-1
plchg05:	;fast	45ﾟ
	dc.b	-1	;timer
	dc.b	34,35,36,37,-1

plchg06:	;nomal	90ﾟ
	dc.b	-1	;timer
	dc.b	20,21,22,23,18,19,-1
plchg07:	;fast	90ﾟ
	dc.b	-1	;timer
	dc.b	38,39,40,41,-1

plchg08:	;nomal	135ﾟ
	dc.b	-1	;timer
	dc.b	26,27,28,29,24,25,-1
plchg09:	;fast	135ﾟ
	dc.b	-1	;timer
	dc.b	42,43,44,45,-1

plchg10:	;ball stop
	dc.b	03	;timer
	dc.b	57,-1

	dc.b	16	;timer
	dc.b	01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20
	dc.b	21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40
	dc.b	41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60
	dc.b	61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80
	dc.b	81,82,-1

plchg11:	;ball slow
	dc.b	04	-1	;timer
	dc.b	46,47,48,49,-1
plchg12:	;ball nomal
	dc.b	02	-1	;timer
	dc.b	46,47,48,49,50,-1
plchg13:	;ball fast
	dc.b	01	-1	;timer
	dc.b	46,47,50,48,49,50,-1

plchg14:	;stand jump
	dc.b	08	;timer
	dc.b	08,10,10,10,10,-2,01

plchg15:	;move stop
	dc.b	03	;timer
	dc.b	55,56,55,56,55,56,55,56,-3,00

plchg16:	;hed col stop
	dc.b	03	;timer
	dc.b	05,-1

plchg17:	;die
	dc.b	03	;timer
	dc.b	77,78,79,80,81,82,-2,01
					@

;------------------------------------------------------------------------------
					\

	end

plspdtbl:
	dc.w	$000,$100,$200,$280,$2c0,$300,$340,$360
	dc.w	$380,$390,$3a0,$3b0,$3c0,$3d0,$3e0,$3f0
	dc.w	$400,$400,$400,$400,$400,$400,$400,$400
	dc.w	$400,$400,$400,$400,$400,$400,$400,$400

	dc.w	$000,$100,$100,$080,$2c0,$300,$340,$360
	dc.w	$380,$390,$3a0,$3b0,$3c0,$3d0,$3e0,$3f0
	dc.w	$400,$400,$400,$400,$400,$400,$400,$400
	dc.w	$400,$400,$400,$400,$400,$400,$400,$400
plspdtblb:
	dc.w	$000,$010,$020,$030,$040,$060,$080,$0a0
	dc.w	$0c0,$0e0,$100,$120,$140,$170,$1a0,$1d0
	dc.w	$200,$230,$264,$298,$2cc,$300,$360,$3a0
	dc.w	$400,$455,$4aa,$4ff,$554,$5a9,$600,$640
	dc.w	$680,$6c0,$700,$740,$780,$795,$7aa,$7c0
	dc.w	$7c8,$7d0,$7d8,$7e0,$7e8,$7f0,$7f8,$800


play00die:
	jsr	speedset
	bsr.w	?sub
	bsr.w	patchgmain
	bsr.w	playwrt
	jmp	actionsub
?sub:
	move.w	yposi(a0),d0
	cmp.w	yposi_m(a0),d0
	bcs.b	?end
	move.b	#25,mstno(a0)
	addq.b	#word,r_no0(a0)
	move.w	#30,dietimer(a0)
	move.w	#-$800,yspeed(a0)
	move.w	#$a6,d0
	jsr	soundset
?end:
	rts
*------------------------------------------------------------------------------
play00erase:
	bsr.w	?sub
	jsr	speedset
	bsr.w	patchgmain
	bsr.w	playwrt
	jmp	actionsub
?sub:
	tst.w	dietimer(a0)
	beq.b	?jump
	subq.w	#1,dietimer(a0)
?end:
	rts
?jump:
	move.w	#-$38,yspeed(a0)
	move.b	swdata+1,d0
	andi.b	#$70,d0			; abc button check
	beq.b	?end
	andi.b	#$40,d0			; a button check
	bne.b	?jump2
	move.b	#00,mstno(a0)
	subq.b	#word*3,r_no0(a0)
*	move.w	yposi_m(a0),yposi(a0)
	rts
?jump2:
	move.b	#advamd,gmmode
	rts
