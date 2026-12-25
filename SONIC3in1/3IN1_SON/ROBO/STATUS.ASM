;=========================================================
;	スコア、レベル、透明ぷよなどの計算と表示
;=========================================================
	
europe_sw	equ	0		;USA=0	EUROPE=1		

	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	public	gamecnt,	tomeireq_cnt0
	
	public	pause
	public	set_battle_credit,	put_battlecnt
	public	put_block_puyo,	set_field_bonus
	public	put_warning,	put_level_init,	put_puyonum
	public	put_wait_init,	put_wait_init0,	put_stage
	public	put_battle_star
	public	warning_init
	public	get_point,	put_point,	get_score
	public	add_score,	put_score
	public	set_tomeireq,	put_tomeireq,	put_tomeireq0,	set_level_bonus
	public	set_level,	get_leveldat,	cgstar
	
	extern	get_blockloc,	timing
	extern	make_act,	make_sact,	kill_act,	act_for
	extern	act_next,	pat_set,	chrmove,	bitdev
	extern	get_blockadr,	setwrt,		setrd,		get_fieldnum
	
;----------------------------------------------
;	ＷＡＲＮＩＮＧメッセージの表示
;----------------------------------------------
put_warning:
	move.l	#($8000+14)*$10000,d0
	jsr	vdpcoms
	
	lea	?act,a1
	jsr	make_sact
	move.w	#60*10,count_0(a1)
	;move.w	#60*1,count_0(a1)
	rts
?act:
	subq.w	#1,count_0(a0)
	bcs	?nt
	rts
?nt:
	clr.b	drvstp
	jmp	kill_act
	
;----------------------------
;	ポーズ機能制御
;----------------------------
pause:
	moveq	#0,d2			; pauon, pauoff flag reset
	move.b	keydt0,d0
	move.b	keydt0_b,d1
	tst.b	player_flg
	beq	?nt
	exg	d0,d1
?nt:
	btst	#1,gamemode
	bne	pause0			; 1p mode
	
	or.b	d1,d0
	move.b	d0,d1
	tst.b	pauseflg0
	bpl	pause0
	
	move.b	keydt0,d0
	tst.b	pause_sw
	beq	?nt0
	move.b	keydt0_b,d0
?nt0:
	move.b	d0,d1
	
;------------------------------------------------ ;
pause0:
	lea	pauseflg0,a2
	move.w	#0,d2
	bsr	pause_init
	
	move.b	d1,d0
	move.w	#1,d2
	;bra	pause_init
	
pause_init:
	tst.b	(a2,d2.w)
	beq	nt_pause_init
	btst	#_start,d0
	beq	nt_pause_init
	
	eori.b	#10000000b,(a2,d2.w)
	bpl	pause_end
	
;------------------------------------------------ ポーズ開始 ;
pause_start:
	push	d0
	move.b	keydt0,d0
	andi.b	#10000000b,d0
	eori.b	#10000000b,d0
	move.b	d0,pause_sw
	pop	d0
	
	lea	act_pause,a1
	jsr	make_sact
	bcs	nt_pause_start
	
	move.b	d2,player(a1)
	
nt_pause_start:
	di
	bsr	clear_field
	ei
	jsr	timing
	
	btst	#1,gamemode
	beq	pauon0
	move.b	#_coin0_sd,d0
	jmp	sout
	
;------------------------------------------------ ポーズ解除 ;
pause_end:
	di
	bsr	recover_field
	ei
	jsr	timing
	
	btst	#1,gamemode
	beq	pauoff0
	move.b	#_coin0_sd,d0
	jmp	sout
	
;------------------------------------------------ ;
nt_pause_init:
	rts
	
;------------------------------------------------ pauon request ;
pauon0:
	btst	#16,d2
	bne	?nt
	bset	#16,d2
	jsr	pauon
?nt:
	rts
	
;------------------------------------------------ pauoff request ;
pauoff0:
	btst	#17,d2
	bne	?nt
	bset	#17,d2
	jsr	pauoff
?nt:
	rts
	
;--------------------------------------------
;	ポーズ中のフィールドをクリア
;	input)	d2.w <- player
;--------------------------------------------
clear_field:
	push	d1-d2
	bsr	get_blockadr_pause
	move.w	d0,d5
	move.w	#24-1,d1
	
lp_clear_field:
	jsr	setrd
	addi.w	#128,d5
	
	move.w	#12-1,d2
?lp:
	move.w	vdp_data,d3
	move.w	d3,(a1)+
	dbra	d2,?lp
	dbra	d1,lp_clear_field
	
	move.w	d0,d5
	move.w	#24-1,d1
	
lp_clear_field0:
	jsr	setwrt
	addi.w	#128,d5
	
	move.w	#12-1,d2
?lp:
	move.w	#$8500,vdp_data
	dbra	d2,?lp
	dbra	d1,lp_clear_field0
	pop	d1-d2
	rts
	
;--------------------------------------------
;	ポーズ中のフィールドを復元
;	input)	d2.w <- player
;--------------------------------------------
recover_field:
	push	d1-d2
	bsr	get_blockadr_pause
	move.w	d0,d5
	move.w	#24-1,d1
	
lp_recover_field:
	jsr	setwrt
	addi.w	#128,d5
	
	move.w	#12-1,d2
?lp:
	move.w	(a1)+,vdp_data
	dbra	d2,?lp
	dbra	d1,lp_recover_field
	pop	d1-d2
	rts
	
;------------------------------------------------ ;
get_blockadr_pause:
	clr.w	d1
	move.b	player_flg,d1
	lsl.b	#1,d1
	or.b	d2,d1
	lsl.b	#3,d1
	
	movea.l	?tbl+0(pc,d1.w),a1
	movea.w	?tbl+4(pc,d1.w),d0
	rts
?tbl:
	dc.l	pausebuf0			; player0
	dc.w	ptn_a+(64*2+02)*2,0
	
	dc.l	pausebuf1			; player1
	dc.w	ptn_a+(64*2+26)*2,0
	
	dc.l	pausebuf0			; player0 (flip)
	dc.w	ptn_a+(64*2+26)*2,0
	
	dc.l	pausebuf1			; player1 (flip)
	dc.w	ptn_a+(64*2+02)*2,0
	
;-------------------------------
;	ポーズ表示ＡＣＴ
;-------------------------------
act_pause:
	bsr	get_blockloc
	addi.w	#16*3,d0
	move.w	d0,px_h(a0)
	addi.w	#16*5,d1
	move.w	d1,py_h(a0)
	move.b	player(a0),d0
	addi.b	#32,d0
	move.b	#6,chrnum(a0)
	move.b	d0,typenum(a0)
	bsr	act_next
	
	clr.w	d0
	move.b	player(a0),d0
	lea	pauseflg0,a1
	tst.b	(a1,d0.w)
	bpl	kill_act
	
	addq.b	#1,count_0(a0)
	andi.b	#00111111b,count_0(a0)
	move.b	#00000000b,chrstatus(a0)
	cmpi.b	#64-16,count_0(a0)
	bcc	?nt
	move.b	#10000000b,chrstatus(a0)
?nt:
	rts
	
;--------------------------------------
;	２人対戦モードの初期化
;--------------------------------------
set_battle_credit:
	move.b	#4,stage
	move.b	#3,monster	; arms
	move.b	dipsw_battle,d0
	bne	?nt
	addq.b	#1,d0
?nt:
	move.b	d0,battle_credit+0
	move.b	d0,battle_credit+1
	rts
	
;----------------------------------
;	全部消したよボーナス
;----------------------------------
set_field_bonus:
	cmpi.b	#2,gamemode
	bne	nt_field_bonus		; 1P mode 以外
	tst.w	puyonum(a0)
	beq	nt_field_bonus		; game 開始
	bsr	get_blockadr
	adda.l	#fieldflg-block,a2	; a2 <- fieldflg address
	tst.w	8(a2)
	bne	nt_field_bonus
	
	move.b	#_kieru_sat,d0
	bsr	sout
	
	clr.l	d0
	move.b	level_h(a0),d0
	addq.b	#1,d0
	mulu	#500,d0
	addi.w	#8000,d0
	bsr	add_score
	
nt_field_bonus:
	rts
	
;--------------------------------------
;	ブロック数表示ぷよの表示
;--------------------------------------
put_block_puyo:
	di
	move.w	#ptn_a+19*2+14*128,d5
	jsr	setwrt
	addi.w	#128,d5
	move.w	#$c100+4*21*3+0,vdp_data
	move.w	#$c100+4*21*3+2,vdp_data
	jsr	setwrt
	move.w	#$c100+4*21*3+1,vdp_data
	move.w	#$c100+4*21*3+3,vdp_data
	ei
	rts
	
;--------------------------
;	勝ち星の表示
;--------------------------
put_battle_star:
;	move.l	a0,-(sp)		; push
;	move.w	#$0ef*$20,d0		; VRAM address
;	lea	cgstar,a0
;	di
;	jsr	bitdev			; ＣＧデータを展開
;	ei
;	move.l	(sp)+,a0		; pop

	clr.l	d0
	move.b	battle_cnt+0,d0
	divu	#20,d0
	move.w	#ptn_a+128*12+2*15,d5
	lea	tbl_battle_star0,a1
	bsr	set_battle_star0
	
	swap	d0
	move.w	#128*5+2,d4
	move.w	#ptn_a+128*18+2*15,d5
	bsr	set_battle_star
	
	clr.l	d0
	move.b	battle_cnt+1,d0
	divu	#20,d0
	move.w	#ptn_a+128*12+2*20,d5
	lea	tbl_battle_star1,a1
	bsr	set_battle_star0
	
	swap	d0
	move.w	#128*5-2,d4
	move.w	#ptn_a+128*18+2*24,d5
	bsr	set_battle_star
	rts
	
set_battle_star:
	subq.w	#1,d0
	bcs	nt_set_battle_star
	
;	move.w	#$8000+192,d6
	move.w	#$8300+42,d6
	clr.b	d2
?lp:
	di
	jsr	setwrt
	subi.w	#128,d5
	move.w	d6,vdp_data
	ei
	
	addq.b	#1,d2
	cmpi.b	#5,d2
	bcs	?nt
	
	add.w	d4,d5
	clr.b	d2
?nt:
	dbra	d0,?lp
	
nt_set_battle_star:
	rts
	
set_battle_star0:
	di
	push	d0
	
	mulu	#10,d0
	adda.w	d0,a1
	
	move.w	#2-1,d0
	move.w	#$8000,d6
	
lp_set_battle_star0:
	jsr	setwrt
	addi.w	#128,d5
	move.w	#5-1,d1
?lp:
	move.b	(a1)+,d6
	move.w	d6,vdp_data
?nt:
	dbra	d1,?lp
	dbra	d0,lp_set_battle_star0
	
	ei
	pop	d0
	rts
	
tbl_battle_star0:
	dc.b	$00,	$00,	$00,	$00,	$00
	dc.b	$00,	$00,	$00,	$00,	$00
	
	dc.b	$ef,	$f0,	$00,	$00,	$00
	dc.b	$f1,	$f2,	$00,	$00,	$00
	
	dc.b	$f3,	$f4,	$f5,	$00,	$00
	dc.b	$f6,	$f7,	$f8,	$00,	$00
	
	dc.b	$f3,	$f9,	$fa,	$f0,	$00
	dc.b	$f6,	$fb,	$fc,	$fd,	$00
	
	dc.b	$f3,	$f9,	$f9,	$fa,	$f0
	dc.b	$f6,	$fb,	$fb,	$fe,	$ff
	
tbl_battle_star1:
	dc.b	$00,	$00,	$00,	$00,	$00
	dc.b	$00,	$00,	$00,	$00,	$00
	
	dc.b	$00,	$00,	$00,	$ef,	$f0
	dc.b	$00,	$00,	$00,	$f1,	$f2
	
	dc.b	$00,	$00,	$f3,	$f4,	$f5
	dc.b	$00,	$00,	$f6,	$f7,	$f8
	
	dc.b	$00,	$f3,	$f9,	$fa,	$f0
	dc.b	$00,	$f6,	$fb,	$fc,	$fd
	
	dc.b	$f3,	$f9,	$f9,	$fa,	$f0
	dc.b	$f6,	$fb,	$fb,	$fe,	$ff
	
;-------------------------------
;	ブロック数の表示
;-------------------------------
put_puyonum:
	cmpi.b	#2,gamemode
	beq	nt_put_puyonum
	rts
	
nt_put_puyonum:
	move.w	#$9300,d0
	move.b	player(a0),d0
	swap	d0
	move.w	puyonum(a0),d0
	jmp	vdpcoms
	
;--------------------------------------
;	レベル表示ＡＣＴ初期化
;--------------------------------------
put_level_init:
	cmpi.b	#2,gamemode
	beq	nt_put_level_init
	rts
	
nt_put_level_init:
	lea	put_level,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.w	#128,dx_h(a1)			; v-ram step
	move.w	#10000101b*$100,py_h(a1)
	move.w	#ptn_a+128*12+2*16,px_h(a1)
	
	tst.b	player(a0)
	beq	?nt0
	
	move.w	#10100101b*$100,py_h(a1)
	move.w	#ptn_a+128*12+2*22,px_h(a1)
?nt0:
	clr.l	d0
	move.b	level_h(a0),d0
	addq.b	#1,d0
	
	divu	#10,d0
	tst.b	d0
	beq	?nt1
	addq.b	#1,d0
	lsl.b	#1,d0
?nt1:
	move.b	d0,dy_h+1(a1)
	swap	d0
	
	addq.b	#1,d0
	lsl.b	#1,d0
	move.b	d0,py_h+1(a1)
	move.w	d1,count_0(a1)
	rts
	
;--------------------------------
;	レベル表示ＡＣＴ
;--------------------------------
put_level:
	lea	tbl_put_level1,a1
	tst.w	count_0(a0)
	beq	?nt
	btst.b	#2,count_0+1(a0)
	bne	?nt
	lea	tbl_put_level0,a1
?nt:
	bsr	put_str
	subq.w	#1,count_0(a0)
	beq	?nt0
	bcs	?nt0
	rts
?nt0:
	jmp	kill_act
	
tbl_put_level0:
	dc.w	2-1			; 文字数-1,	v_ram inc. value
	dc.b	$fe
	dc.b	$ff
	
tbl_put_level1:
	dc.w	2-1
	dc.b	0,	0
	
;---------------------------------------------
;	入力待ち時間表示ＡＣＴ初期化
;	input)	a0 <- act work address
;		d5.w <- v_ram address
;		d6.w <- data
;		d4.w <- v_ram step
;---------------------------------------------
put_wait_init:
	lea	put_wait,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.w	d4,dx_h(a1)
	move.w	d6,py_h(a1)
	move.w	d5,px_h(a1)
	rts
	
put_wait_init0:
	lea	put_wait,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.w	d4,dx_h(a1)
	move.w	d6,py_h(a1)
	move.w	d5,px_h(a1)
	move.b	#$ff,chrstatus+1(a1)
	rts
	
;--------------------------------------
;	入力待ち時間表示ＡＣＴ
;--------------------------------------
put_wait:
	movea.l	table_sv(a0),a1
	move.w	count_1(a1),d0
	beq	nt_put_wait
	
	andi.b	#00111111b,d0
	beq	?nt
	rts
?nt:
	clr.l	d0
	move.w	count_1(a1),d0
	lsr.w	#6,d0
	
	divu	#10,d0
	tst.b	d0
	beq	?nt1
	addq.b	#1,d0
	lsl.b	#1,d0
?nt1:
	move.b	d0,dy_h+1(a0)
	swap	d0
	
	addq.b	#1,d0
	lsl.b	#1,d0
	move.b	d0,py_h+1(a0)
	
	lea	tbl_put_wait,a1
	bsr	put_str
	
	move.b	#_message,d0
	jmp	sout
	
nt_put_wait:
	lea	tbl_put_wait_init,a1
	bsr	put_str
	jmp	kill_act
	
tbl_put_wait:
	dc.w	6-1			; 文字数-1,	v_ram inc. value
	dc.b	(11+'t'-'a')*2
	dc.b	(11+'i'-'a')*2
	dc.b	(11+'m'-'a')*2
	dc.b	(11+'e'-'a')*2
	dc.b	$fe
	dc.b	$ff
	
tbl_put_wait_init:
	dc.w	6-1
	dc.b	0,	0,	0,	0,	0,	0
	
;---------------------------------------------
;	ステージ表示
;	input)	d5.w <- v_ram address
;---------------------------------------------
put_stage:
	move.w	#$100,d1			; v_ram step
	move.w	#10000101b*$100,d6		; data
	
	lea	?act,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.w	d1,dx_h(a1)
	move.w	d6,py_h(a1)
	move.w	d5,px_h(a1)
	
	clr.l	d0
	move.b	stage,d0
	cmpi.b	#3,d0
	bcs	?nt1
	subq.b	#3,d0
?nt1:
	addq.b	#1,d0
	divu	#10,d0
	tst.b	d0
	beq	?nt0
	addq.b	#1,d0
	lsl.b	#1,d0
?nt0:
	move.b	d0,dy_h+1(a1)
	swap	d0
	
	addq.b	#1,d0
	lsl.b	#1,d0
	move.b	d0,py_h+1(a1)
	rts
?act:
	cmpi.b	#final_stage,stage
	beq	nt_put_stage
	
	lea	tbl_put_stage,a1
	cmpi.b	#3,stage
	bcc	?nt2
	lea	tbl_put_lesson,a1
?nt2:
	bsr	put_str
	jmp	kill_act
	
nt_put_stage:
	subq.w	#2*2,px_h(a0)
	lea	tbl_put_final,a1
	bsr	put_str
	jmp	kill_act
	
tbl_put_stage:
	dc.w	8-1			; 文字数-1,	v_ram inc. value
	dc.b	(11+'s'-'a')*2
	dc.b	(11+'t'-'a')*2
	dc.b	(11+'a'-'a')*2
	dc.b	(11+'g'-'a')*2
	dc.b	(11+'e'-'a')*2
	dc.b	0
	dc.b	$fe
	dc.b	$ff
	
tbl_put_lesson:
	dc.w	8-1			; 文字数-1,	v_ram inc. value
	dc.b	(11+'l'-'a')*2
	dc.b	(11+'e'-'a')*2
	dc.b	(11+'s'-'a')*2
	dc.b	(11+'s'-'a')*2
	dc.b	(11+'o'-'a')*2
	dc.b	(11+'n'-'a')*2
	dc.b	0
	dc.b	$ff
	
tbl_put_final:
	dc.w	12-1			; 文字数-1
	dc.b	(11+'f'-'a')*2
	dc.b	(11+'i'-'a')*2
	dc.b	(11+'n'-'a')*2
	dc.b	(11+'a'-'a')*2
	dc.b	(11+'l'-'a')*2
	dc.b	0,0
	dc.b	(11+'s'-'a')*2
	dc.b	(11+'t'-'a')*2
	dc.b	(11+'a'-'a')*2
	dc.b	(11+'g'-'a')*2
	dc.b	(11+'e'-'a')*2
	
;-----------------------
;	１行表示
;-----------------------
put_str:
	move.w	(a1)+,d0
	move.w	px_h(a0),d5
	move.w	py_h(a0),d6
	clr.b	d1
	tst.b	chrstatus+1(a0)
	beq	lp_put_str
	move.b	#(54-1)*2,d1
	
lp_put_str:
	move.b	(a1)+,d6
	cmpi.b	#$ff,d6
	bne	?nt
	move.b	py_h+1(a0),d6
?nt:
	cmpi.b	#$fe,d6
	bne	?nt0
	move.b	dy_h+1(a0),d6
?nt0:
	tst.b	d6
	beq	?nt1
	add.b	d1,d6
?nt1:
	di
	jsr	setwrt
	add.w	dx_h(a0),d5
	move.w	d6,vdp_data
	addq.b	#1,d6
	jsr	setwrt
	sub.w	dx_h(a0),d5
	addq.w	#2,d5
	move.w	d6,vdp_data
	ei
	dbra	d0,lp_put_str
	rts
	
;-------------------------
;	勝ち数表示
;-------------------------
put_battlecnt:
	clr.l	d0
	move.b	battle_cnt+0,d0
	move.w	#ptn_a+128*6+2*16,d5
	move.w	#10100101b*$100,d6
	bsr	?sub
	
	clr.l	d0
	move.b	battle_cnt+1,d0
	move.w	#ptn_a+128*6+2*22,d5
	move.w	#10100101b*$100,d6
	bsr	?sub
	
	move.l	#($8000+13)*$10000,d0
	jmp	vdpcoms
?sub:
	divu	#10,d0
	tst.b	d0
	beq	?nt
	addq.b	#1,d0
?nt:
	addi.l	#$10000,d0
	lsl.l	#1,d0
	
	bsr	?sub0
	swap	d0
?sub0:
	move.b	d0,d6
	
	di
	jsr	setwrt
	add.w	#128,d5
	move.b	d0,d6
	move.w	d6,vdp_data
	addq.b	#1,d6
	jsr	setwrt
	subi.w	#128-2,d5
	move.w	d6,vdp_data
	ei
	rts
	
;----------------------------------------------
;	ＷＡＲＮＩＮＧメッセージのＡＣＴ
;----------------------------------------------
warning_init:
	rts
	
	if	0
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	beq	?nt0
	rts
?nt0:
	lea	warning,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.b	#$ff,hurry_req
	move.b	#28,chrnum(a1)
	move.b	#1,typenum(a1)
	move.w	#128+8*20,px_h(a1)
	move.w	#128+8*12,py_h(a1)
	rts
warning:
	cmpi.w	#2,gamemin
	bcc	?nt
	rts
?nt:
	jsr	act_next
	
	tst.b	hurry_req
	bne	?nt1
	jmp	kill_act
?nt1:
	tst.b	count_0(a0)
	beq	?nt0
	subq.b	#1,count_0(a0)
	rts
?nt0:
	move.b	#26,count_0(a0)
	eori.b	#10000000b,chrstatus(a0)
	bmi	?nt2
	rts
?nt2:
	move.b	#_hurry,d0
	jmp	sout
	endif
	
;----------------------------------------
;	透明ぷよ数表示ＡＣＴ初期化
;----------------------------------------
put_tomeireq0:				; 自分の透明ぷよ表示
	btst	#1,gamemode
	bne	nt_put_tomeireq0
	
	lea	rensaflg0,a1
	clr.w	d0
	move.b	player(a0),d0
	eori.b	#00000001b,d0
	tst.b	(a1,d0.w)
	bne	nt_put_tomeireq0	; 敵が連鎖継続中
	
	clr.l	d0
	move.w	tomeireq(a0),d0
	move.b	player(a0),d4
	eori.b	#00000001b,d4
	bra	nt_put_tomeireq
	
put_tomeireq:				; 敵の透明ぷよ表示
	bsr	get_tomeireq		; d0.w <- 透明ぷよ総数
	andi.l	#$0000ffff,d0		; d0.l <- 透明ぷよ総数
	move.b	player(a0),d4
	;bra	nt_put_tomeireq
	
nt_put_tomeireq:
	tst.w	overflg
	bne	nt_put_tomeireq0
	
	lea	tomeireq_cnt0,a2
	tst.b	d4
	beq	?nt1
	lea	tomeireq_cnt1,a2
?nt1:
	addq.b	#1,(a2)
	
	move.w	#128+8*32,d1
	move.w	#128+8*26,d2
	move.w	#16,d3
	move.b	player_flg,d5
	eor.b	d5,d4
	beq	?nt
	
	move.w	#128+8*8,d1
	move.w	#128+8*12,d2
	move.w	#-16,d3
?nt:
	divu	#6,d0
	
	clr.w	d4			; counter
	bsr	coin_big_init
	swap	d0
	
	cmpi.w	#6,d4
	bcc	nt_put_tomeireq0
	bsr	coin_small_init
	
nt_put_tomeireq0:
	rts
	
;------------------------------------------------ 大きいぷよの初期化 ;
coin_big_init:
	tst.w	d0
	beq	nt_coin_big
	
	lea	coin0,a1
	jsr	make_act
	bcs	?nt
	
	bsr	set_coin0
	subq.w	#1,d0
	
	move.b	#5,typenum(a1)
	cmpi.w	#5-1,d0
	bcs	?nt
	
	move.b	#6,typenum(a1)
	subq.w	#5-1,d0
?nt:
	add.w	d3,d2
	addq.w	#1,d4
	cmpi.w	#6,d4
	bcs	coin_big_init
	
nt_coin_big:
	rts
	
;------------------------------------------------ 小さいぷよの初期化 ;
coin_small_init:
	subq.b	#1,d0
	bcs	?nt
	
	lea	coin0,a1
	jsr	make_act
	bcs	?nt
	bsr	set_coin0
	move.b	d0,typenum(a1)
	
	cmpi.w	#128+8*8,d1
	bne	?nt
	
	lsl.w	#1,d0
	move.w	?tbl(pc,d0.w),d1
	add.w	d1,px_h(a1)
?nt:
	rts
?tbl:
	dc.w	-12+16,	-24+16,	-36+16,	-48+16,	-60+16
	
;------------------------------------------------ 共通の初期化 ;
set_coin0:
	move.b	#10100010b,chrstatus(a1)
	move.b	#2,chrnum(a1)
	move.w	d1,px_h(a1)
	move.w	#128+8,py_h(a1)
	clr.l	d5
	move.w	d2,d5
	sub.w	d1,d5
	swap	d5
	asr.l	#4,d5
	move.l	d5,dx_h(a1)
	move.w	#16,count_0(a1)
	move.l	a2,table_pc(a1)
	move.b	(a2),count_1(a1)
	rts
	
;--------------------------------
;	透明ぷよ表示ＡＣＴ
;--------------------------------
coin0:
	tst.w	count_0(a0)
	beq	?nt
	jsr	chrmove
	subq.w	#1,count_0(a0)
?nt:
	movea.l	table_pc(a0),a1
	move.b	count_1(a0),d0
	cmp.b	(a1),d0
	bne	?nt0
	rts
?nt0:
	jmp	kill_act
	
;------------------------------------
;	透明ぷよのリクエスト
;------------------------------------
set_tomeireq:
	btst	#1,gamemode
	beq	nt_set_tomeireq
	rts
	
nt_set_tomeireq:
	bsr	get_tomeireq		; d0_l.w <- 透明ぷよの数(上位は余り)
	move.w	d0,tomeireq(a1)
	
	clr.w	d0
	swap	d0			; 余り
	move.l	d0,scorecnt(a0)
	rts
	
;-------------------------------------------
;	透明ぷよの降る量を求める
;	output)	d0_h.w <- 余り点数
;		d0_l.w <- 透明ぷよの数
;		a1 <- 敵のACT address
;-------------------------------------------
get_tomeireq:
	lea	tbl_get_tomeireq,a1
	move.w	gamesec,d0
	move.w	gamemin,d1
	beq	?nt0
	cmpi.b	#1,gamemode
	bne	?nt0			; vs.cpu mode
	subq.w	#1,d1
?nt0:
	cmpi.w	#9,d1
	bcs	?nt
	move.w	#8,d1
?nt:
	lsr.w	#4,d0
	lsl.w	#2,d1
	or.w	d1,d0
	lsl.w	#1,d0
	;move.w	(a1,d0.w),d1		; d1.w <- rate (ぷよ1個の点数)
	move.w	#70,d1			; d1.w <- rate (ぷよ1個の点数)
	
	clr.l	d0
	move.w	scorecnt+2(a0),d0
	divu	d1,d0
	movea.l	table_sv(a0),a1
	add.w	tomeireq(a1),d0
	rts
	
tbl_get_tomeireq:
	dc.w	70,70,70,70		; 0 minute ..
	dc.w	70,70,47,35		; 1 minute ..
	dc.w	28,23,20,18		; 2 minute ..
	dc.w	16,14,13,12		; 3 minute ..
	dc.w	11,10,09,09		; 4 minute ..
	dc.w	08,07,06,05		; 5 minute ..
	dc.w	04,04,03,03		; 6 minute ..
	dc.w	02,02,01,01		; 7 minute ..
	dc.w	01,01,01,01		; 8 minute ..
	
;------------------------------------------------
;	基本得点とボーナスポイントの表示
;------------------------------------------------
put_point:
	move.l	a0,d0
	swap	d0
	move.b	player(a0),d0
	addi.b	#$86,d0
	rol.w	#8,d0
	swap	d0
	jmp	vdpcoms
	
;----------------------------------------------------
;	基本得点とボーナスポイントの計算
;	input)	count_0(a0).w <- 消えたblock
;-----------------------------------------------------
get_point:
	bsr	get_blockadr
	adda.l	#12*(14+12+14),a2	; a2 <- check flag address
	bsr	get_puyonum		; d2.w <- puyo number
	bsr	put_puyonum
	
	clr.w	d0
	btst	#1,gamemode
	beq	?nt			; 対戦mode
	
	move.b	level_h(a0),d0
	cmpi.b	#98,d0
	bcs	?nt			; ***
	move.b	#100-1,d0		; level 99
?nt:
	addq.b	#1,d0			; d0.w <- level+1
	mulu	#10,d0			; d0.w <- 10*(level+1)
	mulu	d2,d0			; d0.w <- 基本得点
	move.w	d0,point(a0)
	swap	d0
	tst.w	d0
	beq	?nt1
	move.w	#$ffff,point(a0)
?nt1:
	clr.w	rate(a0)
	bsr	get_rate0
	bsr	get_rate1
	bsr	get_rate2
	
	cmpi.w	#1000,rate(a0)
	bcs	?nt0
	move.w	#999,rate(a0)
?nt0:
	rts
	
;------------------------------------------------ 連鎖bonus
get_rate0:
	clr.w	d0
	move.b	rensacnt(a0),d0
	cmpi.b	#8+1,d0
	bcs.b	?nt
	
	move.b	#8,d0
?nt:
	lsl.b	#1,d0
	move.w	?tbl(pc,d0.w),rate(a0)
	rts
	
?tbl:
	dc.w	0,	8,	16,	32,	64,	128,	256,	512
	dc.w	1024
	
;------------------------------------------------ 同時消しbonus
get_rate1:
	move.w	count_0(a0),d0
	subq.w	#1,d0			; counter
	clr.w	d1			; pointer
	clr.b	d2			; bit map
	clr.w	d3
?lp:
	move.b	1(a2,d1.w),d3
	lsr.b	#4,d3
	andi.b	#00000111b,d3		; d3.l <- puyo color
	bset	d3,d2			; set bit map
	
	addq.w	#2,d1
	dbra	d0,?lp
	
	move.w	#6-1,d0			; counter
	clr.w	d1			; color counter
?lp0:
	ror.b	#1,d2
	bcc.b	?nt
	
	addi.b	#2,d1
?nt:
	dbra	d0,?lp0
	
	move.w	?tbl(pc,d1.w),d0
	add.w	d0,rate(a0)
	rts
	
?tbl:
	dc.w	0,	0,	3,	6,	12,	24,	48
	
;------------------------------------------------ たくさんつないだボーナス ;
get_rate2:
	move.w	count_0(a0),d0
	subq.w	#1,d0			; counter
	clr.w	d1			; pointer
	clr.w	d2
?lp:
	move.b	(a2,d1.w),d2
	cmpi.b	#11+1,d2
	bcs.b	?nt
	
	move.b	#11,d2
?nt:
	lsl.b	#1,d2
	move.w	?tbl(pc,d2.w),d3
	add.w	d3,rate(a0)
	bcc.b	?nt0
	
	move.w	#$ffff,rate(a0)
?nt0:
	addq.w	#2,d1
	dbra	d0,?lp
	rts
	
?tbl:
	dc.w	0,	0,	0,	0,	0,	2,	3,	4
	dc.w	5,	6,	7,	10
	
;------------------------------------------------ 消したぷよ数を求める ;
get_puyonum:
	move.w	count_0(a0),d0
	subq.w	#1,d0			; counter
	clr.w	d1			; pointer
	clr.w	d2			; puyo number
	clr.w	d3
?lp:
	move.b	(a2,d1.w),d3
	add.w	d3,d2
	addq.w	#2,d1
	dbra	d0,?lp
	
	add.w	d2,puyonum(a0)
	cmpi.w	#10000,puyonum(a0)
	bcs	?nt
	move.w	#9999,puyonum(a0)
?nt:
	add.w	d2,puyocnt(a0)
	bcc	?nt0
	move.w	#$ffff,puyocnt(a0)
?nt0:
	rts
	
;----------------------------------
;	得点をスコアに加算
;----------------------------------
get_score:
	clr.l	d0
	move.w	point(a0),d0
	move.w	rate(a0),d1
	beq	?nt
	mulu	d1,d0
?nt:
	bra	add_score0
	
;---------------------------------------
;	レベルによるボーナス加算
;---------------------------------------
set_level_bonus:
	clr.w	d0
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	lsl.w	#2,d0
	movea.l	?tbl(pc,d0.w),a1
	jmp	(a1)
?tbl:
	dc.l	level_bonus0,	level_bonus1,	level_bonus2,	level_bonus2
	
;------------------------------------------------ vs.com mode ;
level_bonus0:
	rts
	
;------------------------------------------------ 1p vs.2p mode ;
level_bonus1:
	clr.w	d0
	move.b	level_h(a0),d0
	lsl.w	#1,d0
	move.w	?tbl(pc,d0.w),tomeireq(a0)
	rts
?tbl:
	dc.w	0,	0,	0,	6*3,	6*5
	
;------------------------------------------------ endless mode ;
level_bonus2:
	movea.l	table_pc(a0),a1
	clr.w	d1
	move.b	level_h(a0),d1
	lsl.b	#2,d1
	andi.b	#00111000b,d1
	
	move.w	?tbl+4(pc,d1.w),nextptr(a1)
	move.b	?tbl+6(pc,d1.w),nextflg(a1)
	move.l	?tbl+0(pc,d1.w),d0
	bra	add_score
?tbl:
	dc.l	0
	dc.w	$ffff
	dc.b	0,	0
	
	dc.l	40000
	dc.w	40
	dc.b	0,	0
	
	dc.l	90000
	dc.w	36
	dc.b	1,	0
	
;---------------------------------------
;	スコア加算し表示
;	input)	d0.l <- point
;	modifies)	d0,d1
;---------------------------------------
add_score:
	bsr	add_score0
	;bra	put_score
	
;--------------------------
;	スコア表示
;--------------------------
put_score:
	move.l	a0,d0
	swap	d0
	move.b	player(a0),d0
	addi.b	#$81,d0
	rol.w	#8,d0
	swap	d0
	jmp	vdpcoms
	
;---------------------------------------
;	スコア加算
;	input)	d0.l <- point
;	modifies)	d0,d1
;---------------------------------------
add_score0:
	add.l	d0,scorecnt+0(a0)
	tst.w	scorecnt+0(a0)
	beq	nt_add_score
	
	move.w	#$0000,scorecnt+0(a0)
	move.w	#$ffff,scorecnt+2(a0)
	
nt_add_score:
	move.l	score(a0),d1
	add.l	d0,d1
	bcc	?nt
	
	move.l	#99999999,d1
?nt:
	cmpi.l	#99999999+1,d1
	bcs	?nt0
	
	move.l	#99999999,d1
?nt0:
	move.l	d1,score(a0)
	rts
	
;--------------------------
;	レベル設定
;--------------------------
set_level:
	move.w	puyocnt(a0),d0
	cmp.w	levelcnt(a0),d0
	bcc	?nt
	rts
	
;------------------------------------------------ level up ;
?nt:
	clr.w	puyocnt(a0)
	addq.b	#1,level_l(a0)
	
	move.b	level_l(a0),d0
	andi.b	#00000111b,d0
	bne	?nt0
	
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	beq	get_leveldat		; scenario mode
	
	move.b	#_levelup,d0		; level up
	bsr	sout
	
	cmpi.b	#98,level_h(a0)
	bcc	?nt1
	
	addq.b	#1,level_h(a0)
	move.w	#64*2,d1
	bsr	put_level_init
?nt0:
	bra	get_leveldat
?nt1:
	;move.l	#10000000,d0
	;bsr	add_score
	bra	get_leveldat
	
;------------------------------------------------------
;	現在のレベルからパラメータを求める
;	input)	none
;	output)	fallspeed(a0) <- fall speed
;		levelcnt(a0)  <- level up limit
;	modifies)	only d0
;------------------------------------------------------
get_leveldat:
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	beq	get_leveldat0	; vs.computer
	cmpi.b	#1,d0
	beq	get_leveldat1	; 1p vs.2p
	bra	get_leveldat2	; 1p
	
;------------------------------------------------ vs.computer ;
get_leveldat0:
	clr.w	d0
	move.b	level_l(a0),d0
	sub.b	dipsw_rank0,d0
	bcc	?nt
	clr.b	d0
?nt:
	push	a1
	lea	tbl_leveldat0,a1
	lsl.w	#2,d0
	move.w	0(a1,d0.w),fallspeed(a0)
	move.w	2(a1,d0.w),levelcnt(a0)
	pop	a1
	rts
	
;------------------------------------------------ battle ;
get_leveldat1:
	clr.w	d0
	move.b	level_l(a0),d0
	andi.b	#00000111b,d0
	
	push	d1/a1
	clr.w	d1
	move.b	level_h(a0),d1
	lsl.b	#2,d1
	andi.b	#00011000b,d1
	or.b	d1,d0
	lea	tbl_leveldat1,a1
	lsl.w	#2,d0
	move.w	0(a1,d0.w),fallspeed(a0)
	move.w	2(a1,d0.w),levelcnt(a0)
	pop	d1/a1
	rts
	
;------------------------------------------------ endless ;
get_leveldat2:
	clr.w	d0
	move.b	level_l(a0),d0
	andi.b	#00000111b,d0
	
	push	d1/a1
	clr.w	d1
	move.b	level_h(a0),d1
	cmpi.b	#13,d1
	bcs	?nt
	move.b	#12,d1
?nt:
	or.b	?tbl(pc,d1.w),d0
	lea	tbl_leveldat2,a1
	lsl.w	#2,d0
	move.w	0(a1,d0.w),fallspeed(a0)
	move.w	2(a1,d0.w),levelcnt(a0)
	pop	d1/a1
	rts
?tbl:
	dc.b	9*8,	10*8
	dc.b	0*8,	1*8,	2*8,	3*8,	4*8,	5*8,	6*8,	7*8
	dc.b	7*8,	7*8,	8*8
	
;------------------------------------------------ level data ;
lvdat	macro	_speed,	_block
	dc.w	_speed*$100
	dc.w	_block*4
	endm

	ifz	europe_sw
;--------------------------------------------
;	シナリオモードのレベルデータ
;--------------------------------------------
tbl_leveldat0:
	lvdat	04,	8			; 00
	lvdat	04,	8			; 01
	lvdat	05,	8			; 02
	lvdat	05,	8			; 03
	lvdat	06,	8			; 04 : stage#1
	lvdat	08,	8			; 05 : stage#2
	lvdat	10,	8			; 06 : stage#3
	lvdat	12,	10			; 07 : stage#4
	lvdat	16,	10			; 08 : stage#5
	lvdat	32,	12			; 09 : stage#6
	lvdat	48,	12			; 10 : stage#7
	lvdat	64,	14			; 11 : stage#8
	lvdat	72,	14			; 12 : stage#9
	lvdat	80,	16			; 13 : stage#10
	lvdat	96,	16			; 14 : stage#11
	dc.w	128*$100,	$ffff		; 15 : stage#12,13
	dc.w	128*$100,	$ffff		; 16 : stage#14,15
	
	lvdat	128,	1			; 17 : stage#16
	lvdat	128,	1
	lvdat	128,	1
	lvdat	160,	1
	lvdat	192,	1
	lvdat	224,	1
	dc.w	254*$100,	$ffff		; 最速
	
;-------------------------------------------
;	２Ｐ対戦モードのレベルデータ
;-------------------------------------------
tbl_leveldat1:
;------------------------------------------------ level#1,2 ;
	lvdat	16,	8	; 16
	lvdat	22,	8	; 12
	lvdat	26,	8	; 10
	lvdat	32,	8	; 8
	lvdat	37,	8	; 7
	lvdat	48,	8	; 6
	lvdat	52,	8	; 5
	dc.w	64*$100,	$ffff	; 4
	
;------------------------------------------------ level#3,4 ;
	lvdat	32,	8	; 8
	lvdat	37,	8	; 7
	lvdat	48,	8	; 6
	lvdat	52,	8	; 5
	lvdat	64,	8	; 4
	lvdat	96,	8	; 3
	dc.w	128*$100,	$ffff	; 2
	
;------------------------------------------------ level#5 ;
	lvdat	32,	4	; 8
	lvdat	37,	4	; 7
	lvdat	48,	4	; 6
	lvdat	52,	4	; 5
	lvdat	64,	4	; 4
	lvdat	96,	4	; 3
	dc.w	128*$100,	$ffff	; 2
	
;---------------------------------------------
;	エンドレスモードのレベルデータ
;---------------------------------------------
tbl_leveldat2:
	
;------------------------------------------------ level#1 ;
	lvdat	16,	1	; 16
	lvdat	22,	1	; 12
	lvdat	32,	1	; 8
	lvdat	48,	1	; 6
	
	lvdat	52,	2	; 5
	lvdat	64,	2	; 4
	lvdat	96,	2	; 3
	lvdat	96,	2	; 2
	
;------------------------------------------------ level#2 ;
	lvdat	32,	1	; 8
	lvdat	32,	1	; 8
	lvdat	48,	1	; 6
	lvdat	48,	1	; 6
	
	lvdat	52,	1	; 5
	lvdat	52,	1	; 5
	lvdat	64,	1	; 4
	lvdat	64,	1	; 4
	
;------------------------------------------------ level#3 ;
	lvdat	64,	1	; 4
	lvdat	64,	1	; 4
	lvdat	96,	1	; 3
	lvdat	96,	1	; 3
	
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	
;------------------------------------------------ level#4 ;
	lvdat	48,	1	; 6
	lvdat	48,	1	; 6
	lvdat	52,	1	; 5
	lvdat	52,	1	; 5
	
	lvdat	64,	1	; 4
	lvdat	64,	1	; 4
	lvdat	96,	1	; 3
	lvdat	96,	1	; 3
	
;------------------------------------------------ level#5 ;
	lvdat	96,	1	; 3
	lvdat	96,	1	; 3
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	
;------------------------------------------------ level#6 ;
	lvdat	52,	1	; 5
	lvdat	52,	1	; 5
	lvdat	64,	1	; 4
	lvdat	64,	1	; 4
	
	lvdat	96,	1	; 3
	lvdat	96,	1	; 3
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	
;------------------------------------------------ level#7 ;
	lvdat	128,	1	; 2
	lvdat	128,	1	; 2
	lvdat	160,	1
	lvdat	160,	1
	
	lvdat	192,	1
	lvdat	192,	1
	lvdat	224,	1
	lvdat	224,	1
	
;------------------------------------------------ level#8..10 ;
	lvdat	128,	1
	lvdat	128,	1
	lvdat	160,	1
	lvdat	160,	1
	
	lvdat	192,	1
	lvdat	192,	1
	lvdat	224,	1
	lvdat	254,	2
	
;------------------------------------------------ level#11.. ;
	lvdat	254,	1
	lvdat	254,	1
	lvdat	254,	1
	lvdat	254,	1
	
	lvdat	254,	1
	lvdat	254,	1
	lvdat	254,	1
	lvdat	254,	1
	
;------------------------------------------------ level#-1 ;
	lvdat	08,	1	; 32
	lvdat	08,	1	; 32
	lvdat	11,	1	; 24
	lvdat	11,	1	; 24
	
	lvdat	11,	1	; 24
	lvdat	16,	1	; 16
	lvdat	16,	1	; 16
	lvdat	16,	1	; 16
	
;------------------------------------------------ level#0 ;
	lvdat	11,	1	; 24
	lvdat	11,	1	; 24
	lvdat	11,	1	; 24
	lvdat	12,	1	; 22
	
	lvdat	12,	1	; 22
	lvdat	13,	1	; 20
	lvdat	16,	1	; 16
	lvdat	16,	1	; 16
	
;-------------------------------------------------------------------- ;
	endif

	if	europe_sw
;--------------------------------------------
;	シナリオモードのレベルデータ
;--------------------------------------------
tbl_leveldat0:
	lvdat	05,	8			; 00
	lvdat	05,	8			; 01
	lvdat	06,	8			; 02
	lvdat	06,	8			; 03
	lvdat	07,	8			; 04 : stage#1
	lvdat	10,	8			; 05 : stage#2
	lvdat	12,	8			; 06 : stage#3
	lvdat	14,	10			; 07 : stage#4
	lvdat	19,	10			; 08 : stage#5
	lvdat	38,	12			; 09 : stage#6
	lvdat	58,	12			; 10 : stage#7
	lvdat	77,	14			; 11 : stage#8
	lvdat	86,	14			; 12 : stage#9
	lvdat	96,	16			; 13 : stage#10
	lvdat	115,	16			; 14 : stage#11
	dc.w	154*$100,	$ffff		; 15 : stage#12,13
	dc.w	154*$100,	$ffff		; 16 : stage#14,15
	
	lvdat	154,	1			; 17 : stage#16
	lvdat	154,	1
	lvdat	154,	1
	lvdat	192,	1
	lvdat	230,	1
	lvdat	254,	1
	dc.w	254*$100,	$ffff		; 最速
	
;-------------------------------------------
;	２Ｐ対戦モードのレベルデータ
;-------------------------------------------
tbl_leveldat1:
;------------------------------------------------ level#1,2 ;
	lvdat	19,	8	; 16
	lvdat	26,	8	; 12
	lvdat	31,	8	; 10
	lvdat	38,	8	; 8
	lvdat	44,	8	; 7
	lvdat	58,	8	; 6
	lvdat	62,	8	; 5
	dc.w	77*$100,	$ffff	; 4
	
;------------------------------------------------ level#3,4 ;
	lvdat	38,	8	; 8
	lvdat	44,	8	; 7
	lvdat	58,	8	; 6
	lvdat	62,	8	; 5
	lvdat	77,	8	; 4
	lvdat	115,	8	; 3
	dc.w	153*$100,	$ffff	; 2
	
;------------------------------------------------ level#5 ;
	lvdat	38,	4	; 8
	lvdat	44,	4	; 7
	lvdat	58,	4	; 6
	lvdat	62,	4	; 5
	lvdat	77,	4	; 4
	lvdat	115,	4	; 3
	dc.w	153*$100,	$ffff	; 2
	
;---------------------------------------------
;	エンドレスモードのレベルデータ
;---------------------------------------------
tbl_leveldat2:
	
;------------------------------------------------ level#1 ;
	lvdat	19,	1	; 16
	lvdat	26,	1	; 12
	lvdat	38,	1	; 8
	lvdat	58,	1	; 6
	
	lvdat	62,	2	; 5
	lvdat	77,	2	; 4
	lvdat	115,	2	; 3
	lvdat	115,	2	; 2
	
;------------------------------------------------ level#2 ;
	lvdat	38,	1	; 8
	lvdat	38,	1	; 8
	lvdat	58,	1	; 6
	lvdat	58,	1	; 6
	
	lvdat	62,	1	; 5
	lvdat	62,	1	; 5
	lvdat	77,	1	; 4
	lvdat	77,	1	; 4
	
;------------------------------------------------ level#3 ;
	lvdat	77,	1	; 4
	lvdat	77,	1	; 4
	lvdat	115,	1	; 3
	lvdat	115,	1	; 3
	
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	
;------------------------------------------------ level#4 ;
	lvdat	58,	1	; 6
	lvdat	58,	1	; 6
	lvdat	62,	1	; 5
	lvdat	62,	1	; 5
	
	lvdat	77,	1	; 4
	lvdat	77,	1	; 4
	lvdat	115,	1	; 3
	lvdat	115,	1	; 3
	
;------------------------------------------------ level#5 ;
	lvdat	115,	1	; 3
	lvdat	115,	1	; 3
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	
;------------------------------------------------ level#6 ;
	lvdat	62,	1	; 5
	lvdat	62,	1	; 5
	lvdat	77,	1	; 4
	lvdat	77,	1	; 4
	
	lvdat	115,	1	; 3
	lvdat	115,	1	; 3
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	
;------------------------------------------------ level#7 ;
	lvdat	153,	1	; 2
	lvdat	153,	1	; 2
	lvdat	192,	1
	lvdat	192,	1
	
	lvdat	230,	1
	lvdat	230,	1
	lvdat	254,	1
	lvdat	254,	1
	
;------------------------------------------------ level#8..10 ;
	lvdat	153,	1
	lvdat	153,	1
	lvdat	192,	1
	lvdat	192,	1
	
	lvdat	230,	1
	lvdat	230,	1
	lvdat	254,	1
	lvdat	254,	2
	
;------------------------------------------------ level#11.. ;
	lvdat	254,	1
	lvdat	254,	1
	lvdat	254,	1
	lvdat	254,	1
	
	lvdat	254,	1
	lvdat	254,	1
	lvdat	254,	1
	lvdat	254,	1
	
;------------------------------------------------ level#-1 ;
	lvdat	10,	1	; 32
	lvdat	10,	1	; 32
	lvdat	13,	1	; 24
	lvdat	13,	1	; 24
	
	lvdat	13,	1	; 24
	lvdat	19,	1	; 16
	lvdat	19,	1	; 16
	lvdat	19,	1	; 16
	
;------------------------------------------------ level#0 ;
	lvdat	13,	1	; 24
	lvdat	13,	1	; 24
	lvdat	13,	1	; 24
	lvdat	14,	1	; 22
	
	lvdat	14,	1	; 22
	lvdat	15,	1	; 20
	lvdat	19,	1	; 16
	lvdat	19,	1	; 16
	
;-------------------------------------------------------------------- ;
	endif

;
;	【ＣＧ圧縮　テーブル】	かちぼし
;
cgstar:
	dc.w	$0011
	dc.b	$80
	dc.b	$04,$07,$16,$3A,$25,$17,$46,$37,$56,$38,$66,$36,$77,$7A
	dc.b	$83
	dc.b	$04,$0A,$17,$7B
	dc.b	$84
	dc.b	$03,$00,$15,$1A,$26,$3C
	dc.b	$89
	dc.b	$04,$06,$14,$09,$25,$18
	dc.b	$8A
	dc.b	$03,$02,$28,$F8,$48,$FA
	dc.b	$8B
	dc.b	$04,$08,$16,$3B
	dc.b	$8C
	dc.b	$05,$16
	dc.b	$8F
	dc.b	$03,$01,$15,$19,$28,$F9,$36,$39,$58,$FB
	dc.b	$FF

	dc.b	$DA,$36,$8E,$1A,$DC,$31,$DE,$4E,$F3,$0D,$F4,$D6,$79,$8F,$81,$EB
	dc.b	$D2,$D9,$6D,$0B,$88,$5C,$7F,$69,$9F,$32,$33,$79,$EC,$1B,$CA,$06
	dc.b	$EC,$8A,$6B,$A3,$8E,$95,$B0,$3A,$8C,$02,$F8,$E8,$17,$6F,$D8,$0E
	dc.b	$47,$2C,$08,$2E,$0B,$02,$0B,$82,$32,$0B,$8F,$9D,$17,$19,$F0,$B8
	dc.b	$CF,$9F,$EF,$D6,$7D,$46,$D1,$C3,$5B,$86,$3B,$C9,$DE,$6C,$DF,$4D
	dc.b	$4F,$31,$F1,$1B,$46,$D0,$B7,$6B,$2D,$D8,$C2,$BC,$98,$57,$9B,$37
	dc.b	$D3,$5A,$A6,$3E,$2D,$EB,$D2,$D9,$6D,$0B,$88,$5C,$7F,$69,$9C,$65
	dc.b	$86,$6F,$3D,$A8,$BC,$AB,$35,$D9,$19,$BA,$38,$E9,$5B,$F7,$3D,$46
	dc.b	$2F,$8D,$DB,$85,$53,$DF,$E6,$A1,$54,$AB,$09,$A6,$56,$6F,$29,$59
	dc.b	$81,$14,$AD,$20,$BD,$46,$01,$7C,$7B,$BB,$5D,$BA,$19,$1F,$EF,$05
	dc.b	$C6,$41,$05,$C6,$41,$05,$C1,$D1,$05,$C7,$DB,$82,$E0,$8E,$5C,$17
	dc.b	$19,$F5,$1B,$42,$DD,$AC,$B7,$63,$0A,$F2,$61,$5E,$6C,$DF,$4D,$EE
	dc.b	$63,$E2,$36,$8D,$A1,$6E,$D6,$5B,$B1,$85,$79,$30,$AF,$36,$6F,$A6
	dc.b	$B5,$4C,$7C,$05,$53,$DA,$ED,$54,$AB,$62,$99,$19,$D5,$23,$81,$4A
	dc.b	$DF,$B9,$7A,$8C,$5F,$1E,$EE,$D7,$6E,$95,$4F,$60,$C2,$A9,$40,$CD
	dc.b	$32,$B0,$3A,$A4,$58,$11,$48,$C8,$2F,$51,$80,$5F,$1E,$C1,$76,$BB
	dc.b	$38,$F9,$1C,$E8,$82,$E3,$E7,$45,$C7,$20,$B8,$2E,$08,$2E,$0B,$82
	dc.b	$0B,$8E,$47,$DF,$99,$75,$53,$D8,$30,$AA,$50,$33,$4C,$AC,$0E,$A9
	dc.b	$16,$F2,$91,$90,$5E,$A3,$00,$BE,$3D,$82,$ED,$76,$71,$F2,$39,$D1
	dc.b	$05,$C1,$D1,$05,$C7,$CE,$8B,$83,$A2,$0B,$83,$A2,$0B,$8E,$47,$DF
	dc.b	$99,$70
