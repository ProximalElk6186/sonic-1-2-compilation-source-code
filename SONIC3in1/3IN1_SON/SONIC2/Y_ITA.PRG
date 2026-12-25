
	xdef	y_ita
	xdef	ita_pt


*********************************************************
*							*
*	ita						*
*							*
*********************************************************
init		set	0
ita0		set	2
ita1		set	4
ita2		set	6
timer_wk	set	$2a	;2:
timerb_wk	set	$2c	;2:
y_ita:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_ita_init-?act_tbl
		dc.w	y_ita_0-?act_tbl	;TEIKITEKI NI PATAPATA
		dc.w	y_ita_1-?act_tbl	;JET DE KAITEN
		dc.w	y_ita_2-?act_tbl	;NORUTO KAITEN
		dc.w	y_ita_3-?act_tbl	;YOKO NO PATAPATA

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_ita_init:
		moveq	#$00,d0
		move.b	#ita0_ia,d0
		bsr	y_emy_init2
		move.b	userflag(a0),d0
		andi.b	#$06,d0
		addq.b	#$02,d0
		move.b	d0,r_no0(a0)
		rts

	*************************************************
	*						*
	*	ITA0  [ TEIKITEKI NI PATAPATA ]		*
	*						*
	*************************************************
	y_ita_0:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?act_tbl:
		dc.w	y_ita_00-?act_tbl
		dc.w	y_ita_01-?act_tbl
		dc.w	y_ita_02-?act_tbl
		dc.w	y_ita_03-?act_tbl

	*** INITIAL ***
	y_ita_00:
		addq.b	#word,r_no1(a0)
		bra	set_random_time

	*** DEC TIMER  ***
	y_ita_01:
		bsr	ita_ride_chk
		move.b	systemtimer+3,d0
		andi.b	#$f0,d0
		cmp.b	userflag(a0),d0
		beq.b	?to_ita_02
;		subq.w	#$01,timer_wk(a0)
;		bmi.b	?to_ita_02
		rts
	?to_ita_02:
		addq.b	#word,r_no1(a0)
		clr.b	mstno(a0)
		bra	chk_ride_flg

	*** PATTERN CHANGE ***
	y_ita_02:
		lea	ita_pg,a1
		jmp	patchg	;@@@		bra	patchg

	*** 01 INITIAL ***
	y_ita_03:
		move.b	#$02,r_no1(a0)
		move.w	#$00c0,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	ITA1  [ JET DE KAITEN ]			*
	*						*
	*************************************************
	y_ita_1:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?act_tbl:
		dc.w	y_ita_00-?act_tbl
		dc.w	y_ita_10-?act_tbl
		dc.w	y_ita_11-?act_tbl

	*** CHECK RIDE ON ***
	y_ita_10:
		bsr	ita_ride_chk
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_ita_11
		rts
	?to_ita_11:
		addq.b	#word,r_no1(a0)
		move.b	#$20,timer_wk(a0)
		move.b	#$03,mstno(a0)
		clr.b	patcnt(a0)
		clr.b	pattim(a0)
		bsr	chk_ride_flg
		bsr	set_fire
	; SET SOUND
		moveq	#$dc-$100,d0
		jmp	soundset	;@@@		bra	soundset

	*** CHANGE PATTERN ***
	y_ita_11:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_ita_10
		lea	ita_pg,a1
		jmp	patchg	;@@@		bra	patchg
	?to_ita_10:
		move.b	#$02,r_no1(a0)
		clr.b	patno(a0)
		move.w	#$00c0,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	ITA2  [ NORUTO KAITEN ]			*
	*						*
	*************************************************
	y_ita_2:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?act_tbl:
		dc.w	y_ita_20-?act_tbl
		dc.w	y_ita_21-?act_tbl
		dc.w	y_ita_22-?act_tbl
		dc.w	y_ita_23-?act_tbl

	*** CHECK CDDAT ***
	y_ita_20:
		bsr	ita_ride_chk
		move.b	cddat(a0),d0
		andi.b	#$18,d0
		bne.b	?to_ita_21
		rts
	?to_ita_21:
		addq.b	#word,r_no1(a0)
		move.w	#$10,timer_wk(a0)
		rts

	*** DEC TIMER ***
	y_ita_21:
		bsr	ita_ride_chk
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_ita_22
		rts
	?to_ita_22:
		addq.b	#word,r_no1(a0)
		move.b	#$00,mstno(a0)
		bsr	chk_pl_dir
		bclr	#cd_right,cddat(a0)
		tst.w	d0
		bne.b	?100
		bset	#cd_right,cddat(a0)
	?100:
		bra	chk_ride_flg

	*** PATTERN CHANGE ***
	y_ita_22:
		lea	ita_pg,a1
		jmp	patchg	;@@@		bra	patchg

	*** 01 INITIAL ***
	y_ita_23:
		clr.b	r_no1(a0)
		rts

	*************************************************
	*						*
	*	ITA3  [ YOKO NO PATAPATA ]		*
	*						*
	*************************************************
	y_ita_3:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?act_tbl:
		dc.w	y_ita_30-?act_tbl
		dc.w	y_ita_31-?act_tbl
		dc.w	y_ita_02-?act_tbl
		dc.w	y_ita_03-?act_tbl

	*** INITIAL ***
	y_ita_30:
		addq.b	#word,r_no1(a0)
		move.b	#$02,patno(a0)
		bra	set_random_time

	*** DEC TIMER  ***
	y_ita_31:
		bsr	ita_ride_chkv
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_ita_02
		rts
	?to_ita_02:
		addq.b	#word,r_no1(a0)
		move.b	#$04,mstno(a0)
		bra	chk_ride_flg




*********************************************************
*							*
*	SET RANDOM TIME					*
*							*
*********************************************************
	set_random_time:
		move.b	userflag(a0),d0
		andi.w	#$00f0,d0
		move.b	d0,userflag(a0)
		move.w	d0,timer_wk(a0)
		rts

;		jsr	random
;		move.l	ranum,d0
;		andi.w	#$007f,d0
;		move.w	d0,timer_wk(a0)
;		move.w	d0,timerb_wk(a0)
;		rts

*********************************************************
*							*
*	CHECK RIDE					*
*							*
*********************************************************
ita_ride_chk:
	*** CHECK RIDE ***
		move.w	xposi(a0),-(sp)
		move.w	#($30+22)/2,d1
		move.w	#$08/2,d2
		move.w	#$04,d3
		move.w	(sp)+,d4
		jmp	atariridesub	;@@@		bra	atariridesub

ita_ride_chkv:
	*** CHECK RIDE ***
		move.w	xposi(a0),-(sp)
		move.w	#($08+22)/2,d1		; H SIZE
		move.w	#$30/2,d2		; V SIZE
		move.w	#$18,d3			; HIGH
		move.w	(sp)+,d4
		jmp	atariridesub	;@@@		bra	atariridesub

chk_ride_flg:
		move.b	cddat(a0),d0
		andi.b	#rideon_od+rideon2_od,d0
		beq.b	?ret
		bclr	#cd_rideon,cddat(a0)
		beq.b	?100
		lea	playerwk,a1
		bclr	#cd_rideon,cddat(a1)
		bset	#cd_jump,cddat(a1)
	?100:
		bclr	#cd_rideon2,cddat(a0)
		beq.b	?ret
		lea	playerwk2,a1
		bclr	#cd_rideon2,cddat(a1)
		bset	#cd_jump,cddat(a1)
	?ret:
		rts


*********************************************************
*							*
*	SET FIRE					*
*							*
*********************************************************
set_fire:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_fire_act,actno(a1)
		move.b	#fire_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
	?ret:
		rts

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_ita_init_tbl:
	dc.l	ita_pt	; PATTERN DATA ADDRESS
	dc.w	ita_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
ita_pg:
	dc.w	ita_pg00-ita_pg
	dc.w	ita_pg01-ita_pg
	dc.w	ita_pg02-ita_pg
	dc.w	ita_pg03-ita_pg
	dc.w	ita_pg04-ita_pg
	dc.w	ita_pg05-ita_pg
	dc.w	ita_pg06-ita_pg
ita_pg00:
	dc.b	4-1	;timer
	dc.b	01,02,-3,01
;;;	even
ita_pg01:
	dc.b	$40-1	;timer
	dc.b	02,-3,02
;;;	even
ita_pg02:
	dc.b	4-1	;timer
	dc.b	02,01,00,-6
;;;	even
ita_pg03:
	dc.b	2-1	;timer
	dc.b	00,01,02,03,-1
;;;	even
ita_pg04:
	dc.b	4-1	;timer
	dc.b	01,00,-3,05
;;;	even
ita_pg05:
	dc.b	$40-1	;timer
	dc.b	00,-3,06
;;;	even
ita_pg06:
	dc.b	4-1	;timer
	dc.b	00,01,02,-6
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
ita_pt:
	dc.w	ita_pt00-ita_pt
	dc.w	ita_pt01-ita_pt
	dc.w	ita_pt02-ita_pt
	dc.w	ita_pt03-ita_pt

ita_pt00:
; 1                Hsize 048 Vsize 008
	dc.b	$00,$02

	spno	$fc,$08,$0000,$e8
	spno	$fc,$08,$0800,$00

ita_pt01:
; 2                Hsize 032 Vsize 040
	dc.b	$00,$02

	spno	$ec,$06,$0003,$f0
	spno	$fc,$06,$1803,$00

ita_pt02:
; 3                Hsize 008 Vsize 048
	dc.b	$00,$02

	spno	$e8,$02,$0009,$fc
	spno	$00,$02,$1009,$fc

ita_pt03:
; 2                Hsize 032 Vsize 040
	dc.b	$00,$02

	spno	$ec,$06,$0803,$00
	spno	$fc,$06,$1003,$f0
