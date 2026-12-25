;=============================
;	コインの制御
;=============================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	
	public	coin_init
	
	extern	get_blockloc,	get_fieldnum,	put_tomeireq
	extern	make_act,	make_sact
	extern	kill_act,	kill_act0,	kill_act1
	extern	act_for,	act_next,	chrmove,	pat_set

;---------------------------------------------------
;	連鎖　発声テーブル
rensa_voice_tbl:
;	  ２連鎖     ３連鎖     ４連鎖     ５連鎖・・・・
 dc.b	0,vc_yeepee0,vc_yeepee1,vc_yeepee2,vc_yeepee3,vc_yeepee3,vc_yeepee3,vc_yeepee3
 dc.b	0,vc_yeehah0,vc_yeehah1,vc_yeehah2,vc_yeehah3,vc_yeehah3,vc_yeehah3,vc_yeehah3

	
;----------------------------------
;	コインのＡＣＴ初期化
;----------------------------------
coin_init:
	btst	#1,gamemode
	bne	nt_coin_init

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	push	d0-d7/a0-a6
	moveq	#0,d0
	move.b	rensacnt(a0),d0
	beq.b	?nt0
	cmpi.b	#6,d0
	bmi.b	?nt1
	moveq	#4,d0		;
?nt1
	lea	rensa_voice_tbl,a1

	tst.b	player(a0)
	beq.b	?nt2
	lea	8(a1),a1
?nt2


	move.b	0(a1,d0.w),d0	

	jsr	sout
?nt0
	pop	d0-d7/a0-a6
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	lea	coin,a1
	jsr	make_sact
	bcs	nt_coin_init
	
	move.b	actid(a0),actid(a1)
	move.l	a0,table_sv(a1)
	move.b	#2,chrnum(a1)
	move.l	#ptbl_coin0,table_pc(a1)
	tst.b	player(a0)
	beq	?nt
	move.l	#ptbl_coin1,table_pc(a1)
?nt:
	move.w	coin_loc+0,px_h(a1)
	move.w	coin_loc+2,py_h(a1)
	
	move.b	rensacnt(a0),count_2+1(a1)	; 連鎖回数
	move.b	player(a0),player(a1)		; player number
	
nt_coin_init:
	rts
	
;-----------------------------
;	コインのＡＣＴ
;-----------------------------
coin:
	tst.b	count_2+1(a0)
	beq	nt_coin0			; 連鎖なし
	
	jsr	pat_set
	move.b	#10000011b,chrstatus(a0)
	jsr	act_next
	
	move.w	#8,d0
	jsr	act_for
	jsr	pat_set
	jsr	act_next
	
	move.w	#31,count_0(a0)
	move.l	#(128+8*32)*$10000,d0
	jsr	get_fieldnum
	beq	?nt
	move.l	#(128+8*8)*$10000,d0
?nt:
	sub.l	px_h(a0),d0
	asr.l	#5,d0
	move.l	d0,dx_h(a0)
	
	move.l	#(128+8)*$10000,d0
	sub.l	py_h(a0),d0
	asr.l	#5,d0
	move.l	d0,dy_h(a0)
	move.w	px_h(a0),scx(a0)
	jsr	act_next
	
	jsr	pat_set
	move.w	scx(a0),px_h(a0)
	jsr	chrmove
	move.w	px_h(a0),scx(a0)
	
	move.b	#10000000b,d0
	jsr	get_fieldnum
	beq	?nt0
	eori.b	#10000000b,d0
?nt0:
	move.b	count_0+1(a0),d1
	lsl.b	#2,d1
	or.b	d1,d0
	move.w	#96*$100,d1
	jsr	sin
	swap	d2
	add.w	d2,px_h(a0)
	
	subq.w	#1,count_0(a0)
	bcs	nt_coin
	rts
nt_coin:
	move.l	#ptbl_coin00,table_pc(a0)
	tst.b	player(a0)
	beq	?nt
	move.l	#ptbl_coin10,table_pc(a0)
?nt:
	clr.w	d1
	move.b	count_2+1(a0),d1
	subq.b	#1,d1
	cmpi.b	#3+1,d1
	bcs	?nt0
	move.b	#3,d1
?nt0:
	move.b	tbl_coin_sound(pc,d1.w),d0
	jsr	sout
	
nt_coin0:
	push	a0
	movea.l	table_sv(a0),a1
	movea.l	a1,a0
	jsr	put_tomeireq
	pop	a0
	
	jsr	act_next
	
	jsr	pat_set
	bcs	?nt
	rts
?nt:
	jmp	kill_act
	
tbl_coin_sound:
	dc.b	_coin0_sd,	_coin1_sd,	_coin2_sd,	_coin3_sd
	
;----------------------------------------------
;	コインのパターンチェンジテーブル
;----------------------------------------------
ptbl_coin0:
	dc.w	7+0+00*$100
	dc.w	7+1+00*$100
	dc.w	7+2+00*$100
	dc.w	7+3+01*$100
	dc.w	7+2+00*$100
	dc.w	7+1+00*$100
	dc.w	$ff00
	dc.l	ptbl_coin0
	
ptbl_coin00:
	dc.w	7+0+02*$100
	dc.w	7+1+01*$100
	dc.w	7+2+01*$100
	dc.w	7+3+06*$100
	dc.w	7+2+00*$100
	dc.w	7+1+00*$100
	dc.w	7+0+00*$100
	dc.w	7+4+03*$100
	dc.w	7+5+03*$100
	dc.w	7+6+03*$100
	dc.w	7+7+03*$100
	dc.w	7+8+03*$100
	dc.w	7+9+03*$100
	dc.w	$fe00
	
ptbl_coin1:
	dc.w	17+0+00*$100
	dc.w	17+1+00*$100
	dc.w	17+2+00*$100
	dc.w	17+3+01*$100
	dc.w	17+2+00*$100
	dc.w	17+1+00*$100
	dc.w	$ff00
	dc.l	ptbl_coin1
	
ptbl_coin10:
	dc.w	17+0+02*$100
	dc.w	17+1+01*$100
	dc.w	17+2+01*$100
	dc.w	17+3+06*$100
	dc.w	17+2+00*$100
	dc.w	17+1+00*$100
	dc.w	17+0+00*$100
	dc.w	17+4+03*$100
	dc.w	17+5+03*$100
	dc.w	17+6+03*$100
	dc.w	17+7+03*$100
	dc.w	17+8+03*$100
	dc.w	17+9+03*$100
	dc.w	$fe00
	
;-------------------------------------------------------------------- ;
