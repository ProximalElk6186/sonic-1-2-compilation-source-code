

	xdef	y_msonic
	xdef	msonic_pt


*********************************************************
*							*
*	MEKA SONIC					*
*							*
*********************************************************
init		set	$00
wait		set	$02
sdfade		set	$04
down		set	$06
land		set	$08
attack		set	$0a
	dash_init:	set	$00
	dash_wait:	set	$02
	dash:		set	$04

	spin_init:	set	$06
	spin_wait0:	set	$08
	spin_wait1:	set	$0a
	spin:		set	$0c
	spin_turn:	set	$0e

	jump_init:	set	$10
	jump_wait0:	set	$12
	jump_wait1:	set	$14
	jump0:		set	$16
	jump1:		set	$18
	jump2:		set	$1a
	jump_turn:	set	$1c

	jshot_init:	set	$1e
	jshot_wait0:	set	$20
	jshot_wait1:	set	$22
	jshot0:		set	$24
	jshot1:		set	$26
	jshot2:		set	$28
	jshot_turn:	set	$2a
die		set	$0c


msjet_init	set	$0e
msjet		set	$10
msjet_wait	set	$12

mscoll_init	set	$14
mscoll_wait	set	$16
mscoll		set	$18

eggwdow_init	set	$1a
eggwdow_wait	set	$1c
eggwdow_open	set	$1e
eggwdow_look	set	$20
eggwdow_close	set	$22

timer_wk	set	$2a	;2:
dash_cnt_wk	set	$2c	;1:
spd_flg_wk	set	$2d	;1:
shot_flg_wk	set	$2e	;1:
attack_cnt_wk	set	$2f	;1:
damg_tim_wk	set	$30	;1:
bomb_time_wk	set	$32	;2:
eggwdow_wk	set	$3a	;2:
mscoll_wk	set	$3c	;2:
msjet_wk	set	$3e	;2:

oya_adr_wk	set	$2c	;2:FOR JET ONLY

cd_land		set	1	;LANDING BIT
cd_bsdie	set	2	;DIE BIT

y_msonic:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_msonic_init-?act_tbl
		dc.w	y_msonic_wait-?act_tbl
		dc.w	y_msonic_sdfade-?act_tbl
		dc.w	y_msonic_down-?act_tbl
		dc.w	y_msonic_land-?act_tbl
		dc.w	y_msonic_attack-?act_tbl
		dc.w	y_msonic_die-?act_tbl
		dc.w	y_msjet_init-?act_tbl
		dc.w	y_msjet-?act_tbl
		dc.w	y_msjet_wait-?act_tbl
		dc.w	y_mscoll_init-?act_tbl
		dc.w	y_mscoll_wait-?act_tbl
		dc.w	y_mscoll-?act_tbl
		dc.w	y_eggwdow_init-?act_tbl
		dc.w	y_eggwdow_wait-?act_tbl
		dc.w	y_eggwdow_open-?act_tbl
		dc.w	y_eggwdow_look-?act_tbl
		dc.w	y_eggwdow_close-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_msonic_init:
		bsr	y_emy_init
		move.b	#$1b,sprvs(a0)
		move.b	#$10,sprhs(a0)
		move.b	#$00,colino(a0)
*		move.b	#$01,colicnt(a0)
		move.b	#$08,colicnt(a0)
		lea	msjet_set_tbl,a2
		bsr	set_actwk2
		move.b	#msjet_init,r_no0(a1)
		lea	mscoll_set_tbl,a2
		bsr	set_actwk2
		move.b	#mscoll_init,r_no0(a1)
		lea	eggwdow_set_tbl,a2
		bsr	set_actwk2
		move.b	#eggwdow_init,r_no0(a1)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_msonic_wait:
		move.w	scra_h_posit,d0
		cmpi.w	#$224,d0
		bcc.b	?to_down
		jmp	actionsub	;@@@		bra	actionsub
	?to_down:
		addq.b	#word,r_no0(a0)
		move.w	#60,timer_wk(a0)
		move.w	#$0100,yspeed(a0)
		move.w	#$224,d0
		move.w	d0,scralim_left
		move.w	d0,scralim_right
		move.b	#9,bossstart
	; SOUND FADE OUT
		moveq	#$f9-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	BGM FADE OUT				*
	*						*
	*************************************************
	y_msonic_sdfade:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_fade_end
		jmp	actionsub	;@@@		bra	actionsub
	?to_fade_end:
		addq.b	#word,r_no0(a0)
	; SET BGM
		moveq	#$93-$100,d0
		jsr	bgmset	;@@@		bsr	bgmset
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	DOWN					*
	*						*
	*************************************************
	y_msonic_down:
		move.b	systemtimer+3,d0
		andi.b	#$1f,d0
		bne.b	?100
	; SET SOUND
		moveq	#$dc-$100,d0
		jsr	soundset	;@@@		bsr	soundset
	?100:
		jsr	emycol_d
		tst.w	d1
		bmi.b	?to_land
		jsr	speedset2	;@@@		bsr	speedset2
		moveq	#$00,d0
		moveq	#$00,d1
		movea.w	msjet_wk(a0),a1
		bsr	set_ko_posi
		bsr	set_mscoll_posi
		jmp	actionsub	;@@@		bra	actionsub
	?to_land:
		add.w	d1,yposi(a0)
		move.w	#0,yspeed(a0)
		move.b	#26,colino(a0)
		bset	#cd_land,cddat(a0)
		bra	to_land_init

	*************************************************
	*						*
	*	LAND					*
	*						*
	*************************************************
	y_msonic_land:
		bsr	chk_msonic_damage
		bsr	set_coll_dat0
		subq.b	#$01,timer_wk(a0)
		beq.b	?to_attack
		cmpi.b	#50,timer_wk(a0)
		bne.b	?100

	; SET SOUND
		moveq	#$ee-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		jsr	actionsub	;@@@		bsr	actionsub

	*** CHECK FIX COLLISION ***
	?100:
		jsr	emycol_d
		add.w	d1,yposi(a0)
		lea	msonic_pg,a1
		bsr	y_patchg
		bsr	set_mscoll_posi
		jmp	actionsub	;@@@		bra	actionsub
	?to_attack:
		addq.b	#word,r_no0(a0)
		moveq	#$00,d0
		move.b	attack_cnt_wk(a0),d0
		andi.b	#$0f,d0
		move.b	?attack_tbl(pc,d0.w),r_no1(a0)
		addq.b	#$01,attack_cnt_wk(a0)
		clr.b	shot_flg_wk(a0)
		movea.w	mscoll_wk(a0),a1
		move.b	#mscoll_wait,r_no0(a1)
		jmp	actionsub	;@@@		bra	actionsub
	?attack_tbl:
		dc.b	spin_init,dash_init,jump_init,spin_init
		dc.b	spin_init,jshot_init,dash_init,jump_init
		dc.b	spin_init,spin_init,jump_init,spin_init
		dc.b	dash_init,spin_init,jump_init,jshot_init

	*************************************************
	*						*
	*	ATTACK					*
	*						*
	*************************************************
	y_msonic_attack:
		bsr	chk_msonic_damage
		bsr	set_coll_dat0
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		moveq	#$00,d0
		moveq	#$00,d1
		movea.w	msjet_wk(a0),a1
		bsr	set_ko_posi
		bsr	set_mscoll_posi
		bsr	set_ko_posi
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	actionsub	;@@@		bra	actionsub
	?act_tbl:
		dc.w	y_dash_init-?act_tbl		;$00
		dc.w	y_dash_wait-?act_tbl		;$02
		dc.w	y_dash-?act_tbl			;$04

		dc.w	y_spin_init-?act_tbl		;$06
		dc.w	y_spin_wait0-?act_tbl		;$08
		dc.w	y_spin_wait1-?act_tbl		;$0a
		dc.w	y_spin-?act_tbl			;$0c
		dc.w	y_spin_turn-?act_tbl		;$0e

		dc.w	y_spin_init-?act_tbl		;$10
		dc.w	y_spin_wait0-?act_tbl		;$12
		dc.w	y_jump_wait1-?act_tbl		;$14
		dc.w	y_jump0-?act_tbl		;$16
		dc.w	y_jump1-?act_tbl		;$18
		dc.w	y_jump2-?act_tbl		;$1a
		dc.w	y_spin_turn-?act_tbl		;$1c

		dc.w	y_spin_init-?act_tbl		;$1e
		dc.w	y_spin_wait0-?act_tbl		;$20
		dc.w	y_jump_wait1-?act_tbl		;$22
		dc.w	y_jump0-?act_tbl		;$24
		dc.w	y_jshot1-?act_tbl		;$26
		dc.w	y_jump2-?act_tbl		;$28
		dc.w	y_spin_turn-?act_tbl		;$2a

	*****************************************
	*					*
	*	DASH ATTACK			*
	*					*
	*****************************************
	*** DASH INITIAL ***
	y_dash_init:
		addq.b	#word,r_no1(a0)
		move.b	#$03,patno(a0)
		move.b	#$02,dash_cnt_wk(a0)
	y_dash_init0:
		move.b	#$20,timer_wk(a0)
		movea.w	msjet_wk(a0),a1
		move.b	#msjet,r_no0(a1)
		move.b	#$01,mstno(a1)
		rts

	*** DASH WAIT ***
	y_dash_wait:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_dash
		rts
	?to_dash:
		addq.b	#word,r_no1(a0)
		move.b	#$40,timer_wk(a0)
		move.b	#$01,mstno(a0)
		move.w	#$0800,d0
		bsr	set_msonic_spd
		movea.w	msjet_wk(a0),a1
		move.b	#$02,mstno(a1)
	; SET SOUND
		moveq	#$bc-$100,d0
		jmp	soundset	;@@@		bra	soundset

	*** DASH ***
	y_dash:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_dash_wait
		cmpi.b	#$20,timer_wk(a0)
		bne.b	?100
		move.b	#$02,mstno(a0)
		movea.w	msjet_wk(a0),a1
		move.b	#msjet_wait,r_no0(a1)
	?100:
		bsr	add_msonic_spd
		lea	msonic_pg,a1
		bsr	y_patchg
		cmpi.b	#$02,mstno(a0)
		bne.b	?ret
		cmpi.b	#$02,patcnt(a0)
		bne.b	?ret
		cmpi.b	#4-1,pattim(a0)
		bne.b	?ret
		bchg	#af_lrrev,actflg(a0)
	?ret:
		rts
	?to_dash_wait:
		subq.b	#$01,dash_cnt_wk(a0)
		beq.b	to_land_init
		move.b	#dash_wait,r_no1(a0)
		clr.w	xspeed(a0)
		bra	y_dash_init0
	to_land_init:
		move.b	#land,r_no0(a0)
		move.b	#$00,mstno(a0)
		move.b	#100,timer_wk(a0)
		clr.w	xspeed(a0)
		movea.w	msjet_wk(a0),a1
		move.b	#msjet_wait,r_no0(a1)
		movea.w	mscoll_wk(a0),a1
		move.b	#mscoll,r_no0(a1)
	; SET SOUND
		moveq	#$ee-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		jmp	actionsub	;@@@		bra	actionsub

	*****************************************
	*					*
	*	SPIN ATTACK			*
	*					*
	*****************************************
	y_spin_init:
		addq.b	#word,r_no1(a0)
		move.b	#$03,patno(a0)
		move.b	#$03,mstno(a0)
		rts

	*** SPIN WAIT ***
	y_spin_wait0:
		lea	msonic_pg,a1
		bsr	y_patchg
		bne.b	?to_wait1
		rts
	?to_wait1:
		addq.b	#word,r_no1(a0)
		move.b	#$20,timer_wk(a0)
		move.b	#$04,mstno(a0)
	; SET SOUND
		moveq	#$b0-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		jmp	actionsub	;@@@		bra	actionsub

	*** SPIN WAIT ***
	y_spin_wait1:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_spin
		lea	msonic_pg,a1
		bsr	y_patchg
		rts
	?to_spin:
		addq.b	#word,r_no1(a0)
		move.b	#$40,timer_wk(a0)
		move.w	#$0800,d0
		bra	set_msonic_spd

	*** SPIN ***
	y_spin:
		subq.b	#$01,timer_wk(a0)
		bmi.b	to_turn_init
		bsr	add_msonic_spd
		lea	msonic_pg,a1
		bra	y_patchg
	to_turn_init:
		addq.b	#word,r_no1(a0)
		move.b	#$05,mstno(a0)
		bchg	#af_lrrev,actflg(a0)
		clr.w	xspeed(a0)
		clr.w	yspeed(a0)
		rts

	*** TURN ***
	y_spin_turn:
		lea	msonic_pg,a1
		bsr	y_patchg
		bne	?to_land
		rts
	?to_land:
		bra	to_land_init

	*****************************************
	*					*
	*	JUMP ATTACK			*
	*					*
	*****************************************
	*** JUMP WAIT ***
	y_jump_wait1:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_spin
		lea	msonic_pg,a1
		bsr	y_patchg
		rts
	?to_spin:
		addq.b	#word,r_no1(a0)
		move.b	#$40,timer_wk(a0)
		move.w	#$0400,d0
		bra	set_msonic_spd

	*** JUMP ***
	y_jump0:
		subq.b	#$01,timer_wk(a0)
		cmpi.b	#$3c,timer_wk(a0)
		bne.b	?100
		bsr	?to_jump1
	?100:
		lea	msonic_pg,a1
		bra	y_patchg
	?to_jump1:
		addq.b	#word,r_no1(a0)
		move.w	#-$0600,yspeed(a0)
		rts

	*** JUMP ***
	y_jump1:
		subq.b	#$01,timer_wk(a0)
		bmi.w	to_turn_init
		jsr	emycol_d
		tst.w	d1
		bpl.b	?100
		bsr	?to_jump2
	?100:
		addi.w	#$0038,yspeed(a0)
		lea	msonic_pg,a1
		bra	y_patchg
	?to_jump2:
		addq.b	#word,r_no1(a0)
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)
		rts

	*** JUMP ***
	y_jump2:
		subq.b	#$01,timer_wk(a0)
		bmi.w	to_turn_init
		jsr	emycol_d
		add.w	d1,yposi(a0)
		lea	msonic_pg,a1
		bra	y_patchg


	*****************************************
	*					*
	*	JUMP SHOT ATTACK		*
	*					*
	*****************************************
	*** JUMP SHOT ***
	y_jshot1:
		subq.b	#$01,timer_wk(a0)
		bmi.w	to_turn_init
		tst.b	shot_flg_wk(a0)
		bne.b	?100
		tst.w	yspeed(a0)
		bmi.b	?100
		st.b	shot_flg_wk(a0)
		bsr	set_msshot
	; SET SOUND
		moveq	#$a2-$100,d0
		jsr	soundset	;@@@		bsr	soundset
	?100:
		jsr	emycol_d
		tst.w	d1
		bpl.b	?200
		bsr	?to_jshot2
	?200:
		addi.w	#$0038,yspeed(a0)
		lea	msonic_pg,a1
		bra	y_patchg
	?to_jshot2:
		addq.b	#word,r_no1(a0)
		add.w	d1,yposi(a0)
		clr.w	yspeed(a0)
		rts

	*************************************************
	*						*
	*	DIE					*
	*						*
	*************************************************
	y_msonic_die:
		clr.b	colino(a0)
		subq.w	#$01,bomb_time_wk(a0)
		bmi.b	?to_frameout
		jsr	bossbomb	;@@@		bsr	bossbomb
		jmp	actionsub	;@@@		bra	actionsub
	?to_frameout:
		move.w	#$1000,scralim_right
		addq.b	#word,zone_flag
	; SET BGM
		move.b	nowbgm,d0
		jsr	bgmset	;@@@		bsr	bgmset
		bra	frameout_	;@@@		bra	frameout


*********************************************************
*							*
*	JET						*
*							*
*********************************************************

	*************************************************
	*						*
	*	MSONIC JET INITIAL			*
	*						*
	*************************************************
	y_msjet_init:
		bsr	y_emy_init
		move.b	#$10/2,sprhsize(a0)
		move.b	#$00,colino(a0)
		rts

	*************************************************
	*						*
	*	MSONIC JET 				*
	*						*
	*************************************************
	y_msjet:
		movea.w	oya_adr_wk(a0),a1
		bsr	set_actflg
		lea	msjet_pg,a1
		bsr	y_patchg
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	MSONIC JET 				*
	*						*
	*************************************************
	y_msjet_wait:
		andi.b	#$7f,actflg(a0)
		rts


*********************************************************
*							*
*	COLLISION					*
*							*
*********************************************************
	*************************************************
	*						*
	*	MSONIC COLL INITIAL			*
	*						*
	*************************************************
	y_mscoll_init:
		bsr	y_emy_init
		move.b	#$10/2,sprhsize(a0)
		move.b	#11,patno(a0)
		move.b	#$03,sprpri(a0)
		rts

	*************************************************
	*						*
	*	MSONIC NO COLLISION			*
	*						*
	*************************************************
	y_mscoll_wait:
		move.b	#$00,colino(a0)
		rts

	*************************************************
	*						*
	*	MSONIC COLLISION			*
	*						*
	*************************************************
	y_mscoll:
		move.b	#$18+$80,colino(a0)
		rts


*********************************************************
*							*
*	EGGMAN						*
*							*
*********************************************************
	*************************************************
	*						*
	*	EGGMAN  INITIAL				*
	*						*
	*************************************************
	y_eggwdow_init:
		bsr	y_emy_init
		move.b	#$04,patno(a0)
		move.w	#$2c0,xposi(a0)
		move.w	#$139,yposi(a0)
		rts

	*************************************************
	*						*
	*	WAIT	 				*
	*						*
	*************************************************
	y_eggwdow_wait:
		movea.w	oya_adr_wk(a0),a1
		bclr	#cd_land,cddat(a1)
		bne.b	?to_open
		jmp	actionsub	;@@@		bra	actionsub
	?to_open:
		addq.b	#word,r_no0(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	OPEN	 				*
	*						*
	*************************************************
	y_eggwdow_open:
		lea	eggwdow_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	LOOK	 				*
	*						*
	*************************************************
	y_eggwdow_look:
		movea.w	oya_adr_wk(a0),a1
		lea	playerwk,a2
		btst	#cd_bsdie,cddat(a1)
		bne.b	?to_close
		move.b	#$02,mstno(a0)
		cmpi.b	#$04,r_no0(a2)
		bne.b	?100
		move.b	#$03,mstno(a0)
		bra	?pt_chg
	?100:
		tst.b	colino(a1)
		bne.b	?pt_chg
		move.b	#$04,mstno(a0)
	?pt_chg:
		lea	eggwdow_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub
	?to_close:
		addq.b	#word,r_no0(a0)
		move.b	#$01,mstno(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	CLOSE	 				*
	*						*
	*************************************************
	y_eggwdow_close:
		lea	eggwdow_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk






*********************************************************
*							*
*	CHECK DAMAGE					*
*							*
*********************************************************
chk_msonic_damage:
		tst.b	colicnt(a0)
		beq.s	?die
		tst.b	colino(a0)		
		bne.b	?jump2
		tst.b	damg_tim_wk(a0)		
		bne.b	?jump
	
		move.b	#32,damg_tim_wk(a0)	
		move.w	#$ac,d0			
		jsr	soundset
	?jump:					
		lea	colorwk+$11*2,a1	
		moveq	#0,d0			
		tst.w	(a1)
		bne.b	?jump1
		move.w	#$eee,d0		
	?jump1:
		move.w	d0,(a1)			
		subq.b	#1,damg_tim_wk(a0)
		bne.b	?jump2
		clr.w	colorwk+$11*2
		bsr	set_coll_dat
	?jump2:
		rts
	?die:		
		moveq	#1000/10,d0
		bsr.w	scoreup
		move.w	#64*4-1,bomb_time_wk(a0)
		move.b	#die,r_no0(a0)	
		clr.b	colino(a0)
		bset	#cd_bsdie,cddat(a0)
		movea.w	mscoll_wk(a0),a1
		jsr	frameout2	;@@@		bsr	frameout2
		movea.w	msjet_wk(a0),a1
		jmp	frameout2	;@@@		bra	frameout2

*********************************************************
*							*
*	SET COLLISION DATA				*
*							*
*********************************************************
set_coll_dat0:
		tst.b	colino(a0)
		beq.w	return
set_coll_dat:
		move.b	patno(a0),d0
		cmpi.b	#$06,d0
		beq.b	?set1
		cmpi.b	#$07,d0
		beq.b	?set1
		cmpi.b	#$08,d0
		beq.b	?set1
	?set0:
		move.b	#26,colino(a0)
		rts
	?set1:
		move.b	#26+$80,colino(a0)
		rts

*********************************************************
*							*
*	SET COLLISION POSITION				*
*							*
*********************************************************
set_mscoll_posi:
		moveq	#$0c,d0
		moveq	#-$0c,d1
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		neg.w	d0
	?100:
		movea.w	mscoll_wk(a0),a1
		bra	set_ko_posi



*********************************************************
*							*
*	SET XSPEED					*
*							*
*********************************************************
set_msonic_spd:
		tst.b	spd_flg_wk(a0)
		bne.b	?100
		neg.w	d0
	?100:
		not.b	spd_flg_wk(a0)
		move.w	d0,xspeed(a0)
		rts

*********************************************************
*							*
*	SPEED ADD					*
*							*
*********************************************************
add_msonic_spd:
		moveq	#$0020,d0
		tst.w	xspeed(a0)
		bmi.b	?100
		neg.w	d0
	?100:
		add.w	d0,xspeed(a0)
		rts


*********************************************************
*							*
*	SET SHOT					*
*							*
*********************************************************
set_msshot:
		move.b	#msshot_ia,d2
		moveq	#$08-1,d6
		lea	msshot_etc_tbl,a2
		bra	set_manyshot

	msshot_etc_tbl:
	; H OFFSET , V OFFSET , H SPEED , V SPEED , PATTERN NUMBER , REVERCE DATA
		dc.b	$00,-$18,$00,-$03,$0f,$00
		dc.b	-$10,-$10,-$02,-$02,$10,$00
		dc.b	-$18,$00,-$03,$00,$11,$00
		dc.b	-$10,$10,-$02,$02,$12,$00
		dc.b	$00,$18,$00,$03,$13,$00
		dc.b	$10,$10,$02,$02,$14,$00
		dc.b	$18,$00,$03,$00,$15,$00
		dc.b	$10,-$10,$02,-$02,$16,$00

*********************************************************
*							*
*	SET TABLE					*
*							*
*********************************************************
msjet_set_tbl:
		dc.w	msjet_wk
		dc.b	y_msonic_act,msonic_ia
mscoll_set_tbl:
		dc.w	mscoll_wk
		dc.b	y_msonic_act,msonic_ia
eggwdow_set_tbl:
		dc.w	eggwdow_wk
		dc.b	y_msonic_act,eggwdow_ia

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_msonic_init_tbl:
	dc.l	msonic_pt	; PATTERN DATA ADDRESS
	dc.w	msonic_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	26		; COLLISION DATA

y_eggwdow_init_tbl:
	dc.l	eggwdow_pt	; PATTERN DATA ADDRESS
	dc.w	eggwdow_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	6		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
msonic_pg:
	dc.w	msonic_pg00-msonic_pg
	dc.w	msonic_pg01-msonic_pg
	dc.w	msonic_pg02-msonic_pg
	dc.w	msonic_pg03-msonic_pg
	dc.w	msonic_pg04-msonic_pg
	dc.w	msonic_pg05-msonic_pg
msonic_pg00:
	dc.b	03-1	;timer
	dc.b	00,01,02,-1
;;;	even
msonic_pg01:
	dc.b	70-1	;timer
	dc.b	03,-3
;;;	even
msonic_pg02:
	dc.b	4-1	;timer
	dc.b	04,05,04,03,-4
;;;	even
msonic_pg03:
	dc.b	04-1	;timer
	dc.b	03,03,06,06,06,07,07,07,08,08,08,06,06,07,07,08,08
	dc.b	06,07,08,-4
;;;	even
msonic_pg04:
	dc.b	03-1	;timer
	dc.b	06,07,08,-1
;;;	even
msonic_pg05:
	dc.b	04-1	;timer
	dc.b	08,07,06,08,08,07,07,06,06,08,08,08,07,07,07,06,06
	dc.b	06,03,03,-4
;;;	even

msjet_pg:
	dc.w	msjet_pg00-msjet_pg
	dc.w	msjet_pg01-msjet_pg
	dc.w	msjet_pg02-msjet_pg
msjet_pg00:
	dc.b	02-1	;timer
	dc.b	11,12,-1
;;;	even
msjet_pg01:
	dc.b	02-1	;timer
	dc.b	13,14,-1
;;;	even
msjet_pg02:
	dc.b	02-1	;timer
	dc.b	09,10,-1
;;;	even

eggwdow_pg:
	dc.w	eggwdow_pg00-eggwdow_pg
	dc.w	eggwdow_pg01-eggwdow_pg
	dc.w	eggwdow_pg02-eggwdow_pg
	dc.w	eggwdow_pg03-eggwdow_pg
	dc.w	eggwdow_pg04-eggwdow_pg
eggwdow_pg00:
	dc.b	04-1	;timer
	dc.b	04,03,02,01,00,-4
;;;	even
eggwdow_pg01:
	dc.b	04-1	;timer
	dc.b	00,01,02,03,04,-6
;;;	even
eggwdow_pg02:
	dc.b	04-1	;timer
	dc.b	05,05,-1
;;;	even
eggwdow_pg03:
	dc.b	04-1	;timer
	dc.b	05,06,-1
;;;	even
eggwdow_pg04:
	dc.b	04-1	;timer
	dc.b	07,07,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
msonic_pt:
	dc.w	msonic_pt00-msonic_pt
	dc.w	msonic_pt01-msonic_pt
	dc.w	msonic_pt02-msonic_pt
	dc.w	msonic_pt03-msonic_pt
	dc.w	msonic_pt04-msonic_pt
	dc.w	msonic_pt05-msonic_pt
	dc.w	msonic_pt06-msonic_pt
	dc.w	msonic_pt07-msonic_pt
	dc.w	msonic_pt08-msonic_pt
	dc.w	msonic_bf_pt00-msonic_pt
	dc.w	msonic_bf_pt01-msonic_pt
	dc.w	msonic_uf_pt00-msonic_pt
	dc.w	msonic_uf_pt01-msonic_pt
	dc.w	msonic_tb_pt00-msonic_pt
	dc.w	msonic_tb_pt01-msonic_pt
	dc.w	msonic_tama_pt00-msonic_pt
	dc.w	msonic_tama_pt01-msonic_pt
	dc.w	msonic_tama_pt02-msonic_pt
	dc.w	msonic_tama_pt03-msonic_pt
	dc.w	msonic_tama_pt04-msonic_pt
	dc.w	msonic_tama_pt05-msonic_pt
	dc.w	msonic_tama_pt06-msonic_pt
	dc.w	msonic_tama_pt07-msonic_pt

msonic_pt00:
; MS01             Hsize 040 Vsize 056
	dc.b	$00,$05

	spno	$e4,$09,$0000,$f3
	spno	$f4,$0f,$0006,$ef
	spno	$14,$0c,$0016,$ec
	spno	$e4,$04,$006f,$f4
	spno	$e4,$07,$0071,$04

msonic_pt01:
; MS01             Hsize 040 Vsize 056
	dc.b	$00,$05

	spno	$e4,$09,$0000,$f3
	spno	$f4,$0f,$0006,$ef
	spno	$14,$0c,$0016,$ec
	spno	$e4,$04,$0079,$f4
	spno	$e4,$07,$007b,$04

msonic_pt02:
; MS01             Hsize 040 Vsize 056
	dc.b	$00,$05

	spno	$e4,$09,$0000,$f3
	spno	$f4,$0f,$0006,$ef
	spno	$14,$0c,$0016,$ec
	spno	$e4,$04,$0083,$f4
	spno	$e4,$07,$0085,$04

msonic_pt03:
; MS02             Hsize 040 Vsize 056
	dc.b	$00,$04

	spno	$e4,$0f,$001a,$ec
	spno	$e4,$03,$002a,$0c
	spno	$04,$0e,$002e,$f4
	spno	$14,$00,$003a,$ec

msonic_pt04:
; MS03             Hsize 048 Vsize 056
	dc.b	$00,$04

	spno	$e4,$0e,$003b,$f0
	spno	$04,$01,$0047,$e8
	spno	$fc,$0f,$0049,$f0
	spno	$fc,$03,$0059,$10

msonic_pt05:
; MS04             Hsize 048 Vsize 056
	dc.b	$00,$04

	spno	$e4,$06,$005d,$f0
	spno	$e4,$06,$085d,$00
	spno	$fc,$0b,$0063,$e8
	spno	$fc,$0b,$0863,$00

msonic_pt06:
; M_BALL1          Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$ee,$0a,$008d,$e8
	spno	$ee,$0a,$0096,$00
	spno	$06,$0a,$1896,$e8
	spno	$06,$0a,$188d,$00

msonic_pt07:
; M_BALL2          Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$ee,$0a,$009f,$e8
	spno	$ee,$0a,$00a8,$00
	spno	$06,$0a,$18a8,$e8
	spno	$06,$0a,$189f,$00

msonic_pt08:
; M_BALL3          Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$ee,$0a,$00b1,$e8
	spno	$ee,$0a,$00ba,$00
	spno	$06,$0a,$18ba,$e8
	spno	$06,$0a,$18b1,$00

msonic_bf_pt00:
; BF01             Hsize 008 Vsize 008
	dc.b	$00,$02

	spno	$04,$00,$00c3,$0e
	spno	$14,$08,$00cb,$12

msonic_bf_pt01:
; BF02             Hsize 024 Vsize 008
	dc.b	$00,$02

	spno	$04,$08,$00c4,$0e
	spno	$14,$08,$00ce,$12

msonic_uf_pt00:
; BF03             Hsize 008 Vsize 008
	dc.b	$00,$02

	spno	$1c,$00,$00c7,$f4
	spno	$1c,$00,$00c7,$fc

msonic_uf_pt01:
; BF04             Hsize 008 Vsize 024
	dc.b	$00,$02

	spno	$1c,$02,$00c8,$f4
	spno	$1c,$02,$00c8,$fc

msonic_tb_pt00:
; TB1              Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$14,$08,$00cb,$12

msonic_tb_pt01:
; TB2              Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$14,$08,$00ce,$12

msonic_tama_pt00:
; TAMA1            Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$00d1,$fc

msonic_tama_pt01:
; TAMA2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00d3,$f8

msonic_tama_pt02:
; TAMA3            Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$00d7,$f8

msonic_tama_pt03:
; TAMA4            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$10d3,$f8

msonic_tama_pt04:
; TAMA5            Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$10d1,$fc

msonic_tama_pt05:
; TAMA6            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$18d3,$f8

msonic_tama_pt06:
; TAMA7            Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$08d7,$f8

msonic_tama_pt07:
; TAMA8            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$08d3,$f8

_	set	egghead_vram-eggwdow_vram
eggwdow_pt:
	dc.w	eggwdow_pt00-eggwdow_pt
	dc.w	eggwdow_pt01-eggwdow_pt
	dc.w	eggwdow_pt02-eggwdow_pt
	dc.w	eggwdow_pt03-eggwdow_pt
	dc.w	eggwdow_pt04-eggwdow_pt
	dc.w	eggwdow_pt05-eggwdow_pt
	dc.w	eggwdow_pt06-eggwdow_pt
	dc.w	eggwdow_pt07-eggwdow_pt

eggwdow_pt00:
	dc.b	$00,$05

	spno	$f4,$06,$2000,$f0	;WINDOW
	spno	$f4,$06,$2800,$00	;WINDOW

	spno	$04,$04,$2006,$f0	;SUTTER
	spno	$04,$04,$2006,$00	;SUTTER

	spno	$f8,$0d,$0008+_,$f0	;HEAD

eggwdow_pt01:
	dc.b	$00,$05

	spno	$f4,$06,$2000,$f0	;WINDOW
	spno	$f4,$06,$2800,$00	;WINDOW

	spno	$00,$04,$2006,$f0	;SUTTER
	spno	$00,$04,$2006,$00	;SUTTER

	spno	$f8,$0d,$0008+_,$f0	;HEAD

eggwdow_pt02:
	dc.b	$00,$05

	spno	$f4,$06,$2000,$f0	;WINDOW
	spno	$f4,$06,$2800,$00	;WINDOW

	spno	$fc,$04,$2006,$f0	;SUTTER
	spno	$fc,$04,$2006,$00	;SUTTER

	spno	$f8,$0d,$0008+_,$f0	;HEAD

eggwdow_pt03:
	dc.b	$00,$07

	spno	$f4,$06,$2000,$f0	;WINDOW
	spno	$f4,$06,$2800,$00	;WINDOW

	spno	$f8,$04,$2006,$f0	;SUTTER
	spno	$f8,$04,$2006,$00	;SUTTER
	spno	$00,$04,$2006,$f0	;SUTTER
	spno	$00,$04,$2006,$00	;SUTTER

	spno	$f8,$0d,$0008+_,$f0	;HEAD

eggwdow_pt04:
	dc.b	$00,$07

	spno	$f4,$06,$2000,$f0	;WINDOW
	spno	$f4,$06,$2800,$00	;WINDOW

	spno	$f4,$04,$2006,$f0	;SUTTER
	spno	$f4,$04,$2006,$00	;SUTTER
	spno	$fc,$04,$2006,$f0	;SUTTER
	spno	$fc,$04,$2006,$00	;SUTTER

	spno	$f8,$0d,$0008+_,$f0	;HEAD

eggwdow_pt05:
	dc.b	$00,$03

	spno	$f4,$06,$2000,$f0	;WINDOW
	spno	$f4,$06,$2800,$00	;WINDOW

	spno	$f8,$0d,$0008+_,$f0	;HEAD

eggwdow_pt06:
	dc.b	$00,$03

	spno	$f4,$06,$2000,$f0	;WINDOW
	spno	$f4,$06,$2800,$00	;WINDOW

	spno	$f9,$0d,$0008+_,$f0	;HEAD

eggwdow_pt07:
	dc.b	$00,$03

	spno	$f4,$06,$2000,$f0	;WINDOW
	spno	$f4,$06,$2800,$00	;WINDOW

	spno	$f8,$0d,$0010+_,$f0	;HEAD
