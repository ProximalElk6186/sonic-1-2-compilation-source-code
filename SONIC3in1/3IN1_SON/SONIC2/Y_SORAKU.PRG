
	xdef	y_sorakumo
	xdef	sorakumo_pt


*********************************************************
*							*
*	sorakumo					*
*							*
*********************************************************
init		set	0
wait		set	2
y_sorakumo:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_sorakumo_init-?act_tbl
		dc.w	y_sorakumo_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_sorakumo_init:
		bsr	y_emy_init
		moveq	#$00,d0
		move.b	userflag(a0),d0
		subi.b	#sorakumo1_ia,d0
		move.w	?spd_tbl(pc,d0.w),xspeed(a0)
		lsr.w	#1,d0
		move.b	d0,patno(a0)
		rts
	?spd_tbl:
		dc.w	-$80,-$40,-$20
	;;;	even

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_sorakumo_wait:
		jsr	speedset2	;@@@		bsr	speedset2
		move.w	scrxspeed,d0
		add.w	d0,xposi(a0)
		bra	foutchk_10

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_sorakumo_init_tbl:
	dc.l	sorakumo_pt	; PATTERN DATA ADDRESS
	dc.w	sorakumo_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	6		; PRIORITY LEVEL
	dc.b	$60/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
sorakumo_pt:
	dc.w	sorakumo_pt00-sorakumo_pt
	dc.w	sorakumo_pt01-sorakumo_pt
	dc.w	sorakumo_pt02-sorakumo_pt
	dc.w	sorakumo_pt00-sorakumo_pt

sorakumo_pt00:
; 1                Hsize 080 Vsize 008
	dc.b	$00,$03

	spno	$fc,$0c,$0000,$d8
	spno	$fc,$0c,$0004,$f8
	spno	$fc,$04,$0008,$18

sorakumo_pt01:
; 2                Hsize 048 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$000a,$e8
	spno	$fc,$04,$000e,$08

sorakumo_pt02:
; 3                Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0010,$f8
