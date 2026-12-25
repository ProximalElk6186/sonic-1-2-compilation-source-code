;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	play01,play02
	xref	actionsub,frameout,speedset,speedset2,fcol,fcolj
	xref	soundset,scroll,sinset,playpat,atan,playcg,sqr
	xref	playwrt,patchgmain,scrwkchk,sprmapset,ringgetsub
	xref	nomove,edit,bgmset,dualmodesub

plmaxspd	equ	$800		;$800
pladdspd	equ	$00c		;$040
plretspd	equ	$040		;$040
plstaspd	equ	$080
pljump		equ	$680
pljump2		equ	$400
bobinjump	equ	$700		;500
breakjump	equ	$100		;500

spcolwk		equ	$30
spcoladr	equ	$32
spcolflag0	equ	$36
spcolflag1	equ	$37
sptimer		equ	$38
deruflag	equ	$3a

bobin_no	equ	37
gole_no		equ	39
pl1up_no	equ	40
spdup_no	equ	41
spddown_no	equ	42
revers_no	equ	43
hasira_no	equ	44
break1_no	equ	45
break2_no	equ	46
break3_no	equ	47
break4_no	equ	48
ring_no		equ	58
houseki0_no	equ	59
houseki1_no	equ	60
houseki2_no	equ	61
houseki3_no	equ	62
houseki4_no	equ	63
houseki5_no	equ	64
deru_no		equ	65
deru2_no	equ	74
break12_no	equ	75
break22_no	equ	76
break32_no	equ	77
break42_no	equ	78

*	globals	on
*------------------------------------------------------------------------------
play01:
	tst.w	editmode
	beq.s	.jump
	bsr.w	playscr
	bra.w	edit
.jump:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	play01_move_tbl(pc,d0.w),d1
	jmp	play01_move_tbl(pc,d1.w)
play01_move_tbl:
	dc.w	play01init-play01_move_tbl
	dc.w	play01move-play01_move_tbl
	dc.w	play01gole-play01_move_tbl
	dc.w	play01gole2-play01_move_tbl
play01init:
	addq.b	#word,r_no0(a0)
*	move.w	#$0390,xposi(a0)	*#$08b0,xposi(a0)
*	move.w	#$02e8,yposi(a0)	*#$0870,yposi(a0)
*	move.b	#00,sprvo(a0)
*	move.b	#00,sprho(a0)
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.l	#playpat,patbase(a0)
	move.w	#$0780,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#0,sprpri(a0)
	move.b	#02,mstno(a0)
	bset.b	#cd_ball,cddat(a0)
	bset.b	#cd_jump,cddat(a0)
play01move:
	tst.w	debugflag
	beq.s	.jump5
	btst.b	#4,swdata1+1		*b button check
	beq.s	.jump5
	move.w	#1,editmode
.jump5:
	move.b	#0,spcolwk(a0)
	moveq	#0,d0
	move.b	cddat(a0),d0
	andi.w	#2,d0
	move.w	play01move_tbl(pc,d0.w),d1
	jsr	play01move_tbl(pc,d1.w)
*	jsr	speedset2
	jsr	playwrt
	jmp	actionsub
play01move_tbl:
	dc.w	play01walk-play01move_tbl	*right
	dc.w	play01jump-play01move_tbl	*jump
*------------------------------------------------------------------------------
*プレイヤーの歩き
play01walk:
	bsr.w	spjumpchk			* jump check
*	move.b	rotdir,d0
*	neg.b	d0
*	andi.b	#$fc,d0
*	bsr.w	sinset
*	muls	#$002a,d0
*	asr.l	#8,d0
*	add.w	d0,mspeed(a0)
	bsr.w	splevermove
	bsr.w	rotspdset
	bra.s	play01sub
*------------------------------------------------------------------------------
*プレイヤーのジャンプ
play01jump:
	bsr.w	spjumpchk2			* jump check
	bsr.w	splevermove
	bsr.w	rotspdset
play01sub:
	bsr.w	spcol_ev
	bsr.w	bobinchk
	jsr	speedset2
	bsr.w	playscr

	ifne	0
	comment				@
	btst.b	#6,swdata1+0		*a button check
	beq.s	.jump6
	subi.w	#$002,rotspd
.jump6:
	btst.b	#4,swdata1+0		*b button check
	beq.s	.jump7
	addi.w	#$002,rotspd
.jump7:
	btst.b	#7,swdata1+1		*start button check
	beq.s	.jump8
	move.w	#$000,rotspd
*	move.w	#$000,rotdir
.jump8:
					@
	endc

	move.w	rotdir,d0
	add.w	rotspd,d0
	move.w	d0,rotdir

	jsr	patchgmain

	rts
*------------------------------------------------------------------------------
*プレイヤーが歩き状態のレバーのチェック
splevermove:
	btst.b	#2,swdata		; left lever
	beq.s	.jump5
	bsr.w	spplwalk_l
.jump5:
	btst.b	#3,swdata		; right lever
	beq.s	.jump6
	bsr.w	spplwalk_r
.jump6:
	move.b	swdata,d0
	andi.b	#$0c,d0
	bne.s	.jump7
	move.w	mspeed(a0),d0
	beq.s	.jump7
	bmi.s	.left
.right:
	subi.w	#pladdspd,d0
	bcc.s	.right2
	move.w	#0,d0
.right2:
	move.w	d0,mspeed(a0)
	bra.s	.jump7
.left:
	addi.w	#pladdspd,d0
	bcc.s	.left2
	move.w	#0,d0
.left2:
	move.w	d0,mspeed(a0)
.jump7:
	move.b	rotdir,d0
	addi.b	#$20,d0
	andi.b	#$c0,d0
	neg.b	d0
	jsr	sinset
	muls	mspeed(a0),d1
	add.l	d1,xposi(a0)
	muls	mspeed(a0),d0
	add.l	d0,yposi(a0)
	movem.l	d0-d1,-(sp)
	move.l	yposi(a0),d2
	move.l	xposi(a0),d3
	bsr.w	spcol
	beq.s	.jump
	movem.l	(sp)+,d0-d1
	sub.l	d1,xposi(a0)
	sub.l	d0,yposi(a0)
	move.w	#0,mspeed(a0)
	rts
.jump:
	movem.l	(sp)+,d0-d1
*	asr.l	#8,d1
*	asr.l	#8,d0
*	add.w	d1,xspeed(a0)
*	add.w	d0,yspeed(a0)
	rts

spplwalk_l:
	bset.b	#cd_left,cddat(a0)
	move.w	mspeed(a0),d0
	beq.s	.left
	bpl.s	.right
.left:
	subi.w	#pladdspd,d0
	cmpi.w	#-plmaxspd,d0
	bgt.s	.left2
	move.w	#-plmaxspd,d0
.left2:
	move.w	d0,mspeed(a0)
	rts
.right:
	subi.w	#plretspd,d0
	bcc.s	.right2
*	move.w	#-plstaspd,d0
	nop
.right2:
	move.w	d0,mspeed(a0)
	rts

spplwalk_r:
	bclr.b	#cd_right,cddat(a0)
	move.w	mspeed(a0),d0
	bmi.s	.left
.right:
	addi.w	#pladdspd,d0
	cmpi.w	#plmaxspd,d0
	blt.s	.right2
	move.w	#plmaxspd,d0
.right2:
	move.w	d0,mspeed(a0)
	bra.s	.rightcol
.left:
	addi.w	#plretspd,d0
	bcc.s	.left2
*	move.w	#plstaspd,d0
	nop
.left2:
	move.w	d0,mspeed(a0)
.rightcol:
	rts

*------------------------------------------------------------------------------
*ジャンプのチェック
spjumpchk:
	move.b	swdata+1,d0
	andi.b	#$70,d0			; a or b or c button check
	beq.s	.end
	move.b	rotdir,d0
	andi.b	#$fc,d0
	neg.b	d0
	subi.b	#$40,d0
	jsr	sinset
	muls	#pljump,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	#pljump,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	bset.b	#cd_jump,cddat(a0)
	move.w	#$a0,d0
	jsr	soundset
*	addq.l	#4,sp
.end:
	rts

spjumpchk2:
	rts

	move.w	#-pljump2,d1
	cmp.w	yspeed(a0),d1
	ble.s	.end		*x>=y
	move.b	swdata+0,d0
	andi.b	#$70,d0			; a or b or c button check
	bne.s	.end
	move.w	d1,yspeed(a0)
.end:
	rts

*------------------------------------------------------------------------------
playscr:
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	move.w	scra_h_posit,d0
	subi.w	#$00a0,d3
	bcs.s	.jump
	sub.w	d3,d0
	sub.w	d0,scra_h_posit
.jump:
	move.w	scra_v_posit,d0
	subi.w	#$0070,d2
	bcs.s	.jump2
	sub.w	d2,d0
	sub.w	d0,scra_v_posit
.jump2:
	rts

*------------------------------------------------------------------------------
play01gole:
	addi.w	#$040,rotspd
	cmpi.w	#$1800,rotspd
	bne.s	.jump0
	move.b	#gamemd,gmmode
.jump0:
	cmpi.w	#$3000,rotspd
	blt.s	.jump
	move.w	#$000,rotspd
	move.w	#$4000,rotdir
	addq.b	#word,r_no0(a0)
	move.w	#1*60,sptimer(a0)
.jump:
	move.w	rotdir,d0
	add.w	rotspd,d0
	move.w	d0,rotdir

	jsr	patchgmain
	jsr	playwrt
	bsr.w	playscr
	jmp	actionsub
play01gole2:
	subq.w	#1,sptimer(a0)
	bne.s	.end
*	clr.w	rotdir
*	move.w	#$040,rotspd
*	move.w	#$0440+$48,playerwk+xposi
*	move.w	#$04a0,playerwk+yposi
*	clr.b	r_no0(a0)
*	move.l	a0,-(sp)
*	jsr	sprmapset
*	move.l	(sp)+,a0
	move.b	#gamemd,gmmode
.end:
	jsr	patchgmain
	jsr	playwrt
	bsr.w	playscr
	jmp	actionsub

*------------------------------------------------------------------------------
rotspdset:
	move.l	yposi(a0),d2
	move.l	xposi(a0),d3
	move.b	rotdir,d0
	andi.b	#$fc,d0
	jsr	sinset
	move.w	xspeed(a0),d4
	ext.l	d4
	asl.l	#8,d4
	muls	#$002a,d0		*#$0038,d0
	add.l	d4,d0
	move.w	yspeed(a0),d4
	ext.l	d4
	asl.l	#8,d4
	muls	#$002a,d1		*#$0038,d1
	add.l	d4,d1
	add.l	d0,d3			*xposi +
	bsr.w	spcol2
	beq.s	.jump2
	sub.l	d0,d3			*xposi -
	moveq	#0,d0
	move.w	d0,xspeed(a0)
	bclr.b	#cd_jump,cddat(a0)
	add.l	d1,d2			*yposi +
	bsr.w	spcol2
	beq.s	.jump3
	sub.l	d1,d2			*yposi -
	moveq	#0,d1
	move.w	d1,yspeed(a0)
	rts
.jump2:
	add.l	d1,d2			*yposi +
	bsr.w	spcol2
	beq.s	.jump4
	sub.l	d1,d2			*yposi -
	moveq	#0,d1
	move.w	d1,yspeed(a0)
	bclr.b	#cd_jump,cddat(a0)
.jump3:
	asr.l	#8,d0
	asr.l	#8,d1
	move.w	d0,xspeed(a0)
	move.w	d1,yspeed(a0)
	rts
.jump4:
	asr.l	#8,d0
	asr.l	#8,d1
	move.w	d0,xspeed(a0)
	move.w	d1,yspeed(a0)
	bset.b	#cd_jump,cddat(a0)
	rts

*------------------------------------------------------------------------------
	ifne	0
	comment				@
spcol:
	lea	mapwk,a1
	moveq	#0,d0
	move.w	d2,d0			*yposi
	addi.w	#$0050-$0c,d0
	divu	#$18,d0
	mulu	#16*8,d0
	adda.l	d0,a1
	moveq	#0,d0
	move.w	d3,d0			*xposi
	addi.w	#$0020-$0c,d0
	divu	#$18,d0
	adda.w	d0,a1
	move.b	(a1)+,d0
	bne.s	.end
	move.b	(a1)+,d0
	bne.s	.end
	adda.w	#16*8-2,a1
	move.b	(a1)+,d0
	bne.s	.end
	move.b	(a1)+,d0
	bne.s	.end
	moveq	#0,d0
	rts
.end:
	moveq	#-1,d0
	rts
					@
	endc
*------------------------------------------------------------------------------
spcol:
spcol2:
	lea	mapwk,a1
	moveq	#0,d4
	swap	d2
	move.w	d2,d4			*yposi
	swap	d2
	addi.w	#$0050-$0c,d4
	divu	#$18,d4
	mulu	#16*8,d4
	adda.l	d4,a1
	moveq	#0,d4
	swap	d3
	move.w	d3,d4			*xposi
	swap	d3
	addi.w	#$0020-$0c,d4
	divu	#$18,d4
	adda.w	d4,a1
	moveq	#0,d5
	move.b	(a1)+,d4
	bsr.s	spcolsub
	move.b	(a1)+,d4
	bsr.s	spcolsub
	adda.w	#16*8-2,a1
	move.b	(a1)+,d4
	bsr.s	spcolsub
	move.b	(a1)+,d4
	bsr.s	spcolsub
	tst.b	d5
	rts
spcolsub:
	beq.s	.end
	cmpi.b	#pl1up_no,d4
	beq.s	.end
	cmpi.b	#ring_no,d4
	bcs.s	.jump2
	cmpi.b	#break12_no,d4
	bcc.s	.jump2
*ring
.end:
	rts
.jump2:
	move.b	d4,spcolwk(a0)
	move.l	a1,spcoladr(a0)
	moveq	#-1,d5
	rts

*------------------------------------------------------------------------------
spcol_ev:
	lea	mapwk,a1
	moveq	#0,d4
	move.w	yposi(a0),d4
	addi.w	#$0050,d4
	divu	#$18,d4
	mulu	#16*8,d4
	adda.l	d4,a1
	moveq	#0,d4
	move.w	xposi(a0),d4
	addi.w	#$0020,d4
	divu	#$18,d4
	adda.w	d4,a1
	move.b	(a1),d4
	bne.s	spcolsub_ev
	tst.b	deruflag(a0)
	bne.w	derusub
	moveq	#0,d4
	rts
spcolsub_ev:
	cmpi.b	#ring_no,d4
	bne.s	.jump2
*ring
	bsr.w	scrwkchk
	bne.s	.worknai		;z=0:ok	z=1:no
	move.b	#1,(a2)
	move.l	a1,4(a2)
.worknai:
	jsr	ringgetsub
	cmpi.w	#50,plring
	bcs.s	.jump
	bset.b	#0,plring_f2
	bne.s	.jump
	addq.b	#1,continue_suu
	move.w	#$bf,d0
	jsr	bgmset
.jump:
	moveq	#0,d4
	rts
.jump2:
	cmpi.b	#pl1up_no,d4
	bne.s	.jump3
*1up
	bsr.w	scrwkchk
	bne.s	.worknai2		;z=0:ok	z=1:no
	move.b	#3,(a2)
	move.l	a1,4(a2)
.worknai2:
	addq.b	#1,pl_suu
	addq.b	#1,pl_suu_f
	move.w	#$88,d0
	jsr	bgmset
	moveq	#0,d4
	rts
.jump3:
	cmpi.b	#houseki0_no,d4
	bcs.s	.jump4
	cmpi.b	#houseki5_no,d4
	bhi.s	.jump4
*houseki
	bsr.w	scrwkchk
	bne.s	.worknai3		;z=0:ok	z=1:no
	move.b	#5,(a2)
	move.l	a1,4(a2)
.worknai3:
	cmpi.b	#6,chaoscnt
	beq.s	.jump33
	subi.b	#houseki0_no,d4
	moveq	#0,d0
	move.b	chaoscnt,d0
	lea	chaosflag,a2
	move.b	d4,(a2,d0.w)
	addq.b	#1,chaoscnt
.jump33:
	move.w	#$93,d0
	jsr	soundset
	moveq	#0,d4
	rts
.jump4:
	cmpi.b	#deru_no,d4
	bne.s	.jump5
	move.b	#1,deruflag(a0)
.jump5:
	cmpi.b	#deru2_no,d4
	bne.s	.jump6
	cmpi.b	#1,deruflag(a0)
	bne.s	.jump6
	move.b	#2,deruflag(a0)
.jump6:
	moveq	#-1,d4
	rts
*------------------------------------------------------------------------------
derusub:
	cmpi.b	#2,deruflag(a0)
	bne.s	.end
	lea	mapwk+32*128+32,a1
	moveq	#64-1,d1
.loop1:
	moveq	#64-1,d2
.loop2:
	cmpi.b	#deru_no,(a1)
	bne.s	.jump
	move.b	#hasira_no,(a1)
.jump:
	addq.w	#1,a1
	dbra	d2,.loop2
	lea	128-64(a1),a1
	dbra	d1,.loop1
.end:
	clr.b	deruflag(a0)
	moveq	#0,d4
	rts

*------------------------------------------------------------------------------
bobinchk:
	move.b	spcolwk(a0),d0
	bne.s	.jump
	subq.b	#1,spcolflag0(a0)
	bpl.s	.jmp
	move.b	#0,spcolflag0(a0)
.jmp:
	subq.b	#1,spcolflag1(a0)
	bpl.s	.jmp2
	move.b	#0,spcolflag1(a0)
.jmp2:
	rts
.jump:
	cmpi.b	#bobin_no,d0
	bne.s	.jump2
	move.l	spcoladr(a0),d1
	subi.l	#mapwk+1,d1
	move.w	d1,d2
	andi.w	#$7f,d1
	mulu	#$18,d1
	subi.w	#$0020-$0c,d1
	lsr.w	#7,d2
	andi.w	#$7f,d2
	mulu	#$18,d2
	subi.w	#$0050-$0c,d2
	sub.w	xposi(a0),d1
	sub.w	yposi(a0),d2
	jsr	atan
	jsr	sinset
	muls	#-bobinjump,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	#-bobinjump,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	bset.b	#cd_jump,cddat(a0)
	bsr.w	scrwkchk
	bne.s	.worknai		;z=0:ok	z=1:no
	move.b	#2,(a2)
	move.l	spcoladr(a0),d0
	subq.l	#1,d0
	move.l	d0,4(a2)
.worknai:
	move.w	#$b4,d0
	jmp	soundset
.jump2:
	cmpi.b	#gole_no,d0
	bne.s	.jump3
	addq.b	#word,r_no0(a0)
	move.w	#$a8,d0
	jsr	soundset
	rts
.jump3:
	cmpi.b	#spdup_no,d0
	bne.s	.jump4
	tst.b	spcolflag0(a0)
	bne.w	.end
	move.b	#30,spcolflag0(a0)
	btst.b	#6,rotspd+1
	beq.s	.jump33
	asl.w	rotspd
	move.l	spcoladr(a0),a1
	subq.l	#1,a1
	move.b	#spddown_no,(a1)
.jump33:
	move.w	#$a9,d0
	jmp	soundset
.jump4:
	cmpi.b	#spddown_no,d0
	bne.s	.jump5
	tst.b	spcolflag0(a0)
	bne.w	.end
	move.b	#30,spcolflag0(a0)
	btst.b	#6,rotspd+1
	bne.s	.jump44
	asr.w	rotspd
	move.l	spcoladr(a0),a1
	subq.l	#1,a1
	move.b	#spdup_no,(a1)
.jump44:
	move.w	#$a9,d0
	jmp	soundset
.jump5:
	cmpi.b	#revers_no,d0
	bne.s	.jump6
	tst.b	spcolflag1(a0)
	bne.w	.end
	move.b	#30,spcolflag1(a0)
	bsr.w	scrwkchk
	bne.s	.worknai2		;z=0:ok	z=1:no
	move.b	#4,(a2)
	move.l	spcoladr(a0),d0
	subq.l	#1,d0
	move.l	d0,4(a2)
.worknai2:
	neg.w	rotspd
	move.w	#$a9,d0
	jmp	soundset
.jump6:
	cmpi.b	#break1_no,d0
	beq.s	.jump66
	cmpi.b	#break2_no,d0
	beq.s	.jump66
	cmpi.b	#break3_no,d0
	beq.s	.jump66
	cmpi.b	#break4_no,d0
	bne.s	.jump7
.jump66:
	bsr.w	scrwkchk
	bne.s	.worknai3		;z=0:ok	z=1:no
	move.b	#6,(a2)
	move.l	spcoladr(a0),a1
	subq.l	#1,a1
	move.l	a1,4(a2)
	move.b	(a1),d0
	addq.b	#1,d0
	cmpi.b	#break4_no,d0
	bls.s	.jump666
	clr.b	d0
.jump666:
	move.b	d0,4(a2)
.worknai3:
	move.w	#$ba,d0
	jmp	soundset
.jump7:
.end:
	rts

	ifne	0
	comment				@
	move.l	spcoladr(a0),d1
	subi.l	#mapwk+1,d1
	move.w	d1,d2
	andi.w	#$7f,d1
	mulu	#$18,d1
	subi.w	#$0020-$0c,d1
	lsr.w	#7,d2
	andi.w	#$7f,d2
	mulu	#$18,d2
	subi.w	#$0050-$0c,d2
	sub.w	xposi(a0),d1
	sub.w	yposi(a0),d2
	jsr	atan
	jsr	sinset
	muls	#-breakjump,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	#-breakjump,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	bset.b	#cd_jump,cddat(a0)
					@
	endc
*------------------------------------------------------------------------------
play02:
	rts

	ifne	0
	comment				@

	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	play02_move_tbl(pc,d0.w),d1
	jmp	play02_move_tbl(pc,d1.w)
play02_move_tbl:
	dc.w	play02init-play02_move_tbl
	dc.w	play02move-play02_move_tbl
	dc.w	play02die-play02_move_tbl
	dc.w	play02erase-play02_move_tbl
play02init:
	addq.b	#word,r_no0(a0)
*	move.w	#$0080,xposi(a0)
*	move.w	#$00c0,yposi(a0)
*	move.b	#00,sprvo(a0)
*	move.b	#00,sprho(a0)
	move.b	#18,sprvs(a0)
	move.b	#09,sprhs(a0)		;09
	move.l	#playpat,patbase(a0)
	move.w	#$0780,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#2,sprpri(a0)
*	move.b	#00,mstno(a0)

*	move.b	#$03,actflg(a0)
*	move.w	#$005a,xposi(a0)
*	move.w	#$0041,yposi(a0)
*	move.b	#$07,mstno(a0)
play02move:
	bsr.w	play02walk
	bsr.w	playwrt
	jmp	actionsub
play02walk:
	move.b	swdata+0,d4
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#1,d1
	btst.l	#0,d4			*swdata+0
	beq.s	.jump2
	sub.w	d1,d2			*yposi
.jump2:
	btst.l	#1,d4			*swdata+0
	beq.s	.jump3
	add.w	d1,d2			*yposi
.jump3:
	btst.l	#2,d4			*swdata+0
	beq.s	.jump4
	sub.w	d1,d3			*xposi
.jump4:
	btst.l	#3,d4			*swdata+0
	beq.s	.jump5
	add.w	d1,d3			*xposi
.jump5:
	move.w	d2,yposi(a0)
	move.w	d3,xposi(a0)

	btst.b	#4,swdata+1
	beq.s	.jump6
	move.b	actflg(a0),d0
	move.b	d0,d1
	addq.b	#1,d0
	andi.b	#3,d0
	andi.b	#$fc,d1
	or.b	d1,d0
	move.b	d0,actflg(a0)
.jump6:
	btst.b	#5,swdata+1
	beq.s	.jump7
	addq.b	#1,mstno(a0)
	cmpi.b	#24+1,mstno(a0)
	bcs.s	.jump7
	move.b	#0,mstno(a0)
.jump7:
	jsr	patchgmain

	rts
*------------------------------------------------------------------------------
play02die:
play02erase:
	jmp	frameout
*------------------------------------------------------------------------------
					@
	endc
;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
