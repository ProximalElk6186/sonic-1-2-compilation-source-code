;===================================================
;	アーケード版のサウンド管理プログラム
;===================================================
	
sdtest_sw	equ	0
	
	public	sound_init,	sound
	
	if	sdtest_sw
	public	sdtest_init
	endif
	
	public	sout,	sout_credit,	sout_coin,	bgmout
	public	pauon,	pauoff,	clrsd,	voiceout,	sdfout
	
	extern	make_act,	make_sact,	kill_act,	kill_act1
	extern	act_for,	act_next,	pat_set,	chrmove
	extern	setwrt
	
;---------------------------------------
;	サウンドトラックのＡＣＴ
;---------------------------------------
	
	if	sdtest_sw
	
bgm_num		equ	dx_h+0
se0_num		equ	dx_h+1
se1_num		equ	dx_l+0
se2_num		equ	dx_l+1
voice_num	equ	dy_h+0
cmd_num		equ	dy_h+1
	
sdtest_init:
	bsr	arr_init
	bsr	sat_init
	
	lea	sdtest,a1
	jsr	make_act
	bcc	?nt
	rts
?nt:
	move.b	#10000000b,chrstatus(a1)
	move.b	#6,chrnum(a1)
	move.b	#12,typenum(a1)
	move.w	#128+8*13,px_h(a1)
	move.l	#?ptbl,table_pc(a1)
	rts
	
?ptbl:
	dc.w	12+08*$100
	dc.w	13+08*$100
	dc.w	$ff00
	dc.l	?ptbl
	
sdtest:
	bsr	value_init_sdtest
	jsr	act_next
	
	bsr	set_loc
	jsr	pat_set
	
	bsr	set_sdtest
	di
	bsr	put_screen
	ei
	
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	btst	#_start,d0
	bne	nt_sdtest
	
	btst	#_trig1,d0
	bne	nt_trig1
	
	btst	#_trig0,d0
	bne	nt_trig00
	
	move.b	keydt1,d0
	or.b	keydt1_b,d0
	
	btst	#_up,d0
	bne	?up
	
	btst	#_down,d0
	bne	?down
	
	btst	#_right,d0
	bne	nt_right0
	
	btst	#_left,d0
	bne	nt_left0
	rts
	
?up:
	subq.w	#1,scy(a0)
	cmpi.w	#6,scy(a0)
	bcs	?nt
	move.w	#5,scy(a0)
?nt:
	rts
	
?down:
	addq.w	#1,scy(a0)
	cmpi.w	#6,scy(a0)
	bcs	?nt0
	move.w	#0,scy(a0)
?nt0:
	rts
	
nt_trig1:
	bsr	clrsd
	rts
	
nt_sdtest:
	clr.b	drvstp
	jmp	kill_act
	
set_loc:
	move.w	scy(a0),d0
	lsl.w	#4,d0
	addi.w	#128+8*6,d0
	move.w	d0,py_h(a0)
	rts
	
;----------------------------------
;	Ａボタンが押された
;----------------------------------
nt_trig00:
	move.w	scy(a0),d1
	clr.w	d2
	move.b	dx_h(a0,d1.w),d2
	move.b	d2,d0			; d0.b <- request number
	
	cmpi.w	#5,d1
	bcs	?nt0
	
	lsl.w	#2,d1
	lsl.w	#2,d2
	lea	tbl_sdtest,a1
	movea.l	(a1,d1.w),a2
	movea.l	(a2,d2.w),a3
	move.b	(a3),d0
?nt0:
	move.w	scy(a0),d1
	lsl.w	#2,d1
	movea.l	?tbl(pc,d1.w),a1
	jmp	(a1)
?tbl:
	dc.l	?bgm,	sout,	sout,	sout,	voiceout,	?command
	rts
	
?bgm:
	bsr	clrsd
	bra	bgmout
	
?command:
	move.w	scy(a0),d0
	clr.w	d1
	move.b	dx_h(a0,d0.w),d1
	lsl.w	#1,d1
	add.b	dx_h(a0,d0.w),d1
	move.b	?tbl0+0(pc,d1.w),soutbuf+0
	move.b	?tbl0+1(pc,d1.w),soutbuf+1
	move.b	?tbl0+2(pc,d1.w),soutbuf+2
	
	cmpi.b	#3,dx_h(a0,d0.w)
	bne	?nt
	
	;lea	tbl_sdtest,a1
	;movea.l	(a1),a2
	;clr.w	d0
	move.b	dx_h(a0),d0
	;lsl.w	#2,d0
	;movea.l	(a2,d0.w),a1
	;move.b	(a1),soutbuf+2
	move.b	d0,soutbuf+2
?nt:
	rts
?tbl0:
	dc.b	$f1,	$00,	$00
	dc.b	$f2,	$00,	$00
	dc.b	$f3,	$80,	$00
	dc.b	$f4,	$80,	bgm_title
	dc.b	$f5,	$80,	$00
	dc.b	$f6,	$00,	$00
	dc.b	$f7,	$00,	$00
	
;---------------------------
;	右が押された
;---------------------------
nt_right0:
	move.w	scy(a0),d0
	move.b	dx_h(a0,d0.w),d1
	addq.b	#1,d1
	
	cmpi.w	#5,d0
	bcs	?nt
	
	cmp.b	tbl_number(pc,d0.w),d1
	bcs	?nt
	
	clr.b	d1
?nt:
	move.b	d1,dx_h(a0,d0.w)
	rts
	
;---------------------------
;	左が押された
;---------------------------
nt_left0:
	move.w	scy(a0),d0
	move.b	dx_h(a0,d0.w),d1
	subq.b	#1,d1
	cmpi.w	#5,d0
	bcs	?nt
	
	cmp.b	tbl_number(pc,d0.w),d1
	bcs	?nt
	
	move.b	tbl_number(pc,d0.w),d1
	subq.b	#1,d1
?nt:
	move.b	d1,dx_h(a0,d0.w)
	rts
	
tbl_number:
	dc.b	bgm_number,	se_number,	se_number,	se_number
	dc.b	voice_number,	command_number
	
;------------------------------------------------------
;	ＢＧＭ、効果音などのタイトルを設定する
;------------------------------------------------------
set_sdtest:
	clr.w	d0
	lea	work_rotate+mestop,a1
	lea	work_rotate+mestop+3*6,a2
	
lp_set_sdtest:
	lea	gtitle,a4
	move.b	dx_h(a0,d0.w),d1
	cmpi.w	#5,d0
	bcs	?nt
	
	move.w	d0,d1
	lsl.w	#2,d1
	movea.l	tbl_sdtest(pc,d1.w),a3
	move.b	dx_h(a0,d0.w),d1
	lsl.w	#2,d1
	movea.l	(a3,d1.w),a4
	move.b	(a4)+,d1
?nt:
	move.b	d1,d2
	andi.b	#00001111b,d1
	addi.b	#1,d1
	lsl.b	#1,d1
	
	lsr.b	#4,d2
	andi.b	#00001111b,d2
	addi.b	#1,d2
	lsl.b	#1,d2
	move.b	d2,(a1)+
	move.b	d1,(a1)+
	move.b	#$ff,(a1)+
	
	move.w	#12-1,d1
?lp:
	move.b	(a4)+,(a2)+
	dbra	d1,?lp
	move.b	#$ff,(a2)+
	
	addq.w	#1,d0
	cmpi.w	#6,d0
	bcs	lp_set_sdtest
	rts
	
gtitle:
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	0
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	0,0,0
	
;------------------------------------------------ ﾀｲﾄﾙﾃﾞｰﾀ ;
tbl_sdtest:
	dc.l	title_bgm,	title_se,	title_se,	title_se
	dc.l	title_voice,	title_command
	
;------------------------------------------------ bgm ;
bgm_number	equ	6
	
title_bgm:
	if	0
	dc.l	?t00,	?t01,	?t02,	?t03,	?t04,	?t05
	
?t00:
	dc.b	bgm_title
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	0
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	0,0,0
?t01:
	dc.b	bgm_game
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	0
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0
?t02:
	dc.b	bgm_menu
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	0,0,0,0,0,0,0,0
?t03:
	dc.b	bgm_clear
	dc.b	(11+('v'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	0,0,0,0,0
?t04:
	dc.b	bgm_over
	dc.b	(11+('g'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('v'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	0,0,0
?t05:
	dc.b	bgm_ending
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('g'-'a'))*2
	dc.b	0
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	endif
	
;------------------------------------------------ sound effect ;
se_number	equ	18
	
title_se:
	if	0
	dc.l	?t00,	?t01,	?t02,	?t03,	?t04,	?t05,	?t06,	?t07
	dc.l	?t08,	?t09,	?t10,	?t11,	?t12,	?t13,	?t14,	?t15
	dc.l	?t16,	?t17
	
?t00:
	dc.b	_piro
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('k'-'a'))*2
	dc.b	0,0,0,0,0,0,0
?t01:
	dc.b	_piko
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('l'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	0,0,0,0,0,0
?t02:
	dc.b	_move
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	0
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('v'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0,0
?t03:
	dc.b	_land
	dc.b	(11+('l'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('g'-'a'))*2
	dc.b	0,0,0,0,0
?t04:
	dc.b	_turn
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	0,0,0,0,0,0,0,0
?t05:
	dc.b	_kieru
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	0,0,0
?t06:
	dc.b	_kuzusu
	dc.b	(11+('f'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('l'-'a'))*2
	dc.b	(11+('l'-'a'))*2
	dc.b	0
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('w'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	0,0,0
?t07:
	dc.b	_levelup
	dc.b	(11+('l'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('v'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('l'-'a'))*2
	dc.b	0
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('p'-'a'))*2
	dc.b	0,0,0,0
?t08:
	dc.b	_point
	dc.b	(11+('g'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	0
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	0,0,0
?t09:
	dc.b	_quake
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	0
	dc.b	(11+('q'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('k'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0
?t10:
	dc.b	_pan
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	0,0,0,0,0,0,0,0,0
?t11:
	dc.b	_window
	dc.b	(11+('w'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('w'-'a'))*2
	dc.b	0,0,0,0,0,0
?t12:
	dc.b	_thunder0
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(1+0)*2
	dc.b	0,0,0,0
?t13:
	dc.b	_thunder1
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(1+1)*2
	dc.b	0,0,0,0
?t14:
	dc.b	_thunder2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(1+2)*2
	dc.b	0,0,0,0
?t15:
	dc.b	_credit
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	0,0,0,0,0,0
?t16:
	dc.b	_crow
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('w'-'a'))*2
	dc.b	0,0,0,0,0,0,0,0
?t17:
	dc.b	_message
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('g'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0,0,0,0
	endif
	
;------------------------------------------------ voice ;
voice_number	equ	16
	
title_voice:
	if	0
	dc.l	?t00,	?t01,	?t02,	?t03,	?t04,	?t05,	?t06,	?t07
	dc.l	?t08,	?t09,	?t10,	?t11,	?t12,	?t13,	?t14,	?t15
	
?t00:
	dc.b	vc_fire
	dc.b	(11+('f'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0,0,0,0,0,0,0
?t01:
	dc.b	vc_diacute
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0,0,0,0
?t02:
	dc.b	vc_musha
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	0
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	0
?t03:
	dc.b	vc_bomb
	dc.b	(11+('b'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('b'-'a'))*2
	dc.b	0,0,0,0,0,0,0,0
?t04:
	dc.b	vc_bayoen
	dc.b	(11+('b'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	0,0,0,0,0,0
?t05:
	dc.b	vc_funya
	dc.b	(11+('f'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	0,0,0,0,0,0,0
?t06:
	dc.b	vc_tigau
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('k'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0,0,0
?t07:
	dc.b	vc_diacute0
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	0
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0
	
?t08:
	dc.b	$80+vc_fire
	dc.b	(11+('f'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0,0,0,0,0,0,0
?t09:
	dc.b	$80+vc_diacute
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0,0,0,0
?t10:
	dc.b	$80+vc_musha
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	0
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	0
?t11:
	dc.b	$80+vc_bomb
	dc.b	(11+('b'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('b'-'a'))*2
	dc.b	0,0,0,0,0,0,0,0
?t12:
	dc.b	$80+vc_bayoen
	dc.b	(11+('b'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	0,0,0,0,0,0
?t13:
	dc.b	$80+vc_funya
	dc.b	(11+('f'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('y'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	0,0,0,0,0,0,0
?t14:
	dc.b	$80+vc_tigau
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('k'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0,0,0
?t15:
	dc.b	$80+vc_diacute0
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	0
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0,0
	endif
	
;------------------------------------------------ command ;
command_number	equ	7
	
title_command:
	dc.l	?t00,	?t01,	?t02,	?t03,	?t04,	?t05,	?t06
	
?t00:
	dc.b	$f1
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('l'-'a'))*2
	dc.b	(11+('l'-'a'))*2
	dc.b	0
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('l'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	0,0,0
?t01:
	dc.b	$f2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('l'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	0,0,0,0,0,0,0
?t02:
	dc.b	$f3
	dc.b	(11+('f'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	0,0,0,0
?t03:
	dc.b	$f4
	dc.b	(11+('f'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	0,0,0,0,0
?t04:
	dc.b	$f5
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(11+('b'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('h'-'a'))*2
	dc.b	0,0,0,0,0
?t05:
	dc.b	$f6
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	0,0,0,0
?t06:
	dc.b	$f7
	dc.b	(11+('p'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	0
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('f'-'a'))*2
	dc.b	(11+('f'-'a'))*2
	dc.b	0,0,0
	
;----------------------------------------
;	サウンドトラックの初期設定
;----------------------------------------
value_init_sdtest:
	di
;------------------------------------------------ scroll_a clear ;
	wrtvram	ptn_a
	
	move.w	#64*28-1,d0
	move.w	#$a500,d1
?lp:
	move.w	d1,vdp_data
	dbra	d0,?lp
	
;------------------------------------------------ scroll_b clear ;
	wrtvram	ptn_b
	
	move.w	#64*28-1,d0
	move.w	#$0000,d1
?lp0:
	move.w	d1,vdp_data
	dbra	d0,?lp0
	ei
	
	lea	tbl_value_init_sdtest,a1
	lea	work_rotate,a2
?lp1:
	move.b	(a1)+,d1
	cmpi.b	#$fe,d1
	beq	?nt
	
	move.b	d1,(a2)+
	bra	?lp1
?nt:
	rts
	
tbl_value_init_sdtest:
	
ms00:
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('u'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	0,0
	dc.b	(11+('t'-'a'))*2
	dc.b	(11+('r'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('k'-'a'))*2
	dc.b	$ff
	
ms01:
	dc.b	(11+('b'-'a'))*2
	dc.b	(11+('g'-'a'))*2
	dc.b	(11+('m'-'a'))*2
	dc.b	$ff
	
ms02:
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(0+1)*2
	dc.b	$ff
	
ms03:
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(1+1)*2
	dc.b	$ff
	
ms04:
	dc.b	(11+('s'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	(2+1)*2
	dc.b	$ff
	
ms05:
	dc.b	(11+('v'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('i'-'a'))*2
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('e'-'a'))*2
	dc.b	$ff
	
ms06:
	dc.b	(11+('c'-'a'))*2
	dc.b	(11+('o'-'a'))*2
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('m'-'a'))*2
	dc.b	(11+('a'-'a'))*2
	dc.b	(11+('n'-'a'))*2
	dc.b	(11+('d'-'a'))*2
	dc.b	$ff
ms0:
	dc.b	$fe
	
mestop	equ	ms0-tbl_value_init_sdtest
	
;-----------------------
;	画面表示
;-----------------------
put_screen:
	lea	tbl_put_screen,a1
	move.w	(a1)+,d0
	
lp_put_screen:
	move.w	(a1)+,d1			; data
	move.w	(a1)+,d2
	lea	work_rotate,a2
	adda.w	d2,a2				; source address
	move.w	(a1)+,d5			; v-ram address
	bsr	put_str0
	dbra	d0,lp_put_screen
	rts
	
put_str0:
	move.b	(a2)+,d1
	btst	#0,d1
	bne	?nt
	
	movem.l	d5,-(sp)
	jsr	setwrt
	move.w	d1,vdp_data
	
	addi.w	#128,d5
	addq.b	#1,d1
	jsr	setwrt
	move.w	d1,vdp_data
	movem.l	(sp)+,d5
	
	addq.w	#2,d5
	bra	put_str0
?nt:
	rts
	
;------------------------------------------------ screen data table ;
tbl_put_screen:
	dc.w	14-1
	
	dc.w	10100101b*$100			; sound track
	dc.w	ms00-tbl_value_init_sdtest
	dc.w	ptn_a+14*2+128*2
	
	dc.w	11000101b*$100			; bgm
	dc.w	ms01-tbl_value_init_sdtest
	dc.w	ptn_a+9*2+128*5
	
	dc.w	11000101b*$100			; se0
	dc.w	ms02-tbl_value_init_sdtest
	dc.w	ptn_a+9*2+128*7
	
	dc.w	11000101b*$100			; se1
	dc.w	ms03-tbl_value_init_sdtest
	dc.w	ptn_a+9*2+128*9
	
	dc.w	11000101b*$100			; se2
	dc.w	ms04-tbl_value_init_sdtest
	dc.w	ptn_a+9*2+128*11
	
	dc.w	11000101b*$100			; voice
	dc.w	ms05-tbl_value_init_sdtest
	dc.w	ptn_a+7*2+128*13
	
	dc.w	11000101b*$100			; command
	dc.w	ms06-tbl_value_init_sdtest
	dc.w	ptn_a+5*2+128*15
	
	dc.w	10100101b*$100			; bgm number
	dc.w	mestop+3*0
	dc.w	ptn_a+14*2+128*5
	
	dc.w	10100101b*$100			; se0 number
	dc.w	mestop+3*1
	dc.w	ptn_a+14*2+128*7
	
	dc.w	10100101b*$100			; se1 number
	dc.w	mestop+3*2
	dc.w	ptn_a+14*2+128*9
	
	dc.w	10100101b*$100			; se2 number
	dc.w	mestop+3*3
	dc.w	ptn_a+14*2+128*11
	
	dc.w	10100101b*$100			; voice number
	dc.w	mestop+3*4
	dc.w	ptn_a+14*2+128*13
	
	dc.w	10100101b*$100			; command number
	dc.w	mestop+3*5
	dc.w	ptn_a+14*2+128*15
	
	if	0
	dc.w	11100101b*$100			; bgm title
	dc.w	mestop+3*6+13*0
	dc.w	ptn_a+18*2+128*5
	
	dc.w	11100101b*$100			; se0 title
	dc.w	mestop+3*6+13*1
	dc.w	ptn_a+18*2+128*7
	
	dc.w	11100101b*$100			; se1 title
	dc.w	mestop+3*6+13*2
	dc.w	ptn_a+18*2+128*9
	
	dc.w	11100101b*$100			; se2 title
	dc.w	mestop+3*6+13*3
	dc.w	ptn_a+18*2+128*11
	
	dc.w	11100101b*$100			; voice title
	dc.w	mestop+3*6+13*4
	dc.w	ptn_a+18*2+128*13
	endif
	
	dc.w	11100101b*$100			; command title
	dc.w	mestop+3*6+13*5
	dc.w	ptn_a+18*2+128*15
	
;---------------------
;	サタン
;---------------------
sat_init:
	lea	?act,a1
	jmp	make_sact
?act:
	move.w	#128+8*32,px_h(a0)
	move.w	#128+8*26,py_h(a0)
	move.b	#10000000b,chrstatus(a0)
	move.b	#9+12,chrnum(a0)
	move.l	#ptbl_sat,table_pc(a0)
	jsr	act_next
	
	jsr	pat_set
	jmp	chrmove
	
ptbl_sat:
	dc.w	00+$f1*$100
	dc.w	08+08*$100
	dc.w	00+12*$100
	dc.w	08+08*$100
	dc.w	$ff00
	dc.l	ptbl_sat
	
;---------------------
;	アルル
;---------------------
arr_init:
	lea	?act,a1
	jmp	make_sact
?act:
	move.w	#128+8*8,px_h(a0)
	move.w	#128+8*26,py_h(a0)
	move.b	#10000000b,chrstatus(a0)
	move.b	#8,chrnum(a0)
	move.l	#ptbl_arr,table_pc(a0)
	jsr	act_next
	
	jsr	pat_set
	jmp	chrmove
	
ptbl_arr:
	dc.w	00+$f1*$100
	dc.w	20+64*$100
	dc.w	00+$f1*$100
	dc.w	05+32*$100
	dc.w	00+$f1*$100
	dc.w	19+08*$100
	dc.w	$ff00
	dc.l	ptbl_arr
	
	endif
	
;----------------------------------------------------
;	サウンドドライバを常駐する
;			* 割り込み禁止して呼ぶ
;----------------------------------------------------
sound_init:
	lea	$130000,a0
	lea	iobuf,a1
	jmp	$136000			; psgint
	
;--------------------------------------------
;	効果音のリクエスト
;	input)	d0.b <- request number
;--------------------------------------------
sout_coin:
	move.b	#_coin,d0
	bra	sout0
sout_credit:
	move.b	#_credit,d0
	bra	sout0
sout:
	tst.b	soundsw
	beq	sout0
	rts
sout0:
	movem.l	d1/a2,-(sp)
	lea	soutbuf+4,a2
	move.w	#4-1,d1
lp_sout:
	tst.b	(a2,d1.w)
	beq	?nt
	dbra	d1,lp_sout
	bra	nt_sout
?nt:
	move.b	d0,(a2,d1.w)
nt_sout:
	movem.l	(sp)+,d1/a2
	rts
	
;---------------------------------------------
;	ＢＧＭのリクエスト
;	input)	d0.w <- request number
;---------------------------------------------
bgmout:
	tst.b	soundsw
	bne	?nt
	move.b	d0,soutbuf+3
?nt:
	rts
	
;---------------------------------------
;	サウンドのフェードアウト
;---------------------------------------
sdfout:
	move.b	#$f3,soutbuf+0
	move.b	#$40,soutbuf+1
	move.b	#$00,soutbuf+2
	rts
	
;--------------------------------
;	サウンドのクリア
;--------------------------------
clrsd:
	move.b	#$f2,soutbuf+0
	move.b	#$00,soutbuf+1
	move.b	#$00,soutbuf+2
	rts
	
;-------------------------
;	ポーズＯＮ
;-------------------------
pauon:
	move.b	#$f6,soutbuf+0
	move.b	#$00,soutbuf+1
	move.b	#$00,soutbuf+2
	rts
	
;---------------------------
;	ポーズＯＦＦ
;---------------------------
pauoff:
	move.b	#$f7,soutbuf+0
	move.b	#$00,soutbuf+1
	move.b	#$00,soutbuf+2
	rts
	
;-----------------------------------------
;	サンプリングのリクエスト
;	input)	d0.b <- voice number
;-----------------------------------------
voiceout:
	tst.b	soundsw
	bne	?nt
	move.b	#$fa,soutbuf+0
	move.b	d0,soutbuf+1
	move.b	#$ff,soutbuf+2
?nt:
	rts
	
;-----------------------------------------
;	サウンドのリクエストを実行
;-----------------------------------------
sound:
	tst.w	d0
	beq	?nt
	rts
?nt:
	bsr	set_sdcmd
	bsr	set_bgm
	bsr	set_sound
	jmp	$136004			; sound
	
;-------------------------------------------
;	コマンドのリクエストを実行
;-------------------------------------------
set_sdcmd:
	cmpi.w	#8,sd_ptr
	bcs	?nt
	rts
?nt:
	tst.b	soutbuf+0
	bne	?nt0
	rts
?nt0:
	move.w	sd_ptr,d0
	addq.w	#1,sd_ptr
	lea	sd_req,a2
	move.b	soutbuf+0,8*0(a2,d0.w)
	move.b	soutbuf+1,8*1(a2,d0.w)
	move.b	soutbuf+2,8*2(a2,d0.w)
	clr.b	soutbuf+0
	rts
	
;----------------------------------------
;	ＢＧＭのリクエストを実行
;----------------------------------------
set_bgm:
	cmpi.w	#8,sd_ptr
	bcs	?nt
	rts
?nt:
	tst.b	soutbuf+3
	bne	?nt0
	rts
?nt0:
	move.w	sd_ptr,d0
	addq.w	#1,sd_ptr
	lea	sd_req,a2
	move.b	soutbuf+3,8*0(a2,d0.w)
	clr.b	soutbuf+3
	rts
	
;---------------------------------------
;	効果音のリクエストを実行
;---------------------------------------
set_sound:
	lea	soutbuf+4,a2
	lea	sd_req,a3
	move.w	#4-1,d0
	
lp_set_sound:
	tst.b	(a2,d0.w)
	beq	nt_set_sound
	
	cmpi.w	#8,sd_ptr
	bcc	nt_set_sound
	
	move.w	sd_ptr,d1
	addq.w	#1,sd_ptr
	move.b	(a2,d0.w),(a3,d1.w)
	clr.b	(a2,d0.w)
	
nt_set_sound:
	dbra	d0,lp_set_sound
	rts
	
;-------------------------------------------------------------------- ;
