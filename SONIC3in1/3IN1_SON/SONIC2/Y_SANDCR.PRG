
	xdef	y_sandcrab
	xdef	sandcrab_pt


*********************************************************
*							*
*	sandcrab					*
*							*
*********************************************************
cd_damg		set	3
init		set	0
walk		set	2
stop		set	4
bobin		set	6

move_time	set	$200
bobin_rimit	set	$40

timer_wk	set	$2a	;2:
act_save	set	$2c	;1:
jumpflag	equ	$3c		;1: jumpflag
bobinjump	equ	$0700

y_sandcrab:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_sandcrab_init-?act_tbl
		dc.w	y_sandcrab_walk-?act_tbl
		dc.w	y_sandcrab_stop-?act_tbl
		dc.w	y_sandcrab_bobin-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_sandcrab_init:
		bsr	y_emy_init
		move.w	#$200,timer_wk(a0)
	*** SET SPEED ***
		moveq	#$20,d0
		btst	#af_lrrev,actflg(a0)
		bne.b	?100
		neg.w	d0
	?100:
		move.w	d0,xspeed(a0)
	*** SET COLLISION DATA ***
		move.b	#$10-1,sprvs(a0)
		move.b	#$10,sprhs(a0)
		rts

	*************************************************
	*						*
	*	WALK					*
	*						*
	*************************************************
	y_sandcrab_walk:
		subq.w	#$01,timer_wk(a0)
		beq.b	?to_stop
		jsr	speedset2	;@@@		bsr	speedset2
;	*** CHECK COLLISION ***
;		jsr	emycol_d
;		cmpi.w	#-1,d1
;		blt.b	?to_stop
;		cmpi.w	#12,d1
;		bge.b	?to_stop
;		add.w	d1,yposi(a0)

		bsr	chk_sc_wait
		lea	sandcrab_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_stop:
		addq.b	#word,r_no0(a0)
		move.w	#60-1,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	STOP					*
	*						*
	*************************************************
	y_sandcrab_stop:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_walk
		bsr	chk_sc_wait
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_walk:
		move.b	#walk,r_no0(a0)
		move.w	#$200,timer_wk(a0)
		neg.w	xspeed(a0)
		bchg	#af_lrrev,actflg(a0)
		bchg	#cd_left,cddat(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	BOBIN					*
	*						*
	*************************************************
	y_sandcrab_bobin:
		move.b	#23+$c0,colino(a0)
		bsr	chk_pl_dir
		move.w	d2,d4
		addi.w	#bobin_rimit,d2
		cmpi.w	#bobin_rimit*2,d2
		bcc.w	?to_move
		addi.w	#bobin_rimit,d3
		cmpi.w	#bobin_rimit*2,d3
		bcc.w	?to_move

	*** SET PATTERN ***
		bclr	#cd_damg,cddat(a0)
		bne.w	?pl_damage0

	*** CHECK BOBIN ***
		move.b	colicnt(a0),d0
		beq.b	?end

		bclr.b	#0,colicnt(a0)
		beq.b	?jump00
		cmpi.b	#$02,mstno(a1)
		bne.b	?pl_damage
		btst	#cd_jump,cddat(a1)
		bne.b	?200
		bsr	chk_pl_dir
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		subq.w	#$02,d0
	?100:
		tst.w	d0
		bne.b	?die
	?200:
		bsr.b	chk_bobin0
	?jump00:
		lea	playerwk2,a1
		bclr.b	#1,colicnt(a0)
		beq.b	?jump01
		cmpi.b	#$02,mstno(a1)
		bne.b	?pl_damage
		btst	#cd_jump,cddat(a1)
		bne.b	?400
		bsr	chk_pl_dir
		btst	#af_lrrev,actflg(a0)
		beq.b	?300
		subq.w	#$02,d0
	?300:
		tst.w	d0
		bne.b	?die
	?400:
		bsr.b	chk_bobin0
	?jump01:
		clr.b	colicnt(a0)
	?end:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?pl_damage:
		move.b	#23+$80,colino(a0)
		btst.b	#plpower_mb,plpower(a1)	*player power muteki
		beq.b	?500
		move.b	#23,colino(a0)
	?500:
		bset	#cd_damg,cddat(a0)
	?pl_damage0:
		move.b	#$01,patno(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?die:
		move.b	#23,colino(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_move:
		move.b	act_save(a0),r_no0(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk


*********************************************************
*							*
*	BOBIN MOVE SUBUTIN				*
*							*
*********************************************************
chk_bobin0:
		move.b	#02,patno(a0)
		btst	#cd_jump,cddat(a1)
		beq.b	?100
		move.b	#03,patno(a0)
	?100:

chk_bobin:
		move.w	xposi(a0),d1
		move.w	yposi(a0),d2
		sub.w	xposi(a1),d1
		sub.w	yposi(a1),d2
		jsr	atan
		move.b	gametimer+0,d1
		andi.w	#3,d1
		add.w	d1,d0
		jsr	sinset
		muls	#-bobinjump,d1
		asr.l	#8,d1
		move.w	d1,xspeed(a1)
		muls	#-bobinjump,d0
		asr.l	#8,d0
		move.w	d0,yspeed(a1)
		bset.b	#cd_jump,cddat(a1)
		bclr.b	#cd_ballj,cddat(a1)
		bclr.b	#cd_push,cddat(a1)
		clr.b	jumpflag(a1)
		move.w	#$b4,d0
		jsr	soundset
;		lea	flagworkcnt,a2
;		moveq	#0,d0
;		move.b	cdsts(a0),d0
;		beq.b	?jump
;		cmpi.b	#10+$80,2(a2,d0.w)
;		bcc.b	?jump
;		addq.b	#1,2(a2,d0.w)
	?jump:
*		moveq	#10/10,d0
*		jsr	scoreup
		rts

set_sc_damage:
		rts

*********************************************************
*							*
*	CHECK WAIT					*
*							*
*********************************************************
chk_sc_wait:
		bsr	chk_pl_dir
		addi.w	#bobin_rimit,d2
		cmpi.w	#bobin_rimit*2,d2
		bcc.b	?ret
		addi.w	#bobin_rimit,d3
		cmpi.w	#bobin_rimit*2,d3
		bcc.b	?ret
		move.b	r_no0(a0),act_save(a0)
		move.b	#bobin,r_no0(a0)
		clr.b	patno(a0)
	?ret:
		rts


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_sandcrab_init_tbl:
	dc.l	sandcrab_pt	; PATTERN DATA ADDRESS
	dc.w	sandcrab_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	3		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	23+$c0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
sandcrab_pg:
	dc.w	sandcrab_pg00-sandcrab_pg
sandcrab_pg00:
	dc.b	20-1	;timer
	dc.b	00,01,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
sandcrab_pt:
	dc.w	sandcrab_pt00-sandcrab_pt
	dc.w	sandcrab_pt01-sandcrab_pt
	dc.w	sandcrab_pt02-sandcrab_pt
	dc.w	sandcrab_pt03-sandcrab_pt

sandcrab_pt00:
; CRAB?1           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0b,$2010,$00	; TATE 1
	spno	$f0,$0f,$2000,$f0	; BODY
	spno	$00,$09,$2024,$e8	; TUME

sandcrab_pt01:
; CRAB?2           Hsize 024 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0b,$2010,$04	; TATE 1
	spno	$f0,$0f,$2000,$f0	; BODY
	spno	$00,$09,$2024,$e0	; TUME

sandcrab_pt02:
; CRAB?3           Hsize 032 Vsize 016
	dc.b	$00,$03

	spno	$f0,$0b,$2010,$e8	; TATE 1
	spno	$00,$09,$2024,$f0	; TUME
	spno	$f0,$0f,$2000,$f0	; BODY

sandcrab_pt03:
; CRAB?4           Hsize 024 Vsize 016
	dc.b	$00,$04

	spno	$f0,$0d,$201c,$f0	; TATE 2
	spno	$00,$09,$2024,$f8	; TUME
	spno	$00,$09,$2824,$e0	; TUME
	spno	$f0,$0f,$2000,$f0	; BODY
