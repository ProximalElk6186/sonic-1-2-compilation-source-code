;===============================
;	特殊なＡＣＴ処理
;===============================
	
kar_bonus	equ	10000	; karbncleを地面に落とした時のボーナス
big_bonus	equ	12000	; 巨大ぷよを地面に落とした時のボーナス

	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	public	set_item
	public	puyo_kar_init,	puyo_big_init
	public	ptbl_puyo_kar0,	ptbl_puyo_big
	
	extern	add_score
	extern	make_act,	make_sact
	extern	kill_act,	kill_act0,	kill_act1
	extern	act_for,	act_next,	chrmove,	pat_set
	extern	setloc_puyo,	check_coll,	check_coll_land
	extern	nt_puyo_over
	extern	move_puyox,	move_puyoy
	extern	get_blockadr,	put_puyo
	
;----------------------------------
;	アイテムぷよの設定
;----------------------------------
set_item:
	move.b	gamemode,d0
	eori.b	#00000010b,d0
	or.b	level_h(a0),d0
	bne	noset_item
	
	movea.l	table_pc(a0),a1
	tst.b	nextflg(a1)
	bmi	noset_item
	cmpi.w	#2,nextcnt(a1)
	bcs	noset_item
	
	jsr	get_blockadr
	movea.l	a2,a3
	adda.l	#fieldflg-block,a2	; a2 <- fieldflg address
	adda.l	#thinkflg-block,a3	; a3 <- thinkflg address
	
	cmpi.w	#6*9,8(a2)
	bcc	nt_set_item
	
	move.w	#5*2,d0
	clr.b	d1
?lp:
	cmpi.b	#2+1,0(a3,d0.w)
	bcc	?nt
	addq.b	#1,d1
?nt:
	subq.w	#2,d0
	bcc	?lp
	
	cmpi.b	#2,d1
	bcc	nt_set_item
	
noset_item:
	rts
	
;------------------------------------------------ ;
nt_set_item:
	tst.b	nextflg(a1)
	bne	?nt
	
	jsr	rnd
	andi.b	#00000001b,d0
	move.b	d0,nextflg(a1)
?nt:
	move.b	#25,d0
	addi.b	#01000001b,nextflg(a1)
	btst	#0,nextflg(a1)
	beq	?nt0
	move.b	#26,d0
?nt0:
	move.b	d0,nextclr1+0(a1)
	move.b	d0,nextclr1+1(a1)
	clr.w	nextcnt(a1)
	rts
	
;-------------------------------------------
;	ボーナス加算
;	input)	d0.l <- bonus point
;-------------------------------------------
add_bonus:
	movea.l	table_sv(a0),a1
	
	push	a0
	movea.l	a1,a0
	jsr	add_score
	pop	a0
	rts
	
;--------------------------------------------
;	カーバンクルぷよＡＣＴの初期化
;--------------------------------------------
puyo_kar_init:
	lea	puyo_kar,a1
	bsr	make_sact
	
	move.b	actid(a0),actid(a1)
	move.l	a0,table_sv(a1)
	move.b	player(a0),player(a1)
	move.b	#25,chrnum(a1)
	move.b	#69,typenum(a1)
	move.w	#2,block_x(a1)
	move.w	#1,block_y(a1)
	move.w	#0,ofset_x(a1)
	move.w	#0,ofset_y(a1)
	;move.b	#0,optloc(a1)
	move.l	#ptbl_puyo_kar0,table_pc(a1)
	ori.b	#00000001b,chrstatus+1(a0)
	rts
	
ptbl_puyo_kar0:
	dc.w	0+4*$100
	dc.w	1+5*$100
	dc.w	0+4*$100
	dc.w	2+5*$100
	dc.w	$ff00
	dc.l	ptbl_puyo_kar0
	
ptbl_puyo_kar1:
	dc.w	3+4*$100
	dc.w	4+5*$100
	dc.w	3+4*$100
	dc.w	5+5*$100
	dc.w	$ff00
	dc.l	ptbl_puyo_kar1
	
ptbl_puyo_kar2:
	dc.w	6+4*$100
	dc.w	7+5*$100
	dc.w	6+4*$100
	dc.w	8+5*$100
	dc.w	$ff00
	dc.l	ptbl_puyo_kar2
	
;-------------------------------------
;	カーバンクルぷよＡＣＴ
;-------------------------------------
puyo_kar:
	bsr	setloc_puyo
	move.b	#10000000b,chrstatus(a0)
	tst.b	karreq
	bne	puyo_kar_main
	
	move.b	player(a0),d0
	ori.b	#10000000b,d0
	move.b	d0,karreq+0
	move.b	#$ff,karreq+1
	bsr	act_next
	
	tst.b	karreq+1
	beq	?nt
	rts
?nt:
	move.w	#16,d0
	bsr	act_for
	bsr	act_next
	
;------------------------------------------------ main loop ;
puyo_kar_main:
	bsr	act_next
	
	movea.l	table_sv(a0),a1
	btst	#0,chrstatus+1(a1)
	beq	nt_puyo_over
	
	bsr	pat_set
	cmpi.w	#3,block_y(a0)
	bcc	?nt
	move.b	#69,typenum(a0)
?nt:
	bsr	move_puyox
	bsr	move_puyoy
	bcs	nt_puyo_kar
	bra	setloc_puyo
	
;-----------------------------------------
;	カーバンクルぷよが着地した
;-----------------------------------------
nt_puyo_kar:
	move.b	#_land,d0
	bsr	sout
	
	bsr	get_blockadr
	move.w	block_x(a0),d0
	addq.w	#1,block_y(a0)
	move.w	block_y(a0),d1
	cmpi.w	#14,d1
	bcc	nt_puyo_kar0		; 拍子抜け
	
	mulu	#6,d1
	add.w	d1,d0
	lsl.w	#1,d0
	move.w	d0,count_0(a0)
	move.b	(a2,d0.w),d1
	andi.b	#11110000b,d1
	cmpi.b	#11100000b,d1
	bcs	?nt
	move.b	#10000000b,d1		; 透明ぷよの時は赤ぷよにする
?nt:
	move.b	d1,angle(a0)		; 目的の色*16+$80
	move.w	#1,dy_h(a0)
	
lp_puyo_kar:
	move.w	#16,count_1(a0)
	bsr	act_next
	
	move.b	count_1+1(a0),d0
	andi.b	#00000011b,d0
	bne	?nt0
	move.b	#_change,d0
	bsr	sout
?nt0:
	bsr	pat_set
	move.w	dx_h(a0),d0
	add.w	d0,px_h(a0)
	move.w	dy_h(a0),d0
	add.w	d0,py_h(a0)
	subq.w	#1,count_1(a0)
	beq	?nt
	rts
?nt:
	bsr	get_blockadr
	move.w	count_0(a0),d0
	move.b	angle(a0),(a2,d0.w)
	di
	bsr	put_puyo
	ei
	
	bsr	get_kardir
	bcc	lp_puyo_kar
	
;------------------------------------------------ 着地 ;
nt_puyo_kar1:
	movea.l	table_sv(a0),a1
	bclr	#0,chrstatus+1(a1)
	
	move.b	#10101111b,chrstatus(a0)
	move.l	#?ptbl,table_pc(a0)
	move.w	#3,dx_h(a0)
	move.w	#0,dy_h(a0)
	move.w	#26*$100,sdx(a0)
	move.w	#08*$100,sdy(a0)
	move.w	px_h(a0),scx(a0)
	move.w	#0,scy(a0)
	tst.b	player(a0)
	beq	?nt
	move.w	#-2,dx_h(a0)
?nt:
	bsr	act_next
	
	bsr	pat_set
	bsr	chrmove
	bcs	kill_kar
	rts
	
?ptbl:
	dc.w	13+1*$100
	dc.w	36+1*$100
	dc.w	38+1*$100
	dc.w	37+1*$100
	dc.w	$ff00
	dc.l	?ptbl
	
;------------------------------------------------ いきなり着地 ;
nt_puyo_kar0:
	move.b	#10000010b,chrstatus(a0)
	move.w	#-1,dx_h(a0)
	move.l	#?left,table_pc(a0)
	tst.b	player(a0)
	beq	?nt
	
	move.w	#1,dx_h(a0)
	move.l	#?right,table_pc(a0)
?nt:
	movea.l	table_sv(a0),a1
	bclr	#0,chrstatus+1(a1)
	move.l	#kar_bonus,d0
	bsr	add_bonus
	bsr	act_next
	
	bsr	pat_set
	cmpi.b	#67,typenum(a0)
	bcc	?nt0
	rts
?nt0:
	move.w	dx_h(a0),d0
	add.w	d0,px_h(a0)
	move.w	px_h(a0),d0
	subi.w	#128-8,d0
	cmpi.w	#8*42,d0
	bcc	kill_kar
	rts
	
?right:
	dc.w	55+8*$100
	dc.w	56+8*$100
	dc.w	68+6*$100
	dc.w	$ff00
	dc.l	?right
	
?left:
	dc.w	59+8*$100
	dc.w	60+8*$100
	dc.w	67+8*$100
	dc.w	$ff00
	dc.l	?left
	
;------------------------------------------
;	カーバンクルぷよＡＣＴの消去
;------------------------------------------
kill_kar:
	move.b	player(a0),d0
	ori.b	#10000000b,d0
	cmp.b	karreq+0,d0
	bne	kill_act
	move.b	#$ff,karreq+1
	bra	kill_act
	
;-----------------------------------------------
;	カーバンクルぷよが進む方向を決める
;		cy <- 1 : 終わった
;-----------------------------------------------
get_kardir:
	bsr	get_blockadr
	lea	tbl_puyo_kar,a1
	
	eori.b	#10000000b,chrstatus+1(a0)
	;bpl	?nt
	
	bsr	rnd
	andi.w	#$0001,d0
	bsr	get_kardir0
	bcs	?nt
	rts
?nt:
	cmpi.w	#13,block_y(a0)
	bcc	nt_get_kardir
	
	addq.w	#1,block_y(a0)
	addi.w	#12,count_0(a0)
	move.w	#0,dx_h(a0)
	move.w	#1,dy_h(a0)
	move.l	#ptbl_puyo_kar0,table_pc(a0)
	clc
	rts
	
;------------------------------------------------ ;
nt_get_kardir:
	stc
	rts
	
;--------------------------------------------------------
;	左右どちらかに進もうと試みる
;	input)	d0.w <- direction(0:left , 1:right)
;--------------------------------------------------------
get_kardir0:
	move.w	d0,d1
	mulu	#10,d1
	move.w	block_x(a0),d2
	add.w	0(a1,d1.w),d2
	cmpi.w	#6,d2
	bcc	nt_get_kardir		; flame out
	
	move.w	count_0(a0),d3
	add.w	4(a1,d1.w),d3
	move.b	(a2,d3.w),d4
	bpl	nt_get_kardir		; blank
	
	andi.b	#11110000b,d4
	cmp.b	angle(a0),d4
	beq	nt_get_kardir
	
	move.w	d2,block_x(a0)
	move.w	d3,count_0(a0)
	move.w	0(a1,d1.w),dx_h(a0)
	move.w	2(a1,d1.w),dy_h(a0)
	move.l	6(a1,d1.w),table_pc(a0)
	clc
	rts
	
nt_get_kardir0:
	stc
	rts
	
tbl_puyo_kar:
	dc.w	-1,	0		; 左
	dc.w	-2
	dc.l	ptbl_puyo_kar1
	
	dc.w	1,	0		; 右
	dc.w	2
	dc.l	ptbl_puyo_kar2
	
;------------------------------------
;	巨大ぷよＡＣＴの初期化
;------------------------------------
puyo_big_init:
	lea	puyo_big,a1
	bsr	make_sact
	
	move.b	actid(a0),actid(a1)
	move.l	a0,table_sv(a1)
	move.b	player(a0),player(a1)
	move.b	#26,chrnum(a1)
	move.b	#3,typenum(a1)
	move.w	#2,block_x(a1)
	move.w	#1,block_y(a1)
	move.w	#0,ofset_x(a1)
	move.w	#0,ofset_y(a1)
	move.b	#1,optloc(a1)
	move.l	#?ptbl,table_pc(a1)
	ori.b	#00000001b,chrstatus+1(a0)
	rts
	
?ptbl:
	dc.w	$fe00
	
;----------------------------
;	巨大ぷよＡＣＴ
;----------------------------
puyo_big:
	bsr	setloc_puyo
	addi.w	#8,px_h(a0)
	move.b	#10000000b,chrstatus(a0)
	bsr	act_next
	
;------------------------------------------------ main loop ;
	movea.l	table_sv(a0),a1
	btst	#0,chrstatus+1(a1)
	beq	nt_puyo_over
	
	bsr	pat_set
	cmpi.w	#3,block_y(a0)
	bcc	?nt
	cmpi.b	#3,typenum(a0)
	bcc	?nt
	addi.b	#3,typenum(a0)
?nt:
	bsr	move_puyox
	bsr	move_puyoy
	bcs	nt_puyo_big
	bsr	setloc_puyo
	addi.w	#8,px_h(a0)
	rts
	
;---------------------------------
;	巨大ぷよが着地した
;---------------------------------
nt_puyo_big:
	bsr	act_next
	bsr	pat_set
	bcs	?nt
	
	cmpi.w	#3,block_y(a0)
	bcc	?nt1
	cmpi.b	#3,typenum(a0)
	bcc	?nt1
	addi.b	#3,typenum(a0)
?nt1:
	rts
	
;------------------------------------------------ 落下する ;
?nt:
	bsr	get_blockadr
	move.w	block_x(a0),d0
	lsl.w	#1,d0
	clr.w	12*0+0(a2,d0.w)
	clr.w	12*0+2(a2,d0.w)
	clr.w	12*1+0(a2,d0.w)
	clr.w	12*1+2(a2,d0.w)
	
	move.b	#0,typenum(a0)
	cmpi.w	#13,block_y(a0)
	bcs	?nt3
	
	move.l	#big_bonus,d0
	bsr	add_bonus
	bra	nt_puyo_big0
?nt3:
	move.w	block_x(a0),d0
	move.w	block_y(a0),d1
	addq.w	#1,d1
	mulu	#6,d1
	add.w	d1,d0
	lsl.w	#1,d0
	move.w	d0,count_0(a0)
	move.w	py_h(a0),angle(a0)		; 初期座標
	clr.w	scx(a0)				; 移動量保存
	
	move.b	#10000101b,chrstatus(a0)
	move.w	#26*$100,sdy(a0)
	move.w	#$ffff,scy(a0)
	bsr	act_next
	
	bsr	chrmove
	cmpi.w	#6,dy_h(a0)
	bcs	?nt2
	move.l	#6*$10000,dy_h(a0)
?nt2:
	bsr	eat_puyo
	cmpi.w	#128+8*25,py_h(a0)
	bcc	?nt0
	rts
?nt0:
	move.w	#128+8*25,py_h(a0)
	move.l	#ptbl_puyo_big,table_pc(a0)
	move.w	#64*2,count_0(a0)
	move.b	#_land_big,d0
	bsr	sout
	
;------------------------------------------------ 飛んで行く ;
nt_puyo_big0:
	bsr	big_quake_init
	move.b	#10110111b,chrstatus(a0)
	neg.l	dy_h(a0)
	move.w	#52*$100,sdy(a0)
	move.w	#$ffff,scy(a0)
	
	move.w	#128*$100,dx_l(a0)
	tst.b	player(a0)
	bne	?nt
	neg.l	dx_h(a0)
?nt:
	bsr	act_next
	
	bsr	pat_set
	bsr	chrmove
	cmpi.w	#128+8*(28+2),py_h(a0)
	bcc	nt_puyo_big1
	rts
	
nt_puyo_big1:
	movea.l	table_sv(a0),a1
	bclr	#0,chrstatus+1(a1)
	bra	kill_act
	
ptbl_puyo_big:
	dc.w	1+2*$100
	dc.w	0+1*$100
	dc.w	2+3*$100
	dc.w	0+1*$100
	dc.w	1+3*$100
	dc.w	0+1*$100
	dc.w	2+2*$100
	dc.w	0+1*$100
	dc.w	$fe00
	
;-------------------------------------
;	巨大ぷよがぷよを食べる
;-------------------------------------
eat_puyo:
	move.w	py_h(a0),d0
	sub.w	angle(a0),d0		; d0.w <- 移動量
	lsr.w	#4,d0
	cmp.w	scx(a0),d0
	bne	?nt
	rts
?nt:
	move.w	d0,scx(a0)
	
	bsr	get_blockadr
	move.w	count_0(a0),d0
	
	movem.l	d0,-(sp)
	bsr	food_init
	movem.l	(sp)+,d0
	
	move.w	#$00ff,0(a2,d0.w)
	move.w	#$00ff,2(a2,d0.w)
	addi.w	#12,count_0(a0)
	
	di
	bsr	put_puyo
	ei
	move.b	#_eat,d0
	bra	sout
	
;--------------------------------------------------------
;	食べられるぷよの初期化
;	input)	a2 <- block data address
;		d0.w <- block data offset address
;--------------------------------------------------------
food_init:
	move.w	#2-1,d1
	clr.l	d5
	clr.w	d6
	movea.l	table_sv(a0),a1
	move.b	level_h(a1),d6
	addq.b	#1,d6
	mulu	#10,d6
	
lp_food_init:
	move.b	(a2,d0.w),d2
	bpl	nt_food_init
	
	lsr.b	#4,d2
	andi.b	#00000111b,d2
	cmpi.b	#00000110b,d2
	beq	nt_food_init		; 透明ぷよ
	
	move.w	#2-1,d4
?lp:
	lea	food,a1
	bsr	make_act
	bcs	?nt
	
	move.b	actid(a0),actid(a1)
	move.b	#10000011b,chrstatus(a1)
	move.b	d2,chrnum(a1)
	move.b	#4,typenum(a1)
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	d1,d3
	eori.b	#00000001b,d3
	lsl.w	#4,d3
	add.w	d3,px_h(a1)
	move.w	#8,count_1(a1)
	move.l	#ptbl_food,table_pc(a1)
?nt:
	dbra	d4,?lp
	add.l	d6,d5
	
nt_food_init:
	addq.w	#2,d0
	dbra	d1,lp_food_init
	
	move.l	d5,d0
	bsr	add_bonus
	rts
	
ptbl_food:
	dc.w	04+03*$100
	dc.w	05+01*$100
	dc.w	06+02*$100
	dc.w	05+01*$100
	dc.w	$ff00
	dc.l	ptbl_food
	
;-----------------------------------
;	食べられるぷよＡＣＴ
;-----------------------------------
food:
	tst.w	count_0(a0)
	bne	nt_food
	
	tst.w	count_1(a0)
	beq	kill_act
	
	subq.w	#1,count_1(a0)
	move.w	count_1(a0),d1
	addq.w	#1,d1
	lsl.w	#1,d1
	move.w	d1,count_0(a0)
	bsr	rnd
	move.w	#2*$100,d1
	bsr	sin
	move.l	d2,dx_h(a0)
	bsr	cos
	move.l	d2,dy_h(a0)
	
nt_food:
	subq.w	#1,count_0(a0)
	bsr	chrmove
	bcs	kill_act
	bra	pat_set
	
;-----------------------------------------
;	巨大ぷよの地震ＡＣＴ初期化
;-----------------------------------------
big_quake_init:
	bsr	get_blockadr
	move.w	d0,d1
	andi.w	#$007f,d1		; d0.w <- scroll data offset address
	move.w	block_x(a0),d2
	mulu	#12,d2
	move.w	#6-1,d0
	
lp_big_quake_init:
	lea	big_quake,a1
	bsr	make_sact
	bcs	?nt
	
	move.b	actid(a0),actid(a1)
	move.b	#$80,angle(a1)
	move.w	d1,count_0(a1)		; scroll data offset address
	move.w	tbl_big_quake(pc,d2.w),d3
	move.w	dy_h(a0),d4
	lsl.w	#1,d4
	addi.w	#4,d4
	mulu	d4,d3
	move.w	d3,dist(a1)
?nt:
	addq.w	#4,d1
	addq.w	#2,d2
	dbra	d0,lp_big_quake_init
	rts
	
_qke0	equ	$100
_qke1	equ	$080
_qke2	equ	$040
_qke3	equ	$000
_qke4	equ	$000
	
tbl_big_quake:
	dc.w	_qke0,	_qke0,	_qke1,	_qke2,	_qke3,	_qke4
	dc.w	_qke1,	_qke0,	_qke0,	_qke1,	_qke2,	_qke3
	dc.w	_qke2,	_qke1,	_qke0,	_qke0,	_qke1,	_qke2
	dc.w	_qke3,	_qke2,	_qke1,	_qke0,	_qke0,	_qke1
	dc.w	_qke4,	_qke3,	_qke2,	_qke1,	_qke0,	_qke0
	
;-----------------------------------
;	巨大ぷよの地震ＡＣＴ
;-----------------------------------
big_quake:
	move.b	angle(a0),d0
	ori.b	#10000000b,d0
	move.w	dist(a0),d1
	bsr	sin
	swap	d2
	lea	line_v+0,a1
	move.w	count_0(a0),d0
	move.w	d2,(a1,d0.w)
	
	subq.b	#4,angle(a0)
	bcs	kill_act
	rts
	
;-------------------------------------------------------------------- ;
