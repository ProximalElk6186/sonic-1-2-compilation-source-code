
	xdef	y_chean
	xdef	chean_pt


*********************************************************
*							*
*	CHEAN						*
*							*
*********************************************************
init		set	0
wait		set	2
y_chean:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_chean_init-?act_tbl
		dc.w	y_chean_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_chean_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_chean_wait:
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_chean_init_tbl:
	dc.l	chean_pt	; PATTERN DATA ADDRESS
	dc.w	chain_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$18/2		; SPRITE H SIZE
	dc.b	9		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
chean_pt:
	dc.w	chean_pt00-chean_pt

chean_pt00:
; CHEAN            Hsize 024 Vsize 080
	dc.b	$00,$03

	spno	$c0,$05,$0000,$f4
	spno	$d0,$03,$0004,$fc
	spno	$f0,$0b,$0008,$f4
