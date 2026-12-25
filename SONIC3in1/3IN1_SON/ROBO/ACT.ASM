;=========================
;	ＡＣＴ処理
;=========================
	
europe_sw	equ	0		;USA=0	EUROPE=1		

	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	include	.\INC\graph.inc
	include	.\INC\kao.inc
	
	public	exercise_flg0
	public	tbl_color_sequence
	public	lp_retry,	get_next0
	public	check_puyo,	check_tomei,	brink_init,	brink
	public	kieru_init,	fall_init,	put_fall,	value_init
	
	public	game_init,	change_tomei
	public	face_init,	face_init0,	face_init1
	public	get_blockadr,	get_blockloc,	get_keydat,	get_keydat0
	public	get_puyoadr,	get_fieldnum
	public	next_stage
	public	tbl_face_col,	face_col_set
	public	set_color_sequence
	
	public	setloc_puyo,	check_coll,	check_coll_land
	public	nt_puyo_over
	public	move_puyox,	move_puyoy
	public	put_puyo,	puyo_init,	tomei_init,	next_init0
	
	extern	coin_init,	put_hint_init,	hint_font_init
	extern	set_item,	set_field_bonus
	extern	put_level_init,	put_puyonum
	extern	gameover,	over_endless0
	extern	put_wait_init
	extern	think_giveup,	check_think_giveup
	extern	tbl_palette
	extern	puyo_kar_init,	puyo_big_init
	extern	make_act,	make_sact
	extern	kill_act,	kill_act0,	kill_act1
	extern	act_for,	act_next,	chrmove,	pat_set
	extern	get_point,	put_point
	extern	get_score,	add_score,	put_score
	extern	set_tomeireq,	put_tomeireq,	put_tomeireq0,	set_level_bonus
	extern	set_level,	get_leveldat
	extern	ptbl_kar,	ptbl_kar_init0,	ptbl_kar_init1
	extern	check_field,	get_thinkdat
	extern	think,	operate,	put_think,	think_init
	extern	ptbl_puyo_kar0,	ptbl_puyo_big,	bitdev,	mapdevr_box
	extern	warning_init,	put_block_puyo,	set_game_bgm
	
fallstep	equ	00001000b	; ぷよ落下の dot設定
	ifz	europe_sw
brink_wait	equ	24		; 点滅時間
fall_wait	equ	24		; 消えてから落ちるまでの時間
	endif
	if	europe_sw
brink_wait	equ	20		; 点滅時間
fall_wait	equ	20		; 消えてから落ちるまでの時間
	endif
tomei_max	equ	6*5		; 透明ぷよの最大数
kar_speed	equ	128*$100	; carbancleの移動speed
land_max	equ	8		; 制限着地回数
tomei_clear	equ	0		; 透明ぷよ数をclearするよflag
	
_mx	set	128+15*8	; 顔の絵の左上	xpos
_my	set	128+12*8	;		ypos
_sax	set	15*8-4*8	; 顔の絵の左上	sa
_say	set	12*8+19*8	;		sa

;-------------------------------------
;	ぷよの着地
;	modifies)	only d0
;-------------------------------------
land_puyo:
	cmpi.b	#1,monster
	beq.s	?chk
	cmpi.b	#10,monster
	bne	sout_land
?chk:
	tst.b	player(a0)
	beq	sout_land
	
;------------------------------------------------ ぞう大魔王 ;
;	move.b	#_quake1,d0
	move.b	#$48,d0
	jsr	sout
	
	movem.l	a1,-(sp)
	lea	?act,a1
	bsr	make_act
	bcs	?nt
	
	move.w	#4*$100,dist(a1)
	move.l	#line_v+4*13,table_pc(a1)
	tst.b	player_flg
	beq	?nt
	move.l	#line_v+4*1,table_pc(a1)
?nt:
	movem.l	(sp)+,a1
	rts
	
;------------------------------------------------ ぞうの地震ACT ;
?act:
	move.b	angle(a0),d0
	move.w	dist(a0),d1
	movea.l	table_pc(a0),a1
	move.w	#6-1,d3
?lp:
	andi.b	#01111111b,d0
	bsr	sin
	swap	d2
	move.w	d2,(a1)+
	clr.w	(a1)+
	addi.b	#$48,d0
	dbra	d3,?lp
	
	addi.b	#40,angle(a0)
	subi.w	#4*$100/32,dist(a0)
	bcs	kill_act
	rts
	
;--------------------------------------
;	ぷよ着地音のリクエスト
;--------------------------------------
sout_land:
	move.b	#_land,d0
	cmpi.b	#12,monster	;satan ?
	bne	?nt
	move.b	#_land_sat,d0
?nt:
	jmp	sout
	
;------------------------------------
;	横移動音のリクエスト
;------------------------------------
sout_move:
	move.b	#_move,d0
	cmpi.b	#12,monster	; satan ?
	bne	?nt
	move.b	#_move_sat,d0
?nt:
	jmp	sout
	
;---------------------------------
;	回転音のリクエスト
;---------------------------------
sout_turn:
	move.b	#_turn,d0
	cmpi.b	#12,monster
	bne	?nt
	move.b	#_turn_sat,d0
?nt:
	jmp	sout
	
;------------------------------------------------
;	シナリオモードのゲームＢＧＭ設定
;------------------------------------------------
set_bgm:
	tst.b	gamemode	; game 中
	beq	?nt
	rts
?nt:
	tst.b	player(a0)
	beq	nt_set_bgm
	rts
	
nt_set_bgm:
;;	cmpi.b	#12,monster
;;	beq	set_game_bgm_
	
	cmpi.b	#bgm_warning,bgmbuf
	beq	?nt
	
;------------------------------------------------ 現在通常のBGM ;
	cmpi.w	#6*10,fieldflg+8
	bcc	?nt0
	rts
?nt0:
	move.b	#bgm_warning,d0
	move.b	d0,bgmbuf
;	jsr	clrsd
	jmp	bgmout
	
;------------------------------------------------ 現在危険なBGM ;
?nt:
	cmpi.w	#6*9,fieldflg+8
	bcs	set_game_bgm_
	rts
	
;-----------------------------------------------
;	シナリオモードのＢＧＭリクエスト
;-----------------------------------------------
set_game_bgm_:
	jmp	set_game_bgm

;-----------------------------------------------
;	対戦モードのぷよ落下シーケンス設定
;-----------------------------------------------
tbl_stage_color:
	dc.b	4,	4,	4,	5,	5,	5,	5,	5
	dc.b	5,	5,	5,	5,	5,	5,	5,	5
	
set_color_sequence:
	move.b	#4,d2
	cmpi.b	#1,gamemode
	beq	?nt0			; 1p vs.2p mode = 4色
	
	clr.w	d1
	move.b	stage,d1
	move.b	tbl_stage_color(pc,d1.w),d2
?nt0:
	move.w	#256-1,d1
	clr.w	d0
	lea	color_sequence+256*0,a1
	lea	tbl_color_sequence,a2
?lp:
	move.b	(a2,d0.w),(a1)+
	addq.b	#1,d0
	cmp.b	d2,d0
	bcs	?nt
	clr.b	d0
?nt:
	dbra	d1,?lp
	
	move.w	#256-1,d1
	lea	color_sequence+256*0,a1
	
lp_color_sequence:
	jsr	rnd
	andi.w	#$00ff,d0
	move.b	(a1,d0.w),d2
	move.b	(a1,d1.w),(a1,d0.w)
	move.b	d2,(a1,d1.w)
	dbra	d1,lp_color_sequence
	
	move.w	#256-1,d1
	lea	color_sequence+256*1,a2
?lp:
	move.b	(a1)+,(a2)+
	dbra	d1,?lp
	cmpi.b	#1,gamemode
	beq	nt_color_sequence		; 1p vs.2p mode
	rts
	
;------------------------------------------------ 1p vs.2p mode ;
nt_color_sequence:
	move.w	#256-8-1,d1
	clr.w	d0
	lea	color_sequence+256*1+8,a1
	lea	tbl_color_sequence,a2
?lp:
	move.b	(a2,d0.w),(a1)+
	addq.b	#1,d0
	cmpi.b	#5,d0
	bcs	?nt
	clr.b	d0
?nt:
	dbra	d1,?lp
	
	move.w	#256-8-1,d1
	lea	color_sequence+256*1+8,a1
?lp0:
	move.w	#256-8,d0
	jsr	rnd_max
	move.b	(a1,d0.w),d2
	move.b	(a1,d1.w),(a1,d0.w)
	move.b	d2,(a1,d1.w)
	dbra	d1,?lp0
	rts
	
tbl_color_sequence:
	dc.b	0,	1,	3,	4,	5,	6,	2
	
;-----------------------------------------
;	ぷよ落下の待ち時間を求める
;	output)	d0.w <- interval
;-----------------------------------------
get_interval:
	clr.w	d1
	move.b	level_h(a0),d1		; vs.computer=0
	cmpi.b	#4+1,d1
	bcs	?nt
	move.b	#4,d1
?nt:
	lsl.w	#1,d1
	move.w	?tbl(pc,d1.w),d0
	rts
	ifz	europe_sw
?tbl:
	dc.w	12,	8,	4,	2,	0
	endif
	
	if	europe_sw
?tbl:
	dc.w	10,	7,	3,	2,	0
	endif
	
;-----------------------------------------------
;	次のステージへ進む
;	output)	drvcmf <- 0 : next stage
;			  1 : ending
;-----------------------------------------------
next_stage:
	cmpi.b	#final_stage,stage
;	cmpi.b	#3,stage
	bcc	nt_next_stage
	
	addq.b	#1,stage
	clr.w	d0
	move.b	monster,d0
	lea	monsterflg,a1
	move.b	#$ff,(a1,d0.w)
	
	move.b	#0,drvcmf
	cmpi.b	#3,stage
	bne	?nt
	move.b	#2,drvcmf		; easy ending
?nt:
	rts
	
nt_next_stage:
	move.b	#1,drvcmf		; ending
	rts
	
;-----------------------------------------------
;	透明ぷよのパターンチェンジＡＣＴ
;-----------------------------------------------
change_tomei:
	lea	?act,a1
	bra	make_sact
	
?act:
	move.b	#$ff,chrnum(a0)
	move.l	#ptbl_tomei,table_pc(a0)
	bsr	act_next
	
	bsr	pat_set
	move.b	typenum(a0),d0
	cmp.b	chrnum(a0),d0
	bne	?nt
	rts
?nt:
	move.b	d0,chrnum(a0)
	move.w	#$8a00,d0
	move.b	chrnum(a0),d0
	swap	d0
	jmp	vdpcoms
	
ptbl_tomei:
	dc.w	00+$f3*$100
	dc.w	04+02*$100
	dc.w	05+04*$100
	dc.w	04+02*$100
	dc.w	$ff00
	dc.l	ptbl_tomei
	
;-------------------------------------
;	ゲーム制御ＡＣＴ初期化
;-------------------------------------
game_init:
	move.w	#ptn_a+15*2+22*128,scoreloc
	tst.b	player_flg
	beq	?nt1
	move.w	#ptn_a+17*2+24*128,scoreloc
?nt1:
	clr.w	gamecnt
	clr.w	gamemin
	clr.b	gameflg
	
	tst.b	gamemode
	bne	?nt
	
	clr.b	bgmbuf
	bsr	set_game_bgm_
	
;------------------------------------------------ v_scroll init. ;
?nt:
	bsr	clear_scroll
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	ori.b	#00000100b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+11
	
;------------------------------------------------ make game act ;
	lea	game,a1
	bsr	make_sact		; make player_1's act
	move.b	#$f1,actid(a1)
	move.b	#0,player(a1)
	move.b	#00000011b,chrstatus+1(a1)
	move.l	scoresv+0,score(a1)	; scoreの継承
	move.w	scoresv+4,puyonum(a1)
	movea.l	a1,a2
	
	lea	game,a1
	bsr	make_sact		; make player_2's act
	move.b	#$f2,actid(a1)
	move.b	#1,player(a1)
	move.b	#00000011b,chrstatus+1(a1)
	
	move.l	a1,table_sv(a2)
	move.l	a2,table_sv(a1)
	
	bsr	kar_init
	bsr	change_tomei
	jsr	think_init
	
	bsr	put_status_message
	
	cmpi.b	#2,gamemode
	bne	?nt0
	
	move.l	#$800f*$10000,d0
	jsr	vdpcoms
	bsr	put_block_puyo
?nt0:
	;bsr	warning_init
	rts
	
;----------------------------------------
;	ステータスのメッセージ表示
;----------------------------------------
put_status_message:
	move.l	#$8000*$10000,d0
	move.b	gamemode,d1
	andi.b	#00000011b,d1
	bne	?nt
	move.l	#($8000+6)*$10000,d0		; scenario mode
?nt:
	jmp	vdpcoms
	
;--------------------------------
;	ポーズフラグを設定
;--------------------------------
set_pauseflg:
	move.b	gamemode,d2
	btst	#2,d2
	bne	?nt
	
	clr.w	d0
	move.b	player(a0),d0
	lea	pauseflg0,a1
	move.b	#01111111b,(a1,d0.w)	; pause enable
?nt:
	rts
	
;--------------------------------
;	ゲーム制御ＡＣＴ
;--------------------------------
game:
	jsr	hint_font_init
	bsr	next_init
	move.b	exercise_flg,d0
	cmp.b	player(a0),d0
	beq	lp_retry
	
	btst	#1,gamemode
	beq	lp_retry
	
	;move.b	#7,d0
	bra	over_endless0
	
;------------------------------------------------ retry ;
lp_retry:
	clr.w	d0
	move.b	player(a0),d0
	lea	overflg,a1
	move.b	#$00,(a1,d0.w)
	
	bsr	value_init
	di
	;bsr	put_puyo		; endless mode では必要?
	ei
	
	clr.l	d0
	bsr	add_score
	clr.w	d1
	bsr	put_level_init
	bsr	put_puyonum
	
	bset	#0,chrstatus+1(a0)
	bsr	select_level_init	; level選択ＡＣＴ初期化
	bsr	act_next
	
	btst	#0,chrstatus+1(a0)
	beq	?nt
	rts
?nt:
	bsr	get_leveldat
	bsr	set_level_bonus
	move.w	#1,d1
	bsr	put_level_init
	bsr	act_next
	
	btst	#1,chrstatus+1(a0)
	beq	?nt0
	rts				; carbancle待ち
?nt0:
	bsr	set_pauseflg
	
	
	
	
	
	
	;bsr	check_puyo		; 撮影用
	;di
	;bsr	put_puyo		; endless mode では必要?
	;ei
	
	
	
	
;------------------------------------------------ main loop ;
lp_game:
	clr.b	rensacnt(a0)
	lea	rensaflg0,a1
	clr.w	d0
	move.b	player(a0),d0
	move.b	#$00,(a1,d0.w)		; 連鎖flagOFF
	
	bsr	tomei_init		; 透明ぷよの初期化
	bsr	put_tomeireq0		; 自分の透明ぷよ数表示
	bsr	act_next
	btst	#2,chrstatus+1(a0)
	beq	?nt
	rts
?nt:
	jsr	check_field
	jsr	set_item		; 1p mode level#0
	bsr	set_field_bonus
	bsr	set_bgm
	bsr	act_next
	
	move.b	#$00,thinkid
	jsr	get_thinkdat
	bsr	act_next
	
	move.b	#$ff,thinkid
	jsr	get_thinkdat
	bsr	act_next
	
	clr.w	d0
	move.b	player(a0),d0
	lea	operate_buf,a1
	clr.b	(a1,d0.w)
	
	jsr	think			; A.I.
	tst.b	switch+1
	beq	?nt2
	jsr	put_think
?nt2:
	bsr	act_next
	
	tst.b	switch+1
	beq	?nt1
	
	bsr	get_keydat
	btst	#_trig2,d0
	bne	?nt1
	rts
?nt1:
	bsr	puyo_init		; 落下するぷよの初期化
	bcs	gameover
	jsr	put_hint_init
	bsr	act_next
	
	addq.b	#1,operate_cnt(a0)
	move.b	chrstatus+1(a0),d0
	andi.b	#00000011b,d0
	beq	lp_game0
	
	btst	#3,chrstatus+1(a0)
	bne	?nt0
	rts
?nt0:					; 1点追加
	bclr	#3,chrstatus+1(a0)
	move.l	#1,d0
	bra	add_score
	
;------------------------------------------------ ;
lp_game0:
	bsr	act_next
	
	bsr	check_puyo
	move.w	d1,count_0(a0)
	bsr	act_next
	
	di
	bsr	put_puyo
	ei
	bsr	act_next
	
	tst.w	count_0(a0)
	bne	?nt
	
	bsr	get_interval
	bsr	act_for
	bsr	act_next
	
	tst.b	rensacnt(a0)
	beq	lp_game
	
	bsr	set_tomeireq
	bra	lp_game
	
;------------------------------------------------ 消える処理 ;
?nt:
	lea	rensaflg0,a1
	clr.w	d0
	move.b	player(a0),d0
	move.b	#$ff,(a1,d0.w)		; 連鎖flagON
	
	jsr	think_giveup
	bsr	check_tomei		; 透明ぷよの消滅判定
	bsr	act_next
	
	bsr	get_point		; 基本得点とbonus pointの計算
	bsr	put_point		; 基本得点とbonus pointの表示
	bsr	act_next
	
	bsr	brink_init
	move.w	#brink_wait,d0
	bsr	act_for
	bsr	brink
	bsr	act_next
	
	bsr	get_score		; 総合得点加算と透明ぷよのrequest
	bsr	kieru_init
	jsr	coin_init		; 必ずkieru_initと連続で呼ぶ
	
	move.w	#fall_wait,d0		; この時間内で透明ぷよ消滅の処理
	bsr	act_for
	bsr	act_next
	
	bsr	fall_init
	bset	#4,chrstatus+1(a0)
	bsr	act_next
	
	btst	#4,chrstatus+1(a0)
	beq	?nt1
	bra	put_fall
?nt1:
	bsr	put_score
	bsr	set_level		; level設定
	bsr	act_next
	
	addi.b	#1,rensacnt(a0)
	bcc	?nt0
	move.b	#$ff,rensacnt(a0)
?nt0:
	bra	lp_game0
	
;-----------------------------------------
;	シナリオモードのレベル設定
;-----------------------------------------
level_init:
	bclr	#0,chrstatus+1(a0)
	
	clr.w	d0
	move.b	stage,d0
	move.b	tbl_level_init(pc,d0.w),level_l(a0)
	;clr.b	level_h(a0)
	rts
	
tbl_level_init:
	dc.b	05+2		; スケルトン
	dc.b	07+2		; ナスグレイブ
	dc.b	09+2		; マミー
	
	dc.b	06+2		; ドラコケンタウロス
	dc.b	07+2		; すけとうだら
	dc.b	08+2		; スキヤポテス
	
	dc.b	09+2		; ハーピー
	dc.b	10+2		; さそりまん
	dc.b	11+2		; パノッティ
	dc.b	12+2		; ゾンビ
	dc.b	13+2		; ウイッチ
	
	dc.b	15+2		; ぞう大魔王
	dc.b	15+2		; シェゾ
	dc.b	16+2		; ミノタウロス
	dc.b	16+2		; ルルー
	dc.b	17+2		; サタン
	
	if	0
	dc.b	05+2		; スケルトン
	dc.b	07+2		; ナスグレイブ
	dc.b	09+2		; マミー
	
	dc.b	06+2		; ドラコケンタウロス
	dc.b	08+2		; すけとうだら
	dc.b	09+2		; スキヤポテス
	
	dc.b	10+2		; ハーピー
	dc.b	11+2		; さそりまん
	dc.b	12+2		; パノッティ
	dc.b	13+2		; ゾンビ
	dc.b	14+2		; ウイッチ
	
	dc.b	15+2		; ぞう大魔王
	dc.b	15+2		; シェゾ
	dc.b	16+2		; ミノタウロス
	dc.b	16+2		; ルルー
	dc.b	17+2		; サタン
	endif
	
;-------------------------------------
;	レベル選択ＡＣＴ初期化
;-------------------------------------
select_level_init:
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	beq	level_init
	
	lea	select_level,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.b	#$ff,chrstatus+1(a1)
	;move.b	#6,chrnum(a1)
	;move.b	#16,typenum(a1)
	
	move.b	player(a0),player(a1)
	move.l	a0,table_sv(a1)
	
	clr.w	d0
	move.b	player(a0),d0
	lsl.w	#2,d0
	move.w	?tbl+0(pc,d0.w),px_h(a1)
	move.w	?tbl+2(pc,d0.w),d2
	move.w	#5,count_0(a1)			; 最初はculeyを表示しない
	movea.l	a1,a2
	bra	curry_init
?tbl:
	dc.w	128+8*4,	128+8*8+20
	dc.w	128+8*32,	128+8*23+20
	
;-------------------------------
;	レベル選択ＡＣＴ
;-------------------------------
select_level:
	move.w	#$8000,d0
	move.b	player(a0),d0
	addq.b	#3,d0
	swap	d0
	clr.w	d0
	jsr	vdpcoms
	
	move.w	#7,count_1(a0)
	bsr	act_next
	
	move.w	#$83*$100,d0
	move.b	player(a0),d0
	swap	d0
	move.w	count_1(a0),d0
	jsr	vdpcoms
	subq.w	#1,count_1(a0)
	bcs	lp_select_level
	rts
	
lp_select_level:
	clr.w	d0
	move.b	player(a0),d0
	lsl.w	#1,d0
	lea	select_buf0,a1
	move.w	(a1,d0.w),count_0(a0)
	
	move.w	#128+8*8,py_h(a0)
	move.w	#$8800,d0
	move.b	player(a0),d0
	swap	d0
	move.w	#$8000,d0
	move.b	count_0+1(a0),d0
	jsr	vdpcoms
	;move.b	#10000000b,chrstatus(a0)
	
	move.b	#_window,d0
	jsr	sout
	bsr	act_next
	
	move.w	#64*6,count_1(a0)
	move.w	#128,d4
	move.w	#ptn_a+128*24+2*5,d5
	move.w	#10000101b*$100,d6
	tst.b	player(a0)
	beq	?nt0
	move.w	#ptn_a+128*24+2*29,d5
	move.w	#10100101b*$100,d6
?nt0:
	;jsr	put_wait_init
	bsr	act_next
	
	;subq.w	#1,count_1(a0)
	;beq	nt_select_level
	
	;eori.b	#10000000b,chrstatus(a0)
	bsr	get_keydat
	andi.b	#11110000b,d0
	bne	nt_select_level
	
	bsr	get_keydat
	btst	#_up,d0
	bne	?up
	btst	#_down,d0
	bne	?down
	rts
	
;------------------------------------------------ cursorの移動 ;
?up:
	move.w	#-1,d1
	tst.w	count_0(a0)
	beq	?nt1
	bra	?nt
?down:
	move.w	#1,d1
	cmpi.w	#4,count_0(a0)
	bcc	?nt1
	;bra	?nt
?nt:
	cmpi.b	#2,gamemode
	bne	?nt2
	asl.b	#1,d1			; 1p mode (3段階)
?nt2:
	move.w	#$8800,d0
	move.b	player(a0),d0
	swap	d0
	move.w	count_0(a0),d0
	jsr	vdpcoms
	
	add.w	d1,count_0(a0)
	
	move.w	#$8800,d0
	move.b	player(a0),d0
	swap	d0
	move.w	#$8000,d0
	move.b	count_0+1(a0),d0
	jsr	vdpcoms
	
	move.b	#_piko,d0
	jsr	sout
?nt1:
	rts
	
;------------------------------------------------ 決定 ;
nt_select_level:
	move.b	#_piro,d0
	jsr	sout
	clr.w	count_1(a0)		; kill put_wait act
	bsr	act_next
	
	move.w	#24,count_1(a0)
	bsr	act_next
	
	move.w	#$8800,d0
	move.b	player(a0),d0
	swap	d0
	move.w	count_0(a0),d0
	move.w	count_1(a0),d1
	andi.b	#00000010b,d1
	ror.w	#2,d1
	or.w	d1,d0
	jsr	vdpcoms
	
	subq.w	#1,count_1(a0)
	beq	?nt0
	rts
?nt0:
	movea.l	table_sv(a0),a1
	move.w	count_0(a0),d0
	move.b	d0,level_h(a1)
	clr.b	level_l(a1)
	
	clr.w	d0
	move.b	player(a0),d0
	lsl.w	#1,d0
	lea	select_buf0,a1
	move.w	count_0(a0),(a1,d0.w)
	
	clr.b	chrstatus+1(a0)
	bsr	act_next
	
	clr.w	count_0(a0)
	bsr	act_next
	
	move.w	#$83*$100,d0
	move.b	player(a0),d0
	swap	d0
	move.w	count_0(a0),d0
	jsr	vdpcoms
	addq.w	#1,count_0(a0)
	cmpi.w	#7+1,count_0(a0)
	bcc	?nt
	rts
?nt:
	bsr	act_next
	move.w	#$83*$100,d0
	move.b	player(a0),d0
	swap	d0
	move.b	#$ff,d0
	jsr	vdpcoms				; delete window
	
	move.w	#$8000,d0
	move.b	player(a0),d0
	addq.b	#3,d0
	swap	d0
	move.w	#$ff00,d0
	jsr	vdpcoms
	
	movea.l	table_sv(a0),a1
	bclr	#0,chrstatus+1(a1)
	bra	kill_act
	
;--------------------------------------------------------
;	カレーのＡＣＴ初期化
;	input)	d2.w <- position_x
;		a2 <- level select act work address
;--------------------------------------------------------
curry_init:
	move.w	#128+8*7,d1		; 1p
	btst	#1,gamemode
	bne	lp_curry_init
	move.w	#128+8*6,d1		; battle
	
lp_curry_init:
	lea	curry,a1
	bsr	make_act
	bcs	nt_curry_init
	
	move.b	player(a0),player(a1)		; 1p or 2p
	move.l	a2,table_sv(a1)
	move.b	#00000000b,chrstatus(a1)
	move.b	#48,chrnum(a1)
	clr.w	d0
	tst.b	player(a1)		; 1p ?
	beq.s	?1p
	move.b	#5,d0
?1p:
	move.b	d0,typenum(a1)
;	move.w	d2,table_pc+0(a1)		; base_x
	move.w	d2,px_h(a1)		; base_x
	move.w	d1,table_pc+2(a1)		; base_y
	move.w	d1,py_h(a1)
	move.b	#10000000b,angle(a1)
	move.l	a0,-(sp)			; push
	move.l	a1,a0
	clr.w	d0
	bsr	curry_set
	move.l	(sp)+,a0			; pop
	movea.l	a1,a3
	
	lea	curryfont,a1
	bsr	make_act
	bcs	nt_curry_init
	
	move.l	a2,table_sv(a1)			; level select act address
	move.l	a3,table_pc(a1)			; curry act address
	move.b	#00000000b,chrstatus(a1)
	move.b	#33,chrnum(a1)
	move.b	#0,typenum(a1)
	move.w	px_h(a3),d2
	addi.w	#16,d2
	move.w	d2,px_h(a1)
	move.w	d1,py_h(a1)
	addi.w	#32,py_h(a1)
nt_curry_init:
	rts

;------------------------------
;	キャラジェネのセット
;		d0.w	; number
;		a0.l	; address
;------------------------------
curry_set:
	movem.l	d0/a0,-(sp)
	lsl.w	#2,d0			; d0 *4
	tst.b	player(a0)		; 1p ?
	bne.s	?2p
	lea	palbuf+32*3+2*4,a3
	bra.s	?set_col
?2p:
	lea	palbuf+32*3+2*9,a3
?set_col:
	move.l	(sp)+,d0	; pop d0
	mulu	#2*5,d0
	lea	curry_col,a0
	adda.w	d0,a0		; color top address
	moveq	#5-1,d1
?lp:
	move.w	(a0)+,(a3)+	; set color
	dbra	d1,?lp
	move.l	(sp)+,a0	; pop a0
	rts
curry_col:
	dc.w	$006,$02a,$24c,$48e,$666
	dc.w	$404,$a46,$c8a,$046,$0ac
	dc.w	$040,$282,$4a6,$046,$0ac
	dc.w	$004,$048,$48c,$8ce,$0ce
	dc.w	$624,$a48,$e8a,$64e,$2ce
	
;------------------------------
;	カレーのＡＣＴ
;------------------------------
curry:
	move.w	#16,d0
	bsr	act_for
	bsr	act_next
	move.b	#10000000b,chrstatus(a0)
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)		; curry end ?
	beq	kill_act
	
	clr.w	d0
	move.b	count_0+1(a1),d0	; new pattern
	cmp.b	count_1(a0),d0		; 変更があったか
	beq.w	?nt			; no
	move.b	d0,count_1(a0)
	move.b	d0,typenum(a0)
	tst.b	player(a0)		; 1p ?
	beq.s	?1p
	add.b	#5,typenum(a0)
?1p:
	move.w	d0,d1
	moveq	#20,d2
	btst	#1,gamemode
	bne	?nt0
	moveq	#24,d2			; battle
?nt0:
	mulu	d2,d1
	add.w	table_pc+2(a0),d1
	move.w	d1,py_h(a0)
	bsr	curry_set
	move.b	#3,d0
	lea	palbuf+32*3,a2
	jsr	restore
?nt:
	rts

;--------------------------------------
;	カレーフォントのＡＣＴ
;--------------------------------------
curryfont:
	move.w	#16,d0
	bsr	act_for
	bsr	act_next
	move.b	#10000000b,chrstatus(a0)
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act
	
	movea.l	table_pc(a0),a1
	clr.w	d0
	move.b	count_1(a1),d0	; number
	move.b	d0,typenum(a0)	; new type
	moveq	#20,d2
	btst	#1,gamemode
	bne	?nt0
	moveq	#24,d2			; battle
?nt0:
	mulu	d2,d0
	add.w	table_pc+2(a1),d0
	move.w	d0,py_h(a0)
	addi.w	#32,py_h(a0)	
?nt:
	rts
	
;----------------------------------------------
;	出現するぷよの色を取り出す
;	output)	d0.b <- puyo color#0
;		d1.b <- puyo color#1
;----------------------------------------------
get_next:
	movea.l	table_pc(a0),a1		; a1 <- next act work address
	move.b	nextclr0+0(a1),d0
	move.b	nextclr0+1(a1),d1
	
	movem.l	d0-d1,-(sp)
	move.w	nextclr1(a1),nextclr0(a1)
	move.w	nextclr2(a1),nextclr1(a1)
	bsr	get_next0
	move.b	d0,nextclr2+0(a1)
	move.b	d1,nextclr2+1(a1)
	movem.l	(sp)+,d0-d1
	
	addq.w	#1,nextcnt(a1)
	rts
	
;---------------------------------------------
;	出現するぷよの色を求める
;	output)	d0.b <- puyo color#0
;		d1.b <- puyo color#1
;---------------------------------------------
get_next0:
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	beq	get_next_scenario
	cmpi.b	#00000001b,d0
	beq	get_next_battle
	
;------------------------------------------------ 1p or mission mode ;
	clr.w	d1
	move.b	level_h(a0),d1
	cmpi.b	#4+1,d1
	bcs	?nt
	move.b	#4,d1
?nt:
	clr.w	d0
	move.b	?tbl(pc,d1.w),d0
	
	movem.l	d2,-(sp)
	move.w	d0,d1			; d1.w <- puyo color
	jsr	rnd_max
	move.b	?tbl0(pc,d0.w),d2
	move.b	d2,d0
	
	exg	d0,d1
	jsr	rnd_max
	move.b	?tbl0(pc,d0.w),d2
	move.b	d2,d0
	movem.l	(sp)+,d2
	
	cmpi.b	#2,gamemode
	beq	nt_get_next0
	rts
?tbl:
	dc.b	4,	5,	5,	5,	5
?tbl0:
	dc.b	0,	1,	3,	4,	5,	2
	
;------------------------------------------------ 特殊ぷよ ;
nt_get_next0:
	movem.l	d2,-(sp)
	move.w	nextptr(a1),d2
	cmp.w	nextcnt(a1),d2
	bcc	?nt
	
	clr.w	nextcnt(a1)
	addi.w	#12,nextptr(a1)
	bcc	?nt0
	move.w	#$ffff,nextptr(a1)
?nt0:
	move.b	nextflg(a1),d0
	;move.b	#1,d0
	addi.b	#25,d0
	move.b	d0,d1
?nt:
	movem.l	(sp)+,d2
	rts
	
;------------------------------------------------ CPU対戦mode ;
get_next_scenario:
	movem.l	d2/a2,-(sp)
	clr.w	d2
	move.b	nextptr(a1),d2
	lea	color_sequence+256*0,a2
	tst.b	player(a0)
	beq	?nt
	lea	color_sequence+256*1,a2
?nt:
	move.b	0(a2,d2.w),d0
	move.b	1(a2,d2.w),d1
	addq.b	#2,nextptr(a1)
	movem.l	(sp)+,d2/a2
	rts
	
;------------------------------------------------ 2P対戦mode ;
get_next_battle:
	movem.l	d2/a2,-(sp)
	clr.w	d2
	move.b	nextptr(a1),d2
	lea	color_sequence+256*0,a2		; 4色
	tst.b	level_h(a0)
	beq	?nt
	lea	color_sequence+256*1,a2		; 5色
?nt:
	move.b	0(a2,d2.w),d0
	move.b	1(a2,d2.w),d1
	addq.b	#2,nextptr(a1)
	movem.l	(sp)+,d2/a2
	rts
	
;------------------------------------
;	ＮＥＸＴ表示の初期化
;------------------------------------
next_init:
	clr.w	d3
	clr.w	d4
	
next_init0:			; explain
	lea	next,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a1,table_pc(a0)
	cmpi.b	#2,gamemode
	bne	?nt1
	move.w	#$ffff,nextptr(a1)
?nt1:
	move.b	gamemode,d0
	or.b	player(a0),d0
	cmpi.b	#00000101b,d0
	bne	?nt0
	;move.b	#128,nextptr(a1)	; play demoのplayer#0
?nt0:
	move.w	#4,d2
	
	movem.l	d3-d4,-(sp)
lp_next_init:
	bsr	get_next0
	move.b	d0,nextclr0+0(a1,d2.w)
	move.b	d1,nextclr0+1(a1,d2.w)
	subq.w	#2,d2
	bcc	lp_next_init
	movea.l	a1,a2
	movem.l	(sp)+,d3-d4
	
	clr.w	d0
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	lsl.b	#1,d0
	or.b	player(a0),d0
	move.b	player_flg,d1
	eor.b	d1,d0
	lsl.b	#2,d0
	move.w	tbl_next_init+0(pc,d0.w),d1
	move.w	tbl_next_init+2(pc,d0.w),d2
	add.w	d3,d1
	add.w	d4,d2
	
	lea	next0,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a2,table_sv(a1)
	move.b	#10000000b,chrstatus+0(a1)
	;move.b	#0,chrstatus+1(a1)
	move.w	d1,px_h(a1)
	move.w	d2,py_h(a1)
	subi.w	#16,d2
	move.b	#$ff,angle(a1)		; chrnum save
	
	lea	next0,a1
	bsr	make_sact
	bcc	?nt0
	rts
?nt0:
	move.l	a2,table_sv(a1)
	move.b	#10000000b,chrstatus+0(a1)
	move.b	#1,chrstatus+1(a1)
	move.w	d1,px_h(a1)
	move.w	d2,py_h(a1)
	move.b	#$ff,angle(a1)		; chrnum save
	rts
	
;------------------------------------------------ next act (dummy) ;
next:
	rts
	
tbl_next_init:
	dc.w	128+8*17,	128+8*9-2	; scenario mode_a
	dc.w	128+8*23,	128+8*9-2	; scenario mode_b
	
	dc.w	128+8*17,	128+8*9-2	; battle   mode_a
	dc.w	128+8*23,	128+8*9-2	; battle   mode_b
	
	dc.w	128+8*17,	128+8*9-2	; endless  mode_a
	dc.w	128+8*23,	128+8*9-2	; endless  mode_b
	
	dc.w	128+8*17,	128+8*9-2	; mission  mode_a
	dc.w	128+8*23,	128+8*9-2	; mission  mode_b
	
;------------------------------
;	ＮＥＸＴ表示ぷよ
;------------------------------
next0:
	movea.l	table_sv(a0),a1
	clr.w	d1
	move.b	chrstatus+1(a0),d1
	move.b	nextclr0+0(a1,d1.w),d0
	move.b	d0,chrnum(a0)
	cmp.b	angle(a0),d0
	beq	?nt
	
	move.b	d0,angle(a0)
	clr.w	change_timer(a0)
	bsr	get_nextptbl
	
;------------------------------------------------ ;
?nt:
	move.b	#10000000b,chrstatus(a0)
	tst.b	chrstatus+1(a0)
	beq	?nt0
	cmpi.b	#25,chrnum(a0)
	bcs	?nt0
	move.b	#00000000b,chrstatus(a0)
?nt0:
	bra	pat_set
	
;-------------------------------------------------------------
;	ＮＥＸＴぷよのパターンチェンジテーブルを求める
;-------------------------------------------------------------
get_nextptbl:
	move.l	#?ptbl0,table_pc(a0)		; 通常ぷよ
	cmpi.b	#25,chrnum(a0)
	beq	?nt
	bcc	?nt0
	rts
?nt:
	move.l	#ptbl_puyo_kar0,table_pc(a0)	; curbancleぷよ
	rts
?nt0:
	move.l	#?ptbl2,table_pc(a0)		; 巨大ぷよ
	rts
	
?ptbl0:
	dc.w	0+$f0*$100
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	3+2*$100
	dc.w	0+0*$100
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	3+2*$100
	dc.w	$ff00
	dc.l	?ptbl0
	
?ptbl1:
	dc.w	0+4*$100
	dc.w	1+5*$100
	dc.w	0+4*$100
	dc.w	2+5*$100
	dc.w	$ff00
	dc.l	?ptbl1
	
?ptbl2:
	dc.w	0+$f0*$100
	dc.w	1+1*$100
	dc.w	0+0*$100
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	1+1*$100
	dc.w	0+0*$100
	dc.w	2+1*$100
	dc.w	$ff00
	dc.l	?ptbl2
	
;-------------------------------
;	透明ぷよの初期化
;-------------------------------
tomei_init:
	tst.w	tomeireq(a0)
	bne	nt_tomei_init
	rts
	
;------------------------------------------------ ;
nt_tomei_init:
	bsr	get_blockadr
	adda.l	#12*1,a2
	lea	tomeibuf,a3
	
	bsr	set_tomeibuf0
	bsr	set_tomeibuf1
	bsr	set_tomeibuf2		; d7.w <- 実際に落とした数
	sub.w	d7,tomeireq(a0)
	
	if	tomei_clear
	clr.w	tomeireq(a0)
	endif
;------------------------------------------------ 親ACT作成 ;
	lea	tomei1,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.b	actid(a0),actid(a1)
	move.b	#1,scy(a1)
	move.l	a0,table_sv(a1)
	movea.l	a1,a2
	move.b	player(a0),player(a1)
	bset	#2,chrstatus+1(a0)
	
;------------------------------------------------ ;
	move.w	#2,d0
	tst.b	gamemode
	bne	?nt0
	cmpi.b	#3,dipsw_rank0
	bcc	?nt0
	move.b	dipsw_rank0,d0
?nt0:
	lsl.w	#1,d0
	move.w	tbl_tomei_speed(pc,d0.w),d3
	
	move.w	#6-1,d2			; counter
	bsr	get_blockloc		; d0.w <- base_x , d1.w <- base_y
	
lp_tomei_init:
	tst.b	12(a3,d2.w)
	beq	?nt
	bsr	tomei_init0
?nt:
	dbra	d2,lp_tomei_init
	rts
;------------------------------------------------ 初速度table ;
tbl_tomei_speed:
	dc.w	3,	2,	0
	
;------------------------------------------------ ;
tomei_init0:
	lea	tomei,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.b	actid(a0),actid(a1)
	move.b	player(a0),player(a1)
	move.b	#10000101b,chrstatus+0(a1)
	;move.b	#00000000b,chrstatus+1(a1)
	move.b	#6,chrnum(a1)
	move.b	12(a3,d2.w),d4
	addi.b	#20-1,d4
	move.b	d4,typenum(a1)
	
	move.l	a2,table_sv(a1)
	addq.w	#1,count_0(a2)
	addq.b	#1,scy(a2)
	
	jsr	check_think_giveup
	move.w	d2,d4			; block_x
	move.w	d4,block_x(a1)
	lsl.w	#4,d4
	add.w	d0,d4
	addi.w	#8,d4
	move.w	d4,px_h(a1)
	
	move.w	#1,block_y(a1)
	move.w	#1-2,d4
	lsl.w	#4,d4
	add.w	d1,d4
	addi.w	#8,d4
	move.w	d4,py_h(a1)
	subi.w	#15,d4
	move.w	d4,ofset_y(a1)
	
	move.w	d2,d4
	lsl.w	#1,d4
	move.w	tbl_tomei_init(pc,d4.w),d5
	move.w	d5,ofset_x(a1)
	move.w	d3,dy_h(a1)			; 初速度y
	rts
	
	ifz	europe_sw
tbl_tomei_init:
	dc.w	36*$100,	38*$100,	32*$100
	dc.w	42*$100,	34*$100,	40*$100
	endif
	
	if	europe_sw
tbl_tomei_init:
	dc.w	43*$100,	46*$100,	38*$100
	dc.w	50*$100,	40*$100,	48*$100
	endif
	
;-------------------------------------------
;	透明ぷよのシーケンスを求める
;-------------------------------------------
set_tomeibuf0:
	move.w	#6-1,d0
?lp:
	move.b	d0,(a3,d0.w)
	dbra	d0,?lp
	
	move.w	#6-1,d1
?lp0:
	move.w	#6,d0
	jsr	rnd_max
	move.b	(a3,d0.w),d2
	move.b	(a3,d1.w),(a3,d0.w)
	move.b	d2,(a3,d1.w)
	dbra	d1,?lp0
	rts
	
;---------------------------------------
;	各ラインの空白数を求める
;---------------------------------------
set_tomeibuf1:
	move.w	#6-1,d0
?lp0:
	clr.b	d1			; 空白数counter
	move.w	d0,d2
	lsl.w	#1,d2
	move.w	#13-1,d3
?lp:
	tst.b	(a2,d2.w)
	bne	?nt
	
	addq.b	#1,d1
?nt:
	addi.w	#12,d2
	dbra	d3,?lp
	
	move.b	d1,6(a3,d0.w)
	dbra	d0,?lp0
	rts
	
;-----------------------------------------------------
;	各ラインに降らせる透明ぷよの数を求める
;	output)	d7.w <- 実際に落とした数
;-----------------------------------------------------
set_tomeibuf2:
	move.w	#6-1,d0
?lp0:
	clr.b	12(a3,d0.w)
	dbra	d0,?lp0
	
;------------------------------------------------ ;
	move.w	tomeireq(a0),d0
	cmpi.w	#tomei_max+1,d0
	bcs	?nt1
	move.w	#tomei_max,d0
?nt1:
	subq.w	#1,d0			; counter
	clr.w	d1			; pointer
	clr.w	d7
?lp:
	clr.w	d2
	move.b	(a3,d1.w),d2
	move.b	12(a3,d2.w),d3
	cmp.b	06(a3,d2.w),d3
	bcc	?nt
	addq.b	#1,12(a3,d2.w)
	addq.w	#1,d7
?nt:
	addq.b	#1,d1
	cmpi.b	#6,d1
	bcs	?nt0
	clr.b	d1
?nt0:
	dbra	d0,?lp
	rts
	
;-------------------------------
;	透明ぷよのＡＣＴ
;-------------------------------
tomei:
	bsr	fall
	bcs	?nt
	rts
?nt:
	clr.w	d0
	move.b	typenum(a0),d0
	subi.w	#20,d0
?lp:
	movem.l	d0,-(sp)
	bsr	set_puyo
	movem.l	(sp)+,d0
	subq.w	#1,block_y(a0)
	dbra	d0,?lp
	
	movea.l	table_sv(a0),a1
	subi.w	#1,count_0(a1)
	move.b	typenum(a0),typenum(a1)		; <ｰ 効果音のrequestのため
	bra	kill_shadow_tomei
	
;--------------------------------
;	透明ぷよの親ＡＣＴ
;--------------------------------
tomei1:
	move.w	count_0(a0),count_1(a0)	; count_1(a0) <- tomei puyo number
	bsr	get_blockadr
	andi.w	#$007f,d0		; d0.w <- scroll data offset address
	move.w	d0,count_3(a0)
	;move.b	#0,angle(a0)
	bsr	act_next
	
;------------------------------------------------ ;
	move.w	count_0(a0),d0
	cmp.w	count_1(a0),d0
	beq	nt_tomei1
	
	move.w	d0,count_1(a0)
	move.w	scy(a0),dist(a0)
	
	btst	#0,chrstatus+1(a0)
	bne	nt_tomei1
	
;	clr.b	d0
;	move.b	player(a0),d0
;	eori.b	#00000001b,d0
;	cmpi.b	#20,typenum(a0)		; <- 透明ぷよの数+20
;	bne	?nt
;	cmpi.b	#12,monster
;	beq	?nt
;	subq.b	#2,d0			; 小さい音
;?nt:
;	addi.b	#_quake1,d0
;	addi.b	#$8a,d0
	move.b	#vc_yohoho,d0
	jsr	sout
	bset	#0,chrstatus+1(a0)
	
nt_tomei1:
	move.b	angle(a0),d0
	move.w	dist(a0),d1
	move.w	count_3(a0),d3		; pointer
	move.w	#6-1,d4			; counter
	lea	line_v,a2
	
?lp:
	andi.b	#$7f,d0
	jsr	sin
	swap	d2
	move.w	d2,(a2,d3.w)
	addi.b	#$100/8,d0
	addi.w	#4,d3
	dbra	d4,?lp
	
	addi.b	#24,angle(a0)
	tst.w	dist(a0)
	beq	?nt
	
	subi.w	#64,dist(a0)
	rts
?nt:
	tst.w	count_0(a0)
	beq	?nt0
	rts
?nt0:
	movea.l	table_sv(a0),a1
	bclr	#2,chrstatus+1(a1)
	bra	kill_act
	
;-------------------------------------------------------
;	ぷよを落下させる
;	input)	block_x,y(a0) <- block location
;		px,py(a0) <- location
;		ofset_x(a0) <- second function_y
;		ofset_y(a0) <- location_y-15
;	output)	cy <- 1 : end of "fall"
;-------------------------------------------------------
fall:
	move.l	py_h(a0),d0
	move.l	dy_h(a0),d1
	add.l	d0,d1		; d1.l <- new py
	
	move.l	d0,d2
	swap	d2
	move.l	d1,d3
	swap	d3
	sub.w	ofset_y(a0),d2
	sub.w	ofset_y(a0),d3
	eor.l	d2,d3
	btst	#4,d3
	beq	nt_fall
	
	move.b	#2,d0
	bsr	check_coll
	btst	#0,d0
	beq	?nt
	
	swap	d1
	andi.b	#11111000b,d1
	move.w	d1,py_h(a0)
	stc
	rts
?nt:
	addq.w	#1,block_y(a0)
	
nt_fall:
	move.l	d1,py_h(a0)
	
	clr.l	d0
	move.w	ofset_x(a0),d0		; 加速度
	move.l	dy_h(a0),d1		; 速度
	
	add.l	d0,d1
	cmpi.l	#8*$10000,d1
	bcs	?nt
	move.l	#8*$10000,d1
?nt:
	move.l	d1,dy_h(a0)
	clc
	rts
	
;-----------------------------------------------
;	消えるぷよが点滅するＡＣＴ初期化
;-----------------------------------------------
brink_init:
	bsr	get_blockadr		; a2 <- block data address
	
	movea.l	a2,a3
	adda.l	#12*14+12*12,a3		; a3 <- check buffer address
	
	move.w	#6*14-1,d0
?lp:
	move.w	(a2)+,(a3)+
	dbra	d0,?lp
	rts
	
;-----------------------------------------
;	消えるぷよが点滅するＡＣＴ
;-----------------------------------------
brink:
	bsr	get_blockadr
	adda.l	#12*2,a2		; a2 <- block data address
	
	movea.l	a2,a3
	adda.l	#12*12,a3		; a3 <- block buffer address
	
	movea.l	a3,a4
	adda.l	#12*12+12*2,a4		; a4 <- check buffer address + 12*2
	
	clr.w	d0			; counter
	move.b	count_act+1(a0),d1
	andi.b	#00000001b,d1
	eori.b	#00000001b,d1
	clr.b	d2
	sub.b	d1,d2			; d2 <- 00000000b or 11111111b
	
lp_brink:
	move.b	(a3,d0.w),d1
	bmi	nt_brink
	
	move.b	(a4,d0.w),d3
	and.b	d2,d3
	move.b	d3,(a2,d0.w)
	
nt_brink:
	addq.w	#2,d0
	cmpi.w	#12*12,d0
	bcs	lp_brink
	
	di
	bsr	put_puyo
	ei
	rts
	
;-------------------------------------
;	消えるぷよＡＣＴ初期化
;-------------------------------------
kieru_init:
	bsr	get_blockadr
	bsr	get_blockloc
	addi.w	#8,d0
	move.w	d0,d2			; d2.w <- location_x
	
	addi.w	#8,d1
	move.w	d1,d3			; d3.w <- location_y
	
	adda.l	#12*2,a2		; a2 <- block data address
	
	movea.l	a2,a3
	adda.l	#12*12,a3		; a3 <- block buffer address
	
	movea.l	a3,a4
	adda.l	#12*12+12*2,a4		; a4 <- check buffer address + 12*2
	
	clr.w	d4			; counter
	clr.b	d5			; pointer (location_x)
	clr.w	d6			; count_act initialize value
	
lp_kieru_init:
	move.b	(a3,d4.w),d7
	bmi	nt_kieru_init
	
	btst	#6,d7
	beq	?nt
	
	bsr	kieru_init_tomei
	bra	nt_kieru_init
?nt:
	bsr	kieru_init_normal
	;bra	nt_kieru_init
	
nt_kieru_init:
	addi.w	#16,d2
	addq.b	#1,d5
	cmpi.b	#6,d5
	bcs	?nt
	
	clr.b	d5
	move.w	d0,d2
	addi.w	#16,d3
?nt:
	addq.w	#2,d4
	cmpi.w	#12*12,d4
	bcs	lp_kieru_init
	
;------------------------------------------------ voice out ;
	bra.b	nt_kieru_init0



	btst	#1,gamemode
	bne	nt_kieru_init0
	clr.w	d1
	
	cmpi.b	#1,rensacnt(a0)
	bne	nt_kieru_init0
	
	move.b	#$80+vc_fire,d0
	tst.b	player(a0)
	beq	?nt2
	move.b	#$80+vc_yattana,d0
?nt2:
	jmp	voiceout
	
;------------------------------------------------ sound out ;
nt_kieru_init0:
	clr.w	d1
	move.b	rensacnt(a0),d1
	cmpi.b	#7,d1
	bcs	?nt
	move.b	#6,d1
?nt:
	move.b	tbl_kieru_sound(pc,d1.w),d0
;	cmpi.b	#12,monster
;	bne	?nt0
;	move.b	#_kieru_sat,d0		; サタン
?nt0:
	jmp	sout
	
tbl_kieru_sound:
	dc.b	_kieru0,	_kieru1,	_kieru2,	_kieru3
	dc.b	_kieru4,	_kieru5,	_kieru6
	
;-----------------------------------
;	消える通常ぷよ初期化
;-----------------------------------
kieru_init_normal:
	lea	kieru,a1
	bsr	make_act
	bcc	?nt
	rts
?nt:
	move.b	actid(a0),actid(a1)
	move.b	player(a0),player(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	#8,typenum(a1)
	move.w	d2,px_h(a1)
	move.w	d3,py_h(a1)
	move.w	d2,coin_loc+0
	move.w	d3,coin_loc+2
	move.l	#ptbl_kieru,table_pc(a1)
	
	move.w	d6,count_act(a1)
	addq.w	#4,d6
	andi.w	#$0f,d6
	
	move.b	(a4,d4.w),d7
	lsr.b	#4,d7
	andi.b	#00000111b,d7
	move.b	d7,chrnum(a1)
	rts
	
;-----------------------------------
;	消える透明ぷよ初期化
;-----------------------------------
kieru_init_tomei:
	lea	kieru_tomei,a1
	bsr	make_act
	bcc	?nt
	rts
?nt:
	move.b	actid(a0),actid(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	#6,chrnum(a1)
	;move.b	#0,typenum(a1)
	move.w	d2,px_h(a1)
	move.w	d3,py_h(a1)
	move.l	#ptbl_kieru_tomei,table_pc(a1)
	rts
	
;---------------------------------
;	消える通常ぷよＡＣＴ
;---------------------------------
kieru:
	bsr	act_next
	
	bsr	kieru0_init
	bsr	act_next
	
	bsr	pat_set
	bcs	kill_act
	rts
	
ptbl_kieru:
	dc.w	8+8*$100
	dc.w	4+1*$100
	dc.w	5+1*$100
	dc.w	6+1*$100
	dc.w	$fe00
	
;--------------------------------------
;	破裂するぷよＡＣＴ初期化
;--------------------------------------
kieru0_init:
	move.b	gamemode,d2
	andi.b	#00000011b,d2
	bne	kieru0_normal
	
	tst.b	player(a0)
	beq	kieru0_normal
	
	clr.w	d0
	move.b	monster,d0
	lsl.b	#2,d0
	movea.l	?tbl(pc,d0.w),a1
	jmp	(a1)
?tbl:
	dc.l	kieru0_normal,	kieru0_normal,	kieru0_normal,	kieru0_normal
	dc.l	kieru0_normal,	kieru0_normal,	kieru0_normal,	kieru0_normal
;	dc.l	kieru0_normal,	kieru0_wit,	kieru0_normal,	kieru0_hap
	dc.l	kieru0_normal,	kieru0_normal,	kieru0_normal,	kieru0_normal
	dc.l	kieru0_normal,	kieru0_normal,	kieru0_normal,	kieru0_normal
	
;------------------------------------------------
;	破裂するぷよＡＣＴ初期化(ハーピー)
;------------------------------------------------
kieru0_hap:
	lea	?act,a1
	bsr	make_act
	bcs.b	?nt
	
	move.b	actid(a0),actid(a1)
	move.b	#16,chrnum(a1)
	bsr	rnd
	andi.b	#00000011b,d0
	addi.b	#15,d0
	move.b	d0,typenum(a1)
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	#20*$100,sdy(a1)
	move.w	#-2,dy_h(a1)
	move.w	#$ffff,scy(a1)
	move.w	#32,count_0(a1)
?nt:
	rts
	
;-----------------------------------------
;	破裂するぷよＡＣＴ(ハーピー)
;-----------------------------------------
?act:
	move.w	#4,d0
	bsr	act_for
	bsr	act_next
	
	move.b	#10000101b,chrstatus(a0)
	bsr	chrmove
	subq.w	#1,count_0(a0)
	beq	?nt0
	rts
?nt0:
	jmp	kill_act
	
;------------------------------------------------
;	破裂するぷよＡＣＴ初期化(ウイッチ)
;------------------------------------------------
kieru0_wit:
	move.b	#$20,d0
	move.w	#1*$100+$80,d1
	move.w	#4-1,d3			; counter
?lp:
	lea	?act,a1
	bsr	make_act
	bcs.b	?nt
	
	move.b	actid(a0),actid(a1)
	move.b	#6,chrnum(a1)
	move.b	#15,typenum(a1)
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	#24,count_0(a1)
	
	movem.l	d0,-(sp)
	jsr	sin
	move.l	d2,dx_h(a1)
	jsr	cos
	move.l	d2,dy_h(a1)
	movem.l	(sp)+,d0
	
	addi.b	#$40,d0
?nt:
	dbra	d3,?lp
	rts
	
;------------------------------------------
;	破裂するぷよＡＣＴ(ウイッチ)
;------------------------------------------
?act:
	move.w	#4,d0
	bsr	act_for
	bsr	act_next
	
	move.b	#10000011b,chrstatus(a0)
	jsr	chrmove
	subq.w	#1,count_0(a0)
	beq	?nt0
	rts
?nt0:
	move.w	#4,d0
	bsr	act_for
	bsr	act_next
	jmp	kill_act
	
;-------------------------------------------
;	破裂するぷよＡＣＴ初期化(通常)
;-------------------------------------------
kieru0_normal:
	move.w	#4-1,d3			; counter
	move.w	#4*$100,d1		; dist
	
?lp:
	lea	?act,a1
	bsr	make_act
	bcs.b	?nt
	
	move.b	actid(a0),actid(a1)
	move.b	chrnum(a0),chrnum(a1)
	move.b	#6,typenum(a1)
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	#64*$100,sdy(a1)
	move.w	#$ffff,scy(a1)
	move.l	#?ptbl,table_pc(a1)
	
	move.b	d3,d2
	ror.b	#4,d2
	addi.b	#128-24-4,d2
	bsr	rnd
	andi.b	#00000111b,d0
	add.b	d2,d0
	
	jsr	sin
	move.l	d2,dx_h(a1)
	jsr	cos
	move.l	d2,dy_h(a1)
?nt:
	dbra	d3,?lp
	rts
	
;------------------------------------
;	破裂するぷよＡＣＴ(通常)
;------------------------------------
?act:
	move.w	#4,d0
	bsr	act_for
	bsr	act_next
	
	move.b	#10000111b,chrstatus(a0)
	bsr	pat_set
	bcs	kill_act
	bsr	chrmove
	bcs	kill_act
	rts
?ptbl:
	dc.w	6+1*$100
	dc.w	5+3*$100
	dc.w	4+6*$100
	dc.w	5+3*$100
	dc.w	6+4*$100
	dc.w	$fe00
	
;----------------------------------
;	消える透明ぷよＡＣＴ
;----------------------------------
kieru_tomei:
	bsr	pat_set
	bcs	kill_act
	rts
	
ptbl_kieru_tomei:
	dc.w	0+6*$100
	dc.w	1+6*$100
	dc.w	2+6*$100
	dc.w	3+6*$100
	dc.w	$fe00
	
;---------------------------------
;	ぷよが落ちる初期化
;---------------------------------
fall_init:
	bsr	get_blockadr
	movea.l	a2,a3
	adda.l	#12*1,a2		; a2 <- block data address
	adda.l	#fallbuf-block,a3	; a3 <- fall buffer address
	
	move.w	#12*12+2*5,d0
	
lp_fall_init:
	move.w	d0,d1
	move.w	d0,d2
	clr.w	d3
	
;------------------------------------------------ main loop ;
?lp:
	clr.w	(a3,d1.w)
	addi.w	#1*$100,d3
	tst.b	(a2,d1.w)
	beq	?nt			; 空白
	
	move.w	(a2,d1.w),d4
	clr.b	(a2,d1.w)
	andi.w	#$ff00,d4
	move.w	d4,(a2,d2.w)
	subi.w	#12,d2
	
	subi.w	#1*$100,d3
	beq	?nt
	move.w	d3,(a3,d1.w)
?nt:
	subi.w	#12,d1
	bcc	?lp
	
;------------------------------------------------ ;
nt_fall_init:
	subq.w	#2,d0
	cmpi.w	#12*12+2*0,d0
	bcc	lp_fall_init
	rts
	
;-----------------------------------------------
;	ぷよが落ちる姿を表示
;			* 2/60秒ごとに呼ぶ
;-----------------------------------------------
put_fall:
	move.l	a0,d0
	swap	d0
	move.w	#$89*$100,d0
	swap	d0
	jmp	vdpcoms
	
;-----------------------------------------
;	落下ぷよの初期化
;	output)	cy <- 1 : game over
;-----------------------------------------
puyo_init:
	bsr	get_next
	cmpi.b	#25,d0
	beq	puyo_kar_init
	cmpi.b	#26,d1
	beq	puyo_big_init
	
	movem.l	d0-d1,-(sp)
	bsr	get_blockadr		; a2 <- block data address
	movem.l	(sp)+,d0-d1
	
	tst.b	14*2(a2)
	beq	?nt
	stc
	rts				; game over
?nt:
	lea	puyo,a1			; 落下ぷよ
	bsr	make_sact
	
	move.b	actid(a0),actid(a1)
	move.l	a0,table_sv(a1)
	move.l	#ptbl_puyo,table_pc(a1)
	move.b	player(a0),player(a1)
	;move.b	#0,optloc(a1)
	move.b	d0,chrnum(a1)
	move.w	#2,block_x(a1)
	move.w	#2,block_y(a1)
	move.w	#0,ofset_x(a1)
	move.w	#0,ofset_y(a1)
	ori.b	#00000001b,chrstatus+1(a0)
	
;------------------------------------------------ ;
	movea.l	a1,a2
	lea	option,a1			; オプションぷよ
	bsr	make_sact
	
	move.b	actid(a0),actid(a1)
	move.l	a2,table_sv(a1)
	move.l	#ptbl_puyo1,table_pc(a1)
	move.b	player(a0),player(a1)
	move.b	d1,chrnum(a1)
	move.b	#0,optloc(a1)
	
	move.l	a1,table_opt(a2)
	ori.b	#00000010b,chrstatus+1(a0)
	clc
	rts
	
;-------------------------------------------
;	ぷよのパターンチェンジテーブル
;-------------------------------------------
ptbl_puyo2:
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	3+2*$100
	dc.w	0+0*$100
	
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	3+2*$100
	dc.w	0+0*$100
	
ptbl_puyo1:
	dc.w	$fe00
	
ptbl_puyo0:
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	3+2*$100
	dc.w	0+0*$100
	
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	3+2*$100
	dc.w	0+0*$100
	dc.w	$ff00
	dc.l	ptbl_puyo
	
ptbl_puyo:
	dc.w	1+10*$100
	dc.w	0+08*$100
	dc.w	$ff00
	dc.l	ptbl_puyo
	
;-------------------------------
;	落下ぷよのＡＣＴ
;-------------------------------
puyo:
	bsr	setloc_puyo
	move.b	#10000000b,chrstatus(a0)
	bsr	act_next
	
;------------------------------------------------ main loop ;
	movea.l	table_sv(a0),a1
	btst	#0,chrstatus+1(a1)
	beq	nt_puyo_over
	
	bsr	pat_set
	bsr	move_puyox
	bsr	turn_puyo
	bsr	move_puyoy
	bcs	nt_puyo
	bra	setloc_puyo
	
;---------------------------
;	親ＡＣＴ消滅
;---------------------------
nt_puyo_over:
	move.b	#00000000b,chrstatus(a0)
	movea.l	table_opt(a0),a1
	move.b	#00000000b,chrstatus(a1)
	bsr	act_next
	rts
	
;------------------------------------------
;	落下ぷよ操作不能
;	input)	d0.b <- collijon data
;------------------------------------------
nt_puyo:
	bsr	setloc_puyo
	bsr	check_coll_land
	ori.b	#00000100b,d0
	move.b	d0,chrstatus+1(a0)
	btst	#0,d0
	bne	?nt0
	
	move.w	py_h(a0),d0
	subi.w	#15,d0
	move.w	d0,ofset_y(a0)
	move.w	#48*$100,ofset_x(a0)
	move.w	#1,dy_h(a0)
	move.b	#0,typenum(a0)
	bsr	act_next
	
	bsr	fall
	bcs	?nt1
	rts
?nt1:
	bsr	sout_land
	move.l	#ptbl_puyo2,table_pc(a0)
?nt0:
	clr.b	change_timer(a0)		; **
	bsr	act_next
	
	bsr	pat_set
	bcs	?nt
	rts
?nt:
	movea.l	table_sv(a0),a1
	bclr	#0,chrstatus+1(a1)
	bsr	set_puyo
	;bra	kill_shadow
	
;------------------------------
;	ぷよの影を消す
;------------------------------
kill_shadow:
	move.b	#7,typenum(a0)
	
	move.w	#24,d0
	bsr	act_for
	
	clr.w	d0
	move.b	player(a0),d0
	lea	overflg,a1
	tst.b	(a1,d0.w)
	bne	kill_act
	bsr	act_next
	
	move.b	#6,count_0(a0)
	clr.b	count_1(a0)
	bsr	act_next
	
	move.b	player(a0),d0
	lea	overflg,a1
	tst.b	(a1,d0.w)
	bne	kill_act
	
	addq.b	#1,count_1(a0)
	cmpi.b	#4,count_1(a0)
	bcc	?nt
	rts
?nt:
	clr.b	count_1(a0)
	subq.w	#1,px_h(a0)
	subq.w	#1,py_h(a0)
	subq.b	#1,count_0(a0)
	beq	kill_act
	rts
	
;------------------------------------------------ 透明ぷよ ;
kill_shadow_tomei:
	cmpi.b	#21,typenum(a0)
	bcc	kill_act		; 2個以上
	
	addi.b	#6,typenum(a0)
	move.w	#48,count_0(a0)
	bsr	act_next
	
	move.b	player(a0),d0
	lea	overflg,a1
	tst.b	(a1,d0.w)
	bne	kill_act
	
	subq.w	#1,count_0(a0)
	beq	kill_act
	rts
	
;-------------------------------------
;	落下ぷよの移動(ｘ方向)
;-------------------------------------
move_puyox:
	tst.w	ofset_x(a0)
	beq	?nt0
	
	move.w	#8,d0
	btst	#7,ofset_x(a0)
	bne	?nt
	neg.w	d0
?nt:
	add.w	d0,ofset_x(a0)
	rts
?nt0:
	btst	#3,chrstatus+1(a0)
	beq	nt_move_puyox
	rts
	
nt_move_puyox:
	bsr	get_keydat
	
	btst	#_left,d1
	bne	?left
	
	btst	#_right,d1
	bne	?right
	rts
?left:
	move.b	#3,d0
	move.w	#-1,d2
	move.w	#8,d3
	bra	?nt
?right:
	move.b	#1,d0
	move.w	#1,d2
	move.w	#-8,d3
?nt:
	bsr	check_coll
	tst.b	d0
	beq	?nt0
	rts
?nt0:
	move.w	block_x(a0),d0
	add.w	d2,d0
	move.w	d0,block_x(a0)
	move.w	d3,ofset_x(a0)
	bra	sout_move
	
;--------------------------------------
;	落下ぷよの移動(ｙ方向)
;	output)	cy <- 1 : dead
;--------------------------------------
move_puyoy:
	btst	#3,chrstatus+1(a0)
	bne	puyo_dead
	
	movea.l	table_sv(a0),a1
	move.w	fallspeed(a1),d1	; d1.w <- fall speed
	cmpi.w	#128*$100+1,d1
	bcc	nt_puyoy1		; 高速mode	
	bsr	get_keydat		; d0.w <- keydt
	lsr.w	#8,d0
	andi.b	#00001110b,d0
	cmpi.b	#00000010b,d0
	bne	?nt
	
	move.w	#128*$100,d1
	move.w	intcnt_v,d2
	lsl.b	#3,d2
	andi.b	#00001000b,d2
	or.b	d2,chrstatus+1(a1)	; add 1 point
	
?nt:
	move.w	ofset_y(a0),d0
	add.w	d0,d1
	bcs	nt_puyoy
	
	move.w	d1,ofset_y(a0)
	eor.w	d1,d0
	bpl	?nt0
	
;------------------------------------------------ 着地判定 ;
	bsr	check_coll_land
	tst.b	d0
	beq	?nt0
	
	move.b	d0,d2
	bsr	land_puyo
	
	btst	#0,d2
	beq	?nt1
	bsr	setptbl_puyo			; 親ぷよをぷよぷよ
?nt1:
	btst	#1,d2
	beq	?nt2
	bsr	setptbl_option			; optionぷよをぷよぷよ
?nt2:
	addi.w	#1,landcnt(a0)
	cmpi.w	#land_max,landcnt(a0)
	bcc	puyo_dead
?nt0:
	clc
	rts
	
;------------------------------------------------ next block ;
nt_puyoy:
	bsr	check_coll_land		; 床との衝突判定
	tst.b	d0
	bne	nt_puyoy0
	
	clr.w	ofset_y(a0)
	addq.w	#1,block_y(a0)
	
	;clr.w	landtime(a0)
	clc
	rts
	
;------------------------------------------------ 着地した ;
nt_puyoy0:
	tst.w	landtime(a0)
	bne	?nt
	
	bsr	set_landtime
	clc
	rts
?nt:
	subi.w	#1,landtime(a0)
	beq	puyo_dead
	
	bsr	get_keydat		; d0.w <- keydt
	lsr.w	#8,d0
	andi.b	#00001110b,d0
	cmpi.b	#00000010b,d0
	beq	puyo_dead
	
	clc
	rts
	
;------------------------------------------------ 操作不能 ;
puyo_dead:
	bset	#3,chrstatus+1(a0)
	
	tst.w	ofset_x(a0)
	bne	?nt
	
	movea.l	table_opt(a0),a1
	tst.b	dist(a1)
	bne	?nt
	
	stc
	rts
?nt:
	clc
	rts
	
;----------------------------------
;	着地猶予時間を求める
;----------------------------------
set_landtime:
	movea.l	table_sv(a0),a1
	cmpi.b	#8,level_h(a1)
	;bcc	nt_set_landtime
	
	clr.w	d0
	move.b	fallspeed(a0),d0	; d0.w <- speed/$100 (0..127)
	bpl	?nt
	move.b	#127,d0
?nt:
	lsr.b	#3,d0			; d0.w <- speed/$400 (0..15)
	neg.w	d0			; d0.w <- -speed/$400 (0..-15)
	addi.w	#32,d0			; d0.w <- land time
	move.w	d0,landtime(a0)
	rts
	
;------------------------------------------------ level#8.. ;
nt_set_landtime:
	clr.w	d0
	move.b	level_h(a1),d0
	subi.b	#8,d0
	lsr.b	#2,d0
	cmpi.b	#7+1,d0
	bcs	?nt
	move.b	#7,d0
?nt:
	neg.w	d0			; d0.w <- -level(0..-15)
	addi.w	#17,d0			; d0.w <- land time(17-0..17-15)
	move.w	d0,landtime(a0)
	rts
	
;-----------------------------------
;	高速モードの落下処理
;-----------------------------------
nt_puyoy1:
	move.w	ofset_y(a0),d2
	add.w	d1,ofset_y(a0)
	bcs	?nt
	rts
?nt:
	bsr	check_coll_land
	tst.b	d0
	bne	nt_puyoy2
	
	addq.w	#1,block_y(a0)
	andi.b	#11111110b,ofset_y+1(a0)
	clc
	rts
	
;------------------------------------------------ 着地した ;
nt_puyoy2:
	cmpi.w	#$ffff,d2
	beq	nt_puyoy3
	
	move.b	d0,d2
	bsr	land_puyo
	
	btst	#0,d2
	beq	?nt
	bsr	setptbl_puyo			; 親ぷよをぷよぷよ
?nt:
	btst	#1,d2
	beq	?nt0
	bsr	setptbl_option			; optionぷよをぷよぷよ
?nt0:
	addi.w	#1,landcnt(a0)
	cmpi.w	#land_max,landcnt(a0)
	bcc	puyo_dead
	
nt_puyoy3:
	move.w	#$ffff,ofset_y(a0)
	bra	nt_puyoy0
	
;--------------------------------------
;	親ぷよを、ぷよぷよさせる
;--------------------------------------
setptbl_puyo:
	cmpi.b	#25,chrnum(a0)
	beq	?nt
	move.l	#ptbl_puyo_big,table_pc(a0)
	cmpi.b	#26,chrnum(a0)
	beq	?nt
	move.l	#ptbl_puyo0,table_pc(a0)
?nt:
	rts
	
;-----------------------------------------------
;	オプションぷよを、ぷよぷよさせる
;-----------------------------------------------
setptbl_option:
	cmpi.b	#25,chrnum(a0)
	beq	?nt
	bcs	?nt0
	
	move.l	#ptbl_puyo_big,table_pc(a0)
	bra	?nt
?nt0:
	movea.l	table_opt(a0),a1
	move.l	#ptbl_puyo2,table_pc(a1)
?nt:
	rts
	
;------------------------------------------------
;	床との衝突判定
;	output)	d0:bit0 <- 1 : 自分が衝突
;		d0:bit1 <- 1 : optionが衝突
;	modifies)	only d0
;------------------------------------------------
check_coll_land:
	move.b	#2,d0
	bsr	check_coll
	tst.b	d0
	beq	?nt
	
	btst	#0,optloc(a0)
	bne	?nt
	
	ori.b	#00000011b,d0
?nt:
	rts
	
;-------------------------------------------------
;	衝突判定
;	input)	d0.b <- 方向(0..3)
;	output)	d0:bit0 <- 1 : 自分が衝突
;		d0:bit1 <- 1 : optionが衝突
;	modifies)	only d0
;-------------------------------------------------
check_coll:
	movem.l	d1-d7/a2,-(sp)
	move.b	#00000011b,d7
	
	clr.w	d2
	move.b	d0,d2
	lsl.b	#2,d2			; d2.w <- direction data address#0
	
	clr.w	d3
	move.b	optloc(a0),d3
	lsl.b	#2,d3			; d3.w <- direction data address#1
	
;------------------------------------------------ 落下ぷよの衝突判定 ;
	move.w	block_x(a0),d0
	add.w	tbl_check_coll+0(pc,d2.w),d0
	
	move.w	block_y(a0),d1
	add.w	tbl_check_coll+2(pc,d2.w),d1
	
	cmpi.w	#6,d0
	bcc	?nt			; flame out x
	
	cmpi.w	#14,d1
	bcc	?nt			; flame out y
	
	movem.l	d0-d1,-(sp)
	bsr	get_blockdat
	move.b	(a2,d1.w),d4
	movem.l	(sp)+,d0-d1
	
	tst.b	d4
	bne	?nt
	
	andi.b	#11111110b,d7
	
;------------------------------------------------ optionぷよの衝突判定 ;
?nt:
	add.w	tbl_check_coll+0(pc,d3.w),d0
	add.w	tbl_check_coll+2(pc,d3.w),d1
	
	cmpi.w	#6,d0
	bcc	?nt0			; flame out x
	
	cmpi.w	#14,d1
	bcc	?nt0			; flame out y
	
	bsr	get_blockdat
	tst.b	(a2,d1.w)
	bne	?nt0
	
	andi.b	#11111101b,d7
?nt0:
	move.b	d7,d0
	movem.l	(sp)+,d1-d7/a2
	rts
	
tbl_check_coll:
	dc.w	0,	-1
	dc.w	1,	0
	dc.w	0,	1
	dc.w	-1,	0
	
;-----------------------------
;	落下ぷよの回転
;-----------------------------
turn_puyo:
	movea.l	table_opt(a0),a1
	tst.b	dist(a1)
	beq	?nt
	;rts
?nt:
	btst	#3,chrstatus+1(a0)
	beq	nt_turn
	rts
nt_turn:
	bsr	get_keydat
	bsr	conv_keydat
	btst	#_trig0,d0
	bne	?trig0
	btst	#_trig2,d0
	bne	?trig2
	rts
?trig0:
	move.b	#-1,d0
	move.b	#-8,d1
	bra	?nt
?trig2:
	move.b	#1,d0
	move.b	#8,d1
?nt:
	add.b	optloc(a0),d0
	andi.b	#00000011b,d0
	move.b	d0,d2
	bsr	check_coll
	btst	#0,d0
	beq	?nt0
	
	move.b	d2,d0
	eori.b	#00000010b,d0
	bsr	check_coll
	btst	#0,d0
	beq	?nt1
	rts
?nt1:
	clr.w	d0
	move.b	d2,d0
	lsl.b	#2,d0
	
	move.w	tbl_turn_puyo+0(pc,d0.w),d3
	move.w	tbl_turn_puyo+2(pc,d0.w),d4
	add.w	d3,block_x(a0)
	add.w	d4,block_y(a0)
	
	tst.w	d4
	beq	?nt0
	move.w	#$8000-2,ofset_y(a0)	; 強制敵に着地
?nt0:
	move.b	optloc(a0),d0
	
	ror.b	#2,d0
	move.b	d0,angle(a1)
	
	move.b	d2,optloc(a0)
	move.b	d1,dist(a1)
	bra	sout_turn
	
tbl_turn_puyo:				; 位置補正のtable
	dc.w	0,	1
	dc.w	-1,	0
	dc.w	0,	-1
	dc.w	1,	0
	
;----------------------------------
;	落下ぷよの座標設定
;----------------------------------
setloc_puyo:
	bsr	get_blockloc		; d0.w <- base_x , d1.w <- base_y
	
	move.w	block_x(a0),d2
	lsl.w	#4,d2
	add.w	d2,d0
	
	move.w	ofset_x(a0),d2
	add.w	d2,d0
	
	addi.w	#8,d0
	move.w	d0,px_h(a0)
	
	move.w	block_y(a0),d2
	subi.w	#2,d2
	lsl.w	#4,d2
	add.w	d2,d1
	addi.w	#8,d1
	
	move.w	ofset_y(a0),d2
	rol.w	#4,d2
	andi.w	#fallstep,d2
	add.w	d2,d1
	subi.w	#8,d1
	move.w	d1,py_h(a0)
	rts
	
;-------------------------------------
;	オプションぷよのＡＣＴ
;-------------------------------------
option:
	bsr	setloc_option
	move.b	#10000000b,chrstatus(a0)
	bsr	act_next
	
;------------------------------------------------ main loop ;
	bsr	pat_set
	bsr	turn_option
	bsr	setloc_option
	movea.l	table_sv(a0),a1
	btst	#2,chrstatus+1(a1)
	bne	nt_option
	rts
	
;-------------------------------------
;	オプションぷよ操作不能
;-------------------------------------
nt_option:
	move.w	block_x(a1),d0
	move.w	block_y(a1),d1
	clr.w	d2
	move.b	optloc(a1),d2
	lsl.b	#2,d2
	lea	tbl_check_coll,a2
	add.w	0(a2,d2.w),d0
	add.w	2(a2,d2.w),d1
	
	move.w	d0,block_x(a0)
	move.w	d1,block_y(a0)
	
;------------------------------------------------ set super visor ;
	movea.l	table_sv(a1),table_sv(a0)	; "game"act work address
	move.b	chrstatus+1(a1),chrstatus+1(a0)
	bsr	act_next
	
	btst	#1,chrstatus+1(a0)
	bne	?nt0
	
	move.w	py_h(a0),d0
	subi.w	#15,d0
	move.w	d0,ofset_y(a0)
	move.w	#48*$100,ofset_x(a0)
	move.w	#1,dy_h(a0)
	bsr	act_next
	
	bsr	fall
	bcs	?nt1
	rts
?nt1:
	bsr	sout_land
	move.l	#ptbl_puyo2,table_pc(a0)
?nt0:
	;clr.b	change_timer(a0)
	bsr	act_next
	
	bsr	pat_set
	bcs	?nt
	rts
?nt:
	movea.l	table_sv(a0),a1
	bclr	#1,chrstatus+1(a1)
	bsr	set_puyo
	bra	kill_shadow
	
;-----------------------------------
;	オプションぷよの回転
;-----------------------------------
turn_option:
	move.b	dist(a0),d0
	bne	?nt
	rts
?nt:
	add.b	d0,angle(a0)
	move.b	angle(a0),d0
	andi.b	#00111111b,d0
	beq	?nt0
	rts
?nt0:
	clr.b	dist(a0)
	rts
	
;----------------------------------------
;	オプションぷよの座標設定
;----------------------------------------
setloc_option:
	movea.l	table_sv(a0),a1
	
	move.b	angle(a0),d0
	move.w	#16*$100,d1
	jsr	sin
	swap	d2
	add.w	px_h(a1),d2
	move.w	d2,px_h(a0)
	
	jsr	cos
	swap	d2
	neg.w	d2
	add.w	py_h(a1),d2
	move.w	d2,py_h(a0)
	rts
	
;----------------------------------------
;	ぷよスプライトをＢＧに変換
;----------------------------------------
set_puyo:
	move.b	player(a0),d0
	lea	overflg,a1
	tst.b	(a1,d0.w)
	beq	nt_set_puyo
	rts
	
nt_set_puyo:
	move.w	block_x(a0),d0
	move.w	block_y(a0),d1
	bsr	get_blockdat
	
	move.b	chrnum(a0),d2
	lsl.b	#4,d2
	bset	#7,d2
	cmpi.b	#11100000b,d2
	bne	?nt0
	
	if	0
	cmpi.b	#20,typenum(a0)
	bcc	?nt0
	or.b	typenum(a0),d2
	endif
	
	ori.b	#00001101b,d2
?nt0:
	move.b	d2,0(a2,d1.w)
	move.b	d2,1(a2,d1.w)
	
	cmpi.w	#2,block_y(a0)
	bcs	?nt
	
	move.w	d0,d1			; d1.w <- vram address
	move.b	d2,d0			; d0.b <- puyo data
	di
	bsr	put_puyo0
	ei
?nt:
	rts
	
;-------------------------------------
;	ゲーム用ワークの初期化
;-------------------------------------
value_init:
	bsr	get_blockadr
	move.w	#(6*14)-1,d0
?lp:
	move.w	#$00ff,(a2)+
	dbra	d0,?lp
	
	;clr.b	level_l(a0)
	;clr.b	level_h(a0)
	;bsr	get_leveldat
	rts
	
;------------------------------------------------ 写真撮影用 ;
	tst.b	exercise_flg0
	bne	nt_value_init
	rts
	
nt_value_init:
	
	push	a2
	suba.l	#6*6*2,a2
	clr.w	d0
	move.b	exercise_flg0,d0
	subq.b	#1,d0
	mulu	#38,d0
	lea	tbl_value_init,a1
	adda.w	d0,a1
	move.w	#6*6-1,d0
?lp:
	move.b	(a1)+,(a2)+
	move.b	#$ff,(a2)+
	dbra	d0,?lp
	
	movea.l	table_pc(a0),a2
	move.w	(a1)+,nextclr0(a2)
	pop	a2
	rts
	
tbl_value_init:
	dc.b	0,	0,	0,	0,	0,	0
	dc.b	0,	0,	0,	0,	0,	0
	dc.b	0,	$80,	$90,	0,	0,	0
	dc.b	0,	$80,	$90,	0,	0,	0
	dc.b	0,	$d0,	$80,	$90,	0,	0
	dc.b	$d0,	$d0,	$80,	$90,	0,	0
	dc.b	5,	3
	
	dc.b	0,	0,	0,	0,	0,	0
	dc.b	0,	0,	0,	0,	0,	0
	dc.b	0,	$b0,	$c0,	0,	0,	0
	dc.b	0,	$d0,	$b0,	$c0,	0,	0
	dc.b	0,	$d0,	$b0,	$c0,	0,	0
	dc.b	0,	$d0,	$b0,	$c0,	0,	0
	dc.b	5,	4
	
	dc.b	0,	0,	0,	$c0,	0,	0
	dc.b	0,	0,	0,	$90,	0,	0
	dc.b	0,	0,	$80,	$90,	0,	$b0
	dc.b	0,	0,	$d0,	$80,	0,	$b0
	dc.b	0,	$d0,	$80,	$90,	0,	$c0
	dc.b	$c0,	$d0,	$80,	$90,	$b0,	$b0
	dc.b	5,	0
	
;--------------------------------------------------------------------
;	レベル選択、コンティニュー時などのパッドデータを求める
;	output)	d0.w <- keydt*$100+keydt0
;	modifies)	only d0
;--------------------------------------------------------------------
get_keydat0:
	move.w	keydt,d0
	tst.b	player_flg
	beq	?nt
	move.w	keydt_b,d0
?nt:
	rts
	
;-----------------------------------------------
;	パッドデータを求める
;	output)	d0.w <- keydt*$100+keydt0
;		d1.b <- keydt1
;	modifies)	only d0,d1
;-----------------------------------------------
get_keydat:
	movem.l	d2/a2,-(sp)
	clr.w	d2
	move.b	player(a0),d2
	move.b	player_flg,d0
	eor.b	d0,d2
	mulu	#6,d2
	lea	keydt,a2
	
	move.w	0(a2,d2.w),d0
	move.b	2(a2,d2.w),d1
	
	move.b	gamemode,d2
	btst	#2,d2
	bne	?nt0			; auto demo
	
	lsl.b	#1,d2
	or.b	player(a0),d2
	eori.b	#00000001b,d2
	and.b	switch+0,d2
	bne	?nt
?nt0
	jsr	operate			; cpu制御
?nt:
	movem.l	(sp)+,d2/a2
	rts
	
;--------------------------------------------------
;	パッドデータを設定に合わせて変換する
;	input)	d0.b <- keydt0
;	output)	d0.b <- keydt0 (new)
;	modifies)	d0,d1,d2
;--------------------------------------------------
conv_keydat:
	move.b	gamemode,d2
	btst	#2,d2
	bne	nt_conv_keydat		; auto demo or explain
	
	lsl.b	#1,d2
	or.b	player(a0),d2
	eori.b	#00000001b,d2
	and.b	switch+0,d2
	beq	nt_conv_keydat
	
;------------------------------------------------ ;
	push	a2-a3
	clr.w	d1
	move.b	player(a0),d1
	move.b	player_flg,d2
	
	lea	dipsw_key0,a2
	eor.b	d2,d1
	beq	?nt
	lea	dipsw_key1,a2
?nt:
	lea	tbl_conv_keydat,a3
	clr.w	d1
	
lp_conv_keydat:
	move.b	(a3)+,d2
	bmi	?nt
	and.b	d0,d2
	beq	?nt0
	or.b	(a2),d1
?nt0:
	addq.l	#1,a2
	bra	lp_conv_keydat
?nt:
	move.b	(a3,d1.w),d0
	pop	a2-a3
	
nt_conv_keydat:
	rts
	
tbl_conv_keydat:
	dc.b	01000000b,	00010000b,	00100000b,	$ff
	
;tbl_conv_keydat0
	dc.b	00000000b,	01000000b,	00100000b,	01000000b
	
;-----------------------------
;	ぷよを表示する
;-----------------------------
put_puyo:
	bsr	get_blockadr		; a2 <- block data address
	move.w	d0,d1			; d1 <- vram base address
	
	moveq	#0,d2			; counter
	moveq	#0,d3			; pointer
	
;------------------------------------------------ ;
?lp:
	move.b	12*2+0(a2,d2.w),d0
	cmp.b	12*2+1(a2,d2.w),d0
	beq	?nt
	
	move.b	d0,12*2+1(a2,d2.w)
	bsr	put_puyo0
?nt:
	addi.w	#2*2,d1
	addq.w	#1,d3
	cmpi.w	#6,d3
	bcs	?nt0
	
	clr.w	d3
	addi.w	#(128-12)*2,d1
?nt0:
	addq.w	#2,d2
	cmpi.w	#6*12*2,d2
	bcs	?lp
	rts
	
;--------------------------------------------
;	ぷよを１匹表示する
;	input)	d0.b <- puyo data
;		d1.w <- vram address
;--------------------------------------------
put_puyo0:
	movem.l	d0-d3,-(sp)
	
	bsr	get_puyoadr		; d0.w <- puyo's patturn number
	move.w	#2,d3
	cmpi.w	#$83fe,d0
	bne	?nt
	clr.w	d3			; 空白
	
;------------------------------------------------ ;
?nt:
	move.w	d1,d2
	andi.w	#$3fff,d2
	ori.w	#$4000,d2
	move.w	d2,vdp_control
	
	move.w	d1,d2
	lsl.l	#2,d2
	swap	d2
	andi.w	#$0003,d2
	move.w	d2,vdp_control
	
	move.w	d0,d2
	;addq.w	#0,d2
	move.w	d2,vdp_data
	add.w	d3,d2
	move.w	d2,vdp_data
	
;------------------------------------------------ ;
	move.w	d1,d2
	addi.w	#64*2,d2
	andi.w	#$3fff,d2
	ori.w	#$4000,d2
	move.w	d2,vdp_control
	
	move.w	d1,d2
	lsl.l	#2,d2
	swap	d2
	andi.w	#$0003,d2
	move.w	d2,vdp_control
	
	move.w	d0,d2
	addq.w	#1,d2
	move.w	d2,vdp_data
	add.w	d3,d2
	move.w	d2,vdp_data
	
;------------------------------------------------ ;
	movem.l	(sp)+,d0-d3
	rts
	
;----------------------------------------------------
;	ぷよの番号からキャラクタ番号を求める
;	input)	d0.b <- puyo number
;	output)	d0.w <- puyo patturn number
;	modifies)	only d0
;----------------------------------------------------
get_puyoadr:
	movem.l	d1-d4,-(sp)
	move.w	#$83fe,d1
	or.b	d0,d0
	beq	nt_get_puyoadr
	
	move.w	#$8000,d1
	clr.b	d1
	clr.w	d2
	move.b	d0,d2
	lsr.b	#4,d2
	andi.b	#00000111b,d2
	mulu	#21,d2
	clr.w	d3
	move.b	d0,d3
	andi.b	#00001111b,d3
	
	or.b	d0,d0
	bmi	?nt0
	
	move.b	tbl_spuyo(pc,d3.w),d4
	move.b	d4,d3
?nt0:
	add.b	d3,d2
	
	lsl.w	#2,d2
	addi.w	#$100,d2
	or.w	d2,d1
	
;------------------------------------------------ get palette number ;
	clr.w	d2
	move.b	d0,d2
	lsr.b	#3,d2
	andi.b	#00001110b,d2
	cmpi.b	#00001100b,d2
	bne	?nt
	
	move.b	d0,d2
	andi.b	#00000111b,d2
	addi.b	#6,d2
	lsl.b	#1,d2
?nt:
	or.w	tbl_puyoclr(pc,d2.w),d1
	
;------------------------------------------------ d1.w <- patturn number ;
nt_get_puyoadr:
	move.w	d1,d0
	movem.l	(sp)+,d1-d4
	rts
	
tbl_puyoclr:
	dc.w	0*$2000,	0*$2000,	2*$2000
	dc.w	2*$2000,	1*$2000,	1*$2000
	dc.w	2*$2000,	2*$2000,	2*$2000,	2*$2000
	dc.w	2*$2000,	2*$2000,	2*$2000,	2*$2000
	
tbl_spuyo:				; 特殊ぷよ
	dc.b	0,	0,	16,	17,	18,	20
	
;-------------------------------------
;	透明ぷよの消滅チェック
;-------------------------------------
check_tomei:
	bsr	get_blockadr
	adda.l	#6*2*2,a2		; a2 <- block data address
	
	movea.l	a2,a3
	adda.l	#6*12*2,a3		; a3 <- block buffer address
	
	clr.w	d0			; counter
	clr.b	d1			; pointer (position_x)
	
;------------------------------------------------ main loop ;
?lp:
	move.b	(a2,d0.w),d3
	andi.b	#01100000b,d3
	cmpi.b	#01100000b,d3
	bne	?nt
	bsr	?sub
?nt:
	addq.b	#1,d1
	cmpi.b	#6,d1
	bcs	?nt2
	clr.b	d1
?nt2:
	addq.w	#2,d0
	cmpi.w	#12*12,d0
	bcs	?lp
	rts
	
;------------------------------------------------ ;
?sub:
	move.w	#6,d2			; counter
	clr.b	d3
	
?lp0:
	clr.w	d4
	move.b	d1,d4
	add.w	tbl_check_tomei(pc,d2.w),d4
	
	cmpi.w	#0-2,d4
	beq	?nt0			; flame out (left)
	
	cmpi.w	#5+2,d4
	beq	?nt0			; flame out (right)
	
	move.w	d0,d4
	add.w	tbl_check_tomei(pc,d2.w),d4
	
	cmpi.w	#12*12,d4
	bcc	?nt0			; flame out (up or down)
	
	move.b	(a3,d4.w),d5
	andi.b	#11000000b,d5
	bne	?nt0
	
	addq.b	#1,d3
?nt0:
	subi.w	#2,d2
	bcc	?lp0
	
;------------------------------------------------ ;
	tst.b	d3
	bne	?nt1
	rts
?nt1:
	ori.b	#01000000b,d3
	move.b	d3,(a3,d0.w)
	rts
	
tbl_check_tomei:
	dc.w	12,	-12,	2,	-2
	
;-----------------------------------------
;	ぷよの状態を調べる
;	output)	d1.w <- 消えたblock数
;-----------------------------------------
check_puyo:
	bsr	get_blockadr
	adda.l	#6*2*2,a2		; a2 <- block data address
	
	movea.l	a2,a3
	adda.l	#6*12*2,a3		; a3 <- block buffer address
	
	movea.l	a3,a4
	adda.l	#6*12*2,a4		; a4 <- check buffer address
	
	movea.l	a3,a5
	clr.l	d1
	move.w	#(6*12)/2-1,d0
?lp:
	move.l	d1,(a5)+
	dbra	d0,?lp
	
	clr.w	d0			; counter
	clr.w	d1			; 消えたblock数
	
;------------------------------------------------ main loop ;
lp_check_puyo:
	tst.b	(a3,d0.w)
	bne.b	nt_check_puyo
	
	move.b	#10000000b,(a3,d0.w)	; set check flag
	
	move.b	(a2,d0.w),d3
	beq.b	nt_check_puyo		; 空白
	
	cmpi.b	#11100000b,d3
	bcc.b	nt_check_puyo		; 透明ぷよ
	
	bsr.b	check_puyo0
	
nt_check_puyo:
	addq.w	#2,d0
	cmpi.w	#12*12,d0
	bcs	lp_check_puyo
	rts
	
;-------------------------------------------------
;	指定位置のぷよを調べる
;	input)	d0.w <- counter
;		d1.b <- block number
;-------------------------------------------------
check_puyo0:
	movem.l	d0-d1,-(sp)
	clr.w	d3			; counter
	move.w	#2,d4			; stack pointer
	move.w	d0,(a4)			; set start position
	
;------------------------------------------------ main loop ;
lp_check_puyo0:
	clr.l	d5
	move.w	(a4,d3.w),d5
	lsr.w	#1,d5
	divu	#6,d5
	swap	d5
	move.b	d5,d2			; d2.b <- location_x
	
	move.w	(a4,d3.w),d5
	andi.b	#11110000b,(a2,d5.w)
	
	clr.b	d6			; bit map
	move.w	#6,d7			; counter and table pointer
	
?lp:
	lsl.b	#1,d6
	
	clr.w	d0
	move.b	d2,d0
	add.w	tbl_check_puyo(pc,d7.w),d0
	
	cmpi.w	#0-2,d0
	beq.b	?nt			; flame out (left)
	
	cmpi.w	#5+2,d0
	beq.b	?nt			; flame out (right)
	
	move.w	d5,d0
	add.w	tbl_check_puyo(pc,d7.w),d0
	
	cmpi.w	#12*12,d0
	bcc.b	?nt			; flame out (up or down)
	
	move.b	(a2,d0.w),d1
	andi.b	#11110000b,d1
	beq.b	?nt			; 空白
	
	cmp.b	(a2,d5.w),d1
	bne.b	?nt			; 違う色
	
;------------------------------------------------ 同じ色のぷよが見つかった ;
	addq.b	#1,d6
	
	tst.b	(a3,d0.w)
	bne.b	?nt			; check out
	
	move.b	#10000000b,(a3,d0.w)	; set check flag
	move.w	d0,(a4,d4.w)
	addq.w	#2,d4
	
;------------------------------------------------ ;
?nt:
	subq.w	#2,d7
	bcc	?lp
	
	or.b	d6,(a2,d5.w)
	
;------------------------------------------------ end of main loop ;
	addq.w	#2,d3
	cmp.w	d4,d3
	bcs	lp_check_puyo0
	
	movem.l	(sp)+,d0-d1
	
;------------------------------------------------ ;
	cmpi.w	#4*2,d4
	bcc	set_kieru
	
	cmpi.w	#2*2,d4
	bcc	set_kienai
	rts
	
tbl_check_puyo:
	dc.w	12,	-12,	2,	-2
	
;-------------------------------------
;	消えないデータをセット
;-------------------------------------
set_kienai:
	move.b	d4,d2
	subq.w	#2,d4
	lsr.b	#1,d2
	ori.b	#10000000b,d2
?lp:
	move.w	(a4,d4.w),d3
	move.b	d2,(a3,d3.w)
	subq.w	#2,d4
	bcc	?lp
	rts
	
;-----------------------------------
;	消えるデータをセット
;-----------------------------------
set_kieru:
	addq.w	#1,d1			; block number
	
	move.w	d4,d2
	subq.w	#2,d2
?lp:
	move.w	(a4,d2.w),d3
	move.b	d1,(a3,d3.w)
	subq.w	#2,d2
	bcc	?lp
	
	movea.l	a4,a5
	adda.l	#6*14*2,a5
	
	move.w	d1,d2
	subq.w	#1,d2
	lsl.w	#1,d2
	
	lsr.b	#1,d4
	move.b	(a2,d3.w),d5
	andi.b	#01110000b,d5
	
	move.b	d4,0(a5,d2.w)		; 消した数
	move.b	d5,1(a5,d2.w)		; 消した色*16
	rts
	
;------------------------------------------------------------
;	指定した座標のブロックデータアドレスを求める
;	input)	d0.w <- block_x
;		d1.w <- block_y
;	output)	a2 <- block data base address
;		d0.w <- vram address
;		d1.w <- block data ofset address
;	modifies)	only a2,d0,d1
;------------------------------------------------------------
get_blockdat:
	movem.l	d2-d3,-(sp)
	move.w	d0,d2			; d2.w <- block_x
	move.w	d1,d3			; d3.w <- block_y
	bsr	get_blockadr		; a2 <- block data base address
	
	lsl.b	#1,d3			; d3.w <- block_y*2
	move.w	d2,d1			; d1.w <- block_x
	add.w	d3,d1			; d1.w <- block_x+block_y*2
	add.w	d3,d1			; d1.w <- block_x+block_y*4
	add.w	d3,d1			; d1.w <- block_x+block_y*6
	lsl.b	#1,d1			; d1.w <- block data ofset address
	
	lsl.b	#2,d2			; d2.w <- block_x*4
	subq.b	#2*2,d3
	lsl.w	#7,d3			; d3.w <- block_y*4
	add.w	d2,d0
	add.w	d3,d0			; d0.w <- vram address
	movem.l	(sp)+,d2-d3
	rts

;---------------------------------------------------
;	左右どちらのフィールドなのか求める
;	input)	none
;	output)	eq <- 1 : left , 0 : right
;	modifies)	none
;---------------------------------------------------
get_fieldnum:
	push	d0-d1
	move.b	player(a0),d0
	move.b	player_flg,d1
	eor.b	d1,d0
	pop	d0-d1
	rts
	
;--------------------------------------------------
;	ブロックデータの先頭アドレスを求める
;	input)	none
;	output)	a2 <- block data address
;		d0.w <- vram address
;	modifies)	only a2,d0
;--------------------------------------------------
get_blockadr:
	movem.l	d1,-(sp)
	clr.w	d1
	move.b	player_flg,d1
	lsl.b	#1,d1
	or.b	player(a0),d1
	lsl.b	#3,d1
	
	movea.l	tbl_blockadr+0(pc,d1.w),a2
	movea.w	tbl_blockadr+4(pc,d1.w),d0
	movem.l	(sp)+,d1
	rts
	
tbl_blockadr:
	dc.l	block				; player0
	dc.w	ptn_a+(64*2+02)*2,0
	
	dc.l	block0				; player1
	dc.w	ptn_a+(64*2+26)*2,0
	
	dc.l	block				; player0 (flip)
	dc.w	ptn_a+(64*2+26)*2,0
	
	dc.l	block0				; player1 (flip)
	dc.w	ptn_a+(64*2+02)*2,0
	
;-------------------------------------------
;	ブロックの基本座標を求める
;	output)	d0.w <- x
;		d1.w <- y
;-------------------------------------------
get_blockloc:
	clr.w	d1
;	move.b	gamemode,d1
;	andi.b	#00000011b,d1
;	lsl.b	#1,d1
	or.b	player(a0),d1
	move.b	player_flg,d0
	eor.b	d0,d1
	lsl.b	#2,d1
	
	move.w	tbl_blockloc+0(pc,d1.w),d0
	move.w	tbl_blockloc+2(pc,d1.w),d1
	rts
	
tbl_blockloc:
	dc.w	128+16*1,	128+16		; scenario mode_a
	dc.w	128+16*13,	128+16		; scenario mode_b
	
	dc.w	128+16*1,	128+16		; battle   mode_a
	dc.w	128+16*13,	128+16		; battle   mode_b
	
	dc.w	128+16*1,	128+16		; endless  mode_a
	dc.w	128+16*13,	128+16		; endless  mode_b
	
	dc.w	128+16*1,	128+16		; mission  mode_a
	dc.w	128+16*13,	128+16		; mission  mode_b
	
;--------------------------------------------
;	カーバンクルの吹き出しＡＣＴ
;--------------------------------------------
	if	0
karfont_init:
	tst.b	dipsw_battle
	beq	nt_karfont_init			; ３回戦ではない
	
	cmpi.b	#1,gamemode
	bne	nt_karfont_init			; ２人対戦ではない
	
	tst.w	battle_cnt
	bne	nt_karfont_init			; １回目の対戦ではない
	
	movea.l	a1,a2
	
	lea	karfont,a1
	bsr	make_sact
	
	move.l	a2,table_sv(a1)
	move.b	#39,chrnum(a1)
	move.b	#18,typenum(a1)
	move.w	#64*4,count_0(a1)
	
nt_karfont_init:
	rts
	
karfont:
	movea.l	table_sv(a0),a1
	move.w	px_h(a1),px_h(a0)
	move.w	py_h(a1),py_h(a0)
	subi.w	#16,py_h(a0)
	
	subq.w	#1,count_0(a0)
	beq	kill_act
	
	move.b	count_0+1(a0),d0
	lsl.b	#2,d0
	andi.b	#10000000b,d0
	move.b	d0,chrstatus(a0)
	rts
	endif
	
;----------------------------------------------------------
;	カーバンクルがパフォーマンスするＡＣＴ初期化
;----------------------------------------------------------
kar_init:
	clr.w	karreq+0
	
	lea	kar,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.b	#10000000b,chrstatus(a1)
	move.b	#25,chrnum(a1)
	move.b	#9,typenum(a1)
	move.b	#$ff,angle(a1)		; chrnum0
	move.l	a2,table_sv(a1)
	
	clr.w	d0
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	lsl.b	#3,d0
	move.w	tbl_kar_init+0(pc,d0.w),px_h(a1)
	move.w	tbl_kar_init+2(pc,d0.w),py_h(a1)
	move.w	tbl_kar_init+2(pc,d0.w),scy(a1)
	move.l	tbl_kar_init+4(pc,d0.w),table_pc(a1)
	rts
	
tbl_kar_init:
	dc.w	128+8*24,	128+8*21
	dc.l	ptbl_kar_init0
	
	dc.w	128+8*20,	128+8*17
	dc.l	ptbl_kar_init0
	
	dc.w	128+8*20,	128+8*17+4
	dc.l	ptbl_kar_init1
	
	dc.w	128+8*20,	128+8*17
	dc.l	ptbl_kar_init1
	
;-----------------------------------------------------
;	カーバンクルがパフォーマンスするＡＣＴ
;-----------------------------------------------------
kar:
	cmpi.b	#1,gamemode
	bne	?nt0
	
	movea.l	table_sv(a0),a1
	movea.l	table_sv(a1),a2
	move.b	chrstatus+1(a1),d0
	or.b	chrstatus+1(a2),d0
	btst	#0,d0
	beq	?nt0
	rts
?nt0:
	bsr	act_next
	bsr	pat_set
	bcs	nt_kar
	
	move.b	keydt,d0
	or.b	keydt_b,d0
	andi.b	#11110000b,d0
	beq	?nt1
	clr.w	change_timer(a0)
?nt1:
	cmpi.b	#23,typenum(a0)		; 袋ぱん！
	beq	?nt
	rts
?nt:
	move.b	#_pan,d0
	jsr	sout
	
	movea.l	table_sv(a0),a1
	movea.l	table_sv(a1),a2
	move.w	tomeireq(a1),d0
	add.w	tomeireq(a2),d0
	cmpi.w	#6*6+1,d0
	bcc	nt_kar			; ハンデ戦では星なし
	
	bsr	star_init
	
nt_kar:
	movea.l	table_sv(a0),a1
	movea.l	table_sv(a1),a2
	bclr	#1,chrstatus+1(a1)
	bclr	#1,chrstatus+1(a2)
	
;------------------------------------------------ 本格的なパフォーマンス ;
kar_main:
	bsr	act_next
	
	tst.b	karreq+0
	bmi	kar_wait		; 待機命令
	
	move.b	pauseflg0,d0
	and.b	pauseflg1,d0
	bmi	kar_pause		; 眠る
	
	bsr	set_kary
	bsr	pat_set
	bcc	nt_kar0
	
	tst.w	count_0(a0)
	beq	?nt
	
	subi.w	#1,count_0(a0)
	move.l	table_sv(a0),d0
	move.l	d0,table_pc(a0)
	bra	nt_kar0
?nt:
	bsr	get_kar
	bsr	move_kar
	
	lsl.w	#2,d0
	lea	ptbl_kar,a1
	movea.l	(a1,d0.w),a2
	move.w	(a2)+,d0
	move.w	d0,count_0(a0)
	move.l	a2,table_pc(a0)
	move.l	a2,table_sv(a0)
	
nt_kar0:
	clr.w	d0
	move.b	typenum(a0),d0
	cmp.b	angle(a0),d0
	beq	nt_kar1
	
	move.b	d0,angle(a0)
	
	cmpi.b	#64,d0
	bcs	nt_kar1
	bne	?nt
	
;------------------------------------------------ じゃんぷ ;
	bset	#0,chrstatus+1(a0)
	move.w	#32,count_1(a0)
	bra	nt_kar1
	
;------------------------------------------------ 横移動 ;
?nt:
	subi.b	#65,d0
	lsl.b	#1,d0
	move.w	tbl_kar(pc,d0.w),d1
	add.w	d1,px_h(a0)
	bsr	set_karx
	
;------------------------------------------------ ;
nt_kar1:
	rts
	
tbl_kar:
	dc.w	-2,	2,	-4,	4
	
;-----------------------------------------
;	待機中のカーバンクルＡＣＴ
;-----------------------------------------
kar_wait:
	lea	kar_set,a1
	bsr	make_sact
	bcc	?nt
	clr.w	karreq
	bra	kar_main
?nt:
	move.l	a0,table_sv(a1)
	bsr	act_next
	
	tst.b	karreq+1
	beq	nt_kar_wait
	rts
	
nt_kar_wait:
	andi.b	#01111111b,chrstatus(a0)	; 消えて待つ
	bsr	act_next
	
	tst.b	karreq+1
	bne	?nt
	rts
?nt:
	ori.b	#10000000b,chrstatus(a0)
	bsr	act_next
	
	tst.b	karreq+1
	beq	kar_main
	rts
	
;-------------------------------------------------
;	待機中カーバンクルの座標設定ＡＣＴ
;-------------------------------------------------
kar_set:
	move.l	#ptbl_kar_set,table_pc(a0)
	bsr	act_next
	
	movea.l	table_sv(a0),a1
	bsr	pat_set
	bcs	?nt
	move.b	typenum(a0),typenum(a1)
	rts
?nt:
	move.b	#00000101b,chrstatus(a0)
	move.w	px_h(a1),px_h(a0)
	move.w	px_h(a1),angle(a0)		; 保存
	move.w	py_h(a1),py_h(a0)
	move.w	py_h(a1),dist(a0)		; 保存
	move.w	#-1,dy_h(a0)
	move.w	#10*$100,sdx(a0)
	move.w	#24*$100,sdy(a0)
	
	;cmpi.b	#10000000b,karreq+0
	;beq	?nt0
	;move.w	#-1,scx(a0)
?nt0:
	move.b	#_jump,d0
	jsr	sout
	bsr	act_next
	
	movea.l	table_sv(a0),a1
	bsr	chrmove
	bcs	nt_kar_set
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	rts
	
nt_kar_set:
	clr.b	karreq+1
	bsr	act_next
	
	tst.b	karreq+1
	bne	?nt
	rts
?nt:
	move.b	#00000101b,chrstatus(a0)
	move.w	angle(a0),px_h(a0)
	clr.l	dy_h(a0)
	move.w	#-1,scy(a0)
	move.w	#24*$100,sdy(a0)
	move.l	#?ptbl,table_pc(a0)
	bsr	act_next
	
	movea.l	table_sv(a0),a1
	bsr	chrmove
	bsr	pat_set
	move.b	typenum(a0),typenum(a1)
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),d0
	move.w	d0,py_h(a1)
	cmp.w	dist(a0),d0
	bcc	?nt0
	rts
?nt0:
	move.b	#13,typenum(a1)
	move.w	angle(a0),px_h(a1)
	move.w	dist(a0),py_h(a1)
	move.b	#$ff,angle(a1)
	clr.w	karreq
	
	move.b	#_land,d0
	bsr	sout
	bra	kill_act
	
?ptbl:
	dc.w	13+1*$100
	dc.w	36+1*$100
	dc.w	38+1*$100
	dc.w	37+1*$100
	dc.w	$ff00
	dc.l	?ptbl
	
ptbl_kar_set:
	dc.w	09+08*$100
	dc.w	12+18*$100
	dc.w	11+02*$100
	dc.w	13+01*$100
	dc.w	$fe00
	
;--------------------------------
;	眠るカーバンクル
;--------------------------------
kar_pause:
	lea	?act,a1
	bsr	make_sact
	bcs	kar_main
	
	move.l	a0,table_sv(a1)
	move.l	#?ptbl,table_pc(a1)
	bsr	act_next
	
	move.b	pauseflg0,d0
	and.b	pauseflg1,d0
	bpl	kar_main
	rts
?act:
	move.b	pauseflg0,d0
	and.b	pauseflg1,d0
	bpl	kill_act
	bsr	pat_set
	movea.l	table_sv(a0),a1
	move.b	typenum(a0),typenum(a1)
	rts
?ptbl:
	dc.w	43+20*$100
	dc.w	44+22*$100
	dc.w	43+24*$100
	dc.w	44+18*$100
	dc.w	43+21*$100
	dc.w	44+23*$100
	dc.w	$ff00
	dc.l	?ptbl
	
;----------------------------------------------------------
;	カーバンクルのパターンテーブル番号を求める
;----------------------------------------------------------
get_kar:
	eori.b	#00000010b,chrstatus+1(a0)
	btst	#1,chrstatus+1(a0)
	beq	nt_get_kar
	move.w	#30,d0
	rts
	
nt_get_kar:
	move.w	#30,d0
	move.w	#0,d1
	move.b	gamemode,d2
	andi.b	#00000011b,d2
	bne	?nt
	
	move.w	#30-8,d0
	move.w	#8,d1
?nt:
	jsr	rnd_max
	add.w	d1,d0
	rts
	
;-----------------------------------------
;	カーバンクル横移動の初期化
;-----------------------------------------
move_kar:
	cmpi.b	#4,d0
	bcs	?nt
	rts
?nt:
	move.l	#kar_speed,d1
	btst	#0,d0
	beq	?nt0
	neg.l	d1
?nt0:
	move.l	d1,dx_h(a0)
	move.b	#10000010b,chrstatus(a0)
	rts
	
;--------------------------------------
;	カーバンクルのｘ座標設定
;--------------------------------------
set_karx:
	cmpi.w	#128+8*17,px_h(a0)
	bcc	?nt
	move.w	#128+8*17,px_h(a0)
?nt:
	cmpi.w	#128+8*23+1,px_h(a0)
	bcs	?nt0
	move.w	#128+8*23,px_h(a0)
?nt0:
	rts
	
;--------------------------------------
;	カーバンクルのｙ座標設定
;--------------------------------------
set_kary:
	btst	#0,chrstatus+1(a0)
	bne	?nt
	rts
?nt:
	move.w	count_1(a0),d0
	lsl.b	#2,d0
	ori.b	#10000000b,d0
	
	move.w	#24*$100,d1
	jsr	sin
	swap	d2
	add.w	scy(a0),d2
	move.w	d2,py_h(a0)
	subq.w	#1,count_1(a0)
	bmi	?nt0
	rts
?nt0:
	bclr	#0,chrstatus+1(a0)
	rts
	
;-------------------------------
;	星のＡＣＴ初期化
;-------------------------------
star_init:
	clr.w	gamecnt
	
	move.w	#32-1,d0
	
;------------------------------------------------ ;
lp_star_init:
	lea	star,a1
	bsr	make_act
	bcs	?nt
	
	move.b	#10000011b,chrstatus(a1)
	move.b	#6,chrnum(a1)
	move.b	#14,typenum(a1)
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	#-1,scy(a1)
	move.w	#32*$100,sdy(a1)
	
	movem.l	d0,-(sp)
	lsl.b	#3,d0			; d0.b <- angle
	move.b	d0,d3			; d3.b <- angle
	move.w	#$c0,d0
	jsr	rnd_max
	add.w	#$280,d0
	move.w	d0,d1			; d1.w <- dist
	move.b	d3,d0
	
	jsr	sin
	move.l	d2,dx_h(a1)
	addi.b	#5,d0
	jsr	cos
	move.l	d2,dy_h(a1)
	move.w	#20,count_0(a1)
	movem.l	(sp)+,d0
?nt:
	dbra	d0,lp_star_init
	rts
	
;------------------------
;	星のＡＣＴ
;------------------------
star:
	bsr	chrmove
	bcs	kill_act
	subi.w	#1,count_0(a0)
	;beq	?nt
	rts
?nt:
	move.b	#10000111b,chrstatus(a0)
	bsr	act_next
	
	bsr	chrmove
	bcs	kill_act
	rts
	
;---------------------------------------
;	敵キャラの顔ＡＣＴ初期化
;---------------------------------------
face_init0:
	move.w	#1,end_flg			; set flg
	move.w	#ptn_a+128*(36+9)+4*2,d3 	;表示位置 
	move.w	#$c000,d2

	cmpi.b	#12,monster			; robotonic ?
	beq.s	face_robo

	move.w	#$2000*3,d0
	bra	nt_face_init
face_init:
face_init1:
	move.w	#0,end_flg
	move.w	#ptn_a+128*12+15*2,d3 	;表示位置 
	move.w	#$e000,d2
face_robo:
	move.w	#$2000*4,d0
;	bra	nt_face_init
	
nt_face_init:
	move.b	#0,dummy			; init dummy
	movem.l	d2-d3/a0,-(sp)
	clr.w	d1
	move.b	monster,d1
	lsl.w	#2,d1
	lea	tbl_face_bit,a0
	movea.l	(a0,d1.w),a0
	di
	jsr	bitdev			; ＣＧデータを展開
	ei
	movem.l	(sp)+,d2-d3/a0
	clr.w	facereq			; 普通の顔
	lea	face_us,a1		; map change
	bsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.w	#0,count_1(a1)
	lsr.w	#5,d0			; cell top number
	move.w	d0,count_2(a1)		; save top number
	move.w	d2,px_h(a1)		; end or game flg
	move.w	d3,px_l(a1)		; put position
	move.b	#00000000b,chrstatus(a1)	; sprite off
	bsr	face_col_set2		; color をセット
	move.l	a1,a2			; push leader adddress
	bsr	special_act		; 各キャラの特別のアクションのアクト
?nt:
	rts

face_us:
	move.w	#$ffff,count_0(a0)
	bsr	act_next
?nt:
	tst.b	end_flg
	beq.s	?ok
	jmp	kill_act
?ok:
	move.w	facereq,d0
	cmp.w	count_0(a0),d0
	beq	?nt_face
	move.w	d0,count_0(a0)		; status number

	lea	tbl_face_us,a1
	clr.w	d1
	move.b	monster,d1		; monster number
	lsl.w	#2,d1
	movea.l	(a1,d1.w),a1
	add.w	count_1(a0),d0		; pattern number
	lsl.w	#2,d0
	move.l	(a1,d0.w),a1
	move.l	a1,table_pc(a0)
	clr.b	change_timer(a0)
?nt_face:
	tst.b	change_timer(a0)	; change time ?
	beq.s	?set_face
	subq.b	#1,change_timer(a0)
	rts

?set_face:
	movea.l	table_pc(a0),a2
	move.w	(a2)+,d0
	bge.s	?set_f2

	lea	tbl_face_us,a2
	clr.w	d0
	move.b	monster,d0		; monster number
	lsl.w	#2,d0
	movea.l	(a2,d0.w),a2
	move.w	count_0(a0),d0
	lsl.w	#2,d0
	move.l	(a2,d0.w),a2		; top of table
	move.w	(a2)+,d0
	move.b	#$ff,count_3(a0)	; init counter
?set_f2:
	addi.b	#1,count_3(a0)		; 何番目の顔か
	move.b	d0,change_timer(a0)
	move.l	(a2)+,a1		; map top address
	move.l	a2,table_pc(a0)
	move.l	a0,-(sp)
	move.w	count_2(a0),d0		;base cell
	move.w	px_h(a0),d1
	or.w	d1,d0			; pri & color
	move.w	#10-1,d1		; H size
	move.w	#7-1,d2			; V size
	move.l	a1,a2
	movea.l	#0,a1
	move.w	px_l(a0),a1		; 表示位置
	move.l	a2,a0
	di
	jsr	mapdevr_box
	ei
	move.l	(sp)+,a0
	rts

;------------------------------------ 顔のカラーのセット
face_col_set:
	clr.l	d0
	move.b	monster,d0
	move.b	tbl_face_col(pc,d0.w),d0
	lsl.w	#5,d0			; * $20
	lea	tbl_palette,a2
	adda.l	d0,a2
	move.b	#3,d0			; color bank 3
	jmp	restore

face_col_set2:
	clr.l	d0
	move.b	monster,d0
	move.b	tbl_face_col(pc,d0.w),d0
	lsl.w	#5,d0			; * $20
	lea	tbl_palette,a2
	adda.l	d0,a2
	move.w	px_h(a1),d0
	rol.w	#3,d0
	andi.b	#00000011,d0
	jmp	restore

;--------------------------------------------------------------------
;		ＵＳＡ版のカラーテーブル
;--------------------------------------------------------------------
tbl_face_col:
	dc.b	42,43,45,68,42,46,47,44,48,67,60,42,63,42,62,64

;--------------------------------------------------------------------
;		ＵＳＡ版のビットマップテーブル
;--------------------------------------------------------------------
tbl_face_bit:
	dc.l	bgk_scr,	bgk_fra,	bgk_dyn,	bgk_arm
	dc.l	bgk_scr,	bgk_gro,	bgk_dav,	bgk_coc
	dc.l	bgk_spi,	bgk_sir,	bgk_dra,	bgk_scr
	dc.l	bgk_rtn,	bgk_scr,	bgk_hum,	bgk_skw

;--------------------------------------------------------------------
;		ＵＳＡ版のパターンチェンジテーブル
;--------------------------------------------------------------------

ptbl	macro	_d0,_d1
	dc.w	_d0
	dc.l	_d1
	endm

tbl_face_us:
	dc.l	ptbl_scr,	ptbl_fra,	ptbl_dyn,	ptbl_arm
	dc.l	ptbl_scr,	ptbl_gro,	ptbl_dav,	ptbl_coc
	dc.l	ptbl_spi,	ptbl_sir,	ptbl_dra,	ptbl_scr
	dc.l	ptbl_rtn,	ptbl_scr,	ptbl_hum,	ptbl_skw
;	dc.l	ptbl_ske,	ptbl_tara,	ptbl_zon,	ptbl_dra
;	dc.l	ptbl_nas,	ptbl_wit,	ptbl_sco,	ptbl_hap
;	dc.l	ptbl_zoh,	ptbl_she,	ptbl_min,	ptbl_lul
;	dc.l	ptbl_sat,	ptbl_mumy,	ptbl_pote,	ptbl_pano
;	dc.l	bg20

;----------------------------------------------- スクラッチ
ptbl_scr:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	50,k_scr_00
	ptbl	25,k_scr_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	50,k_scr_02
	ptbl	15,k_scr_03
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	50,k_scr_04
	ptbl	15,k_scr_05
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_scr_06
	dc.b	$ff
;---------------------------------------- フランクリー
ptbl_fra:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	20,k_fra_00
	ptbl	20,k_fra_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	50,k_fra_02
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	10,k_fra_03
	ptbl	10,k_fra_04
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_fra_05
	dc.b	$ff

;---------------------------------------- ココナッツ
ptbl_coc:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	70,k_coc_00
	ptbl	 8,k_coc_01
	ptbl	12,k_coc_00
	ptbl	 8,k_coc_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	50,k_coc_02
	ptbl	30,k_coc_03
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	4,k_coc_04
	ptbl	4,k_coc_05
	ptbl	4,k_coc_06
	ptbl	4,k_coc_05
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_coc_07
	dc.b	$ff

;---------------------------------------- ダイナマイト
ptbl_dyn:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	20,k_dyn_00
	ptbl	20,k_dyn_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	4,k_dyn_02
	ptbl	4,k_dyn_03
	ptbl	4,k_dyn_04
	ptbl	5,k_dyn_05
	ptbl	5,k_dyn_06
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	4,k_dyn_07
	ptbl	4,k_dyn_08
	ptbl	4,k_dyn_09
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_dyn_10
	dc.b	$ff

;---------------------------------------- グラウンダー
ptbl_gro:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	120,k_gro_00
	ptbl	4,k_gro_01
	ptbl	7,k_gro_02
	ptbl	4,k_gro_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	60,k_gro_03
	ptbl	10,k_gro_04
	ptbl	10,k_gro_03
	ptbl	10,k_gro_04
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	15,k_gro_05
	ptbl	80,k_gro_06
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_gro_07
	dc.b	$ff

;---------------------------------------- スパイク
ptbl_spi:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	80,k_spi_00
	ptbl	5,k_spi_01
	ptbl	8,k_spi_02
	ptbl	5,k_spi_01
	ptbl	120,k_spi_00
	ptbl	4,k_spi_01
	ptbl	6,k_spi_02
	ptbl	4,k_spi_01
	ptbl	5,k_spi_00
	ptbl	4,k_spi_01
	ptbl	6,k_spi_02
	ptbl	4,k_spi_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	100,k_spi_03
	ptbl	12,k_spi_04
	ptbl	12,k_spi_03
	ptbl	12,k_spi_04
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	90,k_spi_05
	ptbl	10,k_spi_06
	ptbl	6,k_spi_05
	ptbl	10,k_spi_06
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_spi_07
	dc.b	$ff

;---------------------------------------- デビー
ptbl_dav:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	120,k_dav_00
	ptbl	8,k_dav_01
	ptbl	8,k_dav_00
	ptbl	8,k_dav_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	8,k_dav_02
	ptbl	8,k_dav_03
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	10,k_dav_04
	ptbl	10,k_dav_05
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_dav_06
	dc.b	$ff

;---------------------------------------- ドラゴン　ブレス
ptbl_dra:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	90,k_dra_00
	ptbl	8,k_dra_01
	ptbl	5,k_dra_02
	ptbl	8,k_dra_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	70,k_dra_03
	ptbl	20,k_dra_04
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	60,k_dra_05
	ptbl	5,k_dra_06
	ptbl	5,k_dra_07
	ptbl	5,k_dra_06
	ptbl	5,k_dra_07
	ptbl	5,k_dra_06
	ptbl	5,k_dra_07
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_dra_08
	dc.b	$ff

;---------------------------------------- ハンプティ
ptbl_hum:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	60,k_hum_00
	ptbl	20,k_hum_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	120,k_hum_04
	ptbl	5,k_hum_05
	ptbl	3,k_hum_06
	ptbl	5,k_hum_05
	ptbl	6,k_hum_04
	ptbl	7,k_hum_07
	ptbl	6,k_hum_04
	ptbl	5,k_hum_05
	ptbl	3,k_hum_06
	ptbl	5,k_hum_05
	ptbl	5,k_hum_04
	ptbl	5,k_hum_07
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	9,k_hum_11
	ptbl	8,k_hum_12
	ptbl	7,k_hum_13
	ptbl	7,k_hum_12
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_hum_17
	dc.b	$ff

;----------------------------------------------- ロボトニック
ptbl_rtn:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	80,k_rtn_00
	ptbl	5,k_rtn_01
	ptbl	5,k_rtn_02
	ptbl	5,k_rtn_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	8,k_rtn_03
	ptbl	8,k_rtn_04
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	5,k_rtn_05
	ptbl	5,k_rtn_06
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_rtn_07
	dc.b	$ff
;----------------------------------------------- スクイール
ptbl_skw:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	58,k_skw_00
	ptbl	5,k_skw_01
	ptbl	5,k_skw_02
	ptbl	5,k_skw_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	9,k_skw_03
	ptbl	8,k_skw_04
	ptbl	9,k_skw_03
	ptbl	8,k_skw_05
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	5,k_skw_06
	ptbl	5,k_skw_07
	ptbl	5,k_skw_08
	ptbl	6,k_skw_09
	ptbl	7,k_skw_10
	ptbl	5,k_skw_11
;	ptbl	5,k_skw_12
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_skw_12
	dc.b	$ff
;----------------------------------------------- サー
ptbl_sir:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	7,k_sir_00
	ptbl	7,k_sir_01
	ptbl	7,k_sir_02
	ptbl	7,k_sir_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	9,k_sir_03
	ptbl	9,k_sir_04
	ptbl	9,k_sir_05
	ptbl	9,k_sir_04
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	5,k_sir_06
	ptbl	5,k_sir_07
	ptbl	5,k_sir_08
	ptbl	5,k_sir_07
	dc.b	$ff
?lose:					; 負けた
	ptbl	8,k_sir_12
	ptbl	8,k_sir_13
	ptbl	8,k_sir_14
	ptbl	8,k_sir_13
	dc.b	$ff

;----------------------------------------------- アームズ
ptbl_arm:
	dc.l	?nml,		?happy,		?sadd,		?lose
	
?nml:					; 通常
	ptbl	40,k_arm_00
	ptbl	4,k_arm_01
	ptbl	8,k_arm_02
	ptbl	4,k_arm_01
	dc.b	$ff
?happy:					; うれしい
	ptbl	8,k_arm_03
	ptbl	4,k_arm_04
	ptbl	8,k_arm_05
	ptbl	4,k_arm_04
	dc.b	$ff
?sadd:					; 悲しい
	ptbl	8,k_arm_06
	ptbl	8,k_arm_07
	dc.b	$ff
?lose:					; 負けた
	ptbl	50,k_arm_08
	dc.b	$ff

;---------------------------------------------------------
;			各キャラの特別のアクションのアクト
;---------------------------------------------------------

special_act:
	move.b	gamemode,d0
	andi.b	#00000011b,d0		; scinario mode ?
	beq	?nt
	rts
?nt:
	clr.l	d0
	move.b	monster,d0
	lsl.w	#2,d0			; * 4
	movea.l	tbl_special(pc,d0.w),a1
	jmp	(a1)

tbl_special:
	dc.l	sp_scr,	sp_fra,	sp_dyn,	sp_arm
	dc.l	sp_scr,	sp_scr,	sp_scr,	sp_coc
	dc.l	sp_scr,	sp_sir,	sp_scr,	sp_scr
	dc.l	sp_scr,	sp_scr,	sp_hum,	sp_scr

;---------------------------------------------------------
;			スクラッチ＆ダイナマイト（何もない）
;---------------------------------------------------------
sp_scr:	
sp_dyn:	
	rts
;---------------------------------------------------------
;			フランクリー（スパーク）
;---------------------------------------------------------
sp_fra:
	move.l	a0,-(sp)		; push
	move.w	#$0f0*$20,d0		; VRAM address
	lea	bgk_fra_s,a0
	di
	jsr	bitdev			; ＣＧデータを展開
	ei
	move.l	(sp)+,a0		; pop
	moveq.l	#6-1,d0			; loop counter
	lea	spark_tbl,a2
?lp:
	lea	spark,a1
	jsr	make_sact
	bcs.s	?nt0
	move.w	(a2)+,px_h(a1)		; position
	move.w	(a2)+,py_h(a1)
	move.w	(a2)+,count_2(a1)	; x speed
	move.w	(a2)+,count_3(a1)	; y
	move.b	#44,chrnum(a1)
	move.b	(a2)+,typenum(a1)
	move.b	(a2)+,count_1(a1)	; ID number
	tst.w	end_flg
	beq.s	?nt0
	subi.w	#_sax,px_h(a1)
	subi.w	#_say,py_h(a1)
	addi.b	#4,typenum(a1)
?nt0:
	dbra	d0,?lp
	rts
spark:
	tst.b	end_flg
	beq.s	?ok
	jmp	kill_act
?ok:
	move.w	facereq,d0
	cmpi.w	#1,d0		; 勝ちそう
	beq.s	?nt
	move.b	#00000000b,chrstatus(a0) ; not put
	move.b	#0,change_timer(a0)	; init timer
	rts

?nt:
	tst.b	change_timer(a0)
	beq.s	init_spark
	tst.b	count_0(a0)
	beq.s	spark_move
	subi.b	#1,count_0(a0)
	rts
	.global	spark_move
spark_move:
	move.w	count_2(a0),d0
	add.w	d0,px_h(a0)
	move.w	count_3(a0),d0
	add.w	d0,py_h(a0)
	subi.b	#1,change_timer(a0)
	move.b	#10000000b,chrstatus(a0) ; put
	rts

init_spark:			; spark の初期化
	lea	spark_tbl,a1
	clr.w	d0
	move.b	count_1(a0),d0	; ID number
	adda.w	d0,a1		; tbl top address
	move.w	(a1)+,px_h(a0)	; 初期値をセット
	move.w	(a1),py_h(a0)
	move.b	#10,change_timer(a0) ; move counter
	move.b 	table_pc(a0),d0
	move.b	spark_timer(pc,d0.w),d1
	move.b	d1,count_0(a0)	; wait timer
	addi.b	#1,d0
	andi.b	#00000111b,d0
	move.b	d0,table_pc(a0)
	move.b	#00000000b,chrstatus(a0) ; not put
	tst.w	end_flg
	beq.s	?nt0
	subi.w	#_sax,px_h(a0)
	subi.w	#_say,py_h(a0)
?nt0:
	rts

spark_timer:
	dc.b	24,48,2,23,32,5,20,26		; sparkのwait

sp_tbl	macro	_xp,_yp,_xsp,_ysp,_pt,_id
	dc.w	_xp		; x start position
	dc.w	_yp		; y 
	dc.w	_xsp		; x move speed
	dc.w	_ysp		; y
	dc.b	_pt		; pattern number
	dc.b	_id		; my ID number
	endm

spark_tbl:
	sp_tbl	_mx+9, _my+2, 2,-2,1,0*10
	sp_tbl	_mx-3, _my-1,-2,-2,0,1*10
	sp_tbl	_mx-5,_my+22,-2, 2,1,2*10
	sp_tbl	_mx+78,_my+0, 2,-2,1,3*10
	sp_tbl	_mx+65,_my+3,-2,-2,2,4*10
	sp_tbl	_mx+74,_my+24, 1,2,3,5*10

;---------------------------------------------------------
;			ココナッツ（点滅）
;---------------------------------------------------------
sp_coc:
	lea	flash,a1
	jsr	make_sact

	rts

flash:
	jsr	act_next
	tst.b	end_flg
	beq.s	?ok
	jmp	kill_act
?ok:
	move.w	facereq,d0
	cmp.b	count_2(a0),d0		; same old ?
	beq.s	?same
	move.w	#0,count_0(a0)		; init counter
	move.b	d0,count_2(a0)		; new req num
?same:
	lsl.w	#2,d0
	movea.l	flash_tbl(pc,d0.w),a1
	jmp	(a1)

flash_tbl:
	dc.l	?fl_nml,?fl_win,?fl_lose,?fl_end

?fl_lose:
	tst.b	dummy
	bne.s	?now_pinch
	addq.b	#1,count_0(a0)
	clr.l	d0
	move.b	count_0(a0),d0	; counter
	move.b	d0,d1
	andi.b	#00000011b,d1
	beq.s	?fl_2
?now_pinch:
	rts
?fl_2:
	andi.b	#00011100b,d0
	cmpi.b	#00011000b,d0
	bne	?ok_2
	move.b	#0,d0
	move.b	d0,count_0(a0)		; init counter
?ok_2:
	lea	lose_coc,a1
	bra.s	?col_set
?fl_win:
	tst.b	change_timer(a0)
	beq.s	?win_set
	subi.b	#1,change_timer(a0)
	rts

?win_set:
	move.b	#1,change_timer(a0)	; init timer
	move.w	count_0(a0),d0	; counter
	addi.w	#1,d0
	cmpi.w	#18,d0
	bne.s	?win_2
	clr.w	d0
?win_2:
	move.w	d0,count_0(a0)		; next counter
	lsl.w	#2,d0
	lea	win_coc,a1
?col_set:
	adda.w	d0,a1
	bra.s	?fl_set

?fl_nml:
	lea	nml_coc,a1
?fl_set:
	tst.w	end_flg
	beq.s	?nt0
	move.w	(a1)+,palbuf+32*2+2*10 ; normal color
	move.w	(a1),palbuf+32*2+2*12 ; normal color
	move.b	#2,d0
	lea	palbuf+32*2,a2
	jmp	restore

?nt0:
	move.w	(a1)+,palbuf+32*3+2*10 ; normal color
	move.w	(a1),palbuf+32*3+2*12 ; normal color
	move.b	#3,d0
	lea	palbuf+32*3,a2
	jmp	restore
?fl_end:
	jmp	face_col_set

nml_coc:
	dc.w	$08e,$6ce
lose_coc:
	dc.w	$8ce,$eee
	dc.w	$46a,$68c
	dc.w	$024,$024
	dc.w	$00e,$00e
	dc.w	$008,$008
	dc.w	$002,$002
win_coc:
	dc.w	$024,$024,$024,$024,$048,$048,$26a,$26a
	dc.w	$26a,$48c,$48c,$6ae,$6ae,$8ce,$8ce,$aee
	dc.w	$8ce,$eee,$8ce,$eee,$8ce,$eee,$8ce,$eee
	dc.w	$8ce,$aee,$6ae,$8ce,$48c,$6ae,$26a,$48c
	dc.w	$26a,$26a,$048,$048

;---------------------------------------------------------
;			ハンプティ（スパーク）
;---------------------------------------------------------
sp_hum:
	lea	h_spark,a1
	jsr	make_sact
	bcs.s	?nt0
	move.w	#_mx+10,px_h(a1)	; position
	move.w	#_my+6,py_h(a1)
	move.b	#45,chrnum(a1)
	move.b	#0,typenum(a1)
	move.b	#00000000b,chrstatus(a1)
	move.l	a2,table_sv(a1)
	tst.w	end_flg
	beq.s	?nt0
	subi.w	#_sax,px_h(a1)
	subi.w	#_say,py_h(a1)
	addi.b	#8,typenum(a1)
	move.b	#4,count_2(a1)
?nt0:
	rts
h_spark:
	tst.b	end_flg
	beq.s	?ok0
	jmp	kill_act
?ok0:
	move.w	facereq,d0
	cmp.b	count_3(a0),d0	; モードが変わっていないか
	beq.w	?check		; yes
	move.b	d0,count_3(a0)
	lsl.w	#2,d0
	movea.l	?hum_init(pc,d0.w),a1
	jmp	(a1)

?hum_init:
	dc.l	?nml_init,?win_init,?lose_init,?end_init

?nml_init:
	move.b	#0,typenum(a0)
	move.w	#0,count_0(a0)	; init counter
	move.w	#0,count_1(a0)
	move.w	#0,count_2(a0)
	move.w	#_mx+10,px_h(a0)	; position
	move.w	#_my+6,py_h(a0)
	tst.w	end_flg
	beq.s	?ntn
	subi.w	#_sax,px_h(a1)
	subi.w	#_say,py_h(a1)
	addi.b	#4,typenum(a1)
?ntn:
	rts
?lose_init:
	move.b	#0,change_timer(a0)
	move.l	#?ptbl_fin,table_pc(a0)
	move.w	#_mx+51,px_h(a0)	; position
;	move.w	#_my+25,py_h(a0)
	move.w	#_my+26,py_h(a0)
	rts
?win_init:
?end_init:
	move.l	table_sv(a0),a1
	move.b	#0,count_3(a1)		; init
	move.b	#00000000b,chrstatus(a0) ; not put
	rts

?check:
	lsl.w	#2,d0
	movea.l	?hum_tbl(pc,d0.w),a1
	jmp	(a1)

?hum_tbl:
	dc.l	?hum_nml,?hum_win,?hum_lose,?hum_end

?hum_end:
	rts

?hum_nml:
	tst.b	count_2(a0)
	beq.s	?nt
	subi.b	#1,count_2(a0)		; wait
	move.b	#00000000b,chrstatus(a0) ; not put
	rts
?nt:
	move.b	#10000000b,chrstatus(a0) ; put
	addi.b	#1,change_timer(a0)
	cmpi.b	#3,change_timer(a0)
	bne.s	?normal_2
	eori.b	#1,typenum(a0)		; pattern の切り替え
	move.b	#0,change_timer(a0)	
?normal_2:
	tst.b	count_1(a0)		; 右左どちらに動くか
	beq	?left
	tst.w	end_flg
	beq.s	?ntn2
	cmpi.w	#_mx+12-_sax,px_h(a0)
	ble.s	?cge	
	subi.w	#6,px_h(a0)
	rts

?ntn2:
	cmpi.w	#_mx+12,px_h(a0)
	ble.s	?cge	
	subi.w	#6,px_h(a0)
	rts
?left:
	tst.w	end_flg
	beq.s	?left2
	cmpi.w	#_mx+36-_sax,px_h(a0)
	bgt.s	?cge	
	addi.w	#6,px_h(a0)
	rts
?left2:
	cmpi.w	#_mx+36,px_h(a0)
	bgt.s	?cge	
	addi.w	#6,px_h(a0)
	rts
?cge:
	move.b	#00000000b,chrstatus(a0) ; not put
	jsr	rnd
	andi.b	#00111111b,d0
	move.b	d0,count_2(a0)
	andi.b	#00000001b,d0
	beq.s	?left_start
	tst.w	end_flg
	beq.s	?right_1
	move.w	#_mx+36-_sax,px_h(a0)
	move.b	#1,count_1(a0)
	rts

?right_1:
	move.w	#_mx+36,px_h(a0)
	move.b	#1,count_1(a0)
	rts
?left_start:
	tst.w	end_flg
	beq.s	?left_1
	move.w	#_mx+12-_sax,px_h(a0)
	move.b	#1,count_1(a0)
	rts
?left_1:
	move.w	#_mx+12,px_h(a0)
	move.b	#0,count_1(a0)
	rts

?hum_lose:
	move.b	#10000000b,chrstatus(a0) ; put
	jsr	pat_set
	rts

?ptbl_fin:
	dc.w	5+120*$100
	dc.w	6+5*$100
	dc.w	7+6*$100
	dc.w	6+8*$100
	dc.w	5+9*$100
	dc.w	6+5*$100
	dc.w	7+6*$100
	dc.w	6+8*$100
	dc.w	$ff00
	dc.l	?ptbl_fin
	
?hum_win:
	move.l	table_sv(a0),a1
	move.b	count_3(a1),d0
	cmpi.b	#2,d0			; 角が当たっている
	beq.s	?hum_win2
	cmpi.b	#8,d0
	beq.s	?hum_win2
	move.b	#0,count_0(a0)
	rts
?hum_win2:
	tst.b	count_0(a0)		; すでにセットされている
	beq.s	?hum_winset
	rts

?hum_winset:
	move.b	#1,count_0(a0)		; set flg
	lea	?hum_wintbl,a2
	move.w	#3-1,d0			; counter
?win_lp:
	lea	?act,a1
	jsr	make_sact
	bcs.s	?nt2

	move.w	(a2)+,count_2(a1)	; xspeed
	move.w	(a2)+,count_3(a1)	; yspeed
	move.b	#10,count_1(a1)		; move counter
	move.b	#45,chrnum(a1)
	move.b	#2,typenum(a1)
	add.b	d0,typenum(a1)		; set typenum
	move.w	(a2)+,px_h(a1)
	move.w	#_my+2,py_h(a1)
	move.b	#10000000b,chrstatus(a1) ; put
	tst.w	end_flg
	beq.s	?nt2
	subi.w	#_sax,px_h(a1)
	subi.w	#_say,py_h(a1)
	addi.b	#8,typenum(a1)
?nt2:
	dbra	d0,?win_lp
	rts

?act:
	subi.b	#1,count_1(a0)
	bne.s	?win_move
	jmp	kill_act		; end

?win_move:
	move.w	count_2(a0),d0
	add.w	d0,px_h(a0)
	move.w	count_3(a0),d0
	add.w	d0,py_h(a0)
	rts

?hum_wintbl:
	dc.w	$2,$fffe,_mx+45
	dc.w	$0,$fffc,_mx+35
	dc.w	$fffe,$fffe,_mx+25

;---------------------------------------------------------
;			サーの顔（カラー＆目パチ）
;---------------------------------------------------------
sp_sir:
	lea	sir_kao,a1
	jsr	make_sact
	bcs.s	?nt0
	move.w	#_mx+24,px_h(a1)		; position
	move.w	#_my+8,py_h(a1)
	move.b	#47,chrnum(a1)
	move.b	#0,typenum(a1)
	move.b	#00000000b,chrstatus(a1)
	move.b	#50,change_timer(a1)
	lea	sir_col,a1
	jsr	make_sact
	bcs.s	?nt0
	move.b	#17,change_timer(a1)
	move.b	#00000000b,chrstatus(a1)
?nt0:
	rts
sir_kao:
	tst.b	end_flg
	beq.s	?ok0
	jmp	kill_act
?ok0:
	cmpi.w	#2,facereq		; 負けそう
	beq.s	?nt
	move.b	#00000000b,chrstatus(a0) ; not put
	move.b	#50,change_timer(a0)	; init timer
	move.b	#0,typenum(a0)
	rts

?nt:
	move.b	#10000000b,chrstatus(a0) ; not put
	subi.b	#1,change_timer(a0)
	beq.s	?set
	rts

?set:
	addi.w	#1,count_0(a0)
	move.w	count_0(a0),d1
	andi.w	#11b,d1
	beq.s	?zero
	moveq	#5,d0
	move.b	#2,typenum(a0)
	andi.b	#1,d1
	beq.s	?set2
	move.b	#6,d0
	move.b	#1,typenum(a0)
	bra.s	?set2
?zero:
	move.b	#0,typenum(a0)
	jsr	rnd
	andi.b	#111111b,d0
?set2:
	move.b	d0,change_timer(a0)	; new timer
	rts

sir_col:
	jsr	act_next
	tst.b	end_flg
	beq.s	?ok0
	jmp	kill_act
?ok0:
	tst.b	dummy
	bne.s	?now_pinch
	subi.b	#1,change_timer(a0)
	beq.s	?set_new
?now_pinch:
	rts

?set_new:
	move.w	count_0(a0),d1
	addi.b	#1,d1
	andi.b	#00000111b,d1
	move.w	d1,count_0(a0)		; new position	
	move.w	facereq,d0
	cmpi.b	#3,d0			; 負けた
	bne.s	?not_end
	lea	sir_col_t+4,a1	
	bra.s	?set_col
?not_end:
	lsl.w	#3,d0			; * 8
	add.w	d1,d0
	move.b	col_tbl(pc,d0.w),d0	; new timer
	move.b	d0,change_timer(a0)	; set new timer
	lsl.w	#2,d1			; * 4
	lea	sir_col_t,a1	
	adda.w	d1,a1
?set_col:
	tst.w	end_flg
	beq.s	?nt0
	move.w	(a1)+,palbuf+32*2+2*13	; set new color
	move.w	(a1),palbuf+32*2+2*2
	move.b	#2,d0
	lea	palbuf+32*2,a2
	jmp	restore
?nt0:
	move.w	(a1)+,palbuf+32*3+2*13	; set new color
	move.w	(a1),palbuf+32*3+2*2
	move.b	#3,d0
	lea	palbuf+32*3,a2
	jmp	restore

col_tbl:
	dc.b	17,8,10,12,14,5,5,5	; normal
	dc.b	5,5,5,5,5,2,2,2		; win
	dc.b	2,2,2,2,2,2,2,2		; lose
	dc.b	17,8,10,12,14,5,5,5	; end

sir_col_t:
	dc.w	$2ac,$4ee,$08a,$0cc,$068,$0aa,$046,$088
	dc.w	$024,$066,$046,$088,$068,$0aa,$08a,$0cc

;---------------------------------------------------------
;			アームズの顔（カラー点滅）
;---------------------------------------------------------
sp_arm:
	lea	arm_col,a1
	jsr	make_sact
	bcs.s	?nt0
	move.b	#1,change_timer(a1)
?nt0:
	rts
arm_col:
	jsr	act_next
arm_col2:
	tst.b	end_flg
	beq.s	?ok0
	jmp	kill_act
?ok0:
	tst.b	dummy
	bne.s	?now_pinch
	subi.b	#1,change_timer(a0)
	beq.s	?set_new
?now_pinch:
	rts

?set_new:
	move.w	facereq,d0
	cmp.b	count_2(a0),d0		; same old ?
	beq.s	?same
	move.w	#0,count_0(a0)		; init counter
	move.b	d0,count_2(a0)		; new req num
?same:
	cmpi.b	#3,d0			; 負けた
	beq.s	?end
	move.b	#14,d1
	move.b	#6,d2			; int
	lea	normal_col,a1
	tst.b	d0
	beq.s	?normal
	lea	other_col,a1
	move.b	#4,d1
	move.b	#4,d2
?normal:
	move.w	count_0(a0),d0
	addi.b	#1,d0
	cmp.b	d1,d0			; limit check
	bne.s	?ok
	move.b	#0,d0
?ok:
	move.w	d0,count_0(a0)		; new position	
	add.w	d0,d0			; d0 * 2
	adda.w	d0,a1			; color address
	bra.s	?not_end
?end:
	lea	end_col,a1	
	move.b	#0,d2
?not_end:
	move.b	d2,change_timer(a0)
	tst.w	end_flg
	beq.s	?nt0
	move.w	(a1),palbuf+32*2+2*14	; set new color
	move.b	#2,d0
	lea	palbuf+32*2,a2
	jmp	restore
?nt0:
	move.w	(a1),palbuf+32*3+2*14	; set new color
	move.b	#3,d0
	lea	palbuf+32*3,a2
	jmp	restore

normal_col:
	dc.w	$046,$048,$26a,$48c,$6ae,$8ce,$aee,$eee
	dc.w	$aee,$8ce,$6ae,$48c,$26a,$048
other_col:
	dc.w	$eee,$8ce,$48c,$046
end_col:
	dc.w	$0ee

