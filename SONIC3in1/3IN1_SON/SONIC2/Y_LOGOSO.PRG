
	xdef	y_logosonic
	xdef	y_tm
	xdef	logosonic_pt
	xdef	logosonic_int


	xref	playcg
	xref	ply045
	xref	ply046
	xref	ply047
	xref	ply048
	xref	plw045
	xref	plw046
	xref	plw047
	xref	plw048


svd0	macro	svd01
	move.l	#(($3fff&(svd01))+$4000)*$10000+(($1c000&(svd01)).shr.14),d0
	endm

plcgwk		set	ram00+$000

pl2baiwk	set	ram00+$b00

pl_1u_wk	set	ram00+$000
pl_1d_wk	set	ram00+$0c0
pl_2u_wk	set	ram00+$2c0
pl_2d_wk	set	ram00+$380
pl_3u_wk	set	ram00+$580
pl_3d_wk	set	ram00+$640
pl_4u_wk	set	ram00+$840
pl_4d_wk	set	ram00+$900
pl_1u2_wk	set	ram00+$b00
pl_1d2_wk	set	ram00+$e00
pl_2u2_wk	set	ram10+$600
pl_2d2_wk	set	ram10+$900
pl_3u2_wk	set	ram20+$100
pl_3d2_wk	set	ram20+$400
pl_4u2_wk	set	ram20+$c00
pl_4d2_wk	set	ram20+$f00

*********************************************************
*							*
*	LOGO SONIC					*
*							*
*********************************************************
init		set	0
move		set	2
timer_wk	set	$2a	;2:
cchg_timer_wk	set	$2c	;1:
cchg_cnt_wk	set	$2d	;1:
y_logosonic:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_logosonic_init-?act_tbl
		dc.w	y_logosonic_rl-?act_tbl
		dc.w	y_logosonic_cchg0-?act_tbl
		dc.w	y_logosonic_lr-?act_tbl
		dc.w	y_logosonic_cchg1-?act_tbl
		dc.w	y_logosonic_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_logosonic_init:
		bsr	y_emy_init
		move.w	#$1e8,hposi(a0)
		move.w	#$0f0,vposi(a0)
		move.w	#11,timer_wk(a0)
		move.w	#$02,logocnt		; SET LINE CG AT RIGHT SIDE
		bset	#af_lrrev,actflg(a0)
		bset	#af_lrrev,cddat(a0)

	*** ADDJUST LINE SCROLL ***
		lea	hscrollbuff+((9*8+6)*4),a1	;9cell*8dot+6dot
		lea	init_adj_tbl(pc),a2
		moveq	#$00,d0
		moveq	#35-1,d6
	?loop0:
		move.b	(a2)+,d0
		add.w	d0,(a1)
		addq.w	#$08,a1
		dbra	d6,?loop0

	*** LOAD SONIC CG ***
		lea	?cg_tbl(pc),a1
		lea	playcg,a3
		lea	plcgwk,a5
		moveq	#$04-1,d5
	?loop1:
		move.l	(a1)+,a2
		move.w	(a2)+,d6
		subq.w	#$01,d6
	?loop2:
		move.w	(a2)+,d0
		move.w	d0,d1
		andi.w	#$0fff,d0
		lsl.w	#5,d0
		lea	(a3,d0.w),a4
		andi.w	#$f000,d1
		rol.w	#4,d1
		addq.w	#$01,d1
		lsl.w	#3,d1
		subq.w	#$01,d1
	?loop3:
		move.l	(a4)+,(a5)+
		dbra	d1,?loop3
		dbra	d6,?loop2
		dbra	d5,?loop1

	*** 2 BAI ***
		move.w	d7,-(sp)
		moveq	#$00,d0
		moveq	#$00,d1
		lea	?2bai_tbl(pc),a6
		moveq	#$08-1,d7
	?loop4:
		movea.l	(a6)+,a1
		movea.l	(a6)+,a2
		move.b	(a6)+,d0
		move.b	(a6)+,d1
		bsr	sp2bai
		dbra	d7,?loop4
		move.w	(sp)+,d7
		rts

	?cg_tbl:
		dc.l	plw045,plw046,plw047,plw048

	?2bai_tbl:
		dc.l	pl_1u_wk,pl_1u2_wk
		dc.b	3-1,2-1
		dc.l	pl_1d_wk,pl_1d2_wk
		dc.b	4-1,4-1

		dc.l	pl_2u_wk,pl_2u2_wk
		dc.b	3-1,2-1
		dc.l	pl_2d_wk,pl_2d2_wk
		dc.b	4-1,4-1

		dc.l	pl_3u_wk,pl_3u2_wk
		dc.b	3-1,2-1
		dc.l	pl_3d_wk,pl_3d2_wk
		dc.b	4-1,4-1

		dc.l	pl_4u_wk,pl_4u2_wk
		dc.b	3-1,2-1
		dc.l	pl_4d_wk,pl_4d2_wk
		dc.b	4-1,4-1



	*************************************************
	*						*
	*	RIGHT > LEFT MOVE			*
	*						*
	*************************************************
	y_logosonic_rl:
		subi.w	#$20,hposi(a0)
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_cchg0
		bsr	r_l_scr
		lea	logosonic_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub
	?to_cchg0:
		addq.b	#word,r_no0(a0)
		move.w	#12,timer_wk(a0)
		move.b	#$01,cchg_timer_wk(a0)
		move.b	#-$01,cchg_cnt_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	COLOR CHANGE				*
	*						*
	*************************************************
	y_logosonic_cchg0:
		tst.w	timer_wk(a0)
		beq.b	?100
		subq.w	#$01,timer_wk(a0)
		bsr	r_l_scr
	?100:
		lea	logo_cchg_tbl0(pc),a1
		bsr	logo_cor_chg
		bne.b	?to_lr
		rts
	?to_lr:
		addq.b	#word,r_no0(a0)
		bchg	#af_lrrev,actflg(a0)
		move.w	#11,timer_wk(a0)
		move.w	#$04,logocnt		; SET LINE CG AT LEFT SIDE
		subi.w	#$28,hposi(a0)
		bchg	#af_lrrev,actflg(a0)
		bchg	#af_lrrev,cddat(a0)

	*** ADDJUST LINE SCROLL ***
		memclr	hscrollbuff,$400
		lea	hscrollbuff+((9*8+7)*4),a1	;9cell*8dot+6dot
		lea	init_adj_tbl(pc),a2
		moveq	#$00,d0
		moveq	#35-1,d6
	?loop0:
		move.b	(a2)+,d0
		sub.w	d0,(a1)
		addq.w	#$08,a1
		dbra	d6,?loop0
		rts



	*************************************************
	*						*
	*	LEFT > RIGHT MOVE			*
	*						*
	*************************************************
	y_logosonic_lr:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_cchg1
		addi.w	#$20,hposi(a0)
		bsr	l_r_scr
		lea	logosonic_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub
	?to_cchg1:
		addq.b	#word,r_no0(a0)
		move.w	#12,timer_wk(a0)
		move.b	#$01,cchg_timer_wk(a0)
		move.b	#-$01,cchg_cnt_wk(a0)
		rts


	*************************************************
	*						*
	*	COLOR CHANGE				*
	*						*
	*************************************************
	y_logosonic_cchg1:
		tst.w	timer_wk(a0)
		beq.b	?100
		subq.w	#$01,timer_wk(a0)
		bsr	l_r_scr
	?100:
		lea	logo_cchg_tbl1(pc),a1
		bsr	logo_cor_chg
		bne.b	?to_wait
		rts
	?to_wait:
		addq.b	#word,r_no0(a0)
		st.b	logotimer
		move.b	#$fa,d0			; voice set
		jsr	soundset	;@@@		bsr.w	soundset		; sound set

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_logosonic_wait:
		rts



*********************************************************
*							*
*	TM						*
*							*
*********************************************************
init		set	0
wait		set	2
y_tm:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_tm_init-?act_tbl
		dc.w	y_tm_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_tm_init:
		bsr	y_emy_init
		move.b	#$04,patno(a0)
		move.w	#$174,hposi(a0)
		move.w	#$0d8,vposi(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_tm_wait:
		jmp	actionsub	;@@@		bra	actionsub









*********************************************************
*							*
*	RIGHT > LEFT SCROLL				*
*							*
*********************************************************
r_l_scr:
		lea	hscrollbuff+((9*8+6)*4),a1	;9cell*8dot+6dot
		move.w	#35-1,d6
	?loop0:
		subi.w	#$20,(a1)
		addq.w	#$08,a1
		dbra	d6,?loop0
		rts

l_r_scr:
		lea	hscrollbuff+((9*8+7)*4),a1	;9cell*8dot+6dot
		move.w	#35-1,d6
	?loop0:
		addi.w	#$20,(a1)
		addq.w	#$08,a1
		dbra	d6,?loop0
		rts


*********************************************************
*							*
*	LOGO COLOR CHANGE				*
*							*
*********************************************************
cchg_time	set	0
cchg_num	set	1
cchg_size	set	2
cchg_flg	set	3
cchg_adr	set	4
cchg_dat	set	6
logo_cor_chg:
		subq.b	#$01,cchg_timer_wk(a0)
		bne.b	?z_ret
		moveq	#$00,d0
		move.b	cchg_cnt_wk(a0),d0
		addq.b	#$01,d0
		cmp.b	cchg_num(a1),d0
		bcs.b	?100
		tst.b	cchg_flg(a1)
		bne.b	?nz_ret
	?100:
		move.b	d0,cchg_cnt_wk(a0)
		move.b	cchg_time(a1),cchg_timer_wk(a0)
		lea	cchg_dat(a1),a2
		moveq	#$00,d1
		move.b	cchg_size(a1),d1
		move.w	d1,d2
		tst.w	d0
		beq.b	?set_cor
	?loop0:
		subq.b	#$01,d0
		beq.b	?make_adr
		add.w	d2,d1
		bra	?loop0
	?make_adr:
		adda.w	d1,a2
	?set_cor:
		movea.w	cchg_adr(a1),a3
	?loop1:
		move.w	(a2)+,(a3)+
		subq.w	#$02,d2
		bne.b	?loop1
	?z_ret:
		moveq	#$00,d0
		rts
	?nz_ret:
		moveq	#$01,d0
		rts


logo_cchg_tbl0:
	; TIMER , TOTAL CHANGE NUMBER , HOW MANY COLORS , END FLAG
	; RAM ADDRESS
	dc.b	4,7,8*2,-1
	dc.w	(colorwk+$10).and.$ffff	;@@@	dc.w	colorwk+$10

	dc.w	$0e60,$0e60,$0e60,$0e60,$0e60,$0e60,$0e60,$0eee

	dc.w	$0e62,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee

	dc.w	$0e84,$0e62,$0e60,$0e60,$0e60,$0e60,$0e60,$0eee

	dc.w	$0ea6,$0e84,$0e62,$0e60,$0e60,$0e60,$0e60,$0eee

	dc.w	$0ec8,$0ea6,$0e84,$0e62,$0e60,$0e60,$0e60,$0eee

	dc.w	$0eec,$0ec8,$0ea6,$0e84,$0e62,$0e60,$0e60,$0eee

	dc.w	$0eee,$0eec,$0ec8,$0ea6,$0e84,$0e62,$0e60,$0eee

logo_cchg_tbl1:
	; TIMER , TOTAL CHANGE NUMBER , HOW MANY COLORS , END FLAG
	; RAM ADDRESS
	dc.b	4,7,8*2,-1
	dc.w	(colorwk+$00).and.$ffff	;@@@	dc.w	colorwk+$00

	dc.w	$0eee,$0e60,$0e60,$0e60,$0e60,$0e60,$0e60,$0e60

	dc.w	$0eee,$0e62,$0e60,$0e60,$0e60,$0e60,$0e60,$0e60

	dc.w	$0eee,$0e84,$0e62,$0e60,$0e60,$0e60,$0e60,$0e60

	dc.w	$0eee,$0ea6,$0e84,$0e62,$0e60,$0e60,$0e60,$0e60

	dc.w	$0eee,$0ec8,$0ea6,$0e84,$0e62,$0e60,$0e60,$0e60

	dc.w	$0eee,$0eec,$0ec8,$0ea6,$0e84,$0e62,$0e60,$0e60

	dc.w	$0eee,$0eee,$0eec,$0ec8,$0ea6,$0e84,$0e62,$0e60





*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_logosonic_init_tbl:
	dc.l	logosonic_pt	; PATTERN DATA ADDRESS
	dc.w	logosonic_vram+$c000	; VRAM ADDRESS
	dc.b	af_nomal	; SCROLL SYNCHRONIZE
	dc.b	1		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_tm_init_tbl:
	dc.l	logosonic_pt	; PATTERN DATA ADDRESS
	dc.w	$0003		; VRAM ADDRESS
	dc.b	af_nomal	; SCROLL SYNCHRONIZE
	dc.b	2		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA


*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
logosonic_pg:
	dc.w	logosonic_pg00-logosonic_pg
logosonic_pg00:
	dc.b	1-1	;timer
	dc.b	00,01,02,03,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
logosonic_pt:
	dc.w	logosonic_pt00-logosonic_pt
	dc.w	logosonic_pt01-logosonic_pt
	dc.w	logosonic_pt02-logosonic_pt
	dc.w	logosonic_pt03-logosonic_pt
	dc.w	logosonic_pt04-logosonic_pt

logosonic_pt00:
	dc.b	$00,$06

	spno	-$28,$0f,$0000,-$10
	spno	-$28,$07,$0010,$10
	spno	-$08,$0f,$0018,-$20
	spno	$18,$0f,$0028,-$20
	spno	-$08,$0f,$0038,$00
	spno	$18,$0f,$0048,$00

logosonic_pt01:
	dc.b	$00,$06

	spno	-$28,$0f,$0058,-$10
	spno	-$28,$07,$0068,$10
	spno	-$08,$0f,$0070,-$20
	spno	$18,$0f,$0080,-$20
	spno	-$08,$0f,$0090,$00
	spno	$18,$0f,$00a0,$00

logosonic_pt02:
	dc.b	$00,$06

	spno	-$28,$0f,$00b0,-$10
	spno	-$28,$07,$00c0,$10
	spno	-$08,$0f,$00c8,-$20
	spno	$18,$0f,$00d8,-$20
	spno	-$08,$0f,$00e8,$00
	spno	$18,$0f,$00f8,$00

logosonic_pt03:
	dc.b	$00,$06

	spno	-$28,$0f,$0108,-$10
	spno	-$28,$07,$0118,$10
	spno	-$08,$0f,$0120,-$20
	spno	$18,$0f,$0130,-$20
	spno	-$08,$0f,$0140,$00
	spno	$18,$0f,$0150,$00

logosonic_pt04:
	dc.b	$00,$02

	spno	$fc,$00,$0000,$f8
	spno	$fc,$00,$0000,$00

*********************************************************
*							*
*	INTERRUPT					*
*							*
*********************************************************
logosonic_int:
		move.w	logocnt,d0
		beq.w	return
		clr.w	logocnt
		move.w	?set_tbl-2(pc,d0.w),d0
		jmp	?set_tbl(pc,d0.w)
	?set_tbl:
		dc.w	?set_2-?set_tbl
		dc.w	?set_4-?set_tbl

	?set_2:
		ravdma	pl2baiwk,logosonic_vram*$20,$2c00/2,2	; FIX CHARACTOR SET
		lea	line_r_l_map(pc),a1
		svd0	scrabase+$950
		bra	set_line

	?set_4:
		filldma	$c000,$2000,$0000,1
		lea	line_l_r_map(pc),a1
		svd0	scrabase+$9a0
		bra	set_line

*********************************************************
*							*
*	SET LINE CHARACTOR				*
*							*
*********************************************************
hsize		set	32*2*4*10000h	;b_scroll hsize (32cell*4)
set_line:
		lea	vdp_data,a6
		move.l	#hsize,d6
		moveq	#$08-1,d1	;h
		moveq	#$0a-1,d2	;v
	?loop0:
		move.l	d0,4(a6)		;address set up
		move.w	d1,d3
		movea.l	a1,a2
	?loop1:
		move.w	(a2)+,d4
		bclr	#2+8,d4
		beq.b	?100
		bsr	?set_same
	?100:
		move.w	d4,(a6)			;h_write
		dbra	d3,?loop1
		add.l	d6,d0			;next line address set
		dbra	d2,?loop0
		rts

	?set_same:
		moveq	#41-1,d5
	?loop2:
		move.w	d4,(a6)
		dbra	d5,?loop2
		rts



_	set	line_vram+$a000
line_r_l_map:
	dc.w	$0000+_,$0001+_,$0002+_,$0003+_,$0004+_,$0005+_,$0006+_,$0407+_
line_l_r_map:
	dc.w	$0407+_,$0006+_,$0005+_,$0004+_,$0003+_,$0002+_,$0001+_,$0000+_

init_adj_tbl:
	dc.b	$12,4,4,2,2,2,2,0,0,0
	dc.b	0,0,0,0,0,4,4,6,$a,8
	dc.b	6,4,4,4,4,6,6,8,8,$a
	dc.b	$a,$c,$e,$10,$16
;;;	even
