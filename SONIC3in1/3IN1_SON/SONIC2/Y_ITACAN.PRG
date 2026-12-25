
	xdef	y_itacan
	xdef	itacan_pt


*********************************************************
*							*
*	ITACAN						*
*							*
*********************************************************
init		set	0
wait		set	2
ptchg		set	4
winit		set	6
timer_wk	set	$2a	;2:
timerb_wk	set	$2c	;2:
y_itacan:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_itacan_init-?act_tbl
		dc.w	y_itacan_wait-?act_tbl
		dc.w	y_itacan_ptchg-?act_tbl
		dc.w	y_itacan_ride-?act_tbl
		dc.w	y_itacan_ptchg-?act_tbl
		dc.w	y_itacan_winit-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_itacan_init:
		moveq	#$00,d0
		move.b	#itacan_ia,d0
		bsr	y_emy_init2
		bra	set_random_time

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_itacan_wait:
		move.b	systemtimer+3,d0
		andi.b	#$f0,d0
		cmp.b	userflag(a0),d0
		beq.b	?to_ptchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_ptchg:
		addq.b	#word,r_no0(a0)
		clr.b	mstno(a0)
		move.w	#$a0,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	PATTERN CHANGE				*
	*						*
	*************************************************
	y_itacan_ptchg:
		lea	itacan_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	RIDE					*
	*						*
	*************************************************
	y_itacan_ride:
		subq.w	#$01,timer_wk(a0)
		beq.b	?to_ptchg
		bsr	itacan_ride_chk
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_ptchg:
		addq.b	#word,r_no0(a0)
		move.b	#01,mstno(a0)
		bsr	chk_ride_flg
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	WAIT INITIAL				*
	*						*
	*************************************************
	y_itacan_winit:
		move.b	#wait,r_no0(a0)
		move.w	#$0040,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	CHECK RIDE					*
*							*
*********************************************************
itacan_ride_chk:
		move.b	patno(a0),d0
		cmpi.b	#$03,d0
		beq.b	?100
		cmpi.b	#$04,d0
		bne.w	chk_ride_flg
	?100:
	*** CHECK RIDE ***
		move.w	xposi(a0),-(sp)
		move.w	#($30+22)/2,d1
		move.w	#$30/2,d2
		move.w	#$19,d3
		move.w	(sp)+,d4
		jmp	ridechksub	;@@@		bra	ridechksub


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_itacan_init_tbl:
	dc.l	itacan_pt	; PATTERN DATA ADDRESS
	dc.w	itacan_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$30/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
itacan_pg:
	dc.w	itacan_pg00-itacan_pg
	dc.w	itacan_pg01-itacan_pg
itacan_pg00:
	dc.b	6-1	;timer
	dc.b	00,01,02,03,-4
;;;	even
itacan_pg01:
	dc.b	6-1	;timer
	dc.b	03,02,01,00,-4
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
itacan_pt:
	dc.w	itacan_pt00-itacan_pt
	dc.w	itacan_pt01-itacan_pt
	dc.w	itacan_pt02-itacan_pt
	dc.w	itacan_pt03-itacan_pt
	dc.w	itacan_pt04-itacan_pt

itacan_pt00:
; 1                Hsize 064 Vsize 016
	dc.b	$00,$02

	spno	$e8,$09,$0000,$e8
	spno	$e8,$09,$0006,$00

itacan_pt01:
; 2                Hsize 064 Vsize 016
	dc.b	$00,$02

	spno	$e8,$09,$000c,$e8
	spno	$e8,$09,$0012,$00

itacan_pt02:
; 3                Hsize 064 Vsize 016
	dc.b	$00,$02

	spno	$e8,$09,$0018,$e8
	spno	$e8,$09,$0818,$00

itacan_pt03:
; 4                Hsize 064 Vsize 024
	dc.b	$00,$02

	spno	$e8,$0e,$001e,$e0
	spno	$e8,$0e,$081e,$00

itacan_pt04:
; 5                Hsize 064 Vsize 024
	dc.b	$00,$02

	spno	$e8,$0e,$002a,$e0
	spno	$e8,$0e,$082a,$00
