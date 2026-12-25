;=======================================================
;	デモンストレーション用のメッセージ表示
;=======================================================
	
	public	print_init
	
;-------------------------------------------------
;	メッセージ表示ＡＣＴ初期化
;	input)	d0.w <- message data number
;-------------------------------------------------
print_init:
	lea	print,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	push	d1
	lsl.w	#2,d0
	move.w	d0,d1
	cmpi.w	#8*4,d1
	bcs	?nt0
	move.w	#7*4,d1
?nt0:
	lea	?tbl,a2
	move.w	0(a2,d1.w),count_1(a1)		; v-ram step value
	move.w	2(a2,d1.w),count_2(a1)		; wait value
	pop	d1
	
	move.b	#_message,chrnum(a1)		; sound request number
	
	lea	tbl_mes,a2
	move.l	(a2,d0.w),prnadr(a1)
	move.l	a0,table_sv(a1)
	rts
	
?tbl:
	dc.w	128,	1
	dc.w	128,	1
	dc.w	128,	1
	dc.w	128,	1
	dc.w	128,	0
	dc.w	256,	3
	dc.w	256,	1
	dc.w	128,	1		; ルール説明デモ

;------------------------------------
;	メッセージ表示ＡＣＴ
;------------------------------------
print:
	tst.w	count_0(a0)
	beq	?nt
	subq.w	#1,count_0(a0)
	rts
?nt:
	movea.l	prnadr(a0),a1
	move.w	(a1)+,d0
	cmpi.b	#$ff,-2(a1)
	beq	nt_print
	
	move.l	a1,prnadr(a0)
	bsr	put_chr

	addq.b	#1,moji_cnt+1
	move.b	moji_cnt+1,d0
	andi.b	#1,d0
	bne.b	?nt0
	move.b	chrnum(a0),d0
	bsr	sout
?nt0
	move.w	count_2(a0),count_0(a0)
	rts
	
nt_print:
	andi.w	#$00ff,d0
	move.w	(a1)+,d1
	move.l	a1,prnadr(a0)
	movea.l	?tbl(pc,d0.w),a1
	jmp	(a1)
?tbl:
	dc.l	print_end,	print_wait,	print_base,	print_vdpcom
	dc.l	print_write,	print_sound
	
cmd_print_end		equ	$ff00+0*4
cmd_print_wait		equ	$ff00+1*4
cmd_print_base		equ	$ff00+2*4
cmd_print_vdpcom	equ	$ff00+3*4
cmd_print_write		equ	$ff00+4*4
cmd_print_sound		equ	$ff00+5*4
	
;---------------------------
;	数値の受渡し
;---------------------------
print_write:
	movea.l	table_sv(a0),a1
	move.b	d1,chrstatus+1(a1)
	rts
	
;-----------------------------------
;	メッセージ表示の終了
;-----------------------------------
print_end:
	jmp	kill_act
	
;-----------------------
;	ウエイト
;-----------------------
print_wait:
	move.w	d1,count_0(a0)
	rts
	
;-----------------------------
;	表示位置の設定
;-----------------------------
print_base:
	move.w	d1,prnbase(a0)
	rts
	
;------------------------------------
;	ＶＤＰコマンドの実行
;------------------------------------
print_vdpcom:
	move.w	d1,d0
	jmp	vdpcom
	
;----------------------------------------
;	効果音のリクエスト番号設定
;----------------------------------------
print_sound:
	move.b	d1,chrnum(a0)
	rts
	
;---------------------------------------------
;	１文字表示
;	input)	d0.w <- charactor number
;---------------------------------------------
put_chr:
	di
	eori.w	#$8000,d0
	move.w	prnbase(a0),d5
	jsr	setwrt
;	add.w	count_1(a0),d5
	move.w	d0,vdp_data
;	addq.b	#1,d0
;	move.w	d0,vdp_data
;	addq.b	#1,d0
;	jsr	setwrt
;	move.w	d0,vdp_data
;	addq.b	#1,d0
;	move.w	d0,vdp_data
	ei
	
;	addi.w	#2*2,prnbase(a0)
	addi.w	#2,prnbase(a0)
	rts

_B	set	$330-$25	; 大文字の差
_S	set	$330-$29	; 小文字の差
_sp	set	$330		; スペース	
_pd	set	$330+2		; ピリオド
;-------------------------------
;	メッセージデータ
;-------------------------------
tbl_mes:
	dc.l	?mes0,	?mes1,	?mes2,	?mes3,	?mes4,	?mes5,	?mes6
	dc.l	?mes7,	?mes8,	?mes9,	?mes10,	?mes11,	?mes12,	?mes13
	dc.l	?mes14,	0
	
	dc.l	?mes16,	?mes17,	?mes18,	?mes19,	?mes20,	?mes21,	?mes22

;------------------------------------------------ ルール説明デモ
?mes16:
;まずは２連鎖。
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes17:
;ほら、このとーり。
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes18:
;では、もう１回。
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes19:
;ばばーん！
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes20:
;もう１回やるよ。
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes21:
;ちゃんと覚えてね。
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes22:
;応用しだいで
;３連鎖にも４連鎖
;にもなっちゃう。
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes7:
	dc.w	cmd_print_vdpcom,	43
	dc.w	cmd_print_base,	ptn_a+128*4+2*18
;右と左であっちに
; Use LEFT and RIGHT
	dc.w	'U'+_B,'s'+_S,'e'+_S,_sp,'L'+_B,'E'+_B,'F'+_B,'T'+_B,_sp
	dc.w	'a'+_S,'n'+_S,'d'+_S,_sp,'R'+_B,'I'+_B,'G'+_B,'H'+_B,'T'+_B
;うろうろ、こっち
; to move the beans
	dc.w	cmd_print_base,	ptn_a+128*6+2*18
	dc.w	't'+_S,'o'+_S,_sp,'m'+_S,'o'+_S,'v'+_S,'e'+_S,_sp
	dc.w	't'+_S,'h'+_S,'e'+_S,_sp,'b'+_S,'e'+_S,'a'+_S,'n'+_S,'s'+_S
;にうろうろ。
; as they arrive.
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	'a'+_S,'s'+_S,_sp,'t'+_S,'h'+_S,'e'+_S,'y'+_S,_sp
	dc.w	'a'+_S,'r'+_S,'r'+_S,'i'+_S,'v'+_S,'e'+_S,_pd
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes8:
	dc.w	cmd_print_vdpcom,	43
	dc.w	cmd_print_base,	ptn_a+128*4+2*18
;ボタンひとつで
; Use the buttons to
	dc.w	'U'+_B,'s'+_S,'e'+_S,_sp,'t'+_S,'h'+_S,'e'+_S,_sp
	dc.w	'b'+_S,'u'+_S,'t'+_S,'t'+_S,'o'+_S,'n'+_S,'s'+_S,_sp
	dc.w	't'+_S,'o'+_S
;くるくる
; rotate them one way
	dc.w	cmd_print_base,	ptn_a+128*6+2*18
	dc.w	'r'+_S,'o'+_S,'t'+_S,'a'+_S,'t'+_S,'e'+_S,_sp
	dc.w	't'+_S,'h'+_S,'e'+_S,'m'+_S,_sp,'o'+_S,'n'+_S,'e'+_S
	dc.w	_sp,'w'+_S,'a'+_S,'y'+_S
;まわります。
; or the other as
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	'o'+_S,'r'+_S,_sp,'t'+_S,'h'+_S,'e'+_S,_sp,'o'+_S,'t'+_S
	dc.w	'h'+_S,'e'+_S,'r'+_S,_sp,'a'+_S,'s'+_S
;くるくるくるくる
; they fall.
	dc.w	cmd_print_base,	ptn_a+128*10+2*18
	dc.w	't'+_S,'h'+_S,'e'+_S,'y'+_S,_sp,'f'+_S,'a'+_S,'l'+_S,'l'+_S,_pd
;くる・・・
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes9:
	dc.w	cmd_print_vdpcom,	43
	dc.w	cmd_print_base,	ptn_a+128*4+2*18
;レバーを下に入れ
; Use DOWN to speed
	dc.w	'U'+_B,'s'+_S,'e'+_S,_sp,'D'+_B,'O'+_B,'W'+_B,'N'+_B,_sp
	dc.w	't'+_S,'o'+_S,_sp,'s'+_S,'p'+_S,'e'+_S,'e'+_S,'d'+_S
;ると
; their descent.
	dc.w	cmd_print_base,	ptn_a+128*6+2*18
	dc.w	't'+_S,'h'+_S,'e'+_S,'i'+_S,'r'+_S,_sp
	dc.w	'd'+_S,'e'+_S,'s'+_S,'c'+_S,'e'+_S,'n'+_S,'t'+_S,_pd
;落っこちるのが速
;くなるよ。
;でもあわてるな！
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes10:
	dc.w	cmd_print_vdpcom,	43
	dc.w	cmd_print_base,	ptn_a+128*4+2*18
;おんなじ色のぷよ
; Group four or more
	dc.w	'G'+_B,'r'+_S,'o'+_S,'u'+_S,'p'+_S,_sp
	dc.w	'f'+_S,'o'+_S,'u'+_S,'r'+_S,_sp,'o'+_S,'r'+_S,_sp
	dc.w	'm'+_S,'o'+_S,'r'+_S,'e'+_S
;が４匹くっつくと
; together to let
	dc.w	cmd_print_base,	ptn_a+128*6+2*18
	dc.w	't'+_S,'o'+_S,'g'+_S,'e'+_S,'t'+_S,'h'+_S,'e'+_S,'r'+_S,_sp
	dc.w	't'+_S,'o'+_S,_sp,'l'+_S,'e'+_S,'t'+_S
;きえちゃいます。
; them escape.
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	't'+_S,'h'+_S,'e'+_S,'m'+_S,_sp
	dc.w	'e'+_S,'s'+_S,'c'+_S,'a'+_S,'p'+_S,'e'+_S,_pd
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes11:
	dc.w	cmd_print_vdpcom,	43
	dc.w	cmd_print_base,	ptn_a+128*4+2*18
;上まで
; If space runs out
	dc.w	'I'+_B,'f'+_S,_sp,'s'+_S,'p'+_S,'a'+_S,'c'+_S,'e'+_S,_sp
	dc.w	'r'+_S,'u'+_S,'n'+_S,'s'+_S,_sp,'o'+_S,'u'+_S,'t'+_S
;積み上がると、
; them they cannot be
	dc.w	cmd_print_base,	ptn_a+128*6+2*18
	dc.w	't'+_S,'h'+_S,'e'+_S,'n'+_S

	dc.w	cmd_print_wait,	32
	dc.w	cmd_print_base,	ptn_a+128*6+2*23
	dc.w	't'+_S,'h'+_S,'e'+_S,'y'+_S,_sp
	dc.w	'c'+_S,'a'+_S,'n'+_S,'n'+_S,'o'+_S,'t'+_S,_sp,'b'+_S,'e'+_S
;ちっそくしちゃっ
; saved.
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	's'+_S,'a'+_S,'v'+_S,'e'+_S,'d'+_S,_pd
;てゲームオーバー
;だぁ。
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes12:
	dc.w	cmd_print_vdpcom,	43
	dc.w	cmd_print_base,	ptn_a+128*4+2*18
;連鎖、連鎖で
; Free many groups of
	dc.w	'F'+_B,'r'+_S,'e'+_S,'e'+_S,_sp,'m'+_S,'a'+_S,'n'+_S,'y'+_S,_sp
	dc.w	'g'+_S,'r'+_S,'o'+_S,'u'+_S,'p'+_S,'s'+_S,_sp,'o'+_S,'f'+_S
;高得点！
; beans to increase
	dc.w	cmd_print_base,	ptn_a+128*6+2*18
	dc.w	'b'+_S,'e'+_S,'a'+_S,'n'+_S,'s'+_S,_sp,'t'+_S,'o'+_S,_sp
	dc.w	'i'+_S,'n'+_S,'c'+_S,'r'+_S,'e'+_S,'a'+_S,'s'+_S,'e'+_S
	
;対戦モードだと、
; your score.
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	'y'+_S,'o'+_S,'u'+_S,'r'+_S,_sp,'s'+_S,'c'+_S,'o'+_S,'r'+_S,'e'+_S,_pd
;相手側のフィール
;ドに
;おじゃまぷ
;よを降らせます。
;うれしいなぁ。
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes13:
	dc.w	cmd_print_end
	
;------------------------------------------------ ルール説明デモ
?mes14:
	dc.w	cmd_print_vdpcom,	43
	dc.w	cmd_print_base,	ptn_a+128*4+2*18
;げげん！
; Watch out for the
	dc.w	'W'+_B,'a'+_S,'t'+_S,'c'+_S,'h'+_S,_sp,'o'+_S,'u'+_S,'t'+_S,_sp
	dc.w	'f'+_S,'o'+_S,'r'+_S,_sp,'t'+_S,'h'+_S,'e'+_S
;おじゃまぷよが、
; refugee beans
	dc.w	cmd_print_base,	ptn_a+128*6+2*18
	dc.w	'r'+_S,'e'+_S,'f'+_S,'u'+_S,'g'+_S,'e'+_S,'e'+_S,_sp
	dc.w	'b'+_S,'e'+_S,'a'+_S,'n'+_S,'s'+_S

;ぢゃまをするぅ。
; which cannot be
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	'w'+_S,'h'+_S,'i'+_S,'c'+_S,'h'+_S,_sp
	dc.w	'c'+_S,'a'+_S,'n'+_S,'n'+_S,'o'+_S,'t'+_S,_sp,'b'+_S,'e'+_S

; grouped...
	dc.w	cmd_print_base,	ptn_a+128*10+2*18
	dc.w	'g'+_S,'r'+_S,'o'+_S,'u'+_S,'p'+_S,'e'+_S,'d'+_S,_pd,_pd,_pd

	dc.w	cmd_print_wait,	64*2
	dc.w	cmd_print_vdpcom,	43
	dc.w	cmd_print_base,	ptn_a+128*4+2*18
;おじゃまぷよは、
; ...but must escape
	dc.w	_pd,_pd,_pd,'b'+_S,'u'+_S,'t'+_S,_sp,'m'+_S,'u'+_S,'s'+_S,'t'+_S,_sp
	dc.w	'e'+_S,'s'+_S,'c'+_S,'a'+_S,'p'+_S,'e'+_S
;おとなりぷよにつ
; with a neighboring
	dc.w	cmd_print_base,	ptn_a+128*6+2*18
	dc.w	'w'+_S,'i'+_S,'t'+_S,'h'+_S,_sp,'a'+_S,_sp
	dc.w	'n'+_S,'e'+_S,'i'+_S,'g'+_S,'h'+_S,'b'+_S,'o'+_S,'r'+_S,'i'+_S,'n'+_S,'g'+_S
;られて消えるぞ！
; group.
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	'g'+_S,'r'+_S,'o'+_S,'u'+_S,'p'+_S,_pd
	dc.w	cmd_print_end
	
;------------------------------------------------ 中間デモ ;
?mes0:
	if 0
	dc.w	cmd_print_wait,	32
	dc.w	cmd_print_base,	ptn_w+128*21+2*6
	dc.w	$2b0+13*4,	$2b0+0*4,	$1f4+0*4	; わあ、
	dc.w	cmd_print_wait,	96
	
	dc.w	cmd_print_vdpcom,	34
	dc.w	cmd_print_base,	ptn_w+128*21+2*6
	dc.w	$2b0+1*4,	$2b0+5*4,	$2b0+8*4	; いつま
	dc.w	$2b0+16*4,	$2b0+4*4,	$2b0+19*4	; でたっ
	dc.w	$2b0+6*4,	$2b0+9*4			; ても
	dc.w	cmd_print_wait,	64
	
	dc.w	cmd_print_vdpcom,	34
	dc.w	cmd_print_base,	ptn_w+128*22+2*6
	dc.w	$2b0+18*4,	$2b0+10*4,	$2b0+18*4	; ぷよぷ
	dc.w	$2b0+10*4,	$2b0+14*4
	dc.w	cmd_print_wait,	8
	dc.w	$1f4+2*4					; よが降
	dc.w	$2b0+19*4,	$2b0+6*4,	$2b0+3*4	; ってく
	dc.w	$2b0+12*4,	$2b0+17*4,	$2b0+2*4	; るばか
	dc.w	$2b0+11*4,	$2b0+15*4,	$1f4+1*4	; りだ。
	dc.w	cmd_print_wait,	128
	
	dc.w	cmd_print_vdpcom,	34
	dc.w	cmd_print_base,	ptn_w+128*22+2*17
	dc.w	$2b0+7*4,	$5c0-4,		$500+76		; なぜ？
	dc.w	cmd_print_wait,	64*3
	dc.w	cmd_print_vdpcom,	34
	dc.w	cmd_print_end
	endif
;------------------------------------------------ オープニングデモ
?mes1:
	if 0
	dc.w	cmd_print_wait,	32
	dc.w	cmd_print_base,	ptn_w+128*20+2*11
	dc.w	$500+4*12,$500+4*06,$500+4*12,$500+4*06		; ぷよぷよ
	dc.w	$500+4*09,$500+4*22,$500+4*07,$500+4*03		; が現れた
	dc.w	$500+4*17					; ！
	dc.w	cmd_print_end
	endif
	
;------------------------------------------------ オープニングデモ
?mes2:
	if 0
	dc.w	cmd_print_vdpcom,	15
	dc.w	cmd_print_wait,	32
	dc.w	cmd_print_base,	ptn_w+128*19+2*7
	dc.w	cmd_print_write,	11111110b
	dc.w	$500+4*15,$500+4*12,$500+4*06,$500+4*12		; 「ぷよぷ
	dc.w	$500+4*06,$500+4*05,$500+4*08,$500+4*10		; よなんざ
	dc.w	cmd_print_write,	11111111b
	dc.w	cmd_print_wait,	10
	
	dc.w	cmd_print_base,	ptn_w+128*22+2*12
	dc.w	cmd_print_write,	11111110b
	dc.w	$500+4*04,$500+4*14,$500+4*25,$500+4*01		; ちょろい
	dc.w	$500+4*26
	dc.w	$500+4*04,$500+4*14,$500+4*25,$500+4*20		; ちょろー
	dc.w	$500+4*01,$500+4*17,$500+4*16			; い！」
	dc.w	cmd_print_write,	11111100b
	dc.w	cmd_print_wait,	64
	dc.w	cmd_print_write,	00000000b
	dc.w	cmd_print_vdpcom,	15
	dc.w	cmd_print_end
	endif	
;------------------------------------------------ オープニングデモ
?mes3:
	if 0
	dc.w	cmd_print_base,	ptn_w+128*20+2*14
	dc.w	$500+4*15,$500+4*19,$500+4*19,$500+4*19		; 「・・・
	dc.w	$500+4*18,$500+4*16				; ？」
	dc.w	cmd_print_wait,	24
	dc.w	cmd_print_end
	endif	
;------------------------------------------------ オープニングデモ
?mes4:
	if 0
	dc.w	cmd_print_vdpcom,	15
	dc.w	cmd_print_base,	ptn_w+128*19+2*10
	dc.w	$500+4*15,$500+4*11,$500+4*00,$500+4*00		; 「だああ
	dc.w	$500+4*00,$500+4*00,$500+4*13,$500+4*17		; ああっ！
	dc.w	$500+4*17,$500+4*16				; ！」
	dc.w	cmd_print_wait,	16
	dc.w	cmd_print_vdpcom,	15
	
	dc.w	cmd_print_base,	ptn_w+128*19+2*8
	dc.w	$500+4*15					; 「
	dc.w	$500+4*21,$500+4*11,$500+4*02,$500+4*07		; 何だこれ
	dc.w	cmd_print_wait,	8
	
	dc.w	cmd_print_base,	ptn_w+128*22+2*14
	dc.w	$500+4*12,$500+4*06,$500+4*12,$500+4*06		; ぷよぷよ
	dc.w	$500+4*24,$500+4*23,$500+4*11,$500+4*17		; 地獄だ！
	dc.w	$500+4*16					; 」
	dc.w	cmd_print_wait,	16
	dc.w	cmd_print_vdpcom,	15
	dc.w	cmd_print_end
	endif	
;------------------------------------------------ エンディングデモ
	
?mes5:
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	cmd_print_end
	
;------------------------------------------------ エンディングデモ
	
?mes6:
	dc.w	cmd_print_base,	ptn_a+128*8+2*18
	dc.w	cmd_print_end
	
;-------------------------------------------------------------------- ;
