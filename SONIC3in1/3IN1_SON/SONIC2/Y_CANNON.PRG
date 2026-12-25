
	xdef	y_cannon
	xdef	cannon_pt


*********************************************************
*							*
*	cannon						*
*							*
*********************************************************
init		set	0
wait		set	2
shot_time	set	$60
timer_wk	set	$2a	;2:
y_cannon:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_cannon_init-?act_tbl
		dc.w	y_cannon_wait-?act_tbl
		dc.w	y_cannon_shot-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_cannon_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_cannon_wait:
		tst.b	actflg(a0)
		bpl.b	?100
		bsr	chk_pl_dir
		tst.w	d1
		beq.b	?100
		addi.w	#$60,d2
		cmpi.w	#$60*2,d2
		bcs.b	?to_shot
	?100:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_shot:
		addq.b	#word,r_no0(a0)
		move.w	#$0002,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_cannon_shot:
		bsr	chk_pl_dir
		moveq	#$00,d6
		addi.w	#$20,d2
		cmpi.w	#$20*2,d2
		bcs.b	?100
		move.w	d0,d6		
		lsr.w	#1,d6
		addq.w	#$01,d6
	?100:
		move.b	d6,patno(a0)
		subq.w	#$01,timer_wk(a0)
		bne.b	?200
		move.w	#shot_time,timer_wk(a0)
		bsr	set_canshot
	?200:
		jmp	frameoutchk	;@@@		bra	frameoutchk


*********************************************************
*							*
*	SET CANNON SHOT					*
*							*
*********************************************************
set_canshot:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_shot_act,actno(a1)
		move.b	#03,patno(a1)
		move.b	#canshot_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		lea	canshot_move_sub,a2
		move.l	a2,move_prg_wk(a1)
		moveq	#$00,d0
		move.b	patno(a0),d0
		lsl.w	#2,d0
		lea	?ofs_tbl(pc,d0.w),a2
		move.b	(a2)+,d0
		ext.w	d0
		add.w	d0,xposi(a1)
		move.b	(a2)+,d0
		ext.w	d0
		add.w	d0,yposi(a1)
		move.b	(a2)+,xspeed(a1)
		move.b	(a2)+,yspeed(a1)
	?ret:
		rts
	?ofs_tbl:
	; H OFFSET , V OFFSET , H SPEED , V SPEED
		dc.b	$00,$18,$00,$01
		dc.b	$ef,$10,$ff,$01
		dc.b	$11,$10,$01,$01



*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_cannon_init_tbl:
	dc.l	cannon_pt	; PATTERN DATA ADDRESS
	dc.w	cannon_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
canshot_pg:
	dc.w	canshot_pg00-canshot_pg
canshot_pg00:
	dc.b	3-1	;timer
	dc.b	03,04,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
cannon_pt:
	dc.w	cannon_pt00-cannon_pt
	dc.w	cannon_pt01-cannon_pt
	dc.w	cannon_pt02-cannon_pt
	dc.w	cannon_pt03-cannon_pt
	dc.w	cannon_pt04-cannon_pt

cannon_pt00:
; BACE             Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$07,$e000,$f0
	spno	$f0,$07,$e008,$00
	spno	$0e,$00,$e010,$f8
	spno	$0e,$00,$e011,$00

cannon_pt01:
; BACE             Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0,$07,$e000,$f0
	spno	$f0,$07,$e008,$00
	spno	$04,$05,$e012,$eb

cannon_pt02:
; BACE             Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0,$07,$e000,$f0
	spno	$f0,$07,$e008,$00
	spno	$04,$05,$e812,$05

cannon_pt03:
; TAMA1            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8016,$fc

cannon_pt04:
; TAMA2            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8017,$fc
