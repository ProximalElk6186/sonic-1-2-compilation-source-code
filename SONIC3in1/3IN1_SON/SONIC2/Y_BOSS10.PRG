
	xdef	y_boss10
	xdef	boss10_pt


*********************************************************
*							*
*	boss10						*
*							*
*********************************************************
*cddat assign
cd_disp		set	1	;use KABE
cd_move		set	2	;use BASE , LASER
cd_laser	set	3
cd_core		set	4
cd_bs10die	set	5
cd_damage	set	6
;cd_die		set	7

init		set	0
base		set	2
	init:		set	$00
	barset:		set	$02
	sdwait:		set	$04
	down:		set	$06
	mini:		set	$08
	move:		set	$0a
	open:		set	$0c
	crini:		set	$0e
	crup:		set	$10
	wait0:		set	$12
	wait1:		set	$14
	slid:		set	$16
	crdown:		set	$18
	open:		set	$1a
	mset:		set	$1c
	die:		set	$1e

bar		set	4
	init:		set	0
	wait:		set	2
toge		set	6
	init:		set	0
	wait:		set	2
ball		set	8
	init:		set	0
	down:		set	2
	stop:		set	4
	move:		set	6
core		set	10
	init:		set	0
	wait:		set	2

down_time	set	$90
close_time	set	$80
open_time	set	$80

timer_wk	set	$2a	;2:
oya_adr_wk	set	$2c	;2:
damg_tim_wk	set	$30	;2:
l_rim		set	$34	;2:
r_rim		set	$36	;2:
bs10egg_wk	set	$38	;2:
door_wk		set	$3a	;2:
core_wk		set	$3c	;2:
laser_wk	set	$3e	;2:


bar_cnt_wk	set	$2e	;1:use laser
bar_disp_wk	set	$2f	;1:use laser
bar_dtim_wk	set	$30	;1:use laser

toge_yspd	set	$32	;2:use toge
toge_yposi	set	$34	;2:use toge
coll_wk		set	$3c	;2:use toge


toge_cnt_wk	set	$2e	;1:use door
toge_flg_wk	set	$2f	;1:use door
toge_num_wk	set	$30	;5:use door
toge_wk		set	$3e	;2:use door

laser_cnt_wk	set	$2e	;1:use laser
laser_disp_wk	set	$2f	;1:use laser

bs10dai_wk	set	$3e	;2:use wggman

y_boss10:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_boss10_init-?act_tbl
		dc.w	y_boss10_base-?act_tbl
		dc.w	y_boss10_bar-?act_tbl
		dc.w	y_boss10_door-?act_tbl
		dc.w	y_boss10_toge-?act_tbl
		dc.w	y_boss10_coll-?act_tbl
		dc.w	y_boss10_core-?act_tbl
		dc.w	y_boss10_laser-?act_tbl
		dc.w	y_boss10_egg-?act_tbl
		dc.w	y_boss10_dai-?act_tbl

*********************************************************
*							*
*	INITIAL						*
*							*
*********************************************************
y_boss10_init:
		bsr	y_emy_init
		move.b	userflag(a0),d0
		subi.b	#boss10_ia-2,d0
		move.b	d0,r_no0(a0)
		rts

*********************************************************
*							*
*	BASE						*
*							*
*********************************************************
y_boss10_base:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		bra	chk_boss10_damage

	?act_tbl:
		dc.w	y_bs10base_init-?act_tbl	;$00
		dc.w	y_bs10base_barset-?act_tbl	;$02
		dc.w	y_bs10base_sdwait-?act_tbl	;$04
		dc.w	y_bs10base_down-?act_tbl	;$06
		dc.w	y_bs10base_mini-?act_tbl	;$08
		dc.w	y_bs10base_move-?act_tbl	;$0a
		dc.w	y_bs10base_open-?act_tbl	;$0c
		dc.w	y_bs10base_crini-?act_tbl	;$0e
		dc.w	y_bs10base_crup-?act_tbl	;$10
		dc.w	y_bs10base_wait0-?act_tbl	;$12
		dc.w	y_bs10base_wait1-?act_tbl	;$14
		dc.w	y_bs10base_slid-?act_tbl	;$16
		dc.w	y_bs10base_crdown-?act_tbl	;$18
		dc.w	y_bs10base_open-?act_tbl	;$1a
		dc.w	y_bs10base_mset-?act_tbl	;$1c
		dc.w	y_bs10base_die-?act_tbl		;$1e

	*** INITIAL ***
	y_bs10base_init:
		addq.b	#word,r_no1(a0)
		move.b	#$00,colino(a0)
*		move.b	#$01,colicnt(a0)
		move.b	#$08,colicnt(a0)
		move.w	#$0442,d0
		move.w	d0,scralim_down
		move.w	d0,scralim_n_down
		move.w	xposi(a0),d0
		subi.w	#$60,d0
		move.w	d0,l_rim(a0)
		addi.w	#$60*2,d0
		move.w	d0,r_rim(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*** KABE SET ***
	y_bs10base_barset:
		bsr	chk_pl_dir
		addi.w	#$20,d2
		cmpi.w	#$20*2,d2
		bcs.b	?to_wait0
		jmp	actionsub	;@@@		bra	actionsub
	?to_wait0:
		addq.b	#word,r_no1(a0)
		move.w	#$0040,yspeed(a0)
		lea	bs10bar_set_tbl,a2
		bsr	set_actwk2
		subi.w	#$0088,xposi(a1)
		addi.w	#$0060,yposi(a1)
		lea	bs10bar_set_tbl,a2
		bsr	set_actwk2
		addi.w	#$0088,xposi(a1)
		addi.w	#$0060,yposi(a1)
		lea	bs10core_set_tbl,a2
		bsr	set_actwk2
		lea	bs10door_set_tbl,a2
		bsr	set_actwk2
		lea	bs10egg_set_tbl,a2
		bsr	set_actwk2
*		move.w	#$0180,timer_wk(a0)
		move.w	#90,timer_wk(a0)
	; SOUND FADE OUT
		moveq	#$f9-$100,d0
		jsr	soundset	;@@@		bsr	soundset
		jmp	actionsub	;@@@		bra	actionsub

	*** SOUND WAIT ***
	y_bs10base_sdwait:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_down
		jmp	actionsub	;@@@		bra	actionsub
	?to_down:
		addq.b	#word,r_no1(a0)
		move.w	#$0060,timer_wk(a0)
	; SET BGM
		moveq	#$93-$100,d0
		jsr	bgmset	;@@@		bsr	bgmset
		jmp	actionsub	;@@@		bra	actionsub

	*** DOWN ***
	y_bs10base_down:
		subq.w	#$01,timer_wk(a0)
		beq.b	?next
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	actionsub	;@@@		bra	actionsub
	?next:
		addq.b	#word,r_no1(a0)
		clr.w	yspeed(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*** MOVE INITIAL ***
	y_bs10base_mini:
		addq.b	#word,r_no1(a0)
		bsr	chk_pl_dir
		move.w	#$0100,d1
		tst.w	d0
		bne.b	?100
		neg.w	d1
	?100:
		move.w	d1,xspeed(a0)
		bset	#cd_move,cddat(a0)
		move.w	#$70,timer_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*** MOVE ***
	y_bs10base_move:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_open

		move.w	xposi(a0),d0
		tst.w	xspeed(a0)
		bmi.b	?100
		cmp.w	r_rim(a0),d0
		bcc.b	?200
		bra	?300
	?100:
		cmp.w	l_rim(a0),d0
		bcc.b	?300
	?200:
		neg.w	xspeed(a0)
	?300:
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	actionsub	;@@@		bra	actionsub
	?to_open:
		addq.b	#word,r_no1(a0)
		clr.b	mstno(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*** OPEN ***
	y_bs10base_open:
		lea	boss10_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub

	*** CORE INITIAL ***
	y_bs10base_crini:
		addq.b	#word,r_no1(a0)
		move.w	#$0e,timer_wk(a0)
		movea.w	core_wk(a0),a1
		move.b	#$04,r_no1(a1)
		jmp	actionsub	;@@@		bra	actionsub

	*** CORE COMES UP ***
	y_bs10base_crup:
		subq.w	#$01,timer_wk(a0)
		beq.b	?to_wait0
		movea.w	core_wk(a0),a1
		addq.w	#$01,yposi(a1)
		jmp	actionsub	;@@@		bra	actionsub
	?to_wait0:
		addq.b	#word,r_no1(a0)
		move.w	#$40,timer_wk(a0)
		bset	#cd_core,cddat(a0)
		bset	#cd_damage,cddat(a0)
		move.b	#06,colino(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*** WAIT ***
	y_bs10base_wait0:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_wait1
		jmp	actionsub	;@@@		bra	actionsub
	?to_wait1:
		addq.b	#word,r_no1(a0)
		lea	bs10laser_set_tbl,a2
		bsr	set_actwk2
		jmp	actionsub	;@@@		bra	actionsub

	*** WAIT ***
	y_bs10base_wait1:
		movea.w	laser_wk(a0),a1
		btst	#cd_move,cddat(a1)
		bne.b	?to_move
		jmp	actionsub	;@@@		bra	actionsub
	?to_move:
		addq.b	#word,r_no1(a0)
		move.w	#$0080,timer_wk(a0)
		bsr	chk_pl_dir
		move.w	#$0080,d1
		tst.w	d0
		bne.b	?100
		neg.w	d1
	?100:
		move.w	d1,xspeed(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*** SLIDE ***
	y_bs10base_slid:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_stop

		move.w	xposi(a0),d0
		tst.w	xspeed(a0)
		bmi.b	?100
		cmp.w	r_rim(a0),d0
		bcc.b	?200
		bra	?300
	?100:
		cmp.w	l_rim(a0),d0
		bcc.b	?300
	?200:
		clr.w	xspeed(a0)
	?300:
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	actionsub	;@@@		bra	actionsub
	?to_stop:
		addq.b	#word,r_no1(a0)
		move.w	#$0e,timer_wk(a0)
		bclr	#cd_laser,cddat(a0)
		bclr	#cd_core,cddat(a0)
		bclr	#cd_damage,cddat(a0)
		clr.b	colino(a0)
		movea.w	laser_wk(a0),a1
		jsr	frameout2	;@@@		bsr	frameout2
		jmp	actionsub	;@@@		bra	actionsub

	*** CORE DOWN ***
	y_bs10base_crdown:
		subq.w	#$01,timer_wk(a0)
		beq.b	?to_close
		movea.w	core_wk(a0),a1
		subq.w	#$01,yposi(a1)
		jmp	actionsub	;@@@		bra	actionsub
	?to_close:
		addq.b	#word,r_no1(a0)
		move.b	#$01,mstno(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*** CORE DOWN ***
	y_bs10base_mset:
		move.b	#mini,r_no1(a0)
		bsr	y_bs10base_mini
		jmp	actionsub	;@@@		bra	actionsub

	*** DIE ***
	y_bs10base_die:
		clr.b	colino(a0)
		st.b	colicnt(a0)
		bclr	#cd_damage,cddat(a0)	
		subq.w	#$01,damg_tim_wk(a0)
		bmi.b	?to_frameout
		jsr	bossbomb	;@@@		bsr	bossbomb
		jmp	actionsub	;@@@		bra	actionsub
	?to_frameout:
	; SET BGM
		moveq	#$8f-$100,d0
		jsr	bgmset	;@@@		bsr	bgmset
		move.w	#$0720,d0
		move.w	d0,scralim_down
		move.w	d0,scralim_n_down
		bsr	frameout_	;@@@		bsr	frameout
		addq.w	#$04,a7
		rts


*********************************************************
*							*
*	KABE						*
*							*
*********************************************************
y_boss10_bar:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		tst.b	(a0)
		beq.w	return
		move.w	xposi(a0),-(sp)
		move.w	#($10+22)/2,d1
		move.w	#$80/2,d2
		move.w	#$80,d3
		move.w	(sp)+,d4
		jmp	atariridesub	;@@@		bra	atariridesub

	?act_tbl:
		dc.w	y_bs10bar_init-?act_tbl
		dc.w	y_bs10bar_wait-?act_tbl
		dc.w	y_bs10bar_fout-?act_tbl

	y_bs10bar_init:
		addq.b	#word,r_no1(a0)
		move.b	#12,patno(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10bar_wait:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_bs10die,cddat(a1)
		bne.b	?to_fout
		bchg	#0,bar_disp_wk(a0)
		bne.w	return
		jmp	actionsub	;@@@		bra	actionsub
	?to_fout:
		addq.b	#word,r_no1(a0)
		move.b	#$04,bar_dtim_wk(a0)
;		move.b	#$01,pattim(a0)
;		move.b	#$01,patcnt(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10bar_fout:
		subq.b	#$01,pattim(a0)
		bpl.w	return
		move.b	pattim(a0),d0
		move.b	patcnt(a0),d1
		addq.b	#$02,d0
		bpl.b	?100
		move.b	d1,pattim(a0)
		subq.b	#$01,bar_dtim_wk(a0)
		bpl.b	?100
		move.b	#$10,bar_dtim_wk(a0)
		addq.b	#$01,d1
		cmpi.b	#$05,d1
		bcc.w	frameout_	;@@@		bcc.w	frameout
		move.b	d1,patcnt(a0)
		move.b	d1,pattim(a0)
	?100:
		bclr	#0,bar_disp_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub


*********************************************************
*							*
*	DOOR						*
*							*
*********************************************************
y_boss10_door:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_bs10door_init-?act_tbl
		dc.w	y_bs10door_wait0-?act_tbl
		dc.w	y_bs10door_down-?act_tbl
		dc.w	y_bs10door_wait1-?act_tbl
		dc.w	y_bs10door_die-?act_tbl

	y_bs10door_init:
		addq.b	#word,r_no1(a0)
		move.b	#05,patno(a0)
		addq.w	#$08,yposi(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10door_wait0:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_move,cddat(a1)
		bne.b	?to_down
		jmp	actionsub	;@@@		bra	actionsub
	?to_down:
		addq.b	#word,r_no1(a0)
		move.w	#$40,timer_wk(a0)
		move.w	#$0040,yspeed(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10door_down:
		subq.w	#$01,timer_wk(a0)
		beq.b	?to_wait1
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	actionsub	;@@@		bra	actionsub
	?to_wait1:
		addq.b	#word,r_no1(a0)
		clr.w	yspeed(a0)
		move.w	#$10,timer_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10door_wait1:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_bs10die,cddat(a1)
		bne.b	?to_expl

		subq.w	#$01,timer_wk(a0)
		bne.b	?ret
		move.w	#$80,timer_wk(a0)
		moveq	#$00,d0
		move.b	toge_cnt_wk(a0),d0
		addq.b	#$01,d0
		cmpi.b	#$03,d0
		bcs.b	?100
		moveq	#$00,d0
	?100:
		move.b	d0,toge_cnt_wk(a0)

		tst.b	toge_num_wk(a0,d0.w)
		bne.b	?ret
		st.b	toge_num_wk(a0,d0.w)

		lea	bs10toge_set_tbl,a2
		bsr	set_actwk2
		move.b	toge_cnt_wk(a0),toge_cnt_wk(a1)
	?ret:
		jmp	actionsub	;@@@		bra	actionsub

	?to_expl:
		addq.b	#word,r_no1(a0)
		bset	#cd_bs10die,cddat(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10door_die:
		movea.w	oya_adr_wk(a0),a1
		cmpi.b	#y_boss10_act,(a1)
		bne.w	frameout_	;@@@		bne.w	frameout
		jsr	bossbomb	;@@@		bsr	bossbomb
		jmp	actionsub	;@@@		bra	actionsub


*********************************************************
*							*
*	TOGE						*
*							*
*********************************************************
y_boss10_toge:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		lea	boss10_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		tst.b	(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_bs10toge_init-?act_tbl
		dc.w	y_bs10toge_down-?act_tbl
		dc.w	y_bs10toge_move0-?act_tbl

	y_bs10toge_init:
		addq.b	#word,r_no1(a0)
		move.b	#$03,mstno(a0)
		move.b	#07,patno(a0)
		move.w	#$0100,yspeed(a0)
		move.w	#$60,timer_wk(a0)
		lea	bs10coll_set_tbl,a2
		bra	set_actwk2

	y_bs10toge_down:
		bsr	chk_laser
		subq.w	#$01,timer_wk(a0)
		beq.b	?to_move0
		bra	toge_ride
	?to_move0:
		addq.b	#word,r_no1(a0)
		move.w	#$60,timer_wk(a0)
		move.w	#-$0100,xspeed(a0)
		move.w	yposi(a0),toge_yposi(a0)
		bra	toge_ride

	y_bs10toge_move0:
		bsr	chk_laser
		subq.w	#$01,timer_wk(a0)
		bne.b	?100
		move.w	#$60*2,timer_wk(a0)
		neg.w	xspeed(a0)
	?100:
		moveq	#$04,d0
		move.w	yposi(a0),d1
		cmp.w	toge_yposi(a0),d1
		bcs.b	?200
		neg.w	d0
	?200:
		add.w	d0,yspeed(a0)
		bra	toge_ride


toge_ride:
	*** CHECK RIDE ***
		move.w	xposi(a0),-(sp)
		jsr	speedset2	;@@@		bsr	speedset2
		move.w	#$20/2,d1		; H SIZE
		move.w	#$10/2,d2		; V SIZE
		move.w	#$08,d3			; HIGH
		move.w	(sp)+,d4
		jmp	ridechksub	;@@@		bra	ridechksub

chk_laser:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_bs10die,cddat(a1)
		bne.w	?baku_set
		rts
;		btst	#cd_laser,cddat(a1)
;		beq.b	?100
;		move.w	xposi(a0),d0
;		move.w	xposi(a1),d1
;		subi.w	#$0020,d1
;		cmp.w	d1,d0
;		bls.b	?100
;		addi.w	#$0040,d1
;		cmp.w	d1,d0
;		bhi.b	?100
;	*** SET EXPLOSION ***
;		movea.w	oya_adr_wk(a0),a1
;		moveq	#$00,d0
;		move.b	toge_cnt_wk(a0),d0
;		clr.b	toge_num_wk(a1,d0.w)
	?baku_set:
		bsr	chk_ride_flg
		move.b	#billbomb_act,(a0)
		clr.b	r_no0(a0)
		movea.w	coll_wk(a0),a1
		jsr	frameout2	;@@@		bsr	frameout2
		addq.w	#$04,a7
	?100:
		rts

*********************************************************
*							*
*	COLL						*
*							*
*********************************************************
y_boss10_coll:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_bs10coll_init-?act_tbl
		dc.w	y_bs10coll_wait-?act_tbl

	y_bs10coll_init:
		addq.b	#word,r_no1(a0)
		move.b	#24+$80,colino(a0)
		rts

	y_bs10coll_wait:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_bs10die,cddat(a1)
		bne.w	frameout_	;@@@		bne.w	frameout
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),d0
		addi.w	#$0c,d0
		move.w	d0,yposi(a0)
		rts


*********************************************************
*							*
*	CORE						*
*							*
*********************************************************
y_boss10_core:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_bs10die,cddat(a1)
		bne.w	frameout_	;@@@		bne.w	frameout
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_bs10core_init-?act_tbl
		dc.w	y_bs10core_wait0-?act_tbl
		dc.w	y_bs10core_wait1-?act_tbl

	y_bs10core_init:
		addq.b	#word,r_no1(a0)
		move.b	#04,patno(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10core_wait0:
		movea.w	oya_adr_wk(a0),a1
		move.w	xposi(a1),xposi(a0)
		move.w	yposi(a1),yposi(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10core_wait1:
		movea.w	oya_adr_wk(a0),a1
		move.w	xposi(a1),xposi(a0)
		jmp	actionsub	;@@@		bra	actionsub


*********************************************************
*							*
*	LASER						*
*							*
*********************************************************
y_boss10_laser:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_bs10die,cddat(a1)
		bne.w	frameout_	;@@@		bne.w	frameout
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		bchg	#0,laser_disp_wk(a0)
		bne.w	return
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_bs10laser_init-?act_tbl
		dc.w	y_bs10laser_flash-?act_tbl
		dc.w	y_bs10laser_wait0-?act_tbl
		dc.w	y_bs10laser_wait1-?act_tbl
		dc.w	y_bs10laser_move-?act_tbl

	y_bs10laser_init:
		addq.b	#word,r_no1(a0)
		move.b	#13,patno(a0)
		move.b	#$04,sprpri(a0)
		move.b	#0,colino(a0)
		addi.w	#$10,yposi(a0)
		move.b	#$0c,patcnt(a0)
		subq.w	#$03,yposi(a0)
		rts

	y_bs10laser_flash:
		bset	#0,laser_disp_wk(a0)
		subq.b	#$01,pattim(a0)
		bpl.b	?ret
		move.b	pattim(a0),d0
		addq.b	#$02,d0
		bpl.b	?100
		move.b	patcnt(a0),d0
		subq.b	#$01,d0
		beq.b	?to_wait
		move.b	d0,patcnt(a0)
		move.b	d0,pattim(a0)
	?100:
		bclr	#0,laser_disp_wk(a0)
	?ret:
		rts
	?to_wait:
		addq.b	#word,r_no1(a0)
		move.w	#$40,timer_wk(a0)
		rts

	y_bs10laser_wait0:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_wait1
		rts
	?to_wait1:
		addq.b	#word,r_no1(a0)
		addi.w	#$10,yposi(a0)
		rts

	y_bs10laser_wait1:
		moveq	#$00,d0
		move.b	laser_cnt_wk(a0),d0
		addq.b	#$01,d0
		cmpi.b	#$05,d0
		bcc.b	?to_move
		addi.w	#$10,yposi(a0)
		move.b	d0,laser_cnt_wk(a0)
		move.b	?pt_tbl(pc,d0.w),patno(a0)
		move.b	?coll_tbl(pc,d0.w),colino(a0)
		rts
	?to_move:
		addq.b	#word,r_no1(a0)
		move.w	#$80,timer_wk(a0)
		bset	#cd_move,cddat(a0)
		movea.w	oya_adr_wk(a0),a1
		bset	#cd_laser,cddat(a1)
		rts
	?pt_tbl:
		dc.b	14,15,16,17,18
	;;;	even
	?coll_tbl:
		dc.b	06+$80,43+$80,44+$80,45+$80,46+$80
	;;;	even

	y_bs10laser_move:
		movea.w	oya_adr_wk(a0),a1
		move.w	xposi(a1),xposi(a0)
		rts


*********************************************************
*							*
*	EGGMAN						*
*							*
*********************************************************
y_boss10_egg:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)

	?act_tbl:
		dc.w	y_bs10egg_init-?act_tbl
		dc.w	y_bs10egg_wait0-?act_tbl
		dc.w	y_bs10egg_down-?act_tbl

	y_bs10egg_init:
		addq.b	#word,r_no1(a0)
		move.b	#00,patno(a0)
		move.b	#01,mstno(a0)
		move.w	#$2c60,xposi(a0)
		move.w	#$04e6,yposi(a0)
		lea	bs10dai_set_tbl,a2
		bsr	set_actwk2
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10egg_wait0:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_bs10die,cddat(a1)
		bne.b	?to_down
;		lea	playerwk,a2
;		cmpi.b	#$04,r_no0(a2)
;		bne.b	?100
		lea	eggman_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub
;	?100:
;		move.b	#06,patno(a0)
;		bra	actionsub
	?to_down:
		addq.b	#word,r_no1(a0)
		move.w	#$00c0,timer_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	y_bs10egg_down:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?frameout
		addq.w	#$01,yposi(a0)
		jmp	actionsub	;@@@		bra	actionsub
	?frameout:
		movea.w	bs10dai_wk(a0),a1
		jsr	frameout2	;@@@		bsr	frameout2
		bra	frameout_	;@@@		bra	frameout


*********************************************************
*							*
*	DAI						*
*							*
*********************************************************
y_boss10_dai:
		movea.w	oya_adr_wk(a0),a1
		move.w	yposi(a1),d0
		addi.w	#$26,d0
		move.w	d0,yposi(a0)
		jmp	actionsub	;@@@		bra	actionsub
















*********************************************************
*							*
*	CHECK TOGE RIDE					*
*							*
*********************************************************
chk_toge_ride:
		move.w	xposi(a0),-(sp)
		jsr	speedset2	;@@@		bsr	speedset2
		move.w	#($08+22)/2,d1		; H SIZE
		move.w	#$10/2,d2		; V SIZE
		move.w	#$08,d3			; HIGH
		move.w	(sp)+,d4
		jmp	ridechksub	;@@@		bra	ridechksub


*********************************************************
*							*
*	CHECK DAMAGE					*
*							*
*********************************************************
chk_boss10_damage:
		tst.b	colicnt(a0)
		beq.s	?die
		tst.b	colino(a0)		
		bne.b	?jump2
		tst.b	damg_tim_wk(a0)		
		bne.b	?jump

		btst	#cd_damage,cddat(a0)	
		beq.b	?jump2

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
		btst	#cd_core,cddat(a0)
		beq.b	?jump2
		move.b	#6,colino(a0)		
	?jump2:
		rts
	?die:		
		moveq	#1000/10,d0
		bsr.w	scoreup
		clr.b	colino(a0)
		move.w	#60*4-1,damg_tim_wk(a0)
		move.b	#die,r_no1(a0)	
		bset	#cd_bs10die,cddat(a0)
		bclr	#cd_damage,cddat(a0)	
		rts

*********************************************************
*							*
*	SET TABLE					*
*							*
*********************************************************
bs10bar_set_tbl:
		dc.w	timer_wk
		dc.b	y_boss10_act,bs10bar_ia
bs10toge_set_tbl:
		dc.w	toge_wk
		dc.b	y_boss10_act,bs10toge_ia
bs10coll_set_tbl:
		dc.w	coll_wk
		dc.b	y_boss10_act,bs10coll_ia
bs10core_set_tbl:
		dc.w	core_wk
		dc.b	y_boss10_act,bs10core_ia
bs10door_set_tbl:
		dc.w	door_wk
		dc.b	y_boss10_act,bs10door_ia
bs10laser_set_tbl:
		dc.w	laser_wk
		dc.b	y_boss10_act,bs10laser_ia
bs10egg_set_tbl:
		dc.w	bs10egg_wk
		dc.b	y_boss10_act,bs10egg_ia
bs10dai_set_tbl:
		dc.w	bs10dai_wk
		dc.b	y_boss10_act,bs10dai_ia

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_boss10_init_tbl:
	dc.l	boss10_pt	; PATTERN DATA ADDRESS
	dc.w	boss10_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$40/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_bs10bar_init_tbl:
	dc.l	boss10_pt	; PATTERN DATA ADDRESS
	dc.w	boss10_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	1		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_bs10toge_init_tbl:
	dc.l	boss10_pt	; PATTERN DATA ADDRESS
	dc.w	boss10_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_bs10egg_init_tbl:
	dc.l	eggman_pt	; PATTERN DATA ADDRESS
	dc.w	$0000		; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$40/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_bs10dai_init_tbl:
	dc.l	eggdai_pt	; PATTERN DATA ADDRESS
	dc.w	dai_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$40/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
boss10_pg:
	dc.w	boss10_pg00-boss10_pg
	dc.w	boss10_pg01-boss10_pg
	dc.w	boss10_pg02-boss10_pg
	dc.w	boss10_pg03-boss10_pg
boss10_pg00:
	dc.b	6-1	;timer
	dc.b	00,01,02,03,03,03,03,-6
;;;	even
boss10_pg01:
	dc.b	4-1	;timer
	dc.b	03,02,01,00,00,-6
;;;	even
boss10_pg02:
	dc.b	4-1	;timer
	dc.b	05,06,-1
;;;	even
boss10_pg03:
	dc.b	4-1	;timer
	dc.b	07,08,09,10,11,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
boss10_pt:
	dc.w	boss10_pt00-boss10_pt
	dc.w	boss10_pt01-boss10_pt
	dc.w	boss10_pt02-boss10_pt
	dc.w	boss10_pt03-boss10_pt
	dc.w	boss10_pt04-boss10_pt
	dc.w	boss10_pt05-boss10_pt
	dc.w	boss10_pt06-boss10_pt
	dc.w	boss10_pt07-boss10_pt
	dc.w	boss10_pt08-boss10_pt
	dc.w	boss10_pt09-boss10_pt
	dc.w	boss10_pt10-boss10_pt
	dc.w	boss10_pt11-boss10_pt
	dc.w	boss10_pt12-boss10_pt
	dc.w	boss10_pt13-boss10_pt
	dc.w	boss10_pt14-boss10_pt
	dc.w	boss10_pt15-boss10_pt
	dc.w	boss10_pt16-boss10_pt
	dc.w	boss10_pt17-boss10_pt
	dc.w	boss10_pt18-boss10_pt


boss10_pt00:
; FUTA1            Hsize 064 Vsize 024
	dc.b	$00,$04

	spno	$f8,$0c,$2000,$e0
	spno	$f8,$0c,$2004,$00
	spno	$00,$09,$2008,$e8
	spno	$00,$09,$2808,$00

boss10_pt01:
; FUTA2            Hsize 064 Vsize 024
	dc.b	$00,$04

	spno	$f8,$0c,$2000,$e0
	spno	$f8,$0c,$2800,$00
	spno	$00,$09,$200e,$e8
	spno	$00,$09,$280e,$00

boss10_pt02:
; FUTA3            Hsize 064 Vsize 024
	dc.b	$00,$04

	spno	$f8,$0c,$2000,$e0
	spno	$f8,$0c,$2800,$00
	spno	$00,$09,$2014,$e8
	spno	$00,$09,$2814,$00

boss10_pt03:
; FUTA4            Hsize 064 Vsize 024
	dc.b	$00,$04

	spno	$f8,$0c,$2000,$e0
	spno	$f8,$0c,$2800,$00
	spno	$00,$08,$201a,$e8
	spno	$00,$08,$281a,$00

boss10_pt04:
; CORE             Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$401d,$f0
	spno	$f8,$05,$481d,$00

boss10_pt05:
; DOOR             Hsize 064 Vsize 016
	dc.b	$00,$02

	spno	$f8,$0d,$2021,$e0
	spno	$f8,$0d,$2821,$00

boss10_pt06:
; DAI1             Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f8,$0e,$2029,$f0

boss10_pt07:
; DAI2             Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f8,$0e,$2035,$f0

boss10_pt08:
; DAI3             Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f8,$0e,$2041,$f0

boss10_pt09:
; DAI4             Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f8,$0e,$204d,$f0

boss10_pt10:
; DAI5             Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f8,$0e,$2841,$f0

boss10_pt11:
; DAI6             Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f8,$0e,$2835,$f0

boss10_pt12:
; KABE             Hsize 016 Vsize 032
	dc.b	$00,$04

	spno	$c0,$07,$2059,$f8
	spno	$e0,$07,$2059,$f8
	spno	$00,$07,$2059,$f8
	spno	$20,$07,$2059,$f8

boss10_pt13:
; LAZER1           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00,$0c,$4071,$f0

boss10_pt14:
; LAZER1           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$4061,$f0
	spno	$10,$0c,$4071,$f0

boss10_pt15:
; LAZER1           Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$e0,$0f,$4061,$f0
	spno	$00,$0f,$4061,$f0
	spno	$20,$0c,$4071,$f0

boss10_pt16:
; LAZER1           Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$d0,$0f,$4061,$f0
	spno	$f0,$0f,$4061,$f0
	spno	$10,$0f,$4061,$f0
	spno	$30,$0c,$4071,$f0

boss10_pt17:
; LAZER1           Hsize 032 Vsize 032
	dc.b	$00,$05

	spno	$c0,$0f,$4061,$f0
	spno	$e0,$0f,$4061,$f0
	spno	$00,$0f,$4061,$f0
	spno	$20,$0f,$4061,$f0
	spno	$40,$0c,$4071,$f0

boss10_pt18:
; LAZER1           Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$b0,$0f,$4061,$f0
	spno	$d0,$0f,$4061,$f0
	spno	$f0,$0f,$4061,$f0
	spno	$10,$0f,$4061,$f0
	spno	$30,$0f,$4061,$f0
	spno	$50,$0c,$4071,$f0


eggdai_pt:
	dc.w	eggdai_pt00-eggdai_pt

eggdai_pt00:
; DAI              Hsize 064 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0e,$0000,$e0
	spno	$f4,$0e,$0800,$00

