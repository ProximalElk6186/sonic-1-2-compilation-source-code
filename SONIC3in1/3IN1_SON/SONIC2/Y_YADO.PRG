
	xdef	y_yado
	xdef	y_yadohd
	xdef	yado_pt

*********************************************************
*							*
*	YADO						*
*							*
*********************************************************
init		set	0
move		set	2
wait		set	4
atak_wait	set	6
move_time	set	$40
wait_time	set	$10
timer_wk	set	$2a	;1:
attack_wk	set	$2b	;1:
atk_wait_wk	set	$2e	;1:
sav_no_wk	set	$2f	;1:
y_yado:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_yado_init-?act_tbl
		dc.w	y_yado_move-?act_tbl
		dc.w	y_yado_wait-?act_tbl
		dc.w	y_yado_atak_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_yado_init:
		bsr	y_emy_init
		move.b	#move_time,timer_wk(a0)
		move.w	#$0080,xspeed(a0)
		bchg	#cd_right,cddat(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_yado_move:
		bsr	chk_yado_attack
		bne.b	?100
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_wait
	?100:
		jsr	speedset2	;@@@		bsr	speedset2
		lea	yado_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_wait:
		addq.b	#word,r_no0(a0)
		move.b	#wait_time,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_yado_wait:
		bsr	chk_yado_attack
		bne.b	?100
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_move
	?100:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_move:
		subq.b	#word,r_no0(a0)
		move.b	#move_time,timer_wk(a0)
		neg.w	xspeed(a0)
		bchg	#cd_right,cddat(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	ATTACK WAIT				*
	*						*
	*************************************************
oya_adr_wk	set	$2c	;1:
	y_yado_atak_wait:
		move.b	atk_wait_wk(a0),d0
		cmpi.b	#$08,d0
		beq.b	?set_head
		subq.b	#$01,d0
		move.b	d0,atk_wait_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?set_head:
		jsr	actwkchk2	;@@@		bsr.w	actwkchk2
		bne.b	?no_work
		st.b	attack_wk(a0)
		move.b	#y_yadohd_act,actno(a1)
		move.b	userflag(a0),userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		move.b	#$04,patno(a1)
		move.b	#$02,patno(a0)
		move.b	#$01,mstno(a0)
	?no_work:
		move.b	sav_no_wk(a0),r_no0(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk




*********************************************************
*							*
*	YADO HEAD					*
*							*
*********************************************************
init		set	0
move		set	2
pt_cnt_wk	set	$2a	;1:
oya_adr_wk	set	$2c	;1:
y_yadohd:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_yadohd_init-?act_tbl
		dc.w	y_yadohd_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_yadohd_init:
		bsr	y_emy_init
		ori.b	#$80,actflg(a0)
		ori.b	#$80,colino(a0)
		movea.w	oya_adr_wk(a0),a1
		move.b	actflg(a1),d0
		andi.b	#$03,d0
		or.b	d0,actflg(a0)
		moveq	#$02,d1
		btst	#1,d0
		bne.b	?100
		neg.w	d1
	?100:
		move.b	d1,yspeed(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_yadohd_move:
		tst.b	actflg(a0)
		bpl.w	frameout_	;@@@		bpl.w	frameout
		bchg	#cd_right,actflg(a0)
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	frameoutchk	;@@@		bra	frameoutchk
















*********************************************************
*							*
*	CHECK YADO ATTACK				*
*							*
*********************************************************
chk_yado_attack:
		tst.b	attack_wk(a0)
		bne.b	?z_ret
		tst.b	actflg(a0)
		bpl.b	?z_ret
		bsr	chk_pl_dir
		addi.w	#$20,d2
		cmpi.w	#$40,d2
		bcc.b	?z_ret
		addi.w	#$80,d3
		cmpi.w	#$80*2,d3
		bcs.b	?nz_ret
	?z_ret:
		moveq	#$00,d0
		rts
	?nz_ret:
		move.b	r_no0(a0),sav_no_wk(a0)
		move.b	#atak_wait,r_no0(a0)
		move.b	#wait_time,atk_wait_wk(a0)
		moveq	#$01,d0
		rts







*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_yado_init_tbl:
	dc.l	yado_pt		; PATTERN DATA ADDRESS
	dc.w	$0000		; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	18		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
yado_pg:
	dc.w	yado_pg00-yado_pg
	dc.w	yado_pg01-yado_pg
yado_pg00:
	dc.b	10-1	;timer
	dc.b	00,01,-1
;;;	even
yado_pg01:
	dc.b	10-1	;timer
	dc.b	02,03,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
yado_pt:
	dc.w	yado_pt00-yado_pt
	dc.w	yado_pt01-yado_pt
	dc.w	yado_pt02-yado_pt
	dc.w	yado_pt03-yado_pt
	dc.w	yado_pt04-yado_pt

asi	set	yado_vram+$0000
hat	set	yado_vram+$2000
_	set	ball_vram

yado_pt00:
	dc.b	$00,$03

	spno	$08,$09,$0000+asi,$f4	; ASI
	spno	$e8,$07,$000c+hat,$f8	; ATAMA
	spno	$00,$05,$0000+_,$f8	; KARADA

yado_pt01:
	dc.b	$00,$03

	spno	$08,$09,$0006+asi,$f4	; ASI
	spno	$e8,$07,$000c+hat,$f8	; ATAMA
	spno	$00,$05,$0000+_,$f8	; KARADA

yado_pt02:
	dc.b	$00,$02

	spno	$08,$09,$0000+asi,$f4	; ASI
	spno	$00,$05,$0000+_,$f8	; KARADA

yado_pt03:
	dc.b	$00,$02

	spno	$08,$09,$0006+asi,$f4	; ASI
	spno	$00,$05,$0000+_,$f8	; KARADA

yado_pt04:
	dc.b	$00,$01

	spno	$ec,$07,$000c+hat,$f8	; ATAMA

