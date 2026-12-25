;===================================================
;
;	“ぷよぷよ”思考プログラム
;
;			April 1992 市俄古
;
;===================================================
	
europe_sw	equ	0		;USA=0	EUROPE=1		

	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	public	think,	operate,	get_thinkdat
	public	think_init,	think_giveup,	check_think_giveup
	public	check_field
	public	put_think,	put_hint_init,	hint_font_init
	
	public	pointbuf,	hintflg
	public	thinkdat,	thinkdat0
	public	thinkdatf,	thinkdatf0
	public	fieldflg,	fieldflg0
	public	thinkflg,	thinkflg0
	public	thinkbuf
	
	extern	think_sp,	tbl_palette,	check_puyo
	extern	get_blockadr,	get_blockloc,	get_keydat
	extern	make_act,	make_sact,	kill_act,	kill_act1
	extern	pat_set,	act_for,	act_next,	chrmove
	extern	tbl_face_col,	face_col_set
	
;-------------------------------------------------------------------- ;
	
;--------------------------------------------
;	連鎖を諦めるかチェック
;	input)	d2.w <- block_x(0..5)
;	modifies)	none
;--------------------------------------------
check_think_giveup:
	movem.l	d3-d4/a2,-(sp)
	move.b	d2,d3
	lsl.b	#1,d3
	lea	thinkmode,a2
	tst.b	player(a0)
	beq	?nt
	lea	thinkmode0,a2
?nt:
	move.b	8(a2),d4
	cmp.b	d4,d3
	bcs	nt_check_giveup
	move.b	9(a2),d4
	cmp.b	d3,d4
	bcs	nt_check_giveup
	movem.l	(sp)+,d3-d4/a2
	bra	think_giveup
	
nt_check_giveup:
	movem.l	(sp)+,d3-d4/a2
	rts
	
;-----------------------------------
;	連鎖仕組むのを断念
;	modifies)	none
;-----------------------------------
think_giveup:
	movem.l	a1,-(sp)
	lea	thinkmode,a1
	tst.b	player(a0)
	beq	?nt
	lea	thinkmode0,a1
?nt:
	move.b	#0,1(a1)
	movem.l	(sp)+,a1
	rts
	
;--------------------------------------------
;	ヒントが出るよフォントの初期化
;--------------------------------------------
hint_font_init:
	move.b	gamemode,d2
	or.b	stage,d2
	or.b	player(a0),d2
	bne	?nt
	
	lea	hint_font,a1
	jsr	make_act
	bcs	?nt
	
	move.b	actid(a0),actid(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	#42,chrnum(a1)
	move.b	#3,typenum(a1)
	jsr	get_blockloc
	addi.w	#16*3,d0
	move.w	d0,px_h(a1)
	move.w	#128+16*5,py_h(a1)
	move.w	#64*3+16,count_0(a1)
?nt:
	rts
	
;--------------------------------------------------
;	ヒントを表示するよフォントのＡＣＴ
;--------------------------------------------------
hint_font:
	subq.w	#1,count_0(a0)
	beq	nt_hint_font
	
	addq.b	#1,count_1(a0)
	andi.b	#00011111b,count_1(a0)
	move.b	#10000000b,chrstatus(a0)
	cmpi.b	#24,count_1(a0)
	bcs	?nt
	move.b	#00000000b,chrstatus(a0)
?nt:
	rts
	
nt_hint_font:
	move.b	#10000101b,chrstatus(a0)
	move.w	#$ffff,scy(a0)
	move.w	#48*$100,sdy(a0)
	move.w	#1,dy_h(a0)
	jsr	act_next
	
	jsr	chrmove
	bcs	?nt
	rts
?nt:
	jmp	kill_act
	
;-------------------------------------------
;	ヒント表示ＡＣＴ初期化
;	input)	d0.b <- next color#0
;		d1.b <- next color#1
;-------------------------------------------
put_hint_init:
	move.b	gamemode,d2
	or.b	stage,d2
	or.b	player(a0),d2
	bne	nt_put_hint_init
	
	lea	put_hint,a1
	jsr	make_sact
	bcs	nt_put_hint_init
	
	move.b	actid(a0),actid(a1)
	move.l	a0,table_sv(a1)
	move.b	d0,count_0+0(a1)
	move.b	d1,count_0+1(a1)
	move.b	player(a0),player(a1)
	
	move.w	#22-1,count_1(a1)
	cmp.b	d0,d1
	bne	?nt
	move.w	#11-1,count_1(a1)
?nt:
	move.b	#$ff,chrstatus+1(a1)
	bsr	set_hintflg
	
nt_put_hint_init:
	rts
	
;------------------------------------------
;	ヒント表示用バッファの初期化
;------------------------------------------
set_hintflg:
	lea	hintflg,a1
	tst.b	player(a0)
	beq	?nt
	lea	hintflg0,a1
?nt:
	jsr	get_blockadr		; a2 <- block data address
	
	move.w	#6-1,d0			; counter
	move.w	#6*(14-1)*2,d1		; pointer
	
lp_set_hintflg:
	move.w	d1,d2
?lp:
	tst.b	(a2,d2.w)
	beq	?nt
	subi.w	#6*2,d2
	bcc	?lp
?nt:
	move.w	d2,(a1)+
	subi.w	#6*2,d2
	move.w	d2,(a1)+
	addq.w	#2,d1
	dbra	d0,lp_set_hintflg
	
	adda.l	#hintbuf-hintwk,a1
	clr.w	(a1)			; hintbuf init
	rts
	
;-------------------------------
;	ヒント表示ＡＣＴ
;-------------------------------
put_hint:
	bsr	check_kill_hint
	bcs	nt_put_hint
	
	bsr	set_hint
	jsr	check_puyo		; a3 <- block buffer address
	bsr	reset_hint		; a1 <- hintflg address
	adda.l	#12*2,a1		; a1 <- hintwk address
	adda.l	#12*2,a2		; a2 <- block data address
	
	move.w	#6*12-1,d0
	clr.w	d1
	
lp_put_hint:
	move.w	d0,d2
	lsl.w	#1,d2
	tst.b	(a3,d2.w)
	bmi	nt_put_hint0
	tst.b	(a2,d2.w)
	beq	nt_put_hint0
	
	addq.w	#1,d1
	move.w	d1,d2
	lsl.w	d2
	move.w	d0,(a1,d2.w)
	
nt_put_hint0:
	dbra	d0,lp_put_hint
	move.w	d1,(a1)
	beq	?nt
	bsr	hint_init
?nt:
	subq.w	#1,count_1(a0)
	bcs	put_hint0
	rts
	
put_hint0:
	move.b	#$ff,count_3+1(a0)
	clr.w	count_1(a0)
	jsr	act_next
	
	addi.w	#12,count_1(a0)
	move.b	count_1+0(a0),d0
	cmp.b	count_3+0(a0),d0
	bcs	?nt1
	clr.b	count_1+0(a0)
?nt1:
	bsr	check_kill_hint
	bcs	nt_put_hint
	rts
	
;------------------------------------------------ end of put hint ;
nt_put_hint:
	move.b	#$00,chrstatus+1(a0)
	jsr	act_next
	
	jmp	kill_act
	
;------------------------------------------
;	ヒント表示ＡＣＴの消滅判定
;	output)	cy <- 1 : 殺す
;		      0 : 殺さない
;------------------------------------------
check_kill_hint:
	movea.l	table_sv(a0),a1
	move.b	chrstatus+1(a1),d0
	andi.b	#00000011b,d0
	cmpi.b	#00000011b,d0
	bne	nt_kill_hint			; ぷよが着地した
	
	tst.b	gamemode
	bne	?nt
	
;------------------------------------------------ VS.COM mode の終了判定
	tst.w	overflg
	bne	nt_kill_hint			; game over
	clc
	rts
	
;------------------------------------------------ 1P mode の終了判定
?nt:
	tst.b	level_h(a0)
	bne	nt_kill_hint			; level 1 が終了した
	
	clr.w	d0
	move.b	player(a0),d0
	lea	overflg,a1
	tst.b	(a1,d0.w)
	bne	nt_kill_hint			; game over
	clc
	rts
	
;------------------------------------------------ ;
nt_kill_hint:
	stc
	rts
	
;------------------------------------------
;	ヒント表示のためのワーク設定
;------------------------------------------
set_hint:
	bsr	get_hintadr
	tst.w	d0
	bmi	?nt
	move.b	count_0+0(a0),d2
	lsl.b	#4,d2
	ori.b	#10000000b,d2
	move.b	d2,(a2,d0.w)
?nt:
	tst.w	d1
	bmi	?nt0
	move.b	count_0+1(a0),d2
	lsl.b	#4,d2
	ori.b	#10000000b,d2
	move.b	d2,(a2,d1.w)
?nt0:
	rts
	
reset_hint:
	bsr	get_hintadr
	tst.w	d0
	bmi	?nt
	move.b	#00000000b,(a2,d0.w)
?nt:
	tst.w	d1
	bmi	?nt0
	move.b	#00000000b,(a2,d1.w)
?nt0:
	rts
	
get_hintadr:
	jsr	get_blockadr		; a2 <- block data address
	lea	hintflg,a1
	tst.b	player(a0)
	beq	?nt
	lea	hintflg0,a1
?nt:
	move.w	count_1(a0),d2
	lsl.w	#2,d2
	move.w	tbl_set_hint+0(pc,d2.w),d3
	lsl.w	#1,d3
	move.w	(a1,d3.w),d0
	
	move.w	tbl_set_hint+2(pc,d2.w),d3
	lsl.w	#1,d3
	move.w	(a1,d3.w),d1
	rts
	
tbl_set_hint:
	dc.w	0,	1,	2,	3,	4,	5,	6,	7
	dc.w	8,	9,	10,	11
	dc.w	0,	2,	2,	4,	4,	6,	6,	8
	dc.w	8,	10
	dc.w	1,	0,	3,	2,	5,	4,	7,	6
	dc.w	9,	8,	11,	10
	dc.w	2,	0,	4,	2,	6,	4,	8,	6
	dc.w	10,	8
	
;---------------------------------
;	ヒントＡＣＴ初期化
;---------------------------------
hint_init:
	bsr	check_hint
	bcc	hint_init0
	rts
	
hint_init0:
	lea	hintwk,a2
	tst.b	player(a0)
	beq	?nt
	lea	hintwk0,a2
?nt:
	jsr	get_blockloc
	addi.w	#8,d0
	addi.w	#8,d1
	
	move.w	(a2)+,d2
	subq.w	#1,d2
	
lp_hint_init:
	lea	hint,a1
	jsr	make_act
	bcs	nt_hint_init
	
	move.b	actid(a0),actid(a1)
	move.l	a0,table_sv(a1)
	move.b	#42,chrnum(a1)
	move.l	#ptbl_hint,table_pc(a1)
	move.b	count_3+0(a0),count_0+0(a1)
	
	clr.l	d3
	move.w	(a2)+,d3
	divu	#6,d3
	lsl.l	#4,d3
	add.w	d1,d3
	move.w	d3,py_h(a1)
	swap	d3
	add.w	d0,d3
	move.w	d3,px_h(a1)
	
nt_hint_init:
	dbra	d2,lp_hint_init
	addq.b	#1,count_3+0(a0)
	rts
	
ptbl_hint:
	dc.w	00+01*$100
	dc.w	01+01*$100
	dc.w	02+01*$100
	dc.w	$ff00
	dc.l	ptbl_hint
	
;-------------------------------------------------
;	ヒントパターンが既存のものか調べる
;	input)	a1 <- hintwk address
;	output)	cy <- 0 : no
;		      1 : yes
;-------------------------------------------------
check_hint:
	movea.l	a1,a2			; a1 <- hintwk  address
	adda.l	#hintbuf-hintwk,a2	; a2 <- hintbuf address
	clr.w	d0
	
lp_check_hint:
	move.w	(a2,d0.w),d1
	beq	nt_check_hint
	
	push	a1
	move.b	#$00,d2
?lp:
	move.w	(a1)+,d3
	cmp.w	(a2,d0.w),d3
	beq	?nt
	move.b	#$ff,d2
?nt:
	addq.w	#2,d0
	dbra	d1,?lp
	pop	a1
	
	tst.b	d2
	bne	lp_check_hint
	stc
	rts
	
nt_check_hint:
	move.w	(a1),d1
	addq.w	#1,d1
	lsl.w	#1,d1
	add.w	d0,d1
	bcc	?nt
	rts
?nt:
	move.w	(a1),d1
?lp:
	move.w	(a1)+,(a2,d0.w)
	addq.w	#2,d0
	dbra	d1,?lp
	clr.w	(a2,d0.w)
	clc
	rts
	
;---------------------------
;	ヒントＡＣＴ
;---------------------------
hint:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	nt_hint
	
	jsr	pat_set
	move.b	#00000000b,chrstatus(a0)
	tst.b	count_3+1(a1)
	beq	?nt
	move.b	count_1+0(a1),d0
	cmp.b	count_0+0(a0),d0
	bne	?nt
	move.b	#10000000b,chrstatus(a0)
?nt:
	rts
nt_hint:
	jmp	kill_act
	
;---------------------------------------
;	思考モードデータの初期化
;---------------------------------------
think_init:
	lea	thinkmode,a2
	move.w	#5*2-1,d0
	clr.w	d1
?lp:
	move.w	d1,(a2)+
	dbra	d0,?lp
	;bra	reaction_init
	
;---------------------------------------------
;	敵キャラクタのリアクションＡＣＴ
;---------------------------------------------
reaction_init:
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	beq	?nt
	rts
?nt:
	clr.w	overflg+0
	clr.w	fieldflg0+8
	lea	reaction,a1
	jmp	make_sact
	
reaction:
	tst.w	overflg+0
	bne	nt_reaction
	
	addq.w	#1,count_0(a0)
	andi.w	#$7fff,count_0(a0)
	addq.w	#1,count_1(a0)
	andi.w	#$7fff,count_1(a0)
	bsr	sweat_init
	bsr	damage_init
	rts
	
nt_reaction:					; カラーチェンジ終了
	addq.w	#1,fadebuf+fbuf_size*3		; kill fade act
	jsr	face_col_set
;	move.b	#3,d0
;	lea	tbl_palette,a2
;	adda.l	#32*42,a2	; scratch color
;	jsr	restore
	jmp	kill_act
	
;----------------------------------
;	敵がダメージを受ける
;----------------------------------
damage_init:
		move.b	#1,dummy
	tst.w	count_2(a0)
	beq	?nt
	subq.w	#1,count_2(a0)
	bne	nt_damage_init2
	
	clr.l	d0
	move.b	monster,d0
	lea	tbl_face_col,a1
	move.b	(a1,d0.w),d0
	lsl.w	#5,d0			; * $20
	lea	tbl_palette,a2
	adda.l	d0,a2
	move.b	#3,d0			; bank 3
	move.b	#0,d1
	jmp	fade
?nt:
	move.w	fieldflg0+8,d0
	lsr.w	#3,d0
	cmpi.w	#8+1,d0
	bcs	?nt0
	move.w	#8,d0
?nt0:
	lsl.w	#1,d0
	lea	tbl_damage_init,a1
	move.w	(a1,d0.w),d1
	bmi	nt_damage_init
	cmp.w	count_1(a0),d1
	bcc	nt_damage_init2
	
	clr.w	count_1(a0)
	
	;move.b	#vc_kar,d0
	;jsr	voiceout
	
	move.b	#3,d0
	move.b	#1,d1
	move.b	#3,d2
	lea	tbl_palette,a2
	adda.l	#32*12,a2	; white
	jsr	fade_step
	move.w	#6+32,count_2(a0)
	
nt_damage_init:
		move.b	#0,dummy
nt_damage_init2:
	rts
	
tbl_damage_init:		; インターバルの設定テーブル
	dc.w	$ffff,	$ffff,	$ffff,	$ffff,	$ffff,	$ffff,	$ffff,	48*2
	dc.w	48
	
;------------------------------
;	汗のＡＣＴ初期化
;------------------------------
sweat_init:
	move.w	fieldflg0+8,d0
	lsr.w	#3,d0
	cmpi.w	#8+1,d0
	bcs	?nt
	move.w	#8,d0
?nt:
	lsl.w	#1,d0
	lea	tbl_sweat_init,a1
	move.w	(a1,d0.w),d1
	cmp.w	count_0(a0),d1
	bcc	nt_sweat_init
	
	clr.w	count_0(a0)
	
	lea	sweat,a1
	jsr	make_act
	bcs	nt_sweat_init
	
	move.b	#37,chrnum(a1)
	move.w	#24*$100,sdy(a1)
	move.w	#$ffff,scy(a1)
	
	jsr	rnd
	clr.w	d1
	move.b	d0,d1
	andi.b	#01111111b,d1
	addi.w	#$240,d1
	
	andi.b	#01011111b,d0
	addi.b	#$80+$10,d0
	
	move.l	#ptbl_sweat,table_pc(a1)
	
	jsr	sin
	move.l	d2,dy_h(a1)
	asl.l	#4,d2
	swap	d2
	addi.w	#128+8*18,d2
	move.w	d2,py_h(a1)
	
	jsr	cos
	move.l	d2,dx_h(a1)
	asl.l	#4,d2
	swap	d2
	addi.w	#128+8*20,d2
	move.w	d2,px_h(a1)
	
nt_sweat_init:
	rts
	
tbl_sweat_init:			; インターバルの設定テーブル
	dc.w	$ffff,	$ffff,	$ffff,	$ffff,	$ffff,	$ffff,	3,	2
	dc.w	1
	
ptbl_sweat:
	dc.w	10+12*$100
	dc.w	06+06*$100
	dc.w	$fe00
	
ptbl_sweat0:
	dc.w	06+03*$100
	dc.w	10+03*$100
	dc.w	$fe00
	
;-------------------------
;	汗のＡＣＴ
;-------------------------
sweat:
	jsr	pat_set
	move.b	#10000111b,chrstatus(a0)
	jsr	act_next
	
	jsr	chrmove
	jsr	pat_set
	bcs	?nt
	rts
?nt:
	move.l	#ptbl_sweat0,table_pc(a0)
	jsr	act_next
	
	jsr	pat_set
	bcs	?nt0
	rts
?nt0:
	jmp	kill_act
	
;------------------------------------
;	思考モード表示ＡＣＴ
;------------------------------------
put_thinkmode:
	rts
	
	if	0
	tst.b	switch+3
	bne	?nt1
	rts
?nt1:
	lea	?act,a1
	jsr	make_act
	bcc	?nt0
	rts
?nt0:
	move.b	#30,chrnum(a1)
	move.w	#128+16+16*12,px_h(a1)
	move.w	#128+34,py_h(a1)
	move.l	#thinkmode0,table_pc(a1)
	rts
	
?act:
	movea.l	table_pc(a0),a1
	move.b	(a1),d0
	addi.b	#10,d0
	move.b	d0,typenum(a0)
	addq.w	#1,count_0(a0)
	move.b	count_0+1(a0),d0
	lsl.b	#3,d0
	andi.b	#10000000b,d0
	move.b	d0,chrstatus(a0)
	rts
	endif
	
;---------------------------------------------------------------
;	各敵キャラクタの思考データテーブルアドレスを求める
;	output)	a2 <- data table address
;---------------------------------------------------------------
get_monsterdat:
	movem.l	d0,-(sp)
	move.w	#5,d0			; witch
	tst.b	player(a0)
	beq	?nt
	move.b	monster,d0
?nt:
	lsl.w	#2,d0
	movea.l	tbl_monsterdat(pc,d0.w),a2
	movem.l	(sp)+,d0
	rts
	
;-------------------------------------------------
;	各敵キャラクタの思考データテーブル
;-------------------------------------------------
tbl_monsterdat:
	dc.l	?ske,	?tara,	?zon,	?dra,	?nas,	?wit,	?sco,	?hap
	dc.l	?zoh,	?she,	?min,	?lul,	?sat,	?mumy,	?pote,	?pano
	
	include	.\INC\monster.inc
	
;--------------------------------------------
;	考えた結果を表示する(テスト用)
;--------------------------------------------
put_think:
	rts
	
	if	0
	bsr	check_gamemode
	bcs	nt_put_think
	rts
	
;------------------------------------------------ ;
nt_put_think:
	jsr	get_blockadr
	movea.l	a2,a3
	
	adda.l	#12*2,a2		; a2 <- block data address
	adda.l	#thinkflg-block,a3	; a3 <- thinkflg address
	movea.l	table_pc(a0),a4		; a4 <- next act work address
	bsr	put_target
	rts
	
;------------------------------
;	目標地点の表示
;------------------------------
put_target:
	lea	?tbl,a5
	jsr	get_blockloc
	addi.w	#8,d0
	subi.w	#8,d1
	
	lea	?act,a1
	jsr	make_act
	bcs	?nt
	
	move.b	player(a0),player(a1)
	move.b	nextclr0+0(a4),chrnum(a1)
	clr.w	d2
	move.b	target_loc(a0),d2
	move.w	d2,d3
	lsl.w	#4,d2
	add.w	d0,d2
	move.w	d2,px_h(a1)
	bsr	?sub
	move.w	d2,py_h(a1)
	cmpi.b	#2,target_angle(a0)
	bne	?nt
	subi.w	#16,py_h(a1)
?nt:
	lea	?act,a1
	jsr	make_act
	bcs	?nt0
	
	move.b	player(a0),player(a1)
	move.b	nextclr0+1(a4),chrnum(a1)
	
	clr.w	d2
	clr.w	d3
	move.b	target_loc(a0),d2
	move.b	target_angle(a0),d3
	add.b	0(a5,d3.w),d2
	move.w	d2,d3
	lsl.w	#4,d2
	add.w	d0,d2
	move.w	d2,px_h(a1)
	bsr	?sub
	move.w	d2,py_h(a1)
	cmpi.b	#0,target_angle(a0)
	bne	?nt0
	subi.w	#16,py_h(a1)
?nt0:
	rts
	
?sub:					; input) d3.w <- block_x
	lsl.w	#1,d3
	clr.w	d2
	move.b	0(a3,d3.w),d2
	lsl.w	#4,d2
	add.w	d1,d2
	rts
	
?act:
	jsr	get_keydat
	btst	#_trig2,d0
	beq	?nt1
	jmp	kill_act
?nt1:
	addi.b	#10000000b,chrstatus(a0)
	rts
	
?tbl:
	dc.b	0,	1,	0,	-1
	endif
	
;-------------------------------------------------
;	ＣＰＵのゲームＡＣＴかどうか調べる
;	output)	cy <- 1 : yes
;		      0 : no
;-------------------------------------------------
check_gamemode:
	move.b	gamemode,d0
	btst	#2,d0
	bne	?nt
	
	lsl.b	#1,d0
	or.b	player(a0),d0
	eori.b	#00000001b,d0
	and.b	switch+0,d0
	beq	?nt
	clc
	rts
?nt:
	stc
	rts
	
;-----------------------------------------------------------------------
;	思考モードデータを求める
;	input)	a1 <- next act work address
;		a2 <- monster data address
;		a3 <- block buffer address
;		a4 <- fieldflg address
;		a5 <- thinkflg address
;	output)	(thinkmode:8) or (thinkmode0:8) <- think mode data
;		d0.w <- think mode
;	protect)	a0-a5
;-----------------------------------------------------------------------
get_thinkmode:
	lea	thinkmode,a6
	tst.b	player(a0)
	beq	?nt
	lea	thinkmode0,a6
?nt:
	cmpi.w	#2,gamemin
	bcs	?nt0
	move.b	#00000001b,0(a6)
	bra	nt_get_thinkmode
?nt0:
	tst.b	0(a6)
	bne	get_thinkmode1
	;bra	get_thinkmode0
	
;------------------------------------------------ 攻撃mode ;
get_thinkmode0:
	move.b	9(a4),d0		; ぷよ残数
	cmp.b	3(a2),d0
	bcs	nt_get_thinkmode
	eori.b	#00000001b,0(a6)
	clr.b	1(a6)
	bra	nt_get_thinkmode
	
;------------------------------------------------ 防御mode ;
get_thinkmode1:
	move.b	9(a4),d0		; ぷよ残数
	cmp.b	4(a2),d0
	bcc	nt_get_thinkmode
	eori.b	#00000001b,0(a6)
	bra	nt_get_thinkmode
	
;------------------------------------------------ ;
nt_get_thinkmode:
	clr.w	d0
	move.b	0(a6),d0
	rts
	
;---------------------------------------
;	キャラクタごとの特殊処理
;	modifies)	d0,a6
;---------------------------------------
think_special:
	tst.b	player(a0)
	bne	?nt
	rts
?nt:
	clr.w	d0
	move.b	monster,d0
	lsl.b	#2,d0
	movea.l	?tbl(pc,d0.w),a6
	jmp	(a6)
?tbl:
	dc.l	think_none,	think_tara,	think_none,	think_none
	dc.l	think_none,	think_none,	think_none,	think_hap
	dc.l	think_none,	think_none,	think_none,	think_none
	dc.l	think_none,	think_none,	think_none,	think_none
	
;------------------------------------------------ 何もしない ;
think_none:
	rts
	
;-------------------------------------------
;	ハーピーの特殊処理
;	input)	a5 <- thinkflg address
;-------------------------------------------
think_hap:
	move.b	0*2+0(a5),d0
	or.b	5*2+0(a5),d0
	bne	?nt
	rts
?nt:
	move.b	#0,target_loc(a0)
	move.b	#0,target_angle(a0)
	move.b	0*2+0(a5),d0
	cmp.b	5*2+0(a5),d0
	bcc	?nt0
	move.b	#5,target_loc(a0)
?nt0:
	movem.l	(sp)+,a6
	
	move.b	#0,think_time(a0)
	move.b	#$ff,operate_time(a0)
	rts
	
;--------------------------------------------
;	すけとうだらの特殊処理
;	input)	a4 <- fieldflg address
;		a5 <- thinkflg address
;--------------------------------------------
think_tara:
	;cmpi.w	#6*6,8(a4)
	;bcc	?nt
	cmpi.w	#6*4,8(a4)
	bcs	?nt
	rts
	
;------------------------------------------------ 一番低い所へ落とす ;
?nt:
	movem.l	(sp)+,a6
	move.w	#6-1,d0
	clr.b	d1			; 最大値
?lp:
	move.w	d0,d2
	lsl.w	#1,d2
	move.b	(a5,d2.w),d3
	cmp.b	d1,d3
	bcs	?nt0
	move.b	d0,target_loc(a0)
	move.b	d3,d1
?nt0:
	dbra	d0,?lp
	
	move.b	#0,target_angle(a0)
	move.b	#0,think_time(a0)
	move.b	#$ff,operate_time(a0)
	rts
	
;------------------------------------------------------------
;	どこに落とすか考える
;	output)	target_loc(a0).b <- target location_x
;		target_angle(a0).b <- target angle
;------------------------------------------------------------
think:
	bsr	check_gamemode
	bcs	nt_think
	rts
	
;------------------------------------------------ ;
nt_think:
	jsr	get_blockadr
	movea.l	a2,a3
	movea.l	a2,a4
	movea.l	a2,a5
	
	bsr	get_monsterdat		; a2 <- monster data address
	adda.l	#blockbuf-block,a3	; a3 <- block buffer address
	adda.l	#fieldflg-block,a4	; a4 <- fieldflg address
	adda.l	#thinkflg-block,a5	; a5 <- thinkflg address
	movea.l	table_pc(a0),a1		; a1 <- next act work address
	
;------------------------------------------------ 各blockの評価点数を求める
	bsr	get_thinkmode		; d0.w <- think mode
	move.b	d0,d3			; d3.b <- think mode
	bsr	set_thinktime
	bsr	think_sp		; 連鎖組むぞう
	bsr	think_special
	
	clr.w	d0
	lea	thinkbuf,a6
	
lp_think:
	move.b	nextclr0+0(a1),d1
	bsr	get_point
	move.w	d4,(a6)+
	
	move.b	nextclr0+1(a1),d1
	bsr	get_point
	move.w	d4,(a6)+
	
	addq.w	#1,d0
	cmpi.w	#12,d0
	bcs	lp_think
	
;------------------------------------------------ 最大point獲得patternを求める
	move.w	#21,d0			; counter
	clr.w	d1			; 最高点
	clr.w	d2			; pattern 番号
	lea	tbl_think,a1
	lea	thinkbuf,a6
	
lp_think0:
	move.w	(a1)+,d3
	move.w	(a1)+,d4
	
	clr.w	d5
	move.w	(a6,d3.w),d6
	beq	?nt
	move.w	(a6,d4.w),d5
	beq	?nt
	add.w	d6,d5			; d5.w <- pattern d0.w の得点
?nt:
	cmp.w	d1,d5
	bcs	nt_think0
	
	move.w	d5,d1			; 最高得点の更新
	move.w	d0,d2			; pattern 番号の更新
nt_think0:
	dbra	d0,lp_think0
	
	move.w	d2,d0			; d0.w <- patturn number
	bra	set_target
	
;------------------------------------------------ pattern 構成data テーブル
tbl_think:
	dc.w	4*11+0,	4*09+2		; patturn#21
	dc.w	4*09+0,	4*07+2		; patturn#20
	
	dc.w	4*07+0,	4*05+2		; patturn#19
	dc.w	4*05+0,	4*03+2		; patturn#18
	dc.w	4*03+0,	4*01+2		; patturn#17
	dc.w	4*09+0,	4*11+2		; patturn#16
	dc.w	4*07+0,	4*09+2		; patturn#15
	dc.w	4*05+0,	4*07+2		; patturn#14
	dc.w	4*03+0,	4*05+2		; patturn#13
	dc.w	4*01+0,	4*03+2		; patturn#12
	dc.w	4*10+0,	4*11+2		; patturn#11
	dc.w	4*08+0,	4*09+2		; patturn#10
	
	dc.w	4*06+0,	4*07+2		; patturn#09
	dc.w	4*04+0,	4*05+2		; patturn#08
	dc.w	4*02+0,	4*03+2		; patturn#07
	dc.w	4*00+0,	4*01+2		; patturn#06
	dc.w	4*11+0,	4*10+2		; patturn#05
	dc.w	4*09+0,	4*08+2		; patturn#04
	dc.w	4*07+0,	4*06+2		; patturn#03
	dc.w	4*05+0,	4*04+2		; patturn#02
	dc.w	4*03+0,	4*02+2		; patturn#01
	dc.w	4*01+0,	4*00+2		; patturn#00
	
;------------------------------------------------
;	考える時間の設定
;	input)	d0.w <- think mode(0..2)
;		a2 <- monster data address
;	modifies)	d1,d2
;------------------------------------------------
set_thinktime:
	movem.l	d0,-(sp)
	move.b	0(a2,d0.w),d2
	bsr	?sub_rank
	bsr	?sub
	move.b	d0,think_time(a0)
	
	move.b	2(a2),d2
	bsr	?sub
	move.b	d0,operate_time(a0)
	
	move.b	#00000000b,operate_mode(a0)
	move.b	#0,operate_cnt(a0)
	
	movem.l	(sp)+,d0
	rts
	
;------------------------------------------------ dip sw を参照
?sub_rank:
	move.b	dipsw_rank0,d0
	subq.b	#2,d0		; normal までが 0
	bcc	?nt1
	clr.b	d0
?nt1:
	lsl.b	#4,d0
	add.b	d0,d2		; 16/60秒ずつ長く考える
	bcc	?nt
	move.b	#$ff,d2
?nt:
	rts
	
;------------------------------------------------ ;
?sub:
	clr.w	d0
	move.b	d2,d0
	cmpi.b	#$ff,d0
	beq	?nt0
	
	lsr.b	#1,d2
	move.b	d2,d0
	jsr	rnd_max
	add.b	d2,d0
?nt0:
	rts
	
;-------------------------------------------------------
;	指定したブロック(0..11)の評価点数を求める
;	input)	d0.w <- block number(0..11)
;		d1.b <- puyo color#0
;		d2.b <- ???
;		d3.w <- think mode
;		a1 <- next act work address
;		a2 <- monster data table address
;		a3 <- block buffer address
;		a4 <- fieldflg address
;		a5 <- thinkflg address
;	output)	d4.w <- point
;-------------------------------------------------------
get_point:
	bsr	set_pointflg
	bsr	set_pointbuf
	bsr	set_point_number
	bsr	set_point
	
;------------------------------------------------ ;
	move.b	pointbuf+0,d4
	move.b	pointbuf+1,d5
	move.b	pointbuf+2,d6
	
	move.b	player(a0),d2
	ror.b	#1,d2
	eori.b	#10000000b,d2
	or.b	7(a2),d2
	bpl	?nt			; 馬鹿するぞう
	
	lsl.b	#3,d5
	lsl.b	#1,d6
?nt:
	add.b	d5,d4
	add.b	d6,d4
	rts
	
;-----------------------------------
;	ブロックの属性を設定
;	modifies)	d2,d4
;-----------------------------------
set_pointflg:
	move.b	#000000b*2,d2
	tst.b	d3
	bne	?nt
	move.b	5(a2),d2
?nt:
	move.w	d0,d4
	lsr.w	#1,d4
?lp:
	lsl.b	#1,d2
	dbra	d4,?lp
	
	andi.b	#10000000b,d2
	move.b	d2,pointbuf+7
	rts
	
;----------------------------------
;	ぷよ数の加工
;	modifies)	d1
;----------------------------------
set_point_number:
	move.b	pointbuf+0,d1
	subq.b	#1,d1
	cmpi.b	#3,d1
	bcc	?nt
	
;------------------------------------------------ y < 4 の処理 ;
	addq.b	#3,pointbuf+0
	cmpi.b	#4,pointbuf+3
	bcc	?nt
	
	clr.b	pointbuf+3		; 置くべきでない ;
	clr.b	pointbuf+5
	subq.b	#3+1,pointbuf+0
?nt:
	rts
	
;---------------------------------
;	ぷよ数を得点に変換
;---------------------------------
set_point:
	clr.b	pointbuf+1
	clr.b	pointbuf+2
	bsr	set_point0
	bsr	set_point1
	rts
	
;----------------------------------------
;	ぷよ数からポイントを求める
;----------------------------------------
set_point0:
	clr.w	d1
	move.b	pointbuf+3,d1
	subq.b	#1,d1
	bpl	?nt
	rts
?nt:
	cmpi.b	#4,d1
	bcs	?nt0
	move.b	#3,d1
?nt0:
	move.b	pointbuf+4,d2
	cmpi.b	#5,d2
	bcs	?nt1
	move.b	#4,d2
?nt1:
	lsl.b	#2,d2
	or.b	d2,d1
	
	tst.b	pointbuf+7
	beq	?nt2
	addi.b	#20,d1
?nt2:
	move.b	tbl_set_point(pc,d1.w),pointbuf+1
	bpl	?nt3
	
	move.b	pointbuf+3,d1
	lsl.b	#1,d1
	addq.b	#1,d1
	move.b	d1,pointbuf+1
?nt3:
	rts
	
tbl_set_point:
;(0)
	dc.b	0,	0,	0,	0
	dc.b	3,	5,	7,	$ff
	dc.b	2,	4,	6,	$ff
	dc.b	1,	3,	5,	$ff
	dc.b	0,	0,	4,	$ff
;(1)
	dc.b	0,	0,	0,	0
	dc.b	3,	5,	7,	0
	dc.b	2,	4,	6,	0
	dc.b	1,	3,	5,	0
	dc.b	4,	6,	8,	0
	
;---------------------------------------------
;	連鎖ぷよ数からポイントを求める
;---------------------------------------------
set_point1:
	clr.w	d1
	move.b	pointbuf+5,d1
	subq.b	#1,d1
	bpl	?nt
	rts
?nt:
	cmpi.b	#4,d1
	bcs	?nt0
	move.b	#3,d1
?nt0:
	move.b	pointbuf+6,d2
	cmpi.b	#5,d2
	bcs	?nt1
	move.b	#4,d2
?nt1:
	lsl.b	#2,d2
	or.b	d2,d1
	
	move.b	tbl_set_point(pc,d1.w),pointbuf+2
	bpl	?nt2
	
	move.b	pointbuf+5,d1
	lsl.b	#1,d1
	addq.b	#1,d1
	move.b	d1,pointbuf+2
?nt2:
	rts
	
;--------------------------------------------
;	得点計算用バッファの設定
;	input)	d0.w <- block (0..11)
;	modifies)	d1,d2,d4,d5,d6
;--------------------------------------------
set_pointbuf:
	move.w	d0,d5
	lsl.w	#3,d5
	move.w	d5,d6
	or.b	d1,d6			; d6.w <- think data address
	
	clr.w	d1
	move.b	6*2(a5,d6.w),d1
	andi.b	#00001111b,d1
	move.b	d1,pointbuf+0		; y
	
	move.b	6*2(a5,d6.w),d1
	lsr.b	#4,d1
	move.b	d1,pointbuf+3		; n
	bsr	set_pointbuf_sub
	move.b	d1,pointbuf+4		; n max
	
	move.b	6*2(a5,d6.w),d1
	lsr.b	#4,d1
	move.b	d1,pointbuf+5		; n'
	bsr	set_pointbuf_sub
	move.b	d1,pointbuf+6		; n' max
	rts
	
;------------------------------------------------ get max point ;
set_pointbuf_sub:
	clr.b	d1
	move.w	#6-1,d2
?lp:
	cmp.w	d5,d6
	beq	?nt
	cmp.b	6*2(a5,d5.w),d1
	bcc	?nt
	
	move.b	6*2(a5,d5.w),d1
?nt:
	addq.w	#1,d5
	dbra	d2,?lp
	
	lsr.b	#4,d1
	addi.w	#12*8-6,d5
	addi.w	#12*8,d6
	rts
	
;----------------------------------------------------------
;	指定した落下パターンのデータをセットする
;	input)	d0.w <- patturn number
;		a2 <- monster data table
;	modifies)	d0
;----------------------------------------------------------
set_target:
	lsl.w	#1,d0
	move.b	tbl_target+0(pc,d0.w),target_loc(a0)
	move.b	tbl_target+1(pc,d0.w),target_angle(a0)
	
	move.b	7(a2),d0
	andi.b	#00000011b,d0
	and.b	d0,target_angle(a0)
	rts
	
;------------------------------------------------ target data table ;
tbl_target:
	dc.b	0,0,	1,0,	2,0,	3,0,	4,0,	5,0
	dc.b	0,2,	1,2,	2,2,	3,2,	4,2,	5,2
	dc.b	0,1,	1,1,	2,1,	3,1,	4,1
	dc.b	1,3,	2,3,	3,3,	4,3,	5,3
	
;-----------------------------------------
;	各ラインの空白数マスク処理
;-----------------------------------------
mask_thinkflg:
	jsr	get_blockadr
	adda.l	#thinkflg-block,a2	; a2 <- thinkflg address
	
	move.w	#2*5,d0
	lea	tbl_mask_thinkflg,a3
	
lp_mask_thinkflg:
	move.w	(a3)+,d1
	beq	nt_mask_thinkflg
	
	add.w	d0,d1
	tst.b	(a2,d1.w)
	bne	lp_mask_thinkflg
	
	clr.b	(a2,d0.w)
	bra	lp_mask_thinkflg
	
nt_mask_thinkflg:
	subq.w	#2,d0
	bcc	lp_mask_thinkflg
	rts
	
tbl_mask_thinkflg:
	dc.w	-2,	-4,	-6,	0
	dc.w	-2,	-4,	0
	dc.w	-2,	0
	dc.w	0
	dc.w	2,	0
	dc.w	2,	4,	0
	
;---------------------------------------------
;	自分のフィールドの状態を調べる
;---------------------------------------------
check_field:
	jsr	get_blockadr
	movea.l	a2,a3
	movea.l	a2,a4
	movea.l	a2,a5
	
	adda.l	#12*2,a2		; a2 <- block data address
	adda.l	#fieldflg-block,a3	; a3 <- fieldflg address
	adda.l	#thinkflg-block,a4	; a4 <- thinkflg address
	adda.l	#blockbuf-block,a5	; a5 <- block buffer address
	
	move.w	#10-1,d0
?lp:
	clr.b	(a3,d0.w)
	dbra	d0,?lp
	
;------------------------------------------------ ;
	move.w	#6*12-1,d0		; counter
	clr.w	d1			; pointer
	clr.w	d2
	
lp_check_field:
	move.b	(a2,d1.w),d2
	beq.b	nt_check_field
	
	lsr.b	#4,d2
	andi.b	#00000111b,d2
	addq.b	#1,(a3,d2.w)
	addq.w	#1,8(a3)
	
nt_check_field:
	addq.w	#2,d1
	dbra	d0,lp_check_field
	
;-------------------------------------------------------------------- ;
	clr.w	d0			; counter and pointer (position_x)
	
lp_check_field0:
	bsr	check_field0		; d1.w <- think buffer data
	move.w	d1,(a4)+
	addq.w	#1,d0
	cmpi.w	#6,d0
	bcs	lp_check_field0
	
	bsr	mask_thinkflg
	bra	set_facereq
	
;------------------------------------------------ 各ラインの空白を求める ;
check_field0:
	move.w	#12*$100,d1
	move.w	d0,d2
	lsl.w	#1,d2
	addi.w	#12*11,d2
?lp:
	tst.b	(a2,d2.w)
	beq	?nt
	
	subi.w	#$100,d1
	move.b	(a5,d2.w),d1
?nt:
	subi.w	#12,d2
	bcc	?lp
	rts
	
;-------------------------------------
;	敵キャラの顔リクエスト
;-------------------------------------
set_facereq:
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	lsl.b	#1,d0
	or.b	player(a0),d0
	eori.b	#00000001b,d0
	beq	nt_set_facereq
	rts
	
;------------------------------------------------ ;
nt_set_facereq:
	jsr	get_blockadr
	adda.l	#fieldflg-block,a2	; a3 <- monster
	movea.l	a2,a3
	adda.l	#block-block0,a3	; a4 <- aruru
	
	move.w	#2,d0			; 苦しい表情
	cmpi.w	#6*6,8(a2)
	bcc	?nt
	
	subq.w	#1,d0			; うれしい表情
	cmpi.w	#6*6,8(a3)
	bcc	?nt
	
	subq.w	#1,d0			; 普通の表情
?nt:
	move.w	d0,facereq
	rts
	
;---------------------------------------
;	評価点数データを求める
;---------------------------------------
get_thinkdat:
	bsr	check_gamemode
	bcs	nt_get_thinkdat
	rts
	
;------------------------------------------------ ;
nt_get_thinkdat:
	jsr	get_blockadr
	movea.l	a2,a3
	movea.l	a2,a4
	movea.l	a2,a5
	
	adda.l	#12*2,a2		; a2 <- block data address
	adda.l	#blockbuf-block,a3	; a3 <- block buffer address
	adda.l	#thinkflg-block,a4	; a4 <- thinkflg address
	adda.l	#thinkdat-block,a5	; a5 <- thinkdat address
	tst.b	thinkid
	beq	?nt
	
	adda.l	#thinkdatf-thinkdat,a5	; a5 <- thinkdatf address
?nt:
	clr.w	d0			; pointer (0..11)
	
lp_get_thinkdat:
	bsr	get_thinkdat_y		; ｙ座標設定
	bsr	get_thinkdat_n		; ぷよ数設定
	
	adda.l	#8,a5
	addq.w	#1,d0
	cmpi.w	#12,d0
	bcs	lp_get_thinkdat
	rts
	
;---------------------------------------------------------------
;	各ブロックのｙ座標設定
;	input)	d0.w <- block number(0..11)
;		a5 <- thinkdat address
;	output)	d1.w <- block_x(0..5)
;		d2.w <- block_y(0..11)
;		thinkdat <- location point(0..15)
;	protect)	d0/a0-a5
;---------------------------------------------------------------
get_thinkdat_y:
	move.w	d0,d1
	lsr.w	#1,d1			; d1.w <- block_x
	move.w	d0,d2
	andi.w	#00000001b,d2
	subq.w	#2,d2
	
	clr.w	d3
	move.w	d1,d4
	lsl.w	#1,d4
	clr.w	d5
	move.b	(a4,d4.w),d5
	add.w	d5,d2			; d2.w <- block_y
	bmi.b	?nt
	
	bsr	set_thinkdatf
	bcs	?nt
	
;------------------------------------------------ ;
	movem.l	a1,-(sp)
	move.w	d1,d3
	lsl.w	#2,d3
	movea.l	tbl_thinkdat_y(pc,d3.w),a1
	move.b	(a1,d2.w),d3
	movem.l	(sp)+,a1
	
	ori.b	#00010000b,d3
	
;------------------------------------------------ set thinkdat_y(0..15) ;
?nt:
	move.w	#8-1,d4
?lp:
	move.b	d3,(a5,d4.w)
	dbra	d4,?lp
	rts
	
;------------------------------------------------ thinkdat_y data table ;
tbl_thinkdat_y:
	dc.l	?line0,	?line1,	?line2,	?line1,	?line1,	?line0
?line0:
	dc.b	4,	5,	6,	7,	8,	9
	dc.b	10,	11,	12,	13,	14,	15
?line1:
	dc.b	2,	5,	6,	7,	8,	9
	dc.b	10,	11,	12,	13,	14,	15
?line2:
	dc.b	1,	2,	3,	7,	8,	9
	dc.b	10,	11,	12,	13,	14,	15
	
;----------------------------------------------------
;	連鎖用データを求めるための座標設定
;	input)	d1.w <- block_x
;		d2.w <- block_y
;	output) d2.w <- new block_y
;			cy <- 1 : 0で埋めたい時
;----------------------------------------------------
set_thinkdatf:
	tst.b	thinkid
	bne	nt_thinkdatf
	clc
	rts
	
;------------------------------------------------ get thinkdatf ;
nt_thinkdatf:
	addq.w	#1,d2
	cmpi.w	#12,d2
	bcc	nt_thinkdatf0		; 最下段
	
	move.w	d2,d4
	mulu	#6,d4
	add.w	d1,d4
	lsl.w	#1,d4			; d4.w <- block data ofset address
	move.b	(a2,d4.w),d5
	andi.b	#11110000b,d5
	addi.w	#12,d4
	
lp_thinkdatf:
	move.b	(a2,d4.w),d6
	andi.b	#11110000b,d6
	cmp.b	d6,d5
	bne	?nt
	
	addi.w	#12,d4
	addq.w	#1,d2
	cmpi.b	#11,d2
	bcs	lp_thinkdatf
?nt:
	clc
	rts
	
nt_thinkdatf0:
	move.b	#00010000b+15,d3
	stc
	rts
	
;---------------------------------------------------
;	各ブロックのぷよ数設定
;		(get_thinkdat_y実行後に呼び出す)
;	input)	d1.w <- block_x(0..5)
;		d2.w <- block_y(0..11)
;		a5 <- thinkdat address
;	protect)	d0/a0-a5
;---------------------------------------------------
get_thinkdat_n:
	tst.b	0(a5)
	bne	nt_thinkdat_n
	rts				; 落下不能 block

nt_thinkdat_n:
	move.w	d2,d3
	mulu	#6,d3
	add.w	d1,d3
	lsl.w	#1,d3			; d3.w <- block data ofset address
	
;------------------------------------------------ ;
	move.w	#-1,d4
	bsr	get_thinkdat0		; 左のぷよを check
	move.w	#1,d4
	bsr	get_thinkdat0		; 右のぷよを check

	bsr	get_thinkdat1		; 下のぷよを check
;	rts
	
;------------------------------------------------ 下のぷよ check
get_thinkdat1:
	cmpi.w	#11,d2
	bcc	?nt			; flame out
	
	move.w	#12,d4
	add.w	d3,d4
	
	move.b	(a2,d4.w),d5
	beq.b	?nt			; 空白
	andi.b	#01110000b,d5
	cmpi.b	#01100000b,d5
	beq.b	?nt			; 透明ぷよ
	
	move.b	00(a2,d4.w),d5
	andi.b	#00001100b,d5		; d5.b <- l,r,0,0
	
	move.b	02(a2,d4.w),d6
	lsl.b	#1,d6
	andi.b	#00000100b,d6		; d6.b <- 0,u,0,0
	and.b	d5,d6
	bne.b	?nt
	
	move.b	-2(a2,d4.w),d6
	lsl.b	#2,d6
	andi.b	#00001000b,d6		; d6.b <- u,0,0,0
	and.b	d5,d6
	bne.b	?nt
	
	move.w	#6,d4
	bra	set_thinkdat
?nt:
	rts
	
;------------------------------------------------ 左右のぷよ check
get_thinkdat0:
	move.w	d4,d5
	add.w	d1,d5
	cmpi.w	#6,d5
	bcs	set_thinkdat
	rts
	
;------------------------------------------------ ;
set_thinkdat:
	lsl.w	#1,d4
	add.w	d3,d4
	clr.w	d5
	move.b	(a2,d4.w),d5
	beq.b	?nt			; 空白
	
	lsr.b	#4,d5			; d5.b <- puyo color
	andi.b	#00000111b,d5
	
	move.b	(a3,d4.w),d6
	andi.b	#00000011b,d6
	bne	?nt0
	
	addq.b	#1,d6
?nt0:
	lsl.b	#4,d6
	add.b	d6,(a5,d5.w)
?nt:
	rts
	
;-------------------------------------------------
;	落したい場所へ操作する
;	input)	d0.w <- keydt*$100+keydt0
;		d1.b <- keydt1
;	output)	d0.w <- keydt*$100+keydt0
;		d1.b <- keydt1
;	modifies)	only d0,d1
;-------------------------------------------------
operate:
	andi.w	#11111101b*$100+10001111b,d0
	andi.b	#11110011b,d1
	
	movem.l	d2-d3/a1-a2,-(sp)
	movea.l	table_sv(a0),a1		; a1 <- act work address of "game"
	lea	operate_buf+0,a2
	tst.b	player(a1)
	beq	?nt
	lea	operate_buf+1,a2
?nt:
	addq.b	#1,(a2)
	bne	?nt0
	move.b	#$ff,(a2)
?nt0:
	bsr	set_operate_mode
	move.b	target_loc(a1),d2
	sub.b	block_x+1(a0),d2	; d2.b <- 目的座標- 現在の座標
	beq	nt_operate
	
;------------------------------------------------ 横方向の移動 ;
	clr.w	d3
	rol.b	#1,d2
	andi.w	#$0001,d2
	or.b	tbl_operate(pc,d2.w),d1
	
	tst.b	player(a1)
	beq	nt_operate
	cmpi.b	#3+1,stage
	bcc	nt_operate
	tst.b	operate_mode(a1)
	bmi	nt_operate
	bsr	set_operate_ske
	
;------------------------------------------------ 回転 ;
nt_operate:
	move.b	target_angle(a1),d2
	sub.b	optloc(a0),d2
	beq	nt_operate0
	
	clr.w	d3
	bset	#_trig2,d0
	andi.b	#00000011b,d2
	cmpi.b	#00000011b,d2
	bne	nt_operate0
	eori.b	#01100000b,d0
	
;------------------------------------------------ ;
nt_operate0:
	or.w	d3,d0
	bsr	set_panelbuf
	movem.l	(sp)+,d2-d3/a1-a2
	rts
	
tbl_operate:
	dc.b	00001000b,	00000100b
	
;----------------------------------------------------
;	コントロールパネルのキャラクタ番号設定
;----------------------------------------------------
set_panelbuf:
	move.b	d0,d2
	andi.b	#01110000b,d0
	beq	?nt
	move.b	#$ff,panel_buf+0
?nt:
	btst	#_down+8,d0
	beq	?nt0
	move.b	#$80,panel_buf+1
	rts
?nt0:
	clr.w	d2
	move.b	d1,d2
	lsr.b	#2,d2
	andi.b	#00000011b,d2
	move.b	?tbl(pc,d2.w),d3
	bne	?nt1
	rts
?nt1:
	move.b	d3,panel_buf+1
	rts
?tbl:
	dc.b	$00,	$84,	$88,	$00
	
;--------------------------------
;	スケルトンの操作
;--------------------------------
set_operate_ske:
	cmpi.b	#$ff,(a2)
	bcs	?nt0
	rts
?nt0:
	movem.l	d0,-(sp)
	move.b	(a2),d0
	andi.b	#00001111b,d0
	beq	?nt
	andi.b	#11110011b,d1
	bra	nt_operate_ske
?nt:
	jsr	rnd
	andi.b	#00000001b,d0
	beq	nt_operate_ske
	eori.b	#00001100b,d1
	
nt_operate_ske:
	movem.l	(sp)+,d0
	rts
	
;--------------------------------------------------------------------
;	操作モードの設定
;	output)	d3.w <- 00000000b*$100,d3 : ゆっくり落とす
;		d3.w <- 00000010b*$100,d3 : 速く落す
;--------------------------------------------------------------------
set_operate_mode:
	;addq.b	#1,operate_cnt(a1)
	move.b	think_time(a1),d2
	tst.b	operate_mode(a1)
	beq	?nt
	move.b	operate_time(a1),d2
?nt:
	cmp.b	operate_cnt(a1),d2
	bcc	nt_operate_mode
	
	clr.b	operate_cnt(a1)
	eori.b	#10000000b,operate_mode(a1)
	
nt_operate_mode:
	clr.w	d3
	move.b	operate_mode(a1),d3
	lsl.w	#2,d3
	rts
	
;-------------------------------------------------------------------- ;
