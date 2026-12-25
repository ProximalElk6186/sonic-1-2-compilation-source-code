;==============================
;	ルール説明デモ
;==============================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	public	explain_init,	set_color_sequence0
	
	extern	print_init
	extern	set_overact
	extern	value_init,	change_tomei
	extern	get_point,	put_point,	get_score,	add_score
	extern	get_leveldat,	put_puyo,	tomei_init,	puyo_init
	extern	make_act,	make_sact,	kill_act
	extern	act_for,	act_next,	chrmove,	pat_set
	extern	next_init0
	extern	check_tomei,	brink_init,	brink
	extern	kieru_init,	fall_init,	put_fall
	extern	check_puyo,	get_blockadr
	
;---------------------------------------------
;	コントロールパネルＡＣＴ初期化
;---------------------------------------------
panel_init:
	lea	stick,a1
	jsr	make_sact
	lea	button,a1
	jmp	make_sact
	
;----------------------------------
;	スティックのＡＣＴ
;----------------------------------
stick:
	move.b	#10000000b,chrstatus(a0)
	move.b	#38,chrnum(a0)
	move.w	#128+8*20,px_h(a0)
	move.w	#128+8*26,py_h(a0)
	move.l	#?ptbl,table_pc(a0)
	jsr	act_next
	
	clr.w	d0
	move.b	panel_buf+1,d0
	beq	?nt
	andi.b	#01111111b,d0
	move.l	?ptbl0(pc,d0.w),table_pc(a0)
	clr.b	panel_buf+1
?nt:
	jmp	pat_set
	
?ptbl:
	dc.w	02+00*$100
	dc.w	$fe00
?ptbl0:
	dc.l	?ptbl_down,	?ptbl_left,	?ptbl_right
	
?ptbl_down:
	dc.w	04+02*$100
	dc.w	$ff00
	dc.l	?ptbl
?ptbl_left:
	dc.w	03+08*$100
	dc.w	$ff00
	dc.l	?ptbl
?ptbl_right:
	dc.w	05+08*$100
	dc.w	$ff00
	dc.l	?ptbl
	
;------------------------------
;	ボタンのＡＣＴ
;------------------------------
button:
	move.b	#10000000b,chrstatus(a0)
	move.b	#38,chrnum(a0)
	move.w	#128+8*26,px_h(a0)
	move.w	#128+8*26,py_h(a0)
	move.l	#?ptbl0,table_pc(a0)
	jsr	act_next
	
	tst.b	panel_buf+0
	beq	?nt
	move.l	#?ptbl,table_pc(a0)
	clr.b	panel_buf+0
?nt:
	jmp	pat_set
	
?ptbl:
	dc.w	00+01*$100
	dc.w	01+08*$100
?ptbl0:
	dc.w	00+00*$100
	dc.w	$fe00
	
;--------------------------------------
;	ぷよ落下シーケンスの設定
;--------------------------------------
set_color_sequence0:
	lea	color_sequence+256*0,a1
	lea	?tbl,a2
?lp:
	move.b	(a2)+,(a1)+
	bpl	?lp
	rts
	
?tbl:
	dc.b	1,	0,	1,	3,	4,	0,	0,	0
	dc.b	3,	0,	5,	3,	0,	4,	3,	4
	dc.b	3,	0,	0,	0
	dc.b	0,	4
	
	dc.b	5,	5,	0,	0,	5,	5
	
	dc.b	5,	5,	1,	1,	5,	5
	
	;dc.b	3,	3,	4,	4,	3,	3,	4,	4
	;dc.b	1,	4,	1,	4,	1,	4,	4,	1
	
	dc.b	3,	3,	3,	4,	3,	5,	5,	5
	dc.b	4,	5,	1,	1,	1,	4,	1,	0
	dc.b	0,	0,	4,	0
	dc.b	1,	4,	1,	5,	1,	5,	1,	4
	dc.b	4,	4,	5,	5
	
	dc.b	0,	0,	5,	0,	5,	0,	4,	5
	dc.b	3,	4,	3,	4,	4,	5,	3,	3
	dc.b	3,	4,	3,	4,	3,	4
	dc.b	$ff
	
;------------------------------------------
;	ルール説明デモＡＣＴの初期化
;------------------------------------------
explain_init:
	move.w	#ptn_a+31*2+22*128,scoreloc
	clr.w	explain_cnt
	clr.w	gamecnt
	clr.b	gameflg
	
;------------------------------------------------ v_scroll init ;
	jsr	clear_scroll
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	ori.b	#00000100b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+11
	
;------------------------------------------------ make game act ;
	lea	explain,a1
	jsr	make_sact		; make player_0's act
	move.b	#0,player(a1)
	
	move.l	#($8000+1)*$10000,d0
	jsr	vdpcoms
	jsr	change_tomei
	jmp	panel_init
	
;-----------------------------------
;	ルール説明デモＡＣＴ
;-----------------------------------
explain:
	clr.l	d0
	jsr	add_score
	jsr	value_init
	move.w	#0,d3
	move.w	#-1*(128+8*9),d4
	jsr	next_init0
	di
	jsr	put_puyo
	ei
	jsr	act_next
	
	clr.b	dipsw_rank0		; hardest rank
	move.b	#7,level_l(a0)
	jsr	get_leveldat
	jsr	act_next
	
;------------------------------------------------ main loop ;
lp_explain:
	clr.w	overflg+0
	cmpi.b	#9,explain_cnt+1
	bcs	?nt1
	
	move.w	#32,d0
	jsr	act_for
	jsr	act_next
	
	clr.b	drvcmf
	clr.b	drvstp
	jmp	kill_act
?nt1:
	clr.b	rensacnt(a0)
	bsr	set_mes
	bsr	set_cmd
	
	jsr	tomei_init		; 透明ぷよの初期化
	jsr	act_next
	btst	#2,chrstatus+1(a0)
	beq	?nt
	rts
?nt:
	jsr	puyo_init		; 落下するぷよの初期化
	bcs	gameover
	jsr	act_next
	
	move.b	chrstatus+1(a0),d0
	andi.b	#00000011b,d0
	beq	lp_explain0
	
	btst	#3,chrstatus+1(a0)
	bne	?nt0
	rts
?nt0:					; 1点追加
	bclr	#3,chrstatus+1(a0)
	move.l	#1,d0
	jmp	add_score
	
;------------------------------------------------ 消滅判定 ;
lp_explain0:
	jsr	check_puyo
	move.w	d1,count_0(a0)
	jsr	act_next
	
	di
	jsr	put_puyo
	ei
	move.w	#2,d0
	jsr	act_for
	jsr	act_next
	
	tst.w	count_0(a0)
	beq	lp_explain
	
	jsr	check_tomei		; 透明ぷよの消滅判定
	jsr	get_point
	jsr	put_point
	jsr	act_next
	
	jsr	brink_init
	move.w	#24,d0
	jsr	act_for
	jsr	brink
	jsr	act_next
	
	jsr	kieru_init
	move.w	#24,d0			; この時間内で透明ぷよ消滅の処理
	jsr	act_for
	jsr	act_next
	
	jsr	fall_init
	bset	#4,chrstatus+1(a0)
	jsr	act_next
	
	btst	#4,chrstatus+1(a0)
	beq	?nt
	jmp	put_fall
?nt:
	jsr	get_score
	addi.b	#1,rensacnt(a0)
	bcc	?nt0
	move.b	#$ff,rensacnt(a0)
?nt0:
	bra	lp_explain0
	
;----------------------------------------------
;	ルール説明デモのゲームオーバー
;----------------------------------------------
gameover:
	move.b	#$ff,overflg+0
	move.w	#5,explain_cnt
	jsr	set_overact
	move.b	#_kuzusu,d0
	jsr	sout
	jsr	act_next
	
	tst.w	count_0(a0)
	beq	?nt
	rts
?nt:
	jsr	value_init
	di
	jsr	put_puyo
	ei
	jsr	get_blockadr
	andi.w	#$007f,d0		; d0.w <- scroll data offset address
	move.w	#6-1,d1
	lea	line_v+0,a2
?lp:
	clr.l	(a2,d0.w)
	addq.w	#4,d0
	dbra	d1,?lp
	
	move.w	#64*3+32,d0
	jsr	act_for
	jsr	act_next
	
	move.w	#$8400,d0
	;move.b	player(a0),d0
	swap	d0
	move.b	#5,d0
	jsr	vdpcoms
	bra	lp_explain
	
;-----------------------------------
;	説明メッセージの表示
;-----------------------------------
set_mes:
	tst.b	explain_cnt+0
	beq	?nt
	rts
?nt:
	clr.w	d0
	move.b	explain_cnt+1,d0
	addq.b	#7,d0
	jmp	print_init
	
;-----------------------------------------
;	説明コマンドＡＣＴの初期化
;-----------------------------------------
set_cmd:
	clr.w	d0
	move.b	explain_cnt+1,d0
	addq.b	#1,explain_cnt+1
	lsl.w	#2,d0
	movea.l	?tbl(pc,d0.w),a1
	jmp	(a1)
?tbl:
	dc.l	cmd0,	cmd1,	cmd2,	cmd3,	cmd4,	cmd5,	cmd6,	cmd7
	dc.l	cmd8
	
;-------------------------
;	左右で移動
;-------------------------
cmd0:
	lea	?act,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.l	#?ptbl,table_pc(a1)
	rts
?act:
	jsr	pat_set
	bcc	?nt0
	jmp	kill_act
?nt0:
	movea.l	table_sv(a0),a1
	move.b	typenum(a0),target_loc(a1)
	rts
?ptbl:
	dc.w	02+64*$100
	dc.w	01+16*$100
	dc.w	02+16*$100
	dc.w	03+12*$100
	dc.w	04+12*$100
	dc.w	05+48*$100
	dc.w	04+12*$100
	dc.w	03+12*$100
	dc.w	02+00*$100
	dc.w	$fe00
	
;---------------------------
;	トリガで回転
;---------------------------
cmd1:
	move.b	#2,target_loc(a0)
	lea	?act,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.l	#?ptbl,table_pc(a1)
	rts
?act:
	jsr	pat_set
	bcc	?nt0
	jmp	kill_act
?nt0:
	movea.l	table_sv(a0),a1
	move.b	typenum(a0),target_angle(a1)
	rts
?ptbl:
	dc.w	00+64*$100
	dc.w	01+16*$100
	dc.w	02+16*$100
	dc.w	03+16*$100
	dc.w	00+48*$100
	dc.w	01+08*$100
	dc.w	02+08*$100
	dc.w	03+08*$100
	dc.w	00+08*$100
	dc.w	01+08*$100
	dc.w	02+08*$100
	dc.w	03+00*$100
	dc.w	$fe00
	
;----------------------
;	下で落下
;----------------------
cmd2:
	move.b	#4,target_loc(a0)
	move.b	#3,target_angle(a0)
cmd20:
	lea	?act,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.w	#64*2,count_0(a1)
	rts
?act:
	subq.w	#1,count_0(a0)
	beq	?nt0
	rts
?nt0:
	movea.l	table_sv(a0),a1
	move.b	#10000000b,operate_mode(a1)
	jmp	kill_act
	
;----------------------------------
;	４匹つながると消える
;----------------------------------
cmd3:
	move.b	#00000000b,operate_mode(a0)
	move.b	#3,target_loc(a0)
	move.b	#2,target_angle(a0)
	bra	cmd20
	
;----------------------------------------
;	上までつむとゲームオーバー
;----------------------------------------
cmd4:
	move.b	#10000000b,operate_mode(a0)
	addq.b	#1,explain_cnt+0
	move.b	#4,explain_cnt+1
	move.b	#2,target_loc(a0)
	move.b	#0,target_angle(a0)
	rts
	
;---------------------------
;	連鎖で高得点
;---------------------------
cmd5:
	move.b	#00000000b,operate_mode(a0)
	jsr	value_init
	move.w	#6*6-1,d0
	lea	?tbl+6*6,a1
?lp:
	move.b	#$ff,-(a2)
	move.b	-(a1),d1
	lsl.b	#4,d1
	move.b	d1,-(a2)
	dbra	d0,?lp
	jsr	check_puyo
	di
	jsr	put_puyo
	ei
	move.b	#00000000b,operate_mode(a0)
	move.b	#4,target_loc(a0)
	move.b	#0,target_angle(a0)
	bra	cmd20
	
?tbl:
	dc.b	0+0,	8+1,	0+0,	8+3,	8+0,	8+1
	dc.b	0+0,	8+0,	8+4,	8+5,	8+0,	8+0
	dc.b	0+0,	8+4,	8+5,	8+1,	8+1,	8+1
	dc.b	0+0,	8+4,	8+5,	8+5,	8+4,	8+0
	dc.b	8+1,	8+4,	8+1,	8+3,	8+4,	8+0
	dc.b	8+0,	8+0,	8+0,	8+3,	8+3,	8+4
	
;---------------------------------
;	連鎖を途中まで組む
;---------------------------------
cmd6:
	move.b	#6,explain_cnt+1
	clr.w	d0
	move.b	explain_cnt+0,d0
	lsl.b	#2,d0
	
	addq.b	#1,explain_cnt+0
	cmpi.b	#26,explain_cnt+0
	bcs	?nt
	move.w	#7,explain_cnt+0
?nt:
	move.b	tbl_cmd6+0(pc,d0.w),target_loc(a0)
	move.b	tbl_cmd6+1(pc,d0.w),target_angle(a0)
	move.b	#00000000b,operate_mode(a0)
	
	lea	cmd60,a1
	jsr	make_act
	bcs	?nt0
	move.l	a0,table_sv(a1)
	move.b	tbl_cmd6+2(pc,d0.w),count_0+1(a1)
?nt0:
	clr.w	d1
	move.b	tbl_cmd6+3(pc,d0.w),d1
	bmi	?nt1
	
	move.w	d1,d0
	jsr	print_init
?nt1:
	rts
	
tbl_cmd6:
	dc.b	4,	0,	32,	16
	dc.b	4,	0,	32,	$ff
	dc.b	3,	2,	64,	17
	
	dc.b	3,	1,	32,	18
	dc.b	3,	0,	32,	$ff
	dc.b	5,	3,	64,	19
	
	;dc.b	2,	0,	16,	$ff
	;dc.b	2,	1,	16,	$ff
	;dc.b	2,	0,	16,	$ff
	;dc.b	3,	2,	32,	$ff
	
	;dc.b	2,	0,	16,	$ff
	;dc.b	3,	0,	16,	$ff
	;dc.b	4,	0,	16,	$ff
	;dc.b	3,	0,	32,	$ff
	
	dc.b	1,	0,	8,	20
	dc.b	1,	0,	8,	$ff
	dc.b	1,	1,	8,	$ff
	dc.b	2,	0,	8,	$ff
	dc.b	2,	0,	8,	$ff
	dc.b	3,	0,	8,	$ff
	dc.b	3,	0,	8,	$ff
	dc.b	3,	1,	8,	$ff
	dc.b	4,	0,	8,	$ff
	dc.b	4,	0,	64,	21
	
	dc.b	2,	3,	16,	22
	dc.b	2,	1,	16,	$ff
	dc.b	3,	2,	16,	$ff
	dc.b	3,	3,	16,	$ff
	dc.b	2,	3,	16,	$ff
	dc.b	4,	0,	64,	$ff
	
	dc.b	5,	2,	0,	$ff
	dc.b	5,	3,	0,	$ff
	dc.b	4,	1,	0,	$ff
	dc.b	4,	2,	0,	$ff
	
;------------------------------------------------ ;
cmd60:
	tst.w	count_0(a0)
	beq	?nt
	subq.w	#1,count_0(a0)
	rts
?nt:
	movea.l	table_sv(a0),a1
	move.b	#10000000b,operate_mode(a1)
	jmp	kill_act
	
;-----------------------------
;	透明ぷよが降る
;-----------------------------
cmd7:
	move.w	#6*3,tomeireq(a0)
	;rts
	
;----------------------------
;	透明ぷよを消す
;----------------------------
cmd8:
	move.b	#8,explain_cnt+1
	clr.w	d0
	move.b	explain_cnt+0,d0
	lsl.b	#1,d0
	
	addq.b	#1,explain_cnt+0
	cmpi.b	#4,explain_cnt+0
	bcs	?nt
	move.b	#9,explain_cnt+1
?nt:
	move.b	?tbl+0(pc,d0.w),target_loc(a0)
	move.b	?tbl+1(pc,d0.w),target_angle(a0)
	move.b	#10000000b,operate_mode(a0)
	rts
?tbl:
	dc.b	1,	1
	dc.b	2,	1
	dc.b	2,	1
	dc.b	1,	2
	
;-------------------------------------------------------------------- ;
