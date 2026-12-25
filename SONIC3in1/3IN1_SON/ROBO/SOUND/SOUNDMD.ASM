;====================================================
;	メガドライブ版のサウンド管理プログラム
;====================================================
	
	public	fmedit_init
	public	sound_init,	sound,	sound_init_test
	public	sout,	bgmout,	voiceout,	sdfout,	clrsd
	public	pauon,	pauoff
	public	sdtest_init
	
	extern	make_act,	make_sact,	kill_act,	kill_act1
	extern	act_for,	act_next,	pat_set,	chrmove
	extern	setwrt
	
	even	off
fm_reg	equ	$a04000
fm_data	equ	$a04001
	
;-------------------------------------------------
;	ＦＭ音源レジスタへデータを書き込む
;	input)	d0.b <- register number
;		d1.b <- data
;-------------------------------------------------
wrtfm:
	nop
	move.b	fm_reg,d2
	bmi	wrtfm
	
	move.b	d0,fm_reg
?lp:
	nop
	move.b	fm_reg,d2
	bmi	?lp
	
	move.b	d1,fm_data
	rts
	
;-----------------------------------------
;	音程データを設定する
;	input)	d0.w <- 音程data
;-----------------------------------------
set_fnumber:
	lsl.w	#1,d0
	move.w	tbl_scale(pc,d0.w),fmbuf+0
	rts
	
;------------------------
;	音階データ
;------------------------
tbl_scale:
	dc.w	$028B	;0 仮のC0
 	dc.w	$02B2,$02DB,$0306,$0334,$0365,$0399
 	dc.w	$03CF,$0409,$0447,$0488,$04CD,$0516 ;0
	dc.w 	$0AB2,$0ADB,$0B06,$0B34,$0B65,$0B99
	dc.w	$0BCF,$0C09,$0C47,$0C88,$0CCD,$0D16 ;1
	dc.w 	$12B2,$12DB,$1306,$1334,$1365,$1399
	dc.w	$13CF,$1409,$1447,$1488,$14CD,$1516 ;2
	dc.w 	$1AB2,$1ADB,$1B06,$1B34,$1B65,$1B99
	dc.w	$1BCF,$1C09,$1C47,$1C88,$1CCD,$1D16 ;3
	dc.w 	$22B2,$22DB,$2306,$2334,$2365,$2399
	dc.w	$23CF,$2409,$2447,$2488,$24CD,$2516 ;4
	dc.w 	$2AB2,$2ADB,$2B06,$2B34,$2B65,$2B99
	dc.w	$2BCF,$2C09,$2C47,$2C88,$2CCD,$2D16 ;5
	dc.w 	$32B2,$32DB,$3306,$3334,$3365,$3399
	dc.w	$33CF,$3409,$3447,$3488,$34CD,$3516 ;6
	dc.w 	$3AB2,$3ADB,$3B06,$3B34,$3B65,$3B99
	dc.w	$3BCF,$3C09,$3C47,$3C88,$3CCD,$3D16 ;7
	
;-----------------------------------------------------
;	ＦＭ音源レジスタへ書き込む値を設定する
;-----------------------------------------------------
set_fmbuf:
	lea	fmbuf+2,a1
	move.b	work_edit+1,d0			; FB
	lsl.b	#3,d0
	or.b	work_edit+0,d0			; AL
	move.b	d0,(a1)+
	
	move.b	work_edit+2,d0			; LFO on / off
	lsl.b	#3,d0
	andi.b	#00001000b,d0
	move.b	work_edit+5,d1			; speed
	andi.b	#00000111b,d1
	or.b	d0,d1
	
	move.b	work_edit+4,d0			; AMS
	lsl.b	#4,d0
	or.b	work_edit+3,d0			; PMS
	btst	#3,d1
	bne	?nt
	clr.b	d0
?nt:
	ori.b	#11000000b,d0
	move.b	d1,(a1)+
	move.b	d0,(a1)+
	
	lea	work_edit+8,a2
	move.w	#4-1,d0
?lp:
	movem.l	d0,-(sp)
	bsr	set_fmbuf0
	movem.l	(sp)+,d0
	
	adda.l	#9,a2
	dbra	d0,?lp
	rts
	
;-----------------------------------------------
;	各オペレーションのデータをセット
;-----------------------------------------------
set_fmbuf0:
	clr.w	d0
	move.b	8(a2),d0
	move.b	?tbl(pc,d0.w),d1
	or.b	7(a2),d1
	move.b	d1,(a1)+		; DT,ML
	
	move.b	5(a2),(a1)+		; TL
	
	move.b	6(a2),d0
	lsl.b	#6,d0
	or.b	0(a2),d0
	move.b	d0,(a1)+		; KS,AR
	
	move.b	1(a2),d0
	ori.b	#10000000b,d0
	move.b	d0,(a1)+		; AM,DR
	
	move.b	2(a2),(a1)+		; SR
	
	move.b	4(a2),d0
	lsl.b	#4,d0
	or.b	3(a2),d0
	move.b	d0,(a1)+		; SL,RR
	rts
	
?tbl:
	dc.b	01110000b,	01100000b,	01010000b,	00000000b
	dc.b	00010000b,	00100000b,	00110000b
	
;------------------------------------------------
;	ＦＭ音源を鳴らす
;	input)	d0.w <- 音程ﾃﾞｰ
ﾀ;		d1.b <- channel
;		a1 <- register table address
;------------------------------------------------
fmwrt:
	movem.l	a1,-(sp)
	movem.l	d1,-(sp)
	bsr	set_fnumber
	bsr	set_fmbuf
	movem.l	(sp)+,d1
	move.b	d1,(a1)+		; key off
	ori.b	#11110000b,d1
	move.b	d1,(a1)+		; key on
	movem.l	(sp)+,a1
	
	z80stop
	;lea	tbl_fmwrt0,a1
	lea	fmbuf,a2
?lp:
	move.b	(a1)+,d0
	cmpi.b	#$ff,d0
	beq	?nt
	move.b	(a2)+,d1
	bsr	wrtfm
	bra	?lp
?nt:
	z80start
	rts
	
tbl_fmwrt0:
	dc.b	$a4,	$a0		; f-number,block
	dc.b	$b0			; fb,al
	dc.b	$22			; lfo
	dc.b	$b4			; ams,pms
	
	dc.b	$30,$40,$50,$60,$70,$80
	dc.b	$38,$48,$58,$68,$78,$88
	dc.b	$34,$44,$54,$64,$74,$84
	dc.b	$3c,$4c,$5c,$6c,$7c,$8c
	
	dc.b	$28			; key on
	dc.b	$28			; key on
	dc.b	$ff
	
tbl_fmwrt1:
	dc.b	$a5,	$a1		; f-number,block
	dc.b	$b1			; fb,al
	dc.b	$22			; lfo
	dc.b	$b5			; ams,pms
	
	dc.b	$31,$41,$51,$61,$71,$81
	dc.b	$39,$49,$59,$69,$79,$89
	dc.b	$35,$45,$55,$65,$75,$85
	dc.b	$3d,$4d,$5d,$6d,$7d,$8d
	
	dc.b	$28			; key on
	dc.b	$28			; key on
	dc.b	$ff
	
;-------------------------------------------
;	ＦＭ音色エディタのＡＣＴ初期化
;-------------------------------------------
fmedit_init:
	bsr	screen_init
	bsr	value_init
	lea	fmedit,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.w	#8,px_h(a1)
	rts
	
;----------------------------------------
;	ＦＭ音色エディタのＡＣＴ
;----------------------------------------
fmedit:
	move.w	#4,d0
	jsr	act_for
	jsr	act_next
	
	;	#$BGR
	move.w	#$eee,palbuf+32*0+2*15
	move.w	#$02c,palbuf+32*1+2*15
	move.w	#$e02,palbuf+32*2+2*15
	move.w	#$0e2,palbuf+32*3+2*15
	
	move.b	#0,d0
	lea	palbuf+32*0,a2
	jsr	restore
	
	move.b	#1,d0
	lea	palbuf+32*1,a2
	jsr	restore
	
	move.b	#2,d0
	lea	palbuf+32*2,a2
	jsr	restore
	
	move.b	#3,d0
	lea	palbuf+32*3,a2
	jsr	restore
	jsr	act_next
	
	move.w	px_h(a0),d0
	addq.b	#1,count_0(a0)
	move.b	count_0(a0),d1
	andi.b	#00000001b,d1
	btst	#0,chrstatus+1(a0)
	bne	?nt
	ori.b	#00000001b,d1
?nt:
	bsr	put_prm
	
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	btst	#_start,d0
	bne	nt_fmedit
	
	btst	#_trig0,d0
	bne	nt_trig0
	
	bsr	check_trig1
	bsr	check_trig2
	
	move.b	keydt1,d0
	or.b	keydt1_b,d0
	
	btst	#_up,d0
	bne	nt_up
	
	btst	#_right,d0
	bne	nt_right
	
	btst	#_down,d0
	bne	nt_down
	
	btst	#_left,d0
	bne	nt_left
	rts
	
nt_fmedit:
	di
	movem.l	a0,-(sp)
	bsr	sound_init
	movem.l	(sp)+,a0
	ei
	clr.b	drvstp
	bra	kill_act
	
;--------------------------------
;	Ａボタンが押された
;--------------------------------
nt_trig0:
	move.b	#_piro,d0
	bsr	sout
	
	move.w	px_h(a0),d0
	subi.w	#47,d0
	bcc	?nt
	eori.b	#00000001b,chrstatus+1(a0)
	rts
?nt:
	cmpi.w	#3,d0
	bcs	data_save
	subi.w	#3,d0
	bra	data_load
	
;-----------------------------------------
;	データロード
;	input)	d0.w <- data number
;-----------------------------------------
data_load:
	move.w	d0,d1
	addq.w	#1,d1
	lsl.w	#6,d1
	lea	work_edit,a1
	lea	work_edit,a2
	adda.l	d1,a2
	
	move.w	#44-1,d1
?lp:
	move.b	(a2)+,(a1)+
	dbra	d1,?lp
	bra	value_init0
	
;-----------------------------------------
;	データセーブ
;	input)	d0.w <- data number
;-----------------------------------------
data_save:
	move.w	d0,d1
	addq.w	#1,d1
	lsl.w	#6,d1
	lea	work_edit,a1
	lea	work_edit,a2
	adda.l	d1,a2
	
	move.w	#44-1,d1
?lp:
	move.b	(a1)+,(a2)+
	dbra	d1,?lp
	
	lea	work_edit+44,a1
	move.b	#1,(a1,d0.w)
	bra	value_init0
	
;--------------------------------
;	Ｂボタンチェック
;--------------------------------
check_trig1:
	move.b	keydt,d0
	or.b	keydt_b,d0
	lsr.b	#3,d0
	move.b	chrstatus+1(a0),d1
	eor.b	d1,d0
	andi.b	#00000010b,d0
	bne	?nt
	rts
?nt:
	eori.b	#00000010b,chrstatus+1(a0)
	btst	#1,chrstatus+1(a0)
	beq	nt_keyoff
	
	clr.w	d0
	move.b	work_edit+6,d0
	lea	tbl_fmwrt0,a1
	move.b	#0,d1
	bra	fmwrt
	
nt_keyoff:
	move.b	#$28,d0
	move.b	#00000000b,d1
	
	z80stop
	bsr	wrtfm
	z80start
	rts
	
;--------------------------------
;	Ｃボタンチェック
;--------------------------------
check_trig2:
	move.b	keydt,d0
	or.b	keydt_b,d0
	lsr.b	#3,d0
	move.b	chrstatus+1(a0),d1
	eor.b	d1,d0
	andi.b	#00000100b,d0
	bne	?nt
	rts
?nt:
	eori.b	#00000100b,chrstatus+1(a0)
	btst	#2,chrstatus+1(a0)
	beq	nt_keyoff0
	
	clr.w	d0
	move.b	work_edit+7,d0
	lea	tbl_fmwrt1,a1
	move.b	#1,d1
	bra	fmwrt
	
nt_keyoff0:
	move.b	#$28,d0
	move.b	#00000001b,d1
	
	z80stop
	bsr	wrtfm
	z80start
	rts
	
;---------------------------
;	上が押された
;---------------------------
nt_up:
	move.w	#0,d0
	btst	#0,chrstatus+1(a0)
	beq	move_cursor
	
	move.b	#10,d0
	bra	edit_value
	
;---------------------------
;	右が押された
;---------------------------
nt_right:
	move.w	#1,d0
	btst	#0,chrstatus+1(a0)
	beq	move_cursor
	
	move.b	#1,d0
	bra	edit_value
	
;---------------------------
;	下が押された
;---------------------------
nt_down:
	move.w	#2,d0
	btst	#0,chrstatus+1(a0)
	beq	move_cursor
	
	move.b	#-10,d0
	bra	edit_value
	
;---------------------------
;	左が押された
;---------------------------
nt_left:
	move.w	#3,d0
	btst	#0,chrstatus+1(a0)
	beq	move_cursor
	
	move.b	#-1,d0
	bra	edit_value
	
;----------------------------
;	数値を変更する
;----------------------------
edit_value:
	move.w	px_h(a0),d1
	mulu	#10,d1
	lea	tbl_prm,a1
	adda.l	d1,a1			; a1 <- paramater data address
	
	move.w	px_h(a0),d1
	lea	work_edit,a2
	add.b	d0,(a2,d1.w)
	roxr.b	#1,d2
	eor.b	d2,d0
	bpl	?nt
	clr.b	(a2,d1.w)
?nt:
	move.b	prm_max(a1),d0
	cmp.b	(a2,d1.w),d0
	bcc	?nt0
	move.b	d0,(a2,d1.w)
?nt0:
	move.b	#_piko,d0
	bra	sout
	
;-----------------------------------
;	カーソルを移動させる
;-----------------------------------
move_cursor:
	movem.l	d0,-(sp)
	move.w	px_h(a0),d0
	clr.b	d1
	bsr	put_prm
	movem.l	(sp)+,d0
	
	move.w	px_h(a0),d1
	mulu	#10,d1
	lea	tbl_prm,a1
	adda.l	d1,a1			; a1 <- paramater data address
	
	clr.w	d1
	move.b	prm_u(a1,d0.w),d1
	move.w	d1,px_h(a0)
	
	move.b	#_piko,d0
	bra	sout
	
;--------------------------------------------------------------------
;	各パラメータを表示
;	input)	d0.w <- prm. number
;		d1.b <- color status(0 : normal , 1 : current)
;--------------------------------------------------------------------
put_prm:
	lea	work_edit,a1
	clr.w	d2
	move.b	(a1,d0.w),d2		; d2.w <- value
	
	move.w	d0,d4
	mulu	#10,d4
	lea	tbl_prm,a1
	adda.l	d4,a1			; a1 <- paramater data address
	
	move.w	#$a000,d3
	tst.b	d1
	bne	?nt
	
	move.w	#$8000,d3		; d3.w <- ptn data
	cmpi.w	#47,d0
	bcs	?nt
	
	move.w	#$e000,d3
?nt:
	clr.w	d0
	move.b	prm_sts(a1),d0
	lsl.w	#2,d0
	;clr.w	d0
	movea.l	?tbl(pc,d0.w),a2
	jmp	(a2)
?tbl:
	dc.l	put_number,	put_onoff,	put_scale,	put_number0
	dc.l	put_str
	
;--------------------------------------------------
;	アスキーからフォント番号へコンバート
;	input)	d0.b <- ascii code
;	output)	d0.b <- font number
;	modifies)	only d0
;--------------------------------------------------
conv:
	movem.l	d1,-(sp)
	clr.w	d1
?lp:
	cmp.b	tbl_font(pc,d1.w),d0
	beq	?nt
	addq.w	#1,d1
	bra	?lp
?nt:
	lsl.w	#1,d1
	move.b	d1,d0
	movem.l	(sp)+,d1
	rts
	
tbl_font:
	dc.b	' .=+-0123456789abcdefghijklmnopqrstuvwxyz'
	
;---------------------------------------------------
;	絶対値を表示
;	input)	d2.w <- value
;		d3.w <- ptn data
;		a1 <- paramater data address
;---------------------------------------------------
put_number:
	movem.l	d3,-(sp)
	bsr	get_number
	movem.l	(sp)+,d3
	
	lea	work_screen,a2
	move.w	prm_adr(a1),d5
	move.w	d5,d6
	addi.w	#128,d6
	
	clr.w	d0
	move.b	prm_len(a1),d0
	move.w	#3,d2
	sub.w	d0,d2
	subq.w	#1,d0
	lea	number,a1
	adda.w	d2,a1
?lp:
	move.b	(a1)+,d2
	addq.b	#5,d2
	lsl.b	#1,d2
	move.b	d2,d3
	move.w	d3,(a2,d5.w)
	ori.b	#00000001b,d3
	move.w	d3,(a2,d6.w)
	addq.w	#2,d5
	addq.w	#2,d6
	dbra	d0,?lp
	rts
	
get_number:
	clr.l	d3
	move.w	d2,d3
	divu	#10,d3
	swap	d3
	move.b	d3,number+2
	clr.w	d3
	swap	d3
	divu	#10,d3
	move.b	d3,number+0
	swap	d3
	move.b	d3,number+1
	rts
	
;---------------------------------------------------
;	符号付きの数字を表示
;	input)	d2.w <- value
;		d3.w <- ptn data
;		a1 <- paramater data address
;---------------------------------------------------
put_number0:
	lsl.w	#2,d2
	lea	work_screen,a2
	move.w	prm_adr(a1),d5
	lea	?tbl,a1
	move.w	d5,d6
	addi.w	#128,d6
	move.w	#4-1,d4
?lp:
	move.b	(a1,d2.w),d0
	addq.w	#1,d2
	bsr	conv
	move.b	d0,d3
	move.w	d3,(a2,d5.w)
	ori.b	#00000001b,d3
	move.w	d3,(a2,d6.w)
	addq.w	#2,d5
	addq.w	#2,d6
	dbra	d4,?lp
	rts
	
?tbl
	dc.b	'-3=7'
	dc.b	'-2=6'
	dc.b	'-1=5'
	dc.b	' 0=0'
	dc.b	'+1=1'
	dc.b	'+2=2'
	dc.b	'+3=3'
	
;---------------------------------------------------
;	ＯＮかＯＦＦを表示
;	input)	d2.w <- value
;		d3.w <- ptn data
;		a1 <- paramater data address
;---------------------------------------------------
put_onoff:
	lea	work_screen,a2
	move.w	prm_adr(a1),d5
	move.w	d5,d6
	addi.w	#128,d6
	
	lea	?off,a1
	tst.b	d2
	beq	?nt
	lea	?on,a1
?nt:
	move.w	#3-1,d2
?lp:
	move.b	(a1)+,d0
	bsr	conv
	move.b	d0,d3
	move.w	d3,(a2,d5.w)
	ori.b	#00000001b,d3
	move.w	d3,(a2,d6.w)
	addq.w	#2,d5
	addq.w	#2,d6
	dbra	d2,?lp
	rts
	
?on:
	dc.b	' on'
?off:
	dc.b	'off'
	
;---------------------------------------------------
;	文字列を表示
;	input)	d2.w <- value
;		d3.w <- ptn data
;		a1 <- paramater data address
;---------------------------------------------------
put_str:
	mulu	#5,d2
	lea	work_screen,a2
	move.w	prm_adr(a1),d5
	lea	?tbl,a1
	move.w	d5,d6
	addi.w	#128,d6
	move.w	#5-1,d4
?lp:
	move.b	(a1,d2.w),d0
	addq.w	#1,d2
	bsr	conv
	move.b	d0,d3
	move.w	d3,(a2,d5.w)
	ori.b	#00000001b,d3
	move.w	d3,(a2,d6.w)
	addq.w	#2,d5
	addq.w	#2,d6
	dbra	d4,?lp
	rts
	
?tbl
	dc.b	'save1'
	dc.b	'save2'
	dc.b	'save3'
	dc.b	'load1'
	dc.b	'load2'
	dc.b	'load3'
	
;---------------------------------------------------
;	音程を表示
;	input)	d2.w <- value
;		d3.w <- ptn data
;		a1 <- paramater data address
;---------------------------------------------------
put_scale:
	mulu	#3,d2
	lea	work_screen,a2
	move.w	prm_adr(a1),d5
	lea	?tbl,a1
	move.w	d5,d6
	addi.w	#128,d6
	move.w	#3-1,d4
?lp:
	move.b	(a1,d2.w),d0
	addq.w	#1,d2
	bsr	conv
	move.b	d0,d3
	move.w	d3,(a2,d5.w)
	ori.b	#00000001b,d3
	move.w	d3,(a2,d6.w)
	addq.w	#2,d5
	addq.w	#2,d6
	dbra	d4,?lp
	rts
	
?tbl
	dc.b	'c0 ','c0+','d0 ','d0+','e0 ','f0 ','f0+','g0 '
	dc.b	'g0+','a0 ','a0+','b0 '
	dc.b	'c1 ','c1+','d1 ','d1+','e1 ','f1 ','f1+','g1 '
	dc.b	'g1+','a1 ','a1+','b1 '
	dc.b	'c2 ','c2+','d2 ','d2+','e2 ','f2 ','f2+','g2 '
	dc.b	'g2+','a2 ','a2+','b2 '
	dc.b	'c3 ','c3+','d3 ','d3+','e3 ','f3 ','f3+','g3 '
	dc.b	'g3+','a3 ','a3+','b3 '
	dc.b	'c4 ','c4+','d4 ','d4+','e4 ','f4 ','f4+','g4 '
	dc.b	'g4+','a4 ','a4+','b4 '
	dc.b	'c5 ','c5+','d5 ','d5+','e5 ','f5 ','f5+','g5 '
	dc.b	'g5+','a5 ','a5+','b5 '
	dc.b	'c6 ','c6+','d6 ','d6+','e6 ','f6 ','f6+','g6 '
	dc.b	'g6+','a6 ','a6+','b6 '
	dc.b	'c7 ','c7+','d7 ','d7+','e7 ','f7 ','f7+','g7 '
	dc.b	'g7+','a7 ','a7+','b7 '
	
;---------------------------------
;	各パラメータデータ
;---------------------------------
prm_adr	equ	0
prm_len	equ	2
prm_sts	equ	3
prm_max	equ	4
prm_u	equ	6
prm_r	equ	7
prm_d	equ	8
prm_l	equ	9
	
prm	macro	_x,_y,_len,_sts,_max,_u,_r,_d,_l
	dc.w	_y*128+_x*2
	dc.b	_len,	_sts,	_max,	0
	dc.b	_u,	_r,	_d,	_l
	endm
	
tbl_prm:
	;prm	x,	y,	length,	status,	max,	u,r,d,l
	prm	5,	2,	1,	0,	7,	5,1,8,1		; AL
	prm	9,	2,	1,	0,	7,	5,0,8,0		; FB
	
	prm	8,	16,	3,	1,	1,	35,6,3,7	; LFO
	prm	10,	18,	1,	0,	7,	2,47,4,50	; PMS
	prm	10,	20,	1,	0,	3,	3,48,5,51	; AMS
	prm	10,	22,	1,	0,	7,	4,49,0,52	; SPD
	
	prm	26,	16,	3,	2,	12*8-1,	39,7,47,2	; B
	prm	31,	16,	3,	2,	12*8-1,	41,2,50,6	; C
	
	prm	8,	6,	2,	0,	31,	0,9,17,16	; ar
	prm	11,	6,	2,	0,	31,	0,10,18,8	; dr
	prm	14,	6,	2,	0,	31,	1,11,19,9	; sr
	prm	17,	6,	2,	0,	15,	1,12,20,10	; rr
	prm	20,	6,	2,	0,	15,	49,13,21,11	; sl
	prm	23,	6,	3,	0,	127,	49,14,22,12	; tl
	prm	28,	6,	1,	0,	3,	52,15,23,13	; ks
	prm	30,	6,	2,	0,	15,	52,16,24,14	; ml
	prm	33,	6,	2,	3,	6,	52,8,25,15	; dt
	
	prm	8,	8,	2,	0,	31,	8,18,26,25	; ar
	prm	11,	8,	2,	0,	31,	9,19,27,17	; dr
	prm	14,	8,	2,	0,	31,	10,20,28,18	; sr
	prm	17,	8,	2,	0,	15,	11,21,29,19	; rr
	prm	20,	8,	2,	0,	15,	12,22,30,20	; sl
	prm	23,	8,	3,	0,	127,	13,23,31,21	; tl
	prm	28,	8,	1,	0,	3,	14,24,32,22	; ks
	prm	30,	8,	2,	0,	15,	15,25,33,23	; ml
	prm	33,	8,	2,	3,	6,	16,17,34,24	; dt
	
	prm	8,	10,	2,	0,	31,	17,27,35,34	; ar
	prm	11,	10,	2,	0,	31,	18,28,36,26	; dr
	prm	14,	10,	2,	0,	31,	19,29,37,27	; sr
	prm	17,	10,	2,	0,	15,	20,30,38,28	; rr
	prm	20,	10,	2,	0,	15,	21,31,39,29	; sl
	prm	23,	10,	3,	0,	127,	22,32,40,30	; tl
	prm	28,	10,	1,	0,	3,	23,33,41,31	; ks
	prm	30,	10,	2,	0,	15,	24,34,42,32	; ml
	prm	33,	10,	2,	3,	6,	25,26,43,33	; dt
	
	prm	8,	12,	2,	0,	31,	26,36,2,43	; ar
	prm	11,	12,	2,	0,	31,	27,37,2,35	; dr
	prm	14,	12,	2,	0,	31,	28,38,2,36	; sr
	prm	17,	12,	2,	0,	15,	29,39,2,37	; rr
	prm	20,	12,	2,	0,	15,	30,40,6,38	; sl
	prm	23,	12,	3,	0,	127,	31,41,6,39	; tl
	prm	28,	12,	1,	0,	3,	32,42,7,40	; ks
	prm	30,	12,	2,	0,	15,	33,43,7,41	; ml
	prm	33,	12,	2,	3,	6,	34,35,7,42	; dt
	
	prm	26,	18,	3,	1,	1,	0,0,0,0		; flg0
	prm	26,	20,	3,	1,	1,	0,0,0,0		; flg1
	prm	26,	22,	3,	1,	1,	0,0,0,0		; flg2
	
	prm	20,	18,	5,	4,	0,	6,50,48,3	; sv0
	prm	20,	20,	5,	4,	0,	47,51,49,4	; sv1
	prm	20,	22,	5,	4,	0,	48,52,12,5	; sv2
	
	prm	30,	18,	5,	4,	0,	7,3,51,47	; ld0
	prm	30,	20,	5,	4,	0,	50,4,52,48	; ld1
	prm	30,	22,	5,	4,	0,	51,5,14,49	; ld2
	
;-------------------------------
;	画面表示の初期化
;-------------------------------
screen_init:
	lea	tbl_screen_init,a1
	lea	work_screen,a2
	
	move.w	#128,d5
	move.w	#28/2-1,d4
	
lp_screen_init:
	move.w	#40-1,d3
?lp:
	move.b	(a1)+,d0
	bsr	?sub
	
	ori.b	#00000001b,d1
	move.w	d1,(a2,d5.w)
	andi.b	#11111110b,d1
	move.w	d1,(a2)+
	dbra	d3,?lp
	
	move.w	#24-1,d3
?lp0:
	move.w	#$8000,(a2,d5.w)
	move.w	#$8000,(a2)+
	dbra	d3,?lp0
	adda.l	#128,a2
	dbra	d4,lp_screen_init
	rts
	
?sub:
	clr.w	d1
?lp1:
	cmp.b	?tbl(pc,d1.w),d0
	beq	?nt
	addq.w	#1,d1
	bra	?lp1
?nt:
	lsl.w	#1,d1
	ori.w	#$e000,d1
	rts
?tbl:
	dc.b	' .=+-0123456789abcdefghijklmnopqrstuvwxyz'
	
tbl_screen_init:
	;dc.b	'0123456789012345678901234567890123456789'
	dc.b	'                                        '
	dc.b	'   al  fb                               '
	dc.b	'        ar dr sr rr sl  tl ks ml dt     '
	dc.b	'   op.1                                 '
	dc.b	'   op.2                                 '
	dc.b	'   op.3                                 '
	dc.b	'   op.4                                 '
	dc.b	'                                        '
	dc.b	'   lfo=                 b=   c=         '
	dc.b	'    pms             save1=    load1     '
	dc.b	'    ams             save2=    load2     '
	dc.b	'  speed             save3=    load3     '
	dc.b	'                                        '
	dc.b	'                                        '
	
;---------------------------------
;	編集データの初期化
;---------------------------------
value_init:
	lea	work_edit,a1
	move.w	#4-1,d0
	
lp_value_init:
	move.w	#64-1,d1
	lea	tbl_value_init,a2
?lp:
	move.b	(a2)+,(a1)+
	dbra	d1,?lp
	dbra	d0,lp_value_init
	
value_init0:
	move.w	#52,d0
	clr.w	d1
?lp0:
	movem.l	d0,-(sp)
	bsr	put_prm
	movem.l	(sp)+,d0
	dbra	d0,?lp0
	rts
	
tbl_value_init:
	dc.b	0,	0
	dc.b	0,	0,	0,	0
	dc.b	0,	0
	dc.b	31,	0,	0,	15,	0,0,0,0,3
	dc.b	31,	0,	0,	15,	0,0,0,0,3
	dc.b	31,	0,	0,	15,	0,0,0,0,3
	dc.b	31,	0,	0,	15,	0,0,0,0,3
	dc.b	0,0,0,	0,1,2,	3,4,5
	
;---------------------------------------
;	サウンドトラックのＡＣＴ
;---------------------------------------
	
bgm_num		equ	dx_h+0
se0_num		equ	dx_h+1
se1_num		equ	dx_l+0
se2_num		equ	dx_l+1
voice_num	equ	dy_h+0
cmd_num		equ	dy_h+1
	
sdtest_init:
	di
	bsr	sound_init_test
	ei
	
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
	
;----------------------------------------------------
;	サウンドドライバを常駐する
;			* 割り込み禁止して呼ぶ
;----------------------------------------------------
sound_init:
	move.w	#$100,z80req		;z80 bus request set
	bsr	sound_init0		;z80 reset & wait
?lp:
	btst.b	#0,z80req		;z80が止まるまで待つ
	bne.b	?lp
	
	lea	$7e000,a0
	lea	sdtop,a1
	move.w	#$2000-1,d0
?lp0:
	move.b	(a0)+,(a1)+
	dbra	d0,?lp0
	move.b	#$00,sdtop+$1f00+0
	move.b	#$07,sdtop+$1f00+1
	move.b	#$80,sdtop+$1f00+2
	move.b	#$07,sdtop+$1f00+3
	
	bsr	sound_init0
	move.w	#$000,z80req		; z80 bus request reset
	
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	
nt_sound_init:
	cmpi.b	#8,sd_ptr
	bcs	?nt
	rts
?nt:
	if	0
	clr.w	d0
	move.b	sd_ptr,d0
	addq.b	#1,sd_ptr
	lea	sd_req,a2
	move.b	#bgm_game,8*0(a2,d0.w)
	endif
	
	rts
	
;------------------------------------------------ z80 reset and wait ;
sound_init0:
	move.w	#$0000,z80rst		; z80 reset
	nop				; wait
	nop
	nop
	nop
	nop
	nop
	nop
	nop				; wait
	nop
	nop
	nop
	nop
	nop
	nop
	move.w	#$0100,z80rst		; z80 on
	rts
	
;----------------------------------------------------
;	サウンドドライバを止める
;			* 割り込み禁止して呼ぶ
;----------------------------------------------------
sound_init_test:
	move.w	#$100,z80req		;z80 bus request set
	bsr	sound_init0		;z80 reset & wait
?lp:
	btst.b	#0,z80req		;z80が止まるまで待つ
	bne.b	?lp
	
	lea	$7e000,a0
	lea	sdtop,a1
	move.w	#$2000-1,d0
?lp0:
	move.b	(a0)+,(a1)+
	dbra	d0,?lp0
	
	move.b	#$00,sdtop+$1f00+0
	move.b	#$07,sdtop+$1f00+1
	move.b	#$80,sdtop+$1f00+2
	move.b	#$07,sdtop+$1f00+3
	
	move.b	#$c3,sdtop+0
	move.b	#$00,sdtop+1
	move.b	#$00,sdtop+2
	
	bsr	sound_init0
	move.w	#$000,z80req		; z80 bus request reset
	
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	bra	nt_sound_init
	
;--------------------------------------------
;	効果音のリクエスト
;	input)	d0.b <- request number
;--------------------------------------------
sout:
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
	move.b	d0,soutbuf+3
	rts
	
;---------------------------------------
;	サウンドのフェードアウト
;---------------------------------------
sdfout:
	move.b	#$f3,soutbuf+0
	move.b	#$20,soutbuf+1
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
	move.b	#$fa,soutbuf+0
	move.b	d0,soutbuf+1
	move.b	#$ff,soutbuf+2
	rts
	
;-----------------------------------------
;	サウンドのリクエストを実行
;-----------------------------------------
sound:
	z80stop
	move.b	sdtop+$0024,d0
	or.b	sdtop+$0026,d0
	bne	nt_sound
	
	bsr	set_sdcmd
	bsr	set_bgm
	bsr	set_sound
nt_sound:
	z80start
	rts
	
;-------------------------------------------
;	コマンドのリクエストを実行
;-------------------------------------------
set_sdcmd:
	cmpi.b	#8,sd_ptr
	bcs	?nt
	rts
?nt:
	tst.b	soutbuf+0
	bne	?nt0
	rts
?nt0:
	clr.w	d0
	move.b	sd_ptr,d0
	addq.b	#1,sd_ptr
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
	cmpi.b	#8,sd_ptr
	bcs	?nt
	rts
?nt:
	tst.b	soutbuf+3
	bne	?nt0
	rts
?nt0:
	clr.w	d0
	move.b	sd_ptr,d0
	addq.b	#1,sd_ptr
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
	
	cmpi.b	#8,sd_ptr
	bcc	nt_set_sound
	
	clr.w	d1
	move.b	sd_ptr,d1
	addq.b	#1,sd_ptr
	move.b	(a2,d0.w),(a3,d1.w)
	clr.b	(a2,d0.w)
	
nt_set_sound:
	dbra	d0,lp_set_sound
	rts
	
;-------------------------------------------------------------------- ;
