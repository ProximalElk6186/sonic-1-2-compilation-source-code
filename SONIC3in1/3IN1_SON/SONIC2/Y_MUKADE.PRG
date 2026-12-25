
	xdef	y_mukade
	xdef	mukade_pt


*********************************************************
*							*
*	MUKADE						*
*							*
*********************************************************
init		set	0
wait0		set	2
wait1		set	4
move		set	6
wait2		set	8
base_wait	set	10
move_time	set	$1c
next_r_no	set	$39	;1:
timer_wk	set	$3a	;1:
r_nox		set	$3b	;1:
base_adr_wk	set	$3c	;2:
oya_adr_wk	set	$3e	;2:
y_mukade:
		moveq	#0,d0
		move.b	r_nox(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_mukade_init-?act_tbl
		dc.w	y_mukade_wait0-?act_tbl
		dc.w	y_mukade_wait1-?act_tbl
		dc.w	y_mukade_move-?act_tbl
		dc.w	y_mukade_wait2-?act_tbl
	*** BASE ***
		dc.w	y_mubase_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_mukade_init:
		bsr	y_emy_init
		move.b	#$100/2,sprvsize(a0)
		addq.b	#word,r_nox(a0)
		bra	set_mukade_base

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_mukade_wait0:
		bsr	chk_pl_dir
		move.w	d2,d4
		move.w	d3,d5
		addi.w	#$80,d2
		cmpi.w	#$80*2,d2
		bcc.b	?100
		addi.w	#$80,d3
		cmpi.w	#$80*2,d3
		bcs.b	?to_wait1
	?100:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_wait1:
		addq.b	#word,r_nox(a0)
		move.b	#$10,timer_wk(a0)
	*** CHECK REVERCE ***
		bclr	#cd_right,actflg(a0)
		tst.w	d0
		beq.b	?200
		bset	#cd_right,actflg(a0)
	?200:
	*** SET SPEED ***
		neg.w	d4
		lsl.w	#3,d4
		andi.w	#$ff00,d4
		move.w	d4,xspeed(a0)
		neg.w	d5
		lsl.w	#3,d5
		andi.w	#$ff00,d5
		move.w	d5,yspeed(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_mukade_wait1:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_move
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_move:
		addq.b	#word,r_nox(a0)
		move.b	#wait2,next_r_no(a0)
		move.b	#move_time,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_mukade_move:
		subq.b	#$01,timer_wk(a0)
		beq.b	?to_wait1
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_wait1:
		move.b	next_r_no(a0),r_nox(a0)
		move.b	#$20,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_mukade_wait2:
		subq.b	#$01,timer_wk(a0)
		beq.b	?to_move
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_move:
		move.b	#move,r_nox(a0)
		move.b	#wait0,next_r_no(a0)
		move.b	#move_time,timer_wk(a0)
		neg.w	xspeed(a0)
		neg.w	yspeed(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	ACTION OF MUKADE'S BASE				*
*							*
*********************************************************
	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_mubase_wait:
		movea.w	oya_adr_wk(a0),a1
		cmpi.b	#y_mukade_act,(a1)
		bne.w	frameout_	;@@@		bne.w	frameout

	*** CHECK REVERCE ***
		bclr	#cd_right,actflg(a0)
		btst	#cd_right,actflg(a1)
		beq.b	?100
		bset	#cd_right,actflg(a0)
	?100:
		move.b	#$100/2,sprvsize_ms(a0)

		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)

		cmpi.b	#move,r_nox(a1)
		bne.b	?end

		move.w	xspeed(a1),d2
		asr.w	#8,d2
		move.w	yspeed(a1),d3
		asr.w	#8,d3

		lea	sprpositbl(a0),a2
		move.b	timer_wk(a1),d0
		moveq	#move_time-4,d1
		moveq	#$07-1,d6
	?loop0:
		move.w	(a2),d4
		move.w	2(a2),d5

		cmp.b	d1,d0
		bcc.b	?200

		add.w	d2,d4
		add.w	d3,d5
	?200:
		move.w	d4,(a2)+
		move.w	d5,(a2)+
		sub.b	#$04,d1
		bcs.b	?end
		addq.w	#word,a2
		dbra	d6,?loop0

	?end:
		move.w	#$500/2,d0
		jmp	actionsub3	;@@@		bra.w	actionsub3
	




*********************************************************
*							*
*	SET MUKADE'S BASE				*
*							*
*********************************************************
set_mukade_base:
		jsr	actwkchk	;@@@		bsr	actwkchk
		bne.b	?ret
		move.b	#y_mukade_act,actno(a1)
		move.b	actflg(a0),actflg(a1)
		bset.b	#af_manyspr,actflg(a1)
		move.l	patbase(a0),patbase(a1)
		move.w	sproffset(a0),sproffset(a1)
		move.b	#base_wait,r_nox(a1)
		move.b	#$00,patno_ms(a1)
		move.b	#$100/2,sprhsize_ms(a1)
		move.b	#$07,manysprcnt(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	xposi(a0),d2
		move.w	d2,xposi(a1)
		move.w	yposi(a0),d3
		move.w	d3,yposi(a1)
		move.b	#$100/2,sprvsize_ms(a1)
		bset.b	#af_sprvsize,actflg(a1)
	*** SET BODY ***
		lea	sprpositbl(a1),a2
		moveq	#$07-1,d6
	?loop:
		move.w	d2,(a2)+
		move.w	d3,(a2)+
		move.w	#$0002,(a2)+
		addi.w	#$10,d1
		dbra	d6,?loop
	?ret:
		rts


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_mukade_init_tbl:
	dc.l	mukade_pt	; PATTERN DATA ADDRESS
	dc.w	mukade_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$100/2		; SPRITE H SIZE
	dc.b	11		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
mukade_pt:
	dc.w	mukade_pt00-mukade_pt
	dc.w	mukade_pt00-mukade_pt
	dc.w	mukade_pt01-mukade_pt

mukade_pt00:
; HEAD1            Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0000,$f0

mukade_pt01:
; BODY             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0006,$f8
