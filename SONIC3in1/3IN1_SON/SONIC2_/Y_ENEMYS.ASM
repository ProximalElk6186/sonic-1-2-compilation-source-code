
;	addsym
	nolist
	include	"equ.lib"
	include	"y_equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	chk_pl_dir
	xdef	chk_max_speed
	xdef	clr_speed
	xdef	y_emy_init3
	xdef	y_sorakumo_init_tbl
	xdef	y_airplan_init_tbl
	xdef	airplan_pg
	xdef	set_actwk2
	xdef	fox_pt_chg

	xref	actionsub
	xref	actionsub3
	xref	actwkchk
	xref	actwkchk2
	xref	atan
	xref	atariridesub
	xref	bakuhatupat
	xref	bgmset
	xref	billbombpat
	xref	dualmodesub
	xref	emycol_d
	xref	flashout1
	xref	flashout2
	xref	foxwrtsub
	xref	frameout
	xref	frameout2
	xref	frameoutchk
	xref	frameoutchkn
	xref	frameoutchkd
	xref	patchg
	xref	playwrtsub
	xref	ridechksub
	xref	sinset
	xref	soundset
	xref	soundsetf
	xref	speedset
	xref	speedset2
	xref	bossbomb
	xref	scoreup
	xref	random




lrrev_od	equ	1<<af_lrrev
udrev_od	equ	1<<af_udrev
rideon_od	equ	1<<cd_rideon
rideon2_od	equ	1<<cd_rideon2

eggman_adr	set	logotimer

move_prg_wk	set	$2a	;4:

*********************************************************
*							*
*	INITIAL						*
*							*
*********************************************************
y_emy_init:
		moveq	#$00,d0
		move.b	userflag(a0),d0
y_emy_init2:
		move.w	y_emy_init_tbl(pc,d0.w),d0
		lea	y_emy_init_tbl(pc,d0.w),a1
y_emy_init3:
		move.l	(a1)+,patbase(a0)
		move.w	(a1)+,sproffset(a0)
		jsr	dualmodesub
		move.b	(a1)+,d0
		or.b	d0,actflg(a0)
		move.b	(a1)+,sprpri(a0)
		move.b	(a1)+,sprhsize(a0)
		move.b	(a1),colino(a0)
		addq.b	#word,r_no0(a0)
		rts

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_emy_init_tbl:
	dc.w	y_fly_init_tbl-y_emy_init_tbl		; $00
	dc.w	y_mole_init_tbl-y_emy_init_tbl		; $02
	dc.w	y_renga_init_tbl-y_emy_init_tbl		; $04
	dc.w	y_rock_init_tbl-y_emy_init_tbl		; $06
	dc.w	y_pirania_init_tbl-y_emy_init_tbl	; $08
	dc.w	y_yado_init_tbl-y_emy_init_tbl		; $0a
	dc.w	y_fball_init_tbl-y_emy_init_tbl		; $0c
	dc.w	y_prosio_init_tbl-y_emy_init_tbl	; $0e
	dc.w	y_proshot_init_tbl-y_emy_init_tbl	; $10
	dc.w	y_cup_init_tbl-y_emy_init_tbl		; $12
	dc.w	y_cupshot_init_tbl-y_emy_init_tbl	; $14
	dc.w	y_gamera_init_tbl-y_emy_init_tbl	; $16
	dc.w	y_kogame_init_tbl-y_emy_init_tbl	; $18
	dc.w	y_jet_init_tbl-y_emy_init_tbl		; $1a
	dc.w	y_gameshot_init_tbl-y_emy_init_tbl	; $1c
	dc.w	y_saru_init_tbl-y_emy_init_tbl		; $1e
	dc.w	y_sarushot_init_tbl-y_emy_init_tbl	; $20
	dc.w	y_mukade_init_tbl-y_emy_init_tbl	; $22
	dc.w	y_kani_init_tbl-y_emy_init_tbl		; $24
	dc.w	y_kanitume_init_tbl-y_emy_init_tbl	; $26
	dc.w	y_kamakiri_init_tbl-y_emy_init_tbl	; $28
	dc.w	y_kamashot_init_tbl-y_emy_init_tbl	; $2a
	dc.w	y_hotal_init_tbl-y_emy_init_tbl		; $2c
	dc.w	y_hitode_init_tbl-y_emy_init_tbl	; $2e
	dc.w	y_hitoge_init_tbl-y_emy_init_tbl	; $30
	dc.w	y_tubo_init_tbl-y_emy_init_tbl		; $32
	dc.w	y_tuboshot_init_tbl-y_emy_init_tbl	; $34
	dc.w	y_kumobody_init_tbl-y_emy_init_tbl	; $36
	dc.w	y_kumofoot_init_tbl-y_emy_init_tbl	; $38
	dc.w	y_kumotire_init_tbl-y_emy_init_tbl	; $3a
	dc.w	y_kumoito_init_tbl-y_emy_init_tbl	; $3c
	dc.w	y_kumoshot_init_tbl-y_emy_init_tbl	; $3e
	dc.w	y_valkrie_init_tbl-y_emy_init_tbl	; $40
	dc.w	y_coockdai_init_tbl-y_emy_init_tbl	; $42
	dc.w	y_coock_init_tbl-y_emy_init_tbl		; $44
	dc.w	y_eggshot_init_tbl-y_emy_init_tbl	; $46
	dc.w	y_msonic_init_tbl-y_emy_init_tbl	; $48
	dc.w	y_msshot_init_tbl-y_emy_init_tbl	; $4a
	dc.w	y_logosonic_init_tbl-y_emy_init_tbl	; $4c
	dc.w	y_tm_init_tbl-y_emy_init_tbl		; $4e
	dc.w	y_airplan_init_tbl-y_emy_init_tbl	; $50
	dc.w	y_airplan_init_tbl-y_emy_init_tbl	; $52
	dc.w	y_airplan_init_tbl-y_emy_init_tbl	; $54
	dc.w	y_b_fire_init_tbl-y_emy_init_tbl	; $56
	dc.w	y_b_fire_init_tbl-y_emy_init_tbl	; $58
	dc.w	y_sorakumo_init_tbl-y_emy_init_tbl	; $5a
	dc.w	y_buster_init_tbl-y_emy_init_tbl	; $5c
	dc.w	y_sorakumo_init_tbl-y_emy_init_tbl	; $5e
	dc.w	y_sorakumo_init_tbl-y_emy_init_tbl	; $60
	dc.w	y_sorakumo_init_tbl-y_emy_init_tbl	; $62
	dc.w	y_propera_init_tbl-y_emy_init_tbl	; $64
	dc.w	y_fan_init_tbl-y_emy_init_tbl		; $66
	dc.w	y_fan_init_tbl-y_emy_init_tbl		; $68
	dc.w	y_ita_init_tbl-y_emy_init_tbl		; $6a
	dc.w	y_ita_init_tbl-y_emy_init_tbl		; $6c
	dc.w	y_ita_init_tbl-y_emy_init_tbl		; $6e
	dc.w	y_ita_init_tbl-y_emy_init_tbl		; $70
	dc.w	y_fire_init_tbl-y_emy_init_tbl		; $72
	dc.w	y_cannon_init_tbl-y_emy_init_tbl	; $74
	dc.w	y_beem_init_tbl-y_emy_init_tbl		; $76
	dc.w	y_roll_init_tbl-y_emy_init_tbl		; $78
	dc.w	y_chean_init_tbl-y_emy_init_tbl		; $7a
	dc.w	y_b_fire_init_tbl-y_emy_init_tbl	; $7c
	dc.w	y_elevator_init_tbl-y_emy_init_tbl	; $7e
	dc.w	y_elevator_init_tbl-y_emy_init_tbl	; $80
	dc.w	y_itacan_init_tbl-y_emy_init_tbl	; $82
	dc.w	y_haner_init_tbl-y_emy_init_tbl		; $84
	dc.w	y_catapalt_init_tbl-y_emy_init_tbl	; $86
	dc.w	y_hagare_init_tbl-y_emy_init_tbl	; $88
	dc.w	y_block_init_tbl-y_emy_init_tbl		; $8a
	dc.w	y_dai_init_tbl-y_emy_init_tbl		; $8c
	dc.w	y_canshot_init_tbl-y_emy_init_tbl	; $8e
	dc.w	y_kemuri_init_tbl-y_emy_init_tbl	; $90
	dc.w	y_boss10_init_tbl-y_emy_init_tbl	; $92
	dc.w	y_bs10bar_init_tbl-y_emy_init_tbl	; $94
	dc.w	y_bs10toge_init_tbl-y_emy_init_tbl	; $96
	dc.w	y_bs10toge_init_tbl-y_emy_init_tbl	; $98
	dc.w	y_bs10toge_init_tbl-y_emy_init_tbl	; $9a
	dc.w	y_bs10toge_init_tbl-y_emy_init_tbl	; $9c
	dc.w	y_bs10toge_init_tbl-y_emy_init_tbl	; $9e
	dc.w	y_bs10egg_init_tbl-y_emy_init_tbl	; $a0
	dc.w	y_bs10dai_init_tbl-y_emy_init_tbl	; $a2
	dc.w	y_eggwdow_init_tbl-y_emy_init_tbl	; $a4
	dc.w	y_eggman_init_tbl-y_emy_init_tbl	; $a6
	dc.w	y_door0e_init_tbl-y_emy_init_tbl	; $a8
	dc.w	y_ase_init_tbl-y_emy_init_tbl		; $aa
	dc.w	y_sandcrab_init_tbl-y_emy_init_tbl	; $ac




;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $a8
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $aa
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $ac
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $ae
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $b0
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $b2
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $b4
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $b6
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $b8
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $ba
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $bc
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $be
;	dc.w	y_lastboss_init_tbl-y_emy_init_tbl	; $c0


*********************************************************
*							*
*	CHECK DIRECTION					*
*							*
*********************************************************
*							*
*	out	d0.w = 0 or 2				*
*		   0:PLAYER H POSI < MY H POSITION	*
*		   2:MY H POSITION < PLAYER H POSI	*
*							*
*		d1.w = 0 or 2				*
*		   0:PLAYER V POSI < MY V POSITION	*
*		   2:MY V POSITION < PLAYER V POSI	*
*							*
*	break	d0-d5/a1				*
*							*
*********************************************************
chk_pl_dir:
		moveq	#$00,d0
		moveq	#$00,d1
		lea	playerwk,a1
		move.w	xposi(a0),d2
		sub.w	xposi(a1),d2
		move.w	d2,d4
		bpl.s	.100
		neg.w	d4
	.100:
		lea	playerwk2,a2
		move.w	xposi(a0),d3
		sub.w	xposi(a2),d3
		move.w	d3,d5
		bpl.s	.200
		neg.w	d5
	.200:
		cmp.w	d5,d4
		bls.s	.300
		movea.l	a2,a1
		move.w	d3,d2
	.300:
		tst.w	d2
		bpl.s	.400
		addq.w	#word,d0
	.400:
		move.w	yposi(a0),d3
		sub.w	yposi(a1),d3
		bcc.s	.ret
		addq.w	#word,d1
	.ret:
		rts

	ifne	0
chk_pl_dir2:
		move.w	d4,d5
		add.w	d5,d5
		btst	#0,systemtimer+3
		bne.s	.p2_chk
	.p1_chk:

		moveq	#$00,d0
		moveq	#$00,d1
		lea	playerwk,a1
		move.w	xposi(a0),d2
		sub.w	xposi(a1),d2
		bcc.s	.100
		addq.w	#word,d0
	.100:
		move.w	yposi(a0),d3
		sub.w	yposi(a1),d3
		bcc.s	.200
		addq.w	#word,d1
	.200:
		move.w	d2,d6
		add.w	d4,d2
		cmp.w	d5,d2
		bcc.s	.ret
		move.w	d6,d2

		move.w	d3,d6
		add.w	d4,d3
		cmp.w	d5,d3
		bcc.s	.ret
		move.w	d6,d3
		bra	.nz_ret

	.p2_chk:
		moveq	#$00,d0
		moveq	#$00,d1
		lea	playerwk2,a1
		move.w	xposi(a0),d2
		sub.w	xposi(a1),d2
		bcc.s	.300
		addq.w	#word,d0
	.300:
		move.w	yposi(a0),d3
		sub.w	yposi(a1),d3
		bcc.s	.400
		addq.w	#word,d1
	.400:
		move.w	d2,d6
		add.w	d4,d2
		cmp.w	d5,d2
		bcc.s	.ret
		move.w	d6,d2

		move.w	d3,d6
		add.w	d4,d3
		cmp.w	d5,d3
		bcc.s	.ret
		move.w	d6,d3

	.nz_ret:
		moveq	#$01,d4
		rts
	.ret:
		moveq	#$00,d4
		rts
		endc


*********************************************************
*							*
*	CHECK MAX SPEED					*
*							*
*********************************************************
*							*
*	in	d0.w = H MAX SPEED			*
*		d1.w = V MAX SPEED			*
*							*
*	break	d0-d3					*
*							*
*********************************************************
chk_max_speed:
		move.w	xspeed(a0),d2
		bpl.s	.100
		neg.w	d0
		cmp.w	d0,d2
		bcc.s	.200
		move.w	d0,d2
		bra	.200
	.100:
		cmp.w	d0,d2
		bls.s	.200
		move.w	d0,d2
	.200:
		move.w	yspeed(a0),d3
		bpl.s	.300
		neg.w	d1
		cmp.w	d1,d3
		bcc.s	.400
		move.w	d1,d3
		bra	.400
	.300:
		cmp.w	d1,d3
		bls.s	.400
		move.w	d1,d3
	.400:
		move.w	d2,xspeed(a0)
		move.w	d3,yspeed(a0)
		rts


*********************************************************
*							*
*	CLEAR SPEED					*
*							*
*********************************************************
clr_speed:
		moveq	#$00,d0
		move.w	d0,xspeed(a0)
		move.w	d0,yspeed(a0)
		rts


*********************************************************
*							*
*	SET POSITION OF OTHER ACTWK			*
*							*
*********************************************************
set_ko_posi:
		move.w	xposi(a0),d2
		add.w	d0,d2
		move.w	d2,xposi(a1)
		move.w	yposi(a0),d3
		add.w	d1,d3
		move.w	d3,yposi(a1)
		rts

*********************************************************
*							*
*	ZONE 10 SPEED SET				*
*							*
*********************************************************
speedset_10:
		move.w	scrxspeed,d0
		add.w	d0,xposi(a0)
		move.w	scryspeed,d0
		add.w	d0,yposi(a0)
		rts

*********************************************************
*							*
*	ZONE 10 FRAMEOUT				*
*							*
*********************************************************
foutchk_10:
		tst.w	dualmode		; dual mode check
		beq.s	.frameoutd
		jmp	actionsub
	.frameoutd:
		move.w	xposi(a0),d0
		andi.w	#$ff80,d0
		sub.w	scrahposit,d0
;		cmpi.w	#$280,d0
;		bhi.w	frameout
		bmi.w	frameouty
		jmp	actionsub


*********************************************************
*							*
*	SET ACTFLG					*
*							*
*********************************************************
set_actflg:
		move.b	actflg(a0),d0
		andi.b	#$ff-(lrrev_od+udrev_od),d0
		move.b	cddat(a0),d2
		andi.b	#$ff-(lrrev_od+udrev_od),d2
		move.b	actflg(a1),d1
		andi.b	#lrrev_od+udrev_od,d1
		or.b	d1,d0
		or.b	d1,d2
		move.b	d0,actflg(a0)
		move.b	d2,cddat(a0)
		rts

*********************************************************
*							*
*	SET ACTWK					*
*							*
*********************************************************
oya_adr_wk	set	$2c	;2:
set_actwk2:
		jsr	actwkchk2
		bne.s	.ret

		move.w	(a2)+,d0
		move.w	a1,(a0,d0.w)

		move.b	(a2)+,actno(a1)
		move.b	(a2)+,userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
	.ret:
		rts


*********************************************************
*							*
*	CHECK REVERCE					*
*							*
*********************************************************
chk_reverce:
		bsr	chk_pl_dir
		bclr	#af_lrrev,actflg(a0)
		bclr	#af_lrrev,cddat(a0)
		tst.w	d0
		beq.s	.100
		bset	#af_lrrev,actflg(a0)
		bset	#af_lrrev,cddat(a0)
	.100:
		rts


*********************************************************
*							*
*	SET MANY SPRITE					*
*							*
*********************************************************
set_manyshot:
		moveq	#$00,d1
	.loop0:
		jsr	actwkchk2
		bne.s	.ret
		move.b	#y_shot_act,actno(a1)
		move.b	d2,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		lea	speedset2,a3
		move.l	a3,move_prg_wk(a1)
		lea	(a2,d1.w),a3
		move.b	(a3)+,d0		; READ H OFFSET
		ext.w	d0
		add.w	d0,xposi(a1)
		move.b	(a3)+,d0		; READ V OFFSET
		ext.w	d0
		add.w	d0,yposi(a1)
		move.b	(a3)+,xspeed(a1)
		move.b	(a3)+,yspeed(a1)
		move.b	(a3)+,patno(a1)
		move.b	(a3)+,actflg(a1)
		addq.w	#$06,d1
		dbra	d6,.loop0
	.ret:
		rts

*********************************************************
*							*
*	PATTERN_CHANGE					*
*							*
*********************************************************
y_patchg:
		moveq	#0,d0
		move.b	mstno(a0),d0
		cmp.b	mstno+1(a0),d0
		beq.s	.jump
		move.b	d0,mstno+1(a0)
		move.b	#0,patcnt(a0)
		move.b	#0,pattim(a0)
	.jump:
		subq.b	#1,pattim(a0)
		bpl.s	.end
		add.w	d0,d0
		adda.w	(a1,d0.w),a1
		move.b	(a1),pattim(a0)
		;
		moveq	#0,d1
		move.b	patcnt(a0),d1
		move.b	1(a1,d1.w),d0
		bmi.s	.sub
	.subend:
		move.b	d0,patno(a0)
		addq.b	#1,patcnt(a0)
	.end:
		moveq	#$00,d0
		rts
	.sub:
		addq.b	#1,d0
		bne.s	.sub2
	;-1
		move.b	#0,patcnt(a0)
		move.b	1(a1),d0
		bsr	.subend
		moveq	#$01,d0
		rts
	.sub2:
		addq.b	#1,d0
		bne.s	.sub3
	;-2
		addq.b	#word,r_no0(a0)
		move.b	#0,pattim(a0)
		addq.b	#1,patcnt(a0)
		moveq	#$01,d0
		rts
	.sub3:
		addq.b	#1,d0
		bne.s	.sub4
	;-3
		addq.b	#word,r_no1(a0)
		moveq	#$01,d0
		rts
	.sub4:
		addq.b	#1,d0
		bne.s	.sub5
	;-4
		move.b	#1,pattim(a0)
		moveq	#$01,d0
	.sub5:
		rts

*********************************************************
*							*
*	CHECK FRAME OUT					*
*							*
*********************************************************
frameoutchke:
	tst.w	dualmode		; dual mode check
	beq.s	.frameoutd
	jmp	actionsub
.frameoutd:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameouty
actionsub_:
	jmp	actionsub
frameouty:
frameout_:
	jmp	frameout




	include	"y_fly.prg"
	include	"y_mole.prg"
	include	"y_pirania.prg"
	include	"y_yado.prg"
	include	"y_fball.prg"
	include	"y_prosio.prg"
	include	"y_shot.prg"
	include	"y_cup.prg"
	include	"y_gamera.prg"
	include	"y_saru.prg"
	include	"y_mukade.prg"
	include	"y_kani.prg"
	include	"y_kamakiri.prg"
	include	"y_hotal.prg"
	include	"y_hitode.prg"
	include	"y_tubo.prg"
	include	"y_kumo.prg"
	include	"y_valkrie.prg"
	include	"y_coock.prg"
	include	"y_msonic.prg"
	include	"y_logosonic.prg"
	include	"y_airplan.prg"
	include	"y_sorakumo.prg"
	include	"y_propera.prg"
	include	"y_fan.prg"
	include	"y_ita.prg"
	include	"y_fire.prg"
	include	"y_cannon.prg"
	include	"y_beem.prg"
	include	"y_roll.prg"
	include	"y_chean.prg"
	include	"y_b_fire.prg"
	include	"y_elevator.prg"
	include	"y_itacan.prg"
	include	"y_haner.prg"
	include	"y_catapalt.prg"
	include	"y_hagare.prg"
	include	"y_block.prg"
	include	"y_dai.prg"
	include	"y_kemuri.prg"
	include	"y_boss10.prg"
	include	"y_eggman.prg"
	include	"y_sandcrab.prg"
	include	"y_lastboss.prg"
	include	"y_sp2bai.prg"

