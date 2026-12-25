
	xdef	y_propera
	xdef	propera_pt


*********************************************************
*							*
*	propera						*
*							*
*********************************************************
init		set	0
wait		set	2
y_propera:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_propera_init-?act_tbl
		dc.w	y_propera_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_propera_init:
		bsr	y_emy_init
		bclr	#af_udrev,actflg(a0)
		beq.b	?ret
		clr.b	colino(a0)
	?ret:
		rts


	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_propera_wait:
		lea	propera_pg,a1
		jsr	patchg	;@@@		bsr	patchg
	; SET SOUND
		move.b	systemtimer+3,d0
		andi.b	#$1f,d0
		bne.b	?100
		moveq	#$de-$100,d0
		jsr	soundsetf	;@@@		bsr	soundsetf
	?100:
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_propera_init_tbl:
	dc.l	propera_pt	; PATTERN DATA ADDRESS
	dc.w	propera_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	40+$80		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
propera_pg:
	dc.w	propera_pg00-propera_pg
propera_pg00:
	dc.b	2-1	;timer
	dc.b	00,01,02,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
propera_pt:
	dc.w	propera_pt00-propera_pt
	dc.w	propera_pt01-propera_pt
	dc.w	propera_pt02-propera_pt

propera_pt00:
; 1                Hsize 008 Vsize 128
	dc.b	$00,$02

	spno	$c0,$03,$0000,$fc
	spno	$e0,$03,$1000,$fc

propera_pt01:
; 2                Hsize 008 Vsize 128
	dc.b	$00,$02

	spno	$e0,$03,$0000,$fc
	spno	$00,$03,$1000,$fc

propera_pt02:
; 3                Hsize 008 Vsize 128
	dc.b	$00,$02

	spno	$00,$03,$0000,$fc
	spno	$20,$03,$1000,$fc
