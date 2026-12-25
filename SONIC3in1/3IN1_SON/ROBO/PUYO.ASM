;=========================================================================
;
;		メガドライブ(アーケード)“ぷよぷよ”
;
;			December.1991 - August.1992 市俄古
;
;=========================================================================
	
white	macro
	;move.w #($80+07)*256+00001111b,vdp_control
	endm
	
black	macro
	;move.w #($80+07)*256+00000001b,vdp_control
	endm
	
yellow	macro
	;move.w #($80+07)*256+00001100b,vdp_control
	endm
	
;------------------------------------------------ DMA転送の代用macro;
mv_vram	macro	_sadr,_dadr,_length
	lea	_sadr,a1
	move.w	#(((_dadr).and.$3fff)+$4000),vdp_control
	move.w	#((_dadr)/$4000).and.$0003,vdp_control
	move.w	#_length-1,d0
?lp#:
	move.w	(a1)+,vdp_data
	dbra	d0,?lp#
	endm
	
mv_sram	macro	_sadr,_dadr,_length
	lea	_sadr,a1
	move.l	#(((_dadr).and.$7f)+$4000)*$10000+$10,vdp_control
	move.w	#_length-1,d0
?lp#:
	move.w	(a1)+,vdp_data
	dbra	d0,?lp#
	endm
	
;------------------------------------------------ ;
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	public	work_end,	intcnt_v,	intcnt_h,	palbuf
	public	check_credit,	timing,	stack,start,h_int,v_int
	
	extern	pause,	setwrt
	extern	sound_init_test
	extern	drive,	drive_init,	tbl_drive_test
	extern	action,	act_init,	act_init_sp
	extern	putspt,	putspt_init
	extern	setptn
	extern	get_ramcrc,	set_ramcrc
	extern	boxwrt
	
	org	$000000
	

error		EQU	$200	;@@@
nouse_int	EQU	$200	;@@@
trap		EQU	$200	;@@@

;----------------------------------------------------------------
;	vector ( manual p.97 ) * 68000 programmer's hand book
;---------------------------------------------------------------
	dc.l	stack,	start		;$00
	blkl	23,	error		;$08
	dc.l	nouse_int		;level 1(auto vector) $64
	dc.l	nouse_int		;level 2(    〃     ) $68
	dc.l	nouse_int		;level 3(    〃     ) $6c
	dc.l	h_int			;level 4(    〃     ) $70
	dc.l	nouse_int		;level 5(    〃     ) $74
	dc.l	v_int			;level 6(    〃     ) $78
	dc.l	nouse_int		;level 7(    〃     ) $7c
	blkl	16,trap			;$80
	blkl	16,error		;$c0
	
;------------------------------------------------------------------------------
	dc.b	'SEGA MEGA DRIVE '	;100
	dc.b	'(C)SEGA 1993.SEP'	;110　会社名、リリース年月
	dc.b	"Dr. Robotnik's M"	;120　国内ゲームタイトル
	dc.b	'ean Bean Machine'	;130
	dc.b	'                '	;140
	dc.b	"Dr. Robotnik's M"	;150　海外ゲームタイトル
	dc.b	'ean Bean Machine'	;160　
	dc.b	'                '	;170
	dc.b	'GM MK-1706 -40'	;180 good number
	dc.w	$0348 			;18e check sum
	dc.b	'J               '	;190 controller（ジョイスティック使用）
	dc.l	$00000000,$000fffff	;1a0 ROM の start/end address (8Mbit)
	dc.l	$00ff0000,$00ffffff	;1a8 RAM の start/end address
	blkb	$40,' '			;1b0 - 1ef memo
	dc.b	'J               '	;1f0　対応国データ（日本．アジア）
	
;-------------------------------------------------------------------- ;
	.global	start
start:
	include .\INC\icd_blk4.prg
	di
	bsr	wait_dma
	bsr	all_init
	ei
	
;----------------------------
;	メインループ
;----------------------------
puyo:
	;black
	bsr	timing			;sync
	;white
	
	jsr	pause
	bsr	keyscn
	bsr	drive
	bsr	action
	jsr	putspt			;Total put
	bra	puyo
	
;--------------------------
;	タイミング
;--------------------------
timing:
	lea.l	intcnt_v,a0
	move.w	(a0),d0
?lp:
	cmp.w	(a0),d0
	beq.b	?lp
	rts
	
;---------------------------------------
;	スコアランキングの初期化
;---------------------------------------
record_init:
	lea	tbl_record_init,a1
	lea	record,a2
	move.w	#(16*5*2)/4-1,d0
	
lp_record_init:
	move.l	(a1)+,(a2)+
	dbra	d0,lp_record_init
	rts
	
tbl_record_init:
	include	.\INC\record.inc


;---------------------------------------------------------
;ねーむえんとりー中にりせっとぼたんを押されたときの対処.
;---------------------------------------------------------
record_init2:
	lea	record,a1
	moveq	#10-1,d0
?lp
	move.l	0(a1),d1
	bpl.b	?nt
	move.l	#$1b1b1bff,d1
?nt
	move.l	d1,(a1)
	lea	$10(a1),a1
	dbra	d0,?lp
	rts

	
;-------------------------------------
;	ディップスイッチの設定
;-------------------------------------
dipsw_init:
	move.b	#2,dipsw_rank
	move.b	#1,dipsw_battle
	move.b	#$00,voice_sw		; sampling off
	
	move.b	#2,dipsw_key0+0		; player#0 trig_a
	move.b	#1,dipsw_key0+1		; player#0 trig_b
	move.b	#2,dipsw_key0+2		; player#0 trig_c
	
	move.b	#2,dipsw_key1+0		; player#1 trig_a
	move.b	#1,dipsw_key1+1		; player#1 trig_b
	move.b	#2,dipsw_key1+2		; player#1 trig_c
	rts
	
;-------------------------------
;	ＤＭＡ終了を待つ
;-------------------------------
wait_dma:
	nop
	nop
	nop
	nop
	move.w	vdp_read,d0
	btst	#1,d0
	bne	wait_dma
	rts
	
;------------------------
;	全初期化
;------------------------
VECTOR_PR_ID	EQU	$1000000-4-6-6-6-6	; SELECTOR\EQU.ASS
all_init:
;;;	lea	work_protect+2,a1
;;;	jsr	get_ramcrc		; crc check
;;;	cmp.w	work_protect+0,d0
;;;	beq	init_reset

	CMP.L	#"SEGA",(VECTOR_PR_ID)	;@@@ ←変更 ; power on check cntl_A,cntl_B
	BEQ	init_reset		; reset hot_start

	MOVE.L	#"SEGA",(VECTOR_PR_ID)	;@@@ ←変更

	lea	work_protect0+2,a1
	jsr	get_ramcrc
	cmp.w	work_protect0+0,d0
	beq	?nt
	bsr	init_start
?nt:
	lea	work_protect0,a1
	lea	work_protect,a2
	move.w	#(ram_size)/4-1,d0
?lp:
	move.l	(a1)+,(a2)+
	dbra	d0,?lp
	bra	init_reset
	
;---------------------------------
;	電源投入時の初期化
;---------------------------------
init_start:
	
;------------------------------------------------ ram clear ;
	lea	work_protect,a0
	moveq	#0,d0
	move.w	#($400-$20)/4-1,d1	;@@@	move.w	#$400/4-1,d1
?lp:
	move.l	d0,(a0)+
	dbra	d1,?lp
	bsr	record_init
	bsr	dipsw_init
	move.w	#$FFFF,pass_word	; password init
	jmp	set_ramcrc
	
;----------------------------------
;	リセット時の初期化
;----------------------------------
init_reset:
	move.w	pass_word,d2		; push
	lea	work_normal,a0
	moveq	#0,d0
	move.w	#($10000-$1000)/4-1,d1
	
?lp:
	move.l	d0,(a0)+
	dbra	d1,?lp
	move.w	d2,pass_word		; pop
	jsr	sound_init
	
	bsr	vdp_init		; VDPの初期化
	bsr	drive_init
	jsr	putspt_init
;	bsr	act_init		; work の初期化でACTは存在しない
;	jsr	sound_init
	bsr	keyscn_init
	jsr	putspt
	bsr	set_sptatr
	bsr	record_init2
	
	bsr	setpal			; palcls の実行
	tvon
	rts
	
;;;;-------------------------------------
;;;;	チェックサム・エラー	@@@
;;;;-------------------------------------
;;;	.global	error
;;;sum_error:
;;;error:
;;;nouse_int:
;;;trap:
;;;	di
;;;	bsr	reverse
;;;	bsr	setpal
;;;?lp:
;;;	nop
;;;	nop
;;;	bra	?lp
;;;	
;-----------------------------
;	クレジット判定
;-----------------------------
check_credit:
	clc
	rts
	
;-----------------------------------
;	垂直(タイマ)割り込み
;-----------------------------------
v_int:
	di
	movem.l d0-d7/a0-a6,-(sp)
	
;------------------------------------------------ ;
	;yellow
	addq.w	#1,intcnt_v
	
	DMA_MEM					; ＤＭＡ転送
	bsr	set_hint
	bsr	set_gamecnt
	jsr	sound
	bsr	set_sptatr
	bsr	set_line_v
	bsr	set_line_h
	jsr	setptn
	jsr	boxwrt
	;bsr	set_rotate
	bsr	rnd
	
	tst.w	editreq
	beq	?nt
	bsr	set_sdtest
?nt:

;wait_timer:
;	move.w	#1000,d0
;?lp:
;	dbra	d0,?lp
;

	bsr	setpal
	white
	
;------------------------------------------------ ;
	movem.l	(sp)+,d0-d7/a0-a6
	ei
	rtr
	
;--------------------------------------
;	サウンドテスト画面の表示
;--------------------------------------
set_sdtest:
	tst.w	sampling_flg
	bne	?nt
	dmavram	work_screen,ptn_a,64*28	; VRAMへの転送
	rts
?nt:
	mv_vram	work_screen,ptn_a,64*28
	rts
	
;-------------------------------
;	ゲーム時間の設定
;-------------------------------
set_gamecnt:
	move.b	pauseflg0,d0
	or.b	pauseflg1,d0
	bmi	nt_set_gamecnt
	
	addq.w	#1,gamecnt
	bcc	?nt
	subq.w	#1,gamecnt
?nt:
	clr.l	d0
	move.w	gamecnt,d0
	divu	#60,d0
	move.w	d0,gametime		; 秒(0..1092)
	clr.l	d0
	move.w	gametime,d0
	divu	#60,d0
	move.l	d0,gamesec		; 秒(0..59), 分(0..18)
	
nt_set_gamecnt:
	rts
	
;--------------------------------
;	水平割り込みの設定
;--------------------------------
set_hint:
	clr.w	d0
	move.b	zoomreq,d0
	beq	hint_di
	
	move.w	d0,zoomcnt
	move.l	#work_free+$200*0,zoomadr
	tst.b	zoomflg
	beq	?nt
	move.l	#work_free+$200*1,zoomadr
?nt:
	move.w	#($80+0)*$100,d0
	move.b	regsv+0,d0
	ori.b	#00010000b,d0
	move.w	d0,vdp_control			; h_int ei
	move.b	d0,regsv+0
	
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	andi.b	#11111011b,d0
	;move.w	d0,vdp_control			; v_scroll is all
	move.b	d0,regsv+11
	rts
	
;-----------------------------------
;	水平(走査線)割り込み
;-----------------------------------
h_int:
	di
	;addq.w	#1,intcnt_h
	tst.b	zoomreq
	beq	nt_hint
	
;------------------------------------------------ ;
	movem.l	a0,-(sp)
	wrtsram	$0000
	movea.l	zoomadr,a0
	move.w	(a0),vdp_data
	addq.w	#2,zoomadr+2
	
	subq.w	#1,zoomcnt
	bne	?nt
	
	movem.l	d0,-(sp)
	bsr	hint_di
	movem.l	(sp)+,d0
	
	wrtsram	$0000
	move.w	#0,vdp_data
?nt:
	movem.l	(sp)+,a0
;------------------------------------------------ ;
nt_hint:
	ei
	rtr
	
;----------------------------------
;	水平割り込みの禁止
;	modifies)	d0
;----------------------------------
hint_di:
	move.w	#($80+0)*$100,d0
	move.b	regsv+0,d0
	andi.b	#11101111b,d0
	move.w	d0,vdp_control		; h_int di
	move.b	d0,regsv+0
	rts
	
;-------------------------------------------
;	パレット調整の為のパッチ当て
;-------------------------------------------
set_patch:
	move.w	#4-1,d0
	lea	palreq,a0
	lea	palbuf,a1
	
lp_set_patch:
	tst.w	(a0)
	bne	nt_set_patch
	
	move.w	#$ffff,0(a0)
	move.l	a1,2(a0)
	
nt_set_patch:
	adda.l	#6,a0
	adda.l	#32,a1
	dbra	d0,lp_set_patch
	rts
	
;-------------------------------------
;	割り込み内パレット設定
;-------------------------------------
	public	setpal
setpal:
	;setstep	2
	lea	palreq,a2
	lea	palbuf,a3
	move.w	#4-1,d0
	moveq	#0,d1		; cram address
?lp:
	tst.w	(a2)
	beq	?nt
	
	clr.w	(a2)
	bsr	setpal0
?nt:
	adda.l	#6,a2
	adda.l	#32,a3
	addi.b	#32,d1
	dbra	d0,?lp
	rts
	
;------------------------------------------------ ;
setpal0:
	movem.l	a3,-(sp)
	movea.l	2(a2),a4	; a4 <- palette data address
	
	move.w	#$c000,d2
	move.b	d1,d2
	move.w	d2,vdp_control
	move.w	#0,vdp_control
	
	move.w	#16-1,d2
?lp:
	move.w	(a4),vdp_data
	move.w	(a4)+,(a3)+
	dbra	d2,?lp
	movem.l	(sp)+,a3
	rts
	
;-----------------------------------------------------
;	スプライトアトリビュートへのＤＭＡ転送
;-----------------------------------------------------
_sadr	defl	sptbuf
_dadr	defl	sptatr
	
set_sptatr:
	tst.w	sptreq
	bne	?nt
	rts
?nt:
	tst.w	sampling_flg
	bne	set_sptatr0
	
	;setstep	2
	lea	vdp_control,a0
	
	move.w	#$8100,d0
	move.b	regsv+1,d0
	ori.b	#00010000b,d0
	move.w	d0,(a0)					;dma on
	
	move.w	#($80+20)*$100,d0
	move.b	sptreq+0,d0
	move.w	d0,(a0)
	
	move.w	#($80+19)*$100,d0
	move.b	sptreq+1,d0
	move.w	d0,(a0)
	
_dat	set	((_sadr).shr.1).and.$ffff
	move.w	#(($80+22)*$100+.high._dat),(a0)
	move.w	#($80+21)*$100+(_dat.and.$ff),(a0)
	move.w	#($80+23)*$100+(((_sadr).shr.17).and.$7f),(a0)
	
	move.w	#$4000.or.($3fff.and.(_dadr)),(a0)
	move.w	#$80.or.((_dadr).shr.14),dmabuf
	
	z80stop
	move.w	dmabuf,(a0)
	
	move.w	#$8100,d0
	move.b	regsv+1,d0
	move.w	d0,(a0)					;dma off
	z80start
	clr.w	sptreq
	rts
	
set_sptatr0:
	lea	_sadr,a1
	move.w	#(((_dadr).and.$3fff)+$4000),vdp_control
	move.w	#((_dadr)/$4000).and.$0003,vdp_control
	move.w	sptreq,d0
	subq.w	#1,d0
?lp:
	move.w	(a1)+,vdp_data
	dbra	d0,?lp
	
	clr.w	sptreq
	rts
	
;-------------------------------------
;	垂直スクロール値の設定
;-------------------------------------
set_line_v:
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	move.w	d0,vdp_control
	
	move.w	#($80+12)*$100,d0
	move.b	regsv+12,d0
	move.w	d0,vdp_control
	
	btst	#2,regsv+11
	bne	?nt
	
	wrtsram	$0
	move.w	line_v+0,vdp_data
	move.w	line_v+2,vdp_data
	rts
?nt:
	tst.w	sampling_flg
	bne	?nt0
	
	dmasram	line_v,$0,2*20		; SRAMへの転送
	rts
?nt0:
	mv_sram	line_v,$0,2*20		; SRAMへの転送
	rts
	
;-------------------------------------
;	水平スクロール値の設定
;-------------------------------------
set_line_h:
	btst	#1,regsv+11
	bne	?nt
	
	wrtvram	hscroll
	move.w	line_h+0,vdp_data
	move.w	line_h+2,vdp_data
	rts
?nt:
	tst.w	sampling_flg
	bne	?nt0
	
	dmavram	line_h,hscroll,2*256	; VRAMへの転送
	rts
?nt0:
	mv_vram	line_h,hscroll,2*256	; VRAMへの転送
	rts
	
;-------------------------------
;	回転データの転送
;-------------------------------
set_rotate:
	tst.b	rotatereq+0
	bne	?nt
	rts
?nt:
	clr.b	rotatereq+0
	
;------------------------------------------------ 回転data を転送する
	dmavram	work_rotate+$1000,32*$80,$400	; VRAMへの転送
	
	lea	work_rotate+$1000,a1
	lea	work_free,a2
	move.w	rotatereq,d0
	mulu	#$800,d0
	adda.l	d0,a2
	move.w	#$400-1,d0
?lp:
	move.w	(a2)+,(a1)+
	dbra	d0,?lp
	dmavram	work_rotate+$1000,32*$100,$400	; VRAMへの転送
	
	lea	work_rotate+$1000,a1
	lea	work_free,a2
	move.w	rotatereq,d0
	addq.b	#8,d0
	andi.b	#00001111b,d0
	mulu	#$800,d0
	adda.l	d0,a2
	move.w	#$400-1,d0
?lp0:
	move.w	(a2)+,(a1)+
	dbra	d0,?lp0
	dmavram	work_rotate+$1000,32*$140,$400	; VRAMへの転送
	rts
	
;-------------------------------------------------------------------- ;
