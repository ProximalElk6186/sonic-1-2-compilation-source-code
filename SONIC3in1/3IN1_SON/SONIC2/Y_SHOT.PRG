
	xdef	y_shot

*********************************************************
*							*
*	SHOT						*
*							*
*********************************************************
init		set	0
move		set	2
move_prg_wk	set	$2a	;4:
y_shot:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_shot_init-?act_tbl
		dc.w	y_shot_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_shot_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_shot_move:
		tst.b	actflg(a0)
		bpl.w	frameout_	;@@@		bpl.w	frameout
		move.l	move_prg_wk(a0),a1
		jsr	(a1)
		jmp	frameoutchk	;@@@		bra	frameoutchk



*********************************************************
*							*
*	CUP SHOT MOVING SUBRUTIN			*
*							*
*********************************************************
cupshot_move_sub:
		bchg	#5,sproffset(a0)
		jmp	speedset	;@@@		bra	speedset

*********************************************************
*							*
*	GAMERA SHOT MOVING SUBRUTIN			*
*							*
*********************************************************
gameshot_move_sub:
		jsr	speedset2	;@@@		bsr	speedset2
		lea	gameshot_pg,a1
		jmp	patchg	;@@@		bra	patchg

*********************************************************
*							*
*	SARU SHOT MOVING SUBRUTIN			*
*							*
*********************************************************
sarushot_move_sub:
		addi.w	#$0020,yspeed(a0)
		jsr	speedset2	;@@@		bsr	speedset2
		rts

*********************************************************
*							*
*	GAMERA SHOT MOVING SUBRUTIN			*
*							*
*********************************************************
eggshot_move_sub:
		jsr	speedset2	;@@@		bsr	speedset2
		lea	eggshot_pg,a1
		jmp	patchg	;@@@		bra	patchg

*********************************************************
*							*
*	TUBO SHOT MOVING SUBRUTIN			*
*							*
*********************************************************
tuboshot_move_sub:
		addi.w	#$0020,yspeed(a0)
		jsr	speedset2	;@@@		bsr	speedset2
		lea	tuboshot_pg,a1
		jmp	patchg	;@@@		bra	patchg

*********************************************************
*							*
*	CANNON SHOT MOVING SUBRUTIN			*
*							*
*********************************************************
canshot_move_sub:
		jsr	speedset2	;@@@		bsr	speedset2
		lea	canshot_pg,a1
		jmp	patchg	;@@@		bra	patchg



	


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_proshot_init_tbl:
	dc.l	prosio_pt	; PATTERN DATA ADDRESS
	dc.w	(prosio_vram&$1fff)+$2000	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	24+$80		; COLLISION DATA

y_cupshot_init_tbl:
	dc.l	cup_pt		; PATTERN DATA ADDRESS
	dc.w	cup_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	11+$80		; COLLISION DATA

y_gameshot_init_tbl:
	dc.l	gamera_pt	; PATTERN DATA ADDRESS
	dc.w	gamera_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	24+$80		; COLLISION DATA

y_sarushot_init_tbl:
	dc.l	saru_pt		; PATTERN DATA ADDRESS
	dc.w	saru_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	11+$80		; COLLISION DATA

y_hitoge_init_tbl:
	dc.l	hitode_pt	; PATTERN DATA ADDRESS
	dc.w	hitode_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	24+$80		; COLLISION DATA

y_tuboshot_init_tbl:
	dc.l	tubo_pt		; PATTERN DATA ADDRESS
	dc.w	tubo_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	24+$80		; COLLISION DATA

y_kumoshot_init_tbl:
	dc.l	kumo_pt		; PATTERN DATA ADDRESS
	dc.w	kumo_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	24+$80		; COLLISION DATA

y_eggshot_init_tbl:
	dc.l	coock_pt		; PATTERN DATA ADDRESS
	dc.w	coock_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	24+$80		; COLLISION DATA

y_msshot_init_tbl:
	dc.l	msonic_pt	; PATTERN DATA ADDRESS
	dc.w	msonic_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	24+$80		; COLLISION DATA

y_canshot_init_tbl:
	dc.l	cannon_pt	; PATTERN DATA ADDRESS
	dc.w	cannon_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	3		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	24+$80		; COLLISION DATA

