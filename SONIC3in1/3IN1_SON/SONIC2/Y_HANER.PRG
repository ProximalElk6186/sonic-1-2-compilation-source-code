
	xdef	y_haner
	xdef	haner_pt


*********************************************************
*							*
*	HANER						*
*							*
*********************************************************
init		set	0
wait		set	2
y_haner:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_haner_init-?act_tbl
		dc.w	y_haner_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_haner_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_haner_wait:
		lea	haner_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_haner_init_tbl:
	dc.l	haner_pt	; PATTERN DATA ADDRESS
	dc.w	haner_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	4		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
haner_pg:
	dc.w	haner_pg00-haner_pg
haner_pg00:
	dc.b	2-1	;timer
	dc.b	00,01,02,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
haner_pt:
	dc.w	haner_pt00-haner_pt
	dc.w	haner_pt01-haner_pt
	dc.w	haner_pt02-haner_pt

haner_pt00:
; 1                Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$0000,$fc

haner_pt01:
; 2                Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$0004,$fc

haner_pt02:
; 3                Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$0008,$fc
