
	xdef	y_kani
	xdef	y_kanitume
	xdef	kani_pt


*********************************************************
*							*
*	KANI						*
*							*
*********************************************************
init		set	0
move		set	2
wait		set	4
shot		set	6
wait_time	set	60-1
move_time	set	$140
timer_wk	set	$2a	;2:
shot_end_wk	set	$2c	;1:
y_kani:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kani_init-?act_tbl
		dc.w	y_kani_move-?act_tbl
		dc.w	y_kani_wait-?act_tbl
		dc.w	y_kani_shot-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kani_init:
		bsr	y_emy_init
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		bset	#cd_left,cddat(a0)
	?100:
		move.w	#-$0040,xspeed(a0)
		move.b	#$0c,sprvs(a0)
		move.b	#$18,sprhs(a0)
		move.w	#move_time,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_kani_move:
	*** CHECK SHOT ***
		bsr	chk_pl_dir
		tst.w	d0
		beq.b	?100
		btst	#af_lrrev,actflg(a0)
		beq.b	?200
	?100:
		addi.w	#$60,d2
		cmpi.w	#$60*2,d2
		bcs.b	kani_shot_ini
	?200:

	*** SET SPEED ***
		jsr	speedset2	;@@@		bsr	speedset2

	*** CHECK FIX COLLISION ***
		jsr	emycol_d
		cmpi.w	#-8,d1
		blt.b	?to_wait
		cmpi.w	#12,d1
		bge.b	?to_wait
		add.w	d1,yposi(a0)

	*** DEC MOVE COUNTER ***
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_wait0

	*** CHANGE PATTERN ***
		lea	kani_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?to_wait:
		neg.w	xspeed(a0)
	?to_wait0:
		addq.b	#word,r_no0(a0)
		move.b	#$00,patno(a0)
		move.w	#wait_time,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	kani_shot_ini:
		move.b	#shot,r_no0(a0)
		move.b	#$00,patno(a0)
		move.w	#$08,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_kani_wait:
	*** CHECK SHOT ***
		tst.b	actflg(a0)
		bpl.b	?200
		bsr	chk_pl_dir
		tst.w	d0
		beq.b	?100
		btst	#af_lrrev,actflg(a0)
		beq.b	?200
	?100:
		addi.w	#$60,d2
		cmpi.w	#$60*2,d2
		bcs.b	kani_shot_ini
	?200:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_move
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_move:
		subq.b	#word,r_no0(a0)
		move.w	#move_time,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_kani_shot:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?act_tbl:
		dc.w	y_kani_shot0-?act_tbl
		dc.w	y_kani_shot1-?act_tbl
		dc.w	y_kani_shot2-?act_tbl

	y_kani_shot0:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?set_shot
		rts
	?set_shot:
		addq.b	#word,r_no1(a0)
		move.b	#$03,patno(a0)
		bra	set_kanitume

	y_kani_shot1:
		tst.b	shot_end_wk(a0)
		bne.b	?to_shot2
		rts
	?to_shot2:
		addq.b	#word,r_no1(a0)
		move.w	#$20,timer_wk(a0)
		rts

	y_kani_shot2:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_move
		rts
	?to_move:
		clr.b	r_no1(a0)
		clr.b	shot_end_wk(a0)
		move.b	#move,r_no0(a0)
		move.w	#move_time,timer_wk(a0)
		rts

*********************************************************
*							*
*	KANITUME					*
*							*
*********************************************************
init		set	0
shot		set	2
fall		set	4

wait		set	0
move0		set	2
stop		set	4
move1		set	6

timer_wk	set	$2a	;2:
oya_adr_wk	set	$2c	;2:
my_num_wk	set	$2e	;2:

y_kanitume:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kanitume_init-?act_tbl
		dc.w	y_kanitume_shot-?act_tbl
		dc.w	y_kanitume_fall-?act_tbl


	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kanitume_init:
		bsr	y_emy_init
		movea.w	oya_adr_wk(a0),a1
		move.b	actflg(a1),d0
		andi.b	#lrrev_od,d0
		or.b	d0,actflg(a0)
		move.w	my_num_wk(a0),d0
		beq.b	?100
		move.b	#$04,patno(a0)
		addq.w	#$06,xposi(a0)
		addq.w	#$06,yposi(a0)
	?100:
		lsr.w	#1,d0
		move.b	?timer_tbl(pc,d0.w),timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?timer_tbl:
		dc.b	$00
		dc.b	$03
		dc.b	$03+2*1
		dc.b	$03+2*2
		dc.b	$03+2*3
		dc.b	$03+2*4
		dc.b	$03+2*5
		dc.b	$03+2*6

	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_kanitume_shot:
		movea.w	oya_adr_wk(a0),a1
		cmpi.b	#y_kani_act,(a1)		
		bne.b	?to_fall
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?act_tbl:
		dc.w	y_kanitume_wait-?act_tbl
		dc.w	y_kanitume_move0-?act_tbl
		dc.w	y_kanitume_stop-?act_tbl
		dc.w	y_kanitume_move1-?act_tbl
	?to_fall:
		move.b	#fall,r_no0(a0)
		move.w	#$40,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	y_kanitume_wait:
		subq.b	#$01,timer_wk(a0)
		beq.b	?to_move
		bmi.b	?to_move
		rts
	?to_move:
		addq.b	#word,r_no1(a0)
		move.w	my_num_wk(a0),d0
		cmpi.w	#$0e,d0
		bcc.b	?200
		move.w	#-$0400,d2
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		neg.w	d2
	?100:
		move.w	d2,xspeed(a0)
		lsr.w	#1,d0
		move.b	?timer_tbl(pc,d0.w),d1
		move.b	d1,timer_wk(a0)
		move.b	d1,timer_wk+1(a0)
		rts
	?200:
		move.w	#2*6-1,timer_wk(a0)
		rts
	?timer_tbl:
		dc.b	2*6+$01
		dc.b	2*6
		dc.b	2*5
		dc.b	2*4
		dc.b	2*3
		dc.b	2*2
		dc.b	2*1
		dc.b	0

	y_kanitume_move0:
		jsr	speedset2	;@@@		bsr	speedset2
		subq.b	#$01,timer_wk(a0)
		beq.b	?to_stop
		bmi.b	?to_stop
		rts
	?to_stop:
		addq.b	#word,r_no1(a0)
		move.b	#$08,timer_wk(a0)
		rts

	y_kanitume_stop:
		subq.b	#$01,timer_wk(a0)
		beq.b	?to_move1
		bmi.b	?to_move1
		rts
	?to_move1:
		addq.b	#word,r_no1(a0)
		neg.w	xspeed(a0)
		rts

	y_kanitume_move1:
		jsr	speedset2	;@@@		bsr	speedset2
		subq.b	#$01,timer_wk+1(a0)
		beq.b	?frameout
		bmi.b	?frameout
		rts
	?frameout:
		tst.w	my_num_wk(a0)
		bne.b	?frameout0
		movea.w	oya_adr_wk(a0),a1
		move.b	#$00,patno(a1)
		st.b	shot_end_wk(a1)
	?frameout0:
		addq.w	#4,a7
		bra	frameout_	;@@@		bra	frameout

	*************************************************
	*						*
	*	FALL					*
	*						*
	*************************************************
	y_kanitume_fall:
		jsr	speedset	;@@@		bsr	speedset
		sub.w	#$01,timer_wk(a0)
		bmi.w	frameout_	;@@@		bmi.w	frameout
		jmp	frameoutchk	;@@@		bra	frameoutchk





*********************************************************
*							*
*	SET KANITUME					*
*							*
*********************************************************
set_kanitume:
		moveq	#$00,d1
		moveq	#$08-1,d6
	?loop0:
		jsr	actwkchk2	;@@@		bsr.w	actwkchk2
		bne.b	?ret
		move.b	#y_kanitume_act,actno(a1)
		move.b	#kanitume_ia,userflag(a1)
		move.b	#$05,patno(a1)
		move.b	#$04,sprpri(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	d1,my_num_wk(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	#-$0014,d2
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		neg.w	d2
		tst.w	d1
		beq.b	?100
		subi.w	#$0c,d2
	?100:
		add.w	d2,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		subi.w	#$08,yposi(a1)
		addq.w	#word,d1
		dbra	d6,?loop0
	?ret:
		rts


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_kani_init_tbl:
	dc.l	kani_pt	; PATTERN DATA ADDRESS
	dc.w	kani_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$30/2		; SPRITE H SIZE
	dc.b	10		; COLLISION DATA

y_kanitume_init_tbl:
	dc.l	kani_pt		; PATTERN DATA ADDRESS
	dc.w	kani_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$18/2		; SPRITE H SIZE
	dc.b	26+$80		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
kani_pg:
	dc.w	kani_pg00-kani_pg
	dc.w	kani_pg01-kani_pg
kani_pg00:
	dc.b	15-1	;timer
	dc.b	00,01,02,-1
;;;	even
kani_pg01:
	dc.b	15-1	;timer
	dc.b	00,02,01,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
kani_pt:
	dc.w	kani_pt00-kani_pt
	dc.w	kani_pt01-kani_pt
	dc.w	kani_pt02-kani_pt
	dc.w	kani_pt03-kani_pt
	dc.w	kani_pt04-kani_pt
	dc.w	kanitume_pt00-kani_pt

kani_pt00:
; BODY1            Hsize 048 Vsize 024
	dc.b	$00,$04

	spno	$ec,$0a,$0018,$e0	; TUME1
	spno	$f8,$04,$0021,$08	; TUME 2
	spno	$f4,$0a,$0000,$e8
	spno	$f4,$0a,$0800,$00

kani_pt01:
; BODY2            Hsize 048 Vsize 024
	dc.b	$00,$04

	spno	$ec,$0a,$0018,$e0	; TUME1
	spno	$f8,$04,$0021,$08	; TUME 2
	spno	$f4,$06,$0812,$f0
	spno	$f4,$0a,$0809,$00

kani_pt02:
; BODY2            Hsize 048 Vsize 024
	dc.b	$00,$04

	spno	$ec,$0a,$0018,$e0	; TUME1
	spno	$f8,$04,$0021,$08	; TUME 2
	spno	$f4,$0a,$0009,$e8
	spno	$f4,$06,$0012,$00

kani_pt03:
; BODY1            Hsize 048 Vsize 024
	dc.b	$00,$03

	spno	$f8,$04,$0021,$08	; TUME 2
	spno	$f4,$0a,$0000,$e8
	spno	$f4,$0a,$0800,$00

kani_pt04:
; KANSETU          Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0023,$fc

kanitume_pt00:
; TUME1            Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0018,$f4
