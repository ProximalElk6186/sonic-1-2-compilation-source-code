
	xdef	y_hotal
	xdef	hotal_pt


*********************************************************
*							*
*	HOTAL						*
*							*
*********************************************************
init		set	0
wait		set	2
move		set	4
light0		set	6
light1		set	8
counter_wk	set	$2a	;2:
cnt_flg_wk	set	$2c	;2:
x_add_spd_wk	set	$2e	;2:
light_wk	set	$30	;2:
y_hotal:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_hotal_init-?act_tbl
		dc.w	y_hotal_wait-?act_tbl
		dc.w	y_hotal_move-?act_tbl
		dc.w	y_hotal_light0-?act_tbl
		dc.w	y_hotal_light1-?act_tbl
		dc.w	y_hotal_light2-?act_tbl
		dc.w	y_hotal_light_end-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_hotal_init:
		bsr	y_emy_init
		move.w	#$40,counter_wk(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_hotal_wait:
		subq.w	#$01,counter_wk(a0)
		bmi.b	?to_move
		jmp	frameoutchkd	;@@@		bra	frameoutchkd
	?to_move:
		addq.b	#word,r_no0(a0)
		move.w	#-$0100,xspeed(a0)
		move.w	#$0040,yspeed(a0)
		move.w	#$0002,x_add_spd_wk(a0)
		clr.w	counter_wk(a0)
		move.w	#$80,light_wk(a0)
		jmp	frameoutchkd	;@@@		bra	frameoutchkd

	*************************************************
	*						*
	*	MOVE 					*
	*						*
	*************************************************
	y_hotal_move:
		subq.w	#$01,light_wk(a0)
		bmi.b	?to_light
		move.w	counter_wk(a0),d0
		bmi.w	frameout_	;@@@		bmi.w	frameout

	*** CHECK REVERCE ***
		bclr	#cd_right,actflg(a0)
		bclr	#cd_right,cddat(a0)
		tst.w	xspeed(a0)
		bmi.b	?not_rev
		bset	#cd_right,actflg(a0)
		bset	#cd_right,cddat(a0)
	?not_rev:
		addq.w	#$01,d0
		move.w	d0,counter_wk(a0)
		move.w	cnt_flg_wk(a0),d1
		move.w	?chg_cnt_tbl(pc,d1.w),d2
		cmp.w	d2,d0
		bcs.b	?200
		addq.w	#$02,d1
		move.w	d1,cnt_flg_wk(a0)
		lea	?chg_tbl-2(pc,d1.w),a1
		tst.b	(a1)+
		beq.b	?100
		neg.w	x_add_spd_wk(a0)
	?100:
		tst.b	(a1)+
		beq.b	?200
		neg.w	yspeed(a0)
	?200:
		move.w	x_add_spd_wk(a0),d0
		add.w	d0,xspeed(a0)
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	frameoutchkd	;@@@		bra	frameoutchkd

	?to_light:
		addq.b	#word,r_no0(a0)
		move.w	#$80,light_wk(a0)
		ori.b	#$80,colino(a0)
		jmp	frameoutchkd	;@@@		bra	frameoutchkd

	?chg_cnt_tbl:
		dc.w	$0100,$01a0,$208,$285,$300,$340,$390,$440,$f000
	?chg_tbl:
	; H NEG FLAG , V NEG FLAG
		dc.b	$01,$01	;$100
		dc.b	$00,$01	;$1a0
		dc.b	$01,$01	;$208
		dc.b	$00,$01	;$285		
		dc.b	$00,$01	;$300
		dc.b	$01,$00	;$340
		dc.b	$00,$01	;$390
		dc.b	$00,$01	;$440


	*************************************************
	*						*
	*	LIGHT					*
	*						*
	*************************************************
	y_hotal_light0:
		move.b	r_no0(a0),d2
		lea	hotal_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		cmp.b	r_no0(a0),d2
		bne.b	?to_light1
		jmp	frameoutchkd	;@@@		bra	frameoutchkd
	?to_light1:
		clr.l	patno(a0)
		clr.w	pattim(a0)
		move.b	#$03,patno(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	LIGHT					*
	*						*
	*************************************************
	y_hotal_light1:
		subq.w	#$01,light_wk(a0)
		bmi.b	?to_light2
		lea	hotal_light_pg0,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchkd	;@@@		bra	frameoutchkd
	?to_light2:
		addq.b	#word,r_no0(a0)
		clr.l	patno(a0)
		clr.w	pattim(a0)
		jmp	frameoutchkd	;@@@		bra	frameoutchkd

	*************************************************
	*						*
	*	LIGHT					*
	*						*
	*************************************************
	y_hotal_light2:
		lea	hotal_light_pg1,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchkd	;@@@		bra	frameoutchkd

	*************************************************
	*						*
	*	LIGHT					*
	*						*
	*************************************************
	y_hotal_light_end:
		move.b	#move,r_no0(a0)
		move.w	#$80,light_wk(a0)
		andi.b	#$ff-$80,colino(a0)
		clr.l	patno(a0)
		clr.w	pattim(a0)
		jmp	frameoutchkd	;@@@		bra	frameoutchkd






*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_hotal_init_tbl:
	dc.l	hotal_pt	; PATTERN DATA ADDRESS
	dc.w	hotal_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	6		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
hotal_pg:
	dc.w	hotal_pg00-hotal_pg
hotal_pg00:
	dc.b	01-1	;timer
	dc.b	00,01,00,00,00,00,00,01,00,00,00,01,00,00,01,00
	dc.b	01,00,01,00,01,00,01,00,01,00,01,00,02,03,04,-4
;;;	even

hotal_light_pg0:
	dc.w	hotal_light_pg00-hotal_light_pg0
hotal_light_pg00:
	dc.b	01-1	;timer
	dc.b	02,00,03,00,04,00,03,00,-1
;;;	even

hotal_light_pg1:
	dc.w	hotal_light_pg01-hotal_light_pg1
hotal_light_pg01:
	dc.b	04-1	;timer
	dc.b	04,03,02,01,00,-4
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
hotal_pt:
	dc.w	hotal_pt00-hotal_pt
	dc.w	hotal_pt01-hotal_pt
	dc.w	hotal_pt02-hotal_pt
	dc.w	hotal_pt03-hotal_pt
	dc.w	hotal_pt04-hotal_pt

hotal_pt00:
; HOTAL            Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0000,$f0

hotal_pt01:
; NEON             Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$2006,$f8
	spno	$f8,$09,$0000,$f0

hotal_pt02:
; LIGHT1           Hsize 016 Vsize 016
	dc.b	$00,$04

	spno	$f8,$01,$200a,$f8
	spno	$f8,$01,$280a,$00
	spno	$f8,$05,$2006,$f8
	spno	$f8,$09,$0000,$f0

hotal_pt03:
; LIGHT2           Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$f0,$05,$200c,$f0
	spno	$f0,$05,$280c,$00
	spno	$00,$05,$300c,$f0
	spno	$00,$05,$380c,$00
	spno	$f8,$05,$2006,$f8
	spno	$f8,$09,$0000,$f0

hotal_pt04:
; LIGHT3           Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$f0,$05,$2010,$f0
	spno	$f0,$05,$2810,$00
	spno	$00,$05,$3010,$f0
	spno	$00,$05,$3810,$00
	spno	$f8,$05,$2006,$f8
	spno	$f8,$09,$0000,$f0
