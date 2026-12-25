
	xdef	y_fire
	xdef	fire_pt


*********************************************************
*							*
*	fire						*
*							*
*********************************************************
init		set	0
wait		set	2
timer_wk	set	$2a	;1:
disp_wk		set	$2b	;1:
y_fire:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_fire_init-?act_tbl
		dc.w	y_fire_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_fire_init:
		bsr	y_emy_init
		move.b	#$20,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_fire_wait:
		subq.b	#$01,timer_wk(a0)
		beq.w	frameout_	;@@@		beq.w	frameout
		bchg	#0,disp_wk(a0)
		beq.w	return
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_fire_init_tbl:
	dc.l	fire_pt		; PATTERN DATA ADDRESS
	dc.w	fire_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$30/2		; SPRITE H SIZE
	dc.b	41+$80		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
fire_pt:
	dc.w	fire_pt00-fire_pt

fire_pt00:
; FIRE             Hsize 048 Vsize 032
	dc.b	$00,$10

	spno	$90,$0b,$0000,$e8
	spno	$90,$0b,$0800,$00

	spno	$b0,$0b,$0000,$e8
	spno	$b0,$0b,$0800,$00

	spno	$d0,$0b,$0000,$e8
	spno	$d0,$0b,$0800,$00

	spno	$f0,$0b,$0000,$e8
	spno	$f0,$0b,$0800,$00

	spno	$10,$0b,$0000,$e8
	spno	$10,$0b,$0800,$00

	spno	$30,$0b,$0000,$e8
	spno	$30,$0b,$0800,$00

	spno	$50,$0b,$0000,$e8
	spno	$50,$0b,$0800,$00

	spno	$70,$0b,$0000,$e8
	spno	$70,$0b,$0800,$00
