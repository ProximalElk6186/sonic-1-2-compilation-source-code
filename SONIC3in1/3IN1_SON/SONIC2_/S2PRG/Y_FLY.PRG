
	xdef	y_fly
	xdef	fly_pt

*********************************************************
*							*
*	FLY						*
*							*
*********************************************************
init		set	0
wait0		set	2
move		set	4
wait1		set	6
fout		set	8
wait_time	set	$10
move_time	set	$60
move_cnt	set	$04
timer_wk	set	$2a	;1:
mcnt_wk		set	$2b	;1:
y_fly:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	.act_tbl(pc,d0.w),d1
		jmp	.act_tbl(pc,d1.w)
	.act_tbl:
		dc.w	y_fly_init-.act_tbl
		dc.w	y_fly_wait0-.act_tbl
		dc.w	y_fly_move-.act_tbl
		dc.w	y_fly_wait1-.act_tbl
		dc.w	y_fly_fout-.act_tbl

	;*************************************************
	;*						*
	;*	INITIAL					*
	;*						*
	;*************************************************
	y_fly_init:
		bsr	y_emy_init
		move.b	#wait_time,timer_wk(a0)
		move.b	#move_cnt,mcnt_wk(a0)
		rts

	;*************************************************
	;*						*
	;*	WAIT					*
	;*						*
	;*************************************************
	y_fly_wait0:
		tst.b	actflg(a0)
		bmi.s	fly_to_move
		bra	y_fly_wait00
	y_fly_wait1:
		subq.b	#$01,timer_wk(a0)
		bmi.s	fly_to_move
	y_fly_wait00:
		lea	fly_pg,a1
		jsr	patchg
		jmp	frameoutchk
	fly_to_move:
		subq.b	#$01,mcnt_wk(a0)
		bpl.s	.100
		move.b	#fout,r_no0(a0)
		bclr	#cd_left,cddat(a0)
		clr.w	yspeed(a0)
		move.w	#-$0200,xspeed(a0)
		move.w	#-$0200,yspeed(a0)
		bra	y_fly_fout
	.100:
		move.b	#move,r_no0(a0)
		move.w	#-$0100,yspeed(a0)
		move.b	#move_time,timer_wk(a0)

	;*************************************************
	;*						*
	;*	MOVE					*
	;*						*
	;*************************************************
	y_fly_move:
		subq.b	#$01,timer_wk(a0)
		bmi.s	.to_wait

	;*** CHECK DIRECTION ***
		bsr	chk_pl_dir

	;*** CHECK REVERCE ***
		bclr	#cd_left,cddat(a0)
		tst.w	d0
		beq.s	.100
		bset	#cd_right,cddat(a0)
	.100:

	;*** ADD SPEED ***
		move.w	.speed_tbl(pc,d0.w),d2
		add.w	d2,xspeed(a0)
		move.w	.speed_tbl(pc,d1.w),d2
		add.w	d2,yspeed(a0)
		move.w	#$0200,d0
		move.w	d0,d1
		bsr	chk_max_speed
		jsr	speedset2

	;*** CHANGE PATTERN ***
		lea	fly_pg,a1
		jsr	patchg
		jmp	frameoutchk

	.speed_tbl:
		dc.w	-$0010,$0010

	.to_wait:
		move.b	#wait1,r_no0(a0)

		jsr	random
		move.l	ranum,d0
		andi.b	#$1f,d0
		move.b	d0,timer_wk(a0)
		bsr	clr_speed
		lea	fly_pg,a1
		jsr	patchg
		jmp	frameoutchk

	;*************************************************
	;*						*
	;*	FRAME OUT				*
	;*						*
	;*************************************************
	y_fly_fout:
		jsr	speedset2
	;*** CHANGE PATTERN ***
		lea	fly_pg,a1
		jsr	patchg
		jmp	frameoutchk


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_fly_init_tbl:
	dc.l	fly_pt		; PATTERN DATA ADDRESS
	dc.w	fly_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$18/2		; SPRITE H SIZE
	dc.b	11		; COLLISION DATA


*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
fly_pg:
	dc.w	fly_pg00-fly_pg
fly_pg00:
	dc.b	2-1	;timer
	dc.b	00,01,-1
	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
fly_pt:
	dc.w	fly_pt00-fly_pt
	dc.w	fly_pt01-fly_pt

fly_pt00:
; FLY-1            Hsize 024 Vsize 016
	dc.b	$00,$02

	spno	$f8,$08,$0000,$f4
	spno	$00,$08,$0003,$f4

fly_pt01:
; FLY-2            Hsize 024 Vsize 016
	dc.b	$00,$02

	spno	$f8,$08,$0006,$f4
	spno	$00,$08,$0003,$f4


