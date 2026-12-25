
	xdef	y_pirania
	xdef	pirania_pt

*********************************************************
*							*
*	PIRANIA						*
*							*
*********************************************************
init		set	0
wait		set	2
atak		set	4
atak_wait	set	6
move_time	set	$200
wait_time	set	$10
awa_time	set	$50
timer_wk	set	$2a	;2:
awa_wk		set	$2c	;1:
y_pirania:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_pirania_init-?act_tbl
		dc.w	y_pirania_move-?act_tbl
		dc.w	y_pirania_atak_wait-?act_tbl
		dc.w	y_pirania_atak-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_pirania_init:
		bsr	y_emy_init
		move.w	#move_time,timer_wk(a0)
		move.w	#awa_time,awa_wk(a0)
		moveq	#$0040,d0
		btst	#cd_right,cddat(a0)
		bne.b	?100
		neg.w	d0
	?100:
		move.w	d0,xspeed(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_pirania_move:
		subq.b	#$01,awa_wk(a0)
		bne.b	?100
		bsr	set_awa
	?100:
		subq.w	#$01,timer_wk(a0)
		bpl.b	?200
		move.w	#move_time,timer_wk(a0)
		bchg	#cd_right,cddat(a0)
		bchg	#cd_right,actflg(a0)
		neg.w	xspeed(a0)
	?200:
		jsr	speedset2	;@@@		bsr	speedset2
		bsr	chk_pl_dir
		move.w	d2,d4
		move.w	d3,d5
		bsr	chk_attack
		bne.b	?to_atak_wait
		jmp	frameoutchk	;@@@		bra	frameoutchk
	
	?to_atak_wait:
		addq.b	#$02,r_no0(a0)
		move.b	#wait_time,timer_wk(a0)
		clr.w	xspeed(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	ATTACK WAIT				*
	*						*
	*************************************************
	y_pirania_atak_wait:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_atak
		bra	y_pirania_atak0

	?to_atak:
		addq.b	#$02,r_no0(a0)
	*** SET SPEED ***
		bsr	chk_pl_dir
		lsr.w	#1,d0
		move.b	?speed_tbl(pc,d0.w),xspeed(a0)
		addi.w	#$10,d3
		cmpi.w	#$20,d3
		bcs.b	?100
		lsr.w	#1,d1
		move.b	?v_speed_tbl(pc,d1.w),yspeed+1(a0)
	?100:
		bra	y_pirania_atak0

	?speed_tbl:
		dc.b	-$02
		dc.b	$02
	?v_speed_tbl:
		dc.b	-$80,$80


	*************************************************
	*						*
	*	ATTACK					*
	*						*
	*************************************************
	y_pirania_atak:
		jsr	speedset2	;@@@		bsr	speedset2
	y_pirania_atak0:
		lea	pirania_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk



*********************************************************
*							*
*	SET AWA						*
*							*
*********************************************************
set_awa:
		move.w	#awa_time,awa_wk(a0)
		jsr	actwkchk	;@@@		bsr	actwkchk
		bne.b	?ret
		move.b	#plawa_act,actno(a1)
		move.b	#$06,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		moveq	#$14,d0
		btst	#cd_right,actflg(a0)
		beq.b	?100
		neg.w	d0
	?100:
		add.w	d0,xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addq.w	#$06,yposi(a1)
	?ret:
		rts


*********************************************************
*							*
*	CHECK ATTACK					*
*							*
*********************************************************
chk_attack:
	*** CHECK V POSITION ***
		addi.w	#$20,d3
		cmpi.w	#$40,d3
		bcc.b	?z_ret

	*** CHECK V POSITION ***
		tst.w	d2
		bmi.b	?m_chk
		tst.w	xspeed(a0)
		bpl.b	?z_ret
		bra	?chk_posi
	?m_chk:
		tst.w	xspeed(a0)
		bmi.b	?z_ret
		neg.w	d2
	?chk_posi:
		cmpi.w	#$20,d2
		bcs.b	?z_ret
		cmpi.w	#$a0,d2
		bcs.b	?nz_ret
	?z_ret:
		moveq	#$00,d2
		rts
	?nz_ret:
		moveq	#$01,d2
		rts

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_pirania_init_tbl:
	dc.l	pirania_pt	; PATTERN DATA ADDRESS
	dc.w	pirania_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	2		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
pirania_pg:
	dc.w	pirania_pg00-pirania_pg
pirania_pg00:
	dc.b	5-1	;timer
	dc.b	00,01,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
pirania_pt:
	dc.w	pirania_pt00-pirania_pt
	dc.w	pirania_pt01-pirania_pt

pirania_pt00:
; SPON-1           Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$0000,$f0

pirania_pt01:
; SPON-2           Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$000c,$f0
