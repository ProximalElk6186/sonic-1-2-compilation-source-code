;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	scoreup,scoreups,scoreset,scoreinit,contwrt
	xdef	scorepatset,scorepatsetd,scorepatsetd2
	xref	actionsub,ascii,playdieset,bgmset,dualmodesub
	xref	spatsetsub,spatset2sub,dmactrset

;------------------------------------------------------------------------------
scorepatset:
	tst.w	plring
	beq.b	?jump
	moveq	#0,d1
	btst.b	#3,gametimer+1
	bne.b	?jump0
	cmpi.b	#$09,pltime+1
	bne.b	?jump0
	addq.w	#2,d1
?jump0:
	bra.b	?jump2
?jump:
	moveq	#0,d1
	btst.b	#3,gametimer+1
	bne.b	?jump1
	addq.w	#1,d1
	cmpi.b	#$09,pltime+1
	bne.b	?jump1
	addq.w	#2,d1
?jump1:
?jump2:
	move.w	#$0090,d3		;hposi(a0)
	move.w	#$0108,d2		;vposi(a0)
	lea	scorepat,a1		;patbase(a0)
	movea.w	#$06ca+$8000,a3		;sproffset(a0)
*	moveq	#0,d1
*	move.b	scorepatno,d1
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump4
	jsr	spatsetsub	;@@@	bsr.w	spatsetsub
?jump4:
	rts

scorepatsetd:
	tst.w	plring
	beq.b	?jump
	moveq	#0,d1
	btst.b	#3,gametimer+1
	bne.b	?jump0
	cmpi.b	#$09,pltime+1
	bne.b	?jump0
	addq.w	#2,d1
?jump0:
	bra.b	?jump2
?jump:
	moveq	#0,d1
	btst.b	#3,gametimer+1
	bne.b	?jump1
	addq.w	#1,d1
	cmpi.b	#$09,pltime+1
	bne.b	?jump1
	addq.w	#2,d1
?jump1:
?jump2:
	move.w	#$0090,d3		;hposi(a0)
	move.w	#$0108+$80,d2		;vposi(a0)
	lea	scorepatd,a1		;patbase(a0)
	movea.w	#$06ca/2+$8000,a3	;sproffset(a0)
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	jsr	spatset2sub	;@@@	bsr.w	spatset2sub

	move.w	#$00b8,d3		;hposi(a0)
	move.w	#$0088+$80,d2		;vposi(a0)
	movea.w	#$06e2/2+$8000,a3	;sproffset(a0)
	moveq	#0,d7
	move.b	pltime+1,d7
	bsr.w	timepatset1
	bsr.w	coronpatset
	moveq	#0,d7
	move.b	pltime+2,d7
	bsr.w	timepatset

	move.w	#$00c0,d3		;hposi(a0)
	move.w	#$0098+$80,d2		;vposi(a0)
	movea.w	#$06e2/2+$8000,a3	;sproffset(a0)
	moveq	#0,d7
	move.w	plring,d7
	bsr.w	sringpatset

	tst.b	pl2time_f
	bne.b	?jump3
	tst.b	pltime_f
	beq.b	?jump3
	move.w	#$0110,d3		;hposi(a0)
	move.w	#$0138+$80,d2		;vposi(a0)
	movea.w	#$06e2/2+$8000,a3	;sproffset(a0)
	moveq	#0,d7
	move.b	vstime,d7
	bsr.w	timepatset
?jump3:
	moveq	#4,d1
	move.w	#$0090,d3		;hposi(a0)
	move.w	#$0108+$80,d2		;vposi(a0)
	lea	scorepatd,a1		;patbase(a0)
	movea.w	#$06ca/2+$8000,a3	;sproffset(a0)
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	jsr	spatset2sub	;@@@	bsr.w	spatset2sub
	moveq	#0,d4
	rts

timepatset1:
	lea	subtbl1,a4
	moveq	#1-1,d6
	bra.b	timepatset0
timepatset:
	lea	subtbl2,a4
	moveq	#2-1,d6
timepatset0:
?loop:
	moveq	#0,d1
	move.l	(a4)+,d4
?jump2:
	sub.l	d4,d7
	bcs.b	?jump3
	addq.w	#1,d1
	bra.b	?jump2
?jump3:
	add.l	d4,d7

	lea	scorenopat,a1		;patbase(a0)
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	jsr	spatset2sub	;@@@	bsr.w	spatset2sub
	addq.w	#8,d3
	dbra	d6,?loop
	rts
coronpatset:
	moveq	#$0a,d1
	lea	scorenopat,a1		;patbase(a0)
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	jsr	spatset2sub	;@@@	bsr.w	spatset2sub
	addq.w	#8,d3
	rts

sringpatset:
	lea	subtbl3,a4
	moveq	#3-1,d6
?loop:
	moveq	#0,d1
	move.l	(a4)+,d4
?jump2:
	sub.l	d4,d7
	bcs.b	?jump3
	addq.w	#1,d1
	bra.b	?jump2
?jump3:
	add.l	d4,d7
	tst.w	d6
	beq.b	?jump5
	tst.w	d1
	beq.b	?jump4
	bset.l	#31,d6
?jump4:
	tst.l	d6
	bpl.b	?jump6
?jump5:
	lea	scorenopat,a1		;patbase(a0)
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	jsr	spatset2sub	;@@@	bsr.w	spatset2sub
?jump6:
	addq.w	#8,d3
	dbra	d6,?loop
	rts

scorepatsetd2:
	tst.w	pl2ring
	beq.b	?jump
	moveq	#0,d1
	btst.b	#3,gametimer+1
	bne.b	?jump0
	cmpi.b	#$09,pl2time+1
	bne.b	?jump0
	addq.w	#2,d1
?jump0:
	bra.b	?jump2
?jump:
	moveq	#0,d1
	btst.b	#3,gametimer+1
	bne.b	?jump1
	addq.w	#1,d1
	cmpi.b	#$09,pl2time+1
	bne.b	?jump1
	addq.w	#2,d1
?jump1:
?jump2:
	move.w	#$0090,d3		;hposi(a0)
	move.w	#$0108+$80+$e0,d2	;vposi(a0)
	lea	scorepatd,a1		;patbase(a0)
	movea.w	#$06ca/2+$8000,a3	;sproffset(a0)
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	jsr	spatset2sub	;@@@	bsr.w	spatset2sub

	move.w	#$00b8,d3		;hposi(a0)
	move.w	#$0088+$80+$e0,d2	;vposi(a0)
	movea.w	#$06e2/2+$8000,a3	;sproffset(a0)
	moveq	#0,d7
	move.b	pl2time+1,d7
	bsr.w	timepatset1
	bsr.w	coronpatset
	moveq	#0,d7
	move.b	pl2time+2,d7
	bsr.w	timepatset

	move.w	#$00c0,d3		;hposi(a0)
	move.w	#$0098+$80+$e0,d2	;vposi(a0)
	movea.w	#$06e2/2+$8000,a3	;sproffset(a0)
	moveq	#0,d7
	move.w	pl2ring,d7
	bsr.w	sringpatset

	tst.b	pltime_f
	bne.b	?jump3
	tst.b	pl2time_f
	beq.b	?jump3
	move.w	#$0110,d3		;hposi(a0)
	move.w	#$0138+$80+$e0,d2	;vposi(a0)
	movea.w	#$06e2/2+$8000,a3	;sproffset(a0)
	moveq	#0,d7
	move.b	vstime,d7
	bsr.w	timepatset
?jump3:
	moveq	#5,d1
	move.w	#$0090,d3		;hposi(a0)
	move.w	#$0108+$80+$e0,d2	;vposi(a0)
	lea	scorepatd,a1		;patbase(a0)
	movea.w	#$0680/2+$8000,a3	;sproffset(a0)
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	jsr	spatset2sub	;@@@	bsr.w	spatset2sub
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
scorepat:
	dc.w	scoresp0-scorepat
	dc.w	scoresp1-scorepat
	dc.w	scoresp2-scorepat
	dc.w	scoresp3-scorepat
scoresp0:
	dc.b	00,$09+1

	spno	$80,$0d,$2000,$00		;scor
	spno	$80,$0d,$2018,$20		;e 00
	spno	$80,$0d,$2020,$40		;0000

	spno	$90,$0d,$2010,$00		;time
	spno	$90,$0d,$2028,$28		;0:00

	spno	$a0,$0d,$2008,$00		;ring
	spno	$a0,$01,$2000,$20		;s
	spno	$a0,$09,$2030,$30		; 000

	spno	$40,$05,$010a,$00		;player
	spno	$40,$0d,$210e,$10		;

scoresp1:
	dc.b	00,$09+1

	spno	$80,$0d,$2000,$00		;scor
	spno	$80,$0d,$2018,$20		;e 00
	spno	$80,$0d,$2020,$40		;0000

	spno	$90,$0d,$2010,$00		;time
	spno	$90,$0d,$2028,$28		;0:00

	spno	$a0,$0d,$0008,$00		;ring
	spno	$a0,$01,$0000,$20		;s
	spno	$a0,$09,$2030,$30		; 000

	spno	$40,$05,$010a,$00		;player
	spno	$40,$0d,$210e,$10		;

scoresp2:
	dc.b	00,$09+1

	spno	$80,$0d,$2000,$00		;scor
	spno	$80,$0d,$2018,$20		;e 00
	spno	$80,$0d,$2020,$40		;0000

	spno	$90,$0d,$0010,$00		;time
	spno	$90,$0d,$2028,$28		;0:00

	spno	$a0,$0d,$2008,$00		;ring
	spno	$a0,$01,$2000,$20		;s
	spno	$a0,$09,$2030,$30		; 000

	spno	$40,$05,$010a,$00		;player
	spno	$40,$0d,$210e,$10		;

scoresp3:
	dc.b	00,$09+1

	spno	$80,$0d,$2000,$00		;scor
	spno	$80,$0d,$2018,$20		;e 00
	spno	$80,$0d,$2020,$40		;0000

	spno	$90,$0d,$0010,$00		;time
	spno	$90,$0d,$2028,$28		;0:00

	spno	$a0,$0d,$0008,$00		;ring
	spno	$a0,$01,$0000,$20		;s
	spno	$a0,$09,$2030,$30		; 000

	spno	$40,$05,$010a,$00		;player
	spno	$40,$0d,$210e,$10		;

;------------------------------------------------------------------------------
scorepatd:
	dc.w	scoresp0d-scorepatd
	dc.w	scoresp1d-scorepatd
	dc.w	scoresp2d-scorepatd
	dc.w	scoresp3d-scorepatd
	dc.w	scoresp4d-scorepatd
	dc.w	scoresp5d-scorepatd
scoresp0d:
	dc.b	$00,$03

	spno	$80,$0d,$2010,$00		;time
	spno	$90,$0d,$2008,$00		;ring
	spno	$90,$01,$2000,$20		;s

scoresp1d:
	dc.b	$00,$03

	spno	$80,$0d,$2010,$00		;time
	spno	$90,$0d,$0008,$00		;ring
	spno	$90,$01,$0000,$20		;s

scoresp2d:
	dc.b	$00,$03

	spno	$80,$0d,$0010,$00		;time
	spno	$90,$0d,$2008,$00		;ring
	spno	$90,$01,$2000,$20		;s

scoresp3d:
	dc.b	$00,$03

	spno	$80,$0d,$0010,$00		;time
	spno	$90,$0d,$0008,$00		;ring
	spno	$90,$01,$0000,$20		;s

scoresp4d:
	dc.b	$00,$02

	spno	$40,$05,$010a,$00		;player (sonic)
	spno	$40,$0d,$210e,$10		;

scoresp5d:
	dc.b	$00,$02

	spno	$40,$05,$001c,$00		;player (miles)
	spno	$40,$0d,$2078,$10		;

;------------------------------------------------------------------------------
scorenopat:
	dc.w	scorenosp0-scorenopat
	dc.w	scorenosp1-scorenopat
	dc.w	scorenosp2-scorenopat
	dc.w	scorenosp3-scorenopat
	dc.w	scorenosp4-scorenopat
	dc.w	scorenosp5-scorenopat
	dc.w	scorenosp6-scorenopat
	dc.w	scorenosp7-scorenopat
	dc.w	scorenosp8-scorenopat
	dc.w	scorenosp9-scorenopat
	dc.w	scorenospc-scorenopat
scorenosp0:
	dc.b	00,$01
	spno	$00,$01,$2000,$00
scorenosp1:
	dc.b	00,$01
	spno	$00,$01,$2002,$00
scorenosp2:
	dc.b	00,$01
	spno	$00,$01,$2004,$00
scorenosp3:
	dc.b	00,$01
	spno	$00,$01,$2006,$00
scorenosp4:
	dc.b	00,$01
	spno	$00,$01,$2008,$00
scorenosp5:
	dc.b	00,$01
	spno	$00,$01,$200a,$00
scorenosp6:
	dc.b	00,$01
	spno	$00,$01,$200c,$00
scorenosp7:
	dc.b	00,$01
	spno	$00,$01,$200e,$00
scorenosp8:
	dc.b	00,$01
	spno	$00,$01,$2010,$00
scorenosp9:
	dc.b	00,$01
	spno	$00,$01,$2012,$00
scorenospc:
	dc.b	00,$01
	spno	$00,$01,$2014,$00

;------------------------------------------------------------------------------
;-------------------------------------------------------
;	score up
;	  set	d0 = up score data
;-------------------------------------------------------

scoreup:
	move.b	#1,plscore_f
	lea	plscore,a3
	add.l	d0,(a3)		;score
	move.l	#999999,d1
	cmp.l	(a3),d1		;score
	bhi.b	?jump
	move.l	d1,(a3)		;score
?jump:
	move.l	(a3),d0		;score
	cmp.l	extrascore,d0
	bcs.b	?jump0
	addi.l	#5000,extrascore
*1up
*	tst.b	mdstatus		; mega drive status (Japan or Us)
*	bmi.b	?jumpus
	addq.b	#1,pl_suu
	addq.b	#1,pl_suu_f
	move.w	#$98,d0
	jmp	bgmset
*?jumpus:
?jump0:
	rts

scoreups:
	tst.w	dualmode		; dual mode check
	beq.b	scoreup
	cmpa.w	#playerwk.and.$ffff,a3	;@@@	cmpa.w	#playerwk,a3
	beq.b	scoreup
scoreup2:
	move.b	#1,pl2score_f
	lea	pl2score,a3
	add.l	d0,(a3)		;score
	move.l	#999999,d1
	cmp.l	(a3),d1		;score
	bhi.b	?jump
	move.l	d1,(a3)		;score
?jump:
	move.l	(a3),d0		;score
	cmp.l	extrascore2,d0
	bcs.b	?jump0
	addi.l	#5000,extrascore2
*1up
*	tst.b	mdstatus		; mega drive status (Japan or Us)
*	bmi.b	?jumpus
	addq.b	#1,pl2_suu
	addq.b	#1,pl2_suu_f
	move.w	#$98,d0
	jmp	bgmset
*?jumpus:
?jump0:
	rts

;-------------------------------------------------------
;	score display	(for interrupt)
;-------------------------------------------------------
scoreset:
	nop
*	rts
	lea	vdp_data,a6
	tst.w	dualmode		; dual mode check
	bne.w	scoresetd
	tst.w	debugflag
	bne.w	scoreset2
	tst.b	plscore_f
	beq.b	?jump
	clr.b	plscore_f
	svreg	$6e4*$20,d0
	move.l	plscore,d1
	bsr.w	scorewrt
?jump:
	tst.b	plring_f
	beq.b	?jump2
	bpl.b	?jump1
	bsr.w	ringinit
?jump1:
	clr.b	plring_f
	svreg	$6fa*$20,d0
	moveq	#0,d1
	move.w	plring,d1
	bsr.w	ringwrt
?jump2:
	tst.b	pltime_f
	beq.b	?jump4
	tst.w	pauseflag
	bne.b	?jump4
	lea	pltime,a1
	cmpi.l	#$00093b3b,(a1)+
	beq.w	?timeover
*	nop
	addq.b	#1,-(a1)
	cmpi.b	#60,(a1)
	bcs.b	?jump4
	move.b	#0,(a1)
	addq.b	#1,-(a1)
	cmpi.b	#60,(a1)
	bcs.b	?jump3
	move.b	#0,(a1)
	addq.b	#1,-(a1)
	cmpi.b	#9,(a1)
	bcs.b	?jump3
	move.b	#9,(a1)
?jump3:
	svreg	$6f2*$20,d0
	moveq	#0,d1
	move.b	pltime+1,d1
	bsr.w	timewrt1
	svreg	$6f6*$20,d0
	moveq	#0,d1
	move.b	pltime+2,d1
	bsr.w	timewrt
?jump4:
	tst.b	pl_suu_f
	beq.b	?jump5
	clr.b	pl_suu_f
	bsr.w	playsuuwrt
?jump5:
;------------------------------------------------------- hamano
	tst.b	bonus_f
	beq.b	?jump6
	clr.b	bonus_f
	svram	$520*$20,d0
	moveq	#0,d1
	move.w	h_tscore,d1
	bsr.w	bonuswrt
	moveq	#0,d1
	move.w	timebonus,d1
	bsr.w	bonuswrt
	moveq	#0,d1
	move.w	ringbonus,d1
	bsr.w	bonuswrt
	moveq	#0,d1
	move.w	p_bonus,d1
	bsr.w	bonuswrt
;-------------------------------------------------------
?jump6:
	rts
?timeover:
	clr.b	pltime_f
	lea	playerwk,a0
	movea.l	a0,a2
	bsr.w	playdieset
	move.b	#1,pltimeover_f
	rts

scoreset2:
*	rts

	bsr.w	posiwrt
	tst.b	plring_f
	beq.b	?jump2
	bpl.b	?jump1
	bsr.w	ringinit
?jump1:
	clr.b	plring_f
	svreg	$6fa*$20,d0
	moveq	#0,d1
	move.w	plring,d1
	bsr.w	ringwrt
?jump2:
	svreg	$6f6*$20,d0
	moveq	#0,d1
	move.b	linkdata,d1
	bsr.w	timewrt
?jump3:
	tst.b	pl_suu_f
	beq.b	?jump4
	clr.b	pl_suu_f
	bsr.w	playsuuwrt
?jump4:
;------------------------------------------------------- hamano
	tst.b	bonus_f
	beq.b	?jump5
	clr.b	bonus_f
	svram	$520*$20,d0
	moveq	#0,d1
	move.w	h_tscore,d1
	bsr.w	bonuswrt
	moveq	#0,d1
	move.w	timebonus,d1
	bsr.w	bonuswrt
	moveq	#0,d1
	move.w	ringbonus,d1
	bsr.w	bonuswrt
	moveq	#0,d1
	move.w	p_bonus,d1
	bsr.w	bonuswrt
;-------------------------------------------------------
?jump5:
	tst.w	pauseflag
	bne.b	?jump6
	lea	pltime,a1
	cmpi.l	#$00093b3b,(a1)+
*	beq.b	?timeover
	nop
	addq.b	#1,-(a1)
	cmpi.b	#60,(a1)
	bcs.b	?jump6
	move.b	#0,(a1)
	addq.b	#1,-(a1)
	cmpi.b	#60,(a1)
	bcs.b	?jump6
	move.b	#0,(a1)
	addq.b	#1,-(a1)
	cmpi.b	#9,(a1)
	bcs.b	?jump6
	move.b	#9,(a1)
?jump6:
	rts

scoresetd:
*	tst.w	debugflag
*	bne.w	scoresetd2

	tst.w	pauseflag
	bne.w	?jump6
	tst.b	pltime_f
	beq.b	?jump2
	lea	pltime,a1
	cmpi.l	#$00093b3b,(a1)+
	beq.w	?timeover
*	nop
	addq.b	#1,-(a1)
	cmpi.b	#60,(a1)
	bcs.b	?jump2
	move.b	#0,(a1)
	addq.b	#1,-(a1)
	cmpi.b	#60,(a1)
	bcs.b	?jump2
	move.b	#0,(a1)
	addq.b	#1,-(a1)
	cmpi.b	#9,(a1)
	bcs.b	?jump2
	move.b	#9,(a1)
?jump2:
	tst.b	pl2time_f
	beq.b	?jump3
	lea	pl2time,a1
	cmpi.l	#$00093b3b,(a1)+
	beq.w	?timeover2
*	nop
	addq.b	#1,-(a1)
	cmpi.b	#60,(a1)
	bcs.b	?jump3
	move.b	#0,(a1)
	addq.b	#1,-(a1)
	cmpi.b	#60,(a1)
	bcs.b	?jump3
	move.b	#0,(a1)
	addq.b	#1,-(a1)
	cmpi.b	#9,(a1)
	bcs.b	?jump3
	move.b	#9,(a1)
?jump3:
	tst.b	pl_suu_f
	beq.b	?jump4
	clr.b	pl_suu_f
	bsr.w	playsuuwrt
?jump4:
	tst.b	pl2_suu_f
	beq.b	?jump5
	clr.b	pl2_suu_f
	bsr.w	playsuuwrt2
?jump5:
	move.b	pltime_f,d0
	or.b	pl2time_f,d0
	beq.b	?jump6
	lea	vstime,a1
	tst.w	(a1)+
	beq.b	?jump6
	subq.b	#1,-(a1)
	bhi.b	?jump6
	move.b	#60,(a1)
	cmpi.b	#12,-1(a1)
	bne.b	?jump51
*	move.w	#$c2,d0
	move.w	#$9f,d0
	jsr	bgmset
?jump51:
	subq.b	#1,-(a1)
	bcc.b	?jump6
	move.w	#00,(a1)
	bsr.b	?timeoversub
?jump6:
	rts
?timeoversub:
	tst.b	pltime_f
	bne.b	?timeover
	tst.b	pl2time_f
	bne.b	?timeover2
	rts
?timeover:
	clr.b	pltime_f
	lea	playerwk,a0
	movea.l	a0,a2
	bsr.w	playdieset
	move.b	#1,pltimeover_f
	tst.b	pl2time_f
	beq.b	?timeover3
?timeover2:
	clr.b	pl2time_f
	lea	playerwk2,a0
	movea.l	a0,a2
	bsr.w	playdieset
	move.b	#1,pl2timeover_f
?timeover3:
	rts

ringinit:
*	tst.w	dualmode		; dual mode check
*	bne.b	ringinitd
	svram	$6fa*$20		;$06
	lea	ringinittbl(pc),a2
	move.w	#$03-1,d2
	bra.b	scoreinitsub
*ringinitd:
*	rts
scoreinit:
	lea	vdp_data,a6
	bsr.w	playsuuwrt
	tst.w	dualmode		; dual mode check
	bne.b	scoreinitd
	svram	$6e2*$20		;$1e
	lea	scoreinittbl(pc),a2
	move.w	#$0f-1,d2
scoreinitsub:
	lea	scorewrtcg(pc),a1
?loop:
	move.w	#$40/4-1,d1
	move.b	(a2)+,d0
	bmi.b	?spaceset
	ext.w	d0
	lsl.w	#5,d0
	lea	(a1,d0.w),a3
?loop1:
	move.l	(a3)+,(a6)
	dbra	d1,?loop1
?jump:
	dbra	d2,?loop
	rts
?spaceset:
?loop2:
	move.l	#0,(a6)
	dbra	d1,?loop2
	bra.b	?jump
scoreinitd:
	bsr.w	playsuuwrt2
	move.l	#scorewrtcg,d1
	move.w	#$6e2*$20,d2
	move.w	#$40*11/2,d3
	jmp	dmactrset

scoreinittbl:
	dc.b	$16,$ff,$ff,$ff,$ff,$ff,$ff,$00
	dc.b	$00,$14,$00,$00
ringinittbl:
	dc.b	$ff,$ff,$00
;;;	even
;------------------------------------------------------------------------------
dashtimer	equ	$3a		;2: dash timer
;------------------------------------------------------------------------------
posiwrt:
	svram	$6e2*$20,d0
	move.w	scra_h_posit,d1
*	move.w	scrb_h_posit,d1
*	lsr.w	#7,d1
*	move.w	gametimer,d1
*	lsr.w	#6,d1
*	move.w	debugwork,d1
*	move.w	actwk00+xspeed,d1
	swap	d1
	move.w	actwk00+xposi,d1
*	move.w	scrb_h_posit,d1
*	move.w	scralim_down,d1
	bsr.b	hexwrtw
	move.w	scra_v_posit,d1
*	move.w	scrb_h_positn,d1
*	move.w	scrb_h_posit,d1
*	lsr.w	#7,d1
*	move.w	playerwk+dashtimer,d1
*	move.w	gametimer,d1
*	move.b	sysdirec6,d1
*	move.w	debugwork+2,d1
*	move.w	scrb_v_offset,d1
*	move.w	actwk00+yspeed,d1
	swap	d1
	move.w	actwk00+yposi,d1
*	move.w	scrb_v_posit,d1
*	move.w	scralim_n_down,d1
hexwrtw:
	moveq	#8-1,d6
	lea	sc_ascii,a1
?loop:
	rol.w	#4,d1
	move.w	d1,d2
	andi.w	#$000f,d2
	cmpi.w	#$000a,d2
	bcs.b	?jump
	addi.w	#$0007,d2
?jump:
	lsl.w	#5,d2
*	move.l	d0,4(a6)		;vdp write address set
	lea	(a1,d2.w),a3
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
?jump5:
	swap	d1
	dbra	d6,?loop
	rts

;------------------------------------------------------------------------------
ringwrt:
	lea	subtbl3,a2
	moveq	#3-1,d6
	bra.b	scorewrt2
scorewrt:
	lea	subtbl,a2
	moveq	#6-1,d6
scorewrt2:
	moveq	#0,d4
	lea	scorewrtcg(pc),a1
?loop:
	moveq	#0,d2
	move.l	(a2)+,d3
?jump2:
	sub.l	d3,d1
	bcs.b	?jump3
	addq.w	#1,d2
	bra.b	?jump2
?jump3:
	add.l	d3,d1
	tst.w	d2
	beq.b	?jump4
	move.w	#$0001,d4
?jump4:
	tst.w	d4
	beq.b	?jump5
	lsl.w	#6,d2
	move.l	d0,4(a6)		;vdp write address set
	lea	(a1,d2.w),a3
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
?jump5:
	addi.l	#$00400000,d0
	dbra	d6,?loop
	rts
contwrt:
	svram	$6fc*$20
	lea	vdp_data,a6
	lea	subtbl2,a2
	moveq	#2-1,d6
	moveq	#0,d4
	lea	scorewrtcg(pc),a1
?loop:
	moveq	#0,d2
	move.l	(a2)+,d3
?jump2:
	sub.l	d3,d1
	bcs.b	?jump3
	addq.w	#1,d2
	bra.b	?jump2
?jump3:
	add.l	d3,d1
	lsl.w	#6,d2
	lea	(a1,d2.w),a3
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	dbra	d6,?loop
	rts
subtbl:
	dc.l	100000
	dc.l	10000
subtbl4:
	dc.l	1000
subtbl3:
	dc.l	100
subtbl2:
	dc.l	10
subtbl1:
	dc.l	1

;------------------------------------------------------------------------------
timewrt1:
	lea	subtbl1,a2
	moveq	#1-1,d6
	bra.b	timewrt0
timewrt:
	lea	subtbl2,a2
	moveq	#2-1,d6
timewrt0:
	moveq	#0,d4
	lea	scorewrtcg(pc),a1
?loop:
	moveq	#0,d2
	move.l	(a2)+,d3
?jump2:
	sub.l	d3,d1
	bcs.b	?jump3
	addq.w	#1,d2
	bra.b	?jump2
?jump3:
	add.l	d3,d1
	tst.w	d2
	beq.b	?jump4
	move.w	#$0001,d4
?jump4:
	lsl.w	#6,d2
	move.l	d0,4(a6)		;vdp write address set
	lea	(a1,d2.w),a3
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	addi.l	#$00400000,d0
	dbra	d6,?loop
	rts
;------------------------------------------------------------------------------
bonuswrt:
	lea	subtbl4,a2
	moveq	#4-1,d6
	moveq	#0,d4
	lea	scorewrtcg(pc),a1
?loop:
	moveq	#0,d2
	move.l	(a2)+,d3
?jump2:
	sub.l	d3,d1
	bcs.b	?jump3
	addq.w	#1,d2
	bra.b	?jump2
?jump3:
	add.l	d3,d1
	tst.w	d2
	beq.b	?jump4
	move.w	#$0001,d4
?jump4:
	tst.w	d4
	beq.b	?jump7
	lsl.w	#6,d2
	lea	(a1,d2.w),a3
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
?jump5:
*	addi.l	#$00400000,d0
	dbra	d6,?loop
	rts
?jump7:
	moveq	#16-1,d5
?loop2:
	move.l	#0,(a6)
	dbra	d5,?loop2
	bra.b	?jump5
;------------------------------------------------------------------------------
playsuuwrt2:
	svreg	$6fd*$20,d0
	moveq	#0,d1
	move.b	pl2_suu,d1
	bra.b	playsuuwrt1
playsuuwrt:
	svreg	$7dd*$20,d0
	moveq	#0,d1
	move.b	pl_suu,d1
playsuuwrt1:
	lea	subtbl2,a2
	moveq	#2-1,d6
	moveq	#0,d4
	lea	playsuucg(pc),a1
?loop:
	move.l	d0,4(a6)		;vdp write address set
	moveq	#0,d2
	move.l	(a2)+,d3
?jump2:
	sub.l	d3,d1
	bcs.b	?jump3
	addq.w	#1,d2
	bra.b	?jump2
?jump3:
	add.l	d3,d1
	tst.w	d2
	beq.b	?jump4
	move.w	#$0001,d4
?jump4:
	tst.w	d4
	beq.b	?jump7
?jump5:
	lsl.w	#5,d2
	lea	(a1,d2.w),a3
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
	move.l	(a3)+,(a6)
?jump6:
	addi.l	#$00400000,d0
	dbra	d6,?loop
	rts
?jump7:
	tst.w	d6
	beq.b	?jump5
	moveq	#8-1,d5
?loop2:
	move.l	#0,(a6)
	dbra	d5,?loop2
	bra.b	?jump6

;------------------------------------------------------------------------------
scorewrtcg:
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;0
	dc.w	$0661,$0661,$7661,$7661,$6610,$6610,$6610,$6610
	dc.w	$6610,$6610,$6666,$6610,$0666,$6100,$0111,$1000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0006,$6100,$0066,$6100,$0006,$6100	;1
	dc.w	$0006,$6100,$0076,$6100,$0066,$1000,$0066,$1000
	dc.w	$0066,$1000,$0066,$1000,$0066,$1000,$0011,$1000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;2
	dc.w	$0111,$6661,$0006,$6610,$0766,$1000,$7661,$0000
	dc.w	$6661,$0000,$6666,$6610,$6666,$6610,$1111,$1110
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;3
	dc.w	$0111,$0661,$0006,$6610,$0066,$6100,$0011,$6610
	dc.w	$6610,$6610,$6666,$6610,$0666,$6100,$0111,$1000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$6610,$0006,$6610,$0076,$6610	;4
	dc.w	$0066,$6610,$0661,$6610,$7616,$6100,$6666,$6610
	dc.w	$6666,$6610,$1116,$6110,$0006,$6100,$0001,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0666,$6661,$0666,$6661,$0661,$1111	;5
	dc.w	$0661,$0000,$7666,$6710,$6666,$6610,$1111,$6610
	dc.w	$6610,$6610,$6666,$6610,$1666,$6100,$0111,$1000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;6
	dc.w	$0661,$0111,$7666,$7810,$6666,$6710,$6611,$6610
	dc.w	$6610,$6610,$6666,$6610,$0666,$6100,$0111,$1000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0666,$6661,$0666,$6661,$0111,$1661	;7
	dc.w	$0000,$7610,$0007,$6610,$0006,$6100,$0066,$1000
	dc.w	$0066,$1000,$0667,$1000,$0667,$1000,$0011,$1000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;8
	dc.w	$0661,$0661,$0066,$6610,$0666,$6100,$6611,$6610
	dc.w	$6610,$6610,$6666,$6610,$0666,$6100,$0111,$1000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;9
	dc.w	$0661,$0661,$0666,$6661,$0866,$6671,$0111,$6610
	dc.w	$6610,$6610,$6666,$6610,$0666,$6100,$0111,$1000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0006,$6100	;:
	dc.w	$0006,$6100,$0001,$1100,$0000,$0000,$0006,$6100
	dc.w	$0006,$6100,$0001,$1100,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0ccc,$ccc1,$0ccc,$ccc1,$0cc1,$1111	;E
	dc.w	$0cc1,$0000,$0ccc,$cc10,$cccc,$c100,$cc11,$1100
	dc.w	$cc10,$0000,$cccc,$cc10,$cccc,$cc10,$1111,$1110
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

playsuucg:
	dc.w	$0000,$0000,$0066,$6610,$0661,$1661,$0661,$0661	;0
	dc.w	$0661,$0661,$0661,$0661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0006,$6100,$0066,$6100,$0016,$6100	;1
	dc.w	$0006,$6100,$0006,$6100,$0006,$6100,$0001,$1100
	dc.w	$0000,$0000,$0066,$6610,$0011,$1661,$0000,$6611	;2
	dc.w	$0006,$6110,$0066,$1110,$0666,$6661,$0111,$1111
	dc.w	$0000,$0000,$0066,$6610,$0011,$1661,$0006,$6610	;3
	dc.w	$0001,$1661,$0661,$0661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0000,$6610,$0006,$6610,$0061,$6610	;4
	dc.w	$0661,$6610,$0666,$6661,$0111,$6611,$0000,$1110
	dc.w	$0000,$0000,$0666,$6661,$0661,$1111,$0666,$6610	;5
	dc.w	$0111,$1661,$0661,$0661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0066,$6610,$0661,$1110,$0666,$6610	;6
	dc.w	$0661,$1661,$0661,$0661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0666,$6661,$0111,$1661,$0000,$6610	;7
	dc.w	$0006,$6100,$0066,$1000,$0066,$1000,$0011,$1000
	dc.w	$0000,$0000,$0066,$6610,$0661,$1661,$0066,$6610	;8
	dc.w	$0661,$1661,$0661,$0661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0066,$6610,$0661,$1661,$0661,$0661	;9
	dc.w	$0066,$6661,$0011,$1661,$0066,$6610,$0011,$1100

;------------------------------------------------------------------------------
sc_ascii:
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 00 (0)
	dc.w	$6660,$6660,$6666,$0660,$6600,$6600,$0666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0006,$6600,$0060,$6600	; 01 (1)
	dc.w	$0000,$6600,$0006,$6000,$0006,$6000,$0666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0066,$6000,$0600,$6600	; 02 (2)
	dc.w	$0000,$6600,$0006,$6000,$0066,$0000,$0666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0666,$6600,$0000,$6600	; 03 (3)
	dc.w	$0006,$6000,$0000,$6600,$0600,$6600,$0666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0006,$6600,$0060,$6600	; 04 (4)
	dc.w	$0600,$6000,$6666,$6660,$0006,$6000,$0066,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0060,$0000	; 05 (5)
	dc.w	$0066,$6600,$0000,$0660,$0600,$6660,$0066,$6600
	dc.w	$0000,$0000,$0000,$0000,$0006,$6600,$0066,$0000	; 06 (6)
	dc.w	$0666,$6000,$6600,$6600,$6600,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0666,$6600,$0600,$6600	; 07 (7)
	dc.w	$0006,$6000,$0066,$0000,$0660,$0000,$6660,$0000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 08 (8)
	dc.w	$0066,$6600,$0666,$6000,$6600,$6600,$0666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 09 (9)
	dc.w	$0660,$0660,$0066,$6600,$0000,$6600,$0666,$6000

	dc.w	$0000,$0000,$0006,$0000,$0066,$6600,$0606,$0000	; 0a ($)
	dc.w	$0066,$6000,$0006,$0600,$0666,$6000,$0006,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000	; 0b (-)
	dc.w	$0666,$6660,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0666,$6660	; 0c (=)
	dc.w	$0000,$0000,$0666,$6660,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$6000,$0000,$6600,$0666,$6660	; 0d (->)
	dc.w	$0666,$6660,$0000,$6600,$0000,$6000,$0000,$0000
	dc.w	$0000,$0000,$0000,$6000,$0000,$6600,$0666,$6660	; 0e (->)
	dc.w	$0666,$6660,$0000,$6600,$0000,$6000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0660,$0660,$0660,$0660	; 0f (y)
	dc.w	$0060,$6600,$0066,$6000,$0666,$0000,$6660,$0000
	dc.w	$0000,$0000,$0000,$0000,$0666,$6660,$0000,$6600	; 10 (z)
	dc.w	$0006,$6000,$0066,$0000,$0660,$0000,$6666,$6600

	dc.w	$0000,$0000,$0000,$0000,$0000,$6660,$0006,$0660	; 11 (a)
	dc.w	$0060,$0660,$0066,$6660,$0660,$0660,$6600,$0660
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0060,$0660	; 12 (b)
	dc.w	$0666,$6600,$0666,$6000,$6600,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0660,$0660	; 13 (c)
	dc.w	$0660,$0000,$6600,$0000,$6600,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6600,$0066,$0660	; 14 (d)
	dc.w	$0660,$0660,$0660,$0660,$6600,$6600,$6666,$6000
	dc.w	$0000,$0000,$0000,$0000,$0066,$6660,$0066,$0000	; 15 (e)
	dc.w	$0660,$0000,$0666,$6000,$6600,$0000,$6666,$6600
	dc.w	$0000,$0000,$0000,$0000,$0066,$6660,$0666,$0000	; 16 (6)
	dc.w	$0660,$0000,$0666,$6600,$6660,$0000,$6660,$0000

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

score:
	rts
	ifnz	0
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	score_move_tbl(pc,d0.w),d1
	jmp	score_move_tbl(pc,d1.w)
score_move_tbl:
	dc.w	score_init-score_move_tbl
	dc.w	score_move-score_move_tbl
score_init:
	addq.b	#word,r_no0(a0)
	move.w	#$0090,hposi(a0)
	move.w	#$0108,vposi(a0)
	move.l	#scorepat,patbase(a0)
	move.w	#$06ca,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_nomal,actflg(a0)
	move.b	#0,sprpri(a0)
score_move:
	tst.w	plring
	beq.b	?jump
	moveq	#0,d0
	btst.b	#3,gametimer+1
	bne.b	?jump0
	cmpi.b	#$09,pltime+1
	bne.b	?jump0
	addq.w	#2,d0
?jump0:
	move.b	d0,patno(a0)
	jmp	actionsub
?jump:
	moveq	#0,d0
	btst.b	#3,gametimer+1
	bne.b	?jump2
	addq.w	#1,d0
	cmpi.b	#$09,pltime+1
	bne.b	?jump2
	addq.w	#2,d0
?jump2:
	move.b	d0,patno(a0)
	jmp	actionsub
	endif
;------------------------------------------------------------------------------
