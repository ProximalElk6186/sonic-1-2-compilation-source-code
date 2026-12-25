	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.public	scoreup,scoreset,score,scoreinit,contwrt
	.extern	actionsub,ascii,playdieset,bgmset

;------------------------------------------------------------------------------
score:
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
	move.b	#af_nomal,actflg(a0)
	move.b	#0,sprpri(a0)
score_move:
	tst.w	plring
	beq.b	?jump
	clr.b	patno(a0)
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

;------------------------------------------------------------------------------
scorepat:
	dc.w	scoresp0-scorepat
	dc.w	scoresp1-scorepat
	dc.w	scoresp2-scorepat
	dc.w	scoresp3-scorepat
scoresp0:
; S01              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$09+1

	dc.b	$80,$0d,$80,$00,$00		;scor
	dc.b	$80,$0d,$80,$18,$20		;e 00
	dc.b	$80,$0d,$80,$20,$40		;0000

	dc.b	$90,$0d,$80,$10,$00		;time
	dc.b	$90,$0d,$80,$28,$28		;0:00

	dc.b	$a0,$0d,$80,$08,$00		;ring
	dc.b	$a0,$01,$80,$00,$20		;s
	dc.b	$a0,$09,$80,$30,$30		; 000

	dc.b	$40,$05,$81,$0a,$00		;player
	dc.b	$40,$0d,$81,$0e,$10		;

scoresp1:
; S01              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$09+1

	dc.b	$80,$0d,$80,$00,$00		;scor
	dc.b	$80,$0d,$80,$18,$20		;e 00
	dc.b	$80,$0d,$80,$20,$40		;0000

	dc.b	$90,$0d,$80,$10,$00		;time
	dc.b	$90,$0d,$80,$28,$28		;0:00

	dc.b	$a0,$0d,$a0,$08,$00		;ring
	dc.b	$a0,$01,$a0,$00,$20		;s
	dc.b	$a0,$09,$80,$30,$30		; 000

	dc.b	$40,$05,$81,$0a,$00		;player
	dc.b	$40,$0d,$81,$0e,$10		;

scoresp2:
; S01              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$09+1

	dc.b	$80,$0d,$80,$00,$00		;scor
	dc.b	$80,$0d,$80,$18,$20		;e 00
	dc.b	$80,$0d,$80,$20,$40		;0000

	dc.b	$90,$0d,$a0,$10,$00		;time
	dc.b	$90,$0d,$80,$28,$28		;0:00

	dc.b	$a0,$0d,$80,$08,$00		;ring
	dc.b	$a0,$01,$80,$00,$20		;s
	dc.b	$a0,$09,$80,$30,$30		; 000

	dc.b	$40,$05,$81,$0a,$00		;player
	dc.b	$40,$0d,$81,$0e,$10		;

scoresp3:
; S01              Ｈサイズ 040 Ｖサイズ 016
	dc.b	$09+1

	dc.b	$80,$0d,$80,$00,$00		;scor
	dc.b	$80,$0d,$80,$18,$20		;e 00
	dc.b	$80,$0d,$80,$20,$40		;0000

	dc.b	$90,$0d,$a0,$10,$00		;time
	dc.b	$90,$0d,$80,$28,$28		;0:00

	dc.b	$a0,$0d,$a0,$08,$00		;ring
	dc.b	$a0,$01,$a0,$00,$20		;s
	dc.b	$a0,$09,$80,$30,$30		; 000

	dc.b	$40,$05,$81,$0a,$00		;player
	dc.b	$40,$0d,$81,$0e,$10		;

;------------------------------------------------------------------------------
;-------------------------------------------------------
;	score up
;	  set	d2 = up score data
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
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bmi.b	?jumpus
	addq.b	#1,pl_suu
	addq.b	#1,pl_suu_f
	move.w	#$88,d0
	jmp	bgmset
?jumpus:
?jump0:
	rts

;-------------------------------------------------------
;	score display	(for interrupt)
;-------------------------------------------------------
scoreset:
	tst.w	debugflag
	bne.w	scoreset2
*	lea	vdp_data,a6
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
	beq.b	?timeover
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
	tst.b	bonus_f
	beq.b	?jump6
	clr.b	bonus_f
	svram	$570*$20,d0
	moveq	#0,d1
	move.w	timebonus,d1
	bsr.w	bonuswrt
	moveq	#0,d1
	move.w	ringbonus,d1
	bsr.w	bonuswrt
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
	tst.b	bonus_f
	beq.b	?jump5
	clr.b	bonus_f
	svram	$570*$20,d0
	moveq	#0,d1
	move.w	timebonus,d1
	bsr.w	bonuswrt
	moveq	#0,d1
	move.w	ringbonus,d1
	bsr.w	bonuswrt
?jump5:
	rts

ringinit:
	svram	$6fa*$20		;$06
	lea	ringinittbl(pc),a2
	move.w	#$03-1,d2
	bra.b	scoreinitsub
scoreinit:
	lea	vdp_data,a6
	bsr.w	playsuuwrt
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
scoreinittbl:
	dc.b	$16,$ff,$ff,$ff,$ff,$ff,$ff,$00
	dc.b	$00,$14,$00,$00
ringinittbl:
	dc.b	$ff,$ff,$00

;------------------------------------------------------------------------------
posiwrt:
	svram	$6e2*$20,d0
	move.w	scra_h_posit,d1
*	move.w	debugwork,d1
*	move.w	actwk00+xspeed,d1
	swap	d1
	move.w	actwk00+xposi,d1
*	move.w	scrb_h_posit,d1
*	move.w	scralim_down,d1
	bsr.b	hexwrtw
	move.w	scra_v_posit,d1
*	move.w	debugwork+2,d1
*	move.w	actwk00+yspeed,d1
	swap	d1
	move.w	actwk00+yposi,d1
*	move.w	scrb_v_posit,d1
*	move.w	scralim_n_down,d1
hexwrtw:
	moveq	#8-1,d6
	lea	ascii,a1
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
playsuuwrt:
	svreg	$7dd*$20,d0
	moveq	#0,d1
	move.b	pl_suu,d1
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
	dc.w	$0661,$0661,$0661,$0661,$0661,$0661,$0661,$0661
	dc.w	$0661,$0661,$0666,$6661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0006,$6100,$0066,$6100,$0006,$6100	;1
	dc.w	$0006,$6100,$0006,$6100,$0006,$6100,$0006,$6100
	dc.w	$0006,$6100,$0006,$6100,$0006,$6100,$0001,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;2
	dc.w	$0111,$6661,$0006,$6610,$0066,$6100,$0066,$1000
	dc.w	$0666,$1000,$0666,$6661,$0666,$6661,$0111,$1111
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;3
	dc.w	$0111,$0661,$0006,$6610,$0006,$6610,$0001,$1661
	dc.w	$0661,$0661,$0666,$6661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$6610,$0006,$6610,$0006,$6610	;4
	dc.w	$0066,$6610,$0061,$6610,$0661,$6610,$0666,$6661
	dc.w	$0666,$6661,$0111,$6611,$0000,$6610,$0000,$1110
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0666,$6661,$0666,$6661,$0661,$1111	;5
	dc.w	$0661,$0000,$0666,$6610,$0666,$6661,$0111,$1661
	dc.w	$0661,$0661,$0666,$6661,$0166,$6610,$0011,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;6
	dc.w	$0661,$0111,$0666,$6610,$0666,$6661,$0661,$1661
	dc.w	$0661,$0661,$0666,$6661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0666,$6661,$0666,$6661,$0111,$1661	;7
	dc.w	$0000,$6610,$0000,$6610,$0000,$6610,$0006,$6100
	dc.w	$0006,$6100,$0006,$6100,$0006,$6100,$0001,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;8
	dc.w	$0661,$0661,$0066,$6610,$0066,$6610,$0661,$1661
	dc.w	$0661,$0661,$0666,$6661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0066,$6610,$0666,$6661,$0661,$1661	;9
	dc.w	$0661,$0661,$0666,$6661,$0066,$6661,$0011,$1661
	dc.w	$0661,$0661,$0666,$6661,$0066,$6610,$0011,$1100
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0006,$6100	;:
	dc.w	$0006,$6100,$0001,$1100,$0000,$0000,$0006,$6100
	dc.w	$0006,$6100,$0001,$1100,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0fff,$fff1,$0fff,$fff1,$0ff1,$1111	;E
	dc.w	$0ff1,$0000,$0fff,$ff10,$0fff,$ff10,$0ff1,$1110
	dc.w	$0ff1,$0000,$0fff,$fff1,$0fff,$fff1,$0111,$1111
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

	end
