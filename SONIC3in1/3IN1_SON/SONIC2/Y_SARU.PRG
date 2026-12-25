
	xdef	y_saru
	xdef	saru_pt


*********************************************************
*							*
*	saru						*
*							*
*********************************************************
init		set	0
wait		set	2
move		set	4
shot		set	6
wait_time	set	$10
timer_wk	set	$2a	;1:
move_cnt_wk	set	$2c	;2:
shot_cnt_wk	set	$2e	;1:
y_saru:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_saru_init-?act_tbl
		dc.w	y_saru_wait-?act_tbl
		dc.w	y_saru_move-?act_tbl
		dc.w	y_saru_shot-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_saru_init:
		bsr	y_emy_init
		move.b	#wait_time,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_saru_wait:
		bsr	chk_pl_dir
		bclr	#cd_right,actflg(a0)
		bclr	#cd_right,cddat(a0)
		tst.w	d0
		beq.b	?100
		bset	#cd_right,actflg(a0)
		bset	#cd_right,cddat(a0)
	?100:
		addi.w	#$60,d2
		cmpi.w	#$60*2,d2
		bcc.b	?200
		tst.b	shot_cnt_wk(a0)
		beq.b	?to_shot
		subq.b	#$01,shot_cnt_wk(a0)
	?200:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_move
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_move:
		addq.b	#word,r_no0(a0)
		bsr	saru_move_init
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_shot:
		move.b	#shot,r_no0(a0)
		move.b	#$01,patno(a0)
		move.b	#$08,timer_wk(a0)
		move.b	#$20,shot_cnt_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	saru_move_init:
		move.w	move_cnt_wk(a0),d0
		cmpi.w	#$0c,d0
		bcs.b	?200
		moveq	#$00,d0
	?200:
		lea	?cnt_tbl(pc,d0.w),a1
		addq.w	#$02,d0
		move.w	d0,move_cnt_wk(a0)
		move.b	(a1)+,yspeed(a0)
		move.b	(a1)+,timer_wk(a0)
		rts
	?cnt_tbl:
		dc.b	-$01,4*8
		dc.b	$01,3*8
		dc.b	-$01,2*8
		dc.b	$01,5*8
		dc.b	-$01,4*8
		dc.b	$01,2*8

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_saru_move:
		subq.b	#$01,timer_wk(a0)
		beq.b	?to_wait
		jsr	speedset2	;@@@		bsr	speedset2
		lea	saru_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_wait:
		subq.b	#word,r_no0(a0)
		move.b	#wait_time,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_saru_shot:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?act_tbl:
		dc.w	y_saru_shot0-?act_tbl
		dc.w	y_saru_shot1-?act_tbl

	y_saru_shot0:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_shot1
		rts
	?to_shot1:
		addq.b	#word,r_no1(a0)
		move.b	#$08,timer_wk(a0)
		move.b	#$02,patno(a0)
		bra	set_sarushot

	y_saru_shot1:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_move
		rts
	?to_move:
		clr.b	r_no1(a0)
		move.b	#move,r_no0(a0)
		move.b	#$08,timer_wk(a0)
		bra	saru_move_init

	*************************************************
	*						*
	*	SET SARU SHOT				*
	*						*
	*************************************************
	set_sarushot:
		jsr	actwkchk	;@@@		bsr	actwkchk
		bne.b	?ret
		move.b	#y_shot_act,actno(a1)
		move.b	#$03,patno(a1)
		move.b	#sarushot_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addi.w	#-$000d,yposi(a1)
		moveq	#$00,d0
		btst	#cd_right,actflg(a0)
		bne.b	?100
		moveq	#$04,d0
	?100:
		lea	?posi_tbl(pc,d0.w),a2
		move.w	(a2)+,d0
		add.w	d0,xposi(a1)
		move.w	(a2)+,xspeed(a1)
		move.w	#-$0100,yspeed(a1)
		lea	sarushot_move_sub,a2
		move.l	a2,move_prg_wk(a1)
	?ret:
		rts
	?posi_tbl:
		dc.w	-$000b,$0100
		dc.w	$000b,-$0100

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_saru_init_tbl:
	dc.l	saru_pt	; PATTERN DATA ADDRESS
	dc.w	saru_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$18/2		; SPRITE H SIZE
	dc.b	9		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
saru_pg:
	dc.w	saru_pg00-saru_pg
	dc.w	saru_pg01-saru_pg
saru_pg00:
	dc.b	06-1	;timer
	dc.b	00,01,-1
;;;	even
saru_pg01:
	dc.b	10-1	;timer
	dc.b	01,02,01,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
saru_pt:
	dc.w	saru_pt00-saru_pt
	dc.w	saru_pt01-saru_pt
	dc.w	saru_pt02-saru_pt
	dc.w	sarushot_pt00-saru_pt

saru_pt00:
; SARU1            Hsize 032 Vsize 048
	dc.b	$00,$04

	spno	$00,$05,$001a,$fe
	spno	$f0,$09,$0000,$fc
	spno	$00,$0d,$0006,$f4
	spno	$10,$01,$000e,$0c

saru_pt01:
; SARU2            Hsize 032 Vsize 048
	dc.b	$00,$04

	spno	$00,$05,$001e,$fe
	spno	$f0,$09,$0000,$fc
	spno	$00,$0d,$0010,$f4
	spno	$10,$01,$0018,$0c

saru_pt02:
; SARU3            Hsize 032 Vsize 048
	dc.b	$00,$04

	spno	$f8,$01,$0022,$07
	spno	$f0,$09,$0000,$fc
	spno	$00,$0d,$0010,$f4
	spno	$10,$01,$0018,$0c

sarushot_pt00:
; MANGO            Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f8,$01,$4024,$f8
	spno	$f8,$01,$4824,$00

