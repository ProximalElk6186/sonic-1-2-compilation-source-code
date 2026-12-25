;============================================
;	オープニングデモなどのＡＣＴ
;============================================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	include	.\INC\graph.inc
	include	.\INC\kao.inc
	
	public	cast_init,	wait_key,	end_ascii_init
	
	extern	croud_init,	bitdev,		bitdevr
	extern	tbl_monster_init
	extern	ptbl_monster,	robo_cg,	ptbl_rtn
	extern	field0,		field2
	extern	field00,	field20
	extern	face_init0
	extern	make_act,	make_sact,	act_for,	act_next
	extern	act_next_cancel
	extern	act_init
	extern	kill_act,	kill_act0,	kill_act1,	pat_set
	extern	chrmove,	setwrt,		setrd,		mapdevr_box
	extern	tbl_palette,	tbl_monster_loc,	ascii_tbl
	extern	set_koware_chr,set_bmap_yuka3,set_bmap_kabe3,set_amap_kikai3

;-------------------------------------------------------------------- ;
;		｢ MY LIFE / BILLY JOEL ｣	
;	Got a call from an old friend we used to be real close
;	Said he couldn't go on the American way
;	Closed the shop, sold the house
;	Bought a ticket to the West Coast
;	Now he gives them a stand up routine in L.A.
;	I don't need you to worry for me cause I'm alright
;	I don't want you to tell me it's time to come home
;	I don't care what you say anymore, this is my life
;	Go ahead with your own life and leave me alone
;	I never said you had to offer me a second chance
;	I never said I was a victim of circumstance
;	I still belong, don't get me wrong
;	And you can speak your mind
;	But not on my time
;	They will tell you you can't sleep alone in a strange place
;	Then they'll tell you you can't sleep with somebody else
;	But sooner or later you sleep in your own space
;	Either way it's okay
;	You wake up with yourself
;	I don't need you to worry for me cause I'm alright
;	I don't want you to tell me it's time to come home
;	I don't care what you say anymore, this is my life
;	Go ahead with your own life and leave me alone
	
;	I never said you had to offer me a second chance
;	I never said I was a victim of circumstance
;	I still belong, don't get me wrong
;	And you can speak your mind
;	But not on my time
;	I don't care what you say anymore, this is my life
;	Go ahead with your own life and leave me alone
	
;-------------------------------------------------------------------- ;
	
	include	.\INC\print_d.asm
	
;-------------------------------------------------
;	エンディングなどのキャンセルＡＣＴ
;-------------------------------------------------
wait_key:
	lea	?act,a1
	jmp	make_sact
?act:
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	andi.b	#11110000b,d0
	bne	?nt
	rts
?nt:
	clr.b	drvstp
	move.b	#2,drvcmf
	jmp	kill_act
	
;-------------------------------------
;	顔のワクのＡＣＴ初期化
;-------------------------------------
waku_init:
	lea	waku_main,a1
	jsr	make_act
	bcc	?nt
	rts
?nt:
	move.b	#10000000b,chrstatus(a1)
	move.b	#8,chrnum(a1)
	move.b	#9,typenum(a1)
	move.w	#128+8*4,px_h(a1)
	move.w	#128-8*19,py_h(a1)
	rts
	.global	waku_main
waku_main:
	tst.b	end_flg
	beq.s	?ok
	jmp	kill_act
?ok:
	rts

;-------------------------------------
;	敵キャラのＡＣＴ初期化
;-------------------------------------
monster_init:
	movem.l	a0,-(sp)
	move.b	monster,d0
	cmpi.b	#3,d0
	bne.s	?not_arms
	lea	bgarm2,a0
	move.w	#$30*$20,d0		; $10
	di
	jsr	bitdev			; ＣＧデータを展開
	ei
	moveq	#18,d0		; cast number
	bsr	put_cast_init	; 名前
?not_arms:
	clr.l	d0
	move.b	monster,d0
	cmpi.b	#12,d0
	beq.s	?robo
	lsl.w	#2,d0
	lea	tbl_monster_init,a1
	movea.l	(a1,d0.w),a0
	move.w	#$2000*4,d0		; $400
?put:
	di
	jsr	bitdev			; ＣＧデータを展開
	ei
?robo:
	movem.l	(sp)+,a0

	clr.w	d0
	move.b	monster,d0
	move.b	d0,d1
	addi.b	#9,d1			; d1.b <- chrnum
	
	cmpi.b	#12+9,d1			; robotonic ?
	bne.s	?normal
	move.b	#43,d1
	lea	monster_rtn,a1
	jsr	make_act
	bcc	?nt
	rts
?normal:
	lea	monster_main,a1
	jsr	make_act
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.b	#10110111b,chrstatus+0(a1)
	move.b	#11111111b,chrstatus+1(a1)
	move.b	d1,chrnum(a1)
	move.w	#4,scx(a1)
	move.w	#8*26/4,count_0(a1)
	move.w	#6,dx_h(a1)
	move.w	#64*$100,sdy(a1)
	movea.l	a1,a2
	
	clr.w	d2
	move.b	monster,d2
	move.w	d2,d3
	lsl.w	#2,d3
	lea	tbl_monster_pos,a3
	adda.w	d3,a3
	move.w	(a3)+,px_h(a1)
	move.w	(a3),py_h(a1)

	lea	tbl_monster_main,a3
	clr.w	d3
	move.b	(a3,d2.w),d3			; patturn change number
	lea	ptbl_monster,a3
	lsl.w	#2,d2
	movea.l	(a3,d2.w),a4
	lsl.w	#2,d3
	move.l	(a4,d3.w),table_pc(a1)
set_chr_col:
	clr.l	d0
	move.b	monster,d0
	move.b	tbl_field_col(pc,d0.w),d0
	lsl.w	#5,d0			; * $20
	lea	tbl_palette,a2
	adda.l	d0,a2
	move.b	#3,d0			; bank 3
	jmp	restore

;--------------------------------------------------------------------
;		ＵＳＡ版のカラーテーブル
;--------------------------------------------------------------------
tbl_field_col:
	dc.b	49,61,66,69,49,75,65,49,71,73,72,78,00,49,74,77,49
	dc.b	01
	
tbl_monster_pos:
	dc.w	128-8*10,	128-8*8	; スケルトン
	dc.w	128-8*9,	128-8*11	; フランクリー
	dc.w	128-8*8,	128-8*15	; ダイナマイト
	dc.w	128-8*11,	128-8*12	; アームズ
	dc.w	128-8*10,	128-8*8		; ナスグレイブ
	dc.w	128-8*9,	128-8*10	; グラウンダー
	dc.w	128-8*10,	128-8*10	; デビー
	dc.w	128-8*10,	128-8*9		; ココナッツ
	dc.w	128-8*10,	128-8*11	; スパイク
	dc.w	128-8*10,	128-8*11	; サー
	dc.w	128-8*10,	128-8*11	; ドラゴン
	dc.w	128-8*10,	128-8*11	; スクラッチ
	dc.w	128-8*11,	128-8*19	; ロボトニック
	dc.w	128-8*10,	128-8*12	; マミー
	dc.w	128-8*10,	128-8*10	; ハンプティ
	dc.w	128-8*10,	128-8*12	; スクイール
	dc.w	128-8*11,	128-8*12	; エンディングのロボトニック

;-----------------------------------
;	敵キャラクタのＡＣＴ
;-----------------------------------
monster_main:
	jsr	pat_set
	jsr	act_next
	
	move.w	scx(a0),d0
	add.w	d0,px_h(a0)
	subq.w	#1,count_0(a0)
	beq	?nt
	rts
?nt:
	jsr	act_next
	jsr	pat_set
	movea.l	table_pc(a0),a2		; a2 <- patturn change table address
	cmpi.b	#$fe,(a2)
	bne.s	?ok

	clr.w	d2				; set first action
	move.b	monster,d2
	lea	tbl_monster_main,a3
	clr.w	d3
	move.b	(a3,d2.w),d3			; patturn change number
	lea	ptbl_monster,a3
	lsl.w	#2,d2
	movea.l	(a3,d2.w),a4
	lsl.w	#2,d3
	move.l	(a4,d3.w),table_pc(a0)
?ok:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	?nt0
	rts
?nt0:
	move.w	#32,count_0(a0)
	jsr	act_next
	jsr	chrmove
	subq.w	#1,count_0(a0)
	beq	nt_monster_main
	rts
	
nt_monster_main:
	clr.b	chrstatus+1(a0)
	jsr	act_next
	jmp	kill_act
	
tbl_monster_main:
;	dc.b	0,	0,	2,	1,	0,	1,	5,	1
	dc.b	0,	0,	4,	1,	0,	1,	5,	1
	dc.b	0,	0,	0,	2,	2,	0,	0,	0

;-----------------------------------
;	ロボトニックのＡＣＴ
;-----------------------------------
monster_rtn:
	move.w	#128-8*15,py_h(a0)
	jsr	pat_rtn
	jsr	act_next

	move.w	scx(a0),d0
	add.w	d0,px_h(a0)
	subq.w	#1,count_0(a0)
	beq	?nt
	rts
?nt:
	jsr	act_next
	jsr	pat_rtn
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	?nt0
	rts
?nt0:
	move.w	#32,count_0(a0)
	jsr	act_next
	jsr	chrmove
	subq.w	#1,count_0(a0)
	beq	?nt_monster_main
	rts
	
?nt_monster_main:
	clr.b	chrstatus+1(a0)
	jsr	act_next
	jmp	kill_act
	
pat_rtn:
	tst.b	change_timer(a0)
	beq	?nt_pat_set
	subq.b	#1,change_timer(a0)
	rts
?nt_pat_set:
	movea.l	table_pc(a0),a2		; a2 <- patturn change table address
	cmpi.b	#$ff,(a2)
	bne	?set
	movea.l	2(a2),a2
?set:
	move.b	(a2)+,change_timer(a0)
	move.b	(a2)+,d0
	move.b	d0,typenum(a0)
	move.l	a2,table_pc(a0)
	lsl.w	#2,d0			; d0 *4
	lea	robo_cg,a1
	move.l	(a1,d0.w),d0	; table address
	move.l	a0,-(sp)
	DMA_SET_V	d0,$100*$20,$b00,2
	move.l	(sp)+,a0
	rts

;------------------------------------
;	敵キャラクタ紹介ＡＣＴ
;------------------------------------
cast_init:
	clr.w	d0
	move.b	stage,d0
	lea	tbl_cast_init,a1
	move.b	(a1,d0.w),monster
	
	lea	cast,a1
	jmp	make_sact
	
tbl_cast_init:
	dc.b	16		; アルル
	dc.b	0		; スケルトン
	dc.b	4		; ナスグレイブ
	dc.b	13		; マミー
	dc.b	3		; ドラコケンタウロス
	dc.b	1		; すけとうだら
	dc.b	14		; スキヤポテス
	dc.b	7		; ハーピー
	dc.b	6		; さそりまん
	dc.b	15		; パノッティ
	dc.b	2		; ゾンビ
	dc.b	5		; ウイッチ
	
	dc.b	8		; ぞう大魔王
	dc.b	9		; シェゾ
	dc.b	10		; ミノタウロス
	dc.b	11		; ルルー
	dc.b	12		; サタン
	dc.b	17		; カーバンクル
	
;-------------------------------------
;	敵キャラクタ紹介ＡＣＴ
;-------------------------------------
cast:
	move.b	#1,title_flg
	move.b	#$ff,chrstatus+1(a0)
	bsr	cast_init0	; 背景の展開
	jsr	act_next
	
?nt1:
	bsr	cast_init01		; 顔の表示
	jsr	act_next
	bsr	cast_init00		; モンスターの初期化
	jsr	act_next
	
	move.b	#0,title_flg
	move.w	#64*2,d0
	jsr	act_for
	jsr	act_next
	
	moveq	#0,d0
	move.b	stage,d0
	bsr	put_cast_init		; 敵キャラクタの名前表示ＡＣＴ初期化
	move.w	#1,facereq		; 嬉しい顔
	
	move.w	#64*2+32,d0
	jsr	act_for
	jsr	act_next
	
	cmpi.b	#17,stage
	bcs	?nt0
	
	move.w	#64*4,d0
	jsr	act_for
	jsr	act_next
	
?nt0:
	clr.b	chrstatus+1(a0)
	move.w	#36,d0
	jsr	act_for
	jsr	act_next
	move.w	#$0101,end_flg	; set end flg	
	.global	flg1
flg1:
	jsr	act_next
	bsr	cast_init2	; 敵キャラクタ紹介の終了設定
	clr.b	drvstp
	clr.b	drvcmf
	addq.b	#1,stage
	cmpi.b	#18,stage
	bcc	?nt
	move.b	#1,drvcmf
?nt:
	jmp	kill_act
	
;----------------------------------------------------------------
;	敵キャラクタ紹介の開始設定#0
;		grafic の展開  ACT初期化、VD command の実行
;----------------------------------------------------------------
cast_init0:
	clr.w	d0
	move.b	stage,d0
	lea	tbl_cast_init0,a1
	clr.w	d1
	move.b	(a1,d0.w),d1
	bmi	?nt
	
	lsl.w	#2,d1
	lea	tbl_cast_init00,a1
	movea.l	(a1,d1.w),a2
	
	movem.l	a0,-(sp)
	jsr	(a2)
	movem.l	(sp)+,a0
?nt:
	rts
	
cast_init00:
	cmpi.b	#16,monster
	bcc	?nt
	bsr	monster_init
	cmpi.b	#4,monster		; arms ?
	beq.s	?nt
	bsr	waku_init		; 顔のワクの表示
?nt:
	rts
	
cast_init01:
	cmpi.b	#16,monster
	bcc	?nt
	jsr	face_init0
	cmpi.b	#04,monster		; arms ?
	bne.s	?nt
	bsr	waku_init		; 顔のワクの表示
?nt:
	cmpi.b	#12,monster
	beq.b	?nt1
	rts

?nt1:
	jmp	palcls


tbl_cast_init0:
	dc.b	0,	$ff,	$ff,	$ff,	$ff,	$ff,	$ff,	$ff
	dc.b	$ff,	$ff,	$ff,	$ff,	$ff,	$ff,	$ff,	$ff
	dc.b	1,	2
	
tbl_cast_init00:
;	dc.l	field_aruru,	field2,	field_kar
	dc.l	field_aruru,	field_2,	field_kar
	
;---------------------------
;	アルルの設定
;---------------------------
field_aruru:
field_2:
	rts
	
;---------------------------------
;	カーバンクルの設定
;---------------------------------
field_kar:
	moveq	#19,d0		; kar number
	bsr	put_cast_init	; 名前
	lea	spot_init,a1
	jsr	make_sact

	public	staff_kar
staff_kar:
	push	d2/a0
	lea	bg01,a0
	move.w	#$2000*1,d0
	jsr	vopen

	lea	bgspot,a0
	move.w	#$20*$20,d0		; $20
	di
	jsr	bitdev			; ＣＧデータを展開
	ei
	pop	d2/a0

	bsr	set_chr_col

	lea	tbl_palette,a2
	adda.l	#89*$20,a2
	move.b	#2,d0			; bank 2
	jsr	restore

	lea	cast_kar,a1
	jmp	make_act

;------------------------------------
;	カーバンクルのＡＣＴ
;------------------------------------
cast_kar:
	move.l	#?ptbl0,table_pc(a0)
	move.w	#64*2,d0
	jsr	act_for
	jsr	act_next
	
	move.b	#10010101b,chrstatus(a0)
	move.b	#8,chrnum(a0)
	move.b	#0,typenum(a0)
	
	move.w	#128+8*20,px_h(a0)
	move.w	#128-8*30,py_h(a0)
	move.w	#-1,scy(a0)
	move.w	#16*$100,sdy(a0)
	jsr	act_next
	
	move.w	scx(a0),py_h(a0)
	jsr	chrmove
	jsr	pat_set
	move.w	py_h(a0),scx(a0)
	addi.w	#128-8*30,py_h(a0)
	cmpi.w	#8*24,scx(a0)
	bcc	?nt
	rts
?nt:
	move.l	#?ptbl,table_pc(a0)
	move.b	#_land,d0
	jsr	sout
	jsr	act_next
	jmp	pat_set
?ptbl:
	dc.w	00+8*$100
	dc.w	01+8*$100
	dc.w	02+12*$100
	dc.w	01+8*$100
	
	dc.w	00+8*$100
	dc.w	03+8*$100
	dc.w	04+12*$100
	dc.w	03+8*$100
	dc.w	$ff00
	dc.l	?ptbl
?ptbl0:
	dc.w	05+1*$100
	dc.w	06+1*$100
	dc.w	07+1*$100
	dc.w	08+1*$100
	dc.w	$ff00
	dc.l	?ptbl0

;------------------------------------------
;	スポットライト
;------------------------------------------
spot_init:
	move.l	#?ptbl,table_pc(a0)
	move.b	#8,chrnum(a0)
	move.b	#10,typenum(a0)
	move.w	#128+8*18,px_h(a0)
	move.w	#128-8*5-4,py_h(a0)
	move.w	#60*3,count_0(a0)
	jsr	act_next
	move.w	#$024,palbuf+32*3+2*9
	move.b	#3,d0			; bank 3
	lea	palbuf+32*3,a2
	jsr	restore
	jsr	act_next
	subi.w	#1,count_0(a0)
	beq.s	?move
	rts
?move:
	move.b	#10000000b,chrstatus(a0)
	jsr	act_next
	moveq	#0,d3
	move.b	typenum(a0),d3
	jsr	pat_set
	cmp.b	typenum(a0),d3
	beq.s	?ok
	subi.b	#10,d3
	add.w	d3,d3
	move.w	?kar_col(pc,d3.w),d0
	move.w	d0,palbuf+32*3+2*9
	move.b	#3,d0			; bank 3
	lea	palbuf+32*3,a2
	jsr	restore
?ok:
	rts
?kar_col:
	dc.w	$026,$048,$04a,$06a,$06c,$08c,$08e
	
?ptbl:
	dc.w	10+3*$100
	dc.w	11+3*$100
	dc.w	12+3*$100
	dc.w	13+3*$100
	dc.w	14+3*$100
	dc.w	15+3*$100
	dc.w	16+3*$100
	dc.w	17+3*$100
	dc.w	$fe00

;------------------------------------------
;	敵キャラクタ紹介の開始設定#1
;		パレットの設定
;------------------------------------------
cast_init1:
	clr.w	d0
	move.b	stage,d0
	lea	tbl_cast_init1,a1
	clr.w	d1
	move.b	(a1,d0.w),d1
;	bmi	nt_cast_init1		; カラーを書き換えない
	bra	nt_cast_init1		; カラーを書き換えない
	
;;	lsl.w	#2,d1
;;	lea	tbl_cast_init10,a1
;;	movea.l	(a1,d1.w),a2
;;	
;;	movem.l	a0,-(sp)
;;	jsr	(a2)
;;	movem.l	(sp)+,a0
	
	move.b	#0,d0
	move.b	#0,d1
	lea	tbl_palette,a2
	adda.l	#32*1,a2
	cmpi.b	#17,stage
	beq	?nt
	adda.l	#32*3,a2
?nt:
	jsr	fade
	
	move.b	#2,d0
	move.b	#0,d1
	lea	tbl_palette,a2
	adda.l	#32*4,a2
	jsr	fade
	
nt_cast_init1:
	rts
	
tbl_cast_init1:
	dc.b	0,	$ff,	$ff,	$ff,	$ff,	$ff,	$ff,	$ff
	dc.b	$ff,	$ff,	$ff,	$ff,	$ff,	$ff,	$ff,	$ff
	dc.b	1,	2
	
tbl_cast_init10:
	dc.l	field00,	field20,	field00
	
;---------------------------------------------------
;	敵キャラクタ紹介の終了設定
;		背景の初期化
;		palette clr,特殊処理ACTの消去
;---------------------------------------------------
	.global	cast_init2
cast_init2:
	clr.w	d0
	move.b	stage,d0
	lea	tbl_cast_init2,a1
	tst.b	(a1,d0.w)
	beq	?nt
	jsr	palcls
;------------------------------------------------ 自分以外のACTを消去 ;
	movem.l	a0,-(sp)
	jsr	act_init
	movem.l	(sp)+,a0
	jsr	clear_scroll
	move.w	#-8*28,line_v+0
	move.w	#-8*20,line_v+2
?nt:
	cmpi.b	#12,monster
	beq.b	?nt1
	cmpi.b	#17,stage	; kar
	bge.s	?nt31

	moveq	#36,d0
	jsr	vdpcom
	bra.b	?nt2
?nt1:
	moveq	#0,d0
	jsr	vdpcom
?nt2:
	move.b	stage,d0
	cmpi.b	#15,d0
	bne.b	?nt31
	lea	cast_init3,a1
	jmp	make_sact
?nt31
	rts	
tbl_cast_init2:

	dc.b	0,	0,	0,	0,	0,	0,	0,	0
	dc.b	0,	0,	0,	0,	0,	0,	0,	-1
	dc.b	-1,	0
;--------------------------------------------------------------
;	工場
;--------------------------------------------------------------
cp52:	set	52*32
cp53:	set	53*32
cp54:	set	54*32
cp63:	set	63*32

	public	cast_init3
cast_init3:
	
	push	a0
	move.l	ctrl_adr,a0
	jsr	kill_act
	moveq	#0,d0
	lea	line_h,a1
	move.w	#20*8,d1
lp:	set	*
	move.l	d0,(a1)+
	dbra	d1,lp
	
	jsr	vdpcom
	jsr	palcls
	pop	a0
	jsr	act_next

	push	a0
	jsr	set_bmap_yuka3
	pop	a0
	moveq	#4,d0
	jsr	act_for
	jsr	act_next

	push	a0
	move.b	#1,field_cnt
	jsr	set_koware_chr
	pop	a0
	jsr	act_next
	
	push	a0
	jsr	set_bmap_kabe3
	pop	a0
	jsr	act_next

	push	a0
	jsr	set_amap_kikai3
	pop	a0
	jsr	act_next

	push	a0
	jsr	set_roboface
	pop	a0
	jsr	act_next
	move.b	#0,d0
	move.b	#0,d1
	lea	tbl_palette+cp52,a2
	jsr	fade
	move.b	#1,d0
	move.b	#0,d1
	lea	tbl_palette+cp53,a2
	jsr	fade
	move.b	#2,d0
	move.b	#0,d1
	lea	tbl_palette+cp63,a2
	jsr	fade
	move.b	#3,d0
	move.b	#0,d1
	lea	tbl_palette+cp54,a2
	jsr	fade
	jmp	kill_act

set_roboface:
	move.w	#ptn_a+128*(36+9)+4*2,a1 	;表示位置 
	move.w	#$c400,d0
	move.w	#10-1,d1		; H size
	move.w	#7-1,d2			; V size
	move.l	#k_rtn_00,a0
	di
	jsr	mapdevr_box
	ei
	rts

;-------------------------------------------------
;	敵キャラクタの名前表示ＡＣＴ初期化
;	input)	d0.w <- message number
;-------------------------------------------------
put_cast_init:
	lsl.w	#2,d0
	lea	tbl_put_cast,a1
	movea.l	(a1,d0.w),a2
	move.w	#$9100,d0			; 顔の表示
	swap	d0
	or.l	(a2),d0
	jsr	vdpcoms
	
	lea	put_cast,a1			; 名前の表示
	jsr	make_act
	bcc	?nt
	rts
?nt:
	move.w	(a2)+,count_1(a1)		; length
	move.w	(a2)+,d0
	addi.w	#128+2,d0
;	addi.w	#64+2,d0
	move.w	d0,count_2(a1)			; v-ram address
	move.l	a2,table_sv(a1)
	rts
	
;--------------------------------------------
;	敵キャラクタの名前表示ＡＣＴ
;--------------------------------------------
put_cast:
	addq.b	#1,count_0(a0)
	move.b	count_0(a0),d0
	andi.b	#00000111b,d0
	beq	?nt
	rts
?nt:
	bsr	put_chr_cast
	subq.w	#1,count_1(a0)
	beq	?nt0
	rts
?nt0:
	jmp	kill_act
	
;------------------------------------------------ ;
put_chr_cast:
	clr.w	d1
	movea.l	table_sv(a0),a1
	move.b	(a1)+,d1
	move.l	a1,table_sv(a0)
	lea	ascii_tbl,a1
	move.w	#$e500,d0
	move.b	(a1,d1.w),d0
	move.w	count_2(a0),d5
	
	di
	jsr	setwrt
	addi.w	#128,d5
	move.w	d0,vdp_data
	ei
	
	addq.w	#2,count_2(a0)
	move.b	#_message,d0
	jmp	sout
	
end_ascii_init:
	lea	bgascii,a0
	lea	work_free,a4
	jsr	bitdevr			; bit data を展開
	move.w	#140*8-1,d0		; 140 cell
	move.l	#$11111111,d1
?lp:
	or.l	d1,(a4)+		; color ０を１に
	dbra	d0,?lp
	DMA_SET_V work_free,$500*$20,$1180,2
	rts
;---------------------------------------------
;	敵キャラクタの名前表示テーブル
;---------------------------------------------
tbl_put_cast:
	dc.l	?arr,	?ske,	?nas,	?mumy,	?dra,	?tara,	?pote,	?hap
	dc.l	?sco,	?pano,	?zon,	?wit,	?zoh,	?she,	?min,	?lul
	dc.l	?sat,	?kar
	dc.l	?cast,	?and
?cast:
	dc.w	4,ptn_a+128*(36+10)+2*18
	dc.b	"CAST",$ff
?and:
	dc.w	6,ptn_a+128*(36+10)+2*16
	dc.b	"AND...",$ff
?arr:
?ske:
?nas:
?mumy:
?dra:
	dc.w	4,ptn_a+128*(36+10)+2*18
	dc.b	"ARMS",$ff
?tara:
	dc.w	7,ptn_a+128*(36+10)+2*17
	dc.b	"FRANKLY",$ff
?pote:
	dc.w	6,ptn_a+128*(36+10)+2*17
	dc.b	"HUMPTY",$ff
?hap:
	dc.w	8,ptn_a+128*(36+10)+2*17
	dc.b	"COCONUTS",$ff
?sco:
	dc.w	13,ptn_a+128*(36+10)+2*17
	dc.b	"DAVY SPROCKET",$ff
?zon:
	dc.w	9,	ptn_a+128*(36+10)+2*17
	dc.b	"DYNAMIGHT",$ff
?pano:
	dc.w	6,	ptn_a+128*(36+10)+2*17
	dc.b	"SKWEEL",$ff
?wit:
	dc.w	8,	ptn_a+128*(36+10)+2*17
	dc.b	"GROUNDER",$ff
?zoh:
	dc.w	5,	ptn_a+128*(36+10)+2*17
	dc.b	"SPIKE",$ff
?she:
	dc.w	16,	ptn_a+128*(36+10)+2*17
	dc.b	"SIR FFUZZY-LOGIK",$ff
?min:
	dc.w	13,	ptn_a+128*(36+10)+2*17
	dc.b	"DRAGON BREATH",$ff
?lul:
	dc.w	7,	ptn_a+128*(36+10)+2*17
	dc.b	"SCRATCH",$ff
?sat:
	dc.w	12,	ptn_a+128*(36+10)+2*17
	dc.b	"DR. ROBOTNIK",$ff
?kar:
	dc.w	8,	ptn_a+128*(36+10)+2*15
	dc.b	"HAS BEAN",$ff
