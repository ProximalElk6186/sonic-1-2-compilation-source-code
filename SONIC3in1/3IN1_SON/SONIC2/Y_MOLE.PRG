
	xdef	y_mole
	xdef	y_renga
	xdef	y_rock
	xdef	mole_pt

*********************************************************
*							*
*	MOLE						*
*							*
*********************************************************
init		set	0
wait		set	2
cmup		set	4
move_init	set	6
move		set	8
stop		set	10
wait_time	set	60-1
timer_wk	set	$2a	;1:
break_wk	set	$2b	;1:
y_mole:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_mole_init-?act_tbl
		dc.w	y_mole_wait-?act_tbl
		dc.w	y_mole_cmup-?act_tbl
		dc.w	y_mole_move_init-?act_tbl
		dc.w	y_mole_move-?act_tbl
		dc.w	y_mole_stop-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_mole_init:
		bsr	y_emy_init
		bclr	#af_udrev,actflg(a0)
		beq.b	?100
		bclr	#af_udrev,cddat(a0)
		andi.w	#$7fff,sproffset(a0)
	?100:
		move.b	#$14,sprvs(a0)
		move.b	#$10,sprhs(a0)
		jsr	emycol_d
		tst.w	d1
		bpl.b	?200
		add.w	d1,yposi(a0)
		move.w	#0,yspeed(a0)
	?200:
		move.b	actno(a0),d0
		subi.b	#y_mole_act,d0
		beq.w	set_renga
		move.b	#move_init,r_no0(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_mole_wait:
		bsr	chk_pl_dir
		tst.w	d2
		bpl.b	?100
		neg.w	d2
	?100:		
		cmpi.w	#$0060,d2
		bls.b	?to_cmup
		jmp	frameoutchk	;@@@		bra	frameoutchk
	
	?to_cmup:
		addq.b	#word,r_no0(a0)
		st.b	break_wk(a0)
		bsr	set_rock
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	COMING UP				*
	*						*
	*************************************************
	y_mole_cmup:
		lea	mole_cmup_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	MOVE INITIAL				*
	*						*
	*************************************************
	y_mole_move_init:
		addq.b	#word,r_no0(a0)
		bsr	chk_pl_dir
		move.w	?speed_tbl(pc,d0.w),xspeed(a0)
		bclr	#cd_left,cddat(a0)
		tst.w	d0
		beq.b	?100
		bset	#cd_right,cddat(a0)
	?100:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?speed_tbl:
		dc.w	-$0100,$0100

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_mole_move:
		jsr	speedset2	;@@@		bsr.w	speedset2
		jsr	emycol_d
		cmpi.w	#-1,d1
		blt.b	?to_stop
		cmpi.w	#12,d1
		bge.b	?to_stop
		add.w	d1,yposi(a0)
		lea	mole_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_stop:
		addq.b	#$02,r_no0(a0)
		move.b	#wait_time,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	STOP					*
	*						*
	*************************************************
	y_mole_stop:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_move_init
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?to_move_init:
		move.b	#move,r_no0(a0)
		neg.w	xspeed(a0)
		bchg	#cd_left,cddat(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk



*********************************************************
*							*
*	RENGA						*
*							*
*********************************************************
init		set	0
wait		set	2
move		set	4
oya_adr_wk	set	$2c	;2:
my_num_wk	set	$2e	;2:
y_renga:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_renga_init-?act_tbl
		dc.w	y_renga_wait-?act_tbl
		dc.w	y_rock_fall-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_renga_init:
		bsr	y_emy_init
		clr.w	sproffset(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_renga_wait:
		movea.w	oya_adr_wk(a0),a1
		tst.b	break_wk(a1)
		bne.b	?to_brak
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_brak:
		addq.b	#word,r_no0(a0)
		move.w	my_num_wk(a0),d0
		move.b	?speed_tbl(pc,d0.w),xspeed(a0)
		move.b	?speed_tbl+1(pc,d0.w),yspeed(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?speed_tbl:
		dc.b	$01,-$02
		dc.b	$01,-$01
		dc.b	-$01,-$02
		dc.b	-$01,-$01

*********************************************************
*							*
*	ROCK						*
*							*
*********************************************************
init		set	0
fall		set	4
oya_adr_wk	set	$2c	;2:
my_num_wk	set	$2e	;2:
y_rock:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_rock_init-?act_tbl
		dc.w	y_rock_fall-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_rock_init:
		bsr	y_emy_init
		move.w	#(mole_vram&$1fff)+$4000,sproffset(a0)

	*** SET SPEED ***
		move.w	my_num_wk(a0),d0
		move.b	?speed_tbl(pc,d0.w),xspeed(a0)
		move.b	?speed_tbl+1(pc,d0.w),yspeed(a0)
		lsr.w	#1,d0
		move.b	?pt_tbl(pc,d0.w),patno(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?pt_tbl:
		dc.b	$00,$02,$00,$01,$00
;;;	even

	?speed_tbl:
		dc.b	-$01,-$04
		dc.b	$04,-$03
		dc.b	$02,-$00
		dc.b	-$03,-$01
		dc.b	-$03,-$03

	*************************************************
	*						*
	*	FALL					*
	*						*
	*************************************************
	y_rock_fall:
		tst.b	actflg(a0)
		bpl.w	frameout_	;@@@		bpl.w	frameout
		jsr	speedset	;@@@		bsr	speedset
		jmp	frameoutchk	;@@@		bra	frameoutchk





*********************************************************
*							*
*	SET ROCK					*
*							*
*********************************************************
oya_adr_wk	set	$2c	;2:
my_num_wk	set	$2e	;2:
set_rock:
		moveq	#$00,d1
		moveq	#$05-1,d6
	?loop0:
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?end
		bsr	?act_set
		dbra	d6,?loop0
	?end:
		rts

	?act_set:
		move.b	#y_rock_act,actno(a1)
		move.b	#rock_ia,userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	d1,my_num_wk(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addq.w	#word,d1
		rts



*********************************************************
*							*
*	SET RENGA					*
*							*
*********************************************************
oya_adr_wk	set	$2c	;2:
my_num_wk	set	$2e	;2:
set_renga:
		moveq	#$00,d1
		moveq	#$04-1,d6
	?loop0:
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?end
		bsr	?act_set
		dbra	d6,?loop0
	?end:
		rts

	?act_set:
		move.b	#y_renga_act,actno(a1)
		move.b	#renga_ia,userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	d1,my_num_wk(a1)

	*** SET H POSITION ***
		move.l	xposi(a0),d0
		swap	d0
		moveq	#$00,d2
		move.b	?posi_tbl(pc,d1.w),d2
		ext.w	d2
		add.w	d2,d0
		swap	d0
		move.l	d0,xposi(a1)

	*** SET V POSITION ***
		move.l	yposi(a0),d0
		swap	d0
		moveq	#$00,d2
		move.b	?posi_tbl+1(pc,d1.w),d2
		ext.w	d2
		add.w	d2,d0
		swap	d0
		move.l	d0,yposi(a1)
		addq.w	#word,d1
		rts

	?posi_tbl:
		dc.b	$00,-$14
		dc.b	$10,-$04
		dc.b	$00,$0c
		dc.b	-$10,-$04




*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_mole_init_tbl:
	dc.l	mole_pt		; PATTERN DATA ADDRESS
	dc.w	mole_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	2		; COLLISION DATA

y_renga_init_tbl:
	dc.l	renga_pt	; PATTERN DATA ADDRESS
	dc.w	renga_vram	; VRAM ADDRESS
	dc.b	af_scra+$80		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_rock_init_tbl:
	dc.l	rock_pt		; PATTERN DATA ADDRESS
	dc.w	mole_vram	; VRAM ADDRESS
	dc.b	af_scra+$80	; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA


*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
mole_pg:
	dc.w	mole_pg00-mole_pg
mole_pg00:
	dc.b	4-1	;timer
	dc.b	02,03,04,-1
;;;	even

mole_cmup_pg:
	dc.w	mole_pg01-mole_cmup_pg
mole_pg01:
	dc.b	8-1	;timer
	dc.b	00,01,-4
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
mole_pt:
	dc.w	mole_pt00-mole_pt
	dc.w	mole_pt01-mole_pt
	dc.w	mole_pt02-mole_pt
	dc.w	mole_pt03-mole_pt
	dc.w	mole_pt04-mole_pt

rock_pt:
	dc.w	rock_pt00-rock_pt
	dc.w	rock_pt01-rock_pt
	dc.w	rock_pt02-rock_pt

renga_pt:
	dc.w	renga_pt00-renga_pt


mole_pt00:
; MOLE-1           Hsize 032 Vsize 040
	dc.b	$00,$04

	spno	$f4,$00,$0000,$f8
	spno	$fc,$06,$0001,$f0
	spno	$f4,$00,$0800,$00
	spno	$fc,$06,$0801,$00

mole_pt01:
; MOLE-2           Hsize 032 Vsize 040
	dc.b	$00,$04

	spno	$ec,$00,$0007,$f8
	spno	$f4,$07,$0008,$f0
	spno	$ec,$00,$0807,$00
	spno	$f4,$07,$0808,$00

mole_pt02:
; MOLE-3           Hsize 032 Vsize 040
	dc.b	$00,$02

	spno	$ec,$0f,$0010,$f0
	spno	$0c,$0c,$0020,$f0

mole_pt03:
; MOLE-4           Hsize 032 Vsize 040
	dc.b	$00,$02

	spno	$ec,$0f,$0010,$f0
	spno	$0c,$0c,$0024,$f0

mole_pt04:
; MOLE-5           Hsize 032 Vsize 040
	dc.b	$00,$02

	spno	$ec,$0f,$0010,$f0
	spno	$0c,$0c,$0028,$f0

rock_pt00:
; ROCK-1           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$002c,$f8

rock_pt01:
; ROCK-2           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0030,$fc

rock_pt02:
; ROCK-3           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0031,$fc


renga_pt00:
; ISHI             Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$4093,$f0
	spno	$f8,$05,$4097,$00


