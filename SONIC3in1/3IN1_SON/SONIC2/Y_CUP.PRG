
	xdef	y_cup
	xdef	cup_pt

*********************************************************
*							*
*	CUP						*
*							*
*********************************************************
init		set	0
move0		set	2
move1		set	4
shot_flg_wk	set	$2a	;1:	
y_cup:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_cup_init-?act_tbl
		dc.w	y_cup_move0-?act_tbl
		dc.w	y_cup_move1-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_cup_init:
		bsr	y_emy_init
		move.w	#-$00c0,xspeed(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_cup_move0:
		bsr	chk_pl_dir
		tst.w	d0
		bne.b	?100
		cmpi.w	#$80,d2
		bcc.b	?100
		bsr	?to_move1
	?100:
		jsr	speedset2	;@@@		bsr	speedset2
		bsr	speedset_10
		lea	cup_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		bra	foutchk_10
	?to_move1:
		addq.b	#word,r_no0(a0)
		move.w	#-$00a0,yspeed(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_cup_move1:
		tst.b	shot_flg_wk(a0)
		bne.b	?100
		bsr	chk_pl_dir
		addi.w	#$08,d2
		cmpi.w	#$10,d2
		bcc.b	?100
		bsr	set_cupshot
	?100:
		addi.w	#$0001,yspeed(a0)
		jsr	speedset2	;@@@		bsr	speedset2
		bsr	speedset_10
		lea	cup_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		bra	foutchk_10


*********************************************************
*							*
*	SET CUP SHOT					*
*							*
*********************************************************
move_prg_wk	set	$2a	;4:
set_cupshot:
		st.b	shot_flg_wk(a0)
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_shot_act,actno(a1)
		move.b	#$04,patno(a1)
		move.b	#cupshot_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addi.w	#$18,yposi(a1)
		lea	cupshot_move_sub,a2
		move.l	a2,move_prg_wk(a1)
	?ret:
		rts

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_cup_init_tbl:
	dc.l	cup_pt		; PATTERN DATA ADDRESS
	dc.w	cup_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	6		; COLLISION DATA


*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
cup_pg:
	dc.w	cup_pg00-cup_pg
cup_pg00:
	dc.b	4-1	;timer
	dc.b	00,01,02,03,-1
;;;	even


*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
cup_pt:
	dc.w	cup_pt00-cup_pt
	dc.w	cup_pt01-cup_pt
	dc.w	cup_pt02-cup_pt
	dc.w	cup_pt03-cup_pt
	dc.w	cupshot_pt00-cup_pt

cup_pt00:
; CUP1             Hsize 032 Vsize 040
	dc.b	$00,$04

	spno	$ec,$08,$0012,$e8
	spno	$ec,$08,$1812,$00
	spno	$ec,$04,$0000,$f8
	spno	$f4,$0f,$0002,$f0

cup_pt01:
; CUP2             Hsize 032 Vsize 040
	dc.b	$00,$04

	spno	$ec,$04,$0015,$f0
	spno	$ec,$04,$1815,$00
	spno	$ec,$04,$0000,$f8
	spno	$f4,$0f,$0002,$f0

cup_pt02:
; CUP3             Hsize 032 Vsize 040
	dc.b	$00,$04

	spno	$ec,$00,$0017,$f8
	spno	$ec,$00,$0817,$00
	spno	$ec,$04,$0000,$f8
	spno	$f4,$0f,$0002,$f0

cup_pt03:
; CUP4             Hsize 032 Vsize 040
	dc.b	$00,$04

	spno	$ec,$04,$1015,$f0
	spno	$ec,$04,$0815,$00
	spno	$ec,$04,$0000,$f8
	spno	$f4,$0f,$0002,$f0

cupshot_pt00:
; B1               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0018,$f8
