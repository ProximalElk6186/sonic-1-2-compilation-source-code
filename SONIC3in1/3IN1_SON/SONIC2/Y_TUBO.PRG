
	xdef	y_tuboh
	xdef	y_tubov
	xdef	tubo_pt


*********************************************************
*							*
*	TUBO						*
*							*
*********************************************************
init		set	0
move		set	2
shot		set	4
move_time	set	$80
timer_wk	set	$2a	;1:
shot_wk		set	$2b	;1:
y_tuboh:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_tuboh_init-?act_tbl
		dc.w	y_tuboh_move-?act_tbl
		dc.w	y_tuboh_shot-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_tuboh_init:
		bsr	y_emy_init
		move.w	#-$0040,xspeed(a0)
		move.w	#move_time,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_tuboh_move:
	*** CHECK SHOT ***
		tst.b	shot_wk(a0)
		beq.b	?100
		subq.b	#$01,shot_wk(a0)
		bra	?200
	?100:
		bsr	chk_pl_dir
		addi.w	#$60,d2		
		cmpi.w	#$60*2,d2		
		bcs.b	?to_shot
	?200:

	*** CHECK SPEED ***
		subq.b	#$01,timer_wk(a0)
		bne.b	?300
		move.w	#move_time,timer_wk(a0)
		neg.w	xspeed(a0)
	?300:
		jsr	speedset2	;@@@		bsr	speedset2
		lea	tuboh_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_shot:
		addq.b	#word,r_no0(a0)
		move.b	#40,shot_wk(a0)
		move.b	#$02,patno(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	
	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_tuboh_shot:
		subq.b	#$01,shot_wk(a0)
		bmi.b	?to_move
		cmpi.b	#20,shot_wk(a0)
		bne.b	?100
		bsr	set_tubohshot
	?100:
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?to_move:
		subq.b	#word,r_no0(a0)
		move.b	#$40,shot_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	TUBO						*
*							*
*********************************************************
init		set	0
move		set	2
shot		set	4
y_tubov:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_tubov_init-?act_tbl
		dc.w	y_tubov_move-?act_tbl
		dc.w	y_tubov_shot-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_tubov_init:
		bsr	y_emy_init
		move.w	#-$0040,yspeed(a0)
		move.w	#move_time,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_tubov_move:
	*** CHECK SHOT ***
		tst.b	shot_wk(a0)
		beq.b	?100
		subq.b	#$01,shot_wk(a0)
		bra	?200
	?100:
		bsr	chk_pl_dir
		addi.w	#$60,d2		
		cmpi.w	#$60*2,d2		
		bcs.b	?to_shot
	?200:

	*** CHECK SPEED ***
		subq.b	#$01,timer_wk(a0)
		bne.b	?300
		move.w	#move_time,timer_wk(a0)
		neg.w	yspeed(a0)
	?300:
		jsr	speedset2	;@@@		bsr	speedset2
		lea	tubov_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_shot:
		addq.b	#word,r_no0(a0)
		move.b	#40,shot_wk(a0)
		move.b	#$05,patno(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	
	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_tubov_shot:
		subq.b	#$01,shot_wk(a0)
		bmi.b	?to_move
		cmpi.b	#20,shot_wk(a0)
		bne.b	?100
		bsr	set_tubovshot
	?100:
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?to_move:
		subq.b	#word,r_no0(a0)
		move.b	#$40,shot_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk


*********************************************************
*							*
*	SET TUBO H SHOT					*
*							*
*********************************************************
set_tubohshot:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_shot_act,actno(a1)
		move.b	#06,patno(a1)
		move.b	#tuboshot_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	#-$0300,yspeed(a1)
		move.w	#$0100,d1
		lea	playerwk,a2
		move.w	xposi(a0),d0
		cmp.w	xposi(a2),d0
		bcs.b	?100
		neg.w	d1
	?100:
		move.w	d1,xspeed(a1)
		lea	tuboshot_move_sub,a2
		move.l	a2,move_prg_wk(a1)
	?ret:
		rts

*********************************************************
*							*
*	SET TUBO V SHOT					*
*							*
*********************************************************
set_tubovshot:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_shot_act,actno(a1)
		move.b	#06,patno(a1)
		move.b	#tuboshot_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.w	#$0300,d1
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		neg.w	d1
	?100:
		move.w	d1,xspeed(a1)
		lea	tuboshot_move_sub,a2
		move.l	a2,move_prg_wk(a1)
	?ret:
		rts


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_tubo_init_tbl:
	dc.l	tubo_pt		; PATTERN DATA ADDRESS
	dc.w	tubo_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	11		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
tuboh_pg:
	dc.w	tuboh_pg00-tuboh_pg
tuboh_pg00:
	dc.b	10-1	;timer
	dc.b	00,01,-1
;;;	even

tubov_pg:
	dc.w	tubov_pg00-tubov_pg
tubov_pg00:
	dc.b	10-1	;timer
	dc.b	03,04,-1
;;;	even

tuboshot_pg:
	dc.w	tuboshot_pg00-tuboshot_pg
tuboshot_pg00:
	dc.b	4-1	;timer
	dc.b	06,07,-1
;;;	even



*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
tubo_pt:
	dc.w	tuboh_pt00-tubo_pt
	dc.w	tuboh_pt01-tubo_pt
	dc.w	tuboh_pt02-tubo_pt
	dc.w	tubov_pt00-tubo_pt
	dc.w	tubov_pt01-tubo_pt
	dc.w	tubov_pt02-tubo_pt
	dc.w	tuboshot_pt00-tubo_pt
	dc.w	tuboshot_pt01-tubo_pt

tuboh_pt00:
; 1                Hsize 048 Vsize 024
	dc.b	$00,$04

	spno	$f4,$00,$0000,$f8
	spno	$fc,$09,$0001,$e8
	spno	$f4,$00,$0800,$00
	spno	$fc,$09,$0801,$00

tuboh_pt01:
; 2                Hsize 048 Vsize 024
	dc.b	$00,$04

	spno	$f4,$00,$0000,$f8
	spno	$fc,$09,$0007,$e8
	spno	$f4,$00,$0800,$00
	spno	$fc,$09,$0807,$00

tuboh_pt02:
; 3                Hsize 048 Vsize 024
	dc.b	$00,$04

	spno	$f4,$04,$000d,$f0
	spno	$fc,$09,$0001,$e8
	spno	$f4,$04,$080d,$00
	spno	$fc,$09,$0801,$00

tubov_pt00:
; 90R1             Hsize 024 Vsize 048
	dc.b	$00,$04

	spno	$e8,$06,$000f,$f4
	spno	$f8,$00,$0015,$04
	spno	$00,$06,$100f,$f4
	spno	$00,$00,$1015,$04

tubov_pt01:
; 90R2             Hsize 024 Vsize 048
	dc.b	$00,$04

	spno	$e8,$06,$0016,$f4
	spno	$f8,$00,$0015,$04
	spno	$00,$06,$1016,$f4
	spno	$00,$00,$1015,$04

tubov_pt02:
; 90R3             Hsize 024 Vsize 048
	dc.b	$00,$04

	spno	$e8,$06,$000f,$f4
	spno	$f0,$01,$001c,$04
	spno	$00,$06,$100f,$f4
	spno	$00,$01,$101c,$04

tuboshot_pt00:
; TAMA1            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$001e,$fc

tuboshot_pt01:
; TAMA2            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$001f,$fc
