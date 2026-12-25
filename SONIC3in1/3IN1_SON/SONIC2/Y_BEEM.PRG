
	xdef	y_beem
	xdef	beem_pt


*********************************************************
*							*
*	BEEM						*
*							*
*********************************************************
init		set	0
wait		set	2
move		set	4
timer_wk	set	$2a	;2:
y_beem:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_beem_init-?act_tbl
		dc.w	y_beem_wait-?act_tbl
		dc.w	y_beem_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_beem_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_beem_wait:
		tst.b	actflg(a0)
		bmi.b	?to_move
		bra	beem_foutchk
	?to_move:
		addq.b	#word,r_no0(a0)
		move.w	#-$1000,xspeed(a0)
	; SET SOUND
		moveq	#$ef-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		bra	beem_foutchk

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_beem_move:
		jsr	speedset2	;@@@		bsr	speedset2
		bra	beem_foutchk



*********************************************************
*							*
*	CHECK FRAME OUT					*
*							*
*********************************************************
beem_foutchk:
		move.w	xposi(a0),d0
		move.w	scra_h_posit,d1
		subi.w	#$0040,d1
		cmp.w	d1,d0
		blt.w	frameout_	;@@@		blt.w	frameout
		jmp	actionsub	;@@@		bra	actionsub

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_beem_init_tbl:
	dc.l	beem_pt	; PATTERN DATA ADDRESS
	dc.w	beem_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	1		; PRIORITY LEVEL
	dc.b	$c0/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
beem_pt:
	dc.w	beem_pt00-beem_pt

beem_pt00:
; BEEM             Hsize 144 Vsize 016
	dc.b	$00,$06

	spno	$f8,$01,$0000,$b8
	spno	$f8,$0d,$0002,$c0
	spno	$f8,$0d,$0002,$e0
	spno	$f8,$0d,$0002,$00
	spno	$f8,$0d,$0002,$20
	spno	$f8,$01,$0800,$40
