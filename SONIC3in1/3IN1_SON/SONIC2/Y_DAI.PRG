
	xdef	y_dai
	xdef	dai_pt


y_dai:
dai_pt:
y_dai_init_tbl:


	ifnz	0

*********************************************************
*							*
*	DAI						*
*							*
*********************************************************
init		set	0
wait		set	2
y_dai:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_dai_init-?act_tbl
		dc.w	y_dai_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_dai_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_dai_wait:
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_dai_init_tbl:
	dc.l	dai_pt	; PATTERN DATA ADDRESS
	dc.w	dai_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$40/2		; SPRITE H SIZE
	dc.b	42		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
dai_pt:
	dc.w	dai_pt00-dai_pt

dai_pt00:
; DAI              Hsize 064 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0e,$0000,$e0
	spno	$f4,$0e,$0800,$00

	endif
