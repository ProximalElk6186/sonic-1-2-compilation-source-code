;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	play20,jumpcolsub2,foxwrtsub,foxwrt,foxpatchg
	xdef	tail

*	xref	playwrt,patchgmain,jumpcolchk,jumpcolsub,ballset

	xref	actionsub,frameout,speedset,speedset2,fcol,pcol,plairset
	xref	soundset,scroll,sinset,atan,sqr,bgmset
	xref	playdieset,plycol_d,actwkchk,divdevset
	xref	play00diesub,ballchange
	xref	dircolj,dircolm,dircol_u,dircol_d,dircol_l,dircol_r,dualmodesub
	xref	dircol_u2,dircol_d2,dircol_l2,dircol_r2,edit,dmactrset,plycol_ds
	xref	foxpat,foxwrtpat,foxcg
*	globals	on

plmaxspd	equ	$600		*$c00		;$800
pladdspd	equ	$00c		*$018		;$00c
*pladdspd2	equ	$00c*2		*$018*2		;$00c*2
plretspd	equ	$080		*$040		*$080		;$040
plstaspd	equ	$080
pljump		equ	$680		*$700
pljump_w	equ	$380		*$700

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

actwkadr	equ	$3e
*------------------------------------------------------------------------------
play20:
	cmpi.w	#2,playermode
	bne.b	?jump
	move.w	scralim_left,scralim2_left
	move.w	scralim_right,scralim2_right
	move.w	scralim_down,scralim2_down
?jump:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	play20_move_tbl(pc,d0.w),d1
	jmp	play20_move_tbl(pc,d1.w)
play20_move_tbl:
	dc.w	play20init-play20_move_tbl
	dc.w	play20move-play20_move_tbl
	dc.w	play20damage-play20_move_tbl
	dc.w	play20die-play20_move_tbl
	dc.w	play20erase-play20_move_tbl
	dc.w	play20finchk-play20_move_tbl
*------------------------------------------------------------------------------
play20init:
	addq.b	#word,r_no0(a0)
	move.b	#15,sprvs(a0)
	move.b	#09,sprhs(a0)		;09
	move.l	#foxpat,patbase(a0)
	move.b	#2,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#af_scra+$80,actflg(a0)

	move.w	#plmaxspd,pl2maxspdwk
	move.w	#pladdspd,pl2addspdwk
	move.w	#plretspd,pl2retspdwk

	cmpi.w	#2,playermode
	bne.b	?jump
	tst.b	plflag
	bne.b	?jump2
	move.w	#$07a0,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#rideonflag,rideonwk(a0)
	move.b	#hitcolflag,hitcolwk(a0)
	move.w	xposi(a0),plxposi_s
	move.w	yposi(a0),plyposi_s
	move.w	sproffset(a0),plsproffset_s
	move.w	rideonwk(a0),plrideonwk_s
	bra.b	?jump2
?jump:
	move.w	#$07a0,sproffset(a0)
	bsr.w	dualmodesub
	move.w	playerwk+rideonwk,rideonwk(a0)
	tst.w	playerwk+sproffset
	bpl.b	?jump2
	ori.w	#$8000,sproffset(a0)
?jump2:
*	move.b	#rideonflag,rideonwk(a0)
*	move.b	#hitcolflag,hitcolwk(a0)
	move.w	xposi(a0),pl2xposi_s
	move.w	yposi(a0),pl2yposi_s
	move.w	sproffset(a0),pl2sproffset_s
	move.w	rideonwk(a0),pl2rideonwk_s
	move.b	#0,direccnt(a0)
	move.b	#4,direcspd(a0)
	move.b	#30,aircnt(a0)
	move.w	#0,automode
	move.w	#0,autotimer
	move.w	#0,autotimer2

	move.b	#tail_act,actwk80
	move.w	a0,actwk80+actwkadr
*------------------------------------------------------------------------------
play20move:
	cmpa.w	#playerwk.and.$ffff,a0	;@@@	cmpa.w	#playerwk,a0
	bne.b	?jump00
	move.w	swdata,swdatafox
	tst.b	plautoflag
	bne.b	?jumpd
	move.w	swdata1,swdatafox
	move.w	swdata1,swdata
	bra.b	?jumpd
?jump00:
	tst.b	pl2autoflag
	bne.b	?jump0
	move.w	swdata2,swdatafox
?jump0:
	tst.w	dualmode		; dual mode check
	bne.b	?jumpd
	bsr.w	play20auto
?jumpd:
	btst.b	#0,playerflag(a0)
	bne.b	?jump1
	moveq	#0,d0
	move.b	cddat(a0),d0
	andi.w	#2+4,d0
	move.w	play20move_tbl(pc,d0.w),d1
	jsr	play20move_tbl(pc,d1.w)
?jump1:
	cmpi.w	#$ff00,scralim_up
	bne.b	?jump3
	andi.w	#$7ff,yposi(a0)
?jump3:
	bsr.b	playpowercnt
	bsr.w	playposiwkset2
	bsr.w	plwaterchk2
	move.b	dirstk+0,footdir(a0)
	move.b	dirstk+2,footdir+1(a0)
	tst.b	watercoliflag
	beq.b	?jump2
	tst.b	mstno(a0)
	bne.b	?jump2
	move.b	mstno+1(a0),mstno(a0)
?jump2:
	bsr.w	foxpatchg
	tst.b	playerflag(a0)
	bmi.b	?jump4
	jsr	pcol
?jump4:
	bra.w	foxwrt

play20move_tbl:
	dc.w	play20walk-play20move_tbl	*walk
	dc.w	play20jump-play20move_tbl	*jump
	dc.w	ball00walk-play20move_tbl	*ball walk
	dc.w	ball00jump-play20move_tbl	*ball jump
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
	move.w	#plmaxspd,pl2maxspdwk
	move.w	#pladdspd,pl2addspdwk
	move.w	#plretspd,pl2retspdwk
	bclr.b	#plpower_sb,plpower(a0)	*player power speedup
	move.w	#$fc,d0			*sound speed down
	jmp	bgmset
?end:
	rts
*------------------------------------------------------------------------------
	ifnz	0
autoflag	equ	ramf7+$00	;2: fox auto flag
autotimer	equ	ramf7+$02	;2: fox auto timer
autotimer2	equ	ramf7+$04	;2: fox auto timer 2
autocounter	equ	ramf7+$06	;2: fox auto counter
automode	equ	ramf7+$08	;2: fox auto mode
	endif
*------------------------------------------------------------------------------
auto_init	equ	0*2
auto_wait	equ	1*2
auto_framein	equ	2*2
auto_move	equ	3*2
auto_dash	equ	4*2

autoposispd	equ	1

play20auto:
	move.b	swdata2,d0
	andi.b	#$7f,d0
	beq.b	?jump2
*	move.w	#0,autoflag
	move.w	#10*60,autotimer
?jump2:
automain:
	lea	playerwk,a1
	move.w	automode,d0
	move.w	auto_tbl(pc,d0.w),d0
	jmp	auto_tbl(pc,d0.w)
auto_tbl:
	dc.w	autoinit-auto_tbl
	dc.w	autowait-auto_tbl
	dc.w	autoframein-auto_tbl
	dc.w	automove-auto_tbl
	dc.w	autodash-auto_tbl
autoinit:
	move.w	#auto_move,automode
	move.b	#$00,playerflag(a0)
	move.b	#00,mstno(a0)
	move.w	#$0000,xspeed(a0)
	move.w	#$0000,yspeed(a0)
	move.w	#$0000,mspeed(a0)
	move.b	#0,cddat(a0)
	move.w	#0,autotimer2
	rts
autowait:
*	tst.b	bossstart
*	bne.b	?end
	move.b	swdatafox,d0
	andi.b	#$f0,d0
	bne.b	?jump
	move.w	gametimer,d0
	andi.w	#$003f,d0
	bne.b	?end
	tst.b	playerflag(a1)
	bne.b	?end
	move.b	cddat(a1),d0
	andi.b	#$d2,d0
	bne.b	?end
?jump:
	move.w	#auto_framein,automode
	move.w	xposi(a1),d0
	move.w	d0,xposi(a0)
	move.w	d0,autoxposi
	move.w	yposi(a1),d0
	move.w	d0,autoyposi
	subi.w	#$c0,d0
	move.w	d0,yposi(a0)
	ori.w	#$8000,sproffset(a0)
	move.b	#0,dashmode(a0)
	move.w	#0,dashtimer(a0)
?end:
	rts
autoframein:
	tst.b	actflg(a0)
	bmi.b	?jump
	addq.w	#1,autotimer2
	cmpi.w	#05*60,autotimer2
	bcs.b	?jump0
	move.w	#0,autotimer2
	move.w	#auto_wait,automode
	move.b	#$81,playerflag(a0)
	move.b	#2,cddat(a0)
	move.w	#0,xposi(a0)
	move.w	#0,yposi(a0)
	move.b	#32,mstno(a0)
	rts
?jump:
*	move.b	swdatafox+1,d0
*	andi.b	#$f0,d0
*	bne.w	?move
	move.w	#0,autotimer2
?jump0:
	lea	playposiwk,a2
	move.w	#$10,d2
	lsl.b	#2,d2
	addq.b	#4,d2
	move.w	plposiwkadr,d3
	sub.b	d2,d3
	move.w	(a2,d3.w),autoxposi	;playerwk xposi
	move.w	2(a2,d3.w),autoyposi	;playerwk yposi

	tst.b	watermode
	beq.b	?jumpw
	move.w	waterposi,d0
	subi.w	#$10,d0
	cmp.w	autoyposi,d0
	bge.b	?jumpw
	move.w	d0,autoyposi
?jumpw:

	move.w	xposi(a0),d0
	sub.w	autoxposi,d0
	beq.b	?jump2
	move.w	d0,d2
	bpl.b	?jump00
	neg.w	d2
?jump00:
	lsr.w	#4,d2
	cmpi.w	#12,d2
	bcs.b	?jump01
	moveq	#12,d2
?jump01:
	move.b	xspeed(a1),d1
	bpl.b	?jump02
	neg.b	d1
?jump02:
	add.b	d1,d2
	addq.w	#1,d2

	tst.w	d0
	bmi.b	?jump1
?leftdirec:
	bset.b	#cd_left,cddat(a0)
	cmp.w	d0,d2
	bcs.b	?jump10
	move.w	d0,d2
	moveq	#0,d0
?jump10:
	neg.w	d2
	bra.b	?jump11
?rightdirec:
?jump1:
	bclr.b	#cd_right,cddat(a0)
	neg.w	d0
	cmp.w	d0,d2
	bcs.b	?jump11
	move.b	d0,d2
	moveq	#0,d0
?jump11:
	add.w	d2,xposi(a0)
?jump2:
	moveq	#autoposispd,d2
	move.w	yposi(a0),d1
	sub.w	autoyposi,d1
	beq.b	?jump4
	bmi.b	?jump3
	neg.w	d2
?jump3:
	add.w	d2,yposi(a0)
?jump4:
	lea	playmovewk,a2
	move.b	2(a2,d3.w),d2		;playerwk cddat
	andi.b	#$d2,d2
	bne.b	?jump5
	or.w	d0,d1
	bne.b	?jump5
?move:
	move.w	#auto_move,automode
	move.b	#$00,playerflag(a0)
	move.b	#00,mstno(a0)
	move.w	#$0000,xspeed(a0)
	move.w	#$0000,yspeed(a0)
	move.w	#$0000,mspeed(a0)
	move.b	#2,cddat(a0)
	move.w	#0,falltimer(a0)
	andi.w	#$7fff,sproffset(a0)
	tst.b	sproffset(a1)
	bpl.b	?move2
	ori.w	#$8000,sproffset(a0)
?move2:
	move.b	rideonwk(a1),rideonwk(a0)
	move.b	hitcolwk(a1),hitcolwk(a0)
	cmpi.b	#9,mstno(a1)
	beq.b	?jump5
	move.b	ballmode(a0),d0
	beq.b	?jump5
	move.b	d0,ballmode(a1)
	bsr.w	ballchange
?jump5:


*	move.w	gametimer,d0
*	andi.w	#$0007,d0
*	bne.b	?end
*	move.w	xposi(a1),d0
*	sub.w	xposi(a0),d0
*	bpl.b	?jump6
*	neg.w	d0
*?jump6:
*	cmpi.w	#$60,d0
*	bcs.b	?end
*	tst.b	playerflag(a1)
*	bne.b	?end
*	move.b	cddat(a1),d0
*	andi.b	#$f2,d0
*	bne.b	?end
*	move.w	xposi(a1),autoxposi
*	move.w	yposi(a1),autoyposi
*end:
	rts
automove:
	cmpi.b	#word*3,playerwk+r_no0
	bcs.b	?jump
	move.w	#auto_framein,automode
	move.b	#0,dashmode(a0)
	move.w	#0,dashtimer(a0)
	move.b	#$81,playerflag(a0)
	move.b	#2,cddat(a0)
	move.b	#32,mstno(a0)
	rts
?jump:
	bsr.w	autoframechk

	tst.w	autotimer
	bne.w	?end			;now player controle
	tst.b	playerflag(a0)
	bmi.w	?end

	tst.w	falltimer(a0)
	beq.b	?jump30
	tst.w	mspeed(a0)
	bne.b	?jump30
	move.w	#auto_dash,automode
?jump30:
	lea	playposiwk,a1
	move.w	#$10,d1
	lsl.b	#2,d1
	addq.b	#4,d1
	move.w	plposiwkadr,d0
	sub.b	d1,d0
	move.w	(a1,d0.w),d2		;playerwk xposi
	move.w	2(a1,d0.w),d3		;playerwk yposi
	lea	playmovewk,a1
	move.w	(a1,d0.w),d1
	move.b	2(a1,d0.w),d4		;playerwk cddat
	move.w	d1,d0
*	andi.w	#$0f00,d0
*	beq.b	?xcheck
*200-180=80
?xcheck:
	btst.b	#cd_push,cddat(a0)
	beq.b	?xcheck2
	btst.l	#cd_push,d4
	beq.w	?up1
?xcheck2:
	sub.w	xposi(a0),d2
	beq.b	?stop
	bpl.b	?left
?right:
	neg.w	d2
	cmpi.w	#$10,d2
	bcs.b	?right2
	andi.w	#$f3f3,d1
	ori.w	#$0404,d1		;left lever
?right2:
	tst.w	mspeed(a0)
	beq.b	?jump4
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump4
	subq.w	#1,xposi(a0)
	bra.b	?jump4
?left:
	cmpi.w	#$10,d2
	bcs.b	?left2
	andi.w	#$f3f3,d1
	ori.w	#$0808,d1		;right lever
?left2:
	tst.w	mspeed(a0)
	beq.b	?jump4
	btst.b	#cd_left,cddat(a0)
	bne.b	?jump4
	addq.w	#1,xposi(a0)
	bra.b	?jump4
?stop:
	bclr.b	#cd_right,cddat(a0)
	move.b	d4,d0
	andi.b	#1,d0
	beq.b	?jump4
	bset.b	#cd_right,cddat(a0)
?jump4:
	tst.b	autojump
	beq.b	?ycheck
	ori.w	#$7000,d1		;jump button
	btst.b	#cd_jump,cddat(a0)
	bne.b	?up2
	move.b	#0,autojump
?ycheck:
	move.w	gametimer+0,d0
	andi.w	#$0ff,d0
	beq.b	?up0
	cmpi.w	#$40,d2
	bcc.b	?jump9
?up0:
	sub.w	yposi(a0),d3
	beq.b	?jump9
	bpl.b	?down
?up:
	neg.w	d3
	cmpi.w	#$20,d3
	bcs.b	?up2
?up1:
	move.b	gametimer+1,d0
	andi.b	#$3f,d0
	bne.b	?up2
	cmpi.b	#08,mstno(a0)
	beq.b	?up2
	ori.w	#$7070,d1		;jump button
	move.b	#1,autojump
?up2:
?down:

?jump9:
	move.w	d1,swdatafox
	rts
?end:
	tst.w	autotimer
	beq.b	?end2
	subq.w	#1,autotimer
?end2:
	rts

autoset:
	move.w	#0,autotimer
	move.w	#0,autotimer2
	move.w	#auto_wait,automode
	move.b	#$81,playerflag(a0)
	move.b	#2,cddat(a0)
	move.w	#$4000,xposi(a0)
	move.w	#0,yposi(a0)
	move.b	#32,mstno(a0)
	rts
autoframechk:
	tst.b	actflg(a0)
	bmi.b	?jump2
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	moveq	#0,d0
	move.b	rideactwkno(a0),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a3
	move.b	autoactno,d0
	cmp.b	(a3),d0
	bne.b	?jump1
?jump:
	addq.w	#1,autotimer2
	cmpi.w	#5*60,autotimer2
	bcs.b	?jump3
?jump1:
	bra.w	autoset
?jump2:
	move.w	#0,autotimer2
?jump3:
	moveq	#0,d0
	move.b	rideactwkno(a0),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a3
	move.b	(a3),autoactno
	rts
autodash:
	bsr.w	autoframechk
	tst.w	autotimer
	bne.w	?end			;now player controle
	tst.w	falltimer(a0)
	bne.b	?end
	tst.b	dashmode(a0)
	bne.b	?jump
	tst.w	mspeed(a0)
	bne.b	?end

	bclr.b	#cd_left,cddat(a0)
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcs.b	?jump000
	bset.b	#cd_right,cddat(a0)
?jump000:
	move.w	#$0202,swdatafox
	move.b	gametimer+1,d0
	andi.b	#$7f,d0
	beq.b	?jump1
	cmpi.b	#08,mstno(a0)
	bne.b	?end
	move.w	#$7272,swdatafox
	rts
?jump:
	move.w	#$0202,swdatafox
	move.b	gametimer+1,d0
	andi.b	#$7f,d0
	bne.b	?jump2
?jump1:
	move.w	#$0000,swdatafox
	move.w	#auto_move,automode
	rts
?jump2:
	andi.b	#$1f,d0
	bne.b	?end
	ori.w	#$7070,swdatafox
?end:
	rts

*	move.w	playerwk+xposi,d0
*	sub.w	xposi(a0),d0
*	bpl.b	?jump0
*	neg.w	d0
*?jump0:
*	cmpi.w	#$c0,d0
*	bcs.b	?jump2
*	move.w	#auto_wait,automode
*	nop

*	move.b	swdatafox,d0
*	cmpi.b	#$70,d0
*	bne.b	?jump
*	move.w	playerwk+xposi,xposi(a0)
*	move.w	playerwk+yposi,yposi(a0)

*	move.w	(a5),d1			;scrollwait,d1
*	beq.b	?jump2
*	subi.w	#$100,d1
*	move.w	d1,(a5)			;scrollwait
*	moveq	#0,d1
*	move.b	(a5),d1			;scrollwait,d1

*------------------------------------------------------------------------------
playposiwkset2:
*	cmpi.w	#2,playermode
*	beq.w	playposiwkset

	move.w	plposiwkadr2,d0
	lea	playposiwk2,a1
	lea	(a1,d0.w),a1
	move.w	xposi(a0),(a1)+
	move.w	yposi(a0),(a1)+
	addq.b	#4,plposiwkadr2+1
	rts
*------------------------------------------------------------------------------
plwaterchk2:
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
	move.b	#plawa_act,actwk83
	move.b	#$81,actwk83+userflag
	move.l	a0,actwk83+$3c
	move.w	#plmaxspd/2,pl2maxspdwk
	move.w	#pladdspd/2,pl2addspdwk
	move.w	#plretspd/2,pl2retspdwk
	asr.w	xspeed(a0)
	asr.w	yspeed(a0)
	asr.w	yspeed(a0)
	beq.b	?end
	move.w	#$100,actwk85+mstno
	move.w	#$aa,d0			*water se
	jmp	soundset
?jump2:
	bclr.b	#cd_water,cddat(a0)
	beq.b	?end
	movea.l	a0,a1
	bsr.w	plairset
	move.w	#plmaxspd,pl2maxspdwk
	move.w	#pladdspd,pl2addspdwk
	move.w	#plretspd,pl2retspdwk
	cmpi.b	#word*2,r_no0(a0)
	beq.b	?jump3
	asl.w	yspeed(a0)
?jump3:
	tst.w	yspeed(a0)
	beq.w	?end
	move.w	#$100,actwk85+mstno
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
play20walk:
	bsr.w	dashchk			* dash check
	bsr.w	jumpchk			* jump check
	bsr.w	keispd			* keisya speed set
	bsr.w	levermove
	bsr.w	ballchk			* ball check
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
*プレイヤーのジャンプ
play20jump:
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
	move.w	pl2maxspdwk,d6
	move.w	pl2addspdwk,d5
	move.w	pl2retspdwk,d4
	;
	tst.b	mizuflag(a0)
	bmi.w	?jump7
	tst.w	falltimer(a0)
	bne.w	?jump4
	btst.b	#2,swdatafox		; left lever
	beq.b	?jump
	bsr.w	plwalk_l
?jump:
	btst.b	#3,swdatafox		; right lever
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
	jsr	plycol_d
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
	btst.b	#0,swdatafox		; up lever
	beq.b	?jump3
	move.b	#07,mstno(a0)
*	btst.b	#0,swdatafox+1
*	beq.b	?jump21
*	move.w	#0,levertimer2
*?jump21:
	addq.w	#1,levertimer2
	cmpi.w	#2*60,levertimer2
	bcs.b	?jump41
	move.w	#2*60,levertimer2
	cmpi.w	#$c8,sc2a_vline
	beq.b	?jump6
	addq.w	#2,sc2a_vline
	bra.b	?jump6
?jump3:
	btst.b	#1,swdatafox		; down lever
	beq.b	?jump4
	move.b	#08,mstno(a0)
*	btst.b	#1,swdatafox+1
*	beq.b	?jump31
*	move.w	#0,levertimer2
*?jump31:
	addq.w	#1,levertimer2
	cmpi.w	#2*60,levertimer2
	bcs.b	?jump41
	move.w	#2*60,levertimer2
	cmpi.w	#$08,sc2a_vline
	beq.b	?jump6
	subq.w	#2,sc2a_vline
	bra.b	?jump6
?jump4:
	move.w	#0,levertimer2
?jump41:
	cmpi.w	#$60,sc2a_vline
	beq.b	?jump6
	bcc.b	?jump5
	addq.w	#4,sc2a_vline
?jump5:
	subq.w	#2,sc2a_vline
?jump6:
	move.b	swdatafox,d0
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
	move.b	#word*3,actwk85+r_no0
	move.b	#21,actwk85+patno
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
	move.b	#word*3,actwk85+r_no0
	move.b	#21,actwk85+patno
?end:
	rts

*------------------------------------------------------------------------------
*ボールが歩き状態のレバーのチェック
balllmove:
	move.w	pl2maxspdwk,d6
	asl.w	#1,d6
	move.w	pl2addspdwk,d5
	asr.w	#1,d5
	move.w	pl2retspdwk,d4
	asr.w	#2,d4
	;
	tst.b	mizuflag(a0)
	bmi.w	?jump7
	tst.w	falltimer(a0)
	bne.b	?jump2
	btst.b	#2,swdatafox		; left lever
	beq.b	?jump
	bsr.w	ballwalk_l
?jump:
	btst.b	#3,swdatafox		; right lever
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
	move.b	#15,sprvs(a0)
	move.b	#09,sprhs(a0)
	move.b	#05,mstno(a0)
	subq.w	#15-14,yposi(a0)
	bra.b	?jump7
?jump6:
	move.w	#$400,mspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump7
	neg.w	mspeed(a0)
?jump7:
	cmpi.w	#$60,sc2a_vline
	beq.b	?jump72
	bcc.b	?jump71
	addq.w	#4,sc2a_vline
?jump71:
	subq.w	#2,sc2a_vline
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
	move.w	pl2maxspdwk,d6
	move.w	pl2addspdwk,d5
	asl.w	#1,d5
	;
	btst.b	#cd_ballj,cddat(a0)
	bne.b	jumpmove2
	move.w	xspeed(a0),d0
	btst.b	#2,swdatafox		; left lever
	beq.b	?jump2
	bset.b	#cd_left,cddat(a0)
	sub.w	d5,d0			*	subi.w	#pladdspd2,d0
	move.w	d6,d1
	neg.w	d1
	cmp.w	d1,d0			*	cmpi.w	#-plmaxspd,d0
	bgt.b	?jump2
	move.w	d1,d0			*	move.w	#-plmaxspd,d0
?jump2:
	btst.b	#3,swdatafox		; right lever
	beq.b	?jump4
	bclr.b	#cd_right,cddat(a0)
	add.w	d5,d0			*	addi.w	#pladdspd2,d0
	cmp.w	d6,d0			*	cmpi.w	#plmaxspd,d0
	blt.b	?jump4
	move.w	d6,d0			*	move.w	#plmaxspd,d0
?jump4:
	move.w	d0,xspeed(a0)
jumpmove2:
	cmpi.w	#$60,sc2a_vline
	beq.b	?jump6
	bcc.b	?jump5
	addq.w	#4,sc2a_vline
?jump5:
	subq.w	#2,sc2a_vline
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
*------------------------------------------------------------------------------
*スクロールのリミットチェック
limitchk:
	move.l	xposi(a0),d1
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d1
	swap	d1
	move.w	scralim2_left,d0
	addi.w	#$10,d0
	cmp.w	d1,d0
	bhi.b	?jump2
	move.w	scralim2_right,d0
	addi.w	#$128,d0
	tst.b	bossstart
	bne.b	?jump0
	addi.w	#$40,d0
?jump0:
	cmp.w	d1,d0
	bls.b	?jump
?jump3:
	move.w	scralim2_down,d0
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
*	btst.b	#cd_ballj,cddat(a0)
*	bne.b	?end
	move.w	mspeed(a0),d0
	bpl.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#$0080,d0
	bcs.b	?end
	move.b	swdatafox+0,d0
	andi.b	#$c,d0			; left & right lecer check
	bne.b	?end
	btst.b	#1,swdatafox+0		; down lever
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
	addq.w	#15-14,yposi(a0)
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
	move.b	swdatafox+1,d0
	andi.b	#$70,d0			; a or b or c button check
	beq.w	?end
	moveq	#0,d0
	move.b	direc(a0),d0
	addi.b	#$80,d0
	bsr.w	dircolj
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
*	move.b	#15,sprvs(a0)
*	move.b	#09,sprhs(a0)
*	subq.w	#15-14,yposi(a0)
*	move.b	#0,mstno(a0)
*	rts
	move.b	#15,sprvs(a0)
	move.b	#09,sprhs(a0)
*	tst.b	actwk17
*	bne.b	?jump3
	btst.b	#cd_ball,cddat(a0)
	bne.b	?jump
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.b	#2,mstno(a0)
	bset.b	#cd_ball,cddat(a0)
	addq.w	#15-14,yposi(a0)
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
	move.b	swdatafox+0,d0
	andi.b	#$70,d0			; a or b or c button check
	bne.b	?end
*	move.w	#-$0400,yspeed(a0)
	move.w	d1,yspeed(a0)
?end:
	rts
?jump:
	tst.b	ballmode(a0)
	bne.b	?end2
	cmpi.w	#-$0fc0,yspeed(a0)
	bge.b	?end2
	move.w	#-$0fc0,yspeed(a0)
?end2:
	rts
;------------------------------------------------------------------------------
dashchk:
	tst.b	dashmode(a0)
	bne.b	dashchk2
	cmpi.b	#08,mstno(a0)
	bne.b	?end
	move.b	swdatafox+1,d0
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
	move.b	#2,actwk85+mstno
?jump:
	bsr.w	limitchk
	bsr.w	fcol
?end:
	rts
dashchk2:
	move.b	swdatafox+0,d0
*	andi.b	#$70,d0
	btst	#1,d0	;@@@	btst.b	#1,d0
	bne.b	?jump

	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	move.b	#2,mstno(a0)
	addq.w	#15-14,yposi(a0)

	move.b	#0,dashmode(a0)
*	move.w	#$2000,scrollwait2
	moveq	#0,d0
	move.b	dashtimer(a0),d0
	add.w	d0,d0
*	move.w	#$900,mspeed(a0)
	move.w	?tbl(pc,d0.w),mspeed(a0)
	move.w	mspeed(a0),d0
	subi.w	#$800,d0
	add.w	d0,d0
	andi.w	#$1f00,d0
	neg.w	d0
	addi.w	#$2000,d0
	move.w	d0,scrollwait2
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	neg.w	mspeed(a0)
?jump0:
	bset.b	#cd_ball,cddat(a0)
	move.b	#0,actwk85+mstno
	move.w	#$bc,d0
	jsr	soundset
	bra.b	?end
?tbl:
	dc.w	$800,$880,$900,$980,$a00,$a80,$b00,$b80,$c00
?jump:
	tst.w	dashtimer(a0)
	beq.b	?jump2
	move.w	dashtimer(a0),d0
	lsr.w	#5,d0
	sub.w	d0,dashtimer(a0)
	bcc.b	?jump2
	move.w	#0,dashtimer(a0)
?jump2:
	move.b	swdatafox+1,d0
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
	cmpi.w	#$60,sc2a_vline
	beq.b	?jump72
	bcc.b	?jump71
	addq.w	#4,sc2a_vline
?jump71:
	subq.w	#2,sc2a_vline
?jump72:
	bsr.w	limitchk
	bsr.w	fcol
	rts
;------------------------------------------------------------------------------
*傾斜スピードのセット
keispd:
*	move.b	swdatafox,d0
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
	bsr.w	jumpcolsub2b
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
	bsr.w	jumpcolsub2b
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
	bsr.w	jumpcolsub2b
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
	bsr.w	jumpcolsub2b
*	move.b	#0,mstno(a0)
	move.w	#0,yspeed(a0)
	move.w	xspeed(a0),mspeed(a0)
?jump4:
	rts

jumpcolsub2b:
	tst.b	ballmode(a0)
	bne.b	jumpcolsub2b2
	move.b	#0,mstno(a0)
jumpcolsub2:
	btst.b	#cd_ball,cddat(a0)
	beq.b	?jump
	bclr.b	#cd_ball,cddat(a0)
	move.b	#15,sprvs(a0)
	move.b	#09,sprhs(a0)
	move.b	#0,mstno(a0)
	subq.w	#15-14,yposi(a0)
?jump:
*	move.w	#0,falltimer(a0)	*3/12 naka
jumpcolsub2b2:
	bclr.b	#cd_walk,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_ballj,cddat(a0)
	move.b	#0,jumpflag(a0)
	move.w	#0,emyscorecnt
	move.b	#0,direc+1(a0)
	move.b	#0,sloopflag(a0)
	move.b	#0,direccnt(a0)
	move.w	#0,levertimer2
	cmpi.b	#20,mstno(a0)		*hang pattern
	bne.b	?end
	move.b	#0,mstno(a0)
?end:
	rts

;------------------------------------------------------------------------------
play20damage:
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
	bsr.w	playposiwkset2
	bsr.w	foxpatchg
	bsr.w	foxwrt
	jmp	actionsub
?sub:
	move.w	scralim2_down,d0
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
	move.b	#0,mstno(a0)
	move.b	#word,r_no0(a0)
	move.w	#2*60,nocolitimer(a0)
	move.b	#0,dashmode(a0)
?end:
	rts
*------------------------------------------------------------------------------
play20die:
*	tst.w	dietimer(a0)
*	beq.b	?jump2
*	subq.w	#1,dietimer(a0)
*	bne.b	?jump3
*?jump2:
	bsr.w	?sub
	jsr	speedset
	bsr.w	playposiwkset2
?jump3:
	bsr.w	foxpatchg
	bsr.w	foxwrt
	jmp	actionsub
?sub:
	cmpi.w	#2,playermode
	beq.w	play00diesub

	move.b	#1,scrollstop2
	move.b	#0,dashmode(a0)
	move.w	scralim2_down,d0
	addi.w	#$00e0+$20,d0
	cmp.w	yposi(a0),d0
	bge.w	?end

	move.b	#word*1,r_no0(a0)
	tst.w	dualmode		; dual mode check
	bne.b	?jumpd
	bra.w	autoset
?jumpd:
*	move.w	#-$38,yspeed(a0)
	addq.b	#1,pl2_suu_f
	subq.b	#1,pl2_suu
	bne.b	?jump
	move.w	#0,dietimer(a0)
	move.b	#gameover_act,actwk02
	move.b	#gameover_act,actwk03
	move.b	#1,actwk03+patno
	move.w	a0,actwk02+$3e
	clr.b	pl2timeover_f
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
	beq.b	?jump00
	tst.b	pl2timeover_f
	beq.b	?jump5
	move.w	#0,dietimer(a0)
	clr.b	pltime_f
	clr.b	pl2time_f
	move.b	#word*4,r_no0(a0)
	rts
?jump00:
	tst.b	pl2timeover_f
	beq.b	?jump5
	move.w	#0,dietimer(a0)
	move.b	#gameover_act,actwk02
	move.b	#gameover_act,actwk03
	move.b	#2,actwk02+patno
	move.b	#3,actwk03+patno
	move.w	a0,actwk02+$3e
	bra.b	?jump0
?jump5:
	move.b	#0,scrollstop2
	move.b	#word*5,r_no0(a0)
	move.w	pl2xposi_s,xposi(a0)
	move.w	pl2yposi_s,yposi(a0)
	move.w	pl2sproffset_s,sproffset(a0)
	move.w	pl2rideonwk_s,rideonwk(a0)
	clr.w	pl2ring
	clr.b	pl2ring_f2
*	tst.b	pl2flag
*	beq.b	?jump6
*	move.w	pl2ring_s,pl2ring
*	move.b	pl2ring_f2_s,pl2ring_f2
*?jump6:
	move.b	#$00,playerflag(a0)
	move.b	#05,mstno(a0)
	move.w	#$0000,xspeed(a0)
	move.w	#$0000,yspeed(a0)
	move.w	#$0000,mspeed(a0)
	move.b	#2,cddat(a0)
	move.w	#0,falltimer(a0)
?end:
	rts

*------------------------------------------------------------------------------
play20erase:
	tst.w	dietimer(a0)
	beq.b	?end
	subq.w	#1,dietimer(a0)
	bne.b	?end
	move.w	#1,gameflag
?end:
	rts
;------------------------------------------------------------------------------
play20finchk:
	tst.w	sc2a_hz
	bne.b	?jump
	tst.w	sc2a_vz
	bne.b	?jump
	move.b	#word*1,r_no0(a0)
?jump:
	bsr.w	foxpatchg
	bsr.w	foxwrt
	jmp	actionsub
*------------------------------------------------------------------------------
*プレイヤーパターンチェンジ
foxpatchg:
	lea	foxchg,a1
foxpatchg1:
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
	bmi.b	foxrunchg	*走りパターン 高速走りパターン 回転パターン
	move.b	cddat(a0),d1		*現在のプレイヤーの方向は？
	andi.b	#1,d1			*　（右向きか左向きか）
	andi.b	#$fc,actflg(a0)
	or.b	d1,actflg(a0)
	subq.b	#1,pattim(a0)
	bpl.b	foxpatchgend
	move.b	d0,pattim(a0)
foxpatchg2:
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	1(a1,d1.w),d0
	cmpi.b	#$f0,d0
	bcc.b	foxpatchgsub
foxpatchgsubend:
	move.b	d0,patno(a0)
	addq.b	#1,patcnt(a0)
foxpatchgend:
	rts
foxpatchgsub:
	addq.b	#1,d0
	bne.b	?sub2
;-1
	move.b	#0,patcnt(a0)
	move.b	1(a1),d0
	bra.b	foxpatchgsubend
?sub2:
	addq.b	#1,d0
	bne.b	?sub3
;-2
	move.b	2(a1,d1.w),d0
	sub.b	d0,patcnt(a0)
	sub.b	d0,d1
	move.b	1(a1,d1.w),d0
	bra.b	foxpatchgsubend
?sub3:
	addq.b	#1,d0
	bne.b	?sub4
;-3
	move.b	2(a1,d1.w),mstno(a0)
?sub4:
	rts

;------------------------------------------------------------------------------
foxrunchg:
	subq.b	#1,pattim(a0)
	bpl.b	foxpatchgend
	addq.b	#1,d0
	bne.w	foxrunchg2
	moveq	#0,d0
	move.b	direc+1(a0),d0
	bne.w	foxrunchg1
	moveq	#0,d1
	move.b	direc(a0),d0
	bmi.b	?jump
	beq.b	?jump
	subq.b	#1,d0
?jump:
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
	bne.w	foxrunchg3
	lsr.b	#5-1,d0
	andi.b	#3*2,d0
*f0 10 30 50 70 90 b0 d0
*00 20 40 60 80 a0 c0 e0
*00 02 04 06 08 0a 0c 0e

*00 02 04 06 00 02 04 06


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
	move.b	d0,d3
	add.b	d3,d3
	add.b	d3,d3
	lea	foxchg00,a1		*高速走りパターン
	cmpi.w	#$0600,d2
	bcs.b	?jump5
	lea	foxchg01,a1		*走りパターン

	move.b	d0,d1
	lsr.b	#1,d1
	add.b	d1,d0
	add.b	d0,d0
	move.b	d0,d3

	cmpi.w	#$0700,d2
	bcs.b	?jump5
	lea	foxchg31,a1
?jump5:
	*
	neg.w	d2
	addi.w	#$0800,d2
	bpl.b	?jump7
	moveq	#0,d2
?jump7:
	lsr.w	#8,d2
	move.b	d2,pattim(a0)
	bsr.w	foxpatchg2
	add.b	d3,patno(a0)
?end:
	rts
foxrunchg1:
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
	addi.b	#117,d0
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
	addi.b	#117,d0
	move.b	d0,patno(a0)
	move.b	#0,pattim(a0)
	rts

foxrunchg2:
	addq.b	#1,d0
	bne.b	foxrunchg4
*回転パターン		LR		46 47 48 49 50		２
*			LR		46 47 50 48 49 50	３
	move.w	mspeed(a0),d2
	bpl.b	?jump
	neg.w	d2
?jump:
	lea	foxchg03,a1		*高速回転パターン
	cmpi.w	#$0600,d2
	bcc.b	?jump2
	lea	foxchg02,a1		*回転パターン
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
	bra.w	foxpatchg2

foxrunchg3:
*	addq.b	#1,d0
*	bne.b	foxrunchg4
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
	lea	foxchg04,a1		*押し歩きパターン
	move.b	cddat(a0),d1		*現在のプレイヤーの方向は？
	andi.b	#1,d1			*　（右向きか左向きか）
	andi.b	#$fc,actflg(a0)
	or.b	d1,actflg(a0)
	bra.w	foxpatchg2

foxrunchg4:
*fox tail only
	move.w	xspeed(a2),d1
	move.w	yspeed(a2),d2
	jsr	atan
*	move.b	d0,debugwork+0

	moveq	#0,d1
*	move.b	direc(a0),d0
	move.b	cddat(a0),d2
	andi.b	#1,d2
	bne.b	?jump2
	not.b	d0
	bra.b	?jump1
?jump2:
	addi.b	#$80,d0
?jump1:
	addi.b	#$10,d0
	bpl.b	?jump3
	moveq	#3,d1
?jump3:
*	move.b	d0,debugwork+1
	andi.b	#$fc,actflg(a0)
	eor.b	d1,d2
	or.b	d2,actflg(a0)
*	move.b	d2,debugwork+2

	lsr.b	#5-2,d0
	andi.b	#3*4,d0
	move.b	d0,d3
*	move.b	d0,debugwork+3

	lea	tachg03,a1
	move.b	#4-1,pattim(a0)
	bsr.w	foxpatchg2
	add.b	d3,patno(a0)
?end:
	rts
;------------------------------------------------------------------------------
*1312551355152213551355135513551655135513666135551655513555135555  by M.Yumie
foxchg:
	dc.w	foxchg00-foxchg,foxchg01-foxchg,foxchg02-foxchg,foxchg03-foxchg
	dc.w	foxchg04-foxchg,foxchg05-foxchg,foxchg06-foxchg,foxchg07-foxchg
	dc.w	foxchg08-foxchg,foxchg09-foxchg,foxchg10-foxchg,foxchg11-foxchg
	dc.w	foxchg12-foxchg,foxchg13-foxchg,foxchg14-foxchg,foxchg15-foxchg
	dc.w	foxchg16-foxchg,foxchg17-foxchg,foxchg18-foxchg,foxchg19-foxchg
	dc.w	foxchg20-foxchg,foxchg21-foxchg,foxchg22-foxchg,foxchg23-foxchg
	dc.w	foxchg24-foxchg,foxchg25-foxchg,foxchg26-foxchg,foxchg27-foxchg
	dc.w	foxchg28-foxchg,foxchg29-foxchg,foxchg30-foxchg,foxchg31-foxchg
	dc.w	foxchg32-foxchg

*RUN PATTERN		UDLR 0ﾟ		06 07 08 09 10 11	０
foxchg00:	;nomal	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	16,17,18,19,20,21,14,15,-1
*FAST RUN PATTERN	UDLR 0ﾟ		30 31 32 33		１
foxchg01:	;fast	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	46,47,48,49,-1,-1,-1,-1,-1
*ROLL PATTERN		LR		46 47 48 49 50		２
foxchg02:	;ball nomal
	dc.b	02-1	;-2	;timer
	dc.b	72,71,70,-1

*FAST ROLL PATTERN	LR		46 47 50 48 49 50	３
foxchg03:	;ball fast
	dc.b	02-1	;-2	;timer
	dc.b	72,71,70,-1

*PUSH WALK PATTERN	LR		69 70 71 72		４
foxchg04:	;push walk
	dc.b	-3	;timer
	dc.b	99,100,101,102,-1,-1,-1,-1,-1

*STAND PATTERN		LR		01 02 03 04		５
foxchg05:	;stop
	dc.b	08-1	;timer
	dc.b	01,01,01,01,01,01,01,01,01,01
	dc.b	03,02,01,01,01,01,01,01,01,01
	dc.b	03,02,01,01,01,01,01,01,01,01
	dc.b	01,05,05,05,05,05,05,05,05,05
	dc.b	05,05,05,05,05,05,05,06,07,08
	dc.b	07,08,07,08,07,08,07,08,06,-2,28

*BARANS PATTERN		LR		58 59			６
foxchg06:	;barans
	dc.b	10-1	;timer
	dc.b	105,105,106,106
	dc.b	105,105,106,106
	dc.b	105,105,106,106
	dc.b	105,105,106,106
	dc.b	105,105,106,106
	dc.b	105,106,-1
*LOOK UP PATTERN	LR		05			７
foxchg07:	;look up
	dc.b	64-1	;timer
	dc.b	04,-1
*SIT DOWN PATTERN	LR		57			８
foxchg08:	;sit down
	dc.b	64-1	;timer
	dc.b	91,-1

*SPIN PATTERN
foxchg09:	;spin
	dc.b	01-1	;timer
	dc.b	96,97,98,-1
*KABE DAMAGE
foxchg10:	;kabe damage
	dc.b	64-1	;timer
	dc.b	130,-1
*KABE DAMAGE
foxchg11:	;kabe damage
	dc.b	08-1	;timer
	dc.b	08,08,09,-3,05
*KABE DAMAGE
foxchg12:	;kabe damage
	dc.b	08-1	;timer
	dc.b	09,-3,05
*STOP PATTERN		LR		55 56			１３
foxchg13:	;move stop
	dc.b	08-1	;timer
	dc.b	103,104,103,104,-3,00

*FLY FALL PATTERN	LR		60 63			１４
foxchg14:	;fly fall
	dc.b	10-1	;timer
	dc.b	110,115,-1
*FLY FALL PATTERN	LR		60 61 83 62 84		１５
foxchg15:	;fly fall
	dc.b	10-1	;timer
	dc.b	110,111,112,113,114,-1
*SPRING JUMP PATTERN	LR		64			１６
foxchg16:	;spring jump
	dc.b	04-1	;timer
	dc.b	89,90,89,90,89,90,89,90,89,90,89,90,-3,00

*TUKAMARU PATTERN	LR		65 66			１７
foxchg17:	;tukamu
	dc.b	06-1	;timer
	dc.b	108,109,-1
*ITEM GET PATTERN	LR		67 67+A 67+B		１８
foxchg18:	;item get
	dc.b	16-1	;timer
	dc.b	01,02,03,-2,01
*ZONE CLEAR PATTERN	LR		67 68			１９
foxchg19:	;zone clear
	dc.b	16-1	;timer
	dc.b	01,02,-2,01
*HANG PATTERN		LR		73			２０
foxchg20:	;sukebo
	dc.b	20-1	;timer
	dc.b	133,134,-1
*IKI WO SUU PATTERN	LR		74			２１
foxchg21:	;iki wo suu
	dc.b	12-1	;timer
	dc.b	116,116,18,19,-3,00
*	dc.b	64-1	;timer
*	dc.b	74,-1
*FIRE DAMAGE PATTERN	LR		75 78 79 80 81 82	２２
foxchg22:	;fire damage
	dc.b	32	;timer
	dc.b	93,-1
*WATER DAMAGE PATTERN	LR		76 78 79 80 81 82	２３
foxchg23:	;water damage
	dc.b	48-1	;timer
	dc.b	93,-1
*USUALLY DAMAGE PATTERN	LR		77 78 79 80 81 82	２４
foxchg24:	;nomal damage
	dc.b	03	;timer
	dc.b	93,-1
*DIE PATTERN		LR			78 79 80 81 82		２５
foxchg25:	;damage
	dc.b	03	;timer
	dc.b	93,-1
*DAMAGE PATTERN		LR		85			２６
foxchg26:	;damage
	dc.b	03	;timer
	dc.b	92,-1
*SLIDE PATTERN		LR			85 87			２７
foxchg27:	;suberu
	dc.b	10-1	;timer
	dc.b	107,92,-1
*KIERU PATTERN
foxchg28:	;kieru
	dc.b	120-1	;timer
	dc.b	00,-3,00
*FLY FALL PATTERN	LR		60 61 83 62 84		１５
foxchg29:	;fly fall
	dc.b	04-1	;timer
	dc.b	01,02,03,04,05,06,07,08,-1
*CONTINUE PATTERN
foxchg30:	;continue
	dc.b	04-1	;timer
	dc.b	01,02,03,04,05,06,07,08,-1
*FAST RUN PATTERN	UDLR 0ﾟ		30 31 32 33		１
foxchg31:	;fast	0ﾟ 45ﾟ 90ﾟ 135ﾟ
	dc.b	-1	;timer
	dc.b	50,51,-1,-1,-1,-1,-1,-1,-1
*FLY PATTERN
foxchg32:	;fly
	dc.b	02-1	;timer
	dc.b	94,95,-1

*	dc.b	16	;timer
*	dc.b	01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17,18,19,20
*	dc.b	21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40
*	dc.b	41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60
*	dc.b	61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80
*	dc.b	81,82,-1
;;;	even
;------------------------------------------------------------------------------
tailwrt:
	moveq	#0,d0
	move.b	patno(a0),d0
	cmp.b	tailpatno,d0
	beq.b	foxwrtend
	move.b	d0,tailpatno
	lea	foxwrtpat,a2
	add.w	d0,d0
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d5		;read counter
	subq.w	#1,d5
	bmi.b	foxwrtend
	move.w	#$7b0*$20,d4
	bra.b	foxwrt2
foxwrt:
	moveq	#0,d0
	move.b	patno(a0),d0
foxwrtsub:
	cmp.b	foxpatno,d0
	beq.b	foxwrtend
	move.b	d0,foxpatno
	lea	foxwrtpat,a2
	add.w	d0,d0
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d5		;read counter
	subq.w	#1,d5
	bmi.b	foxwrtend
	move.w	#$7a0*$20,d4
foxwrt2:
?loop:
	moveq	#0,d1
	move.w	(a2)+,d1
	move.w	d1,d3
	lsr.w	#8,d3
	andi.w	#$00f0,d3
	addi.w	#$0010,d3
	andi.w	#$0fff,d1
	lsl.l	#5,d1
	addi.l	#foxcg,d1
	move.w	d4,d2
	add.w	d3,d4
	add.w	d3,d4
	jsr	dmactrset
	dbra	d5,?loop
foxwrtend:
	rts
;------------------------------------------------------------------------------
foxmstno	equ	$30
*actwkadr	equ	$3e
;------------------------------------------------------------------------------
tail:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tail_move_tbl(pc,d0.w),d1
	jmp	tail_move_tbl(pc,d1.w)
tail_move_tbl:
	dc.w	tailinit-tail_move_tbl
	dc.w	tailmove-tail_move_tbl
*------------------------------------------------------------------------------
tailinit:
	addq.b	#word,r_no0(a0)
	move.l	#foxpat,patbase(a0)
	move.w	#$07b0,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#2,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#af_scra,actflg(a0)
*------------------------------------------------------------------------------
tailmove:
	movea.w	actwkadr(a0),a2
	move.b	direc(a2),direc(a0)
	move.b	cddat(a2),cddat(a0)
	move.w	xposi(a2),xposi(a0)
	move.w	yposi(a2),yposi(a0)
	andi.w	#$7fff,sproffset(a0)
	tst.w	sproffset(a2)
	bpl.b	?jump00
	ori.w	#$8000,sproffset(a0)
?jump00:
	moveq	#0,d0
	move.b	mstno(a2),d0
	btst.b	#cd_push,cddat(a2)
	beq.b	?jump0
	moveq	#4,d0
?jump0:
	cmp.b	foxmstno(a0),d0
	beq.b	?jump
	move.b	d0,foxmstno(a0)
	move.b	tailmstnotbl(pc,d0.w),mstno(a0)
?jump:
	lea	tailchg,a1
	bsr.w	foxpatchg1
	bsr.w	tailwrt
	jsr	actionsub
	rts
tailmstnotbl:
	dc.b	00,00,03,03,09
	dc.b	01,00,02,01,07
	dc.b	00,00,00,08,00
	dc.b	00,00,00,00,00
	dc.b	10,00,00,00,00
	dc.b	00,00,00,00,00
	dc.b	00,00,00
;;;	even
;------------------------------------------------------------------------------
tailchg:
	dc.w	tachg00-tailchg,tachg01-tailchg,tachg02-tailchg,tachg03-tailchg
	dc.w	tachg04-tailchg,tachg05-tailchg,tachg06-tailchg,tachg07-tailchg
	dc.w	tachg08-tailchg,tachg09-tailchg,tachg10-tailchg

tachg00:
	dc.b	32	;timer
	dc.b	00,-1
tachg01:
	dc.b	08-1	;timer
	dc.b	09,10,11,12,13,-1
tachg02:
	dc.b	04-1	;timer
	dc.b	09,10,11,12,13,-3,01
tachg03:
	dc.b	-4	;timer
	dc.b	73,74,75,76,-1
tachg04:
	dc.b	04-1	;timer
	dc.b	77,78,79,80,-1
tachg05:
	dc.b	04-1	;timer
	dc.b	81,82,83,84,-1
tachg06:
	dc.b	04-1	;timer
	dc.b	85,86,87,88,-1
tachg07:
	dc.b	03-1	;timer
	dc.b	129,130,131,132,-1
tachg08:
	dc.b	03-1	;timer
	dc.b	135,136,137,138,-1
tachg09:
	dc.b	10-1	;timer
	dc.b	135,136,137,138,-1
tachg10:
	dc.b	10-1	;timer
	dc.b	129,130,131,132,-1

;------------------------------------------------------------------------------

playdieset_:			;@@@
	jmp	playdieset	;@@@

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
