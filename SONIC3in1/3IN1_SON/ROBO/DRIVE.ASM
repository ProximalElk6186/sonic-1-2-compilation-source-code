;==============================
;	シーケンス制御
;==============================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	public	drive_init,	drive,	check_fade
	
	extern	tbl_drive,	tbl_palette
	extern	make_act,	make_sact,	bitdev
	extern	kill_act,	act_for,	act_next
	
;------------------------------------
;	シーケンス制御初期化
;------------------------------------
drive_init:
	move.l	#tbl_drive,drvadr
	clr.b	drvcmf
	clr.b	drvstp
	rts
	
;---------------------------------------------
;	シーケンス制御ルーチンエントリ
;---------------------------------------------
drive:
	tst.b	drvstp
	beq	lp_drive
	rts
	
lp_drive:
	clr.b	drvend
	movea.l	drvadr,a0
	move.w	(a0)+,d1		; command number
	move.w	(a0)+,d0		; parameter#0
	move.l	a0,drvadr
	
	asl.w	#2,d1
	movea.l	tbl_cmd(pc,d1.w),a0
	jsr	(a0)
	tst.b	drvend			; if drvend=0 then continue driving
	beq	lp_drive
	rts
	
;===========================================
;	各コマンド処理
;	input)	d0.w <- parameter#0
;===========================================
_cmdnum	defl	0
	
tbl_cmd:
	cmd	drive_end
	cmd	section_end
	cmd	wait_int
	cmd	wait_fade
	
	cmd	memory_write
	cmd	call_routine
	
	cmd	jmp_to
	cmd	jz_to
	cmd	jnz_to
	cmd	on_goto
	
	cmd	set_screen
	cmd	load_data
	cmd	do_vdpcom
	
	cmd	set_palette
	cmd	fade_in
	
	cmd	bgm_request
	cmd	sound_request
	cmd	sound_out
	cmd	sound_clear
	cmd	sampling_go
	cmd	load_cmm
	cmd	fade_in2	
	cmd	load_data2

;--------------------------------------
;	シーケンスを停止させる
;--------------------------------------
drive_end:
	subq.l	#2,drvadr
	move.b	#$ff,drvend
	move.b	#$ff,drvstp
	rts
	
;---------------------------
;	ステップ終了
;---------------------------
section_end:
	subq.l	#2,drvadr
	move.b	#$ff,drvend
	rts
	
;--------------------------
;	n/60秒待つ
;--------------------------
wait_int:
	move.b	#$ff,drvend
	move.b	#$ff,drvstp
	lea	?act,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.w	d0,count_act(a1)
	rts
	
?act:
	bsr	act_next
	
	clr.b	drvstp
	bra	kill_act
	
;-----------------------------------------------
;	フェードイン、アウトの終了を待つ
;-----------------------------------------------
wait_fade:
	subq.l	#2,drvadr
	move.b	#$ff,drvend
	move.b	#$ff,drvstp
	lea	?act,a1
	bra	make_sact
	
?act:
	bsr	check_fade
	bcc	?nt
	rts
?nt:
	clr.b	drvstp
	bra	kill_act
	
;--------------------------------------------------
;	フェードイン、アウトの終了チェック
;	output)	cy <- 0 : 終了している
;--------------------------------------------------
check_fade:
	lea	fadebuf,a2
	move.w	#4-1,d0
?lp:
	tst.w	(a2)
	bne	nt_check_fade
	adda.l	#fbuf_size,a2
	dbra	d0,?lp
	clc
	rts
	
nt_check_fade:
	stc
	rts
	
;-----------------------------
;	メモリアクセス
;-----------------------------
memory_write:
	movea.l	drvadr,a0
	swap	d0
	move.w	(a0)+,d0
	move.w	(a0)+,d1
	move.l	a0,drvadr
	
	move.l	d0,a0
	move.w	d1,(a0)
	rts
	
;-----------------------------------
;	サブルーチン呼びだし
;-----------------------------------
call_routine:
	movea.l	drvadr,a0
	swap	d0
	move.w	(a0)+,d0
	move.l	a0,drvadr
	
	movea.l	d0,a0
	jmp	(a0)
	
;---------------------------------
;	無条件絶対ジャンプ
;---------------------------------
jmp_to:
	movea.l	drvadr,a0
	swap	d0
	move.w	(a0),d0
	move.l	d0,drvadr
	rts
	
;-------------------------------------------
;	フラグが０のとき絶対ジャンプ
;-------------------------------------------
jz_to:
	tst.b	drvcmf
	beq	jmp_to
	
	addq.l	#2,drvadr
	rts
	
;-----------------------------------------------
;	フラグが０以外のとき絶対ジャンプ
;-----------------------------------------------
jnz_to:
	tst.b	drvcmf
	bne	jmp_to
	
	addq.l	#2,drvadr
	rts
	
;-------------------------------
;	テーブルジャンプ
;-------------------------------
on_goto:
	movea.l	drvadr,a0
	clr.w	d1
	move.b	drvcmf,d1
	cmp.w	d0,d1
	bcs	?nt
	
	move.w	d0,d1
	subq.w	#1,d1
?nt:
	lsl.w	#2,d1
	move.l	(a0,d1.w),d2
	move.l	d2,drvadr
	rts
	
;------------------------------------
;	スクリーンモードの設定
;------------------------------------
set_screen:
	bra	screen
	
;--------------------------------------------------------------------
;	グラフィックデータをＶＲＡＭに展開
;	parameter)	v-ram address(word),data address(long)
;--------------------------------------------------------------------
load_data:
	movea.l	drvadr,a1
	move.l	(a1)+,a0		; a0 <- data address
	move.l	a1,drvadr
	bra	vopen
	
;--------------------------------------------------------------------
;	グラフィックデータをＶＲＡＭに展開　ステージチェック付き
;	parameter)	v-ram address(word),data address(long)
;--------------------------------------------------------------------
load_data2:
	cmpi.b	#15,stage		; ロボトニックステージ？
	bne.s	?normal
	move.w	#$2000*1,d0		; $100 セル目から
?normal:
	movea.l	drvadr,a1
	move.l	(a1)+,a0		; a0 <- data address
	move.l	a1,drvadr
	bra	vopen
	
;--------------------------------------------------------------------
;	グラフィックデータをＶＲＡＭに展開 ( ＣＭＭ　を使用 )
;	parameter)	v-ram address(word),data address(long)
;--------------------------------------------------------------------
load_cmm:
	movea.l	drvadr,a1
	move.l	(a1)+,a0		; a0 <- data address
	move.l	a1,drvadr
	di
	jsr	bitdev
	ei
	rts

;-----------------------------------
;	ＶＤＰコマンドの実行
;-----------------------------------
do_vdpcom:
	bra	vdpcom
	
;----------------------------------------------------------
;	フェードイン
;	input)	d0 <- data number*$100+bank number
;----------------------------------------------------------
fade_in:
	move.b	d0,d1		; d1 <- bank number
	lsr.w	#3,d0
	andi.l	#$1fff,d0
	lea	tbl_palette,a2
	add.l	d0,a2
	move.b	d1,d0		; d0 <- bank number
	
	movea.l	drvadr,a0
	move.b	(a0)+,d1	; d1.b <- wait
	move.b	(a0)+,d2	; d2.b <- dummy
	move.l	a0,drvadr
	bra	fade

	public	fade_in2
fade_in2:
	tst.b	field_cnt
	bne.b	?fd2_1	

	move.b	d0,d1		; d1 <- data bank number
	lsr.w	#3,d0
	andi.l	#$1fff,d0
	move.w	d0,d3
	lea	tbl_palette,a2
	add.l	d0,a2
	move.b	d1,d0		; d0 <- bank number

	movea.l	drvadr,a0
	move.b	(a0)+,d1	; d1.b <- wait
	move.b	(a0)+,d2	; d2.b <- dummy
	move.l	a0,drvadr
	tst.w	d3
	beq.b	?fd2_0	
	bra	fade
?fd2_0
	rts
?fd2_1
	moveq	#0,d2	
	movea.l	drvadr,a0
	move.b	(a0)+,d1	; d1.b <- wait
	move.b	(a0)+,d2	; d2.b <- dummy
	move.l	a0,drvadr

	lea	tbl_palette,a2
	asl.w	#5,d2
	adda.w	d2,a2		
	bra	fade

	
;--------------------------------------------------------
;	パレット設定
;	input)	d0 <- data number*$100+bank number
;--------------------------------------------------------
set_palette:
	move.b	d0,d1		; d1 <- bank number
	lsr.w	#3,d0
	andi.l	#$1fff,d0
	lea	tbl_palette,a2
	add.l	d0,a2
	move.b	d1,d0		; d0 <- bank number
	bra	restore
	
;---------------------------------
;	ＢＧＭのリクエスト
;---------------------------------
bgm_request:
	jmp	bgmout
	
;---------------------------------
;	効果音のリクエスト
;---------------------------------
sound_request:
	jmp	sout
	
;---------------------------------------
;	サウンドのフェードアウト
;---------------------------------------
sound_out:
	subq.l	#2,drvadr
	jmp	sdfout
	
;-------------------------------
;	サウンドの初期化
;-------------------------------
sound_clear
	subq.l	#2,drvadr
	jmp	clrsd
	
;----------------------------------------
;	サンプリングのリクエスト
;----------------------------------------
sampling_go:
	jmp	voiceout
	
;-------------------------------------------------------------------- ;
