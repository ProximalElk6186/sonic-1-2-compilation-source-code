
	xdef	y_lastboss
	xdef	lastboss_pt


*********************************************************
*							*
*	LAST BOSS					*
*							*
*********************************************************
plmaxspds	equ	$a00
pladdspds	equ	$030
plretspds	equ	$100

nocolitimer	equ	$30
mutekitimer	equ	$32
speeduptimer	equ	$34

aircnt		equ	$28		;1: air
plpower		equ	$2b		;1: player power
rideactwkno	equ	$3d		;1: ride action work no

plpower_bb	equ	0		; player power baria
plpower_mb	equ	1		; player power muteki
plpower_sb	equ	2		; player power speedup
plpower_ab	equ	3		; player power akuarangu


colichgflag	equ	$34

r_no2		set	mstno
r_no3		set	mstno+1
atk_cnt_wk	set	direc

init		set	0
wait		set	2
fall		set	$1e
last		set	$20

timer_wk	set	$2a	;2:
oya_adr_wk	set	$2c	;2:

damg_tim_wk	set	$2a	;1:
lbs_kata_wk	set	$2c	;2:
lbs_asi2_wk	set	$2e	;2:
lbs_hand2_wk	set	$30	;2:
lbs_hand1_wk	set	$32	;2:
lbs_asi1_wk	set	$34	;2:
lbs_head_wk	set	$36	;2:
lbs_fire_wk	set	$38	;2:
lbs_asi2b_wk	set	$3a	;2:
lbs_hand2b_wk	set	$3c	;2:
lbs_asi1b_wk	set	$3e	;2:

cd_eggjump	set	3
cd_cmup		set	2
cd_walk0	set	3
cd_shot0	set	4
cd_shot1	set	5
cd_asib		set	6	; NOT DISPLAY BIHIND ASI
;cd_die		set	7
y_lastboss:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_lastboss_init-?act_tbl
		dc.w	y_lbs_body-?act_tbl
		dc.w	y_lbs_kata-?act_tbl
		dc.w	y_lbs_asi2-?act_tbl
		dc.w	y_lbs_hand2-?act_tbl
		dc.w	y_lbs_hand1-?act_tbl
		dc.w	y_lbs_asi1-?act_tbl
		dc.w	y_lbs_head-?act_tbl
		dc.w	y_lbs_fire-?act_tbl
		dc.w	y_lbs_asi2b-?act_tbl
		dc.w	y_lbs_hand2b-?act_tbl
		dc.w	y_lbs_asi1b-?act_tbl
		dc.w	y_lbs_lock-?act_tbl
		dc.w	y_lbs_tget-?act_tbl
		dc.w	y_lbs_megg-?act_tbl
		dc.w	y_lbs_fall-?act_tbl
		dc.w	y_lbs_last-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_lastboss_init:
		lea	y_lastboss_init_tbl(pc),a1
		bsr	y_emy_init3
		move.b	userflag(a0),r_no0(a0)
		rts

*********************************************************
*							*
*	BODY						*
*							*
*********************************************************
die	set	$0e
y_lbs_body:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbsbody_init-?act_tbl
		dc.w	y_lbsbody_wait0-?act_tbl
		dc.w	y_lbsbody_sdfade-?act_tbl
		dc.w	y_lbsbody_cmup-?act_tbl
		dc.w	y_lbsbody_wait1-?act_tbl
		dc.w	y_lbsbody_selec-?act_tbl
		dc.w	y_lbsbody_attack-?act_tbl
		dc.w	y_lbsbody_die-?act_tbl

	*** INITIAL ***
	y_lbsbody_init:
		addq.b	#word,r_no1(a0)
		move.b	#$03,patno(a0)
		move.b	#$05,sprpri(a0)
		lea	lbs_kata_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_hand2_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_asi2_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_hand1_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_asi1_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_head_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_fire_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_asi2b_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_hand2b_set_tbl,a2
		bsr	set_actwk2
		lea	lbs_asi1b_set_tbl,a2
		bsr	set_actwk2
		lea	cmup_move_tbl,a1
		bra	set_koposi

	*** WAIT ***
	y_lbsbody_wait0:
		btst	#cd_cmup,cddat(a0)
		bne.b	?to_cmup
		rts
	?to_cmup:
		addq.b	#word,r_no1(a0)
		move.b	#60,pattim(a0)
	; SOUND FADE OUT
		moveq	#$f9-$100,d0
		jmp	soundset	;@@@		bra	soundset

	*** BGM FADE OUT ***
	y_lbsbody_sdfade:
		subq.b	#$01,pattim(a0)
		bmi.b	?to_fade_end
		rts
	?to_fade_end:
		addq.b	#word,r_no1(a0)
		move.b	#$7a-1,pattim(a0)
		move.w	#-$0100,yspeed(a0)
		movea.w	lbs_fire_wk(a0),a1
		move.b	#$04,r_no1(a1)
	; SET BGM
		moveq	#$94-$100,d0
		jmp	bgmset	;@@@		bra	bgmset

	*** COMES UP ***
	y_lbsbody_cmup:
		subq.b	#$01,pattim(a0)
		beq.b	?to_wait1
	; SET SOUND
		moveq	#$b7-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		jsr	speedset2	;@@@		bsr	speedset2
		lea	cmup_move_tbl,a1
		bra	set_koposi
	?to_wait1:
		addq.b	#word,r_no1(a0)
		clr.w	yspeed(a0)
		move.b	#$20-1,pattim(a0)

	; SET COLLISION
		move.b	#22,colino(a0)
*		move.b	#$01,colicnt(a0)
		move.b	#$0c,colicnt(a0)
		bsr	set_collision

	; CLEAR FIRE
		movea.w	lbs_fire_wk(a0),a1
		move.b	#$06,r_no1(a1)
		rts

	*** WAIT ***
	y_lbsbody_wait1:
		bsr	chk_lbs_damage
		subq.b	#$01,pattim(a0)
		bmi.b	?to_walk0
		rts
	?to_walk0:
		addq.b	#word,r_no1(a0)
		rts

walk		set	0
jump		set	2
shot		set	4
	*** ATTACK SELECT ***
	y_lbsbody_selec:
		bsr	chk_lbs_damage
		addq.b	#word,r_no1(a0)
		move.b	#$20,pattim(a0)
		move.b	atk_cnt_wk(a0),d0
		addq.b	#$01,d0
		move.b	d0,atk_cnt_wk(a0)
		andi.w	#$03,d0
		move.b	?atk_tbl(pc,d0.w),d0
		move.b	d0,r_no2(a0)
		clr.b	r_no3(a0)
		cmpi.b	#jump,d0
		bne.b	?100
	; SET FIRE
		movea.w	lbs_fire_wk(a0),a1
		move.b	#$04,r_no1(a1)
		move.b	#$02,mstno(a1)
	?100:
		rts
	?atk_tbl:
		dc.b	jump,walk,jump,shot

	*************************************************
	*						*
	*	ATTACK					*
	*						*
	*************************************************
	y_lbsbody_attack:
		bsr	chk_lbs_damage
		moveq	#0,d0
		move.b	r_no2(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbsbody_walk-?act_tbl
		dc.w	y_lbsbody_jump-?act_tbl
		dc.w	y_lbsbody_shot-?act_tbl


	*****************************************
	*					*
	*	WAIT				*
	*					*
	*****************************************
	y_lbsbody_wait2:
		subq.b	#$01,pattim(a0)
		bmi.b	?to_next
		rts
	?to_next:
		addq.b	#word,r_no2(a0)
		rts

	*****************************************
	*					*
	*	WALK				*
	*					*
	*****************************************
	y_lbsbody_walk:
		moveq	#0,d0
		move.b	r_no3(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbsbody_wait3-?act_tbl
		dc.w	y_lbsbody_walk0-?act_tbl
		dc.w	y_lbsbody_wait3-?act_tbl
		dc.w	y_lbsbody_walk1-?act_tbl

	*** WAIT ***
	y_lbsbody_wait3:
		subq.b	#$01,pattim(a0)
		bmi.b	?to_next
		rts
	?to_next:
		addq.b	#word,r_no3(a0)
		rts

	*** WALK ( front ) ***
	y_lbsbody_walk0:
		lea	walk0_mg,a1
		bsr	speedset3
		bne.b	?to_wait1
		rts
	?to_wait1:
		addq.b	#word,r_no3(a0)
		move.b	#$40,pattim(a0)
		rts

	*** WALK ( front ) ***
	y_lbsbody_walk1:
		lea	walk1_mg,a1
		bsr	speedset3
		bne.b	?to_wait2
		rts
	?to_wait2:
		subq.b	#word,r_no1(a0)
		move.b	#$40,pattim(a0)
		rts


	*****************************************
	*					*
	*	JUMP				*
	*					*
	*****************************************
	y_lbsbody_jump:
		moveq	#0,d0
		move.b	r_no3(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbsbody_wait3-?act_tbl
		dc.w	y_lbsbody_jump0-?act_tbl
		dc.w	y_lbsbody_jump1-?act_tbl
		dc.w	y_lbsbody_wait3-?act_tbl
		dc.w	y_lbsbody_lock0-?act_tbl
		dc.w	y_lbsbody_down0-?act_tbl
		dc.w	y_lbsbody_down1-?act_tbl
		dc.w	y_lbsbody_smegg-?act_tbl


	*** JUMP 0 ***
	y_lbsbody_jump0:
		lea	jump0_mg,a1
		bsr	speedset3
		bne.b	?to_wait3
		rts
	?to_wait3:
		addq.b	#word,r_no3(a0)
		move.b	#$80,pattim(a0)
		clr.w	xspeed(a0)
		move.w	#-$0200,yspeed(a0)
		rts

	*** JUMP 1 ***
	y_lbsbody_jump1:
		subq.b	#$01,pattim(a0)
		bmi.b	?to_wait3
		move.b	systemtimer+3,d0
		andi.b	#$1f,d0
		bne.b	?100
	; SET SOUND
		moveq	#$dc-$100,d0
		jsr	soundsetf	;@@@		bsr	soundsetf
	?100:
		jsr	speedset2	;@@@		bsr	speedset2
		lea	cmup_move_tbl,a1
		bra	set_koposi
	?to_wait3:
		addq.b	#word,r_no3(a0)
		clr.w	yspeed(a0)
	; SET LOCK
		lea	lbs_lock_set_tbl,a2
		bsr	set_actwk2
		clr.w	xspeed(a0)
		clr.w	userflag(a0)
		rts

	*** LOCK 0 ***
	y_lbsbody_lock0:
		move.w	userflag(a0),d0
		bne.b	?to_down
		rts
	?to_down:
		addq.b	#word,r_no3(a0)
		move.w	d0,xposi(a0)
		bclr	#af_lrrev,actflg(a0)
		cmpi.w	#$780,d0
		bcc.b	?100
		bset	#af_lrrev,actflg(a0)
	?100:
		bsr	set_lrrev
		move.w	#$0800,yspeed(a0)
		move.b	#$20,pattim(a0)
		rts

	*** DOWN 0 ***
	y_lbsbody_down0:
		subq.b	#$01,pattim(a0)
		bmi.b	?to_down1
		jsr	speedset2	;@@@		bsr	speedset2
		lea	cmup_move_tbl,a1
		bra	set_koposi
	?to_down1:
		addq.b	#word,r_no3(a0)
		clr.w	yspeed(a0)
		move.b	#$01,scrollshake
		move.w	#$40,logotimer
	; CLEAR FIRE
		movea.w	lbs_fire_wk(a0),a1
		move.b	#$06,r_no1(a1)
	; SET SOUND
		moveq	#$b9-$100,d0
		jmp	soundset	;@@@		bra	soundset

	*** DOWN 1 ***
	y_lbsbody_down1:
		lea	land0_mg,a1
		bsr	speedset3
		bne.b	?to_selec
		rts
	?to_selec:
		lea	cmup_move_tbl,a1
		bsr	set_koposi
		bsr	chk_pl_dir
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		subq.w	#$02,d0
	?100:
		tst.w	d0
		bne.b	?to_megg
		subq.b	#word,r_no1(a0)
		rts
	?to_megg:
		addq.b	#word,r_no3(a0)
		move.b	#$60,pattim(a0)
		bra	set_megg		; SET MINI EGGMAN

	*** SHOT MINI EGGMAN  ***
	y_lbsbody_smegg:
		subq.b	#$01,pattim(a0)
		bmi.b	?to_selec
		rts
	?to_selec:
		subq.b	#word,r_no1(a0)
		rts

	*****************************************
	*					*
	*	SHOT				*
	*					*
	*****************************************
	y_lbsbody_shot:
		moveq	#0,d0
		move.b	r_no3(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbsbody_wait3-?act_tbl
		dc.w	y_lbsbody_shot0-?act_tbl
		dc.w	y_lbsbody_wait3-?act_tbl
		dc.w	y_lbsbody_shot1-?act_tbl
		dc.w	y_lbsbody_wait3-?act_tbl
		dc.w	y_lbsbody_shot2-?act_tbl

	y_lbsbody_shot0:
		bset	#cd_asib,cddat(a0)
		lea	shot0_mg,a1
		bsr	speedset3
		bne.b	?to_wait3
		rts
	?to_wait3:
		bsr	chk_pl_dir
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		subq.w	#$02,d0
	?100:
		tst.w	d0
		bne.b	?to_set_megg
		addq.b	#word,r_no3(a0)
		move.b	#$40,pattim(a0)
		bset	#cd_shot0,cddat(a0)
		rts
	?to_set_megg:
		move.b	#$08,r_no3(a0)
		move.b	#$20,pattim(a0)
		bra	set_megg

	y_lbsbody_shot1:
		subq.b	#$01,pattim(a0)
		bmi.b	?to_shot2
		rts
	?to_shot2:
		addq.b	#word,r_no3(a0)
		bset	#cd_shot1,cddat(a0)
		move.b	#$40,pattim(a0)
		rts

	y_lbsbody_shot2:
		lea	shot1_mg,a1
		bsr	speedset3
		bne.b	?to_selec
		rts
	?to_selec:
		subq.b	#word,r_no1(a0)
		bclr	#cd_asib,cddat(a0)
		rts

	*************************************************
	*						*
	*	DIE					*
	*						*
	*************************************************
	y_lbsbody_die:
		moveq	#0,d0
		move.b	r_no2(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbsbody_die0-?act_tbl
		dc.w	y_lbsbody_die1-?act_tbl
		dc.w	y_lbsbody_die2-?act_tbl

	y_lbsbody_die0:
		jsr	bossbomb	;@@@		bsr	bossbomb
		jsr	speedset	;@@@		bsr	speedset
		move.w	yposi(a0),d0
		cmpi.w	#$15c,d0
		bcc.b	?chk
		rts
	?chk:
		move.w	#$15c,yposi(a0)
		move.w	yspeed(a0),d0
		bmi.b	?to_die1
		lsr.w	#2,d0
		cmpi.w	#$0100,d0
		bcs.b	?to_die1
		neg.w	d0
		move.w	d0,yspeed(a0)
		rts
	?to_die1:
		addq.b	#word,r_no2(a0)
		move.b	#$40,pattim(a0)
		rts

	y_lbsbody_die1:
		subq.b	#$01,pattim(a0)
		bmi.b	?to_die2
		jmp	bossbomb	;@@@		bra	bossbomb
	?to_die2:
		addq.b	#word,r_no2(a0)
		st.b	plautoflag

	ifnz	0
	move.b	#1,clchgflagss
	move.b	#15,clchgtimss		; color change timer
	move.b	#1,ssonicflag
	move.b	#$81,playerwk+playerflag
	move.b	#31,playerwk+mstno
	move.b	#ssfx_act,actwk15
	move.w	#plmaxspds,plmaxspdwk
	move.w	#pladdspds,pladdspdwk
	move.w	#plretspds,plretspdwk
	move.w	#0,playerwk+mutekitimer
	bset.b	#plpower_mb,plpower(a1)	*player power muteki
	move.w	#$df,d0
	jsr	soundset
	endif

		move.w	#$1000,scralim_right
		rts

	y_lbsbody_die2:
		move.w	#$0808,swdata
		cmpi.w	#$840,scra_h_posit
		bcc.b	?to_die3
		rts
	?to_die3:
		move.b	#last,r_no0(a0)
		clr.b	r_no1(a0)
		move.w	#$20,timer_wk(a0)
		move.b	#$01,scrollshake
		move.w	#$1000,logotimer
		movea.w	lbs_head_wk(a0),a1
		jmp	frameout2	;@@@		bra	frameout2

*********************************************************
*							*
*	LAST						*
*							*
*********************************************************
y_lbs_last:
		move.b	systemtimer+3,d0
		andi.b	#$1f,d0
		bne.b	?100
	; SET SOUND
		moveq	#$e1-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		subq.w	#$01,timer_wk(a0)
	?100:
		lea	playerwk,a1
		move.w	xposi(a1),d0
		sub.w	timer_wk(a0),d0
		move.w	d0,xposi(a0)
		move.w	yposi(a1),yposi(a0)
		bsr	lastbomb

		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbsbody_last0-?act_tbl
		dc.w	y_lbsbody_last1-?act_tbl

	y_lbsbody_last0:
		lea	playerwk,a1
		cmpi.w	#$ec0,xposi(a1)
		bcc.b	?to_last1
		rts
	?to_last1:
		addq.b	#word,r_no1(a0)
		move.w	#00*2*256+64-1,startcolor	; start color no & counter
		move.b	#7*3+1,pattim(a0)
		move.w	#$7fff,clchgtim		; color change timer
		rts

	y_lbsbody_last1:
		subq.b	#$01,pattim(a0)
		beq.w	?frameout
		movea.l	a0,a1
		lea	colorwk,a0
		moveq	#64-1,d0
	?loop2:
		jsr	flashout2	;@@@		bsr.b	flashout2
		dbra	d0,?loop2
		movea.l	a1,a0
		rts
	?frameout:
		move.l	#$0eee0eee,d0
		lea	colorwk,a1
		moveq	#64/2-1,d6
	?loop0:
		move.l	d0,(a1)+
		dbra	d6,?loop0
	; SOUND FADE OUT
		moveq	#$f9-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		move.b	#endingmd,gmmode
		bra	frameout_	;@@@		bra	frameout








*********************************************************
*							*
*	KATA 						*
*							*
*********************************************************
y_lbs_kata:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		lea	?posi_tbl(pc),a1
		bsr	set_posi
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_kata_init-?act_tbl
		dc.w	y_lbs_kata_wait-?act_tbl

	?posi_tbl:
		dc.w	$000c,-$0014

	y_lbs_kata_init:
		addq.b	#word,r_no1(a0)
		move.b	#$04,patno(a0)
		rts

	y_lbs_kata_wait:
		rts


*********************************************************
*							*
*	ASI 2						*
*							*
*********************************************************
y_lbs_asi2:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_asi2_init-?act_tbl
		dc.w	y_lbs_asi2_wait-?act_tbl

	y_lbs_asi2_init:
		addq.b	#word,r_no1(a0)
		move.b	#11,patno(a0)
		rts

	y_lbs_asi2_wait:
		rts

*********************************************************
*							*
*	HAND 2 						*
*							*
*********************************************************
save_yposi	set	$2e	;2:
y_lbs_hand2:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		tst.b	(a0)
		beq.w	return
		btst	#cd_asib,cddat(a0)
		bne.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_hand2_init-?act_tbl
		dc.w	y_lbs_hand2_wait-?act_tbl
		dc.w	y_lbs_hand2_down-?act_tbl
		dc.w	y_lbs_hand2_shot-?act_tbl
		dc.w	y_lbs_hand2_return-?act_tbl

	y_lbs_hand2_init:
		addq.b	#word,r_no1(a0)
		move.b	#$06,patno(a0)
		rts

	y_lbs_hand2_wait:
		movea.w	oya_adr_wk(a0),a1
		bclr	#cd_shot0,cddat(a1)
		bne.b	?to_down
		rts
	?to_down:
		addq.b	#word,r_no1(a0)
		move.w	#$10,timer_wk(a0)
		move.w	yposi(a0),save_yposi(a0)
		rts

	y_lbs_hand2_down:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_shot
		addi.w	#$0020,yspeed(a0)
		jmp	speedset2	;@@@		bra	speedset2
	?to_shot:
		addq.b	#word,r_no1(a0)
		move.w	#$20,timer_wk(a0)
		bsr	chk_pl_dir
		tst.w	d2
		bpl.b	?100
		neg.w	d2
	?100:
		cmpi.w	#$100,d2
		bcs.b	?200
		move.w	#$00ff,d2
	?200:
		andi.w	#$00c0,d2
		lsr.w	#5,d2
		move.w	?spd_tbl(pc,d2.w),d2
		tst.w	d1
		bne.b	?300
		neg.w	d2
	?300:
		move.w	d2,yspeed(a0)
		move.w	#$0800,d2
		movea.w	oya_adr_wk(a0),a1
		btst	#af_lrrev,actflg(a0)
		bne.b	?400
		neg.w	d2
	?400:
		move.w	d2,xspeed(a0)
	; SET SOUND
		moveq	#$bc-$100,d0
		jmp	soundset	;@@@		bra	soundset

	?spd_tbl:
		dc.w	$0200,$0100,$0080,$0000

	y_lbs_hand2_shot:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_return
		jmp	speedset2	;@@@		bra	speedset2
	?to_return:
		addq.b	#word,r_no1(a0)
		neg.w	xspeed(a0)
		move.w	#$20,timer_wk(a0)
		move.w	save_yposi(a0),d0
		sub.w	yposi(a0),d0
		asl.w	#3,d0
		move.w	d0,yspeed(a0)
		rts

	y_lbs_hand2_return:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_marge
		jmp	speedset2	;@@@		bra	speedset2
	?to_marge:
		move.b	#$02,r_no1(a0)
		clr.w	xspeed(a0)
		clr.w	yspeed(a0)
		rts


*********************************************************
*							*
*	HAND 1 						*
*							*
*********************************************************
y_lbs_hand1:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_hand1_init-?act_tbl
		dc.w	y_lbs_hand1_wait-?act_tbl

	y_lbs_hand1_init:
		addq.b	#word,r_no1(a0)
		move.b	#$05,patno(a0)
		rts

	y_lbs_hand1_wait:
		rts

*********************************************************
*							*
*	ASI 1 						*
*							*
*********************************************************
y_lbs_asi1:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_asi1_init-?act_tbl
		dc.w	y_lbs_asi1_wait-?act_tbl

	y_lbs_asi1_init:
		addq.b	#word,r_no1(a0)
		move.b	#10,patno(a0)
		rts

	y_lbs_asi1_wait:
		rts

*********************************************************
*							*
*	HEAD						*
*							*
*********************************************************
y_lbs_head:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		lea	?posi_tbl(pc),a1
		bsr	set_posi
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_head_init-?act_tbl
		dc.w	y_lbs_head_wait0-?act_tbl
		dc.w	y_lbs_head_pchg-?act_tbl
		dc.w	y_lbs_head_wait1-?act_tbl
		dc.w	y_lbs_head_cmup-?act_tbl

	?posi_tbl:
		dc.w	$0000,-$0034

	y_lbs_head_init:
		addq.b	#word,r_no1(a0)
		move.b	#21,patno(a0)
		rts

	y_lbs_head_wait0:
		movea.w	logotimer,a1
		btst	#cd_eggjump,cddat(a1)
		bne.b	?to_pchg
		rts
	?to_pchg:
		addq.b	#word,r_no1(a0)
		move.w	#$40,timer_wk(a0)
		rts

	y_lbs_head_pchg:
		lea	lbshead_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub

	y_lbs_head_wait1:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_cmup
		jmp	actionsub	;@@@		bra	actionsub
	?to_cmup:
		addq.b	#word,r_no1(a0)
		movea.w	oya_adr_wk(a0),a1
		bset	#cd_cmup,cddat(a1)
		jmp	actionsub	;@@@		bra	actionsub

	y_lbs_head_cmup:
		move.b	#$ff,colicnt(a0)
		jmp	actionsub	;@@@		bra	actionsub

*********************************************************
*							*
*	FIRE						*
*							*
*********************************************************
y_lbs_fire:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		lea	?posi_tbl(pc),a1
		bra	set_posi

	?act_tbl:
		dc.w	y_lbs_fire_init-?act_tbl
		dc.w	y_lbs_fire_wait-?act_tbl
		dc.w	y_lbs_fire_pchg0-?act_tbl
		dc.w	y_lbs_fire_pchg1-?act_tbl
		dc.w	y_lbs_fire_wait-?act_tbl

	?posi_tbl:
		dc.w	$0038,$0018

	y_lbs_fire_init:
		addq.b	#word,r_no1(a0)
		move.b	#12,patno(a0)
		rts

	y_lbs_fire_wait:
		move.b	#$03,mstno(a0)
	y_lbs_fire_pchg0:
		lea	lbsfire_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub

	y_lbs_fire_pchg1:
		move.b	#$01,mstno(a0)
		bra	y_lbs_fire_pchg0


*********************************************************
*							*
*	ASI 2 BACK					*
*							*
*********************************************************
y_lbs_asi2b:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_asi2b_init-?act_tbl
		dc.w	y_lbs_asi2b_wait-?act_tbl

	y_lbs_asi2b_init:
		addq.b	#word,r_no1(a0)
		move.b	#11,patno(a0)
		move.b	#$05,sprpri(a0)
		rts

	y_lbs_asi2b_wait:
		rts

*********************************************************
*							*
*	HAND B 						*
*							*
*********************************************************
y_lbs_hand2b:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_hand2b_init-?act_tbl
		dc.w	y_lbs_hand2b_wait-?act_tbl
		dc.w	y_lbs_hand2_down-?act_tbl
		dc.w	y_lbs_hand2_shot-?act_tbl
		dc.w	y_lbs_hand2_return-?act_tbl

	y_lbs_hand2b_init:
		addq.b	#word,r_no1(a0)
		move.b	#$06,patno(a0)
		move.b	#$05,sprpri(a0)
		rts

	y_lbs_hand2b_wait:
		movea.w	oya_adr_wk(a0),a1
		bclr	#cd_shot1,cddat(a1)
		bne.b	?to_down
		rts
	?to_down:
		addq.b	#word,r_no1(a0)
		move.w	#$10,timer_wk(a0)
		move.w	yposi(a0),save_yposi(a0)
		rts

*********************************************************
*							*
*	ASI 1 						*
*							*
*********************************************************
y_lbs_asi1b:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_lbs_asi1b_init-?act_tbl
		dc.w	y_lbs_asi1b_wait-?act_tbl

	y_lbs_asi1b_init:
		addq.b	#word,r_no1(a0)
		move.b	#10,patno(a0)
		move.b	#$05,sprpri(a0)
		rts

	y_lbs_asi1b_wait:
		rts


*********************************************************
*							*
*	LOCK 						*
*							*
*********************************************************
save_speed	set	$30
picon_wk	set	direc
y_lbs_lock:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbs_lock_init-?act_tbl
		dc.w	y_lbs_lock_flow-?act_tbl
		dc.w	y_lbs_lock_lock-?act_tbl

	y_lbs_lock_init:
		addq.b	#word,r_no1(a0)
		move.b	#16,patno(a0)
		ori.w	#$8000,sproffset(a0)
		move.b	#$01,sprpri(a0)
		move.w	#$a0,timer_wk(a0)
		lea	playerwk,a1
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		move.w	xspeed(a1),save_speed(a0)
		move.w	yspeed(a1),save_speed+2(a0)
		move.w	#$0018,picon_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_lbs_lock_flow:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_lock
		lea	save_speed+$10(a0),a1
		movea.l	a1,a2
		move.w	-(a1),yspeed(a0)
		move.w	-(a1),xspeed(a0)
		moveq	#$03-1,d6
	?loop0:
		move.l	-(a1),-(a2)
		dbra	d6,?loop0

		lea	playerwk,a2
		move.w	xspeed(a2),d0
		bne.b	?100
		move.w	xposi(a2),xposi(a0)
	?100:
		move.w	d0,(a1)+
		move.w	yspeed(a2),d0
		bne.b	?200
		move.w	yposi(a2),yposi(a0)
	?200:
		move.w	d0,(a1)+

		jsr	speedset2	;@@@		bsr	speedset2

		lea	lbslock_pg,a1
		jsr	patchg	;@@@		bsr	patchg
	; SET SOUND
		subq.b	#$01,picon_wk(a0)
		bpl.b	?300
		subq.b	#$01,picon_wk+1(a0)
		move.b	picon_wk+1(a0),picon_wk(a0)
		moveq	#$a8-$100,d0
		jsr	soundset	;@@@		bsr	soundset
	?300:
		jmp	actionsub	;@@@		bra	actionsub
	?to_lock:
		addq.b	#word,r_no1(a0)
		move.w	#$40,timer_wk(a0)
		move.b	#$04,picon_wk(a0)
		lea	playerwk,a1
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		** SET  TARGET **
		lea	lbs_tget_set_tbl,a2
		bsr	set_actwk2
		clr.w	xspeed(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_lbs_lock_lock:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?frameout
		lea	lbslock_pg,a1
		jsr	patchg	;@@@		bsr	patchg
	; SET SOUND
		subq.b	#$01,picon_wk(a0)
		bpl.b	?100
		move.b	#$04,picon_wk(a0)
		moveq	#$a8-$100,d0
		jsr	soundset	;@@@		bsr	soundset
	?100:
		jmp	actionsub	;@@@		bra	actionsub
	?frameout:
		movea.w	oya_adr_wk(a0),a1
		move.w	xposi(a0),userflag(a1)
		bra	frameout_	;@@@		bra	frameout


*********************************************************
*							*
*	TARGET 						*
*							*
*********************************************************
y_lbs_tget:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbs_tget_init-?act_tbl
		dc.w	y_lbs_tget_wait-?act_tbl

	y_lbs_tget_init:
		addq.b	#word,r_no1(a0)
		move.b	#20,patno(a0)
		move.b	#$01,sprpri(a0)
		ori.w	#$8000,sproffset(a0)
		move.w	#$04,timer_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_lbs_tget_wait:
		movea.w	oya_adr_wk(a0),a1
		tst.b	(a1)
		beq.w	frameout_	;@@@		beq.w	frameout
		subq.w	#$01,timer_wk(a0)
		bne.b	?100
		move.w	#$04,timer_wk(a0)
		bchg	#5,sproffset(a0)
	?100:
		jmp	actionsub	;@@@		bra	actionsub


*********************************************************
*							*
*	MINI EGGMAN					*
*							*
*********************************************************
y_lbs_megg:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_lbs_megg_init-?act_tbl
		dc.w	y_lbs_megg_fall-?act_tbl
		dc.w	y_lbs_megg_wait-?act_tbl
		dc.w	y_lbs_megg_expl-?act_tbl

	y_lbs_megg_init:
		addq.b	#word,r_no1(a0)
		move.b	#14,patno(a0)
		move.b	#9+$80,colino(a0)
		move.b	#5,sprpri(a0)
		move.b	#$18/2,sprhsize(a0)
		lea	?posi_tbl(pc),a1
		bsr	set_posi
		jmp	actionsub	;@@@		bra	actionsub
	?posi_tbl:
		dc.w	$0038,-$0014

	y_lbs_megg_fall:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_die,cddat(a1)
		bne.b	expl_ini
		jsr	speedset	;@@@		bsr	speedset
		move.w	yposi(a0),d0
		cmpi.w	#$170,d0
		bcc.b	?to_wait
		jmp	actionsub	;@@@		bra	actionsub
	?to_wait:
		addq.b	#word,r_no1(a0)
		move.w	#$170,yposi(a0)
		move.w	#$40,timer_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_lbs_megg_wait:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_die,cddat(a1)
		bne.b	expl_ini
		subq.w	#$01,timer_wk(a0)
		bmi.b	expl_ini
		jmp	actionsub	;@@@		bra	actionsub
	expl_ini:
		move.b	#$06,r_no1(a0)
		move.l	#billbombpat,patbase(a0)
		move.w	#$0580,sproffset(a0)
		move.b	#1,sprpri(a0)
		move.b	#8-1,pattim(a0)
		move.b	#0,patno(a0)
		move.w	#$c4,d0
		jsr	soundset
		jmp	actionsub	;@@@		bra	actionsub

	y_lbs_megg_expl:
		subq.b	#1,pattim(a0)
		bpl.b	?jump
		move.b	#8-1,pattim(a0)
		addq.b	#1,patno(a0)
		cmpi.b	#5,patno(a0)
		bcs.b	?jump
		clr.b	colino(a0)
		cmpi.b	#7,patno(a0)
		beq.w	frameout_	;@@@		beq.w	frameout
	?jump:
		jmp	actionsub	;@@@		bra.w	actionsub


*********************************************************
*							*
*	FALL						*
*							*
*********************************************************
y_lbs_fall:
		subq.w	#$01,timer_wk(a0)
		bmi.w	frameout_	;@@@		bmi.w	frameout
		jsr	speedset	;@@@		bsr	speedset
		jmp	actionsub	;@@@		bra.w	actionsub








*********************************************************
*							*
*	BOMB						*
*							*
*********************************************************
lastbomb:
;		move.b	systemtimer+3,d0	
;		andi.b	#3,d0			
;		bne.b	?ret
		jsr	actwkchk
		bne.b	?ret			;z=0:ok	z=1:no
		move.b	#billbomb_act,actno(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		jsr	random
		move.w	d0,d1
		moveq	#0,d1
		move.b	d0,d1
		lsr.b	#2,d1
		subi.w	#$60/2,d1
		add.w	d1,xposi(a1)
		lsr.w	#8,d0
		lsr.b	#2,d0
		subi.w	#$60/2,d0
		add.w	d0,yposi(a1)
	?ret:
		rts


*********************************************************
*							*
*	CHECK DAMAGE					*
*							*
*********************************************************
chk_lbs_damage:
		tst.b	colicnt(a0)
		beq.s	?die

		tst.b	damg_tim_wk(a0)		
		bne.b	?jump


		tst.b	colino(a0)		
		beq.b	?coll

	; CHECK HEAD
		movea.w	lbs_head_wk(a0),a1
		tst.b	colino(a1)
		bne.b	?jump2
		clr.b	colino(a0)
		subq.b	#$01,colicnt(a0)
		beq.b	?die

	?coll:
		move.b	#60,damg_tim_wk(a0)	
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
		move.b	#22,colino(a0)
		movea.w	lbs_head_wk(a0),a1
		move.b	#42,colino(a1)
	?jump2:
		rts
	?die:		
		moveq	#1000/10,d0
		bsr.w	scoreup
		clr.b	pattim(a0)
		move.b	#die,r_no1(a0)	
		bset	#cd_die,cddat(a0)
		clr.b	r_no2(a0)
		clr.b	colino(a0)
		clr.w	xspeed(a0)
		clr.w	yspeed(a0)
		bsr	clr_collision
		bsr	set_kospeed
		movea.w	lbs_fire_wk(a0),a1
		jsr	frameout2	;@@@		bsr	frameout2
		addq.w	#$04,a7
		rts

set_kospeed:
		lea	?wk_tbl,a1
		lea	?speed_tbl(pc),a2
		moveq	#$00,d0
		moveq	#08-1,d6
	?loop0:
		move.b	(a1)+,d0
		movea.w	(a0,d0.w),a3
		move.b	#fall,r_no0(a3)
		clr.b	r_no1(a3)
		move.w	#$80,timer_wk(a3)
		move.w	(a2)+,xspeed(a3)
		move.w	(a2)+,yspeed(a3)
		dbra	d6,?loop0
		rts

	?speed_tbl:
		dc.w	$0200,-$0400
		dc.w	-$0100,-$0100
		dc.w	$0300,-$0300
		dc.w	-$0100,-$0400
		dc.w	$0180,-$0200
		dc.w	-$0200,-$0300
		dc.w	$0000,-$0400
		dc.w	$0100,-$0300

?wk_tbl:
	dc.b	lbs_kata_wk,lbs_asi2_wk,lbs_hand2_wk,lbs_hand1_wk
	dc.b	lbs_asi1_wk,lbs_asi2b_wk,lbs_hand2b_wk,lbs_asi1b_wk

*********************************************************
*							*
*	SET COLLISION					*
*							*
*********************************************************
set_collision:
		lea	lbs_wk_tbl(pc),a1
		lea	?coll_tbl(pc),a2
		moveq	#$00,d0
		moveq	#10-1,d6
	?loop0:
		move.b	(a1)+,d0
		movea.w	(a0,d0.w),a3
		move.b	(a2)+,colino(a3)
		dbra	d6,?loop0
		rts

?coll_tbl:
	dc.b	0,15+$80,28+$80,0
	dc.b	06+$80,42,11+$80,15+$80
	dc.b	28+$80,11+$80
lbs_wk_tbl:
	dc.b	lbs_kata_wk,lbs_asi2_wk,lbs_hand2_wk,lbs_hand1_wk
	dc.b	lbs_asi1_wk,lbs_head_wk,lbs_fire_wk,lbs_asi2b_wk
	dc.b	lbs_hand2b_wk,lbs_asi1b_wk


*********************************************************
*							*
*	CLEAR COLLISION					*
*							*
*********************************************************
clr_collision:
		lea	lbs_wk_tbl(pc),a1
		moveq	#$00,d0
		moveq	#10-1,d6
	?loop0:
		move.b	(a1)+,d0
		movea.w	(a0,d0.w),a3
		clr.b	colino(a3)
		dbra	d6,?loop0
		rts




*********************************************************
*							*
*	SET MINI EGGMAN					*
*							*
*********************************************************
set_megg:
		lea	?spd_tbl(pc),a3
		moveq	#$02-1,d6
	?loop0:
		lea	lbs_megg_set_tbl,a2
		bsr	set_actwk2
		move.w	(a3)+,d0
		btst	#af_lrrev,actflg(a0)
		beq.b	?200
		neg.w	d0
	?200:
		move.w	d0,xspeed(a1)
		move.w	(a3)+,yspeed(a1)
		dbra	d6,?loop0
		rts

	?spd_tbl:
		dc.w	$0060,-$0800
		dc.w	$00c0,-$0a00


*********************************************************
*							*
*	SET RIVERCE FLAG				*
*							*
*********************************************************
;lbs_kata_wk	set	$2a	;2:
;lbs_asi2_wk	set	$2c	;2:
;lbs_hand2_wk	set	$2e	;2:
;lbs_handb_wk	set	$30	;2:
;lbs_hand1_wk	set	$32	;2:
;lbs_asi1_wk	set	$34	;2:
;lbs_head_wk	set	$36	;2:
;lbs_fire_wk	set	$38	;2:
;lbs_asi2b_wk	set	$3a	;2:
;lbs_hand2b_wk	set	$3c	;2:
;lbs_asi1b_wk	set	$3e	;2:
set_lrrev:
		move.b	actflg(a0),d0
		andi.b	#lrrev_od,d0
		moveq	#$00,d1
		lea	?wk_tbl(pc),a1
	?loop0:
		move.b	(a1)+,d1
		beq.w	return
		movea.w	(a0,d1.w),a2
		move.b	actflg(a2),d2
		andi.b	#$ff-lrrev_od,d2
		or.b	d0,d2
		move.b	d2,actflg(a2)

		move.b	cddat(a2),d2
		andi.b	#$ff-lrrev_od,d2
		or.b	d0,d2
		move.b	d2,cddat(a2)
		bra	?loop0
?wk_tbl:
	dc.b	lbs_kata_wk,lbs_asi2_wk,lbs_hand2_wk,lbs_hand1_wk,lbs_asi1_wk
	dc.b	lbs_head_wk,lbs_fire_wk,lbs_asi2b_wk,lbs_hand2b_wk,lbs_asi1b_wk
	dc.b	0
	;;;	even

*********************************************************
*							*
*	SPEED SET					*
*							*
*********************************************************
speedset3:
		movea.l	(a1)+,a2
		moveq	#$00,d0
		move.b	patcnt(a0),d0
		move.b	(a1,d0.w),d0
		move.b	d0,d1
		moveq	#$00,d4
		andi.w	#$c0,d1
		beq.b	?50
		bsr	?set_etc
	?50:
		add.w	d0,d0
		adda.w	(a2,d0.w),a2
		move.b	(a2)+,d0
		move.b	(a2)+,d3
		move.b	pattimm(a0),d2
		addq.b	#$01,d2
		cmp.b	d3,d2
		bcs.b	?100
		addq.b	#$01,patcnt(a0)
		moveq	#$00,d2
	?100:
		move.b	d2,pattimm(a0)
		moveq	#$00,d5
	?loop0:
		move.b	(a2)+,d5
		movea.w	(a0,d5.w),a3
		tst.w	d5
		bne.b	?200
		movea.l	a0,a3
	?200:
		move.l	xposi(a3),d2
		move.b	(a2)+,d1
		ext.w	d1
		asl.w	#4,d1
		btst	#af_lrrev,actflg(a0)
		beq.b	?250
		neg.w	d1
	?250:
		tst.w	d4
		beq.b	?300
		neg.w	d1
	?300:
		ext.l	d1
		asl.l	#8,d1
		add.l	d1,d2
		move.l	d2,xposi(a3)
		move.l	yposi(a3),d3
		move.b	(a2)+,d1
		ext.w	d1
		asl.w	#4,d1
		tst.w	d4
		beq.b	?400
		neg.w	d1
	?400:
		ext.l	d1
		asl.l	#8,d1
		add.l	d1,d3
		move.l	d3,yposi(a3)
		dbra	d0,?loop0
		moveq	#$00,d1
		rts

	?nz_ret:
		clr.b	patcnt(a0)
		moveq	#$01,d1
	?ret:
		rts


	?set_etc:
		andi.b	#$3f,d0
		rol.b	#3,d1
		move.w	?etc_tbl-2(pc,d1.w),d1
		jmp	?etc_tbl(pc,d1.w)

	?etc_tbl:
		dc.w	?set_sound-?etc_tbl
		dc.w	?set_rev-?etc_tbl
		dc.w	?set_end-?etc_tbl
	?set_sound:
		tst.b	pattimm(a0)
		bne.b	?ret
		move.b	patcnt(a0),d1
		addq.b	#$01,d1
		move.b	(a1,d1.w),d0
		jsr	soundset	;@@@		bsr	soundset
		addq.b	#$01,d1
		move.b	d1,patcnt(a0)
		move.b	(a1,d1.w),d0
		move.b	d0,d1
		andi.b	#$c0,d1
		bne.b	?set_etc
		rts
	?set_rev:
		moveq	#$01,d4		; SPEED NEG FLAG ON
		rts
	?set_end:
		addq.w	#$04,a7
		bra	?nz_ret


*********************************************************
*							*
*	SET POSITION					*
*							*
*********************************************************
set_posi:
		movea.w	oya_adr_wk(a0),a2
		move.w	xposi(a2),d0
		move.w	(a1)+,d1
		btst	#af_lrrev,actflg(a2)
		beq.b	?100
		neg.w	d1
	?100:
		add.w	d1,d0
		move.w	d0,xposi(a0)
		move.w	yposi(a2),d0
		add.w	(a1)+,d0
		move.w	d0,yposi(a0)
		rts

set_koposi:
		moveq	#$00,d0
		moveq	#$00,d6
		move.b	(a1)+,d6
	?loop0:
		move.b	(a1)+,d0
		movea.w	(a0,d0.w),a2
		move.w	xposi(a0),d1
		move.b	(a1)+,d2
		ext.w	d2
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		neg.w	d2
	?100:
		add.w	d2,d1
		move.w	d1,xposi(a2)
		move.w	yposi(a0),d1
		move.b	(a1)+,d2
		ext.w	d2
		add.w	d2,d1
		move.w	d1,yposi(a2)
		dbra	d6,?loop0
		rts

*********************************************************
*							*
*	MOVE TABLE					*
*							*
*********************************************************
;lbs_kata_wk	set	$2a	;2:
;lbs_asi2_wk	set	$2c	;2:
;lbs_hand2_wk	set	$2e	;2:
;lbs_handb_wk	set	$30	;2:
;lbs_hand1_wk	set	$32	;2:
;lbs_asi1_wk	set	$34	;2:
;lbs_head_wk	set	$36	;2:
;lbs_fire_wk	set	$38	;2:
;lbs_asi2b_wk	set	$3a	;2:
;lbs_hand2b_wk	set	$3c	;2:
;lbs_asi1b_wk	set	$3e	;2:
cmup_move_tbl:
	dc.b	$07-1
	dc.b	lbs_asi2_wk,-$04,$3c
	dc.b	lbs_hand2_wk,-$0c,$08
	dc.b	lbs_hand1_wk,$0c,-$08
	dc.b	lbs_asi1_wk,$04,$24
	dc.b	lbs_asi2b_wk,-$04,$3c
	dc.b	lbs_hand2b_wk,-$0c,$08
	dc.b	lbs_asi1b_wk,$04,$24
;;;	even

*************************************************
*						*
*	BEFORE SHOT				*
*						*
*************************************************
shot0_mg:
		dc.l	land0_move_tbl
		dc.b	00,01,02,03,-1
	;;;	even

shot1_mg:
		dc.l	land0_move_tbl
		dc.b	05,06,07,08,-1
	;;;	even

*************************************************
*						*
*	LANDING MOVING TABLE			*
*						*
*************************************************
sdset		set	$40
rev		set	$80
end		set	$c0

land0_mg:
		dc.l	land0_move_tbl
		dc.b	00,01,02,03,04,05,06,07,08,end
	;;;	even

land0_move_tbl:
		dc.w	?move_tbl0-land0_move_tbl
		dc.w	?move_tbl1-land0_move_tbl
		dc.w	?move_tbl2-land0_move_tbl
		dc.w	?move_tbl3-land0_move_tbl
		dc.w	?move_tbl4-land0_move_tbl
		dc.w	?move_tbl5-land0_move_tbl
		dc.w	?move_tbl6-land0_move_tbl
		dc.w	?move_tbl7-land0_move_tbl
		dc.w	?move_tbl8-land0_move_tbl

?move_tbl0:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	-$20,$0c
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$20,$0c
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$20,$0c
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$20,$0c
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$08,$04
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$08,$04
	;;;	even

?move_tbl1:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	-$14,$14
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$14,$14
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$14,$14
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$14,$14
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$06,$06
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$06,$06
	;;;	even

?move_tbl2:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	-$08,$14
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$08,$14
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$08,$14
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$08,$14
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$02,$04
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$02,$04
	;;;	even

?move_tbl3:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	-$04,$0c
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$04,$0c
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$04,$0c
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$04,$0c
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$00,$02
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$00,$02
	;;;	even

?move_tbl4:
	; TOTAL MOVE WORK , COUNTER
		dc.b	01-1,$08
	; body
		dc.b	0
		dc.b	$00,$00
	;;;	even

?move_tbl5:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	$04,-$18
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$04,-$18
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$04,-$18
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$04,-$18
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$02,-$06
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$02,-$06
	;;;	even

?move_tbl6:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	$0c,-$18
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$0c,-$18
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$0c,-$18
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$0c,-$18
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$04,-$04
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$04,-$04
	;;;	even

?move_tbl7:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	$18,-$0c
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$18,-$0c
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$18,-$0c
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$18,-$0c
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$04,-$04
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$04,-$04
	;;;	even

?move_tbl8:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	$18,-$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$18,-$04
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$18,-$04
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$18,-$04
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$06,-$02
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$06,-$02
	;;;	even






*************************************************
*						*
*	JUMP MOVING TABLE			*
*						*
*************************************************
jump0_mg:
		dc.l	jump0_move_tbl
		dc.b	00,01,02,end
	;;;	even

jump0_move_tbl:
		dc.w	?move_tbl0-jump0_move_tbl
		dc.w	?move_tbl1-jump0_move_tbl
		dc.w	?move_tbl2-jump0_move_tbl

?move_tbl0:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$10
	; body
		dc.b	0
		dc.b	$00,$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$00,$04
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$00,$04
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$00,$04
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$00,$04
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$00,$04
	;;;	even

?move_tbl1:
	; TOTAL MOVE WORK , COUNTER
		dc.b	01-1,$10
	; body
		dc.b	0
		dc.b	$00,$00
	;;;	even

?move_tbl2:
	; TOTAL MOVE WORK , COUNTER
		dc.b	06-1,$08
	; body
		dc.b	0
		dc.b	$00,-$08
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$00,-$08
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$00,-$08
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$00,-$08
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$00,-$08
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$00,-$08
	;;;	even


*************************************************
*						*
*	WALK MOVING TABLE			*
*						*
*************************************************
walk0_mg:
		dc.l	walk0_move_tbl
		dc.b	00,01,02,03,sdset,$bd,04,05,06,07,08,sdset,$bd,09,10
		dc.b	01,02,03,sdset,$bd,04,05,06,07,08,sdset,$bd,end
	;;;	even

walk1_mg:
		dc.l	walk0_move_tbl
		dc.b	08+rev,07+rev,06+rev,05+rev,11,sdset,$bd,end
	;;;	even

walk0_move_tbl:
		dc.w	?move_tbl0-walk0_move_tbl
		dc.w	?move_tbl1-walk0_move_tbl
		dc.w	?move_tbl2-walk0_move_tbl
		dc.w	?move_tbl3-walk0_move_tbl
		dc.w	?move_tbl4-walk0_move_tbl

		dc.w	?move_tbl5-walk0_move_tbl
		dc.w	?move_tbl6-walk0_move_tbl
		dc.w	?move_tbl7-walk0_move_tbl
		dc.w	?move_tbl8-walk0_move_tbl
		dc.w	?move_tbl9-walk0_move_tbl
		dc.w	?move_tbl10-walk0_move_tbl
		dc.w	?move_tbl11-walk0_move_tbl


; FRONT 0-1 , BACK 0-3
?move_tbl0:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$07-1,$20
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$00+(-$08),-$04+(-$04)
	; asi2
		dc.b	lbs_asi2_wk
		dc.b	$00+(-$08),-$04+(-$04)
	; body
		dc.b	0
		dc.b	$00,-$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$00+($04),-$04+(-$01)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$00+($03),-$04+(-$01)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$00+(-$04),-$04+(-$01)
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$00,-$02
	;;;	even

; BACK 3-4
?move_tbl1:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$07-1,$10
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$10,-$04
	; asi2
		dc.b	lbs_asi2_wk
		dc.b	-$10,-$04
	; body
		dc.b	0
		dc.b	-$10,-$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$10+($04),-$04+(-$01)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$10+($03),-$04+(-$01)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$10+(-$04),-$04+(-$01)
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$08,-$00
	;;;	even

; BACK 4-5
?move_tbl2:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$06-1,$10
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$08,$04
	; asi2
		dc.b	lbs_asi2_wk
		dc.b	-$08,$04
	; body
		dc.b	0
		dc.b	-$08,$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$08+($04),$04+(-$01)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$08+($03),$04+(-$01)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$08+(-$04),$04+(-$01)
	;;;	even


; FRONT 1-2 , BACK 8 dot DOWN
?move_tbl3:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$07-1,$10
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$00+(-$04),$08+($08)
	; asi2
		dc.b	lbs_asi2_wk
		dc.b	$00+(-$08),$08+($08)
	; body
		dc.b	0
		dc.b	$00,$08
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$00+(-$08),$08+($02)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$00+(-$06),$08+($02)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$00+($08),$08+($02)
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$00,$08
	;;;	even


; FRONT 2-3 , BACK 5-0
?move_tbl4:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$07-1,$20
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$02,-$02
	; body
		dc.b	0
		dc.b	-$0c,-$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$0c+(-$04),-$04+($01)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$0c+(-$03),-$04+($01)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$0c+($04),-$04+($01)
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$0c+(-$08),-$04+(-$02)
	; asi2b
		dc.b	lbs_asi2b_wk
		dc.b	-$0c+(-$0c),-$04+($00)
	;;;	even


; BACK 0-1
?move_tbl5:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$05-1,$20
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$08,-$04
	; asi2b
		dc.b	lbs_asi2b_wk
		dc.b	-$08,-$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$04,-$01
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$03,-$01
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$04,-$01
	;;;	even


; FRONT 3-4
?move_tbl6:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$07-1,$10
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$10,-$04
	; asi2b
		dc.b	lbs_asi2b_wk
		dc.b	-$10,-$04
	; body
		dc.b	0
		dc.b	-$10,-$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$10+(-$04),-$04+(-$01)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$10+(-$03),-$04+(-$01)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$10+($04),-$04+(-$01)
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$08,-$00
	;;;	even


; BACK 4-5
?move_tbl7:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$06-1,$10
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$08,$04
	; asi2b
		dc.b	lbs_asi2b_wk
		dc.b	-$08,$04
	; body
		dc.b	0
		dc.b	-$08,$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$08+(-$04),$04+(-$01)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$08+(-$03),$04+(-$01)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$08+($04),$04+(-$01)
	;;;	even


; FRONT 8 dot DOWN , BACK 1-2
?move_tbl8:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$07-1,$10
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$00+(-$04),$08+($08)
	; asi2b
		dc.b	lbs_asi2b_wk
		dc.b	$00+(-$08),$08+($08)
	; body
		dc.b	0
		dc.b	$00,$08
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$00+($08),$08+($02)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$00+($06),$08+($02)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$00+(-$08),$08+($02)
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$00,$08
	;;;	even


; FRONT 5-0 , BACK 2-3
?move_tbl9:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$07-1,$20
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	-$02,-$02
	; body
		dc.b	0
		dc.b	-$0c,-$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	-$0c+($04),-$04+($01)
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	-$0c+($03),-$04+($01)
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$0c+(-$03),-$04+($01)
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$0c+(-$08),-$04+(-$02)
	; asi2
		dc.b	lbs_asi2_wk
		dc.b	-$0c+(-$0c),-$04+($00)
	;;;	even


; FRONT 1-2
?move_tbl10:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$05-1,$20
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	-$08,-$04
	; asi2
		dc.b	lbs_asi2_wk
		dc.b	-$08,-$04
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$04,-$01
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$03,-$01
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	-$04,-$01
	;;;	even


; 8 dot DOWN
?move_tbl11:
	; TOTAL MOVE WORK , COUNTER
		dc.b	$07-1,$10
	; asi1b
		dc.b	lbs_asi1b_wk
		dc.b	$00,$08
	; asi2b
		dc.b	lbs_asi2b_wk
		dc.b	$00,$08
	; body
		dc.b	0
		dc.b	$00,$08
	; hand2
		dc.b	lbs_hand2_wk
		dc.b	$00,$08
	; hand1
		dc.b	lbs_hand1_wk
		dc.b	$00,$08
	; hand2b
		dc.b	lbs_hand2b_wk
		dc.b	$00,$08
	; asi1
		dc.b	lbs_asi1_wk
		dc.b	$00,$08
	;;;	even


*********************************************************
*							*
*	SET TABLE					*
*							*
*********************************************************
lbs_kata_set_tbl:
		dc.w	lbs_kata_wk
		dc.b	y_lastboss_act,lbskata_ia
lbs_asi2_set_tbl:
		dc.w	lbs_asi2_wk
		dc.b	y_lastboss_act,lbsasi2_ia
lbs_hand2_set_tbl:
		dc.w	lbs_hand2_wk
		dc.b	y_lastboss_act,lbshand2_ia
lbs_hand1_set_tbl:
		dc.w	lbs_hand1_wk
		dc.b	y_lastboss_act,lbshand1_ia
lbs_asi1_set_tbl:
		dc.w	lbs_asi1_wk
		dc.b	y_lastboss_act,lbsasi1_ia
lbs_head_set_tbl:
		dc.w	lbs_head_wk
		dc.b	y_lastboss_act,lbshead_ia
lbs_fire_set_tbl:
		dc.w	lbs_fire_wk
		dc.b	y_lastboss_act,lbsfire_ia
lbs_asi2b_set_tbl:
		dc.w	lbs_asi2b_wk
		dc.b	y_lastboss_act,lbsasi2b_ia
lbs_hand2b_set_tbl:
		dc.w	lbs_hand2b_wk
		dc.b	y_lastboss_act,lbshand2b_ia
lbs_asi1b_set_tbl:
		dc.w	lbs_asi1b_wk
		dc.b	y_lastboss_act,lbsasi1b_ia
lbs_lock_set_tbl:
		dc.w	xspeed
		dc.b	y_lastboss_act,lbslock_ia
lbs_tget_set_tbl:
		dc.w	xspeed
		dc.b	y_lastboss_act,lbstget_ia
lbs_megg_set_tbl:
		dc.w	xspeed
		dc.b	y_lastboss_act,lbsmegg_ia

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_lastboss_init_tbl:
	dc.l	lastboss_pt	; PATTERN DATA ADDRESS
	dc.w	lastboss_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$70/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
lbshead_pg:
	dc.w	lbshead_pg00-lbshead_pg
lbshead_pg00:
	dc.b	8-1	;timer
	dc.b	21,21,21,21,21,21,21,21,00,01,02,-6
;;;	even

lbsfire_pg:
	dc.w	lbsfire_pg00-lbsfire_pg
	dc.w	lbsfire_pg01-lbsfire_pg
	dc.w	lbsfire_pg02-lbsfire_pg
	dc.w	lbsfire_pg03-lbsfire_pg
lbsfire_pg00:
	dc.b	2-1	;timer
	dc.b	12,13,-1
;;;	even
lbsfire_pg01:
	dc.b	2-1	;timer
	dc.b	12,13,12,12,13,13,12,12,12,13,13,13,12,12,12,12,12
	dc.b	13,13,13,13,13,13,-6
;;;	even
lbsfire_pg02:
	dc.b	2-1	;timer
	dc.b	13,13,13,13,13,13,12,12,12,12,12,13,13,13,12,12,12
	dc.b	13,13,12,12,13,12,-3,00
;;;	even
lbsfire_pg03:
	dc.b	1-1	;timer
	dc.b	13,21,-1
;;;	even

lbslock_pg:
	dc.w	lbslock_pg00-lbslock_pg
lbslock_pg00:
	dc.b	4-1	;timer
	dc.b	19,18,17,16,22,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
lastboss_pt:
	dc.w	lastboss_pt00-lastboss_pt	; HEAD 1
	dc.w	lastboss_pt01-lastboss_pt	; HEAD 2
	dc.w	lastboss_pt02-lastboss_pt	; HEAD 3
	dc.w	lastboss_pt03-lastboss_pt	; BODY
	dc.w	lastboss_pt04-lastboss_pt	; KATA
	dc.w	lastboss_pt05-lastboss_pt	; HAND 1
	dc.w	lastboss_pt06-lastboss_pt	; HAND 2
	dc.w	lastboss_pt07-lastboss_pt	; HAND B0
	dc.w	lastboss_pt08-lastboss_pt	; HAND B1
	dc.w	lastboss_pt09-lastboss_pt	; HAND B2
	dc.w	lastboss_pt10-lastboss_pt	; ASHI
	dc.w	lastboss_pt11-lastboss_pt	; ASHI 2
	dc.w	lastboss_pt12-lastboss_pt	; FIRE 1
	dc.w	lastboss_pt13-lastboss_pt	; FIRE 2
	dc.w	lastboss_pt14-lastboss_pt	; M EGG
	dc.w	lastboss_pt15-lastboss_pt	; TAMA
	dc.w	lastboss_pt16-lastboss_pt	; LOCK 1
	dc.w	lastboss_pt17-lastboss_pt	; LOCK 2
	dc.w	lastboss_pt18-lastboss_pt	; LOCK 3
	dc.w	lastboss_pt19-lastboss_pt	; LOCK 4
	dc.w	lastboss_pt20-lastboss_pt	; TARGET
	dc.w	lastboss_pt21-lastboss_pt	; SPACE
	dc.w	lastboss_pt22-lastboss_pt	; LOCK 5

lastboss_pt00:
; HEAD1            Hsize 072 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0000,$0c

lastboss_pt01:
; HEAD2            Hsize 072 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0d,$000c,$ec
	spno	$00,$09,$0014,$f4
	spno	$f8,$0a,$001a,$0c

lastboss_pt02:
; HEAD3            Hsize 072 Vsize 032
	dc.b	$00,$03

	spno	$08,$00,$0023,$dc
	spno	$f8,$0e,$0024,$e4
	spno	$f8,$0e,$0030,$04

lastboss_pt03:
; BODY             Hsize 112 Vsize 072
	dc.b	$00,$0a

	spno	$dc,$0f,$203c,$d4
	spno	$dc,$0f,$204c,$f4
	spno	$dc,$0b,$205c,$14
	spno	$dc,$0b,$2068,$2c
	spno	$fc,$0f,$2074,$d4
	spno	$fc,$0f,$2084,$f4
	spno	$fc,$0b,$2094,$14
	spno	$fc,$09,$20a0,$2c
	spno	$1c,$0c,$20a6,$e4
	spno	$1c,$0c,$20aa,$04

lastboss_pt04:
; KATA             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$20ae,$f0

lastboss_pt05:
; HAND1            Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$20be,$f4

lastboss_pt06:
; HAND2            Hsize 032 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0e,$20c7,$00
	spno	$f4,$0e,$20d3,$e0

lastboss_pt07:
lastboss_pt08:
lastboss_pt09:
lastboss_pt10:
; ASHI             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$20e2,$f0

lastboss_pt11:
; ASHI2            Hsize 064 Vsize 064
	dc.b	$00,$06

	spno	$e0,$06,$20f2,$eb
	spno	$e8,$09,$20f8,$fb
	spno	$f8,$06,$20fe,$ee
	spno	$10,$0d,$2104,$e0
	spno	$f8,$0e,$210c,$fe
	spno	$10,$0d,$2118,$00

lastboss_pt12:
; F1               Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$2120,$f8

lastboss_pt13:
; F2               Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$05,$2126,$f8

lastboss_pt14:
; M_EGG            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$012b,$f0

lastboss_pt15:
; TAMA             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$013b,$fc

lastboss_pt16:
; LOCK1            Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$f0,$05,$213c,$f0
	spno	$f0,$05,$293c,$00
	spno	$00,$05,$313c,$f0
	spno	$00,$05,$393c,$00

	spno	$e0,$00,$2144,$e0	; L1 nomal
	spno	$e0,$00,$2944,$18	; L1 lr reverce
	spno	$18,$00,$3144,$e0	; L1 ud reverce
	spno	$18,$00,$3944,$18	; L1 lr & ud reverce

lastboss_pt17:
; LOCK1            Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$f0,$05,$213c,$f0
	spno	$f0,$05,$293c,$00
	spno	$00,$05,$313c,$f0
	spno	$00,$05,$393c,$00

	spno	$d8,$00,$2145,$d8	; L2 nomal
	spno	$d8,$00,$2945,$20	; L2 lr reverce
	spno	$20,$00,$3145,$d8	; L2 ud reverce
	spno	$20,$00,$3945,$20	; L2 lr & ud reverce

lastboss_pt18:
; LOCK1            Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$f0,$05,$213c,$f0
	spno	$f0,$05,$293c,$00
	spno	$00,$05,$313c,$f0
	spno	$00,$05,$393c,$00

	spno	$d0,$00,$2146,$d0	; L3 nomal
	spno	$d0,$00,$2946,$28	; L3 lr reverce
	spno	$28,$00,$3146,$d0	; L3 ud reverce
	spno	$28,$00,$3946,$28	; L3 lr & ud reverce

lastboss_pt19:
; LOCK1            Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$f0,$05,$213c,$f0
	spno	$f0,$05,$293c,$00
	spno	$00,$05,$313c,$f0
	spno	$00,$05,$393c,$00

	spno	$c8,$00,$212a,$c8	; L4 nomal
	spno	$c8,$00,$292a,$30	; L44lr reverce
	spno	$30,$00,$312a,$c8	; L4 ud reverce
	spno	$30,$00,$392a,$30	; L4 lr & ud reverce


lastboss_pt20:
; LOCK2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0140,$f8

lastboss_pt21:
;SPACE
	dc.b	$00,$01

	spno	$00,$00,$0004,$00	;SPACE

lastboss_pt22:
; LOCK1            Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$f0,$05,$213c,$f0
	spno	$f0,$05,$293c,$00
	spno	$00,$05,$313c,$f0
	spno	$00,$05,$393c,$00

	spno	$e8,$00,$2144,$e8	; L1 nomal
	spno	$e8,$00,$2944,$10	; L1 lr reverce
	spno	$10,$00,$3144,$e8	; L1 ud reverce
	spno	$10,$00,$3944,$10	; L1 lr & ud reverce
