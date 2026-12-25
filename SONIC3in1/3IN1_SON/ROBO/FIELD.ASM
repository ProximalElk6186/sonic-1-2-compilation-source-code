;=======================
;	地上デモ
;=======================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	public	tbl_field,	croud_init
	public	scroll_init,	monster_init
	public	ptbl_monster,	robo_cg
	public	field0,		field2
	public	field00,	field20
	public	field_init,	field_init0,	ptbl_rtn
	public	tbl_monster_init,tbl_monster_command,tbl_monster_loc
	
	extern	make_act,	make_sact,	act_for,	act_next
	extern	kill_act,	kill_act0,	kill_act1
	extern	pat_set,	chrmove
	extern	tbl_palette
	extern	print,		bitdev,		bitdevr
	
;=============================================
;	各敵キャラクタ操作コマンド処理
;=============================================
tbl_monster_command:
	dc.l	coc00,	gro00,	skw00,	open00
	dc.l	rtn00,	sir00,	ers00,	ers01,open01
	dc.l	rtn01,	sir01

;----------------------------------------
;	ロボトニックのアクションを変える
;----------------------------------------
open01:
	move.l	#?laugh,table_pc(a0)	; cge action
	move.b	#0,change_timer(a0)
	rts
?laugh:
	dc.w	21+9*$100
	dc.w	22+9*$100
	dc.w	23+9*$100
	dc.w	21+9*$100
	dc.w	22+9*$100
	dc.w	23+9*$100
	dc.w	21+9*$100
	dc.w	22+9*$100
	dc.w	23+9*$100
	dc.w	22+9*$100
	dc.w	23+9*$100
	dc.w	22+9*$100
	dc.w	23+9*$100
	dc.w	22+9*$100
	dc.w	23+9*$100
	dc.w	22+9*$100
	dc.w	23+9*$100
	dc.w	$ff00
	dc.l	?laugh

;--------------------------
;	ドット単位で消す
;--------------------------
ers00:
	move.b	#$97,d0
	jsr	sout

	lea	erace_gro,a1
	bsr	make_sact
	bcc.s	?nt
	rts
?nt:
	move.w	#49*2,count_0(a1)	; size
	move.l	#work_free+$1800+49*$20,table_pc(a1)
	rts
ers01:
	move.b	#$97,d0
	jsr	sout

	lea	erace_scr,a1
	bsr	make_sact
	bcc.s	?nt
	rts
?nt:
	move.w	#49*2,count_0(a1)	; size
	move.l	#work_free+$1800,table_pc(a1)
	rts

erace_gro:
	move.w	count_1(a0),d1
	cmpi.w	#$100,d1
	bne.s	?ok
	jmp	kill_act

?ok:	
	addi.w	#$10,count_1(a0)	; next pos
	bsr	erace_dot
	DMA_SET_V work_free+$1800+49*$20,$c1*$20,$620,2
	rts

erace_scr:
;	addi.w	#1,count_2(a0)
;	move.w	count_2(a0),d0
;	andi.b	#00000011b,d0
;	beq.s	?set
;	rts			; wait

;?set:
	move.w	count_1(a0),d1
	cmpi.w	#$100,d1
	bne.s	?ok
	jmp	kill_act

?ok:	
	addi.w	#$10,count_1(a0)	; next pos
	bsr	erace_dot
	DMA_SET_V work_free+$1800,$90*$20,$620,2
	rts

erace_dot:
	move.w	count_0(a0),d0		; loop counter
	move.l	table_pc(a0),a1
	lea	dot_table,a2
	adda.w	d1,a2			; table_top
?erace_lp:
	move.l	a2,a3
	moveq	#4-1,d2
?erace_lp2:
	move.l	(a3)+,d3
	and.l	d3,(a1)+		; mask bit
	dbra	d2,?erace_lp2
	dbra	d0,?erace_lp
	rts

;--------------------------
;	ロボトニック登場
;--------------------------
rtn00:
	move.b	#$87,d0
	jsr	sout
	lea	rtn00_act,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.b	#10110011b,chrstatus(a1)
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.l	#-$20000,dx_h(a1)		; to 128+8*28
	move.l	#$50000,dy_h(a1)
	move.b	#43,chrnum(a1)
	move.b	#30,typenum(a1)
	rts
rtn00_act:
	move.w	#12,d0
	bsr	act_for
	bsr	act_next

	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act
	
	bsr	chrmove
	move.l	dy_h(a0),d0
	subi.l	#$1270,d0
	bmi.s	?pass
	move.l	d0,dy_h(a0)	; next speed
?pass:
	move.w	py_h(a0),py_h(a1)
	move.w	px_h(a0),d0
	move.w	d0,px_h(a1)
	cmpi.w	#128+8*20,d0
	ble.s	?nt
	rts
?nt:
	move.w	#$101,monster_req
	move.w	#8,d0
	bsr	act_for
	bsr	act_next
	lea	jump_rtn,a1
	bsr	make_sact
	bcc.s	?nt2
	bra.s	?wait_to_esc

?nt2:
	movea.l	table_sv(a0),a2	; rtn 
	move.l	a2,table_sv(a1)
	move.l	#-$16000,dx_h(a1)
	move.l	#-$40000,dy_h(a1)
	move.b	#$33,chrstatus(a1)
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
?wait_to_esc:
	move.l	#-$20000,dx_h(a0)
	move.l	#-$08000,dy_h(a0)
	move.b	#10110011b,chrstatus(a0)

	move.w	#39,d0		; wait int
	bsr	act_for
	bsr	act_next
	move.b	#$96,d0
	jsr	sout
	bsr	act_next

	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act
	jsr	chrmove
	move.l	dy_h(a0),d0
	subi.l	#$2000,d0
	move.l	d0,dy_h(a0)	; next speed
	move.w	px_h(a0),d0
	cmpi.w	#128+40,d0
	bge.s	?cont
	bra	kill_act
?cont:
	rts

jump_rtn:
	jsr	chrmove
	move.l	dy_h(a0),d0
	addi.l	#$2000,d0
	move.l	d0,dy_h(a0)	; next speed
	move.w	px_h(a0),d0
	cmpi.w	#128+64,d0
	bge.s	?cont
	move.b	#$67,d0
	jsr	sout
	bra	kill_act
?cont:
	movea.l	table_sv(a0),a1
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	rts

;---------------------------------------
;	オープニングＡＣＴ
;---------------------------------------
open00:
	lea	open_chr,a1
	bsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.w	#128+8*23,px_h(a1)	; position
	move.w	#128+8*15,py_h(a1)
	move.b	#40,chrnum(a1)
	move.b	#0,typenum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.l	#open_scr,table_pc(a1)
	lea	open_chr,a1
	bsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.w	#128+8*29,px_h(a1)	; position
	move.w	#128+8*19,py_h(a1)
	move.b	#40,chrnum(a1)
	move.b	#2,typenum(a1)
	move.l	#open_gro,table_pc(a1)
	move.b	#10000000b,chrstatus(a1)
?nt:
	rts

rtn01:
	lea	open_chr,a1
	bsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.w	#128+8*24,px_h(a1)	; position
	move.w	#128-8*12,py_h(a1)
	move.b	#40,chrnum(a1)
	move.b	#0,typenum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.l	#open_scr,table_pc(a1)
	lea	open_chr,a1
	bsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.w	#128+8*30,px_h(a1)	; position
	move.w	#128-8*8,py_h(a1)
	move.b	#40,chrnum(a1)
	move.b	#2,typenum(a1)
	move.l	#open_gro,table_pc(a1)
	move.b	#10000000b,chrstatus(a1)
?nt:
	rts

open_chr:
	jmp	pat_set

open_scr:
	dc.w	00+12*$100
	dc.w	01+24*$100
	dc.w	$ff00
	dc.l	open_scr
open_gro:
	dc.w	02+45*$100
	dc.w	03+15*$100
	dc.w	$ff00
	dc.l	open_gro

;---------------------------------------
;	スクイールが動くＡＣＴ
;---------------------------------------
skw00:
	lea	?act,a1
	bsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.w	px_h(a0),scx(a1)
	move.w	py_h(a0),scy(a1)
?nt:
	rts
	
?act:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act

?act2:
	move.b	angle(a0),d0
	move.w	#28*$100,d1
	jsr	sin
	swap	d2
	add.w	scx(a0),d2
	move.w	d2,px_h(a1)
	subq.b	#1,angle(a0)
	rts

;---------------------------------------
;	グラウンダーが回るＡＣＴ
;---------------------------------------
gro00:
	lea	?act,a1
	bsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.w	px_h(a0),scx(a1)
	move.w	py_h(a0),scy(a1)
	move.l	a1,a2
	moveq	#3-1,d1
?kemuri_lp:
	lea	kemuri,a1
	bsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.l	a2,table_pc(a1)	; grounder move
	move.w	px_h(a0),scx(a1)
	move.w	py_h(a0),scy(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	#14,chrnum(a1)
	move.b	#10,typenum(a1)
	move.b	d1,count_1(a1)
	move.b	d1,d0
	lsl.b	#3,d0
	addi.b	#16,d0
	move.b	d0,angle(a1)	; set start angle
?nt:
	dbra	d1,?kemuri_lp
	rts
	
?act:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act

	cmpi.b	#$80,angle(a0)	; 手前の中心
	bne.w	?act2
	tst.b	count_1(a0)	; check flg
	beq.s	?stop_start
	tst.b	monster_req+1	; 口パクか
	bne.s	?now_kuti
	tst.b	count_2(a0)	; 口パクを終わった
	beq.s	?wait
	subq.b	#4,angle(a0)	; move start
	move.b	#0,count_1(a0)	; flg clr
	move.b	#0,count_2(a0)
?wait:
	rts

?now_kuti:
	move.b	#1,count_2(a0)	; set flg
	rts

?stop_start:
	move.b	#1,count_1(a0)	; set flg
	rts

?act2:
	move.b	angle(a0),d0
	move.w	#56*$100,d1
	jsr	sin
	swap	d2
	add.w	scx(a0),d2
	move.w	d2,px_h(a1)

	move.b	angle(a0),d0
	lsr.b	#1,d0
	move.w	#8*$100,d1
	jsr	sin
	swap	d2
	add.w	scy(a0),d2
	move.w	d2,py_h(a1)
	subq.b	#4,angle(a0)
	clr.w	d0
	move.b	angle(a0),d0
	lsr.b	#5,d0
	move.b	gro_tbl(pc,d0.w),d0
	move.b	d0,typenum(a1)
	rts

gro_tbl:
	dc.b	0,5,4,3,3,2,1,0

;----------------------------------
;	グラウンダーの煙
;----------------------------------
kemuri:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act

	movea.l	table_pc(a0),a1
	tst.b	count_1(a1)
	beq.s	?nt
	rts

?nt:	
	move.b	angle(a0),d0
	move.w	#56*$100,d1
	jsr	sin
	swap	d2
	add.w	scx(a0),d2
	move.w	d2,px_h(a0)
	addi.w	#8*2,px_h(a0)

	move.b	angle(a0),d0
	lsr.b	#1,d0
	move.w	#8*$100,d1
	jsr	sin
	swap	d2
	add.w	scy(a0),d2
	move.w	d2,py_h(a0)
	addi.w	#8*4,py_h(a0)
	subq.b	#4,angle(a0)

	addi.b	#1,count_0(a0)
	move.b	count_0(a0),d0
	andi.w	#11b,d0
	lsl.w	#2,d0
	movea.l	?kemuri_tbl(pc,d0.w),a2
	jmp	(a2)

?kemuri_tbl:
	dc.l	?off,	?big,	?off,	?small

?off:
	move.b	#0,chrstatus(a0)
	rts
?big:
	move.b	#10000000b,chrstatus(a0)
	move.b	count_1(a0),d0
	move.b	?big_tbl(pc,d0.w),d0
	move.b	d0,typenum(a0)
	rts
?big_tbl:
	dc.b	8,9,10
?small:
	move.b	#10000000b,chrstatus(a0)
	move.b	count_1(a0),d0
	move.b	?small_tbl(pc,d0.w),d0
	move.b	d0,typenum(a0)
	rts
?small_tbl:
	dc.b	8,8,9
;----------------------------------
;	ココナッツのカラーチェンジ
;----------------------------------
coc00:
	lea	coc00_act,a1
	bsr	make_sact
	move.l	a0,table_sv(a1)
	rts
	
coc00_act:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act
	addi.b	#1,count_0(a0)
	move.b	count_0(a0),d0
	move.b	d0,d1
	andi.b	#00000111b,d1
	bne.s	?end
	andi.b	#00001000b,d0
	beq.s	?nml
	move.w	#$aee,palbuf+32*3+2*10
	move.w	#$aee,palbuf+32*3+2*12
	bra.s	?set
?nml:
	move.w	#$06c,palbuf+32*3+2*10
	move.w	#$28e,palbuf+32*3+2*12
?set:
	move.b	#3,d0
	lea	palbuf+32*3,a2
	jsr	restore
?end:
	rts
	
;----------------------------------
;	サーのカラーチェンジ
;----------------------------------
sir00:
	lea	sir00_act,a1
	bsr	make_sact
	move.l	a0,table_sv(a1)
	move.b	#4,count_0(a1)
	rts
	
sir00_act:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act

	tst.b	count_0(a0)
	beq.s	?set
	subi.b	#1,count_0(a0)
	rts

?set:
	move.b	#4,count_0(a0)
	move.w	count_1(a0),d0
	addi.w	#1,d0
	cmpi.b	#27,d0
	bne.s	?ok
	moveq	#0,d0
?ok:
	move.w	d0,count_1(a0)	; next pos
	add.w	d0,d0		; d0 * 2
	move.w	sir_col(pc,d0.w),d1
	move.w	d1,palbuf+32*3+2*14
	move.b	#3,d0
	lea	palbuf+32*3,a2
	jmp	restore

sir_col:
	dc.w	$068,$06a,$08a,$08c,$0ae,$0ce,$0ee,$2ee
	dc.w	$4ee,$6ee,$8ee,$aee,$cee,$eee,$eee,$cee
	dc.w	$aee,$8ee,$6ee,$4ee,$2ee,$0ee,$0ce,$0ae
	dc.w	$08c,$08a,$06a
	
;----------------------------------
;	サーの葉っぱ	($8a)
;----------------------------------
	public	sir01
sir01:
	lea	sir01_act,a1
	bsr	make_act
	move.l	a0,table_sv(a1)
	move.w	#4,count_0(a1)
	rts
	
;--------------------------------------
sir01_act:
;	movea.l	table_sv(a0),a1
;	tst.b	chrstatus+1(a1)
;	beq	kill_act

	subq	#1,count_0(a0)
	bpl.b	?ret
	lea	?konoha,a1
	jsr	make_sact
	bcs.b	?next
	move.l	#?anm,table_pc(a1)
	move.b	#$b3,chrstatus(a1)
	move.b	#18,chrnum(a1)
	move.b	#03,typenum(a1)
	move.w	#$01c0,px_h(a1)
	jsr	rnd
	andi.w	#$3f,d0
	addi.w	#$0038,d0
	move.w	d0,py_h(a1)
	moveq	#0,d0
	jsr	rnd
	andi.w	#7,d0
	swap	d0
	asr.l	#1,d0
	addi.l	#$20000,d0
	neg.l	d0
	move.l	d0,dx_h(a1)

	move.w	#$400,sdy(a1)
	move.w	#$010,scy(a1)
	move.w	#$0c0,count_0(a1)	

?next
	jsr	rnd
	andi.w	#7,d0
	addq	#7,d0
	move.w	d0,count_0(a0)
?ret
	rts
;--------------------------------------
?konoha:
	move.b	#$bf,chrstatus(a0)
	jsr	chrmove
	jsr	pat_set

	move.w	px_h(a0),d0
	cmpi.w	#$060,d0
	bmi.b	?kill
		

	subq	#1,count_0(a0)
	bpl.b	?ret
?kill
	jmp	kill_act		


?anm:
	dc.w	03+07*$100
	dc.w	04+06*$100
	dc.w	05+05*$100
	dc.w	06+06*$100
	dc.w	$ff00
	dc.l	?anm

;-------------------------------------
;	敵キャラのＡＣＴ初期化
;-------------------------------------
monster_init:
	clr.l	d0
	move.b	monster,d0
	cmpi.b	#3,d0
	bne.s	?not_arms
	lea	bgarm2,a0
	move.w	#$2000*3,d0		; $300
	di
	jsr	bitdev			; ＣＧデータを展開
	ei
	bra.s	?normal_put
?not_arms:
	cmpi.b	#12,d0			; robotonic ?
	bne.s	?normal_put
	lea	bgmachn,a0		; put machine
	move.w	#$180*$20,d0
	bra.s	?put
?normal_put:
	clr.l	d0
	move.b	monster,d0
	lsl.w	#2,d0
	lea	tbl_monster_init,a1
	movea.l	(a1,d0.w),a0
	move.w	#$2000*4,d0		; $400
?put:
	di
	jsr	bitdev			; ＣＧデータを展開
	ei

	move.b	#$ff,monster_req+0
	move.b	#$00,monster_req+1
	
	clr.w	d0
	move.b	monster,d0
	move.b	d0,d1
;	cmpi.b	#16,d1
;	bne	?nt1
;	move.b	#12,d1
;?nt1:
	addi.b	#9,d1			; d1.b <- chrnum

	cmpi.b	#12+9,d1			; robotonic ?
	bne.s	?normal
	move.b	#43,d1
	lea	monster_rtn,a1
	bsr	make_sact
	bcc	?nt
	rts

?normal:
	lea	monster_main,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.b	#11111111b,chrstatus+1(a1)
	move.b	d1,chrnum(a1)
	move.b	#10000000b,chrstatus(a1)
	lsl.w	#2,d0
	move.w	tbl_monster_loc+0(pc,d0.w),px_h(a1)	; start position
	move.w	tbl_monster_loc+2(pc,d0.w),py_h(a1)
	movea.l	a1,a2
	rts
	
;------------------------------------------------ 敵
tbl_monster_loc:
	dc.w	128+8*18,	128-8*8	; スケルトン
	dc.w	128+8*15,	128-8*11; すけとうだら
	dc.w	128+8*16,	128-8*15	; ダイナマイト
	dc.w	128+8*13,	128-8*12	; アームズ
	dc.w	128+8*13,	128-8*8		; ナスグレイブ
	dc.w	128+8*16,	128-8*10	; グラウンダー
	dc.w	128+8*14,	128-8*12	; デビー
	dc.w	128+8*17,	128-8*9		; ココナッツ
	dc.w	128+8*16,	128-8*12	; スパイク
	dc.w	128+8*16,	128-8*12	; サー
	dc.w	128+8*15,	128-8*12	; ドラゴン
	dc.w	128+8*18,	128-8*12	; スクラッチ
	dc.w	128+8*40,	128-8*41	; ロボトニック
	dc.w	128+8*18,	128-8*12	; マミー
	dc.w	128+8*15,	128-8*10	; ハンプティ
	dc.w	128+8*16,	128-8*12	; スクイール
	dc.w	128+8*10,	128-8*12	; エンディングのサタン
	
;-----------------------------------------------------
;	敵キャラクタの展開テーブル(椅子はないよ)
;-----------------------------------------------------
	include	.\INC\graph.inc
	include	.\INC\utymd.inc
	
tbl_monster_init:
;
	dc.l	bgcoc,	bgfra,	bgdyn,	bgarm
	dc.l	bgcoc,	bggro,	bgdav,	bgcoc
	dc.l	bgspi,	bgsir,	bgdra,	bgscr
	dc.l	bgcoc,	bgcoc,	bghum,	bgskw
	dc.l	bgcoc

;	dc.l	chara_ske,	chara_tara,	chara_zon,	chara_dra
;	dc.l	chara_nas,	chara_wit,	chara_sco,	bg16
;	dc.l	chara_zoh,	chara_she,	chara_min,	chara_lul
;	dc.l	chara_sat,	chara_mumy,	chara_pote,	chara_pano
;	dc.l	chara_sat
	
;-----------------------------------
;	敵キャラクタのＡＣＴ
;-----------------------------------
monster_main:
	tst.w	line_v+0
	beq	nt_monster_main
	
	move.w	px_h(a0),monster_pos
	
	tst.b	monster_req
	beq	?nt
	
;----------------------------
	clr.b	monster_req
	
	clr.w	d0
	move.b	monster_req+1,d0
	bpl	?nt0
	
	lea	tbl_monster_command,a1
	andi.b	#01111111b,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a2
	jmp	(a2)				; 操作
?nt0:
	clr.w	d1
	move.b	monster,d1
	lea	ptbl_monster,a1
	lsl.w	#2,d1
	movea.l	(a1,d1.w),a2
	lsl.w	#2,d0
	move.l	(a2,d0.w),table_pc(a0)
	clr.w	change_timer(a0)
?nt:
	bra	pat_set
	
nt_monster_main:
	clr.b	chrstatus+1(a0)
	bsr	act_next
	bra	kill_act
	
;-----------------------------------
;	ロボトニックのＡＣＴ
;-----------------------------------
monster_rtn:
	lea	ptbl_rtn,a1
	move.l	(a1),table_pc(a0)
	jsr	act_next
	tst.w	line_v+0
	beq	nt_monster_main
	move.w	px_h(a0),monster_pos
	
	tst.b	monster_req
	beq	?nt
;----------------------------
	clr.b	monster_req
	
	clr.w	d0
	move.b	monster_req+1,d0
	bpl	?nt0
	
	lea	tbl_monster_command,a1
	andi.b	#01111111b,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a2
	jmp	(a2)				; 操作
?nt0:
	clr.w	d1
	move.b	monster,d1
	lea	ptbl_rtn,a2
	lsl.w	#2,d0
	move.l	(a2,d0.w),table_pc(a0)
	clr.w	change_timer(a0)
?nt:
	tst.b	change_timer(a0)
	beq	?nt_pat_set
	subq.b	#1,change_timer(a0)
	rts
?nt_pat_set:
	movea.l	table_pc(a0),a2		; a2 <- patturn change table address
	cmpi.b	#$fe,(a2)
	beq	?wait
	cmpi.b	#$ff,(a2)
	bne	?set
	movea.l	2(a2),a2
?set:
	move.b	(a2)+,change_timer(a0)
	move.b	(a2)+,d0
	move.b	d0,typenum(a0)
	move.l	a2,table_pc(a0)
	lsl.w	#2,d0			; d0 *4
	movea.l	robo_cg(pc,d0.w),d0	; table address
	move.l	a0,-(sp)
	DMA_SET_V	d0,$100*$20,$b00,2
	move.l	(sp)+,a0
?wait:
	rts

robo_cg:
	dc.l	bgrtn00,bgrtn01,bgrtn02,bgrtn03
	dc.l	bgrtn04,bgrtn05,bgrtn06,bgrtn07
	dc.l	bgrtn08,bgrtn09,bgrtn10,bgrtn11,bgrtn12
	dc.l	bgrtn13,bgrtn14,bgrtn15,bgrtn16
	dc.l	bgrtn17,bgrtn18,bgrtn19,bgrtn20
	dc.l	bgrtn21,bgrtn22,bgrtn23,bgrtn13
	dc.l	bgrtn14,bgrtn15,bgrtn16,bgrtn18
	dc.l	bgmachn,bgmachn,bgrtn00

;----------------------------------------------------
;	敵キャラクタのパターンチェンジテーブル
;----------------------------------------------------
ptbl_monster:
	dc.l	ptbl_coc,	ptbl_fra,	ptbl_dyn,	ptbl_arm
	dc.l	ptbl_coc,	ptbl_gro,	ptbl_dav,	ptbl_coc
	dc.l	ptbl_spi,	ptbl_sir,	ptbl_dra,	ptbl_scr
	dc.l	ptbl_rtn,	ptbl_coc,	ptbl_hum,	ptbl_skw
	dc.l	ptbl_rtn
;	dc.l	ptbl_ske,	ptbl_tara,	ptbl_zon,	ptbl_dra
;	dc.l	ptbl_nas,	ptbl_wit,	ptbl_sco,	ptbl_hap
;	dc.l	ptbl_zoh,	ptbl_she,	ptbl_min,	ptbl_lul
;	dc.l	ptbl_sat,	ptbl_mumy,	ptbl_pote,	ptbl_pano
;	dc.l	ptbl_sat
	
;------------------------------------------------ ココナッツ ;
ptbl_coc:
	dc.l	?ptbl0,	?ptbl1,	?ptbl2
	
?ptbl2:					; 口パク
	dc.w	01+6*$100
	dc.w	02+6*$100
	dc.w	01+6*$100
	dc.w	00+6*$100
	dc.w	$ff00
	dc.l	?ptbl2
?ptbl1:					; 頭をかく（２回）
	dc.w	03+04*$100
	dc.w	04+04*$100
	dc.w	06+08*$100
	dc.w	05+08*$100
	dc.w	06+08*$100
	dc.w	05+08*$100
	dc.w	04+04*$100
	dc.w	03+04*$100
	dc.w	$fe00
?ptbl0:					; 静止
	dc.w	00+24*$100
	dc.w	$ff00
	dc.l	?ptbl0
	
;------------------------------------------------ フランクリー ;
ptbl_fra:
	dc.l	?ptbl0,	?ptbl1, ?ptbl2,	?ptbl3
	
?ptbl0:					; ノーマル
	dc.w	00+8*$100
	dc.w	01+8*$100
	dc.w	02+8*$100
	dc.w	03+8*$100
	dc.w	04+8*$100
	dc.w	03+8*$100
	dc.w	02+8*$100
	dc.w	01+8*$100
	dc.w	$ff00
	dc.l	?ptbl0
?ptbl1:					; 一旦静止
	dc.w	00+08*$100
	dc.w	01+08*$100
	dc.w	02+08*$100
	dc.w	03+08*$100
	dc.w	04+08*$100
	dc.w	$fe00
?ptbl2:					; 口パク
	dc.w	04+6*$100
	dc.w	05+6*$100
	dc.w	$ff00
	dc.l	?ptbl2
?ptbl3:					; もとへ
	dc.w	04+08*$100
	dc.w	03+08*$100
	dc.w	02+08*$100
	dc.w	01+08*$100
	dc.w	00+08*$100
	dc.w	$fe00

;------------------------------------------------ デビー ;
ptbl_dav:
	dc.l	?ptbl0,	?ptbl1, ?ptbl2,	?ptbl3, ?ptbl4, ?ptbl5
?ptbl0:					; 登場＆口パク
	dc.w	00+30*$100
?ptbl01:
	dc.w	01+8*$100
	dc.w	00+8*$100
	dc.w	$ff00
	dc.l	?ptbl01
?ptbl1:					; 停止
	dc.w	00+30*$100
	dc.w	$fe00
?ptbl2:					; 身を起こす
	dc.w	00+15*$100
	dc.w	02+5*$100
	dc.w	03+15*$100
	dc.w	$fe00
?ptbl3:					; キョロキョロ
	dc.w	05+4*$100
?ptbl5:
	dc.w	06+10*$100
	dc.w	05+4*$100
	dc.w	03+4*$100
	dc.w	04+10*$100
	dc.w	03+4*$100
	dc.w	05+4*$100
	dc.w	06+10*$100
	dc.w	05+4*$100
	dc.w	03+4*$100
	dc.w	04+10*$100
	dc.w	03+4*$100
	dc.w	05+4*$100
	dc.w	06+15*$100
	dc.w	$fe00
?ptbl4:
	dc.w	06+8*$100
	dc.w	07+8*$100
	dc.w	$ff00
	dc.l	?ptbl4

;------------------------------------------------ ダイナマイト ;
ptbl_dyn:
	dc.l	?ptbl0,	?ptbl1,	?ptbl2,	?ptbl3, ?ptbl4
?ptbl2:					; ジャンプ
	dc.w	00+5*$100
	dc.w	01+5*$100
	dc.w	02+5*$100
	dc.w	03+5*$100
	dc.w	04+5*$100
	dc.w	05+6*$100
	dc.w	06+7*$100
	dc.w	07+5*$100
	dc.w	02+5*$100
	dc.w	01+5*$100
?ptbl0:
	dc.w	00+8*$100
	dc.w	$fe00

?ptbl1:					; 口パク
	dc.w	08+5*$100
	dc.w	09+5*$100
	dc.w	00+5*$100
	dc.w	08+5*$100
	dc.w	09+5*$100
	dc.w	00+5*$100
	dc.w	00+22*$100
	dc.w	08+5*$100
	dc.w	09+5*$100
	dc.w	00+22*$100
	dc.w	$ff00
	dc.l	?ptbl1

?ptbl3:					; ジャンプ（速）
	dc.w	00+3*$100
	dc.w	01+3*$100
	dc.w	02+3*$100
	dc.w	03+3*$100
	dc.w	04+3*$100
	dc.w	05+5*$100
	dc.w	06+6*$100
	dc.w	07+3*$100
	dc.w	02+3*$100
	dc.w	01+3*$100
	dc.w	00+6*$100
	dc.w	01+3*$100
	dc.w	02+3*$100
	dc.w	03+3*$100
	dc.w	04+3*$100
	dc.w	05+5*$100
	dc.w	06+6*$100
	dc.w	07+3*$100
	dc.w	02+3*$100
	dc.w	01+3*$100
	dc.w	00+3*$100
	dc.w	$fe00

?ptbl4:					; ジャンプ
	dc.w	00+5*$100
	dc.w	01+5*$100
	dc.w	02+5*$100
	dc.w	03+5*$100
	dc.w	04+5*$100
	dc.w	05+7*$100
	dc.w	06+8*$100
	dc.w	07+5*$100
	dc.w	02+5*$100
	dc.w	01+5*$100
	dc.w	$ff00
	dc.l	?ptbl4
;------------------------------------------------ アームズ ;
ptbl_arm:
	dc.l	?ptbl0,?ptbl1
	
?ptbl0:					; ノーマル
	dc.w	00+7*$100
	dc.w	01+7*$100
	dc.w	02+7*$100
	dc.w	03+7*$100
	dc.w	04+7*$100
	dc.w	05+7*$100
	dc.w	$ff00
	dc.l	?ptbl0

?ptbl1:					; エンディング
	dc.w	00+7*$100
	dc.w	01+7*$100
	dc.w	02+7*$100
	dc.w	03+7*$100
	dc.w	04+7*$100
	dc.w	06+7*$100
	dc.w	$ff00
	dc.l	?ptbl1

;------------------------------------------------ スパイク ;
ptbl_spi:
	dc.l	?ptbl0,	?ptbl1
	
?ptbl0:					; ノーマル
	dc.w	00+9*$100
	dc.w	01+4*$100
	dc.w	02+4*$100
	dc.w	03+15*$100
	dc.w	02+9*$100
	dc.w	01+8*$100
	dc.w	$ff00
	dc.l	?ptbl0

?ptbl1:					; ２回繰り返す
	dc.w	00+40*$100
	dc.w	01+4*$100
	dc.w	02+4*$100
	dc.w	03+8*$100
	dc.w	02+7*$100
	dc.w	01+6*$100
	dc.w	01+4*$100
	dc.w	02+4*$100
	dc.w	03+8*$100
	dc.w	02+7*$100
	dc.w	01+6*$100
	dc.w	$fe00

;------------------------------------------------ ドラゴン ;
ptbl_dra:
	dc.l	?ptbl0
	
?ptbl0:					; ノーマル
	dc.w	00+14*$100
	dc.w	01+11*$100
	dc.w	02+10*$100
	dc.w	01+12*$100
	dc.w	$ff00
	dc.l	?ptbl0

;------------------------------------------------ サー ;
ptbl_sir:
	dc.l	?ptbl0
	
?ptbl0:					; ノーマル
	dc.w	00+5*$100
	dc.w	01+5*$100
	dc.w	02+5*$100
	dc.w	01+5*$100
	dc.w	$ff00
	dc.l	?ptbl0

;------------------------------------------------ ハンプティ ;
ptbl_hum:
	dc.l	?ptbl0,?ptbl1,?ptbl2
	
?ptbl0:					; ノーマル
	dc.w	02+9*$100
	dc.w	01+9*$100
	dc.w	00+9*$100
	dc.w	01+9*$100
	dc.w	02+9*$100
	dc.w	03+9*$100
	dc.w	04+9*$100
	dc.w	03+9*$100
	dc.w	$ff00
	dc.l	?ptbl0

?ptbl1:
	dc.w	02+10*$100
	dc.w	05+5*$100
	dc.w	02+5*$100
	dc.w	05+5*$100
	dc.w	02+30*$100
	dc.w	05+5*$100
	dc.w	$ff00
	dc.l	?ptbl1

?ptbl2:
	dc.w	02+30*$100
	dc.w	$fe00
;------------------------------------------------ グラウンダー ;
ptbl_gro:
	dc.l	?ptbl0,	?ptbl1
?ptbl0:					; ノーマル
	dc.w	00+1*$100
	dc.w	$fe00
	dc.l	?ptbl0

?ptbl1:
	dc.w	06+10*$100
	dc.w	07+5*$100
	dc.w	06+5*$100
	dc.w	07+5*$100
	dc.w	06+30*$100
	dc.w	07+5*$100
	dc.w	$ff00
	dc.l	?ptbl1

;------------------------------------------------ スクイール ;
ptbl_skw:
	dc.l	?ptbl0
	
?ptbl0:					; ノーマル
	dc.w	00+4*$100
	dc.w	01+4*$100
	dc.w	02+4*$100
	dc.w	01+4*$100
	dc.w	00+4*$100
	dc.w	03+4*$100
	dc.w	04+4*$100
	dc.w	03+4*$100
	dc.w	$ff00
	dc.l	?ptbl0

;------------------------------------------------ スクラッチ ;
ptbl_scr:
	dc.l	?ptbl0,?ptbl1,?ptbl2,?ptbl3
	dc.l	?ptbl4,?ptbl5,?ptbl6

?ptbl0:					; 最初
	dc.w	00+4*$100
	dc.w	$fe00
?ptbl1:					; 口パク１
	dc.w	00+5*$100
	dc.w	07+5*$100
	dc.w	08+5*$100
	dc.w	07+5*$100
	dc.w	$ff00
	dc.l	?ptbl1
?ptbl2:					; 移動１
	dc.w	00+30*$100
	dc.w	01+6*$100
	dc.w	02+7*$100
	dc.w	03+60*$100
	dc.w	$fe00
?ptbl3:					; 口パク２
	dc.w	03+5*$100
	dc.w	09+5*$100
	dc.w	10+5*$100
	dc.w	09+5*$100
	dc.w	$ff00
	dc.l	?ptbl3
?ptbl4:					; 移動２
	dc.w	03+20*$100
	dc.w	04+7*$100
	dc.w	05+8*$100
	dc.w	06+30*$100
	dc.w	$fe00
?ptbl5:					; 口パク３
	dc.w	06+5*$100
	dc.w	11+5*$100
	dc.w	12+5*$100
	dc.w	11+5*$100
	dc.w	$ff00
	dc.l	?ptbl5
?ptbl6:					; 停止
	dc.w	06+50*$100
	dc.w	$fe00

;------------------------------------------------ ロボトニック ;
ptbl_rtn:
	dc.l	?ptbl0,?ptbl1,?ptbl1b
?ptbl0:
	dc.w	28+50*$100
	dc.w	$fe00
?ptbl1:
	dc.w	19+4*$100
	dc.w	20+4*$100
	dc.w	25+20*$100
	dc.w	26+10*$100
	dc.w	27+28*$100
	dc.w	24+20*$100
	dc.w	31+10*$100
?ptbl1b:
	dc.w	0+50*$100
	dc.w	1+7*$100
	dc.w	2+6*$100
	dc.w	3+7*$100
	dc.w	4+15*$100
	dc.w	5+20*$100
	dc.w	6+9*$100
	dc.w	7+20*$100
	dc.w	6+9*$100
	dc.w	8+20*$100
	dc.w	9+9*$100
	dc.w	10+10*$100
	dc.w	11+9*$100
	dc.w	12+50*$100
	dc.w	$ff00
	dc.l	?ptbl1b

;-------------------------------------------
;	背景をスクロールさせる初期化
;-------------------------------------------
scroll_gap	equ	64		; 両
scroll_init:
	lea	scroll_a,a1
	bsr	make_sact
	lea	scroll_b,a1
	bsr	make_sact
	
	move.w	#-1*8*28,line_v+0
	move.w	#-1*8*28+scroll_gap,line_v+2
	move.w	#$ffff,scrollflg
	rts
	
;----------------------------------------------------
;	背景をスクロールさせるＡＣＴscroll A
;----------------------------------------------------
scroll_a:
	tst.w	scrollflg
	beq	nt_scroll_a
	rts
	
nt_scroll_a:
	move.w	#-1*8*28,py_h(a0)
	move.l	#8*28*$10000/(8*7),dy_h(a0)
	move.w	#8*7,count_0(a0)
	bsr	act_next
	
	cmpi.b	#2+1,stage
	bcs	?nt
	
	move.l	dy_h(a0),d0
	add.l	d0,py_h(a0)
	move.w	py_h(a0),d0
	move.w	d0,line_v+0
	subq.w	#1,count_0(a0)
	beq	?nt
	rts
?nt:
	move.w	#0,line_v+0
	
	move.b	#_land,d0
	jsr	sout
	
	clr.b	drvstp
	bra	kill_act
	
;---------------------------------------------------
;	背景をスクロールさせるＡＣＴscroll B
;---------------------------------------------------
scroll_b:
	tst.w	scrollflg
	beq	nt_scroll_b
	rts
	
nt_scroll_b:
	move.w	#-1*8*28+scroll_gap,py_h(a0)
	move.l	#(8*28-scroll_gap)*$10000/(8*7),dy_h(a0)
	move.w	#8*7,count_0(a0)
	bsr	act_next
	
	cmpi.b	#2+1,stage
	bcs	?nt
	
	move.l	dy_h(a0),d0
	add.l	d0,py_h(a0)
	move.w	py_h(a0),d0
	move.w	d0,line_v+2
	subq.w	#1,count_0(a0)
	beq	?nt
	rts
?nt:
	move.w	#0,line_v+2
	
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	andi.b	#11111100b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+11
	clr.w	line_h+2
	bra	kill_act



;-------------------------------------
;	地上デモＡＣＴ初期化#0
;-------------------------------------
field_init:
	lea	print,a1
	bsr	make_sact

	clr.w	d0
	clr.w	d1
	move.b	stage,d0
	move.b	tbl_field(pc,d0.w),d1
	move.b	d1,field_cnt	
	move.b	d1,d2
	lsr.b	#1,d2
	move.b	d2,drvcmf
	
;	rts


	lsl.w	#2,d1
	movea.l	tbl_field_init(pc,d1.w),a2
	jmp	(a2)
	
tbl_field:
	dc.b	0,	0,	0,	0,	0,	0,	0,	0
	dc.b	0,	0,	0
	dc.b	0,	0,	0,	0
	dc.b	1,	1
	
tbl_field_init:
	dc.l	field0,	field0
	
;-------------------------------------
;	地上デモＡＣＴ初期化#1
;-------------------------------------
field_init0:
	clr.w	d0
	clr.w	d1
	move.b	stage,d0
	move.b	tbl_field(pc,d0.w),d1
	
	lsl.w	#2,d1
	movea.l	tbl_field_init0(pc,d1.w),a2
	jmp	(a2)
	
tbl_field_init0:
	dc.l	field00,	field00
	
;-----------------------------
;	地上#0の初期化
;-----------------------------
field0:
;	lea	bg08,a0
;	move.w	#$2000*1,d0
;	jsr	vopen
	
	move.w	#0,d0
	jsr	vdpcom
	bra	croud_init
field00:
	move.b	#1,d0
	move.b	#0,d1
	lea	tbl_palette,a2
	adda.l	#32*5,a2
	jsr	fade
	
	clr.l	d0
	move.b	monster,d0
	move.b	tbl_field_col(pc,d0.w),d0
	lsl.w	#5,d0			; * $20
	lea	tbl_palette,a2
	adda.l	d0,a2
	move.b	#3,d0			; bank 3
	move.b	#0,d1
	jmp	fade

;--------------------------------------------------------------------
;		ＵＳＡ版のカラーテーブル
;--------------------------------------------------------------------
tbl_field_col:
	dc.b	49,61,66,69,49,75,65,49,71,73,72,78,49,49,74,77,49


;-----------------------------
;	地上#2の初期化
;-----------------------------
field2:
field20:
;------------------------------
;	雲のＡＣＴ初期化
;------------------------------
croud_init:
	tst.b	field_cnt
	bne.b	?nt

	move.b	#0,title_flg
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	ori.b	#00000011b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+11
	
	lea	croud,a1
	bsr	make_sact
	bcs	?nt
	move.l	a1,ctrl_adr
	move.l	#-$010000,px_h+8*0+4(a1)
	move.l	#-$00c000,px_h+8*1+4(a1)
	move.l	#-$008000,px_h+8*2+4(a1)
	move.l	#-$004000,px_h+8*3+4(a1)
?nt:
	rts
;-------------------------
;	雲のＡＣＴ
;-------------------------
croud:
	tst.b	title_flg
	beq.s	?ok
	rts
?ok:
	move.w	#px_h,d0
	move.w	#4-1,d1
?lp:
	move.l	4(a0,d0.w),d2
	add.l	d2,0(a0,d0.w)
	addq.l	#8,d0
	dbra	d1,?lp
	
;------------------------------------------------ ;
	lea	line_h,a2
	move.w	#4*(8*11-1),d0
	move.w	line_v+2,d1
	subi.w	#-8*20,d1
	cmpi.w	#8*11,d1
	bcc	kill_act
	
	subq.w	#1,d1
	bcs	?nt0
?lp0:
	clr.l	(a2,d0.w)
	subq.w	#4,d0
	dbra	d1,?lp0
?nt0:
	clr.w	d1
	move.w	#px_h+8*3,d2
?lp1:
	clr.w	d3
	move.b	tbl_croud(pc,d1.w),d3
?lp2:
	clr.w	0(a2,d0.w)
	move.w	(a0,d2.w),2(a2,d0.w)
	subq.w	#4,d0
	bcs	?nt
	dbra	d3,?lp2
	
	addq.w	#1,d1
	subq.w	#8,d2
	bra	?lp1
?nt:
	rts

tbl_croud:
	dc.b	8*01-1,	8*01-1, 8*04-1,	$ff
	

	
;-------------------------------------------------------------------- ;
dot_table:
		dc.l	$0fff0fff,$ffffffff, $ffffffff,$ffffffff	;0
		dc.l	$0fff0fff,$ffffffff, $ff0fff0f,$ffffffff	;1
		dc.l	$0f0f0f0f,$ffffffff, $ff0fff0f,$ffffffff	;2
		dc.l	$0f0f0f0f,$ffffffff, $0f0f0f0f,$ffffffff	;3
		dc.l	$0f0f0f0f,$f0fff0ff, $0f0f0f0f,$ffffffff	;4
		dc.l	$0f0f0f0f,$f0fff0ff, $0f0f0f0f,$fff0fff0	;5
		dc.l	$0f0f0f0f,$f0f0f0f0, $0f0f0f0f,$fff0fff0	;6
		dc.l	$0f0f0f0f,$f0f0f0f0, $0f0f0f0f,$f0f0f0f0	;7
		dc.l	$0f0f0f0f,$00f000f0, $0f0f0f0f,$f0f0f0f0	;8
		dc.l	$0f0f0f0f,$00f000f0, $0f0f0f0f,$f000f000	;9
		dc.l	$0f0f0f0f,$00000000, $0f0f0f0f,$f000f000	;a
		dc.l	$0f0f0f0f,$00000000, $0f0f0f0f,$00000000	;b
		dc.l	$000f000f,$00000000, $0f0f0f0f,$00000000	;c
		dc.l	$000f000f,$00000000, $000f000f,$00000000	;d
		dc.l	$00000000,$00000000, $000f000f,$00000000	;e
		dc.l	$00000000,$00000000, $00000000,$00000000	;f
