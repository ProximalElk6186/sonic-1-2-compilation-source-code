
	xdef	y_fan
	xdef	fan_pt


*********************************************************
*							*
*	fan						*
*							*
*********************************************************
init		set	0
fan0		set	2
	move0:		set	0
	move1:		set	2
	wait:		set	4
fan1		set	4
move_time	set	$100
timer_wk	set	$2a	;2:
direccnt	equ	$2c	;1: direction counter
direcspd	equ	$2d	;1: direction speed
y_fan:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_fan_init-?act_tbl
		dc.w	y_fan_fan0-?act_tbl
		dc.w	y_fan_fan1-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_fan_init:
		bsr	y_emy_init
;		bsr	set_random_time
		move.b	#$04,mstno(a0)
		move.b	userflag(a0),d0
		subi.b	#fan0_ia-2,d0
		move.b	d0,r_no0(a0)
		rts

	*************************************************
	*						*
	*	FAN 0					*
	*						*
	*************************************************
	y_fan_fan0:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		lea	fan_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?act_tbl:
		dc.w	y_fan_move0-?act_tbl
;		dc.w	y_fan_move1-?act_tbl

	y_fan_move0:
		bra	chk_fan_move

		ifnz	0
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_move1
		rts
	?to_move1:
		addq.b	#word,r_no1(a0)
		move.b	#$05,mstno(a0)
		move.w	#move_time,timer_wk(a0)
		rts

	y_fan_move1:
		bsr	chk_fan_move
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_move0
		rts
	?to_move0:
		subq.b	#word,r_no1(a0)
		clr.b	mstno(a0)
		move.w	#move_time,timer_wk(a0)
		rts
		endif

	*************************************************
	*						*
	*	FAN 1					*
	*						*
	*************************************************
	y_fan_fan1:
		lea	fan_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk



*********************************************************
*							*
*	CHACK FAN					*
*							*
*********************************************************
chk_fan_move:
		cmpi.b	#$04,mstno(a0)
		bne.b	?ret

		lea	playerwk,a1
		bsr.w	?100
		lea	playerwk2,a1
	?100:
		move.w	xposi(a1),d0
		sub.w	xposi(a0),d0
		addi.w	#08*8,d0
		cmpi.w	#16*8,d0
		bcc.b	?ret

		moveq	#0,d1
		move.b	sysdirec5,d1
		add.w	yposi(a1),d1
		addi.w	#12*8,d1
		sub.w	yposi(a0),d1
		bcs.b	?ret
		cmpi.w	#18*8,d1
		bcc.b	?ret
		subi.w	#12*8,d1
		bcs.b	?200
		not.w	d1
		add.w	d1,d1
	?200:
		addi.w	#12*8,d1
		neg.w	d1
		asr.w	#4,d1
		add.w	d1,yposi(a1)
		bset.b	#cd_jump,cddat(a1)
		move.w	#0,yspeed(a1)
		move.w	#1,mspeed(a1)
		tst.b	direc+1(a1)
		bne.b	?ret
		move.b	#1,direc+1(a1)
		move.b	#15,mstno(a1)
		move.b	#128-1,direccnt(a1)
		move.b	#8,direcspd(a1)
	?ret:
		rts

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_fan_init_tbl:
	dc.l	fan_pt		; PATTERN DATA ADDRESS
	dc.w	fan_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$80/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
fan_pg:
	dc.w	fan_pg00-fan_pg
	dc.w	fan_pg01-fan_pg
	dc.w	fan_pg02-fan_pg
	dc.w	fan_pg03-fan_pg
	dc.w	fan_pg04-fan_pg
	dc.w	fan_pg05-fan_pg
	dc.w	fan_pg06-fan_pg
	dc.w	fan_pg07-fan_pg
	dc.w	fan_pg08-fan_pg
	dc.w	fan_pg09-fan_pg
fan_pg00:
	dc.b	8-1	;timer
	dc.b	00,01,02,03,04,05,-3,01
;;;	even
fan_pg01:
	dc.b	5-1	;timer
	dc.b	00,01,02,03,04,-3,02
;;;	even
fan_pg02:
	dc.b	4-1	;timer
	dc.b	05,00,01,02,-3,03
;;;	even
fan_pg03:
	dc.b	3-1	;timer
	dc.b	03,04,05,-3,04
;;;	even
fan_pg04:
	dc.b	2-1	;timer
	dc.b	00,01,02,03,04,05,-1
;;;	even
fan_pg05:
	dc.b	3-1	;timer
	dc.b	05,04,03,-3,06
;;;	even
fan_pg06:
	dc.b	4-1	;timer
	dc.b	02,01,00,05,-3,07
;;;	even
fan_pg07:
	dc.b	5-1	;timer
	dc.b	04,03,02,01,00,-3,8
;;;	even
fan_pg08:
	dc.b	8-1	;timer
	dc.b	05,04,03,02,01,00,-3,9
;;;	even
fan_pg09:
	dc.b	$7f-1	;timer
	dc.b	00,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
fan_pt:
	dc.w	fan_pt00-fan_pt
	dc.w	fan_pt01-fan_pt
	dc.w	fan_pt02-fan_pt
	dc.w	fan_pt03-fan_pt
	dc.w	fan_pt04-fan_pt
	dc.w	fan_pt05-fan_pt

fan_pt00:
; 1                Hsize 128 Vsize 008
	dc.b	$00,$04

	spno	$fc,$0c,$0000,$c0
	spno	$fc,$08,$0004,$e0
	spno	$fc,$08,$0007,$08
	spno	$fc,$0c,$000a,$20

fan_pt01:
; 2                Hsize 128 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$000e,$d8
	spno	$fc,$0c,$0012,$08

fan_pt02:
; 3                Hsize 128 Vsize 008
	dc.b	$00,$02

	spno	$fc,$08,$0016,$e8
	spno	$fc,$04,$0019,$08

fan_pt03:
; 4                Hsize 128 Vsize 008
	dc.b	$00,$02

	spno	$fc,$04,$001b,$f0
	spno	$fc,$04,$081b,$00

fan_pt04:
; 5                Hsize 128 Vsize 008
	dc.b	$00,$02

	spno	$fc,$04,$0819,$e8
	spno	$fc,$08,$0816,$00

fan_pt05:
; 6                Hsize 128 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$0812,$d8
	spno	$fc,$0c,$080e,$08
