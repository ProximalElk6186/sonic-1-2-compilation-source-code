
	xdef	y_elevator
	xdef	elevator_pt


*********************************************************
*							*
*	ELEVATOR					*
*							*
*********************************************************
init		set	0
set		set	2
move		set	4
timer_wk	set	$2a	;2:
time_cnt_wk	set	$2c	;2:
y_elevator:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_elevator_init-?act_tbl
		dc.w	y_elevator_set-?act_tbl
		dc.w	y_elevator_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_elevator_init:
		addq.b	#word,r_no0(a0)
		move.w	#$01,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	SET					*
	*						*
	*************************************************
	y_elevator_set:
		subq.w	#$01,timer_wk(a0)
		bne.b	?100
		move.w	#$40,timer_wk(a0)
		bsr	set_elevator		
	?100:
		jmp	frameoutchkn	;@@@		bra	frameoutchkn

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_elevator_move:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?act_tbl:
		dc.w	y_elevator_move0-?act_tbl
		dc.w	y_elevator_move1-?act_tbl
		dc.w	y_elevator_move2-?act_tbl
		dc.w	y_elevator_move3-?act_tbl
		dc.w	y_elevator_move4-?act_tbl

	y_elevator_move0:
		bsr	y_emy_init
		move.b	#02,patno(a0)
		subq.b	#word,r_no0(a0)
		addq.b	#word,r_no1(a0)
		move.w	#$c8-1,timer_wk(a0)
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		move.w	#$1c8-1,timer_wk(a0)
	?100:
		moveq	#$00,d0
		move.b	userflag(a0),d0
		subi.b	#elevatoru_ia,d0
		move.b	d0,userflag(a0)
		move.w	?spd_tbl(pc,d0.w),yspeed(a0)
		rts
	?spd_tbl:
		dc.w	-$0100,$0100

	y_elevator_move1:
		lea	elevator_pg,a1
		jmp	patchg	;@@@		bra	patchg

	y_elevator_move2:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_move3
		bra	ele_ride_chk
	?to_move3:
		addq.b	#word,r_no1(a0)
		move.b	#$01,mstno(a0)
		rts

	y_elevator_move3:
		lea	elevator_pg,a1
		jmp	patchg	;@@@		bra	patchg

	y_elevator_move4:
		bsr	chk_ride_flg
		bra	frameout_	;@@@		bra	frameout





*********************************************************
*							*
*	CHECK RIDE					*
*							*
*********************************************************
ele_ride_chk:
	*** CHECK RIDE ***
		move.w	xposi(a0),-(sp)
		jsr	speedset2	;@@@		bsr	speedset2
		move.w	#($30+22)/2,d1
		move.w	#$08/2,d2
		move.w	#$05,d3
		move.w	(sp)+,d4
		jmp	ridechksub	;@@@		bra	ridechksub

*********************************************************
*							*
*	SET ELEVATOR					*
*							*
*********************************************************
set_elevator:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_elevator_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	#move,r_no0(a1)
		move.b	userflag(a0),userflag(a1)
		move.b	actflg(a0),actflg(a1)
	?ret:
		rts

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_elevator_init_tbl:
	dc.l	elevator_pt	; PATTERN DATA ADDRESS
	dc.w	elevator_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$30/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
elevator_pg:
	dc.w	elevator_pg00-elevator_pg
	dc.w	elevator_pg01-elevator_pg
elevator_pg00:
	dc.b	4-1	;timer
	dc.b	02,01,00,-6
;;;	even
elevator_pg01:
	dc.b	2-1	;timer
	dc.b	00,01,02,-6
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
elevator_pt:
	dc.w	elevator_pt00-elevator_pt
	dc.w	elevator_pt01-elevator_pt
	dc.w	elevator_pt02-elevator_pt

elevator_pt00:
; 1                Hsize 048 Vsize 008
	dc.b	$00,$02

	spno	$fc,$08,$0000,$e8
	spno	$fc,$08,$0003,$00

elevator_pt01:
; 2                Hsize 048 Vsize 008
	dc.b	$00,$02

	spno	$fc,$08,$0006,$e8
	spno	$fc,$08,$0806,$00

elevator_pt02:
; 3                Hsize 048 Vsize 008
	dc.b	$00,$02

	spno	$fc,$08,$0009,$e8
	spno	$fc,$08,$0809,$00
