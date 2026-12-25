
	xdef	y_roll
	xdef	roll_pt


*********************************************************
*							*
*	ROLL						*
*							*
*********************************************************
init		set	0
wait		set	2
y_roll:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_roll_init-?act_tbl
		dc.w	y_roll_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_roll_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_roll_wait:
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_roll_init_tbl:
	dc.l	roll_pt		; PATTERN DATA ADDRESS
	dc.w	roll_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
roll_pt:
	dc.w	roll_pt00-roll_pt

roll_pt00:
; ROOL             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0
