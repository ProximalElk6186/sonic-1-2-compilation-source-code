;==========================================
;	サウンドドライバ管理ルーチン
;==========================================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc

z80prg_top:		equ	$f6000+$100000
z80prg_size:		equ	$01ff0






	public	sound_init
sound_init:
	jsr	LoadZ80Driver
	jsr	QueueInit
	move.b	d0,soundreq
	

	rts

;--------------------------------------------
;	サウンドドライバーを転送する
;--------------------------------------------
LoadZ80Driver:
	move.w	#$100,z80req		;z80 bus request set
	move.w	#$0000,z80rst		; z80 reset
	moveq	#10-1,d7
?lp0:
	nop				; wait
	nop
	nop
	nop
	dbra	d7,?lp0

	move.w	#$0100,z80rst		; z80 on
?lp:
	btst.b	#0,z80req		;z80が止まるまで待つ
	bne.b	?lp

	z80stop
	z80reset_off

	lea	z80prg_top,a0
	lea	sdtop,a1
	move.w	#z80prg_size,d7	
loop:	set	*
	move.b	(a0)+,(a1)+
	dbra	d7,loop

	MOVE.B	#$70,(sdtop+$01A3)	; サウンドバンクパッチ
	MOVE.B	#$70,(sdtop+$018F)
	MOVE.B	#$70,(sdtop+$017B)
	MOVE.B	#$70,(sdtop+$0164)

	z80reset
	z80start
	z80reset_off		
	rts


;-------------------------------------------
;	6800 sound control
;-------------------------------------------
	public	sound
sound:
	moveq	#0,d0
	move.b	soundreq,d0
	bne.b	snd_0
	jsr	QueueRead
	move.b	d0,soundreq	
	beq.b	snd_999
snd_0
	z80stop
	move.b	req_port,d1
	bne.b	snd_2
	move.b	d0,req_port		; reqest code

	move.b	sound_pri_tbl(pc,d0.w),d1
	beq.b	snd_1
	move.b	d1,req_port-1		; pri
snd_1

	move.b	#0,soundreq
snd_2
	z80start
snd_999
	rts
;--------------------------------------------------------------------------
;	プライオリティー テーブル
;--------------------------------------------------------------------------
sound_pri_tbl:
;	 ０  １  ２  ３  ４  ５  ６  ７  ８  ９  Ａ  Ｂ  Ｃ  Ｄ  Ｅ  Ｆ
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;00
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;10
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;20
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;30
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;40
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;50
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;60
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;70
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$97,$97,$97,$00,$00,$00,$00,$00 ;80
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;90
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;A0
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;B0
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;C0
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;D0
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;E0
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;F0
;---------------------------------------------------------------------------






;---------------------------------------------
;	ＢＧＭのリクエスト
;	input)	d0.w <- request number
;---------------------------------------------
	public	bgmout
bgmout:
	jmp	QueueWrite

;--------------------------------------------
;	効果音のリクエスト
;	input)	d0.b <- request number
;--------------------------------------------
	public	sout
sout:
;--------------------------------------------
;	ＰＣＭのリクエスト
;--------------------------------------------
	public	voiceout
	public	soundout
voiceout:
	tst.b	d0		;pcm or fm ?
	bpl.b	soundout	;>fm
	tst.b	voice_sw	;pcm on ?
	beq.b	soundout	;>off
	move.b	d0,d1
	andi.w	#$7f,d1
	move.b	pcm_sw(pc,d1.w),d1
	beq.b	_sout_exit
soundout:
	jmp	QueueWrite
_sout_exit
	rts
;----------------------
ON:	set	1
OFF:	set	0
pcm_sw:
 dc.b	OFF	;$80
 dc.b	OFF	;$81
 dc.b	OFF	;$82
 dc.b	OFF	;$83
 dc.b	OFF	;$84
 dc.b	OFF	;$85
 dc.b	OFF	;$86
 dc.b	ON	;$87
 dc.b	OFF	;$88
 dc.b	OFF	;$89
 dc.b	OFF	;$8a
 dc.b	ON	;$8b
 dc.b	ON	;$8c
 dc.b	OFF	;$8d
 dc.b	OFF	;$8e
 dc.b	ON	;$8f
 dc.b	ON	;$90
 dc.b	ON	;$91
 dc.b	ON	;$92
 dc.b	ON	;$93
 dc.b	ON	;$94
 dc.b	ON	;$95
 dc.b	ON	;$96
 dc.b	ON	;$97
 dc.b	ON	;$98
 dc.b	ON	;$99
 dc.b	ON	;$9a
 dc.b	ON	;$9b
 dc.b	ON	;$9c
 dc.b	ON	;$9d
 dc.b	ON	;$9e
 dc.b	ON	;$9f


	
;---------------------------------------
;	サウンドのフェードアウト
;---------------------------------------
	public	sdfout
sdfout:
	move.b	#$fd,soundreq
	rts
	
;--------------------------------
;	サウンドのクリア
;--------------------------------
	public	clrsd
clrsd:
	push	d0
	move.b	#$6f,d0		; se off
	jsr	QueueWrite
	move.b	#$fe,d0		; all clear
	jsr	QueueWrite
	pop	d0
	rts

;	move.b	#$fe,soundreq
;	rts
	
;-------------------------
;	ポーズＯＮ
;-------------------------
	public	pauon
pauon:
	move.b	#$ff,soundreq
	rts
	
;---------------------------
;	ポーズＯＦＦ
;---------------------------
	public	pauoff
pauoff:
	move.b	#$ff,soundreq
	rts

;---------------------------
;	効果音(SE) OFF
;---------------------------
	public	seoff
seoff:
	move.b	#$6f,soundreq
	rts





sound_init_test:
	public	voiceout0
voiceout0:

	rts

;------------------------------------------
;	サウンド　キューバッファー
;------------------------------------------
QueueWrite:
	movem.l	d0-d1/a0,-(a7)
	tst.b	put_flg
	beq.b	?qw_exit
	moveq	#0,d1
	lea	b$queue,a0
	move.b	put_ptr,d1
	move.b	d0,0(a0,d1.w)
	addq.b	#1,d1
	move.b	d1,put_ptr
	cmp.b	get_ptr,d1
	bne.b	?qw_00
	move.b	#00,put_flg
?qw_00
	move.b	#-1,get_flg
?qw_exit
	movem.l	(a7)+,d0-d1/a0
	rts

QueueRead:
	movem.l	d1/a0,-(a7)
	tst.b	get_flg
	beq.b	?qr_exit
	moveq	#0,d1
	lea	b$queue,a0
	move.b	get_ptr,d1
	move.b	0(a0,d1.w),d0
	addq.b	#1,d1
	move.b	d1,get_ptr
	cmp.b	put_ptr,d1
	bne.b	?qr_00
	move.b	#00,get_flg
?qr_00
	move.b	#-1,put_flg
?qr_exit
	movem.l	(a7)+,d1/a0
	rts		

QueueInit:
	moveq	#0,d0
	move.b	d0,put_ptr
	move.b	d0,get_ptr
	move.b	#-1,put_flg
	move.b	d0,get_flg
	lea	b$queue,a0
	moveq	#16-1,d7
loop:	set	*
	move.l	d0,(a0)+
	move.l	d0,(a0)+
	move.l	d0,(a0)+
	move.l	d0,(a0)+
	dbra	d7,loop
	rts










