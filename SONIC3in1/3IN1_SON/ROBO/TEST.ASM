;========================================================
;	メガドライブ“ぷよぷよ”オプション設定
;========================================================
vr_sw:	set	$00		;$00=JPN $80=UAS $c0=PAL	
	
romcrc	equ	$18e
se_min	equ	$41
se_max	equ	$72
S:	set	$80
A:	set	$40
C:	set	$20
B:	set	$10
R:	set	$08
L:	set	$04
D:	set	$02
U:	set	$01
N:	set	$00
OK:	set	-1
PAD:	set	+6		;p1:+0		p2=+6	

	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	
	include	.\INC\sound.inc
	
	public	romtest
	public	crcbuf,	ram_size,	get_ramcrc,	set_ramcrc
	public	option_init,	set_option
	public	sdtest_init,	set_sdtest,	set_sum_error
	
	extern	setwrt,	setrd
	extern	make_act,	make_sact,	kill_act
	extern	act_for,	act_next,	chrmove,	pat_set
	extern	act_next_cancel,	soundout
	
;-------------------------------------------------------------------- ;
;	エリア コード メッセージを表示する.	
;-------------------------------------------------------------------- ;
notice_message:
;	 0123456789012345678901234567890123456789
 dc.b	'    DEVELOPED FOR USE ONLY WITH NTSC    ' 
 dc.b	'            GENESIS SYSTEMS.            '
;-------------------------------------------------------------------- ;	
notice_msg_erp:
;	 0123456789012345678901234567890123456789
 dc.b	'  DEVELOPED FOR USE ONLY WITH PAL AND   ' 
 dc.b	'    FRENCH SECAM MEGA DRIVE SYSTEMS.    '
;-------------------------------------------------------------------- ;	
notice_msg_jpn:
;	 0123456789012345678901234567890123456789
 dc.b	'      DEVELOPED FOR USE ONLY WITH       ' 
 dc.b	'       NTSC MEGA DRIVE SYSTEMS.         '
;-------------------------------------------------------------------- ;	
	public	areacheck
areacheck:
	move.b	port_vr,d0
	andi.b	#$c0,d0
	subi.b	#vr_sw,d0

	nop
	nop
	nop
	nop

	move.b	#0,drvcmf	;@@@	move.b	d0,drvcmf
	rts
;---------------------------------------------------
	public	set_notice
set_notice:
	lea	notice_message,a2	;@@@
	move.b	#vr_sw,d0
	beq.s	?jpn
	cmpi.b	#$80,d0
	beq.b	?sk0
	lea	notice_msg_erp,a2
	bra.s	?sk0
?jpn:
	lea	notice_msg_jpn,a2
?sk0
	move.w	#ptn_a+(10*64+0)*2,d5
	moveq	#02-1,d0
	moveq	#40-1,d1
	move.w	#$0500,d6
	jsr	print_msg
	lea	?act,a1
	jmp	make_sact
?act:
	move.w	#0,count_0(a0)
	move.w	#10*60,count_1(a0)
	jsr	act_next

	move.b	#vr_sw,d0
	cmpi.b	#$80,d0
	bne.b	?ng

	move.b	port_vr,d0
	andi.b	#$40,d0
	bne.b	?ng

	tst.w	count_0(a0)
	beq.b	?skp

	subq	#1,count_1(a0)	;timer
	bmi.b	?ng
?skp
	lea	keydt+PAD,a1
	lea	romtbl,a2	
	move.w	count_0(a0),d0
	move.b	0(a2,d0.w),d0
	cmpi.b	#OK,d0
	beq.b	?ok
	move.b	1(a1),d1
	beq.b	?nt
	cmp.b	d0,d1
	bne.b	?ng
	addq	#1,count_0(a0)
?nt
	rts
?ok
	move.b	#00,drvcmf+1
	rts
?ng
	jsr	act_next
	nop
	rts

;---------------------------------
;	d5=vram address
;	d0=vsize
;	d1=hsize
;	d6=attribute
;	a2=data table (message)

	public	print_msg
print_msg:
	di
	move.w	d1,d3
	lea	?asc_tbl,a3
lp0:	set	*	
	jsr	setwrt			;vdp address set
	move.w	d3,d1
lp1:	set	*
	moveq	#0,d2
	move.b	(a2)+,d2
	move.b	0(a3,d2.w),d2

	add.w	d6,d2
	move.w	d2,vdp_data
	dbra	d1,lp1
	addi.w	#64*2,d5
	dbra	d0,lp0
	ei
	rts


?asc_tbl:
;	０  １  ２  ３  ４  ５  ６  ７  ８  ９  Ａ  Ｂ  Ｃ  Ｄ  Ｅ  Ｆ
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;０
 dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ;１
 dc.b	$00,$07,$00,$00,$00,$00,$00,$09,$00,$00,$00,$00,$01,$08,$02,$00 ;２
 dc.b	$12,$13,$14,$15,$16,$17,$18,$19,$1a,$1b,$04,$05,$00,$00,$00,$06 ;３
 dc.b	$0b,$1c,$1d,$1e,$1f,$20,$21,$22,$23,$24,$25,$26,$27,$28,$29,$2a ;４
 dc.b	$2b,$2c,$2d,$2e,$2f,$30,$31,$32,$33,$34,$35,$00,$00,$00,$00,$00 ;５
 dc.b	$00,$38,$39,$3a,$3b,$3c,$3d,$3e,$3f,$40,$41,$42,$43,$44,$45,$46 ;６
 dc.b	$47,$48,$49,$4a,$4b,$4c,$4d,$4e,$4f,$50,$51,$00,$00,$00,$00,$00 ;７


;---------------------------------------
;	サウンドトラックの初期化
;---------------------------------------
se0_num		equ	dx_h+0
se1_num		equ	dx_h+1
se2_num		equ	dx_l+0
bgm_num		equ	dx_l+1
voice_num	equ	dy_h+0
cmd_num		equ	dy_h+1
	
set_sdtest:
	move.b	#$ff,editreq
	
	move.w	#ptn_b,d5
	move.w	#28-1,d0
	move.w	#$406c,d6
	
lp_set_sdtest:
	di
	jsr	setwrt
	addi.w	#128,d5
	move.w	#40-1,d1
?lp:
	move.w	d6,vdp_data
	eori.b	#00000001b,d6
	dbra	d1,?lp
	ei
	eori.b	#00000010b,d6
	dbra	d0,lp_set_sdtest
	bra	screen_init
	
sdtest_init:
	lea	sdtest,a1
	jmp	make_sact
	
;---------------------------------------
;	チェックサムエラー発生表示
;---------------------------------------
set_sum_error:
	move.b	#$ff,editreq
	
	move.w	#ptn_b,d5
	move.w	#28-1,d0
	move.w	#$406c,d6
	
lp_set_sum:
	di
	jsr	setwrt
	addi.w	#128,d5
	move.w	#40-1,d1
?lp:
	move.w	d6,vdp_data
	eori.b	#00000001b,d6
	dbra	d1,?lp
	ei
	eori.b	#00000010b,d6
	dbra	d0,lp_set_sum
	
	bsr	screen_init
	
	move.w	#128*11+2*16,d5
	move.w	#$a500,d6
	lea	?mes0,a1
	bsr	print_str
	
	move.w	#128*15+2*11,d5
	move.w	#$8500,d6
	lea	?mes1,a1
	bsr	print_str
	
	lea	?act,a1
	jmp	make_sact
	
?mes0:
	dc.b	(11+'w'-'a'),	(11+'a'-'a'),	(11+'r'-'a'),	(11+'n'-'a')
	dc.b	(11+'i'-'a'),	(11+'n'-'a'),	(11+'g'-'a'),	37
	dc.b	$ff
?mes1:
	dc.b	(11+'c'-'a'),	(11+'h'-'a'),	(11+'e'-'a'),	(11+'c'-'a')
	dc.b	(11+'k'-'a'),	(11+'s'-'a'),	(11+'u'-'a'),	(11+'m'-'a')
	dc.b	0,		(11+'i'-'a'),	(11+'s'-'a'),	0
	dc.b	(11+'w'-'a'),	(11+'r'-'a'),	(11+'o'-'a'),	(11+'n'-'a')
	dc.b	(11+'g'-'a'),	37
	dc.b	$ff
?act:
	move.w	#64*4,d0
	jsr	act_for
	jsr	act_next_cancel
	
	clr.b	editreq
	clr.b	drvstp
	jmp	kill_act
	
;---------------------------------------
;	サウンドトラックのＡＣＴ
;---------------------------------------
sdtest:
	move.w	#2,d0
	bsr	put_screen
	bsr	sdtest_title_init
	jsr	act_next
	
	bsr	put_sdtest_number
	
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	btst	#_start,d0
	bne	nt_sdtest
	btst	#_trig1,d0
	bne	?trig1
	andi.b	#01100000b,d0
	bne	sdtest_trig
	
	move.b	keydt1,d0
	or.b	keydt1_b,d0
	btst	#_up,d0
	bne	?up
	btst	#_down,d0
	bne	?down
	btst	#_right,d0
	bne	sdtest_right
	btst	#_left,d0
	bne	sdtest_left
	rts
	
;---------------------------------------------- カーソル移動
?up:
	subq.w	#1,count_0(a0)
	bcc	?nt
	move.w	#5,count_0(a0)
?nt:
	rts
?down:
	addq.w	#1,count_0(a0)
	cmpi.w	#6,count_0(a0)
	bcs	?nt0
	move.w	#0,count_0(a0)
?nt0:
	rts
?trig1:
	jmp	clrsd
	
nt_sdtest:
	clr.b	editreq
	clr.b	drvstp
	jmp	kill_act
	
;---------------------------------------------リクエスト番号設定
sdtest_right:
	move.b	#1,d1
	bra	sdtest_select
	
sdtest_left:
	move.b	#-1,d1
	;bra	sdtest_select
	
sdtest_select:
	move.w	count_0(a0),d0
	lea	tbl_sdtest_select,a1
	move.b	(a1,d0.w),d2			; max value
	
;-------------------------------------------------------------
	cmpi.b	#3,d0				; bgm max?
	bne.b	?nt1
	
	move.b	port_vr,d7
	andi.b	#$c0,d7
	bne.b	?nt1
	move.b	#26,d2
?nt1
;-------------------------------------------------------------

	add.b	d1,dx_h(a0,d0.w)
	bpl	?nt
	move.b	d2,dx_h(a0,d0.w)
	subq.b	#1,dx_h(a0,d0.w)
?nt:
	move.b	dx_h(a0,d0.w),d3
	cmp.b	d2,d3
	bcs	?nt0
	clr.b	dx_h(a0,d0.w)
?nt0:
	subq.w	#3,d0
	bcs	nt_sdtest_select
	bsr	put_sdtest_title
	
nt_sdtest_select:
	rts
	
tbl_sdtest_select:
	dc.b	se_number,	se_number,	se_number
	dc.b	bgm_number,	voice_number,	command_number
	
;------------------------------------------------ リクエスト実行 ;
	public	koe2
koe2:
sdtest_trig:
	move.w	count_0(a0),d1
	clr.w	d0
	move.b	dx_h(a0,d1.w),d0	; d0.b <- request number
	
	subq.w	#3,d1
	bcc	?nt
	addi.b	#se_min,d0
	jmp	soundout	;sout
?nt:
	lsl.w	#2,d0
	lsl.w	#2,d1
	lea	tbl_sdtest,a1
	movea.l	(a1,d1.w),a2
	movea.l	(a2,d0.w),a1
	move.b	(a1),d0			; d0.b <- request number
	movea.l	?tbl(pc,d1.w),a1
	jmp	(a1)
?tbl:
	dc.l	?bgm,	?voice,	?command
?bgm:
;	jsr	clrsd
	jmp	bgmout
?voice:
	jmp	soundout	;voiceout
	
?command:
	jmp	sout
	clr.w	d0
	move.b	dx_h+5(a0),d0
	mulu	#3,d0
	move.b	?tbl0+0(pc,d0.w),soutbuf+0
	move.b	?tbl0+1(pc,d0.w),soutbuf+1
	move.b	?tbl0+2(pc,d0.w),soutbuf+2
	
	cmpi.b	#$f4,soutbuf+0
	bne	?nt0
	
;------------------------------------------------ fade in ;
	clr.w	d0
	move.b	dx_h+3(a0),d0
	lsl.w	#2,d0
	lea	title_bgm,a1
	movea.l	(a1,d0.w),a2
	move.b	(a2),soutbuf+2
?nt0:
	rts
?tbl0:
	dc.b	$f1,	$00,	$00
	dc.b	$f2,	$00,	$00
	dc.b	$f3,	$80,	$00
	dc.b	$f4,	$80,	bgm_title
	dc.b	$f5,	$80,	$00
	dc.b	$f6,	$00,	$00
	dc.b	$f7,	$00,	$00
	
;----------------------------
;	タイトル表示
;----------------------------
sdtest_title_init:
	move.w	#3-1,d0
?lp:
	push	d0
	bsr	put_sdtest_title
	pop	d0
	dbra	d0,?lp
	rts
	
put_sdtest_title:
	move.w	d0,d1
	lsl.w	#2,d1
	lea	tbl_sdtest,a1
	movea.l	(a1,d1.w),a2
	move.b	dx_h+3(a0,d0.w),d1
	lsl.w	#2,d1
	movea.l	(a2,d1.w),a1
	addq.l	#1,a1			; a1 <- message data address
	
	move.w	d0,d5
	lsl.w	#8,d5
	addi.w	#128*11+2*18,d5
	
	move.w	#$a200,d6
	push	d5-d6/a1
	lea	?mes,a1
	bsr	print_str2
	pop	d5-d6/a1
	bra	print_str2
?mes:
	dc.b	"                      ",$ff
	
;----------------------------------------------
;	サウンドリクエスト番号を表示する
;----------------------------------------------
put_sdtest_number:
	move.w	#6-1,d0
	move.w	#128*15+2*14,d5
	move.w	#$a200,d6
?lp:
	bsr	get_sdtest_number
	bsr	set_sdtest_number
	push	d0-d5
	bsr	print_str2
	pop	d0-d5
	
	subi.w	#128*2,d5
	dbra	d0,?lp
	rts
	
;----------------------------------------------
;	サウンドリクエスト番号を設定する
;----------------------------------------------
set_sdtest_number:
	lea	strings,a1
	;clr.w	(a1)
	move.w	#"  ",(a1)
	move.b	#$ff,2(a1)
	
	cmp.w	count_0(a0),d0
	bne	?nt
	
	btst	#0,intcnt_v+1
	beq	?nt
	rts
?nt:
	move.b	d1,d2
	lsr.b	#4,d2
	andi.b	#00001111b,d1
	addq.b	#1,d2
	addq.b	#1,d1
	move.b	d2,0(a1)
	move.b	d1,1(a1)
	move.b	#$ff,2(a1)
	rts
	
;----------------------------------------------
;	サウンドリクエスト番号を求める
;	output)	d1.b <- request number
;		a1 <- title data address
;----------------------------------------------



get_sdtest_number:
	clr.w	d1
	move.b	dx_h(a0,d0.w),d1
	move.w	d0,d2
	subq.w	#3,d2
	bcs	nt_get_sdtest_number
	
	lsl.w	#2,d2
	lea	tbl_sdtest,a1
	movea.l	(a1,d2.w),a2
	lsl.w	#2,d1
	movea.l	(a2,d1.w),a1
	move.b	(a1)+,d1
	rts
	
nt_get_sdtest_number:
	addi.b	#se_min,d1
	rts
	
;---------------------------------
;	リクエストテーブル
;---------------------------------
tbl_sdtest:
	dc.l	title_bgm,	title_voice,	title_command
	
se_number	equ	se_max-se_min+1
	
;------------------------------------------------ bgm ;
;;bgm_number	equ	26
;;title_bgm:
;;	dc.l	?t00,	?t01,	?t02,	?t03,	?t04,	?t05,	?t06,	?t07
;;	dc.l	?t08,	?t09,	?t10,	?t11,	?t12,	?t13,	?t14,	?t15
;;	dc.l	?t16,	?t17,	?t18,	?t19,	?t20,	?t21,	?t22,	?t23
;;	dc.l	?t24,	?t25

bgm_number	equ	19
title_bgm:
;		 001     002     003     004     005     006     007     008         
	dc.l		?t01,	?t02,	?t03,	?t04,	?t05,	?t06,	?t07

;                009     00a     00b     00c     00d     00e     00f     010
	dc.l	?t08,	?t09,	?t10,			?t13

;                011     012     013     014     015     016     017     018
	dc.l	?t16,	?t17,	?t18,			?t21,	?t22,	?t23

;                019     01a
	dc.l	?t24,	?t25


;
	dc.l	?t00,	?t11,	?t12,	?t14,	?t15,	?t19,	?t20




?t00:
	dc.b	1	;bgm_scenario2
	dc.b	"  "
	dc.b	$ff
?t01:
	dc.b	2	;bgm_scenario0
	dc.b	"  "
	dc.b	$ff
?t02:
	dc.b	3	;bgm_title
	dc.b	"  "
	dc.b	$ff
?t03:
	dc.b	4	;bgm_lanking
	dc.b	"  "
	dc.b	$ff
?t04:
	dc.b	5	;bgm_battle
	dc.b	"  "
	dc.b	$ff
?t05:
	dc.b	6	;bgm_endless
	dc.b	"  "
	dc.b	$ff
?t06:
	dc.b	7	;bgm_gameover
	dc.b	"  "
	dc.b	$ff
?t07:
	dc.b	8	;bgm_scenario1
	dc.b	"  "
	dc.b	$ff
?t08:
	dc.b	9	;bgm_staff
	dc.b	"  "
	dc.b	$ff
?t09:
	dc.b	$0a		;bgm_half
	dc.b	"  "
	dc.b	$ff
?t10:
	dc.b	$0B	;bgm_field0
	dc.b	"  "
	dc.b	$ff
?t11:
	dc.b	$0C	;bgm_harpy
	dc.b	"  "
	dc.b	$ff
?t12:
	dc.b	$0D	;bgm_warning
	dc.b	"  "
	dc.b	$ff
?t13:
	dc.b	$0E	;bgm_field2
	dc.b	"  "
	dc.b	$ff
?t14:
	dc.b	$0F	;bgm_field1
	dc.b	"  "
	dc.b	$ff
?t15:
	dc.b	$10	;bgm_cast
	dc.b	"  "
	dc.b	$ff
?t16:
	dc.b	$11	;bgm_ending
	dc.b	"  "
	dc.b	$ff
?t17:
	dc.b	$12	;bgm_ending
	dc.b	"  "
	dc.b	$ff
?t18:
	dc.b	$13	;bgm_ending
	dc.b	"  "
	dc.b	$ff
?t19:
	dc.b	$14	;bgm_ending
	dc.b	"  "
	dc.b	$ff
?t20:
	dc.b	$15	;bgm_ending
	dc.b	"  "
	dc.b	$ff

?t21:
	dc.b	$16	;bgm_ending
	dc.b	"  "
	dc.b	$ff

?t22:
	dc.b	$17	;bgm_ending
	dc.b	"  "
	dc.b	$ff

?t23:
	dc.b	$18	;bgm_ending
	dc.b	"  "
	dc.b	$ff

?t24:
	dc.b	$19	;bgm_ending
	dc.b	"  "
	dc.b	$ff

?t25:
	dc.b	$1a	;bgm_ending
	dc.b	"  "
	dc.b	$ff



	
;------------------------------------------------ voice ;
voice_number	equ	23
	
title_voice:
 dc.l	?t00,?t01,?t02,?t03,?t04,?t05,?t06,?t07,?t08,?t09
 dc.l	?t10,?t11,?t12,?t13,?t14,?t15,?t16,?t17,?t18,?t19
 dc.l	?t20,?t21,?t22	;,?t23	;,?t24,?t25,?t26	;,?t27,?t28,?t29



?t00:
	dc.b	$80+$01
	dc.b	"  "
	dc.b	$ff
?t01:
	dc.b	$80+$02
	dc.b	"  "
	dc.b	-1
?t02:
	dc.b	$80+$03
	dc.b	"  "
	dc.b	$ff
?t03:
	dc.b	$80+$04
	dc.b	"  "
	dc.b	$ff
?t04:
	dc.b	$80+$05
	dc.b	"  "
	dc.b	$ff
?t05:
	dc.b	$80+$06
	dc.b	"  "
	dc.b	$ff
?t06:
	dc.b	$80+$07
	dc.b	"  "
	dc.b	$ff
?t07:
	dc.b	$80+$08
	dc.b	"  "
	dc.b	$ff
?t08:
	dc.b	$80+$09
	dc.b	"  "
	dc.b	$ff
?t09:
	dc.b	$80+$0a
	dc.b	"  "
	dc.b	$ff
?t10:
	dc.b	$80+$0b
	dc.b	"  "
	dc.b	$ff
?t11:
	dc.b	$80+$0c
	dc.b	"  "
	dc.b	$ff
?t12:
	dc.b	$80+$0d
	dc.b	"  "
	dc.b	$ff
?t13:
	dc.b	$80+$0e
	dc.b	"  "
	dc.b	$ff
?t14:
	dc.b	$80+$0f
	dc.b	"  "
	dc.b	$ff
?t15:
	dc.b	$80+$10
	dc.b	"  "
	dc.b	$ff
?t16:
	dc.b	$80+$11
	dc.b	"  "
	dc.b	$ff
?t17:
	dc.b	$80+$12
	dc.b	"  "
	dc.b	$ff
?t18:
	dc.b	$80+$13
	dc.b	"  "
	dc.b	$ff
?t19:
	dc.b	$80+$14
	dc.b	"  "
	dc.b	$ff
?t20:
	dc.b	$80+$15
	dc.b	"  "
	dc.b	$ff
?t21:
	dc.b	$80+$16
	dc.b	"  "
	dc.b	$ff
?t22:
	dc.b	$80+$17
	dc.b	"  "
	dc.b	$ff
?t23:
	dc.b	$80+$18
	dc.b	"  "
	dc.b	$ff
?t24:
	dc.b	$80+$19
	dc.b	"  "
	dc.b	$ff
?t25:
	dc.b	$80+$1a
	dc.b	"  "
	dc.b	$ff
?t26:
	dc.b	$80+$1b
	dc.b	"  "
	dc.b	$ff




;------------------------------------------------ command ;
command_number	equ	4
	
title_command:
	dc.l	?t00,	?t01,	?t02,	?t03
	
?t00:
	dc.b	$fe
	dc.b	"music clear",$ff
?t01:
	dc.b	$fd
	dc.b	"fade out",$ff
?t02:
	dc.b	$ff
	dc.b	"pause on off",$ff
?t03:
	dc.b	$6f
	dc.b	"se clear",$ff



?t04:
	dc.b	$f5
	dc.b	"rebirth",$ff
?t05:
	dc.b	$f6
	dc.b	"pause on",$ff
?t06:
	dc.b	$f7
	dc.b	"pause off",$ff
;---------------------------------------
;	オプション画面初期化
;---------------------------------------
set_option:
	move.b	#$ff,editreq
	
	move.w	#ptn_b,d5
	move.w	#28-1,d0
	move.w	#$006c,d6
	
lp_set_option:
	di
	jsr	setwrt
	addi.w	#128,d5
	move.w	#40-1,d1
?lp:
	move.w	d6,vdp_data
	eori.b	#00000001b,d6
	dbra	d1,?lp
	ei
	eori.b	#00000010b,d6
	dbra	d0,lp_set_option
	bra	screen_init
	
option_init:
	lea	option,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	;move.b	#28,chrnum(a1)
	;move.b	#5,typenum(a1)
	;move.b	#0,count_3+0(a1)	; menu cursor position#0
	;move.b	#0,count_3+1(a1)	; menu cursor position#1
	rts
	
;-------------------------------
;	画面表示の初期化
;-------------------------------
screen_init:
	lea	work_screen,a1
	move.w	#64*28-1,d0
?lp:
	move.w	#$8500,(a1)+
	dbra	d0,?lp
	rts
	
;-------------------------------------------
;	１画面表示
;	input)	d0.w <- screen number
;-------------------------------------------
put_screen:
	movem.l	d0,-(sp)
	bsr	screen_init
	movem.l	(sp)+,d0
	
put_screen0:
	lsl.w	#2,d0
	movea.l	tbl_screen(pc,d0.w),a2
	move.w	(a2)+,d0
	subq.w	#1,d0
	
lp_put_screen:
	movea.l	(a2)+,a1
	
	movem.l	d0/a2,-(sp)
	move.w	(a1)+,d5
	move.w	(a1)+,d6
	bsr	print_str2
	movem.l	(sp)+,d0/a2
	
	dbra	d0,lp_put_screen
	rts
	
tbl_screen:
	dc.l	tbl_screen0,	tbl_screen1,	tbl_screen2
	
;------------------------------------------------ input test ;
tbl_screen1:
	dc.w	12
	dc.l	?ms0,	?ms1,	?ms2,	?ms3,	?ms4,	?ms5,	?ms6,	?ms7
	dc.l	?ms8,	?ms9,	?ms10,	?ms11
?ms0:
	dc.w	128*2+2*15
	dc.w	$a200
	dc.b	"input test",$ff
?ms1:
	dc.w	128*23+2*4
	dc.w	$a200
	dc.b	"press start button and a button",$ff
?ms10:
	dc.w	128*25+2*29
	dc.w	$a200
	dc.b	"to exit",$ff
?ms2:
	dc.w	128*4+2*17
	dc.w	$e200
	dc.b	"pad1  pad2",$ff
?ms11:
	dc.w	128*6+2*11
	dc.w	$8200
	dc.b	"start:",$ff
?ms3:
	dc.w	128*8+2*8
	dc.w	$8200
	dc.b	"button a:",$ff
?ms4:
	dc.w	128*10+2*8
	dc.w	$8200
	dc.b	"button b:",$ff
?ms5:
	dc.w	128*12+2*8
	dc.w	$8200
	dc.b	"button c:",$ff
?ms6:
	dc.w	128*15+2*8
	dc.w	$8200
	dc.b	"      up:",$ff
?ms7:
	dc.w	128*17+2*8
	dc.w	$8200
	dc.b	"    down:",$ff
?ms8:
	dc.w	128*19+2*8
	dc.w	$8200
	dc.b	"   right:",$ff
?ms9:
	dc.w	128*21+2*8
	dc.w	$8200
	dc.b	"    left:",$ff
;------------------------------------------------ menu ;
tbl_screen0:
	dc.w	10
	dc.l	?ms0,	?ms1,	?ms2,	?ms3,	?ms4,	?ms5,	?ms6,	?ms7
	dc.l	?ms8,	?ms9
?ms0:
	dc.w	128*2+2*16
	dc.w	$a200
	dc.b	"options",$ff
?ms1:
	dc.w	128*6+2*9
	dc.w	$e200
	dc.b	"player 1       player 2",$ff
?ms2:
	dc.w	128*25+2*7
	dc.w	$a200
	dc.b	"press start button to exit",$ff
?ms3:
	dc.w	128*8+2*6
	dc.w	$e200
	dc.b	"a:              a:",$ff
?ms4:
	dc.w	128*10+2*6
	dc.w	$e200
	dc.b	"b:              b:",$ff
?ms5:
	dc.w	128*12+2*6
	dc.w	$e200
	dc.b	"c:              c:",$ff
?ms6:
	dc.w	128*15+2*6
	dc.w	$e200
	dc.b	"vs.com level   :",$ff
?ms7:
	dc.w	128*17+2*6
	dc.w	$e200
	dc.b	"1p vs.2p mode  :",$ff
?ms8:
	dc.w	128*19+2*6
	dc.w	$e200
	dc.b	"sampling       :",$ff
?ms9:
	dc.w	128*4+2*13
	dc.w	$e200
	dc.b	"key assignment",$ff
	
;------------------------------------------------ sound track ;
tbl_screen2:
	dc.w	8
	dc.l	?ms0,	?ms1,	?ms2,	?ms3,	?ms4,	?ms5,	?ms6,	?ms7
?ms0:
	dc.w	128*2+2*14
	dc.w	$8200
	dc.b	"sound test",$ff
?ms1:
	dc.w	128*25+2*7
	dc.w	$e200
	dc.b	"press start button to exit",$ff
?ms2:
	dc.w	128*5+2*9
	dc.w	$e200
	dc.b	"se1:",$ff
?ms3:
	dc.w	128*7+2*9
	dc.w	$e200
	dc.b	"se2:",$ff
?ms4:
	dc.w	128*9+2*9
	dc.w	$e200
	dc.b	"se3:",$ff
?ms5:
	dc.w	128*11+2*9
	dc.w	$e200
	dc.b	"bgm:",$ff
?ms6:
	dc.w	128*13+2*7
	dc.w	$e200
	dc.b	"voice:",$ff
?ms7:
	dc.w	128*15+2*5
	dc.w	$e200
	dc.b	"command:",$ff
	
;--------------------------------------------------
;	１行表示
;	input)	a1 <- message data address
;		d5.w <- location address
;		d6.w <- data
;--------------------------------------------------
print_str_brink:
	move.w	#$8200,d6
	btst	#0,count_0(a0)
	beq	print_str2
	
	cmp.b	count_3+0(a0),d0
	bne	?nt
	move.w	#$c200,d6			; red
	bra	print_str2
?nt:
	cmp.b	count_3+1(a0),d0
	bne	print_str2
	move.w	#$a200,d6			; blue
print_str2:
	lea	work_screen+2,a2
	lea	ascii_tbl,a3
	clr.w	d0
?lp:
	move.b	(a1)+,d0
	bmi	?nt
	move.b	(a3,d0.w),d6
	;move.b	d0,d6
	move.w	d6,-2(a2,d5.w)
	addq.w	#2,d5
	bra	?lp
?nt:
	rts
	
print_str:
	lea	work_screen+2,a2
?lp:
	move.b	(a1)+,d0
	bmi	?nt
	
	lsl.b	#1,d0
	move.b	d0,d6
	move.w	d6,-2(a2,d5.w)
	addq.b	#1,d6
	move.w	d6,126(a2,d5.w)
	addq.w	#2,d5
	bra	?lp
?nt:
	rts
	
ascii_tbl:	;0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f
	dc.b	17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32	; 00
	dc.b	33,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17	; 10
	dc.b	17, 7,17,54,55,17,17, 9,17,17,17,17, 1, 8, 2,17	; 20
	dc.b	18,19,20,21,22,23,24,25,26,27, 4, 5,17,17,17, 6	; 30
	dc.b	17,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42	; 40
	dc.b	43,44,45,46,47,48,49,50,51,52,53,17,17,17,17,17	; 50
	dc.b	17,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42	; 40
	dc.b	43,44,45,46,47,48,49,50,51,52,53,17,17,17,17,17	; 50

;-------------------------------------
;	オプションモードＡＣＴ
;-------------------------------------
option:
;------------------------------------------------ menu ;
	move.w	#0,d0
	bsr	put_screen
	jsr	act_next
	
	addq.b	#1,count_0(a0)
	bsr	put_option
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	btst	#_start,d0
	bne	nt_option
	
	move.w	#0,d0
	move.b	keydt0,d1
	bsr	move_cursor
	
	move.w	#1,d0
	move.b	keydt0_b,d1
	bsr	move_cursor
	rts
	
nt_option:
	bsr	set_ramcrc
	
	clr.b	editreq
	move.b	#0,drvcmf
	clr.b	drvstp
	jmp	kill_act
	
;----------------------------------------------
;	カーソルの移動、パラメータ設定
;	input)	d0.w <- player number
;		d1.b <- keydt0
;----------------------------------------------
move_cursor:
	move.b	#2,d2
	cmp.b	player_flg,d0
	bne	move_cursor0
	move.b	#6,d2
	tst.w	sdtest_flg
	beq	move_cursor0
	move.b	#7,d2
	
move_cursor0:
	btst	#_up,d1
	bne	move_cursor_up
	btst	#_down,d1
	bne	move_cursor_down
	btst	#_left,d1
	bne	move_cursor_left
	btst	#_right,d1
	bne	move_cursor_right
	andi.b	#01110000b,d1
	bne	move_cursor_trig
	rts
	
;------------------------------------------------ up ;
move_cursor_up:
	subq.b	#1,count_3(a0,d0.w)
	bcc	?nt
	move.b	d2,count_3(a0,d0.w)
?nt:
	move.b	#_piko,d0
	jmp	sout
	
;------------------------------------------------ down ;
move_cursor_down:
	addq.b	#1,count_3(a0,d0.w)
	cmp.b	count_3(a0,d0.w),d2
	bcc	?nt
	clr.b	count_3(a0,d0.w)
?nt:
	move.b	#_piko,d0
	jmp	sout
	
;------------------------------------------------ left ;
move_cursor_left:
	move.b	#-1,d1
	bra	change_prm
	
;------------------------------------------------ right ;
move_cursor_right:
	move.b	#1,d1
	;bra	change_prm
	
change_prm:
	clr.w	d2
	move.b	count_3(a0,d0.w),d2
	lsl.w	#2,d2
	movea.l	?tbl(pc,d2.w),a1
	jmp	(a1)
?tbl:
	dc.l	?prm0,	?prm0,	?prm0,	?prm1,	?prm2,	?prm3,	?prm4,	?prm4
	
;------------------------------------------------ key assignment ;
?prm0:
	lea	dipsw_key0,a1
	tst.w	d0
	beq	?nt0
	lea	dipsw_key1,a1
?nt0:
	clr.w	d2
	move.b	count_3(a0,d0.w),d2
	move.b	(a1,d2.w),d3
	add.b	d1,d3
	bpl	?nt1
	move.b	#2,d3
?nt1:
	cmpi.b	#2+1,d3
	bcs	?nt2
	clr.b	d3
?nt2:
	move.b	d3,(a1,d2.w)
	move.b	#_coin,d0
	jmp	sout
	
;------------------------------------------------ game difficulty ;
?prm1:
	addq.b	#1,dipsw_rank
	tst.b	d1
	bmi	?nt
	subq.b	#2,dipsw_rank
?nt:
	andi.b	#00000011b,dipsw_rank
;	move.w	#$FFFF,pass_word		; password init	
	move.b	#_coin,d0
	jmp	sout
	
;------------------------------------------------ 1p vs.2p mode ;
?prm2:
	move.b	dipsw_battle,d2
	subq.b	#1,d2
	add.b	d1,d2
	andi.b	#00000111b,d2
	addq.b	#1,d2
	move.b	d2,dipsw_battle
	move.b	#_coin,d0
	jmp	sout
	
;------------------------------------------------ sampling ;
?prm3:
	eori.b	#$ff,voice_sw
	move.b	#_coin,d0
	jmp	sout
	
;------------------------------------------------ dummy ;
?prm4:
	rts
	
;------------------------------------------------ trig_a..c ;
move_cursor_trig:
	cmpi.b	#6,count_3(a0,d0.w)
	beq	?input_test
	cmpi.b	#7,count_3(a0,d0.w)
	beq	?sound_test
	rts
	
;------------------------------------------------ to input test ;
?input_test:
	move.b	#_coin,d0
	jsr	sout
	
	pop	d0			; reset stack pointer
	bra	input_test
	
;------------------------------------------------ to sound test ;
?sound_test:
	move.b	#_coin,d0
	jsr	sout
	
	pop	d0			; reset stack pointer
	clr.b	editreq
	move.b	#1,drvcmf
	clr.b	drvstp
	jmp	kill_act
	
;-----------------------------------
;	オプション設定表示
;-----------------------------------
put_option:
	bsr	put_option_key0
	bsr	put_option_key1
	bsr	put_option_rank
	bsr	put_option_battle
	bsr	put_option_voice
	bsr	put_option_input
	bsr	put_option_sound
	rts
	
;----------------------------------------------
;	Ｋｅｙ　Ａｓｓｉｇｎｍｅｎｔ表示
;----------------------------------------------
put_option_key0:
	lea	dipsw_key0,a2
	move.w	#count_3+0,d4
	move.w	#128*8+2*8,d5
	move.w	#$c200,d6
	bra	put_option_key
	
put_option_key1:
	lea	dipsw_key1,a2
	move.w	#count_3+1,d4
	move.w	#128*8+2*24,d5
	move.w	#$a200,d6
	;bra	put_option_key
	
put_option_key:
	btst	#0,count_0(a0)
	bne	?nt
	move.w	#$8200,d6
?nt:
	swap	d6
	move.w	#$8200,d6
	
	clr.w	d3
	
lp_put_key:
	clr.w	d0
	move.b	(a2)+,d0
	lsl.w	#2,d0
	movea.l	?tbl(pc,d0.w),a1
	
	push	d3-d6/a2
	cmp.b	(a0,d4.w),d3
	bne	?nt
	swap	d6
?nt:
	bsr	print_str2
	pop	d3-d6/a2
	
	addi.w	#128*2,d5
	addq.w	#1,d3
	cmpi.w	#3,d3
	bcs	lp_put_key
	rts
?tbl:
	dc.l	?ms0,	?ms1,	?ms2
?ms0:
	dc.b	"don't use   ",$ff
?ms1:
	dc.b	"turn left  $",$ff
?ms2:
	dc.b	"turn right #",$ff
	
;------------------------
;	難易度表示
;------------------------
put_option_rank:
	move.w	#128*15+2*23,d5
	clr.w	d0
	move.b	dipsw_rank,d0
	lsl.w	#2,d0
	movea.l	?tbl(pc,d0.w),a1
	move.b	#3,d0
	bra	print_str_brink
?tbl:
	dc.l	?ms0,	?ms1,	?ms2,	?ms3
?ms0:
	dc.b	"hardest",$ff
?ms1:
	dc.b	"hard   ",$ff
?ms2:
	dc.b	"normal ",$ff
?ms3:
	dc.b	"easy   ",$ff
	
;------------------------------------
;	２人対戦ゲーム数の表示
;------------------------------------
put_option_battle:
	move.w	#128*17+2*23,d5
	clr.w	d0
	move.b	dipsw_battle,d0
	beq	?nt
	subq.b	#1,d0
?nt:
	lsl.w	#2,d0
	movea.l	?tbl(pc,d0.w),a1
	
	push	d0
	move.w	#$c200,d6	; red
	bsr	print_str2
	pop	d0
	
	lea	?mes0,a1
	move.w	#128*17+2*24,d5
	cmpi.w	#5*4,d0
	blt.s	?nt0
	move.w	#128*17+2*25,d5
;	tst.w	d0
;	beq	?nt0
;	lea	?mes1,a1
?nt0:
	move.b	#4,d0
	bra	print_str_brink
?mes0:
	dc.b	" game match ",$ff
;?mes1:
;	dc.b	"games match",$ff
?tbl:
	dc.l	?ms0,	?ms1,	?ms2,	?ms3,	?ms4,	?ms5,	?ms6,	?ms7
?ms0:
	dc.b	2,	" ",	$ff
?ms1:
	dc.b	4,	" ",	$ff
?ms2:
	dc.b	6,	" ",	$ff
?ms3:
	dc.b	8,	" ",	$ff
?ms4:
	dc.b	10,	" ",	$ff
?ms5:
	dc.b	2,	2,	$ff
?ms6:
	dc.b	2,	4,	$ff
?ms7:
	dc.b	2,	6,	$ff
	
;-------------------------------------------
;	サンプリングｏｎ/ｏｆｆ表示
;-------------------------------------------
put_option_voice:
	move.b	#5,d0
	move.w	#128*19+2*23,d5
	lea	?on,a1
	tst.b	voice_sw
	beq	?nt
	lea	?off,a1
?nt:
	bra	print_str_brink
?on:
	dc.b	"on ",$ff
?off:
	dc.b	"off",$ff
	
;-----------------------------------
;	入力装置テスト表示
;-----------------------------------
put_option_input:
	move.b	#6,d0
	move.w	#128*21+2*15,d5
	lea	?mes,a1
	bra	print_str_brink
?mes:
	dc.b	"input test",$ff
	
;----------------------------------
;	サウンドテスト表示
;----------------------------------
put_option_sound:
	tst.w	sdtest_flg
	beq	?nt
	
	move.b	#7,d0
	move.w	#128*23+2*15,d5
	lea	?mes,a1
	bsr	print_str_brink
?nt:
	rts
?mes:
	dc.b	"sound test",$ff
	
;--------------------------------
;	入力装置のテスト
;--------------------------------
input_test:
	move.w	#1,d0
	bsr	put_screen
	jsr	act_next
	
	bsr	set_input_test
	move.b	keydt,d0
	andi.b	#11000000b,d0
	eori.b	#11000000b,d0
	beq	?nt
	
	move.b	keydt_b,d0
	andi.b	#11000000b,d0
	eori.b	#11000000b,d0
	beq	?nt
	rts
?nt:
	move.b	#_coin,d0
	jsr	sout
	bra	option
	
;-----------------------------------
;	入力装置の状態を表示
;-----------------------------------
set_input_test:
	move.b	keydt,d0
	lsl.w	#8,d0
	move.b	keydt_b,d0
	
	lea	tbl_set_input,a2
	move.w	#16-1,d1
	
lp_set_input_test:
	move.w	(a2)+,d5
	lea	?mes0,a1
	move.w	#$e500,d6
	ror.l	#1,d0
	bcs	?nt
	lea	?mes1,a1
	move.w	#$c500,d6
?nt:
	movem.l	d0-d1/a2,-(sp)
	bsr	print_str
	movem.l	(sp)+,d0-d1/a2
	
	dbra	d1,lp_set_input_test
	rts
?mes0:
	dc.b	(11+'o'-'a'),	(11+'n'-'a'),	$ff
?mes1:
	dc.b	44,		45,		$ff
	
tbl_set_input:
;(player#1)
	dc.w	128*15+2*24		; up
	dc.w	128*17+2*24		; down
	dc.w	128*21+2*24		; left
	dc.w	128*19+2*24		; right
	dc.w	128*10+2*24		; trig_b
	dc.w	128*12+2*24		; trig_c
	dc.w	128*08+2*24		; trig_a
	dc.w	128*06+2*24		; start button
;(player#0)
	dc.w	128*15+2*18		; up
	dc.w	128*17+2*18		; down
	dc.w	128*21+2*18		; left
	dc.w	128*19+2*18		; right
	dc.w	128*10+2*18		; trig_b
	dc.w	128*12+2*18		; trig_c
	dc.w	128*08+2*18		; trig_a
	dc.w	128*06+2*18		; start button
	
;-----------------------------------------------------
;	ＲＯＭのテスト
;	output)	drvcmf 	<- $00 : good
;		       	<- $ff : bad!
;-----------------------------------------------------
end_adr		equ	$001a4
	
romtest:
	move.w	#0,crcbuf
	RTS

;;;	lea	end_adr,a0
;;;	move.l	(a0),d1
;;;	addq.l	#1,d1
;;;	movea.l	#$200,a0
;;;	sub.l	a0,d1
;;;	asr.l	#1,d1
;;;	move.w	d1,d2
;;;	subq.w	#1,d2
;;;	swap	d1
;;;	moveq	#0,d0
;;;?l2
;;;	add.w	(a0)+,d0
;;;	dbra	d2,?l2
;;;	dbra	d1,?l2
;;;	nop
;;;	nop
;;;	nop
;;;	nop
;;;	
;;;	move.b	#$00,drvcmf
;;;	cmp.w	romcrc,d0
;;;	beq.b	nt_romtest
;;;	move.b	#$ff,drvcmf
;;;	
;;;nt_romtest:
;;;	move.w	d0,crcbuf
;;;	rts

romtbl:
	dc.b	A,A,U,R,D,L,B,B,R,D,L,U,C,C,D,L,U,R,S,S,OK
	
;-----------------------------------------------
;	バックアップＲＡＭのＣＲＣを通す
;-----------------------------------------------
set_ramcrc:
	push	d0-d3/a1-a2
	lea	work_protect+2,a1
	bsr	get_ramcrc
	move.w	d0,ramcrc
	
	lea	work_protect,a1
	lea	work_protect0,a2
	move.w	#(ram_size)/4-1,d0
?lp:
	move.l	(a1)+,(a2)+
	dbra	d0,?lp
	pop	d0-d3/a1-a2
	rts
	
;-------------------------------------------
;	ＲＡＭのＣＲＣコードを求める
;	input)	a1 <- work address
;	output)	d0.w <- CRC code
;-------------------------------------------
get_ramcrc:
	move.w  #(ram_size-2)/2-1,d2
	clr.w	d0
	
lp_get_ramcrc:
	move.w	(a1)+,d1
	eor.w	d1,d0
	lsr.w	#1,d0
	bcc	?nt
	eori.w	#$8810,d0
?nt:
	dbra	d2,lp_get_ramcrc
	ror.w	#8,d0
	not.w	d0
	rts
	
;-------------------------------------------------------------------- ;
