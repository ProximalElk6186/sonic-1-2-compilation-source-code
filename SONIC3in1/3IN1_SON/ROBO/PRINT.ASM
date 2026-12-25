;========================================
;	メッセージ表示プログラム
;========================================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	include	.\INC\graph.inc
	
	public	print,	print_ret
	
	extern	make_act,	make_sact,	act_for,	act_next
	extern	kill_act,	kill_act0,	kill_act1
	extern	pat_set,	chrmove,	setwrt
	extern	get_keydat0,	bitdevr
	
;---------------------------------------------
;	地上デモのメッセージ表示ＡＣＴ
;---------------------------------------------
print:
	move.l	a0,-(sp)
	lea	bgascii,a0
	lea	work_free,a4
	jsr	bitdevr			; bit data を展開
	move.w	#140*8-1,d0		; 140 cell
	move.l	#$11111111,d1
?lp:
	or.l	d1,(a4)+		; color ０を１に
	dbra	d0,?lp
	DMA_SET_V work_free,0,$1180,2

	move.l	(sp)+,a0
	clr.w	d0
	move.b	monster,d0
	lsl.w	#2,d0
	lea	mes_monster,a1
	movea.l	(a1,d0.w),prnadr(a0)
	
lp_print:
	jsr	act_next
	
	tst.w	skip_flg	; skip check 出来るか
	bne.s	?pass_chk
	jsr	get_keydat0
	andi.b	#11110000b,d0
	bne	print_end

?pass_chk:	
	tst.w	count_0(a0)
	beq	?nt
	subq.w	#1,count_0(a0)
	rts
?nt:
	movea.l	prnadr(a0),a2
	clr.w	d0
	move.b	(a2)+,d0
	move.l	a2,prnadr(a0)
	
	or.b	d0,d0
	bpl	put_chr
	
	andi.b	#01111111b,d0
	lsl.w	#2,d0
	movea.l	cmd_print(pc,d0.w),a3
	
	clr.w	d0
	move.b	(a2)+,d0
	move.l	a2,prnadr(a0)
	jmp	(a3)
	
cmd_print:
	dc.l	print_end,	open_window,	close_window,	wait_int
	dc.l	anime_aruru,	anime_monster,	print_ret,	print_delete
	dc.l	0,		put_space,	sout
	
cmd_print_end		equ	$80
cmd_open_window		equ	$81
cmd_close_window	equ	$82
cmd_wait_int		equ	$83
cmd_anime_aruru		equ	$84
cmd_anime_monster	equ	$85
cmd_print_ret		equ	$86
cmd_print_delete	equ	$87
spc			equ	$89
cmd_sound		equ	$8a
	
;----------------------------------
;	メッセージ表示終了
;----------------------------------
print_end:
	bsr	close_window0
	jsr	act_next

	cmpi.b	#16,monster	; opendemo ?
	bne.s	?end_normal
	move.b	#0,monster	; init monster
	jmp	kill_act

?end_normal:	
	clr.b	drvstp
	jmp	kill_act
	
;------------------
;	改行
;------------------
print_ret:
	subq.l	#1,prnadr(a0)
	
print_ret0:
	clr.w	prn_x(a0)
	addq.w	#1,prn_y(a0)
	move.w	prn_y(a0),d0
	cmp.w	width_y(a0),d0
	bcs	?nt
	clr.w	prn_y(a0)
?nt:
	rts
	
;-----------------------
;	改ページ
;-----------------------
print_delete:
	subq.l	#1,prnadr(a0)
	clr.w	prn_x(a0)
	clr.w	prn_y(a0)
	
	bsr	get_windowdat
	ori.w	#($80+14)*$100,d0
	swap	d0
	jmp	vdpcoms
	
;-------------------------------------------
;	ウィンドウを開く
;	input)	d0.w <- window number
;-------------------------------------------
open_window:
	move.w	d0,d1
	andi.b	#00011111b,d0
	lsr.b	#5,d1
	andi.b	#00000111b,d1
	move.w	d0,width_x(a0)
	move.w	d1,width_y(a0)
	move.w	#00000010b,window_status(a0)	; rival only
	move.b	(a2)+,prnbase+0(a0)
	move.b	(a2)+,prnbase+1(a0)
	move.l	a2,prnadr(a0)
	clr.w	prn_x(a0)
	clr.w	prn_y(a0)
	
	bsr	get_windowdat
	cmpi.b	#12,monster		; robotonik ?
	beq.s	?part2
	cmpi.b	#16,monster		; open demo ?
	bne.s	?normal
?part2:
	ori.w	#($80+$1f)*$100,d0	; open window2
	bra.s	?set
?normal:
	ori.w	#($80+12)*$100,d0
?set:
	swap	d0
	jsr	vdpcoms
	
	bsr	fukidashi_init
	move.b	#$ff,chrstatus+1(a0)
	rts
	
;-------------------------------------------
;	ウインドウを閉じる
;	input)	d0.w <- window number
;-------------------------------------------
close_window:
	subq.l	#1,prnadr(a0)
	
close_window0:
	tst.b	chrstatus+1(a0)
	bne	?nt
	rts
?nt:
	clr.b	chrstatus+1(a0)
	bsr	get_windowdat
	ori.w	#($80+13)*$100,d0
	swap	d0
	jmp	vdpcoms
	
;------------------------------------------
;	ウインドウのデータを求める
;	output)	d0.l <- window data
;------------------------------------------
get_windowdat:
	move.w	prnbase(a0),d0
	swap	d0
	clr.w	d0
	move.w	width_y(a0),d0
	lsl.w	#5,d0
	or.w	width_x(a0),d0
	rts
	
;-----------------------
;	空白の表示
;-----------------------
put_space:
	subq.l	#1,prnadr(a0)
	bra	put_chr0
	
;----------------------------------------
;	ウエイト
;	input)	d0.w <- wait value
;----------------------------------------
wait_int:
	mulu	#10,d0
	move.w	d0,count_0(a0)
	rts
	
;-----------------------------------------
;	アルルのアニメリクエスト
;	input)	d0.w <- request number
;-----------------------------------------
anime_aruru:
	ori.w	#$ff00,d0
	move.w	d0,aruru_req
	rts
	
;-----------------------------------------------
;	敵キャラクタのアニメリクエスト
;	input)	d0.w <- request number
;-----------------------------------------------
anime_monster:
	ori.w	#$ff00,d0
	move.w	d0,monster_req
	rts
	
;----------------------------------------------
;	１文字表示
;	input)	d0.w <- charactor number
;----------------------------------------------
	.global	put_chr
put_chr:
	move.b	ascii_tbl(pc,d0.w),d0
	move.w	prn_x(a0),d1
	move.w	prn_y(a0),d2
	add.w	d2,d2		; d2 * 2
	addq.w	#1,d1
	addq.w	#1,d2
	lsl.w	#1,d1
	lsl.w	#7,d2
	move.w	prnbase(a0),d5
	add.w	d1,d5
	add.w	d2,d5
	ori.w	#$e000,d0
	di
	jsr	setwrt
	move.w	d0,vdp_data
	ei
;------------------------------------------------ ;
	move.w	#1,count_0(a0)
	addq.b	#1,moji_cnt+0
	move.b	moji_cnt+0,d0
	andi.b	#1,d0
	bne.b	put_chr0
	move.b	#_message,d0
	jsr	sout
put_chr0:
	addq.w	#1,prn_x(a0)
	move.w	prn_x(a0),d0
	cmp.w	width_x(a0),d0
	bcc	print_ret0
	rts
	
;-------------------------------------------------------------------- ;
;	アスキーコード変換表
;-------------------------------------------------------------------- ;
	.global ascii_tbl
ascii_tbl:	;0  1  2  3  4  5  6  7  8  9  a  b  c  d  e  f
	dc.b	17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17	; 00
	dc.b	17,17,17,17,17,17,17,17,17,17,17,17,17,17,17,17	; 10
	dc.b	17, 7,17,54,55,17,17, 9,12,13,14,15, 1, 8, 2,17	; 20
	dc.b	18,19,20,21,22,23,24,25,26,27, 4, 5,17,17,17, 6	; 30
	dc.b	11,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42	; 40
	dc.b	43,44,45,46,47,48,49,50,51,52,53,17,17,17,17,17	; 50
	dc.b	17,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70	; 60
	dc.b	71,72,73,74,75,76,77,78,79,80,81,17,12,13,14,15	; 70

;------------------------------
;	吹き出しの初期化
;------------------------------
fukidashi_init:
	move.w	prnbase(a0),d0
	move.w	d0,d1
	lsr.w	#1,d0
	andi.w	#$003f,d0		; d0.w <- base position_x
	lsr.w	#7,d1
	andi.w	#$003f,d1		; d1.w <- base position_y
	
	move.w	width_x(a0),d2
	addq.w	#1,d2
	lsl.w	#3,d2
	
	move.w	width_y(a0),d3
	lsl.w	#4,d3
	;subq.w	#8,d3
	
	lsl.w	#3,d0
	addi.w	#128,d0
	lsl.w	#3,d1
	addi.w	#128,d1
	
	add.w	d0,d2
	add.w	d1,d3
	
	move.w	#4-1,d5
	
lp_fukidashi_init:
	lea	fukidashi,a1
	jsr	make_act
	bcs	nt_fukidashi_init
	
	move.l	a0,table_sv(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	#32,chrnum(a1)
	move.b	d5,typenum(a1)
	cmpi.b	#12,monster		; robotonik ?
	beq.s	?part2
	cmpi.b	#16,monster		; open demo ?
	bne.s	?ok
?part2:
	addi.b	#5,typenum(a1)
?ok:	
	move.w	d0,px_h(a1)
	btst	#0,d5
	beq	?nt
	move.w	d2,px_h(a1)
?nt:
	move.w	d1,py_h(a1)
	btst	#1,d5
	beq	nt_fukidashi_init
	move.w	d3,py_h(a1)
	
nt_fukidashi_init:
	dbra	d5,lp_fukidashi_init
	
	lea	fukidashi0,a1
	jsr	make_act
	bcc	?nt
	rts
?nt:
	move.w	window_status(a0),window_status(a1)
	move.l	a0,table_sv(a1)
	move.b	#32,chrnum(a1)
	move.b	#4,typenum(a1)
	cmpi.b	#12,monster		; robotonik ?
	beq.s	?part2
	cmpi.b	#16,monster
	bne.s	?normal
?part2:
	addi.b	#5,typenum(a1)
?normal:
	move.w	d3,py_h(a1)
	move.b	#10000000b,chrstatus(a1)
	rts
	
fukidashi0:
	move.w	window_status(a0),d0
	lea	aruru_pos,a1
	move.w	(a1,d0.w),px_h(a0)
	clr.w	d0
	move.b	monster,d0
	move.b	fukidashi_tbl(pc,d0.w),d0
	add.w	d0,px_h(a0)
fukidashi:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	?nt
	rts
?nt:
	jmp	kill_act

fukidashi_tbl:		; ふきだし口をどこから出すか
	dc.b	0,	8*5,	8*5,	8*7
	dc.b	0,	8*5,	8*2,	0
	dc.b	8*5,	8*5,	8*5,	0
	dc.b	8*11,	0,	8*6,	8,	0

;-------------------------------
;	メッセージデータ
;-------------------------------
	even 	off
mes_monster:
	dc.l	mes_coc,	mes_fra,	mes_dyn,	mes_arm
	dc.l	mes_coc,	mes_gro,	mes_dav,	mes_coc
	dc.l	mes_spi,	mes_sir,	mes_dra,	mes_scr
	dc.l	mes_rtn,	mes_coc,	mes_hum,	mes_skw
	dc.l	mes_opn
;	dc.l	mes_ske,	mes_tara,	mes_zon,	mes_dra
;	dc.l	mes_nas,	mes_wit,	mes_sco,	mes_hap
;	dc.l	mes_zoh,	mes_she,	mes_min,	mes_lul
;	dc.l	mes_sat,	mes_mumy,	mes_pote,	mes_pano
;	dc.l	mes_ending
	
ms	macro	_label
_label	defl	_adr
_adr	defl	_adr+1
	endm
	
wopen_aruru	macro	_wx,	_wy,	_bx,	_by
	dc.b	cmd_open_window
	dc.b	00000000b+_wx+_wy*32
	dc.b	(ptn_a+2*_bx+128*(64-28+_by))/$100
	dc.b	(ptn_a+2*_bx+128*(64-28+_by)).and.$ff
	endm
	
wopen_monster	macro	_wx,	_wy,	_bx,	_by
	dc.b	cmd_open_window
	dc.b	00000000b+_wx+_wy*32
	dc.b	(ptn_a+2*_bx+128*(64-28+_by))/$100
	dc.b	(ptn_a+2*_bx+128*(64-28+_by)).and.$ff
	endm
	
wopen_monster2	macro	_wx,	_wy,	_bx,	_by
	dc.b	cmd_open_window
	dc.b	00000000b+_wx+_wy*32
	dc.b	(ptn_a+2*_bx+128*_by)/$100
	dc.b	(ptn_a+2*_bx+128*_by).and.$ff
	endm
	
sound	macro	_a
	dc.b	cmd_sound,	_a
	endm
	
;------------------------------------------------ ハンプティ ;
mes_hum:
	dc.b	cmd_anime_monster,	2
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	8
	wopen_monster	20,	3,	9,	10
	dc.b	cmd_anime_monster,	1
	dc.b	"Gracious!"
	dc.b	cmd_print_ret
	dc.b	"You're here already."
	dc.b	"I'm shell shocked!"
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	
	dc.b	cmd_wait_int,	4
	wopen_aruru	27,	3,	6,	10
	dc.b	cmd_anime_monster,	1
	dc.b	"But please eggscuse me if I"
	dc.b	"scramble your chances of"
	dc.b	cmd_print_ret
	dc.b	"seeing Dr. R."
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	;voice	vc_pote
	dc.b	cmd_print_end
	
;------------------------------------------------ スクイール ;
mes_skw:
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	$82
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	4
	wopen_monster	25,	2,	6,	10
	dc.b	"I've got more sizzle than"
	dc.b	"a rasher of bacon."
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	
	dc.b	cmd_wait_int,	6
	wopen_aruru	23,	3,	6,	10
	dc.b	"I'm hungry and it ain't"
	dc.b	"meals on wheels"
	dc.b	cmd_print_ret
	dc.b	"I'm after - it's you."
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	
	;voice	vc_pano
	dc.b	cmd_print_end
	
;------------------------------------------------ フランクリー ;
mes_fra:
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	6
	wopen_aruru	26,	3,	4,	9
	dc.b	cmd_anime_monster,	1
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	2
	dc.b	"Arms is always too wrapped"
	dc.b	"up in himself to do"
	dc.b	cmd_print_ret
	dc.b	"anything useful."
	dc.b	cmd_anime_monster,	3
	dc.b	cmd_wait_int,	3
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	6
	dc.b	cmd_close_window
	
	dc.b	cmd_wait_int,	1
	wopen_aruru	26,	3,	4,	9
	dc.b	cmd_anime_monster,	1
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	2
	dc.b	"I'm a bright spark though "
	dc.b	"and I reckon I know how to"
	dc.b	"beat you."
	dc.b	cmd_anime_monster,	3
	dc.b	cmd_wait_int,	3
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	6
	dc.b	cmd_close_window
	dc.b	cmd_print_end
	
;------------------------------------------------ ダイナマイト ;
mes_dyn:
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	2
	dc.b	cmd_wait_int,	10
	wopen_aruru	18,	1,	8,	12
	dc.b	cmd_anime_monster,	1
	dc.b	"Well blow me away!"
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	4
	dc.b	cmd_close_window
	dc.b	cmd_anime_monster,	3
	
	dc.b	cmd_wait_int,	12
	wopen_monster	22,	2,	6,	11
	dc.b	cmd_anime_monster,	1
	dc.b	"As if Dr. R hasn't had"
	dc.b	"enough stick already."
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	8
	dc.b	cmd_close_window
	dc.b	cmd_anime_monster,	2
	dc.b	cmd_wait_int,	8
	wopen_monster	22,	2,	6,	11
	dc.b	cmd_anime_monster,	1
	dc.b	"Here I am to provide a"
	dc.b	"fireworks display."
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	4
	dc.b	cmd_anime_monster,	2
	dc.b	cmd_close_window
	;voice	vc_zon
	dc.b	cmd_print_end
	
;------------------------------------------------ アームズ ;
mes_arm:
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	0
	wopen_monster	28,	2,	4,	11
	dc.b	"Beans, beans let me give you"
	dc.b	"a hand - or two."
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	4
	
	wopen_monster	28,	2,	4,	11
	dc.b	"I've to prepare Dr. Robotnik"
	dc.b	"a beautiful bean feast."
	dc.b	cmd_wait_int,	6
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	4

	wopen_monster	25,	1,	6,	13
	dc.b	"Come to Arms my beauties."
	dc.b	cmd_wait_int,	8
	;voice	vc_dra
	dc.b	cmd_close_window
	dc.b	cmd_print_end
	
;------------------------------------------------ グラウンダー ;
mes_gro:
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	$81
	dc.b	cmd_wait_int,	4
	wopen_monster	12,	1,	10,	13
	dc.b	cmd_anime_monster,	1
	dc.b	"I'm Grounder"
	dc.b	cmd_wait_int,	8
	dc.b	cmd_close_window
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	6
	
	wopen_aruru	26,	3,	6,	11
	dc.b	cmd_anime_monster,	1
	dc.b	"but you can call me SAM - "
	dc.b	"'cos I'm like a Surface to"
	dc.b	"Air Missile"
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	6
	
	wopen_monster	26,	2,	6,	12
	dc.b	cmd_anime_monster,	1
	dc.b	"and I'm gonna have you for"
	dc.b	"launch."
	dc.b	cmd_wait_int,	12
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_close_window
	
	;voice	vc_wit
	dc.b	cmd_print_end
	
;------------------------------------------------ デビー;
mes_dav:
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	2
	wopen_monster	26,	2,	4,	10
	dc.b	"A squirt like you has been"
	dc.b	"reuniting too many beans."
	dc.b	cmd_anime_monster,	1
	dc.b	cmd_wait_int,	6
	dc.b	cmd_anime_monster,	2
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	3
	dc.b	cmd_wait_int,	8
	
	wopen_monster	28,	2,	4,	10
	dc.b	cmd_anime_monster,	4
	dc.b	"I reckon I'll have to"
	dc.b	cmd_print_ret
	dc.b	"pioneer some new techniques."
	dc.b	cmd_wait_int,	4
	dc.b	cmd_anime_monster,	5
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	dc.b	cmd_print_end
	
;------------------------------------------------ ココナッツ ;
mes_coc:
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	$80
	wopen_aruru	22,	3,	7,	10
	dc.b	cmd_anime_monster,	2
	dc.b	"I'm Coconuts"
	dc.b	cmd_print_ret
	dc.b	"and I'm Dr. Robotnik's"
	dc.b	"favorite robot"
	dc.b	cmd_wait_int,	3
	dc.b	cmd_anime_monster,	0
	dc.b	cmd_wait_int,	5
	dc.b	cmd_close_window
	dc.b	cmd_anime_monster,	1
	dc.b	cmd_wait_int,	10
	dc.b	cmd_anime_monster,	1
	dc.b	cmd_wait_int,	6
	wopen_aruru	27,	2,	5,	12
	dc.b	cmd_anime_monster,	2
	dc.b	"because I'm going to finish"
	dc.b	"you in a flash."
	dc.b	cmd_wait_int,	6
	dc.b	cmd_anime_monster,	1
	dc.b	cmd_wait_int,	4
	dc.b	cmd_close_window
	;voice	vc_hap
	dc.b	cmd_print_end
	
;------------------------------------------------ スパイク ;
mes_spi:
	dc.b	cmd_wait_int,	4
	dc.b	cmd_anime_monster,	0
	wopen_aruru	22,	2,	6,	10
	dc.b	"C'mon squirt,let's see"
	dc.b	"what you're made of."
	dc.b	cmd_wait_int,	6
	dc.b	cmd_anime_monster,	1
	dc.b	cmd_wait_int,	4
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	6
	dc.b	cmd_anime_monster,	0

	wopen_monster	25,	2,	6,	10
	dc.b	"Forget those rivet-brains"
	dc.b	"you've seen."
	dc.b	cmd_wait_int,	4
	dc.b	cmd_anime_monster,	1
	dc.b	cmd_wait_int,	6
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	4
	dc.b	cmd_anime_monster,	0
	
	wopen_aruru	23,	2,	6,	10
	dc.b	"I'm Spike and I'm gonna"
	dc.b	"stick it to ya!"
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	;voice	vc_zoh
	dc.b	cmd_print_end
	
;------------------------------------------------ サー ;
mes_sir:
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	$85
	dc.b	cmd_anime_monster,	$8a
	dc.b	cmd_anime_monster,	0
	
	wopen_aruru	21,	2,	6,	10
	dc.b	"Milord is troubled"
	dc.b	cmd_print_ret
	dc.b	"by thy success, Sire."
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	4
	
	wopen_monster	22,	2,	6,	10
	dc.b	"But thou art destined "
	dc.b	"to proceed no further."
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	4
	
	wopen_aruru	20,	2,	6,	10
	dc.b	"Prepare to duel Lord"
	dc.b	"Robotnik's champion."
	dc.b	cmd_wait_int,	16
	dc.b	cmd_close_window
	
	;voice	vc_she
	dc.b	cmd_print_end
	
;------------------------------------------------ ドラゴン ;
mes_dra:
	dc.b	cmd_wait_int,	4
	dc.b	cmd_anime_monster,	0
	wopen_monster	20,	2,	7,	10
	dc.b	"Ol' Ffuzzy-Fface got"
	dc.b	"tied in knots, huh?"
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	
	dc.b	cmd_wait_int,	4
	wopen_aruru	28,	2,	5,	10
	dc.b	"I guess that's why the Doc's"
	dc.b	"sending the boys 'round."
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	4
	
	wopen_monster	15,	1,	11,	12
	dc.b	"So long sucker!"
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	
	;voice	vc_min
	dc.b	cmd_print_end
	
;------------------------------------------------ スクラッチ ;
mes_scr:
	dc.b	cmd_wait_int,	2
	dc.b	cmd_anime_monster,	0
	wopen_monster	25,	3,	6,	10
	dc.b	cmd_anime_monster,	1
	dc.b	"You've been scratching"
	dc.b	cmd_print_ret
	dc.b	"around here for too long,"
	dc.b	"worm-bait."
	dc.b	cmd_wait_int,	3
	dc.b	cmd_anime_monster,	2
	dc.b	cmd_wait_int,	7
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	4
	
	wopen_aruru	22,	2,	6,	10
	dc.b	cmd_anime_monster,	3
	dc.b	"Time to cross the road"
	dc.b	"and head home, pal."
	dc.b	cmd_wait_int,	3
	dc.b	cmd_anime_monster,	4
	dc.b	cmd_wait_int,	7
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	4
	
	wopen_monster	23,	2,	6,	10
	dc.b	cmd_anime_monster,	5
	dc.b	"I'm winning this one by"
	dc.b	"fair means or fowl."
	dc.b	cmd_wait_int,	3
	dc.b	cmd_anime_monster,	6
	dc.b	cmd_wait_int,	7
	dc.b	cmd_close_window
	
	;voice	vc_lul
	dc.b	cmd_print_end
	
;------------------------------------------------ ロボトニック ;
mes_rtn:
	dc.b	cmd_wait_int,	1
	dc.b	cmd_anime_monster,	$89
	dc.b	cmd_wait_int,	1
	dc.b	cmd_anime_monster,	$80+4
	dc.b	cmd_wait_int,	35
	wopen_aruru	28,	2,	7,	7
	dc.b	"You dopey duncebots -"
	dc.b	cmd_print_ret
	dc.b	"Can't you do anything right?"
	dc.b	cmd_wait_int,	10
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	6
	
	wopen_monster	22,	3,	8,	6
	dc.b	"Now I'll have to do my"
	dc.b	"own dirty work and"
	dc.b	cmd_print_ret
	dc.b	"blend those beans."
	dc.b	cmd_wait_int,	16
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	6
	
	;voice	vc_sat
	dc.b	cmd_print_end
	
;------------------------------------------------ オープニング ;
mes_opn:
	dc.b	cmd_anime_monster,	$83
	dc.b	cmd_wait_int,	10
	wopen_monster2	27,	3,	6,	6
	dc.b	"Witness my evil dream to"
	dc.b	cmd_print_ret
	dc.b	"rid Mobius of music and fun"
	dc.b	"forever."
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	15
	wopen_monster2	26,	2,	7,	7
	dc.b	"My latest invention, the  "
	dc.b	"mean bean-steaming machine"
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	15
	wopen_monster2	24,	3,	8,	6
	dc.b	"will not only dispose of"
	dc.b	"those fun-loving jolly  "
	dc.b	"beans of Beanville"
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	15
	wopen_monster2	24,	3,	8,	6
	dc.b	"but turn them into robot"
	dc.b	"slaves to serve my evil "
	dc.b	"purposes."
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	15
	wopen_monster2	21,	2,	9,	7
	dc.b	"Robots."
	dc.b	cmd_print_ret
	dc.b	"Bring me those beans."
	dc.b	cmd_wait_int,	12
	dc.b	cmd_close_window
	dc.b	cmd_wait_int,	6
	dc.b	cmd_anime_monster,	$86
	dc.b	cmd_wait_int,	6
	dc.b	cmd_anime_monster,	$87
	dc.b	cmd_wait_int,	3
	dc.b	cmd_anime_monster,	$88
	sound	$6b
	dc.b	cmd_wait_int,	20
	dc.b	cmd_print_end
	even on	

