
	xdef	y_gamera
	xdef	y_kogame
	xdef	y_jet
	xdef	gamera_pt

*********************************************************
*							*
*	GAMERA						*
*							*
*********************************************************
init		set	0
move		set	2
move0		set	0
move1		set	2
shot_wait	set	4
shot		set	6
move2		set	8
init_spd	set	-$0080
timer_wk	set	$2a	;1:
shot_flg_wk	set	$2b	;1:
kogame_wk	set	$2c	;2:
pg_adr_wk	set	$2e	;4:
y_gamera:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_gamera_init-?act_tbl
		dc.w	y_gamera_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_gamera_init:
		bsr	y_emy_init
		move.w	#init_spd,xspeed(a0)
		bsr	set_kogame
		lea	jet_pg,a1
		move.l	a1,pg_adr_wk(a0)
		bra	set_jet


	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_gamera_move:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		bsr	gamera_ride
		bra	foutchk_10

	?act_tbl:
		dc.w	y_gamera_move0-?act_tbl
		dc.w	y_gamera_shot-?act_tbl
		dc.w	y_gamera_shot_wait-?act_tbl
		dc.w	y_gamera_move2-?act_tbl

	gamera_ride:
		move.w	xposi(a0),-(sp)
		jsr	speedset2	;@@@		bsr	speedset2
		bsr	speedset_10
		move.w	#$30/2,d1
		move.w	#$10/2,d2
		move.w	#$0e,d3
		move.w	(sp)+,d4
		jmp	ridechksub	;@@@		bra	ridechksub

	*************************************************
	*						*
	*	MOVE 					*
	*						*
	*************************************************
	y_gamera_move0:
		bsr	chk_pl_dir
		tst.w	d0
		bmi.w	return
		cmpi.w	#$80,d2
		bcc.w	return
	?to_shot_wait:
		addq.b	#word,r_no1(a0)
		move.w	#$0000,xspeed(a0)
		move.b	#$04,timer_wk(a0)
		move.b	#$01,patno(a0)
		rts

	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_gamera_shot:
		subq.b	#$01,timer_wk(a0)
		bpl.w	return
		addq.b	#word,r_no1(a0)
		move.b	#$08,timer_wk(a0)
		movea.w	kogame_wk(a0),a1
		move.b	#$03,patno(a1)
		bra	set_gameshot

	*************************************************
	*						*
	*	SHOT WAIT				*
	*						*
	*************************************************
	y_gamera_shot_wait:
		subq.b	#$01,timer_wk(a0)
		bpl.b	?ret
		addq.b	#word,r_no1(a0)
		move.w	#init_spd,xspeed(a0)
		clr.b	patno(a0)
		movea.w	kogame_wk(a0),a1
;		move.b	#$02,patno(a1)
	?ret:
		rts

	*************************************************
	*						*
	*	MOVE 2					*
	*						*
	*************************************************
	y_gamera_move2:
		rts



*********************************************************
*							*
*	KOGAME						*
*							*
*********************************************************
init		set	0
move		set	2
oya_adr_wk	set	$2c	;2:
y_kogame:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kogame_init-?act_tbl
		dc.w	y_kogame_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kogame_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_kogame_move:
		movea.w	oya_adr_wk(a0),a1
		lea	?posi_tbl(pc),a2
		bsr	set_oya_posi
		bra	foutchk_10
	?posi_tbl:
		dc.w	$0004,-$0018


	set_oya_posi:
		move.l	xposi(a1),xposi(a0)
		move.l	yposi(a1),yposi(a0)
		move.w	(a2)+,d0
		add.w	d0,xposi(a0)
		move.w	(a2)+,d0
		add.w	d0,yposi(a0)
	return:
		rts

	*************************************************
	*						*
	*	SET KOGAME				*
	*						*
	*************************************************
	set_kogame:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_kogame_act,actno(a1)
		move.b	#$02,patno(a1)
		move.b	#kogame_ia,userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	a1,kogame_wk(a0)
		move.w	xposi(a0),xposi(a1)
		addq.w	#$04,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		subi.w	#$18,yposi(a1)
	?ret:
		rts


*********************************************************
*							*
*	JET						*
*							*
*********************************************************
init		set	0
move		set	2
oya_adr_wk	set	$2c	;2:
pg_adr_wk	set	$2e	;4:
oya_no_wk	set	$32	;1:
y_jet:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_jet_init-?act_tbl
		dc.w	y_jet_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_jet_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_jet_move:
		movea.w	oya_adr_wk(a0),a1
		move.b	oya_no_wk(a0),d0
		cmp.b	(a1),d0
		bne.w	frameout_	;@@@		bne.w	frameout
		move.l	xposi(a1),xposi(a0)
		move.l	yposi(a1),yposi(a0)
		movea.l	pg_adr_wk(a0),a1
		jsr	patchg	;@@@		bsr	patchg
		bra	foutchk_10


	*************************************************
	*						*
	*	SET JET					*
	*						*
	*************************************************
	set_jet:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_jet_act,actno(a1)
		move.b	#$06,patno(a1)
		move.b	#jet_ia,userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.l	pg_adr_wk(a0),pg_adr_wk(a1)
		move.b	(a0),oya_no_wk(a1)
	?ret:
		rts


	*************************************************
	*						*
	*	SER GAMERA SHOT				*
	*						*
	*************************************************
	set_gameshot:
		jsr	actwkchk	;@@@		bsr	actwkchk
		bne.b	?ret
		move.b	#y_shot_act,actno(a1)
		move.b	#$06,patno(a1)
		move.b	#gameshot_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		subi.w	#$0014,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addi.w	#$000a,yposi(a1)
		move.w	#-$0100,xspeed(a1)
		lea	gameshot_move_sub,a2
		move.l	a2,move_prg_wk(a1)
	?ret:
		rts



*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_gamera_init_tbl:
	dc.l	gamera_pt		; PATTERN DATA ADDRESS
	dc.w	gamera_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$30/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_kogame_init_tbl:
	dc.l	gamera_pt		; PATTERN DATA ADDRESS
	dc.w	gamera_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$18/2		; SPRITE H SIZE
	dc.b	26		; COLLISION DATA

y_jet_init_tbl:
	dc.l	gamera_pt		; PATTERN DATA ADDRESS
	dc.w	gamera_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA


*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
gameshot_pg:
	dc.w	gameshot_pg00-gameshot_pg
gameshot_pg00:
	dc.b	2-1	;timer
	dc.b	04,05,-1
;;;	even

jet_pg:
	dc.w	jet_pg00-jet_pg
jet_pg00:
	dc.b	2-1	;timer
	dc.b	06,07,-1
;;;	even

val_jet_pg:
	dc.w	jet_pg01-val_jet_pg
jet_pg01:
	dc.b	2-1	;timer
	dc.b	08,09,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
gamera_pt:
	dc.w	gamera_pt00-gamera_pt
	dc.w	gamera_pt01-gamera_pt
	dc.w	kogame_pt00-gamera_pt
	dc.w	kogame_pt01-gamera_pt
	dc.w	gameshot_pt00-gamera_pt
	dc.w	gameshot_pt01-gamera_pt
	dc.w	jet_pt00-gamera_pt
	dc.w	jet_pt01-gamera_pt
	dc.w	jet_pt02-gamera_pt
	dc.w	jet_pt03-gamera_pt

gamera_pt00:
; G1               Hsize 056 Vsize 032
	dc.b	$00,$03

	spno	$f0,$09,$a000,$e4
	spno	$f0,$0f,$a006,$fc
	spno	$00,$09,$a016,$e4

gamera_pt01:
; G2               Hsize 056 Vsize 032
	dc.b	$00,$03

	spno	$f0,$09,$a000,$e4
	spno	$00,$09,$a01c,$e4
	spno	$f0,$0f,$a006,$fc

kogame_pt00:
; G3               Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$a022,$f4

kogame_pt01:
; G4               Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$a02b,$f4

gameshot_pt00:
; G-T1             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8034,$fc

gameshot_pt01:
; G-T2             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$8035,$fc

jet_pt00:
; F1               Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$06,$04,$8036,$1c

jet_pt01:
; F2               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$06,$00,$8038,$1c

jet_pt02:
; F1               Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fb,$04,$8036,$1b

jet_pt03:
; F2               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fb,$00,$8038,$1b
