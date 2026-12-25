
	xdef	y_airplan
	xdef	airplan_pt

*********************************************************
*							*
*	airplan						*
*							*
*********************************************************
plmaxspd	equ	$600		;*$c00		;$800
pladdspd	equ	$00c		;*$018		;$00c
plretspd	equ	$080		;*$040		*$080		;$040

cd_disp		set	2
cd_tukami	set	6

init		set	0
aplan0		set	2
aplan1		set	4
aplan2		set	6

fall_time	set	$00c0

timer_wk	set	$2a	;2:
oya_adr_wk	set	$2c	;2:
ride_flg_wk	set	$2e	;1:
land_flg_wk	set	$2f	;1:
jump_flg_wk	set	$30	;1:
move_cnt_wk	set	$31	;1:
fall_time_wk	set	$32	;2:
cnt_flg_wk	set	$34	;2:
fox_patno	set	$36	;1:
fox_pattim	set	$37	;1:
offset_wk	set	$38	;2:
airjet_wk	set	$3a	;2:
epcat_wk	set	$3c	;2:
epjet0_wk	set	$3e	;2:
y_airplan:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_airplan_init-?act_tbl
		dc.w	y_airplan_aplan0-?act_tbl
		dc.w	y_airplan_aplan1-?act_tbl
		dc.w	y_airplan_aplan2-?act_tbl
		dc.w	y_airplan_epcat-?act_tbl
		dc.w	y_airplan_epjet0-?act_tbl
		dc.w	y_airplan_epkumo-?act_tbl
		dc.w	y_airplan_airjet-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_airplan_init:
		bsr	y_emy_init
		moveq	#$00,d0
		move.b	userflag(a0),d0
		subi.b	#airplan0_ia-2,d0
		move.b	d0,r_no0(a0)
		cmpi.w	#$02,playermode
		bne.b	?100
		cmpi.b	#$08,d0
		bcc.b	?100
		move.b	#04,patno(a0)
		move.b	#01,mstno(a0)
	?100:
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	AIRPLAN 0				*
	*						*
	*************************************************
	y_airplan_aplan0:
		bsr	fox_pt_chg

		tst.w	editmode
		bne.w	?jump

		lea	playerwk,a1
		move.w	sproffset(a1),d0
		andi.w	#$8000,d0
		move.w	sproffset(a0),d1
		andi.w	#$7fff,d1
		or.w	d0,d1
		move.w	d1,sproffset(a0)

	*** CHECK RIDE ***
		move.w	xposi(a0),-(sp)
		bsr	airplanmovesub0

		move.b	cddat(a0),ride_flg_wk(a0)

		move.w	#($20+22)/2,d1
		move.w	#$10/2,d2
		move.w	#$09,d3
		move.w	(sp)+,d4
		jsr	atariridesub	;@@@		bsr	atariridesub

		bsr	airplanmovesub1

		move.b	ride_flg_wk(a0),d0
		move.b	cddat(a0),d1
		andi.b	#rideon_od,d0
		andi.b	#rideon_od,d1
		eor.b	d0,d1
		move.b	d1,ride_flg_wk(a0)

	*** SET SCROLL RIMIT ***
		lea	playerwk,a1
		move.w	xposi(a1),d1
		move.w	scra_h_posit,d0
		move.w	d0,scralim_left
		move.w	d0,d2
		addi.w	#$11,d2
		cmp.w	d2,d1
		bhi.b	?50
		addq.w	#$01,d1
		move.w	d1,xposi(a1)
	?50:
		cmpi.w	#$1400,d0
		bcs.b	?100
		cmpi.w	#$1568,d1
		bcc.b	?next_stage
		st.b	plautoflag
		move.w	#$0808,swdata
		bra	?200
	?100:
		subi.w	#$40,d0
	?200:
		move.w	d0,scralim_right
	?jump:
		lea	airplan_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub
	?next_stage:
		bsr	stage_clear
		move.w	#$0600,stageno
		bra	?jump

	*************************************************
	*						*
	*	AIRPLAN 1				*
	*						*
	*************************************************
	y_airplan_aplan1:
		bsr	fox_pt_chg

		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		lea	airplan_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchke	;@@@		bra	frameoutchke

	?act_tbl:
		dc.w	y_airplan_10-?act_tbl
		dc.w	y_airplan_11-?act_tbl
		dc.w	y_airplan_12-?act_tbl
		dc.w	y_airplan_13-?act_tbl


	y_airplan_10:
		addq.b	#word,r_no1(a0)
		move.w	#fall_time,fall_time_wk(a0)
		move.w	#$0100,xspeed(a0)
		rts

	y_airplan_11:
		subq.w	#$01,fall_time_wk(a0)
		bmi.b	?to_airplan_12
	*** CHECK RIDE ***
		move.w	xposi(a0),-(sp)
		jsr	speedset2	;@@@		bsr	speedset2
		bsr	speedset_10
		move.w	#($20+22)/2,d1
		move.w	#$10/2,d2
		move.w	#$09,d3
		move.w	(sp)+,d4
		jsr	atariridesub	;@@@		bsr	atariridesub
		bra	chk_aplan_xposi

	?to_airplan_12:
		addq.b	#word,r_no1(a0)
		move.w	#$60,timer_wk(a0)
		move.w	#$01,fall_time_wk(a0)
		move.w	#$0100,xspeed(a0)
		move.w	#$0100,yspeed(a0)
		rts

	y_airplan_12:
		move.b	systemtimer+3,d0
		andi.b	#$1f,d0
		bne.b	?100
	; SET SOUND
		moveq	#$eb-$100,d0
		jsr	soundset	;@@@		bsr	soundset
	?100:
		subq.w	#$01,timer_wk(a0)
		bmi.b	to_y_a_13
	y_airplan_120:
		bsr	chk_aplan_ride
		subq.w	#$01,fall_time_wk(a0)
		bne.w	return
		move.w	#$0e,fall_time_wk(a0)
		bra	set_kemuri
	to_y_a_13:
		addq.b	#word,r_no1(a0)
		bra	chk_ride_flg

	y_airplan_13:
		jsr	speedset2	;@@@		bsr	speedset2
		bra	y_airplan_120


	*************************************************
	*						*
	*	AIRPLAN 2				*
	*						*
	*************************************************
move_timer	set	$2e	;2:
	y_airplan_aplan2:
		bsr	fox_pt_chg

		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		lea	airplan_pg,a1
		jmp	patchg	;@@@		bra	patchg

	?act_tbl:
		dc.w	y_airplan_20-?act_tbl
		dc.w	y_airplan_21-?act_tbl
		dc.w	y_airplan_22-?act_tbl
		dc.w	y_airplan_23-?act_tbl
		dc.w	y_airplan_24-?act_tbl
		dc.w	y_airplan_25-?act_tbl
		dc.w	y_airplan_26-?act_tbl
		dc.w	y_airplan_27-?act_tbl
		dc.w	y_airplan_28-?act_tbl

	*** STANDING ***
	y_airplan_20:
		lea	playerwk,a1
		cmpi.w	#$5ec,yposi(a1)
		bcs.b	?end
		clr.w	swdata
		addq.w	#$01,move_timer(a0)
		cmpi.w	#$40,move_timer(a0)
		bcc.b	?to_21
	?end:
		rts
	?to_21:
		addq.b	#word,r_no1(a0)
		move.w	#$2e58,xposi(a0)
		move.w	#$066c,yposi(a0)
		lea	playerwk,a1
		bsr	set_stand
		lea	epcat_set_tbl,a2
		bsr	set_actwk2
		move.w	#$3118,xposi(a1)
		move.w	#$03f0,yposi(a1)
		lea	epjet0_set_tbl,a2
		bsr	set_actwk2
		move.w	#$3070,xposi(a1)
		move.w	#$03b0,yposi(a1)
		lea	epjet0_set_tbl,a2
		bsr	set_actwk2
		move.w	#$3070,xposi(a1)
		move.w	#$0430,yposi(a1)
		lea	airjet_set_tbl,a2
		bsr	set_actwk2
		clr.w	xposi(a1)
		clr.w	yposi(a1)
		rts

	*** RUN ***
	y_airplan_21:
		lea	playerwk,a1
		cmpi.w	#$2e30,xposi(a1)
		bcc.b	?to_22
		move.w	#$0808,swdata
		rts
	?to_22:
		addq.b	#word,r_no1(a0)
		clr.w	swdata
		clr.w	xspeed(a1)
		clr.w	yspeed(a1)
		clr.w	mspeed(a1)
		move.w	#plmaxspd,plmaxspdwk
		move.w	#pladdspd,pladdspdwk
		move.w	#plretspd,plretspdwk
		bra	set_stand

	*** STANDING ***
	y_airplan_22:
		cmpi.w	#$380,scrb_h_offset
		bcc.b	?to_23
		clr.w	swdata
		bra	set_stand
	?to_23:
		addq.b	#word,r_no1(a0)
		move.w	#$0100,xspeed(a0)
		move.w	#-$0100,yspeed(a0)
		clr.w	timer_wk(a0)
		bra	set_stand

	*** CHECK JUMP ***
	y_airplan_23:
		bsr	set_stand

		addq.w	#$01,timer_wk(a0)
		cmpi.w	#$30,timer_wk(a0)
		bne.b	?100
		addq.b	#word,r_no1(a0)
		move.w	#$4040,swdata
		move.w	#$38,move_timer(a0)
		tst.b	ssonicflag
		beq.b	?100
		move.w	#$28,move_timer(a0)
	?100:
		bsr	chk_aplan_ride
		jmp	actionsub	;@@@		bra	actionsub

	*** JUMP ***
	y_airplan_24:
		clr.w	swdata
		addq.w	#$01,timer_wk(a0)
		subq.w	#$01,move_timer(a0)
		bmi.b	?100
		move.w	#$4848,swdata
	?100:
		bsr	chk_aplan_ride
		btst	#cd_rideon,cddat(a0)
		beq.b	?200
		addq.b	#word,r_no1(a0)
		move.w	#$20,move_timer(a0)
	; SCROLL B CLEAR
		lea	mapwkb+$00*256+$52,a1
		move.l	#$501f0025,(a1)+
		lea	mapwkb+$01*256+$52,a1
		move.l	#$25001f50,(a1)+
		lea	mapwkb+$0b*256+$56,a1
		move.l	#$501f0025,(a1)+
		lea	mapwkb+$0c*256+$56,a1
		move.l	#$25001f50,(a1)+
	?200:
		jmp	actionsub	;@@@		bra	actionsub


	*** STANDING ON THE PLAN ***
	y_airplan_25:
;		subq.w	#$01,move_timer(a0)
;		bne.b	?50
;		movea.w	airjet_wk(a0),a1
;		move.b	#$02,r_no1(a1)
;	?50:
		addq.w	#$01,timer_wk(a0)
		cmpi.w	#$100,timer_wk(a0)
		bcs.b	?100
		addq.b	#word,r_no1(a0)
		movea.w	airjet_wk(a0),a1
		move.b	#$02,r_no1(a1)
	?100:
		clr.w	swdata
		lea	playerwk,a1
		move.w	xposi(a0),xposi(a1)
		clr.w	xspeed(a1)
		clr.w	yspeed(a1)
		clr.w	mspeed(a1)
		bclr.b	#cd_jump,cddat(a1)
		bclr.b	#cd_ball,cddat(a1)
		move.l	#$01000505,patno(a1)
		move.w	#$0100,pattim(a1)
		move.b	#$13,sprvsize(a1)
		cmpi.w	#$02,playermode
		bne.b	?200
		move.b	#$0f,sprvsize(a1)
	?200:
		bsr	chk_aplan_ride
		jmp	actionsub	;@@@		bra	actionsub

	y_airplan_26:
		clr.w	swdata
		bsr	set_stand
		cmpi.w	#$437,timer_wk(a0)
		bcs.b	y_airplan_270
		addq.b	#word,r_no1(a0)

	y_airplan_27:
		cmpi.w	#$447,timer_wk(a0)
		bcc.b	y_airplan_270
		move.w	#$4040,swdata
	y_airplan_270:
		cmpi.w	#$460,timer_wk(a0)
		bcs.b	?200
		move.b	#$06,zone_flag
		addq.b	#word,r_no1(a0)
		lea	epjet0_set_tbl,a2
		bsr	set_actwk2
		move.w	#$3090,xposi(a1)
		move.w	#$03d0,yposi(a1)
		lea	epjet0_set_tbl,a2
		bsr	set_actwk2
		move.w	#$30c0,xposi(a1)
		move.w	#$03f0,yposi(a1)
		lea	epjet0_set_tbl,a2
		bsr	set_actwk2
		move.w	#$3090,xposi(a1)
		move.w	#$0410,yposi(a1)
	?200:
;		bra	y_airplan_280

	*** MOVE ***
	y_airplan_28:
		cmpi.w	#$9c0,timer_wk(a0)
		bcc.b	?next_stage

		move.w	timer_wk(a0),d0
		addq.w	#$01,d0
		move.w	d0,timer_wk(a0)
		move.w	cnt_flg_wk(a0),d1
		move.w	?chg_cnt_tbl(pc,d1.w),d2
		cmp.w	d2,d0
		bcs.b	?200
		addq.w	#$02,d1
		move.w	d1,cnt_flg_wk(a0)
		lea	?chg_tbl-2(pc,d1.w),a1
		move.b	(a1)+,xspeed(a0)
		move.b	(a1)+,yspeed(a0)
	?200:
		bsr	chk_aplan_ride
		jmp	actionsub	;@@@		bra	actionsub

	?chg_cnt_tbl:
		dc.w	$01e0,$0260,$02a0,$02c0,$0300,$03a0,$03f0,$0460
		dc.w	$04a0,$580,$ffff
	?chg_tbl:
	; X SPEED , Y SPEED
		dc.b	$01,$00
		dc.b	$00,$01
		dc.b	$01,-$01
		dc.b	$01,$01
		dc.b	$01,-$01
		dc.b	-$01,$01
		dc.b	-$01,-$01
		dc.b	-$01,$01
		dc.b	-$02,$00
		dc.b	$00,$00

	?next_stage:
		move.w	#$0e00,stageno
	stage_clear:
		move.w	#1,gameflag
		clr.b	plflag
		clr.b	pl2flag
		rts

	set_stand:
		lea	playerwk,a1
		move.l	#$01000505,patno(a1)
		move.w	#$0100,pattim(a1)
		rts

*********************************************************
*							*
*	BOSS PLAN CATCH					*
*							*
*********************************************************
y_airplan_epcat:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_epcat_init-?act_tbl
		dc.w	y_epcat_wait-?act_tbl
		dc.w	y_epcat_move-?act_tbl

	y_epcat_init:
		move.b	#7+$c0,colino(a0)

	y_epcat_wait:
		tst.b	colicnt(a0)
		beq.b	?end
		addq.b	#word,r_no1(a0)
		clr.b	colino(a0)
		move.w	#$78,scra_vline
		movea.w	oya_adr_wk(a0),a1
		bset	#cd_tukami,cddat(a1)
		lea	playerwk,a1
		clr.w	xspeed(a1)
		clr.w	yspeed(a1)
		move.w	xposi(a0),d0
		subi.w	#$10,d0
		move.w	d0,xposi(a1)
		cmpi.w	#$02,playermode
		bne.b	?100
		subi.w	#$10,yposi(a1)
	?100:
		bset.b	#cd_left,cddat(a1)
		bclr	#cd_jump,cddat(a1)
		bclr	#cd_ball,cddat(a1)
		move.b	#17,mstno(a1)
		move.b	#1,playerwk+playerflag
		move.b	#1,waterstop
		clr.w	swdata
	?end:
		rts

	y_epcat_move:
		lea	playerwk,a1
		clr.w	xspeed(a1)
		clr.w	yspeed(a1)
		move.w	xposi(a0),d0
		subi.w	#$10,d0
		move.w	d0,xposi(a1)
		rts

*********************************************************
*							*
*	BOSS PLAN JET0					*
*							*
*********************************************************
y_airplan_epjet0:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_epjet0_wait-?act_tbl

	y_epjet0_wait:
		bchg	#cd_disp,cddat(a0)
		bne.w	return
		jmp	actionsub	;@@@		bra	actionsub

*********************************************************
*							*
*	BOSS PLAN KUMO					*
*							*
*********************************************************
y_airplan_epkumo:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_epkumo_wait-?act_tbl

	y_epkumo_wait:
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	frameoutchk	;@@@		bra	frameoutchk

*********************************************************
*							*
*	AIRPLAN JET					*
*							*
*********************************************************
y_airplan_airjet:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_airjet_wait-?act_tbl
		dc.w	y_airjet_move-?act_tbl

	y_airjet_wait:
		bsr	set_airjet_posi
		jmp	actionsub	;@@@		bra	actionsub

	y_airjet_move:
		bsr	set_airjet_posi
		lea	buster_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub

set_airjet_posi:
		movea.w	oya_adr_wk(a0),a1
		move.w	xposi(a1),d0
		subi.w	#$0c,d0
		move.w	d0,xposi(a0)
		move.w	yposi(a1),d0
		addi.w	#$28,d0
		move.w	d0,yposi(a0)
		rts





*********************************************************
*							*
*	CHECK RIDE ON					*
*							*
*********************************************************
chk_aplan_ride:
		move.w	xposi(a0),-(sp)
		jsr	speedset2	;@@@		bsr	speedset2
		bsr	speedset_10
		move.w	#($20+22)/2,d1
		move.w	#$10/2,d2
		move.w	#$09,d3
		move.w	(sp)+,d4
		jmp	atariridesub	;@@@		bra	atariridesub

*********************************************************
*							*
*	MOVE SUBRUTIN					*
*							*
*********************************************************
	airplanmovesub0:
		lea	playerwk,a1
		btst	#cd_rideon,cddat(a1)
		beq.b	?chk_jump
		bsr	?chk_land
		bsr	v_posi_chk
		jsr	speedset2	;@@@		bsr	speedset2
		bra	speedset_10

	?chk_jump:
		tst.b	ride_flg_wk(a0)
		beq.b	?100
		bsr	chk_pl_dir
		move.w	d2,offset_wk(a0)
	?100:
		move.w	#$01,d0
		move.w	offset_wk(a0),d3
		beq.b	?300
		bmi.b	?200
		neg.w	d0
	?200:
		add.w	d0,d3
		move.w	d3,offset_wk(a0)
	?300:
		move.w	xposi(a1),d1
		add.w	d3,d1
		move.w	d1,xposi(a0)
	?400:
		bra	speedset_10

	?chk_land:
		tst.b	land_flg_wk(a0)
		bne.b	?500
		tst.b	ride_flg_wk(a0)
		beq.b	?ret
		st.b	land_flg_wk(a0)
		clr.b	jump_flg_wk(a0)
		move.w	#$0200,yspeed(a0)
		move.b	#$14,move_cnt_wk(a0)
	?500:
		subq.b	#$01,move_cnt_wk(a0)
		bpl.b	?600
		clr.b	land_flg_wk(a0)
		clr.w	yspeed(a0)
		rts
	?600:
		move.w	yspeed(a0),d0
		cmpi.w	#-$0100,d0
		ble.b	?700
		add.w	#-$0020,d0
	?700:
		move.w	d0,yspeed(a0)
	?ret:
		rts


	*************************************************
	*						*
	*	MOVE SUBRUTIN				*
	*						*
	*************************************************
	airplanmovesub1:
		lea	playerwk,a1
		btst	#cd_rideon,cddat(a1)
		beq.b	?chk_jump

	*** CHECK V POSITION ***
	?chk_v:
		tst.b	land_flg_wk(a0)
		bne.b	?chk_h

		clr.w	yspeed(a0)
		move.w	swdata1,d2
		move.w	#$0080,d3
		andi.w	#$0300,d2
		beq.b	?chk_h
		andi.w	#$0200,d2
		bne.b	?down
	?up:
		neg.w	d3
	?down:
		move.w	d3,yspeed(a0)
	?add_posi:
		bsr	v_posi_chk
		jsr	speedset2	;@@@		bsr	speedset2
	?end_v:

	*** CHECK X POSITION ***
	?chk_h:
		bsr	chk_pl_dir
		moveq	#$10,d3
		add.w	d3,d2
		cmpi.w	#$10*2,d2
		bcs.b	?ret
		move.w	mspeed(a1),d2
		bpl.b	?p_spd
		neg.w	d2
	?p_spd:
		cmpi.w	#$0900,d2
		bcc.b	?ret
		tst.w	d0
		beq.b	?100
		neg.w	d3
	?100:
		move.w	xposi(a1),d1
		add.w	d3,d1
		move.w	d1,xposi(a0)
	?ret:
		rts

	?chk_jump:
		tst.b	jump_flg_wk(a0)
		bne.b	?200
		tst.b	ride_flg_wk(a0)
		beq.b	?ret
		st.b	jump_flg_wk(a0)
		clr.b	land_flg_wk(a0)
		move.w	#$0200,yspeed(a0)
		move.b	#$2b,move_cnt_wk(a0)
	?200:
		subq.b	#$01,move_cnt_wk(a0)
		bpl.b	?300
		clr.b	jump_flg_wk(a0)
		clr.w	yspeed(a0)
		rts
	?300:
		move.w	yspeed(a0),d0
		cmpi.w	#-$0100,d0
		ble.b	?400
		add.w	#-$0020,d0
	?400:
		move.w	d0,yspeed(a0)
		bsr	v_posi_chk
		jsr	speedset2	;@@@		bsr	speedset2
		rts


chk_aplan_xposi:
	*** CHECK X POSITION ***
		bsr	chk_pl_dir
		moveq	#$10,d3
		add.w	d3,d2
		cmpi.w	#$10*2,d2
		bcs.b	?ret
		tst.w	d0
		beq.b	?100
		neg.w	d3
	?100:
		move.w	xposi(a0),d1
		sub.w	d3,d1
		move.w	d1,xposi(a1)
	?ret:
		rts

*********************************************************
*							*
*	CHECK V POSITION				*
*							*
*********************************************************
v_posi_chk:
		move.w	scra_v_posit,d0
		move.w	yposi(a0),d1
		move.w	yspeed(a0),d2
		beq.b	?ret
		bpl.b	?down
	?up:
		addi.w	#$0034,d0
		cmp.w	d0,d1
		bcs.b	?clr
		rts
	?down:
		addi.w	#$00a8,d0
		cmp.w	d0,d1
		bcs.b	?ret
	?clr:
		clr.w	yspeed(a0)
	?ret:
		rts

*********************************************************
*							*
*	SET KEMURI					*
*							*
*********************************************************
set_kemuri:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_kemuri_act,actno(a1)
		move.b	#kemuri_ia,userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
	?ret:
		rts


*********************************************************
*							*
*	FOX PATTERN CHANGE				*
*							*
*********************************************************
fox_pt_chg:
		subq.b	#$01,fox_pattim(a0)
		bmi.b	?set_pat
		rts
	?set_pat:
		move.b	#$08,fox_pattim(a0)
		moveq	#$00,d0
		move.b	fox_patno(a0),d0

		moveq	#24,d1
		cmpi.w	#$02,playermode
		bne.b	?100
		moveq	#4,d1
	?100:
		addq.b	#$01,d0
		cmp.w	d1,d0
		bcs.b	?set
		moveq	#$00,d0
	?set:
		move.b	d0,fox_patno(a0)
		cmpi.w	#$02,playermode
		bne.b	?fox_chg
		move.b	?chg_tbl_sonic(pc,d0.w),d0
		jmp	playwrtsub	;@@@		bra	playwrtsub
	?fox_chg:
		move.b	?chg_tbl_fox(pc,d0.w),d0
		jmp	foxwrtsub	;@@@		bra	foxwrtsub

	?chg_tbl_sonic:
;		dc.b	14,15

		dc.b	45,46,47,48

	?chg_tbl_fox:
		dc.b	16,16,16,16,01,02,03,02,01,01
		dc.b	16,16,16,16,01,02,03,02,01,01
		dc.b	04,04,01,01


*********************************************************
*							*
*	SET TABLE					*
*							*
*********************************************************
epjet0_set_tbl:
		dc.w	epjet0_wk
		dc.b	y_airplan_act,epjet0_ia
epcat_set_tbl:
		dc.w	epcat_wk
		dc.b	y_airplan_act,epcat_ia
airjet_set_tbl:
		dc.w	airjet_wk
		dc.b	y_airplan_act,airjet_ia
epkumo_set_tbl:
		dc.w	epjet0_wk
		dc.b	y_airplan_act,epkumo_ia


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_airplan_init_tbl:
	dc.l	airplan_pt	; PATTERN DATA ADDRESS
	dc.w	airplan_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$c0/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_buster_init_tbl:
	dc.l	buster_pt	; PATTERN DATA ADDRESS
	dc.w	buster_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	3		; PRIORITY LEVEL
	dc.b	$80/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
airplan_pg:
	dc.w	airplan_pg00-airplan_pg
	dc.w	airplan_pg01-airplan_pg
airplan_pg00:
	dc.b	1-1	;timer
	dc.b	00,01,02,03,-1
;;;	even
airplan_pg01:
	dc.b	1-1	;timer
	dc.b	04,05,06,07,-1
;;;	even

buster_pg:
	dc.w	buster_pg00-buster_pg
buster_pg00:
	dc.b	1-1	;timer
	dc.b	01,02,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
airplan_pt:
	dc.w	airplan_pt00-airplan_pt
	dc.w	airplan_pt01-airplan_pt
	dc.w	airplan_pt02-airplan_pt
	dc.w	airplan_pt03-airplan_pt
	dc.w	airplan_pt04-airplan_pt
	dc.w	airplan_pt05-airplan_pt
	dc.w	airplan_pt06-airplan_pt
	dc.w	airplan_pt07-airplan_pt

airplan_pt00:
; AIR1             Hsize 120 Vsize 064
	dc.b	$00,$0a

	spno	$f0,$0b,$0000,$a0
	spno	$10,$08,$000c,$a0
	spno	$03,$0a,$000f,$b8
	spno	$f8,$09,$02a0,$d0
	spno	$08,$0e,$001e,$d0
	spno	$f8,$0d,$002a,$e8
	spno	$f8,$00,$0032,$08
	spno	$08,$0e,$0033,$f0
	spno	$08,$02,$003f,$10
	spno	$20,$05,$0042,$f4

airplan_pt01:
; AIR2             Hsize 120 Vsize 064
	dc.b	$00,$0a

	spno	$f0,$0b,$0000,$a0
	spno	$10,$08,$000c,$a0
	spno	$03,$0a,$000f,$b8
	spno	$f8,$09,$02a0,$d0
	spno	$08,$0e,$001e,$d0
	spno	$f8,$0d,$002a,$e8
	spno	$f8,$00,$0032,$08
	spno	$08,$0e,$0033,$f0
	spno	$08,$02,$0046,$10
	spno	$20,$05,$0042,$f4

airplan_pt02:
; AIR3             Hsize 120 Vsize 064
	dc.b	$00,$0a

	spno	$f0,$0b,$0000,$a0
	spno	$10,$08,$000c,$a0
	spno	$03,$0a,$000f,$b8
	spno	$f8,$09,$02a0,$d0
	spno	$08,$0e,$001e,$d0
	spno	$f8,$0d,$002a,$e8
	spno	$f8,$00,$0032,$08
	spno	$08,$0e,$0033,$f0
	spno	$08,$02,$0049,$10
	spno	$20,$05,$0042,$f4

airplan_pt03:
; AIR4             Hsize 120 Vsize 064
	dc.b	$00,$0a

	spno	$f0,$0b,$0000,$a0
	spno	$10,$08,$000c,$a0
	spno	$03,$0a,$000f,$b8
	spno	$f8,$09,$02a0,$d0
	spno	$08,$0e,$001e,$d0
	spno	$f8,$0d,$002a,$e8
	spno	$f8,$00,$0032,$08
	spno	$08,$0e,$0033,$f0
	spno	$08,$02,$004c,$10
	spno	$20,$05,$0042,$f4

airplan_pt04:
; AIR1             Hsize 120 Vsize 064
	dc.b	$00,$0a

	spno	$f0,$0b,$0000,$a0
	spno	$10,$08,$000c,$a0
	spno	$03,$0a,$000f,$b8
	spno	$f8,$09,$0280,$ce
	spno	$08,$0e,$001e,$d0
	spno	$f8,$0d,$002a,$e8
	spno	$f8,$00,$0032,$08
	spno	$08,$0e,$0033,$f0
	spno	$08,$02,$003f,$10
	spno	$20,$05,$0042,$f4

airplan_pt05:
; AIR2             Hsize 120 Vsize 064
	dc.b	$00,$0a

	spno	$f0,$0b,$0000,$a0
	spno	$10,$08,$000c,$a0
	spno	$03,$0a,$000f,$b8
	spno	$f8,$09,$0280,$ce
	spno	$08,$0e,$001e,$d0
	spno	$f8,$0d,$002a,$e8
	spno	$f8,$00,$0032,$08
	spno	$08,$0e,$0033,$f0
	spno	$08,$02,$0046,$10
	spno	$20,$05,$0042,$f4

airplan_pt06:
; AIR3             Hsize 120 Vsize 064
	dc.b	$00,$0a

	spno	$f0,$0b,$0000,$a0
	spno	$10,$08,$000c,$a0
	spno	$03,$0a,$000f,$b8
	spno	$f8,$09,$0280,$ce
	spno	$08,$0e,$001e,$d0
	spno	$f8,$0d,$002a,$e8
	spno	$f8,$00,$0032,$08
	spno	$08,$0e,$0033,$f0
	spno	$08,$02,$0049,$10
	spno	$20,$05,$0042,$f4

airplan_pt07:
; AIR4             Hsize 120 Vsize 064
	dc.b	$00,$0a

	spno	$f0,$0b,$0000,$a0
	spno	$10,$08,$000c,$a0
	spno	$03,$0a,$000f,$b8
	spno	$f8,$09,$0280,$ce
	spno	$08,$0e,$001e,$d0
	spno	$f8,$0d,$002a,$e8
	spno	$f8,$00,$0032,$08
	spno	$08,$0e,$0033,$f0
	spno	$08,$02,$004c,$10
	spno	$20,$05,$0042,$f4


buster_pt:
	dc.w	buster_pt00-buster_pt
	dc.w	buster_pt01-buster_pt
	dc.w	buster_pt02-buster_pt

buster_pt00:
; BUSTER           Hsize 056 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$2000,$e4
	spno	$f8,$0d,$2006,$fc

buster_pt01:
; 1                Hsize 032 Vsize 016
	dc.b	$00,$03

	spno	$f8,$09,$2000,$e4
	spno	$f8,$0d,$2006,$fc
	spno	$f8,$0d,$400e,$c4

buster_pt02:
; 2                Hsize 032 Vsize 016
	dc.b	$00,$03

	spno	$f8,$09,$2000,$e4
	spno	$f8,$0d,$2006,$fc
	spno	$f8,$05,$4016,$d4
