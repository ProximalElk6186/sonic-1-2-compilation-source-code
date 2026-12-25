;========================
;	タイトル
;========================
	
select_sw	equ	1
input_length	equ	3
menu_num	equ	4
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	include	.\INC\kao.inc
	include	.\INC\graph.inc
	include	.\INC\fix1_sym.inc
	
	public	rank0_init
	public	tbl_monster_sequence
	;public	set_monster_menu
	public	title_init,	staff_init
	public	menu_init,	wait_credit,	wait_credit0,	demofont_init
	public	set_gameover,	gameover_init
	public	put_waku_init
	
	if	select_sw
	public	password_init
	endif
	
	public	put_monster_init,	put_monster_name
	public	ending_init,	set_password
	public	put_lanking_init
	public	set_lanking,	input1_init
	
	extern	check_credit,	set_ramcrc,	bitdev
	extern	put_wait_init,	put_wait_init0,	put_stage
	extern	print_init,print,	tbl_monster_command
	extern	title_scroll_init,	tbl_face_col
	extern	make_act,	make_sact,	act_for,	act_next
	extern	act_next_cancel
	extern	kill_act,	kill_act0,	kill_act1,	pat_set
	extern	chrmove,	setwrt,		setrd
	extern	tbl_palette,	get_number,	get_blockadr
	extern	get_keydat,	get_keydat0,	puyoword
	extern	mapdevr_box,	bitdevr,	mapdevr_box_pri
	extern	clr_scrA,	clr_scrB,	ascii_tbl,	check_fade

	
	include	.\INC\sega.asm
	include	.\INC\staff.asm
	
p_tbl	macro	_0,_1,_2,_3,_4
	dc.b	_0		; chrnum
	dc.b	_1		; change timer
	dc.b	_2		; typenum
	dc.b	_3		; action flg
	dc.l	_4		; table pc
	endm

uti	macro	_0,_1,_2,_3,_4,_5
	dc.l	_0		; table pc
	dc.l	_1		; dx_h
	dc.l	_2		; dy_h
	dc.b	_3		; typenum
	dc.b	_4		; sdy
	dc.w	_5		; px_h
	endm

t_puyo	macro	_0,_1,_2
	dc.l	_0		; table pc
	dc.w	_1		; px_h
	dc.w	_2		; py_h
	endm

face	macro	_0,_1,_2,_3,_4
	dc.l	_0		; cg address
	dc.l	_1		; win map
	dc.l	_2		; lose map
	dc.w	_3		; VRAM address
	dc.w	_4		; map top address
	endm

ebeen	macro	_0,_1,_2
	dc.w	_0		; px_h
	dc.w	_1		; py_h
	dc.l	_2		; table_pc
	endm
;-------------------------------
;	メニューの初期化
;-------------------------------
menu_init:
	move.b	#2,d0
	move.b	#0,d1
	move.b	#2,d2
	lea	tbl_palette,a2
	adda.l	#32*59,a2
	jsr	fade_step
	
	lea	menu,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	jsr	put_mode_init	;@@@	jsr	put_mode
	move.b	#10000000b,chrstatus(a1)	; cursol puyo!
	move.b	#64,chrnum(a1)
	move.b	#62,typenum(a1)
	move.w	#$0c0,px_h(a1)
	move.w	#128+8*10,py_h(a1)
	move.b	menupos,count_0+1(a1)
	move.w	#0,count_2(a1)			; birink counter 0..23
	move.l	#ptbl_menu,table_pc(a1)
	bra	croud_init
;----------------------------------------
;	モード選択カーソルの表示
;----------------------------------------
	public	put_mode_init
put_mode_init:
	moveq	#12,d0
	jmp	vdpcom
put_mode:
	move.w	count_0(a0),d0
	addi.w	#12,d0
	jmp	vdpcom
;---------------------------
	public	put_mode2_init
put_mode2_init:
	moveq	#16,d0
	jmp	vdpcom
put_mode2:
	move.w	count_0(a0),d0
	andi.w	#1,d0
	addi.w	#16,d0
	jmp	vdpcom
	
;-------------------------------
;	メニューのＡＣＴ
;-------------------------------
menu:
	move.w	#256,d4
;	move.w	#ptn_a+256*25+2*17,d5
	move.w	#ptn_a+(22*128+14)*2,d5
	move.w	#10000101b*$100,d6
	move.w	#10*64,count_1(a0)	; wait
	;jsr	put_wait_init0
	bsr	put_mode
	jsr	act_next

	jsr	brink_mfont
	bsr	?set_loc
	jsr	pat_set
	
	jsr	get_keydat0
	move.b	d0,d1
	andi.b	#11110000b,d0
	bne	nt_menu
	btst	#_up,d1
	bne	?up
	btst	#_down,d1
	bne	?down
	rts
?up:
	tst.w	count_0(a0)
	beq	?nt1
	subi.w	#1,count_0(a0)
	bra	?nt
?down:
	cmpi.w	#menu_num-1,count_0(a0)
	bcc	?nt1
	addi.w	#1,count_0(a0)
	;bra	?nt
?nt:
	move.b	#_piko,d0
	bsr	sout
?nt1:
	bra	put_mode
	
?set_loc:
	move.w	count_0(a0),d0
	mulu	#8*03,d0
	addi.w	#128+8*10,d0
	move.w	d0,py_h(a0)
	rts
	
nt_menu:

	bsr	check_keyid
	bcc	nt_menu0
	
	jsr	brink_mfont
	move.b	#_tomei0,d0
	jmp	sout
	
nt_menu0:
	jsr	brink_mfont
	move.b	count_0+1(a0),menupos
	move.b	#_piro,d0
	bsr	sout
	clr.w	count_1(a0)
	jsr	act_next		; kill put_wait act
	
	jsr	brink_mfont
	move.w	#16,count_1(a0)
	jsr	act_next
	
	jsr	brink_mfont
	move.w	count_1(a0),d0
	ror.b	#2,d0
	andi.b	#10000000b,d0
	move.b	d0,chrstatus(a0)
	subq.w	#1,count_1(a0)
	beq	?nt
	rts
?nt:
	move.w	count_0(a0),d0
	move.b	?tbl(pc,d0.w),d1
	move.b	d1,gamemode
	move.b	d1,drvcmf
	;beq	select_level
	beq	pass_check		; password check
	cmpi.b	#3,d1
	beq	?nt0			; option
	
	clr.b	player_flg
?nt0:
	clr.b	drvstp
	jmp	kill_act
?tbl:
	dc.b	0,	1,	2,	3,	4


ptbl_menu:
	dc.w	62+4*$100
	dc.w	63+4*$100
	dc.w	62+4*$100
	dc.w	64+4*$100
	dc.w	62+8*$100
	dc.w	63+4*$100
	dc.w	62+4*$100
	dc.w	64+4*$100
	dc.w	62+60*$100


	dc.w	62+4*$100
	dc.w	63+4*$100
	dc.w	62+4*$100
	dc.w	64+4*$100
	dc.w	62+8*$100
	dc.w	63+4*$100
	dc.w	62+4*$100
	dc.w	64+4*$100
	dc.w	62+60*$100

	dc.w	62+4*$100
	dc.w	65+2*$100
	dc.w	62+4*$100
	dc.w	65+2*$100

	dc.w	62+80*$100
	dc.w	63+4*$100
	dc.w	62+4*$100
	dc.w	64+4*$100
	dc.w	62+8*$100
	dc.w	63+4*$100
	dc.w	62+4*$100
	dc.w	64+4*$100
	dc.w	62+60*$100

	dc.w	62+4*$100
	dc.w	65+2*$100

	dc.w	62+80*$100
	dc.w	63+4*$100
	dc.w	62+4*$100
	dc.w	64+4*$100
	dc.w	62+8*$100
	dc.w	63+4*$100
	dc.w	62+4*$100
	dc.w	64+4*$100
	dc.w	62+60*$100
	
	dc.w	$ff00
	dc.l	ptbl_menu
	

;------------------------------------------
brink_mfont:
	rts

	move.w	count_2(a0),d0
	jsr	get_rain_color
	move.w	d0,count_2(a0)

	lea	palbuf+03*32,a2
	move.w	d1,$0d*2(a2)		; no.0e
	move.w	d1,$0e*2(a2)		; no.0d
	moveq	#03,d0			; cp3
	jmp	restore
;-------------------------------------
;	虹色のカラーチェンジ
;	entry	d0 color index 0..20
;	exit	d0 +1 color index
;		d1 rain color
;-------------------------------------
	public	get_rain_color
get_rain_color:
	addq	#1,d0
	cmpi.w	#21,d0
	bmi.b	?nt
	moveq	#0,d0
?nt
	move.w	d0,d1
	add.w	d1,d1
	move.w	rain_color(pc,d1.w),d1			
	rts

rain_color:

 dc.w	$ee0,$ce2,$ae4,$8e6,$6e8,$4ea,$2ec,$0ee
 dc.w	$2ce,$4ae,$68e,$86e,$a4e,$c2e,$e0e,$e2c
 dc.w	$e4a,$e68,$e86,$ea4,$ec2,-1


;--------------------------------------------

	
;------------------------------------------------------------------------
;	パッドなしで２人プレイモードを選択しようとしていないか調べる
;	output)	cy <- 0 : おとがめなし
;		      1 : 問題あり
;------------------------------------------------------------------------
check_keyid:
	cmpi.w	#1,count_0(a0)
	bne	nt_check_keyid
	
	bsr	get_keyid
	tst.b	d0
	beq	nt_check_keyid
	
	stc
	rts
	
nt_check_keyid:
	clc
	rts
	
;-----------------------------------------
;	パッドの接続状況を調べる
;	output)	d0.b <- 0 : 問題なし
;-----------------------------------------
get_keyid:
	di
	z80stop
	bsr	get_keyid0
	z80start
	ei
	rts
	
get_keyid0:
	lea	port_d1,a1		; a1 <- port address#1
	bsr	get_keyid1
	
	lea	port_d2,a1		; a1 <- port address#2
	push	d0
	bsr	get_keyid1
	pop	d1
	
	or.b	d1,d0
	rts
	
get_keyid1:
	move.b	#00000000b,(a1)		; set TH = 0
	nop
	nop
	move.b	(a1),d0
	andi.b	#00001111b,d0
	
	move.b	#01000000b,(a1)		; set TH = 1
	nop
	nop
	move.b	(a1),d1
	lsl.b	#4,d1
	andi.b	#11110000b,d1
	or.b	d1,d0
	
;------------------------------------------------ ;
	moveq	#0,d1
	move.w	#4-1,d2
?lp:
	lsl.b	#1,d1
	
	push	d0
	andi.b	#11000000b,d0
	beq	?nt
	ori.b	#00000001b,d1
?nt:
	pop	d0
	lsl.b	#2,d0
	dbra	d2,?lp
	
	move.b	#$00,d0
	cmpi.b	#00001101b,d1
	beq	nt_get_keyid
	move.b	#$ff,d0
	
nt_get_keyid:
	rts
	
;----------------------------------
;	雲のスクロールＡＣＴ
;----------------------------------
croud_init:
	lea	?act,a1
	jmp	make_sact
?act:
	addq.w	#1,count_0(a0)
	move.w	count_0(a0),d1
	lea	line_h+2,a1
	lea	croud_tbl_,a2
loop:	set	*
	move.w	(a2)+,d0
	bmi.b	?nt
?lp:
	move.w	d1,(a1)+
	addq.w	#2,a1
	dbra	d0,?lp
	asr.w	#1,d1
	bra.b	loop
?nt
	rts

kill_croud:
	push	d0-d7/a0-a6

	move.w	#16*8,d0
	moveq	#0,d1
	lea	line_h+2,a2
lp:	set	*
	move.w	d1,(a2)+
	addq.w	#2,a2
	dbra	d0,lp
	move.l	ctrl_adr,a1
	jsr	kill_act1
	pop	d0-d7/a0-a6
	rts


croud_tbl_:
	dc.w	05*8,03*8,03*8,04*8,-1
	











	
;--------------------------------
;	レベル選択ＡＣＴ
;--------------------------------
;select_level:
;-----------------------------------
;	パスワードＣＨＥＣＫ　ＡＣＴ
;-----------------------------------
	.global	pass_check
pass_check:
	move.b	#10000000b,chrstatus(a0)	; sprite on
	move.w	#128+8*52,px_h(a0)		; position の初期値
	move.w	#128+8*11,py_h(a0)
	move.b	#1,monster

	move.w	#8*40/8,count_0(a0)
	jsr	act_next
	
	move.w	#8*23-1,d0			; menu のラインスクロール
	lea	line_h+8*2*4,a1
?lp:
	subq.w	#8,(a1)+
	addq.w	#2,a1
	dbra	d0,?lp
	subq.w	#8,px_h(a0)
	
	subq.w	#1,count_0(a0)
	beq	?nt
	rts
?nt:
lp_select_level:
	jsr	act_next
	jsr	pat_set			; ぷよのパターンチェンジ
	jsr	get_keydat0
	andi.b	#11110000b,d0
	bne	nt_select_level
	
	jsr	get_keydat0
	btst	#_up,d0
	bne	?up
	btst	#_down,d0
	bne	?down
	rts
?up:
	tst.w	count_0(a0)
	beq	?nt0
	move.w	#0,count_0(a0)
	move.w	#128+8*11,py_h(a0)
	bra	?nt
?down:
	tst.w	count_0(a0)
	bne	?nt0
	move.w	#1,count_0(a0)
	move.w	#128+8*14,py_h(a0)
?nt:
	jsr	put_mode2


	move.b	#_piko,d0	 	; 選択音
	bsr	sout
;	clr.b	count_2(a0)
	bra	lp_select_level
?nt0:
	rts
	
nt_select_level:
	move.b	#_piro,d0		; 決定音
	bsr	sout
	clr.w	count_1(a0)
	jsr	act_next		; kill put_wait act
	
	move.w	#16,count_1(a0)
	jsr	act_next
	
	move.w	count_1(a0),d0
	ror.b	#2,d0
	andi.b	#10000000b,d0
	move.b	d0,chrstatus(a0)
	subq.w	#1,count_1(a0)
	beq	?nt
	rts
?nt:
;	move.b	count_0+1(a0),level_scenario
	move.b	#1,level_scenario
	move.b	dipsw_rank,difficulty
	move.b	#3,stage		; stage 0
	bsr	rank0_init
	bsr	init_monsterflg
	
	move.w	count_0(a0),d0
	lsl.w	#2,d0
	move.b	#0,gamemode
	move.b	d0,drvcmf
;	bne.s	?nt2
;	move.w	#$FFFF,pass_word	; start then init password
?nt2:
	clr.b	drvstp
	jsr	act_next
	rts
	
init_monsterflg:			; 0 clr
	lea	monsterflg,a2
	move.w	#4-1,d0
	moveq.l	#0,d1
?lp:
	move.l	d1,(a2)+
	dbra	d0,?lp
	rts
	
;-------------------------------
;	吹きだしのＡＣＴ
;-------------------------------
fukidashi_init:
	lea	fukidashi,a1
	jsr	make_sact
	bcs	?nt
	move.l	a0,table_sv(a1)
	move.b	#6,chrnum(a1)
	move.b	#4,typenum(a1)
	move.w	#128+8*4,px_h(a1)
?nt:
	rts
	
fukidashi:
	movea.l	table_sv(a0),a1
	tst.w	count_0(a1)
	beq	?nt
	
	move.b	#00000000b,chrstatus(a0)
	rts
?nt:
	move.b	#10000000b,chrstatus(a0)
	move.b	angle(a0),d0
	ori.b	#10000000b,d0
	move.w	#4*$100,d1
	jsr	sin
	swap	d2
	addi.w	#128+8*19,d2
	move.w	d2,py_h(a0)
	addq.b	#6,angle(a0)
	rts
	
;------------------------------------------
;	名前入力(小)ＡＣＴ初期化
;	input)	d0.w <- order(0..4)
;------------------------------------------
input1_init:
	lea	input1,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.b	#00000011b,chrstatus+1(a0)
	move.w	d0,px_h(a1)			; order
	move.b	player(a0),player(a1)
	move.w	#30*64,count_1(a1)
	
	push	d0/a0
	movea.l	a1,a0
	move.w	#128,d4
	
	clr.w	d0
	move.b	player_flg,d0
	lsl.b	#1,d0
	or.b	player(a0),d0
	lsl.w	#2,d0
	move.w	?tbl+0(pc,d0.w),d5
	move.w	?tbl+2(pc,d0.w),d6
?nt0:
	;jsr	put_wait_init
	pop	d0/a0
	rts
?tbl:
	dc.w	ptn_a+128*24+2*5
	dc.w	10000101b*$100
	
	dc.w	ptn_a+128*24+2*29
	dc.w	10100101b*$100
	
	dc.w	ptn_a+128*24+2*29
	dc.w	10000101b*$100
	
	dc.w	ptn_a+128*24+2*5
	dc.w	10100101b*$100
	
;---------------------------------
;	名前入力(小)ＡＣＴ
;---------------------------------
input1:
	bsr	get_blockadr
	move.w	d0,d5
	addi.w	#128*12+2*3,d5
	lea	mes_input10,a1
	bsr	print_lankchr1
	
	move.b	px_h+1(a0),d0
	addi.b	#32+1,d0
	bsr	put_lankchr1
	
	bsr	get_blockadr
	move.w	d0,d5
	addi.w	#128*14+2*1,d5
	lea	mes_input11,a1
	bsr	print_lankchr1
	
	move.b	#_lank_in,d0
	bsr	sout
	jsr	act_next
	
	move.w	#5-1,d0
?lp:
	move.b	#1,dx_h(a0,d0.w)		; 'a'
	dbra	d0,?lp
	
;------------------------------------------------ 入力開始 ;
lp_input1:
	jsr	act_next
	
	clr.b	d0
	bsr	put_input1
	addq.b	#1,count_0(a0)
	
	;tst.w	count_1(a0)
	;beq	nt_input1_trig0
	;subq.w	#1,count_1(a0)
	
	bsr	get_keydat
	btst	#_left,d0
	bne	nt_input1_trig1
	andi.b	#01110000b,d0
	bne	nt_input1_trig0
	
	btst	#_down,d1
	bne	?right
	btst	#_up,d1
	bne	?left
	rts
?right:
	move.w	py_h(a0),d0
	addq.b	#1,dx_h(a0,d0.w)
	cmpi.b	#27,dx_h(a0,d0.w)
	bcs	?nt
	move.b	#0,dx_h(a0,d0.w)
	bra	?nt
?left:
	move.w	py_h(a0),d0
	subq.b	#1,dx_h(a0,d0.w)
	bpl	?nt
	move.b	#26,dx_h(a0,d0.w)
?nt:
	clr.b	count_0(a0)
	move.b	#_piko,d0
	bra	sout
	
;------------------------------------------------ Ａボタン ;
nt_input1_trig0:
	addq.w	#1,py_h(a0)
	
	move.b	#_piro,d0
	bsr	sout
	cmpi.w	#input_length,py_h(a0)
	bcc	nt_input1
	rts
	
;------------------------------------------------ Ｂボタン ;
nt_input1_trig1:
	tst.w	py_h(a0)
	bne	?nt
	rts
?nt:
	subq.w	#1,py_h(a0)
	
	move.b	#_piko,d0
	bra	sout
	
;------------------------------------------------ 入力終了 ;
nt_input1:
	move.w	px_h(a0),d0			; d0.w <- order
	bsr	get_lankadr			; a1 <- lank data address
	movea.l	table_sv(a0),a2
?lp:
	move.l	6(a1),d1
	cmp.l	score(a2),d1
	beq	?nt
	
	adda.l	#16,a1
	addq.w	#1,px_h(a0)
	cmpi.w	#5,px_h(a0)
	bcs	?lp
	bra	nt_input2
?nt:
	bsr	set_input
	
nt_input2:
	clr.w	count_1(a0)		; kill put_wait act
	move.w	#32,d0
	jsr	act_for
	move.b	count_act+1(a0),d0
	bsr	put_input1
	jsr	act_next
	
	movea.l	table_sv(a0),a1
	bclr	#1,chrstatus+1(a1)
	jmp	kill_act
	
mes_input10
	dc.b	('r'-'a')+1
	dc.b	('a'-'a')+1
	dc.b	('n'-'a')+1
	dc.b	('k'-'a')+1
	dc.b	0
	dc.b	$ff
	
mes_input11:
	dc.b	('y'-'a')+1
	dc.b	('o'-'a')+1
	dc.b	('u'-'a')+1
	dc.b	('r'-'a')+1
	dc.b	0
	dc.b	('n'-'a')+1
	dc.b	('a'-'a')+1
	dc.b	('m'-'a')+1
	dc.b	('e'-'a')+1
	dc.b	('z'+1-'a')+1		; question mark
	dc.b	$ff
	
;------------------------------------
;	入力中の文字列を表示
;	input)	d0.b <- mode
;------------------------------------
put_input1:
	movem.l	d0,-(sp)
	bsr	get_blockadr
	move.w	d0,d5
	addi.w	#128*17+2*4,d5
	movem.l	(sp)+,d2
	
	clr.w	d1
?lp:
	move.b	dx_h(a0,d1.w),d0
	bsr	?sub
	
	btst	#0,d2
	beq	?nt1
	clr.b	d0
?nt1:
	movem.l	d1-d2,-(sp)
	bsr	put_lankchr1
	movem.l	(sp)+,d1-d2
	
	subi.w	#128-2,d5
	addq.w	#1,d1
	cmpi.w	#input_length,d1
	bcs	?lp
	rts
?sub:
	cmp.w	py_h(a0),d1
	bcc	?nt
	rts
?nt:
	beq	?nt0
	move.b	#28,d0
	rts
?nt0:
	move.b	count_0(a0),d3
	lsr.b	#3,d3
	andi.b	#00000001b,d3
	eori.b	#00000001b,d3
	neg.b	d3
	and.b	d3,d0
	rts
	
;-------------------------------------------------
;	ランキング画面に１行表示
;	input)	a1 <- message data address
;		d5.w <- v-ram address
;-------------------------------------------------
print_lankchr1:
	move.b	(a1)+,d0
	bmi	?nt
	
	movem.l	d5,-(sp)
	bsr	put_lankchr1
	movem.l	(sp)+,d5
	addq.w	#2,d5
	bra	print_lankchr1
?nt:
	rts
	
;-----------------------------------------------
;	ランキング画面に１文字表示
;	input)	d0.b <- charactor number
;		d5.w <- v-ram address
;	modifies)	d0,d1,d5,d7
;-----------------------------------------------
put_lankchr1:
	move.w	#$c500,d1
	move.w	d1,d2
	
	tst.b	d0
	beq	?nt
	addi.b	#64-1,d0
	cmpi.b	#64-1+32,d0
	bcs	?nt
	subi.b	#32+9,d0
?nt:
	lsl.b	#1,d0
	move.b	d0,d1
	move.b	d0,d2
	addq.b	#1,d2
	
	cmpi.b	#91*2,d1
	bne	?nt0
	
	move.b	d1,d2
	clr.b	d1
	move.b	intcnt_v+1,d0
	lsr.b	#3,d0
	andi.b	#00000001b,d0
	or.b	d0,d2
?nt0:
	di
	jsr	setwrt
	addi.w	#128,d5
	move.w	d1,vdp_data
	jsr	setwrt
	move.w	d2,vdp_data
	ei
	rts
	
;------------------------------------------
;	名前入力(大)ＡＣＴ初期化
;	input)	d0.w <- order(0..4)
;------------------------------------------
input0_init:
	lea	input0,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.b	#$ff,chrstatus+1(a0)
	move.w	d0,px_h(a1)			; order
	move.w	#30*64,count_1(a1)
	
	movem.l	a0,-(sp)
	movea.l	a1,a0
	move.w	#256,d4
	move.w	#ptn_a+256*8+2*6,d5
	move.w	#11000101b*$100,d6
	;jsr	put_wait_init
	movem.l	(sp)+,a0
	rts
	
;---------------------------------
;	名前入力(大)ＡＣＴ
;---------------------------------
input0:
	move.b	#$ff,chrstatus+1(a0)
	bsr	input_puyo_init
	
	move.w	#5-1,d0
?lp:
	move.b	#1,dx_h(a0,d0.w)		; 'a'
	dbra	d0,?lp
	
;------------------------------------------------ 入力開始 ;
lp_input0:
	move.l	#ptbl_set_input,table_pc(a0)
	jsr	act_next
	
	jsr	pat_set
	bcs	?nt
	bra	put_input
?nt:
	jsr	act_next
	
	addq.b	#1,count_0(a0)
	
	;tst.w	count_1(a0)
	;beq	nt_input0_trig0
	;subq.w	#1,count_1(a0)
	
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	
	btst	#_left,d0
	bne	nt_input0_trig1
	andi.b	#01110000b,d0
	bne	nt_input0_trig0
	
	move.b	keydt1,d0
	or.b	keydt1_b,d0
	btst	#_down,d0
	bne	?right
	btst	#_up,d0
	bne	?left
	
	move.b	count_0(a0),d0
	lsl.b	#1,d0
	andi.b	#00100000b,d0
	ori.b	#10000000b,d0
	move.b	d0,typenum(a0)
	bra	put_input
	
?right:
	move.w	py_h(a0),d0
	addq.b	#1,dx_h(a0,d0.w)
	cmpi.b	#28,dx_h(a0,d0.w)
	bcs	?nt0
	move.b	#0,dx_h(a0,d0.w)
	bra	?nt0
?left:
	move.w	py_h(a0),d0
	subq.b	#1,dx_h(a0,d0.w)
	bpl	?nt0
	move.b	#28,dx_h(a0,d0.w)
?nt0:
	clr.b	count_0(a0)
	move.b	#_piko,d0
	bra	sout
	
;------------------------------------------------ Ａボタン ;
nt_input0_trig0:
	move.b	#$80,typenum(a0)
	bsr	put_input
	
	addq.w	#1,py_h(a0)
	
	move.b	#_piro,d0
	bsr	sout
	cmpi.w	#input_length,py_h(a0)
	bcc	nt_input0
	bra	lp_input0
	
;------------------------------------------------ Ｂボタン ;
nt_input0_trig1:
	tst.w	py_h(a0)
	bne	?nt
	rts
?nt:
	move.l	#ptbl_reset_input,table_pc(a0)
	jsr	act_next
	
	jsr	pat_set
	bcs	?nt0
	bra	put_input
?nt0:
	subq.w	#1,py_h(a0)
	
	move.b	#_piko,d0
	bsr	sout
	bra	lp_input0
	
;------------------------------------------------ 入力終了 ;
nt_input0:
	move.w	px_h(a0),d0			; d0.w <- order
	bsr	get_lankadr			; a1 <- lank data address
	bsr	set_input
	clr.b	chrstatus+1(a0)			; kill puyo act
	clr.w	count_1(a0)			; kill put_wait act
	
	move.w	#32,d0
	jsr	act_for
	jsr	act_next
	
	movea.l	table_sv(a0),a1
	clr.b	chrstatus+1(a1)
	jmp	kill_act
	
ptbl_set_input:
	dc.w	$00+00+00*$100
	dc.w	$00+31+03*$100
	dc.w	$80+32+03*$100
	dc.w	$80+00+02*$100
	dc.w	$fe00
	
ptbl_reset_input:
	dc.w	$80+00+00*$100
	dc.w	$80+32+03*$100
	dc.w	$00+31+03*$100
	dc.w	$00+00+00*$100
	dc.w	$fe00
	
;----------------------------------------
;	文字の変化する様子を表示
;----------------------------------------
put_input:
	move.w	px_h(a0),d0
	bsr	get_lankadr
	;subi.w	#128*28,d5
	move.w	py_h(a0),d0
	lsl.w	#2,d0
	add.w	d0,d5
	
	move.w	py_h(a0),d1
	move.b	dx_h(a0,d1.w),d0
	
	move.b	typenum(a0),d1
	bmi	?nt
	
	move.b	d1,d0
	bra	put_lankchr
?nt:
	andi.b	#01111111b,d1
	add.b	d1,d0
	bra	put_lankchr
	
;---------------------------------------------
;	入力した名前を登録する
;	input)	lanknum <- game mode(0 or 1)
;---------------------------------------------
set_input:
	clr.w	d0
?lp:
	move.b	dx_h(a0,d0.w),(a1)+
	addq.w	#1,d0
	cmpi.w	#input_length,d0
	bcs	?lp
	move.b	#$ff,(a1)
	jmp	set_ramcrc
	
;-----------------------------------------------------
;	ランキングチェック
;	input)	a0 <- game act work address
;			lanknum.b <- game mode (0 or 1)
;	output)	cy <- 1 : lanking in
;		d0.w <- order
;-----------------------------------------------------
set_lanking:
	cmpi.b	#4,lanknum+0
	bcs	?nt
	clc
	rts
?nt:
	clr.w	d0
	bsr	get_lankadr		; a1 <- lanking data address
	movea.l	a1,a2
	clr.w	d0
	
lp_set_lanking:
	move.l	6(a1),d1
	cmp.l	score(a0),d1
	bcs	nt_set_lanking
	adda.l	#16,a1
	addq.w	#1,d0
	cmpi.w	#5,d0
	bcs	lp_set_lanking
	clc
	rts
	
;------------------------------------------------ lank in ;
nt_set_lanking:
	movem.l	d0/a1,-(sp)
	move.w	#4-1,d1
	sub.w	d0,d1
	bcs	?nt
	
	movea.l	a2,a1
	adda.l	#16*4,a1
	adda.l	#16*5,a2
?lp:
	move.w	#16/2-1,d0
?lp0:
	move.w	-(a1),-(a2)
	dbra	d0,?lp0
	dbra	d1,?lp
?nt:
	movem.l	(sp)+,d0/a1
	
	move.b	#$ff,0(a1)
	move.l	score(a0),6(a1)
	move.w	puyonum(a0),10(a1)
	stc
	rts
	
;-------------------------------
;	名前入力用のぷよ
;-------------------------------
input_puyo_init:
	move.w	px_h(a0),d0			; d0.w <- order
	bsr	get_lankadr			; d4.w <- location_y
	move.w	#1,d0
	move.w	#128+8*9,d1
?lp:
	lea	?act,a1
	jsr	make_sact
	bcs	?nt
	
	move.b	#3,chrnum(a1)
	move.l	#?ptbl,table_pc(a1)
	move.l	a0,table_sv(a1)
	move.w	d0,scx(a1)
	move.w	d1,px_h(a1)
	move.w	d4,py_h(a1)
?nt:
	addi.w	#16,d1
	addq.w	#1,d0
	cmpi.w	#input_length,d0
	bcs	?lp
	rts
	
?act:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	bne	?nt1
	jmp	kill_act
?nt1:
	move.b	#10000000b,chrstatus(a0)
	move.w	py_h(a1),d0			; d0.w <- edit bun
	cmp.w	scx(a0),d0
	bcs	?nt0
	move.b	#00000000b,chrstatus(a0)
?nt0:
	jmp	pat_set
	
?ptbl:
	dc.w	0+$f0*$100
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	3+2*$100
	dc.w	0+0*$100
	dc.w	2+1*$100
	dc.w	0+0*$100
	dc.w	3+2*$100
	dc.w	$ff00
	dc.l	?ptbl
	
;-----------------------------------------
;	ランキング表示ＡＣＴ初期化
;-----------------------------------------
put_lanking_init:
	jsr	clear_scroll
	lea	put_lanking,a1
	jmp	make_sact
	
;-----------------------------------------
;	ランキング画面の名前を表示
;-----------------------------------------
put_lank_name:
	move.w	#5-1,d0
?lp:
	movem.l	d0,-(sp)
	bsr	get_lankadr
	move.b	0(a1),px_h(a0,d0.w)
	bpl	?nt
	move.b	#$ff,px_h+5(a0)
?nt:
	bsr	print_lankchr
	movem.l	(sp)+,d0
	dbra	d0,?lp
	rts
	
;-----------------------------------------
;	ランキング画面の得点を表示
;-----------------------------------------
put_lank_score:
	move.w	#5-1,d0
?lp:
	movem.l	d0,-(sp)
	bsr	get_lankadr
	move.l	6(a1),d2
	jsr	get_number
	addi.w	#2*10,d5
	
	move.w	#8-1,d3
	lea	number,a1
	bsr	put_lank_number
	movem.l	(sp)+,d0
	dbra	d0,?lp
	rts
	
;-----------------------------------------------
;	ランキング画面のブロック数を表示
;-----------------------------------------------
put_lank_block:
	move.w	#5-1,d0
?lp:
	movem.l	d0,-(sp)
	bsr	get_lankadr
	clr.l	d2
	move.w	10(a1),d2
	jsr	get_number
	addi.w	#2*24,d5
	
	move.w	#5-1,d3
	lea	number+3,a1
	bsr	put_lank_number
	movem.l	(sp)+,d0
	dbra	d0,?lp
	rts
	
;---------------------------------------------
;	ランキング画面に数値を表示
;	input)	a1 <- number data address
;		d3.w <- length
;---------------------------------------------
put_lank_number:
	clr.b	d1
	di
?lp:
	move.w	#$a500,d0
	move.b	(a1)+,d0
	beq	?nt
	move.b	#1,d1
?nt:
	add.b	d1,d0
	lsl.b	#1,d0
	jsr	setwrt
	addi.w	#256,d5
	move.w	d0,vdp_data
	addq.b	#1,d0
	jsr	setwrt
	subi.w	#256-2,d5
	move.w	d0,vdp_data
	dbra	d3,?lp
	ei
	rts
	
;------------------------------------------------
;	ランキングデータのアドレスを求める
;	input)	d0.w <- order(0..4)
;	output)	a1 <- lanking data address
;		d4.w <- position_y
;		d5.w <- v-ram address
;------------------------------------------------
get_lankadr:
	movem.l	d1-d2,-(sp)
	lea	record,a1
	move.w	d0,d1
	lsl.w	#4,d1
	clr.w	d2
	move.b	lanknum+0,d2		; d2.b <- 0 or 1
	mulu	#16*5,d2
	add.w	d1,d2
	adda.l	d2,a1
	
	move.w	d0,d5
	mulu	#256*3,d5
	addi.w	#ptn_a+256*10+2*6,d5
	
	move.w	d0,d4
	mulu	#24,d4
	addi.w	#128+8*11,d4
	movem.l	(sp)+,d1-d2
	rts
	
;-----------------------------------
;	ランキング表示ＡＣＴ
;-----------------------------------
put_lanking:
	move.w	#8*40,d1
	move.w	#8*40-4,count_0(a0)
	bsr	set_lank_scroll
	
	bsr	print_lankchr0
	bsr	put_lank_name
	bsr	put_lank_score
	bsr	put_lank_block
	jsr	act_next
	
	move.w	count_0(a0),d1
	bsr	set_lank_scroll
	subq.w	#4,count_0(a0)
	bcs	put_lanking1
	
	tst.b	px_h+5(a0)
	bne	?nt
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	andi.b	#11110000b,d0
	beq	?nt
	tst.b	count_2(a0)
	bne	?nt


	clr.b	drvstp
	move.b	#$ff,count_2(a0)
?nt:
	rts
	
;------------------------------------------------ name entry act init ;
put_lanking1:
	move.b	#_ojama1l,d0
	jsr	sout
;	jsr	act_next
;	move.b	#_ojama1r,d0
;	jsr	sout

	tst.b	drvstp
	beq	?nt0
	
	move.w	#5-1,d0
?lp:
	push	d0
	tst.b	px_h(a0,d0.w)
	bpl	?nt
	bsr	input0_init
?nt:
	pop	d0
	dbra	d0,?lp
?nt0:
	move.w	#64*4,d0
	jsr	act_for
	jsr	act_next_cancel
	
	tst.b	chrstatus+1(a0)
	beq	put_lanking0
	rts
	
;------------------------------------------------ ;
put_lanking0:
	tst.b	lanknum+1
	beq	nt_put_lanking
	
	addq.b	#1,lanknum
	cmpi.b	#2,lanknum
	beq	nt_put_lanking
?nt:
	move.w	#8*40,d1
	move.w	d1,count_0(a0)
	jsr	act_next
	
	move.w	count_0(a0),d1
	subi.w	#8*40,d1
	bsr	set_lank_scroll
	subq.w	#4,count_0(a0)
	beq	?nt0
	rts
?nt0:
	jsr	act_next
	bra	put_lanking
	
nt_put_lanking:
	tst.b	count_2(a0)
	bne	?nt
	clr.b	drvstp
?nt:
	jmp	kill_act
	
;-----------------------------------------------
;	ランキング表示のスクロール値設定
;	input)	d1.w <- scroll value
;-----------------------------------------------
set_lank_scroll:
	lea	line_h+8*10*4,a1
	move.w	#8*14-1,d0
	
?lp:
	move.w	d1,(a1)+
	move.w	#0,(a1)+
	dbra	d0,?lp
	rts
	
;-----------------------------------------------------
;	ランキング表示のゲームモードメッセージ
;-----------------------------------------------------
	public	mes_lanknum
mes_lanknum:
	dc.l	?ms0,	?ms1
?ms0:
	dc.b	's'-'a'+1
	dc.b	'c'-'a'+1
	dc.b	'e'-'a'+1
	dc.b	'n'-'a'+1
	dc.b	'a'-'a'+1
	dc.b	'r'-'a'+1
	dc.b	'i'-'a'+1
	dc.b	'o'-'a'+1
	dc.b	0
	dc.b	'm'-'a'+1
	dc.b	'o'-'a'+1
	dc.b	'd'-'a'+1
	dc.b	'e'-'a'+1
	dc.b	$ff
?ms1:
	dc.b	'e'-'a'+1
	dc.b	'x'-'a'+1
	dc.b	'e'-'a'+1
	dc.b	'r'-'a'+1
	dc.b	'c'-'a'+1
	dc.b	'i'-'a'+1
	dc.b	's'-'a'+1
	dc.b	'e'-'a'+1
	dc.b	0
	dc.b	'm'-'a'+1
	dc.b	'o'-'a'+1
	dc.b	'd'-'a'+1
	dc.b	'e'-'a'+1
	dc.b	$ff


;-------------------------------------------------
;	ランキング画面に１行表示
;	input)	a1 <- message data address
;		d5.w <- v-ram address
;-------------------------------------------------
print_lankchr:
	move.b	(a1)+,d0
	bmi	?nt
	
	movem.l	d5,-(sp)
	bsr	put_lankchr
	movem.l	(sp)+,d5
	addq.w	#4,d5
	bra	print_lankchr
?nt:
	rts
	
print_lankchr0:				; モード名称表示専用
	moveq	#0,d0
	move.b	lanknum,d0
	lea	mes_lanknum,a2
	lsl.w	#2,d0
	movea.l	(a2,d0.w),a1

;	move.w	#ptn_a+256*25+2*12,d5
	move.w	#ptn_a+256*25+2*07,d5


?lp
	move.b	(a1)+,d0
	bmi.b	?nt
	
	movem.l	d5,-(sp)
	bsr	put_lankchr0
	movem.l	(sp)+,d5
	addq.w	#4,d5
	bra.b	?lp
?nt:
	rts
	
;-----------------------------------------------
;	ランキング画面に１文字表示
;	input)	d0.b <- charactor number
;		d5.w <- v-ram address
;	modifies)	d0,d1,d5,d7
;-----------------------------------------------
put_lankchr0:
	move.w	#$a400,d1
	bra	nt_put_lankchr
	
put_lankchr:
	move.w	#$c400,d1
	
nt_put_lankchr:
	push	d1
	move.b	d0,d1
	andi.b	#00001111b,d0
	lsl.b	#1,d0
	andi.b	#00110000b,d1
	lsl.w	#2,d1
	or.b	d1,d0
	pop	d1
	move.b	d0,d1
	
	di
	jsr	setwrt
	addi.w	#256,d5
	
	move.w	d1,vdp_data
	addq.w	#1,d1
	move.w	d1,vdp_data
	addi.w	#32-1,d1
	
	jsr	setwrt
	move.w	d1,vdp_data
	addq.w	#1,d1
	move.w	d1,vdp_data
	ei
	rts

;-------------------------------------------
;	スタッフロールＡＣＴの初期化
;-------------------------------------------
staff_init:
	lea	staff_flg,a1
	move.w	#8-1,d0
?lp:
	clr.b	(a1)+
	dbra	d0,?lp
	
	lea	staff,a1
	jsr	make_sact
	
	lea	sun,a1
	jsr	make_sact
	rts
	
;--------------------------------
;	夕陽が沈むＡＣＴ
;--------------------------------
	public	sun
sun:
	move.w	#0,count_0(a0)		;初期wait
	move.w	#04*60,d0
	jsr	act_for
	jsr	act_next
lp:	set	*
	move.w	count_0(a0),d0
	lea	fix7_col_cp0,a2
	jsr	setcol_cp
	moveq	#0,d0			; cp=0
	jsr	restore
	lea	fix7_col_cp1,a2
	jsr	setcol_cp
	moveq	#1,d0
	jsr	restore
				;debug

;	move.w	#0,ctrl_cnt
	move.w	#12,d0
	jsr	act_for
	jsr	act_next

;	move.w	count_0(a0),d0
;	move.w	ctrl_cnt,d1
;	beq	?exit
;	jsr	act_next

	addq	#1,count_0(a0)
	move.w	count_0(a0),d0
	cmpi.w	#27,d0
	bne.b	lp

	moveq	#2,d0
	lea	hoshi_col,a2
	jsr	restore

;;	jsr	final_kar_init1

	jsr	kill_croud
	jsr	set_mapb_star
	jsr	act_next

	jsr	set_chr_star
	jsr	act_next

lp:	set	*
	lea	fix7_col_cp1,a2
	jsr	setcol_cp
	moveq	#2,d0
	jsr	restore

	move.w	#01*30,d0
	jsr	act_for
	jsr	act_next

	addq	#1,count_0(a0)
	move.w	count_0(a0),d0
	cmpi.w	#35,d0
	bne.b	lp
	jsr	act_next
?exit
	rts
hoshi_col:
 dc.w	$200,$200,$200,$200,$200,$200,$200,$200
 dc.w	$200,$200,$200,$200,$200,$200,$200,$200


setcol_cp:
	move.w	count_0(a0),d0
	asl.w	#5,d0
	adda.w	d0,a2
	rts

;----------------------------------------
;	エンディングＡＣＴの初期化
;----------------------------------------
ending_init:
	clr.l	line_h		; stop
	bsr	reset_mirage
	clr.b	monster_req+1
	bsr	set_endrobo
	move.l	a1,a2
	lea	end_sound,a1
	jsr	make_sact
	bcs.w	?nt

	lea	ending,a1
	jsr	make_sact
	bcs.w	?nt
	move.l	a2,table_sv(a1)
	move.l	#$1d000,dx_h(a1)
	move.l	#-$70000,dy_h(a1)
	move.b	#$33,chrstatus(a1)
	move.w	px_h(a2),px_h(a1)
	move.w	py_h(a2),py_h(a1)

	lea	ending_m,a1
	jsr	make_sact
	bcs.w	?nt
	move.l	a2,table_sv(a1)
	move.b	#43,chrnum(a1)
	move.b	#29,typenum(a1)
	move.b	#00111111b,chrstatus(a1)
	move.w	#128+1*8-2,px_h(a1)
	move.w	#128-72-1,py_h(a1)
	move.b	#1,count_1(a1)
	move.w	#$119,scx(a1)
	move.w	#128,scy(a1)
	move.l	#$00000,dx_h(a1)
	move.l	#$18000,dy_h(a1)
	move.w	#$2000,sdx(a1)
	move.w	#$5000,sdy(a1)
	move.w	#60*4+58,count_2(a1)


	moveq	#8-1,d1
	lea	end_btbl,a2
?lp:
	lea	end_been,a1
	jsr	make_sact
	bcs.w	?nt
	move.b	#49,chrnum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.w	(a2)+,px_h(a1)
	move.w	(a2)+,py_h(a1)
	move.l	(a2)+,table_pc(a1)
	jsr	rnd
	andi.b	#00111111b,d0
	move.b	d0,count_0(a1)

	dbra	d1,?lp

	lea	end_bomb,a1
	jsr	make_sact
	bcs.w	?nt
	move.b	#49,chrnum(a1)
	move.b	#22,typenum(a1)
	move.b	#10000000b,chrstatus(a1)
	bsr	get_bpos
	move.w	d0,px_h(a1)
	move.w	d1,py_h(a1)
	move.l	#bomb_tbl,table_pc(a1)

	lea	end_bomb2,a1
	jsr	make_sact
	bcs.w	?nt
	move.b	#49,chrnum(a1)
	move.b	#22,typenum(a1)
	bsr	get_bpos
	move.w	d0,px_h(a1)
	move.w	d1,py_h(a1)
	move.l	#bomb_tbl,table_pc(a1)
	move.b	#15,count_0(a1)
?nt:
	lea	bgmachn,a0		; put machine
	move.w	#$180*$20,d0
	di
	jsr	bitdev			; ＣＧデータを展開
	ei
	rts

;-----------------------------------
;	エンディングのＡＣＴ
;-----------------------------------
ending:
	move.l	table_sv(a0),a1		; robo
	movea.l	table_pc(a1),a2		; a2 <- patturn change table address
	cmpi.b	#$fe,(a2)
	beq	?move
	rts				; wait
	
?move:
	move.l	#robo_jmp,table_pc(a1)	; jump pattern
	jsr	act_next
	jsr	chrmove			; jump
	move.l	table_sv(a0),a1		; robo
	move.l	dy_h(a0),d0
	addi.l	#$3200,d0
	move.l	d0,dy_h(a0)	; next speed
	move.w	py_h(a0),py_h(a1)
	move.w	px_h(a0),d0
	move.w	d0,px_h(a1)
	cmpi.w	#128+8*19,d0
	bge	?wait
	rts
?wait:
	jmp	kill_act


;-----------------------------------
;	エンディングのサウンドのＡＣＴ
;-----------------------------------
end_sound:
	move.b	#$6a,d0
	jsr	sout
	move.w	#60*2+10,count_0(a0)
	jsr	act_next
	subi.w	#1,count_0(a0)
	beq.s	?sd_2
	rts
?sd_2:
	move.b	#$6a,d0
	jsr	sout
	move.w	#60*2+10,count_0(a0)
	jsr	act_next
	subi.w	#1,count_0(a0)
	beq.s	?sd_3
	rts
?sd_3:
	move.b	#$6a,d0
	jsr	sout
	move.w	#60*3+20,count_0(a0)
	jsr	act_next
	subi.w	#1,count_0(a0)
	beq.s	?sd_4
	rts
?sd_4:
	move.b	#$91,d0
	jsr	sout
;	move.w	#60*1+30,count_0(a0)
;	jsr	act_next
;	subi.w	#1,count_0(a0)
;	beq.s	?sd_40
;	rts
;?sd_40:
;	move.b	#$91,d0
;	jsr	sout

;	move.w	#60*2+30,count_0(a0)
;	jsr	act_next
;	subi.w	#1,count_0(a0)
;	beq.s	?sd_5
;	rts
;?sd_5:
;	move.b	#$91,d0
;	jsr	sout
	jmp	kill_act


;-----------------------------------
;	エンディングのマシンのＡＣＴ
;-----------------------------------
ending_m:
	subi.w	#1,count_2(a0)	; wait
	beq.s	?start
	rts
?start:
	move.b	#10111111b,chrstatus(a0)
	jsr	act_next
	jsr	chrmove
	cmpi.w	#$119,px_h(a0)
	bge.s	?stop
	rts

?stop:
	move.b	#10000101b,chrstatus(a0)
	move.l	#$30000,dy_h(a0)
	move.w	#$4020,sdy(a0)
	move.w	#$ba,scy(a0)
	jsr	act_next

	move.l	table_sv(a0),a1		; robo
	cmpi.w	#$119,px_h(a1)
	beq.s	?move
	rts
?move:
	jsr	act_next
	jsr	chrmove
	move.l	table_sv(a0),a1		; robo
	cmpi.w	#128+8*40,px_h(a0)
	blt.s	?ok
	andi.b	#$7f,chrstatus(a0)
	andi.b	#$7f,chrstatus(a1)
?ok:
	subi.b	#1,count_1(a0)
	bne.s	?normal
	move.b	#3,count_1(a0)		; next counter
	move.w	count_0(a0),d0
	addi.w	#1,d0
	andi.b	#00000111b,d0
	move.w	d0,count_0(a0)		; next count_0
?normal:
	lea	ma_tbl,a2
	move.w	count_0(a0),d0
	lsl.w	#2,d0
	adda.w	d0,a2
	
	move.l	(a2)+,d0
	add.l	d0,px_h(a0)
	add.l	d0,px_h(a1)
	move.w	py_h(a0),py_h(a1)
	cmpi.w	#128+8*41,px_h(a0)
	bge.s	?end
	rts

?end:	
	clr.b	drvstp
	clr.b	drvcmf
	jmp	kill_act
	
ma_tbl:
	dc.l	$10000,$07000,$08000,$00000
	dc.l	$14000,$03000,$07000,$04000

;--------------------------------------------
;	エンディングの豆
;--------------------------------------------
end_been:
	jsr	pat_set		; set start puyo
	jsr	act_next
	tst.b	count_0(a0)
	beq.s	?move
	subi.b	#1,count_0(a0)
	rts
?move:
	jsr	act_next
	jmp	pat_set		; action


;--------------------------------------------
;	エンディングの爆発
;--------------------------------------------
end_bomb2:
	subi.b	#1,count_0(a0)		; wait timer
	beq.s	?set
	rts
?set:
	move.b	#10000000b,chrstatus(a0) ; put
	jsr	act_next
end_bomb:
	jsr	pat_set
	movea.l	table_pc(a0),a2		; a2 <- patturn change table address
	cmpi.b	#$fe,(a2)
	beq	?cge
	rts				; wait

?cge:
	bsr	get_bpos
	move.w	d0,px_h(a0)
	move.w	d1,py_h(a0)
	move.l	#bomb_tbl,table_pc(a0)
	rts

get_bpos:				; bomb position get
	jsr	rnd
	move.w	d0,d1
	andi.w	#$00ff,d0		; 0 ~ 256
	addi.w	#128+16,d0
	move.w	#9,d2
	lsr	d2,d1
	addi.w	#128,d1
	rts

bomb_tbl:
	dc.w	22+5*$100
	dc.w	23+5*$100
	dc.w	24+5*$100
	dc.w	25+5*$100
	dc.w	26+5*$100
	dc.w	27+5*$100
	dc.w	$fe00

end_btbl:
	ebeen	$090,$130,g_been0
	ebeen	$0b8,$0c0,p_been0
	ebeen	$0e0,$100,r_been0
	ebeen	$108,$130,y_been0
	ebeen	$130,$100,g_been1
	ebeen	$158,$0c0,p_been1
	ebeen	$180,$110,r_been1
	ebeen	$1a8,$100,y_been1


g_been0:
	dc.w	00+5*$100
	dc.w	01+5*$100
	dc.w	02+5*$100
	dc.w	01+5*$100
	dc.w	00+5*$100
	dc.w	01+5*$100
	dc.w	02+5*$100
	dc.w	01+5*$100
	dc.w	00+5*$100
	dc.w	01+5*$100
	dc.w	02+5*$100
	dc.w	03+5*$100
	dc.w	01+5*$100
	dc.w	00+5*$100
	dc.w	$ff00
	dc.l	g_been0
g_been1:
	dc.w	00+50*$100
	dc.w	01+5*$100
	dc.w	02+5*$100
	dc.w	01+5*$100
	dc.w	00+10*$100
	dc.w	01+4*$100
	dc.w	02+4*$100
	dc.w	01+4*$100
	dc.w	00+10*$100
	dc.w	01+5*$100
	dc.w	02+5*$100
	dc.w	03+5*$100
	dc.w	01+5*$100
	dc.w	00+5*$100
	dc.w	$ff00
	dc.l	g_been1
p_been0:
	dc.w	04+50*$100
	dc.w	05+8*$100
	dc.w	06+5*$100
	dc.w	07+7*$100
	dc.w	08+8*$100
	dc.w	09+5*$100
	dc.w	05+9*$100
	dc.w	04+5*$100
	dc.w	$ff00
	dc.l	p_been0
p_been1:
	dc.w	04+5*$100
	dc.w	05+8*$100
	dc.w	06+5*$100
	dc.w	07+7*$100
	dc.w	08+8*$100
	dc.w	09+5*$100
	dc.w	05+9*$100
	dc.w	04+5*$100
	dc.w	$ff00
	dc.l	p_been1
r_been0:
	dc.w	10+30*$100
	dc.w	11+8*$100
	dc.w	12+5*$100
	dc.w	13+8*$100
	dc.w	14+5*$100
	dc.w	11+8*$100
	dc.w	10+5*$100
	dc.w	$ff00
	dc.l	r_been0
r_been1:
	dc.w	10+5*$100
	dc.w	11+5*$100
	dc.w	12+5*$100
	dc.w	13+5*$100
	dc.w	14+5*$100
	dc.w	11+5*$100
	dc.w	10+5*$100
	dc.w	$ff00
	dc.l	r_been1
y_been0:
	dc.w	15+50*$100
	dc.w	16+7*$100
	dc.w	17+5*$100
	dc.w	18+5*$100
	dc.w	19+5*$100
	dc.w	20+5*$100
	dc.w	21+5*$100
	dc.w	16+8*$100
	dc.w	15+5*$100
	dc.w	$ff00
	dc.l	y_been0
y_been1:
	dc.w	15+5*$100
	dc.w	16+5*$100
	dc.w	17+5*$100
	dc.w	18+5*$100
	dc.w	19+5*$100
	dc.w	20+5*$100
	dc.w	21+5*$100
	dc.w	16+5*$100
	dc.w	15+5*$100
	dc.w	$ff00
	dc.l	y_been1

;--------------------------------------------
;	パスワードＡＣＴ初期化
;--------------------------------------------

set_password:
	lea	ptn_b,a1
	lea	?pass_tbl,a0
	move.w	#$6400,d0
	move.w	#40-1,d1
	move.w	#28-1,d2
	jmp	mapdevr_box

?pass_tbl:
	dc.b	$09,$00
	dc.w	$0000,$00DA

	dc.b	$26,$C8,$02,$C8,$02,$C8,$00,$9B,$20,$AB,$20,$AB,$20,$A2,$6C,$85
	dc.b	$2C,$85,$2C,$85,$09,$B2,$1E,$B2,$1E,$B2,$1E,$3C,$F0,$2A,$0A,$CF
	dc.b	$3C,$2A,$84,$E3,$CF,$0A,$A1,$C4,$B8,$09,$13,$C4,$E0,$9C,$A8,$94
	dc.b	$2E,$CA,$CA,$CA,$CA,$CA,$CA,$C8,$02,$C8,$02,$C8,$02,$F8,$02,$98
	dc.b	$42,$C8,$2A,$C8,$2A,$F8,$2A,$98,$6A,$C8,$52,$C8,$52,$F8,$52,$98
	dc.b	$92,$C8,$7A,$C8,$7A,$F8,$7A,$88,$BA,$89,$26,$90,$A0,$18,$02,$D0
	dc.b	$39,$0B,$C9,$24,$A0,$28,$8A,$43,$E4,$2F,$24,$92,$AB,$8A,$2C,$92
	dc.b	$68,$9B,$0F,$0E,$B9,$2E,$C9,$B2,$8A,$3C,$27,$81,$AE,$6E,$B2,$8F
	dc.b	$A2,$B0,$05,$F0,$6B,$A4,$6D,$AC,$01,$7C,$1B,$2B,$2B,$20,$00,$5F
	dc.b	$06,$F8,$02,$98,$40,$17,$C1,$BE,$0A,$A6,$1A,$05,$F0,$6F,$85,$29
	dc.b	$89,$01,$7C,$0E,$02,$7B,$E1,$EA,$22,$EA,$24,$90,$5F,$03,$81,$2A
	dc.b	$B8,$A2,$C9,$26,$89,$B0,$F0,$B8,$1B,$6B,$92,$EC,$9B,$28,$A3,$EA
	dc.b	$9B,$81,$A2,$8F,$06,$99,$C0,$1A,$28,$FA,$E6,$EB,$28,$FA,$2B,$0A
	dc.b	$E9,$1A,$2B,$0A,$E9,$1A,$2B,$0A,$E9,$1B,$6B,$0B,$2B,$2B,$2B,$2B
	dc.b	$2B,$2B,$20,$0B,$20,$0B,$20,$0B,$20,$0F,$E0

password_init:
	jsr	shadow_on
	moveq	#0,d0
	move.w	d0,line_v
	move.w	d0,line_h

	lea	password,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.b	#10000000b,chrstatus(a1)
	move.b	#29,chrnum(a1)		;自分はカーソル
	move.b	#3,typenum(a1)
	move.w	#128+12,px_h(a1)
	move.w	#128+8*9+1,py_h(a1)
	move.w	#3,count_2(a1)		; cursor position
	move.w	pass_word,count_3(a1)	; password number (F =not set)
	move.l	a1,a0
	bsr	set_passpuyo		; パスワード用のぷよ
	bsr	set_passcsr		; パスワード用のカーソル
	bsr	set_passwordp		; パスワード

	lea	password_col,a1
	jsr	make_sact
	rts

;---------------------------------
;	パスワード選択用のぷよ init
;---------------------------------
set_passpuyo:
	move.w	#10-1,d0
	lea	pass_tbl,a2
?lp:
	lea	?act,a1
	jsr	make_sact
	bcs	?nt
	
	move.l	a0,table_sv(a1)
	move.b	(a2)+,chrnum(a1)
	move.b	(a2)+,change_timer(a1)
	move.b	(a2)+,typenum(a1)
	move.b	(a2)+,count_1(a1)
	move.b	#10000000b,chrstatus(a1)
	move.w	d0,d2
	muls.w	#28,d2
	move.w	#128+8*35,d1
	sub.w	d2,d1
	move.w	d1,px_h(a1)
	move.w	#128+8*11,py_h(a1)
	move.l	(a2)+,table_pc(a1)
?nt:
	dbra	d0,?lp
	rts
?act:
	tst.b	count_1(a0)
	bne.s	?pass
	jsr	pat_set
?pass:
	rts

pass_tbl:
	p_tbl	0, 0, 0, 0,ptbl_puyo0
	p_tbl	1, 8, 0, 0,ptbl_puyo0
	p_tbl	5,16, 0, 0,ptbl_puyo0
	p_tbl	4,24, 0, 0,ptbl_puyo0
	p_tbl	3,64, 0, 0,ptbl_puyo0
	p_tbl	6, 0, 0, 0,ptbl_puyo
	p_tbl  25, 0, 0, 0,ptbl_kar
	p_tbl  29, 0, 5, 1,ptbl_puyo
	p_tbl  29, 0, 4, 1,ptbl_puyo
	p_tbl  29, 0, 2, 1,ptbl_puyo

ptbl_puyo:			; test
	dc.w	0+08*$100
	dc.w	$ff00
	dc.l	ptbl_puyo

ptbl_puyo0:
	dc.w	2+3*$100
	dc.w	0+1*$100
	dc.w	3+2*$100
	dc.w	0+1*$100
	
	dc.w	2+3*$100
	dc.w	0+1*$100
	dc.w	3+2*$100
	dc.w	0+96*$100
	dc.w	$ff00
	dc.l	ptbl_puyo0
	
ptbl_kar:
	dc.w	14+12*$100
	dc.w	53+10*$100
	dc.w	15+12*$100
	dc.w	54+10*$100
	dc.w	$ff00
	dc.l	ptbl_kar
	
;---------------------------------
;	パスワード用のカーソル init
;---------------------------------
set_passcsr:
	move.w	#4-1,d0
?lp:
	lea	?act,a1
	jsr	make_sact
	bcs	?nt
	
	move.l	a0,table_sv(a1)
	move.b	#29,chrnum(a1)
	move.b	#1,typenum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.w	d0,d2
	lsl.w	#5,d2
	move.w	#128+8*25,d1
	sub.w	d2,d1
	move.w	d1,px_h(a1)
	move.w	#128+8*20,py_h(a1)
	move.w	d0,count_0(a1)	; my ID number
	dbra	d0,?lp
?nt:
	rts
?act:
	move.l	table_sv(a0),a1	; leader event
	move.w	count_2(a1),d0
	sub.w	count_0(a0),d0	; my number ?
	bne.s	?end2
	move.b	#0,typenum(a0)
	rts
?end2:
	move.b	#1,typenum(a0)
	rts

;---------------------------------
;	パスワードぷよの表示
;---------------------------------
set_passwordp:
	move.w	#4-1,d0
?lp:
	lea	?act,a1
	jsr	make_sact
	bcs	?nt
	
	move.l	a0,table_sv(a1)
	move.w	d0,d2
	lsl.w	#5,d2
	move.w	#128+8*26,d1
	sub.w	d2,d1
	move.w	d1,px_h(a1)
	move.w	#128+8*19,py_h(a1)
	move.w	d0,count_0(a1)	; my ID number
	move.l	#ptbl_puyo0,table_pc(a1)
	dbra	d0,?lp
?nt:
	rts
?act:
	move.l	table_sv(a0),a1	; leader event
	move.w	count_3(a1),d0	; password
	move.w	count_0(a0),d1	; ID number
	lsl.w	#2,d1		; * 4
	lsr.w	d1,d0		; my password
	andi.w	#$000f,d0	; mask other bit
	cmpi.b	#$f,d0		; not set ?
	beq.s	?clr
	lea	pass_tbl,a1
	lsl.w	#3,d0		; d0 * 8
	adda.w	d0,a1		; pass address
	move.b	(a1),d0
	cmp.b	chrnum(a0),d0	; パターンが変わっていないか
	beq.s	?act2
	move.b	d0,chrnum(a0)	; 変わっている
	move.b	#0,typenum(a0)
	move.b	#0,change_timer(a0)
	adda.w	#4,a1
	move.l	(a1),table_pc(a0) ;new table
?act2:
	move.b	#10000000b,chrstatus(a0)
	jmp	pat_set

?clr:
	move.b	#0,chrstatus(a0)
	rts

;-------------------------------------
;	パスワードメインＡＣＴ
;-------------------------------------
password:
	move.w	#0,count_0(a0)
	
lp_stage_select:
	jsr	act_next
	
	jsr	get_keydat0		; my on sw
	btst	#_start,d0
	bne	end_check
	btst	#_trig1,d0		; btn B 
	bne	pass_cancel
	andi.b	#01100000b,d0		; btn A or C
	bne	pass_set
	
	move.b	keydt1,d0		; new sw
	tst.b	player_flg		; player check
	beq	?nt
	move.b	keydt1_b,d0
?nt:
	btst	#_right,d0
	bne	?right
	btst	#_left,d0
	bne	?left
	rts
?right:
	cmpi.w	#9,count_0(a0)
	bcc	?end
	addq.w	#1,count_0(a0)
	bra.s	?nt0
?left:
	subq.w	#1,count_0(a0)
	bcc	?nt0
	move.w	#0,count_0(a0)
?end:
	rts
?nt0:
	move.w	count_0(a0),d0
	muls.w	#28,d0
	addi.w	#128+12,d0
	move.w	d0,px_h(a0)		; next xpos
	move.b	#_piko,d0
	bra	sout
	
;-----------------------------------------------
;	決定キーが押された
;-----------------------------------------------
pass_set:
	move.w	count_0(a0),d0	; select position
	move.w	count_3(a0),d1	; password
	move.w	count_2(a0),d2	; cursor position
	move.w	d0,d3
	subi.w	#7,d3
	bmi.s	?number_set
	lsl.w	#2,d3		; * 4 
	movea.l	?pass_tbl(pc,d3.w),a1
	jmp	(a1)

?pass_tbl:
	dc.l	?allow_left		; 左矢印
	dc.l	?allow_right		; 右
	dc.l	end_check		; ＥＮＤキーが押された

;------------ password をセットする
?number_set:
	tst.w	d2		; 一番右？
	beq.s	?n_s2
	subi.w	#1,count_2(a0)	; カーソルを右に
?n_s2:
	lsl.w	#2,d2		; cursor shift counter
	ror.w	d2,d1		; my password position
	andi.w	#$fff0,d1	; clr my password
	or.w	d0,d1		; set new password
	rol.w	d2,d1		; password
	move.w	d1,count_3(a0)	; set password
	move.b	#_piro,d0
	bsr	sout
	rts
;------------ cursorを左に
?allow_left:
	cmp.w	#3,d2		; 一番左？
	beq.s	?allow_end
	addi.w	#1,d2
	bra.s	?set_allow
;------------ cursorを右に
?allow_right:
	tst.w	d2		; 一番右？
	beq.s	?allow_end
	subi.w	#1,d2
?set_allow:
	move.w	d2,count_2(a0)
	move.b	#_piro,d0
	bsr	sout
?allow_end:
	rts

;------------ 終了チェック
end_check:
	move.w	count_3(a0),d0	; password
	cmpi.w	#$FFFF,d0	; all clear ?
	beq.w	cancel_end	; メニュー画面へ
;	lea	normal_tbl,a1
;	moveq.l	#7-1,d1
;?lp:
;	cmp.w	(a1)+,d0	; 同じ色が４つか
;	beq.s	?normal_1
;	dbra	d1,?lp
	lea	puyoword,a1	; パスワードテーブル
	adda.w	#48*2,a1	; table last
	moveq.l	#48-1,d1	; counter
?lp_puyo:
	cmp.w	-(a1),d0
	beq.s	pass_found
	dbra	d1,?lp_puyo
	move.b	#$46,d0		; miss
	bsr	sout
	rts

;?normal_1:			; normal １面
;	move.b	#3,stage
;	move.b	#2,difficulty	; normal 難易度
;	move.w	d0,pass_word	; init password
;	bra.s	pass_found2
;------------------- パスワードを発見
pass_found:
	move.w	d0,pass_word	; new password
	move.w	d1,d0		; counter
	andi.b	#00000011b,d0	; 0 ~ 3
	eor.b	#00000011b,d0
	move.b	d0,difficulty	; 難易度セット
	lsr.w	#2,d1		; d1 / 4
	move.w	d1,d0
	addi.w	#4,d1		; stage 4 ~ 16
	move.b	d1,stage	; ステージ数セット
	lea	monsterflg,a2
	lea	flg_tbl,a1
	clr.w	d1
?lp_stage:
	move.b	(a1)+,d1
	move.b	#$ff,(a2,d1.w)
	dbra	d0,?lp_stage

pass_found2:
	move.b	#_bonus,d0
	bsr	sout
	bsr	rank0_init

	lea	pass_ascii,a1
	jsr	make_sact
	bcs	?nt
	clr.l	d0
	move.b	difficulty,d0
	move.b	#29,chrnum(a1)
	move.b	d0,typenum(a1)
	addi.b	#6,typenum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	dif_tbl(pc,d0.w),d0	; position
	move.w	#128,d1
	add.w	d0,d1
	move.w	d1,px_h(a1)
	move.w	#128+8*24,py_h(a1)
?nt:
	moveq.l	#90,d0
	jsr	act_for
	jsr	act_next_cancel	; wait counter
	clr.b	drvstp
pass_ascii:
	rts
dif_tbl:
	dc.b	13*8,16*8,14*8,16*8
;normal_tbl:
;	dc.w	0000,$1111,$2222,$3333,$4444,$5555,$6666
flg_tbl:
	dc.b	3,1,14,7,6,15,2,5,8,9,10,11,12



;-----------------------------------------------
;	キャンセルキーが押された
;-----------------------------------------------
pass_cancel:
	move.w	count_3(a0),d0	; password
	cmpi.w	#$FFFF,d0	; all clear ?
	beq.s	cancel_end
	move.w	count_2(a0),d1	; cursor position
	cmp.w	#3,d1		; 一番左？
	beq.s	?p_c2
	addi.w	#1,count_2(a0)	; new cursor position
?p_c2:
	move.w	#$000F,d2
	lsl.w	#2,d1		; * 4
	lsl.w	d1,d2		; my password mask data
	move.w	d0,d1
	and.w	d2,d1		; 自分のパスワードがＦか
	cmp.w	d2,d1
	beq.s	?nt		; yes then not clr
	or.w	d2,d0		; clr password
	move.w	d0,count_3(a0)	; new password
	move.b	#_piro,d0	; cancel 音
	bsr	sout
?nt:
	rts

;------	キャンセルキーで終了
cancel_end:
	move.b	#_land_big,d0
	bsr	sout
	move.b	count_0+1(a0),stage
	move.b	#6,drvcmf
	clr.b	drvstp
	rts

;------------------------------------
;	パスワードのカラーチェンジ
;------------------------------------
password_col:
	jsr	act_next	; wait 1 int
	tst.b	count_1(a0)
	bne.w	?pass_1
	move.b	#4+1,count_1(a0)
	clr.w	d0
	move.b	count_1+1(a0),d0
	addi.b	#1,d0
	cmpi.b	#15,d0		; limit ?
	bne.s	?ok
	move.b	#0,d0
?ok:
	move.b	d0,count_1+1(a0)
	mulu	#6,d0
	lea	car_col,a1
	adda.w	d0,a1
	move.w	(a1)+,palbuf+(00*16+7)*2
	move.w	(a1)+,palbuf+(00*16+13)*2
	move.w	(a1)+,palbuf+(00*16+14)*2
	moveq	#0,d0
	lea	palbuf+00*$20,a2
	jsr	restore
?pass_1:
	subi.b	#1,count_1(a0)
	tst.b	count_2(a0)
	bne.w	?pass_2
;	move.b	#5+1,count_2(a0)
	move.b	#1+1,count_2(a0)
	clr.w	d0
	move.b	count_2+1(a0),d0
	addi.b	#1,d0
	cmpi.b	#17,d0		; limit ?
	bne.s	?ok2
	move.b	#0,d0
?ok2:
	move.b	d0,count_2+1(a0)
	add.w	d0,d0		; * 2
	lea	bar_col,a1
	adda.w	d0,a1
	move.w	(a1),palbuf+(01*16+7)*2
	moveq	#1,d0
	lea	palbuf+01*$20,a2
	jsr	restore
?pass_2:
	subi.b	#1,count_2(a0)
	rts

car_col:
	dc.w	$06a,$0ac,$4ee,$068,$08c,$0ee
	dc.w	$046,$06a,$0cc,$026,$048,$0aa
	dc.w	$024,$046,$088,$004,$026,$068
	dc.w	$002,$006,$048,$000,$004,$028
	dc.w	$002,$006,$048,$004,$026,$068
	dc.w	$024,$046,$088,$026,$048,$0aa
	dc.w	$046,$06a,$0cc,$068,$08c,$0ee
	dc.w	$06a,$0ac,$4ee
bar_col:
	dc.w	$e60,$e40,$e20,$e00,$c00,$800,$600,$400
	dc.w	$200,$400,$600,$800,$c00,$e00,$e20,$e40,$e60
;	dc.w	$002,$004,$006,$008,$00a,$00c,$00e,$02e
;	dc.w	$04e,$02e,$00e,$00c,$00a,$008,$006,$004,$002

;------------------------------------
;	敵キャラクタのワク表示
;------------------------------------
put_waku_init:
	clr.w	d0
	move.b	stage,d0
	add.w	d0,d0		; d0 * 2
	lea	s_m_tbl,a1
	move.w	(a1,d0.w),d0 ; base cell
	andi.w	#$7fff,d0	; shadow
	di
	lea	waku_map,a0
	lea	ptn_b,a1		;dummy
	move.w	#12-1,d1		; H size
	move.w	#9-1,d2			; V size
	jsr	mapdevr_box

	move.w	#$8000,d0		; or code
	lea	maincg_buf,a1
	move.w	#12-1,d1		; top of line
?lp0:
	or.w	d0,(a1)+
	dbra	d1,?lp0
	move.w	#7-1,d1			; middle of line
?lp1:
	or.w	d0,(a1)+
	add.w	#2*10,a1		; pass kao
	or.w	d0,(a1)+
	dbra	d1,?lp1
	move.w	#12-1,d1		; bottom of line
?lp2:
	or.w	d0,(a1)+
	dbra	d1,?lp2

	clr.w	d0
	move.b	stage,d0
	move.b	waku_tbl(pc,d0.w),d0	; set flg
	move.w	#4-1,d1			; loop counter
	lea	box_adr,a1	; set box data
	move.w	#ptn_b+9*128*2+3*2,d2	; dist address
?lp:
	lsr.b	#1,d0
	bcc.s	?not_set
	move.w	#1,(a1)+	; set flg
	move.w	#12-1,(a1)+	; H size
	move.w	#9-1,(a1)+	; V size
	move.w	d2,(a1)+	; VRAM address
?not_set:
	addi.w	#13*2,d2	; next position
	dbra	d1,?lp
	ei
	rts

waku_tbl:
	dc.b	1110b,1110b,1110b,1100b,1110b,1111b,1111b,1111b
	dc.b	1111b,1111b,1111b,1111b,1111b,1111b,0111b,0100b

waku_map:
	dc.b	$07,$00
	dc.w	$004E,$005B
	dc.b	$35,$80,$59,$05,$90,$59,$05,$90,$59,$05,$93,$3F,$80

;------------------------------------------------
;	敵キャラクタ表示画面の設定
;------------------------------------------------
set_monster_init:		; 背景のれんが
	clr.w	d0
	move.b	stage,d0
	add.w	d0,d0		; d0 * 2
	move.w	s_m_tbl(pc,d0.w),d1 ; base cell
	di
	moveq	#78-1,d0
	lea	maincg_buf,a1
?lp:
	move.w	d1,(a1)+	; set map
	addi.b	#1,d1		; next di
	dbra	d0,?lp

	lea	box_adr,a1	; set box data
	move.w	#ptn_b+2*2,d2
	moveq	#5-1,d0		; loop counter1
?lp1:
	moveq	#5-1,d1		; loop counter2
?lp2:
	move.w	#1,(a1)+	; set flg
	move.w	#13-1,(a1)+	; H size
	move.w	#6-1,(a1)+	; V size	
	move.w	d2,(a1)+	; VRAM address
	addi.w	#13*2,d2
	dbra	d1,?lp2
	addi.w	#128*6*2-13*5*2,d2
	dbra	d0,?lp1
	ei
	rts
s_m_tbl:		; 岩はどのパレットか
	dc.w	$0000,$0000,$0000,$c400,$c400,$c400,$c400,$c400
	dc.w	$a400,$a400,$a400,$8400,$8400,$8400,$8400,$e400

;------------------------------------
;	敵キャラクタの名前表示
;------------------------------------
put_monster_name:
	move.l	#$9700*$10000,d0
	jsr	vdpcoms				; put stage
	
	move.l	#$9a00*$10000,d0		; arle and monster name
	jmp	vdpcoms
	
;-------------------------------------------
;	敵キャラクタ表示ＡＣＴ初期化
;-------------------------------------------
put_monster_init:
	jsr	shadow_on
	bsr	reset_mirage
	
	lea	put_monster,a1
	jsr	make_sact
	bcc	nt_put_monster_init
	rts
	
nt_put_monster_init:
	move.b	#34,chrnum(a1)
	move.b	#1,typenum(a1)
	move.w	#128+8*15,px_h(a1)
	move.w	#128+8*10,py_h(a1)
	
	move.w	#-8*15,line_h+0
	move.w	#-8*15,line_h+2
	
	clr.w	d1
	move.b	stage,d1
	clr.w	d0
	move.b	tbl_put_monster_init(pc,d1.w),d0
	bne	?nt			; lesson#1 or stage#1
	tst.b	continue_flg
	bne	?nt			; continue
	
	move.w	#-8*2,line_h+0
	move.w	#-8*2,line_h+2
?nt:
	bsr	set_monster_init
	bra	set_monster_ptn
	
tbl_put_monster_init:
	dc.b	$ff,	0,	0
	dc.b	$ff,	0,	0,	0,	0,	0,	0,	0
	dc.b	0,	0,	0,	0
	dc.b	$ff
	
;-------------------------------------
;	敵キャラクタ表示ＡＣＴ
;-------------------------------------
put_monster:
	move.w	#64+32+64,count_0(a0)
	jsr	act_next
	
	tst.w	skip_flg	; skip check 出来るか
	bne.s	?pass_chk
	jsr	get_keydat0
	andi.b	#11110000b,d0
	bne	nt_put_monster
?pass_chk
	cmpi.w	#-8*15,line_h+2
	beq	?nt
	
	subq.w	#2,line_h+0
	subq.w	#2,line_h+2
	rts
?nt:
	subq.w	#1,count_0(a0)
	beq	nt_put_monster
	
	cmpi.w	#64+64,count_0(a0)
	beq	?nt0
	bcs	?nt1
	rts
?nt1:
	move.w	count_0(a0),d0
	rol.b	#5,d0
	andi.b	#10000000b,d0
	move.b	d0,chrstatus(a0)
	rts
	
?nt0:
	move.b	#$54,d0
	jsr	sout

;	cmpi.b	#final_stage,stage
;	beq	fin_stage
	move.w	#ptn_a+256*7+2*(15+16),d5
	clr.l	d2
	clr.w	d0
	move.b	stage,d0
	sub.b	#2,d0		; 1 - 12
	cmpi.b	#10,d0
	blt.s	?keta_1
	move.w	#$8476,d2
	sub.b	#10,d0
?keta_1:
	addi.w	#$8475,d0	; 0 
	lea	stage_map,a2
	lea	maincg_buf,a1
	move.w	#2-1,d1
?lp0:
	move.w	#6-1,d3
?lp:
	move.w	(a2)+,(a1)+	; set map
	dbra	d3,?lp
	move.w	d2,(a1)+	; 10 の桁
	tst.b	d2
	beq.s	?keta_11
	addi.w	#10,d2
?keta_11:
	move.w	d0,(a1)+	; 1 の桁
	addi.w	#10,d0
	dbra	d1,?lp0

	lea	box_adr,a1	; set box data
	move.w	#1,(a1)+	; set flg
	move.w	#8-1,(a1)+	; H size
	move.w	#2-1,(a1)+	; V size	
	move.w	d5,(a1)+	; VRAM address
	rts

;fin_stage:
;	move.w	#ptn_a+256*7+2*(15+14),d5
;	lea	final_map,a2
;	lea	maincg_buf,a1
;	move.w	#24-1,d0
;?lp:
;	move.w	(a2)+,(a1)+	; set map
;	dbra	d0,?lp

;	lea	box_adr,a1	; set box data
;	move.w	#1,(a1)+	; set flg
;	move.w	#12-1,(a1)+	; H size
;	move.w	#2-1,(a1)+	; V size	
;	move.w	d5,(a1)+	; VRAM address
;	rts

stage_map:
	dc.w	$8493,$8494,$8495,$8496,$8497,$0000
	dc.w	$8498,$8499,$849A,$849B,$849C,$0000

;final_map:
;	dc.w	$8489,$848A,$848B,$848C,$848D,$0000,$0000
;	dc.w	$8493,$8494,$8495,$8496,$8497
;	dc.w	$848E,$848F,$8490,$8491,$8492,$0000,$0000
;	dc.w	$8498,$8499,$849A,$849B,$849C

nt_put_monster:
	clr.b	drvstp
	jmp	kill_act
	
;--------------------------------------
;	敵キャラクタの顔を設定
;--------------------------------------
set_monster_ptn:
	lea	set_monster,a1
	jsr	make_sact
	clr.w	d0
	move.b	stage,d0
	add.w	d0,d0		; d0 * 2
	move.w	mon_tbl(pc,d0.w),d0
	move.w	d0,count_3(a1)
	move.w	#ptn_a+128*2*10+4*2,count_0(a1)
	move.w	d0,d5
	di
	move.w	#4-1,d1
?lp:	
	move.w	d5,d0
	andi.w	#$000f,d0
	beq.s	?pass_set
	lea	face_tbl,a2
	lsl.w	#4,d0			; d5 * 16
	adda.w	d0,a2			; tbl top address
	move.w	12(a2),d0		; VRAM top address
	move.l	(a2),a0			; cg cmp address
	jsr	bitdev			; ＣＧデータを展開
?pass_set:
	lsr.w	#4,d5
	dbra	d1,?lp
	ei
	rts

;	monster number
mon_tbl:
	dc.w	$0000,$0000,$0000,$1300,$e130,$7e13,$67e1,$f67e
	dc.w	$2f67,$52f6,$852f,$9852,$a985,$ba98,$0ba9,$0c00

set_monster:
	jsr	act_next	; wait 1 int
	jsr	act_next	; wait 1 int
	cmpi.b	#4,change_timer(a0)	; counter
	bne.w	set_monster2
	clr.w	d0
	move.b	stage,d0
	add.w	d0,d0		; d0 * 2
	move.w	special_col(pc,d0.w),d0
	bmi.w	?end
	move.w	d0,d1
	andi.w	#$00ff,d1
	lsl.w	#5,d1			; * $20
	lea	tbl_palette,a2
	adda.l	d1,a2			; color palette
	lsr.w	#8,d0			; color bank
	clr.w	d1
	jsr	fade			; set color
?end:
	jmp	kill_act	; finish

special_col:
	dc.w	$ffff,$ffff,$ffff,$023e,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$0030,$0330

set_monster2:
	addi.b	#1,change_timer(a0)	; inc counter
	move.w	count_3(a0),d5		; flg
	move.w	d5,d1
	lsr.w	#4,d1
	move.w	d1,count_3(a0)		; next count_3
	andi.w	#$000f,d5		; mask other bit
	beq.w	?pass_set		; not put
	move.w	d5,d6			; push d5
	lea	face_tbl,a2
	lsl.w	#4,d5			; d5 * 16
	adda.w	d5,a2			; tbl top address
	move.w	count_0(a0),d4
	move.l	a0,-(sp)
	move.w	14(a2),d0		; base call
	lea	monsterflg,a3
	tst.b	(a3,d6.w)
	beq.s	?win
	move.l	8(a2),a0		; lose
	andi.w	#$7fff,d0		; shadow on
	bra.s	?set
?win:
	move.l	4(a2),a0
?set:
	move.w	#10-1,d1		; H size
	move.w	#7-1,d2			; V size
	move.w	d4,a1
	jsr	mapdevr_box

	move.l	(sp)+,a0
	clr.l	d1
	move.w	d6,d2
	lea	tbl_face_col,a1
	move.b	(a1,d2.w),d1
	lsl.w	#5,d1			; * $20
	lea	tbl_palette,a2
	adda.l	d1,a2
	move.b	col_mon(pc,d6.w),d0	; color bank
	clr.w	d1
	jsr	fade			; set color
?pass_set:
	addi.w	#13*2,count_0(a0)
	rts

col_mon:
	dc.b	0,1,2,0,0,3,0,3,0,1,2,3,0,0,2,1
face_tbl:
	face	0,0,0,$0000,$0000
	face	bgk_fra,k_fra_00,k_fra_05,$2000,$a100	; 1
	face	bgk_dyn,k_dyn_00,k_dyn_09,$4000,$c200	; 2
	face	bgk_arm,k_arm_09,k_arm_08,$0000,$8000	; 3
	face	0,0,0,$0000,$0000
	face	bgk_gro,k_gro_00,k_gro_07,$6000,$e300	; 5
	face	bgk_dav,k_dav_00,k_dav_06,$0000,$8000	; 6
	face	bgk_coc,k_coc_00,k_coc_07,$6000,$e300	; 7
	face	bgk_spi,k_spi_00,k_spi_07,$0000,$8000	; 8
	face	bgk_sir,k_sir_00,k_sir_14,$2000,$a100	; 9
	face	bgk_dra,k_dra_00,k_dra_08,$4000,$c200	; 10
	face	bgk_scr,k_scr_01,k_scr_06,$6000,$e300	; 11
	face	bgk_rtn,k_rtn_00,k_rtn_07,$0000,$8000	; 12
	face	0,0,0,$0000,$0000
	face	bgk_hum,k_hum_00,k_hum_17,$4000,$c200	; 14
	face	bgk_skw,k_skw_00,k_skw_12,$2000,$a100	; 15

;---------------------------------------
;	ゲームオーバーの画面設定
;---------------------------------------
set_gameover:
	di
;------------------------------------------------ scroll_a ;
	move.w	#ptn_a+128*24+2*4,d5
	bsr	set_gameover0
	move.w	#ptn_a+128*24+2*36,d5
	bsr	set_gameover0
	
;------------------------------------------------ put gradation ;
	move.w	#ptn_b,d5
	move.w	#8-1,d0
	move.w	#$41f0,d1
?lp:
	jsr	setwrt
	addi.w	#128,d5
	
	move.w	#40-1,d2
?lp0:
	move.w	d1,vdp_data
	dbra	d2,?lp0
	
	addq.w	#1,d1
	dbra	d0,?lp
	ei
	rts
	
;------------------------------------------------ ;
set_gameover0:
	jsr	setwrt
	addi.w	#128*1,d5
	
	move.w	#12*2-1,d0
	move.w	#$2160,d1
?lp:
	move.w	d1,vdp_data
	addq.w	#1,d1
	dbra	d0,?lp
	
	jsr	setwrt
	move.w	#12*2-1,d0
?lp0:
	move.w	d1,vdp_data
	addq.w	#1,d1
	dbra	d0,?lp0
	rts
	
;-----------------------------------------
;	ゲームオーバーＡＣＴ初期化
;-----------------------------------------
gameover_init:
	bsr	move_cfont_init
	bsr	overlogo_init
	lea	gameover,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.w	#1,dx_h(a1)
	move.w	#11-1,count_1(a1)
	move.b	#$ff,drvcmf
	bsr	set_mirage
	bsr	set_robocont		; ロボトニック
	rts	

;------------------------------------
;	ゲームオーバーＡＣＴ
;------------------------------------
gameover:
	jsr	get_keydat0
	btst	#_start,d0
	beq	?nt1
	jsr	check_credit
	bcs	?nt1
	bra	nt_gameover		; continue
?nt1:
	andi.b	#01110000b,d0
	bne	?nt
	tst.w	count_0(a0)
	bne	?nt0
?nt:
;;;
	subq.w	#1,count_1(a0)
	bcs	nt_gameover0
;;;	
	move.w	#$9200,d0
	move.b	count_1+1(a0),d0
	swap	d0
	jsr	vdpcoms
	
	move.w	#80,count_0(a0)
	move.b	#_piko,d0
	cmpi.w	#1,count_1(a0)
	bne.b	?wawa
	move.b	#$6d,d0
	move.b	#$88,monster_req+1		; laugh
?wawa:
	jsr	sout
?nt0:
	subq.w	#1,count_0(a0)
	
	bsr	light_laster
	bsr	move_cfont
	move.b	count_0+1(a0),d0
	andi.b	#00000011b,d0
	beq	brink_cfont
	rts
	
;------------------------------------------------ continue ;
nt_gameover:
	move.b	#_piro,d0
	bsr	sout
	clr.b	drvcmf
	
;------------------------------------------------ to title ;
nt_gameover0:
	clr.b	drvstp
	jsr	act_next
	rts

;------------------------------------------
;	ライトのラスター
;------------------------------------------
	public	light_laster
light_laster:
	lea	work_free,a1
	addq	#1,(a1)
	move.w	(a1),d0
	move.w	#180,d1
	jsr	sin
	lea	2(a1),a1
	moveq	#0,d0
	move.w	#14*8-1,d1
?lp
	move.l	d0,(a1)+
	add.l	d2,d0
	dbra	d1,?lp	

	lea	work_free+2,a1
	lea	line_h+2,a2
	move.w	#14*8-1,d1
?lp1	
	move.w	(a1),(a2)+
	move.w	#0,(a2)+
	lea	4(a1),a1
	dbra	d1,?lp1
	rts

	
;------------------------------------------------
;	コンティニューフォントのスクロール
;------------------------------------------------
move_cfont_init:
	lea	line_h+4*8*24+2,a1
	move.w	#$080,d0
	bra.b	set_scr_cfont

move_cfont:
	lea	line_h+4*8*24+2,a1
	subq.w	#2,(a1)
	move.w	(a1),d0
set_scr_cfont:
	move.w	#16-1,d1
?lp:
	move.w	d0,(a1)+
	move.w	#0,(a1)+
	dbra	d1,?lp
	rts
	
;------------------------------------------
;	コンティニューフォントの点滅
;------------------------------------------
brink_cfont:
	move.w	count_2(a0),d0
	jsr	get_rain_color
	move.w	d0,count_2(a0)
	
	move.w	d1,palbuf+(03*16+15)*2
	moveq	#3,d0
	lea	palbuf+03*$20,a2
	jmp	restore
	
;----------------------------------------------
;	ゲームオーバーロゴＡＣＴの初期化
;----------------------------------------------
overlogo_init:
	move.w	#8-1,d0
	
?lp:
	lea	overlogo,a1
	jsr	make_act
	bcs	?nt
	
	move.b	#10000011b,chrstatus(a1)
	move.b	#31,chrnum(a1)
	move.b	d0,typenum(a1)
	
	move.w	d0,d1
	lsl.w	d1
	move.w	tbl_overlogo_init(pc,d1.w),scx(a1)
	lsl.b	#4,d1
	move.b	d1,angle(a1)
	move.w	#8*20,dist(a1)
?nt:
	dbra	d0,?lp
	rts
	
tbl_overlogo_init:
	dc.w	128+8*(8+3*0)+12-4
	dc.w	128+8*(8+3*1)+12-4
	dc.w	128+8*(8+3*2)+12-4
	dc.w	128+8*(8+3*3)+12-4
	dc.w	128+8*(8+3*4)+12+4
	dc.w	128+8*(8+3*5)+12+4
	dc.w	128+8*(8+3*6)+12+4
	dc.w	128+8*(8+3*7)+12+4
	
;--------------------------------------
;	ゲームオーバーロゴＡＣＴ
;--------------------------------------
overlogo:
	move.b	angle(a0),d0
	move.w	dist(a0),d1
	jsr	sin
	asr.l	#8,d2
	addi.w	#128+8*20,d2
	move.w	d2,px_h(a0)
	
	addi.b	#16,d0
	jsr	cos
	asr.l	#8,d2
	addi.w	#128+8*14,d2
	move.w	d2,py_h(a0)
	
	addi.b	#2,angle(a0)
	subi.w	#1,dist(a0)
	bcs	nt_overlogo
	rts
	
nt_overlogo:
	clr.w	d0
	move.b	typenum(a0),d0
	lsl.w	#3,d0
	move.w	d0,count_0(a0)
	clr.b	angle(a0)
	
	move.w	scx(a0),d0
	subi.w	#128+8*20,d0
	swap	d0
	asr.l	#7,d0
	move.l	d0,dx_h(a0)
	move.l	#-7*$1000,dy_h(a0)
	jsr	act_next
	
	tst.w	count_0(a0)
	beq	?nt
	subq.w	#1,count_0(a0)
	rts
?nt:
	move.w	#64*2,count_0(a0)
	move.l	py_h(a0),table_pc(a0)
	jsr	act_next
	
	move.l	table_pc(a0),py_h(a0)
	jsr	chrmove
	move.l	py_h(a0),table_pc(a0)
	subq.w	#1,count_0(a0)
	beq	nt_overlogo0
	
	move.b	count_0+1(a0),d0
	ori.b	#10000000b,d0
	move.w	#120*$100,d1
	jsr	sin
	swap	d2
	add.w	d2,py_h(a0)
	rts
	
nt_overlogo0:
	jsr	act_next
	
	jsr	check_credit
	;bcc	nt_overlogo1
	
	move.b	angle(a0),d0
	ori.b	#10000000b,d0
	move.w	#24*$100,d1
	jsr	sin
	swap	d2
	addi.w	#128+8*7,d2
	move.w	d2,py_h(a0)
	addq.b	#2,angle(a0)
	rts
	
nt_overlogo1:
	tst.b	typenum(a0)
	beq	?nt
	jmp	kill_act
?nt:
	move.b	#00000000b,chrstatus(a0)
	jsr	act_next
	
	move.l	#($8000+11)*$10000+$0f00,d0
	tst.b	player_flg
	beq	?nt0
	move.l	#($8000+16)*$10000+$0f00,d0
?nt0:
	jmp	vdpcoms
	
;-------------------------------------
;	クレジット待ちのＡＣＴ
;-------------------------------------
wait_credit0:
	lea	wait_credit_act,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.w	#64*40,count_0(a1)
	rts
	
wait_credit:
	lea	wait_credit_act,a1
	jmp	make_sact
	
wait_credit_act:
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	andi.b	#11110000b,d0
	bne	nt_wait_credit
	
	tst.w	count_0(a0)
	bne	?nt
	rts
?nt:					; auto demo
	subq.w	#1,count_0(a0)
	beq	nt_wait_credit0
	rts
	
;------------------------------------------------ credit in and end
nt_wait_credit:
	move.b	#$ff,drvcmf
	clr.b	drvstp
	jmp	kill_act
	
;------------------------------------------------ 時間切れで終了 ;
nt_wait_credit0:
	clr.b	drvcmf
	clr.b	drvstp
	jmp	kill_act
	
;--------------------------------------------------
;	デモンストレーションフォントＡＣＴ
;--------------------------------------------------
demofont_init:
	lea	?act,a1
	jsr	make_act
	bcc	?nt
	rts
?nt:
	move.b	#10000000b,chrstatus(a1)
	move.b	#28,chrnum(a1)
	clr.w	d0
	move.b	drvcmf,d0
	lsl.b	#2,d0
	move.w	?tbl+0(pc,d0.w),px_h(a1)
	move.w	?tbl+2(pc,d0.w),py_h(a1)
	rts
?act:
	jsr	check_credit
	bcs	?nt0
	jmp	kill_act
?nt0:
	move.b	intcnt_v+1,d0
	lsl.b	#2,d0
	andi.b	#10000000b,d0
	move.b	d0,chrstatus(a0)
	rts
?tbl:
	dc.w	128+(8*40-100)/2		; lanking
	dc.w	128+8*16
	
	dc.w	128+(16*8-100)/2		; explain
	dc.w	128+16*6
	
	dc.w	128+(16*8-100)/2		; auto demo
	dc.w	128+16*6
	
;------------------------------------
;	タイトルＡＣＴ初期化
;------------------------------------
_mah	set	128-(64-24)*8-1
_mav	set	128+13*8

title_init:
	bsr	value_init	; システム変数の初期化
	jsr	clear_scroll
	lea	title,a1
	jsr	make_sact
	bcs	?nt
	lea	title_col,a1
	jsr	make_sact
	bcs	?nt
	move.b	#1,count_0(a1) ; wait counter
	move.l	a1,a2

	lea	machin_init,a1	; ＭＡＣＨＩＮロゴ表示＆移動
	jsr	make_sact
	bcs	?nt
	move.l	a2,table_sv(a1)
	move.b	#36,chrnum(a1)	; ＤＡＣ
	move.b	#57,typenum(a1)
	move.w	#_mah+193,px_h(a1)
	move.w	#_mav-25,py_h(a1)
	move.w	a1,a3
	lea	title_tbl,a2
	move.w	#10-1,d0
?lp:
	move.l	(a2)+,a1
	jsr	make_sact
	bcs	?nt
	move.l	a3,table_sv(a1)		; father
	move.l	(a2)+,table_pc(a1)
	move.b	#36,chrnum(a1)
	move.w	(a2)+,px_h(a1)
	move.w	(a2)+,py_h(a1)
	dbra	d0,?lp
?nt:
	lea	rob,a1
	jsr	make_sact
	bcs	?nt2
	move.b	#36,chrnum(a1)	; ＲＯＢ
	move.b	#73,typenum(a1)
	move.w	#128+3*8,px_h(a1)
	move.w	#128+2*8,py_h(a1)
	move.b	#10000000b,chrstatus(a1)
?nt2:
	rts

title_tbl:
	dc.l	piston,piston_tbl	; ＰＩＳＴＯＮ表示
	dc.w	_mah+97,_mav-24
	dc.l	meter,meter_tbl		; ＭＥＴＥＲ表示
	dc.w	_mah+113,_mav+39
	dc.l	spark,spark		; ＳＰＡＲＫ表示
	dc.w	_mah+169,_mav-9
	dc.l	moter,moter_tbl		; 計器表示
	dc.w	_mah+129,_mav+16
	dc.l	sailen,sailen_tbl	; サイレン表示
	dc.w	_mah+132,_mav-5
	dc.l	lig,lig			; 電球表示
	dc.w	_mah+57,_mav+12
	dc.l	lam,lam			; ランプ表示
	dc.w	_mah+144,_mav+34
	dc.l	smo,smo_tbl		; 蒸気表示
	dc.w	_mah+240,_mav+1
	dc.l	smo2,smo_tbl2		; 蒸気表示
	dc.w	_mah+246,_mav+2
	dc.l	tiri,tiri		; 塵表示
	dc.w	_mah+96,_mav+16
	
;----------------------------
;	難易度の初期化
;----------------------------
rank0_init:
	push	d0
	clr.w	d0
	;move.b	dipsw_rank,d0
	move.b	difficulty,d0
	move.b	?tbl(pc,d0.w),dipsw_rank0
	pop	d0
	rts
?tbl:
	dc.b	0,	2,	4,	6
	
;------------------------------------
;	システム変数の初期化
;------------------------------------
value_init:
	bsr	rank0_init
	clr.l	scoresv+0
	clr.l	scoresv+4
	
	clr.w	select_buf0
	clr.w	select_buf1
	clr.w	pauseflg0
	clr.w	stage
	clr.b	continue_flg
	clr.b	menupos
	clr.b	end_flg
	clr.b	player_flg
	clr.w	title_flg
	move.w	#($80+16)*$100+00000011b,d0	; 横１２８セル
	move.w	d0,vdp_control
	move.b	d0,regsv+16
	move.w	#($80+11)*$100+00000000b,d0	; page scroll
	move.w	d0,vdp_control
	move.b	d0,regsv+11
	
	move.w	#18-1,d0
	lea	monsterflg,a1	;負けたフラグ
?lp:
	clr.b	(a1)+
	dbra	d0,?lp
	rts
	
;-----------------------------
;	バックのロボのカラー
;-----------------------------
title_col:
	cmpi.w	#1,title_flg
	beq.w	?end	; end
	subi.b	#1,count_0(a0)
	beq.s	?nt
	rts			; wait
?nt:
	move.w	count_1(a0),d0
	addi.w	#1,count_1(a0)	; next pos
	add.w	d0,d0		; d0 * 2
	lea	title_col0,a1
	adda.w	d0,a1		; tbl top
	clr.w	d0
	move.b	(a1)+,d0
	bmi.w	?end
	move.b	(a1),d1
	move.b	d1,count_0(a0)	; new counter	
	cmpi.b	#2,d0		; thunder ?
	bne.s	?normal
	move.l	d0,-(sp)	; push
	move.b	#_thunder1,d0
	jsr	sout
	move.l	(sp)+,d0	; pop
?normal:
	lsl.w	#3,d0		; d0 * 8
	lea	title_coltbl,a1
	adda.w	d0,a1
	lea	palbuf+32*3+2*6,a2
	moveq	#4-1,d0
?lp
	move.w	(a1)+,(a2)+	; set new color
	dbra	d0,?lp
	move.b	#3,d0
	lea	palbuf+32*3,a2
	jmp	restore

?end:
	jmp	kill_act	; finish


title_col0:
	dc.b	0,90,1, 1,2, 1,1, 1,3, 5,1, 1,2, 1,1, 1
	dc.b	3, 5,4, 5,5, 5,6, 5,0,90,1, 1,2, 1,1, 1
	dc.b	3, 5,1, 1,2, 1,1, 1,3, 5,4, 5,5, 5,6, 5
	dc.b	0,90,6, 6,5, 6,4, 6,3, 6,$ff

title_coltbl:
	dc.w	$200,$200,$200,$200
	dc.w	$a00,$800,$600,$a00
	dc.w	$a00,$800,$a00,$a20
	dc.w	$a00,$800,$600,$400
	dc.w	$800,$600,$400,$200
	dc.w	$600,$400,$200,$200
	dc.w	$400,$200,$200,$200

;-----------------------------
;	ｒｏｇｏ
;-----------------------------
rob:
	move.w	#128+2*8,d0
	add.w	line_v,d0	; not move
	move.w	d0,py_h(a0)
	rts

;-----------------------------
;	タイトルＡＣＴ
;-----------------------------
title:
;	move.w	#-1,sdtest_flg
	move.w	#0,sdtest_flg
	bsr	set_secret
	move.b	keydt0,d0
	or.b	keydt0_b,d0
	andi.b	#11110000b,d0
	beq.s	?nt
	tst.b	title_flg+1
	bmi.w	?finish
	bne.s	?nt			; wait fade end
	move.w	#1,title_flg		; start fade
	lea	title_fade,a1
	jsr	make_sact
	rts
?finish:
	btst	#_start,d0
	beq	?nt
	jsr	check_credit			; free playも含む
	bcc	nt_title			; to menu
?nt:
	rts
	
;--------------------------------
;	タイトルスキップＡＣＴ
;--------------------------------
title_fade:				; title skip mode
	moveq	#4-1,d3			; loop counter
?lp:
	lea	tbl_palette,a2
	move.w	d3,d0		; bank number
	moveq	#0,d1
	jsr	fade
	dbra	d3,?lp		; set all fade
	jsr	act_next
	jsr	check_fade	; フェードが終了したか
	bcc	?nt
	rts
?nt:
	move.w	#2,title_flg		; start fade 2
	move.w	#(64+4-24)*8,line_h
	move.w	#0,line_v		; init position
	bsr	set_tpuyo
	move.w	#30,d0
	jsr	act_for
	jsr	act_next	; wait count 60
	moveq	#4-1,d3			; loop counter
?lp2:
	lea	tbl_palette,a2
	move.l	d3,d0		; bank number
	move.l	d0,d2
	addi.w	#79,d2		; 79 - 82
	lsl.w	#5,d2		; * $20
	adda.l	d2,a2		; palette position
	moveq	#0,d1		; wait timer
	jsr	fade
	dbra	d3,?lp2		; set all fade
	jsr	act_next
	jsr	check_fade	; フェードが終了したか
	bcc	?nt2
	rts
?nt2:
	move.w	#3,title_flg		; start fade 3
	move.w	#60,d0
	jsr	act_for
	jsr	act_next	; wait count 60
	move.w	#-1,title_flg		; start ok
	jmp	kill_act

;-----------------------------
;	ロゴぷよＡＣＴ
;-----------------------------
set_tpuyo:
	lea	set_tpuyotbl,a2
	moveq	#8-1,d0
	moveq	#1,d2
?lp:
	lea	tpuyo,a1
	jsr	make_sact
	bcs	?nt
	move.l	(a2)+,table_pc(a1)
	move.w	(a2)+,px_h(a1)
	move.w	(a2)+,py_h(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	#36,chrnum(a1)
	move.b	d2,change_timer(a1)
	addq.w	#4,d2
	move.w	d0,count_0(a1)
	dbra	d0,?lp
?nt:
	rts

tpuyo0:
	cmpi.w	#2,title_flg
	beq.w	u_kill
	bsr	pkey_chk
	bcs.w	tpuyo_end
	jsr	act_next
	move.w	count_2(a0),d0
	cmpi.w	#11,d0
	bne.w	tpuyo_end0
	move.w	#0,count_2(a0)
	move.l	#tpuyo0,actadr(a0)	; jump end
	jmp	pat_set

tpuyo:
	bsr	pkey_chk
	bcs.s	tpuyo_end
	jsr	act_next
	move.w	count_2(a0),d0
	cmpi.w	#11,d0
	beq.s	tpuyo_end1
tpuyo_end0:
	add.w	d0,d0			; * 2
	move.w	p_jmptbl(pc,d0.w),d0
	add.w	d0,py_h(a0)
	addi.w	#1,count_2(a0)
	bra.s	tpuyo_end
tpuyo_end1:
	move.w	#0,count_2(a0)
	move.l	#tpuyo,actadr(a0)	; jump end
tpuyo_end:
	jmp	pat_set

p_jmptbl:
	dc.w	-16,-8,-4,-2,-1,0,1,2,4,8,16

pkey_chk:
	move.b	keydt0,d1
	lsl.w	#8,d1
	move.b	keydt0_b,d1
	move.w	count_0(a0),d0		; puyo number
	add.w	d0,d0			; * 2
	move.w	puyokey_tbl(pc,d0.w),d0
	and.w	d0,d1
	beq.s	pkey_nml
	move.w	count_0(a0),d0
	addi.b	#$4c,d0
	jsr	sout
	clc
	rts
pkey_nml:
	stc
	rts

puyokey_tbl:
	dc.w	$0f00,$4000,$1000,$2000
	dc.w	$000f,$0040,$0010,$0020
set_tpuyotbl:
	t_puyo	NN_lp,128+236,128+62
	t_puyo	AA_lp,128+212,128+67
	t_puyo	EE_lp,128+190,128+57
	t_puyo	BB_lp,128+167,128+68
	t_puyo	NN_lp,128+139,128+73
	t_puyo	AA_lp,128+115,128+61
	t_puyo	EE_lp,128+93, 128+74
	t_puyo	MM_lp,128+67, 128+66

;-----------------------------
;	マシンＡＣＴ
;-----------------------------
machin_init:
	cmpi.w	#2,title_flg
	beq.w	?e_downed	; end
	move.l	table_sv(a0),a1
	cmpi.w	#26,count_1(a1)
	beq.s	?movem
	rts
?movem:
	move.b	#bgm_title,d0
	jsr	bgmout
	move.b	#1,end_flg	; sound on flg
	jsr	act_next
	jsr	rnd
	andi.b	#00011111b,d0
	move.b	d0,count_0(a0)	; counter
	move.b	#6,count_1(a0)	; 昇り
	move.b	#6,count_1+1(a0) ; 下り
	jsr	act_next

	cmpi.w	#2,title_flg
	beq.w	?e_downed	; end

	cmpi.w	#(64+4-24)*8,line_h
	beq.w	?stop
	addi.w	#1,line_h
?tate:
	tst.b	count_0(a0)
	beq.s	?move
	subi.b	#1,count_0(a0)
	bra.w	?set_dac
?move:
	tst.b	count_1(a0)
	beq.s	?kudari
	subi.b	#1,count_1(a0)
	addi.w	#2,line_v	; up
	bra.s	?set_dac
?kudari:
	tst.b	count_1+1(a0)
	beq.s	?end
	subi.b	#1,count_1+1(a0)
	subi.w	#2,line_v	; down
	bra.s	?set_dac
?end:
	jsr	rnd
	andi.w	#0000011100000111b,d0
	move.b	d0,count_0(a0)	; move counter
	lsr.w	#8,d0
	move.b	d0,count_1(a0)	; up
	move.b	d0,count_1+1(a0) ; down
?set_dac:
	move.w	#_mah+193,d0
	bra.w	set_mac
?stop:
	tst.w	line_v
	bne.w	?tate			; 縦の動きが終ったか
	bsr	?set_dac
	move.l	#up_e,table_pc(a0)
	move.w	#60,d0
	jsr	act_for
	cmpi.w	#2,title_flg
	beq.w	?e_downed0	; end
	jsr	act_next	; wait count 60
	cmpi.w	#2,title_flg
	beq.w	?e_downed	; end
	move.b	#1,count_3(a0)	; mode 2
	jsr	pat_set		; ｅを持ち上げる
	bcs.s	?e_uped		; 持ち上げ終った
	rts
?e_uped:
	move.l	#utiage2,table_pc(a0) ; ぷよを打ち上げる
	move.b	#0,change_timer(a0)
	jsr	act_next
	cmpi.w	#2,title_flg
	beq.w	?e_downed	; end
	jsr	pat_set
	cmpi.b	#63,typenum(a0)		; start puyo
	bne.s	?wait_start
	cmpi.b	#3,change_timer(a0)
	bne.s	?wait_start
	bsr	utiage_init		; ぷよを打ち上げる
	move.b	#_hasha,d0
	jsr	sout
	addi.w	#1,count_2(a0)		; inc counter
	cmpi.w	#8,count_2(a0)		; end ?
	beq.s	?utiage_end
?wait_start:
	rts

?utiage_end:
	move.l	#down_e,table_pc(a0)
	move.b	#0,change_timer(a0)
	jsr	act_next
	cmpi.w	#2,title_flg
	beq.s	?e_downed	; end
	jsr	pat_set
	bcs.s	?e_downed		; さげ終った
	rts
?e_downed0:
	move.w	#0,count_act(a0)	; init counter
?e_downed:
	tst.w	title_flg
	bne.s	?ntt0
	move.w	#4,title_flg
?ntt0:
	tst.b	end_flg	; sound on flg
	bne.s	?bgm_ok
	move.b	#bgm_title,d0
	jsr	bgmout
?bgm_ok:
	move.w	#_mah+193,d0
	bsr	set_mac
	move.b	#57,typenum(a0)
	move.b	#10000000b,chrstatus(a0)
	move.b	#2,count_3(a0)	; mode 3
	lea	?tread_mk,a1		; トレードマーク
	jsr	make_sact
	bcs	?ntt
	move.b	#$80,chrstatus(a1)
	move.w	#128+4*8+248-1,px_h(a1)
	move.w	#128+13*8+24,py_h(a1)
	move.b	#36,chrnum(a1)
	move.b	#72,typenum(a1)
?ntt:
	lea	sega_tbl,a1
	move.w	#ptn_b+(128*25+12)*2,d5
	bsr	print_line
	lea	com_tbl,a1
	move.w	#ptn_b+(128*26+12)*2,d5
	bsr	print_line
	move.w	#10*60+90,count_1(a0)
	jsr	act_next
	cmpi.w	#10*60,count_1(a0)
	bne.s	?ntt2
	move.w	#-1,title_flg		; start ok
?ntt2:
	subi.w	#1,count_1(a0)
	beq.w	?exit
	addi.b	#1,count_0(a0)
	move.b	count_0(a0),d0
	move.b	d0,d1
	andi.b	#00001111b,d0
	bne.s	?press_end
	lea	press_tbl,a1
	move.w	#ptn_a+(128*23-44+9)*2,d5
	andi.b	#00010000b,d1
	beq.s	?print
	bsr	erace_line
	bra.s	?press_end
?print:
	bsr	print_line
?press_end:
?tread_mk:
	rts

?exit:
	move.b	#1,drvcmf	; goto opendemo
	clr.b	drvstp
	rts
press_tbl:
	dc.b	"PRESS  START  BUTTON",$ff
com_tbl:
	dc.b	"@ 1993 COMPILE",$ff
sega_tbl:
	dc.b	"@ 1993 ()*+",$ff
;		"@ 1993 sega"

up_e:
	dc.w	57+05*$100
	dc.w	58+05*$100
	dc.w	59+05*$100
	dc.w	60+40*$100
	dc.w	$fe00

utiage1:
	dc.w	60+30*$100
utiage2:
	dc.w	61+04*$100
	dc.w	62+08*$100
	dc.w	63+04*$100
	dc.w	$ff00
	dc.l	utiage1
down_e:
	dc.w	63+03*$100
	dc.w	60+120*$100
	dc.w	59+05*$100
	dc.w	58+05*$100
	dc.w	57+40*$100
	dc.w	$fe00

;---------------------------------------
;	打ち上げ
;---------------------------------------
utiage_init:
	lea	utiage,a1
	jsr	make_sact
	bcs	?nt
	move.w	count_2(a0),d0
	move.w	d0,count_0(a1)
	lsl.w	#4,d0		; * 16
	lea	tbl_utiage,a2
	adda.w	d0,a2		; tbl top
	move.w	#128+128,scy(a1)
	move.b	#$bf,chrstatus(a1)
	move.w	#128+32*8,px_h(a1)
	move.w	#128+10*8,py_h(a1)
	move.l	(a2)+,table_pc(a1)
	move.l	(a2)+,dx_h(a1)
	move.l	(a2)+,dy_h(a1)
	move.b	#36,chrnum(a1)
	move.b	(a2)+,typenum(a1)
	move.b	(a2)+,sdy(a1)
	move.w	(a2),count_1(a1) ; 着地 position
?nt:
	rts

utiage:
	cmpi.w	#2,title_flg
	beq.s	u_kill
	jsr	chrmove
	move.w	count_1(a0),d0
	cmp.w	px_h(a0),d0 ; 着地
	blt.s	cont_u
	jsr	act_next
	cmpi.w	#2,title_flg
	beq.s	u_kill
	bra.w	tpuyo0
;	jsr	pat_set
cont_u:
	rts
u_kill:
	jmp	kill_act

tbl_utiage:
	;       table_pc  dx_h    dy_h  type sdy  px_h
	uti	tbl_mm,	-$30000,-$60800, 12,  48,128+67
	uti	tbl_ee,	-$2d800,-$57400,  6,  49,128+93
	uti	tbl_aa,	-$2c000,-$68600, 54,  63,128+115
	uti	tbl_nn,	-$3c000,-$38a00, 37,  57,128+139
	uti	tbl_bb,	-$1b200,-$77e00, 12,  73,128+167
	uti	tbl_ee,	-$11200,-$b8000,  6,  95,128+190
	uti	tbl_aa,	-$21200,-$22e00, 54,  40,128+212
	uti	tbl_nn,	-$06000,-$53800, 37,  50,128+236

tbl_mm:
	dc.w	13+5*$100
	dc.w	14+5*$100
MM_lp:
	dc.w	21+4*$100
	dc.w	22+4*$100
	dc.w	21+2*$100
	dc.w	23+3*$100
	dc.w	21+2*$100
	dc.w	22+4*$100
	dc.w	21+2*$100
	dc.w	23+3*$100
	dc.w	21+40*$100
	dc.w	$ff00
	dc.l	MM_lp

tbl_ee:
	dc.w	7+5*$100
	dc.w	8+5*$100
EE_lp:
	dc.w	9+4*$100
	dc.w	10+4*$100
	dc.w	9+2*$100
	dc.w	11+3*$100
	dc.w	9+2*$100
	dc.w	10+4*$100
	dc.w	9+2*$100
	dc.w	11+3*$100
	dc.w	9+40*$100
	dc.w	$ff00
	dc.l	EE_lp

tbl_aa:
	dc.w	55+5*$100
	dc.w	56+5*$100
AA_lp:
	dc.w	0+4*$100
	dc.w	1+4*$100
	dc.w	0+2*$100
	dc.w	2+3*$100
	dc.w	0+2*$100
	dc.w	1+4*$100
	dc.w	0+2*$100
	dc.w	2+3*$100
	dc.w	0+40*$100
	dc.w	$ff00
	dc.l	AA_lp

tbl_nn:
	dc.w	38+5*$100
	dc.w	39+5*$100
NN_lp:
	dc.w	28+4*$100
	dc.w	29+4*$100
	dc.w	28+2*$100
	dc.w	30+3*$100
	dc.w	28+2*$100
	dc.w	29+4*$100
	dc.w	28+2*$100
	dc.w	30+3*$100
	dc.w	28+40*$100
	dc.w	$ff00
	dc.l	NN_lp

tbl_bb:
	dc.w	13+5*$100
	dc.w	14+5*$100
BB_lp:
	dc.w	3+4*$100
	dc.w	4+4*$100
	dc.w	3+2*$100
	dc.w	5+3*$100
	dc.w	3+2*$100
	dc.w	4+4*$100
	dc.w	3+2*$100
	dc.w	5+3*$100
	dc.w	3+40*$100
	dc.w	$ff00
	dc.l	BB_lp

;---------------------------------------
;	ピストン
;---------------------------------------
piston:
	jsr	pat_set
	move.l	table_sv(a0),a1	; father
	tst.b	count_3(a1)	; check mode
	bne.s	?finish
	move.w	#_mah+97,d0
	jmp	set_mac
?finish:
	move.w	#_mah+97,d0
	bsr	set_mac
	cmpi.b	#31,typenum(a0)	; start sprite
	bne.s	?wait_finish
	jsr	act_next	; 停止
?wait_finish:
	rts

piston_tbl:
	dc.w	31+12*$100
	dc.w	32+5*$100
	dc.w	33+5*$100
	dc.w	34+11*$100
	dc.w	35+3*$100
	dc.w	36+5*$100
	dc.w	$ff00
	dc.l	piston_tbl
	
;---------------------------------------
;	メーター
;---------------------------------------
meter:
	jsr	pat_set
	move.l	table_sv(a0),a1	; father
	tst.b	count_3(a1)	; check mode
	bne.s	?finish
	move.w	#_mah+113,d0
	jmp	set_mac
?finish:
	move.w	#_mah+113,d0
	bsr	set_mac
	cmpi.b	#18,typenum(a0)	; start sprite
	bne.s	?wait_finish
	jsr	act_next	; 停止
?wait_finish:
	rts
meter_tbl:
	dc.w	18+12*$100
	dc.w	19+5*$100
	dc.w	20+5*$100
	dc.w	17+15*$100
	dc.w	18+5*$100
	dc.w	$ff00
	dc.l	meter_tbl
	

;---------------------------------------
;	モーター
;---------------------------------------
moter:
	jsr	pat_set
	move.w	#_mah+129,d0
	jmp	set_mac

moter_tbl:
	dc.w	24+5*$100
	dc.w	25+5*$100
	dc.w	26+5*$100
	dc.w	27+5*$100
	dc.w	$ff00
	dc.l	moter_tbl
	
;---------------------------------------
;	サイレン
;---------------------------------------
sailen:
	jsr	pat_set
	move.w	#_mah+132,d0
	jmp	set_mac

sailen_tbl:
	dc.w	40+3*$100
	dc.w	41+3*$100
	dc.w	42+3*$100
	dc.w	43+3*$100
	dc.w	44+3*$100
	dc.w	45+12*$100
	dc.w	$ff00
	dc.l	sailen_tbl

;---------------------------------------
;	蒸気
;---------------------------------------
smo:
	move.w	#_mah+240,count_1(a0)
	bra.s	smo3
smo2:
	move.w	#_mah+246,count_1(a0)
	move.b	#20,count_2(a0)	; timer
smo3:
	jsr	act_next
	move.w	count_1(a0),d0
	bsr	set_mac
	cmpi.w	#1,title_flg
	beq.s	?wait_fade
	jsr	pat_set
	move.l	table_sv(a0),a1	; father
	tst.b	count_3(a1)	; check mode
	bne.s	?finish
	tst.b	typenum(a0)	; dummy wait
	bne.s	?end
	move.b	#0,chrstatus(a0) ; not put
?end:
	rts

?wait_fade:
	move.b	#0,chrstatus(a0)
	move.b	#0,typenum(a0)
	move.l	#smo_tbl2,table_pc(a0)
?finish:
	tst.b	typenum(a0)	; not put
	bne.s	?not_finish
	move.b	#0,chrstatus(a0)
	jsr	act_next	; ｅが戻るまで出さない
	move.l	table_sv(a0),a1
	cmpi.b	#2,count_3(a1)	; ｅが戻った
	bne.s	?not_finish
	move.b	count_2(a0),d0
	move.b	d0,change_timer(a0) ; init timer
	jsr	act_next
	jsr	pat_set	
	move.w	count_1(a0),d0
	bsr	set_mac
	tst.b	typenum(a0)	; dummy wait
	bne.s	?not_finish
	move.b	#0,chrstatus(a0) ; not put
?not_finish:
	rts


smo_tbl:
	dc.w	46+5*$100
	dc.w	47+5*$100
	dc.w	48+5*$100
	dc.w	49+5*$100
	dc.w	50+5*$100
smo_tbl2:
	dc.w	0+20*$100
	dc.w	$ff00
	dc.l	smo_tbl

;---------------------------------------
;	塵
;---------------------------------------
tiri:
	move.w	#1,count_0(a0)
	jsr	act_next

	move.l	table_sv(a0),a1
	tst.b	count_3(a1)	; check mode
	bne.w	end_tiri

	move.w	#_mah+96,d0
	bsr	set_mac
	move.b	#0,chrstatus(a0)

	subq	#1,count_0(a0)
	bpl.b	kira_exit0
	jsr	rnd
	andi.w	#$0f,d0
	addi.w	#$0f,d0
	move.w	d0,count_0(a0)

	lea	tiri_act0,a1
	jsr	make_sact
	bcs.b	kira_exit0
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	#60,count_0(a1)
	move.b	#$33,chrstatus(a1)
	move.b	#36,chrnum(a1)
	move.b	#64,typenum(a1)
	move.b	#02,change_timer(a1)
	move.l	#tiri_tbl,table_pc(a1)
	move.l	#-$08000,dy_h(a1)
kira_exit0:
	rts

tiri_act0:
	move.w	#_mah+96,d0
	bsr	set_mac

	ori.b	#$3f,chrstatus(a0)
	jsr	chrmove
	jsr	pat_set	
	subq	#1,count_0(a0)
	bpl.b	kira_exit0
end_tiri:	
	jmp	kill_act

tiri_tbl:
	dc.w	64+02*$100
	dc.w	65+03*$100
	dc.w	66+02*$100
	dc.w	67+03*$100
	dc.w	68+02*$100
	dc.w	69+03*$100
	dc.w	70+02*$100
	dc.w	71+03*$100
	dc.w	$ff00
	dc.l	tiri_tbl
 	
;---------------------------------------
;	電球
;---------------------------------------
lig:
	move.b	#16,typenum(a0)
	move.w	#10,d0
	jsr	act_for
	move.w	#_mah+57,d0
	bsr	set_mac
	jsr	act_next	; wait count 60

	tst.w	title_flg
	ble.s	?ok0
	cmpi.w	#3,title_flg
	beq.s	?ok0
	move.w	#_mah+57,d0
	bsr	set_mac
	rts			; wait fade
?ok0:
	move.w	#_mah+57,d0
	bsr	set_mac
	tst.b	change_timer(a0)
	beq.s	?cge
	subi.b	#1,change_timer(a0)
	rts
?cge:
	move.w	count_0(a0),d0
	addi.b	#1,d0
	cmpi.b	#12,d0		; limit ?
	blt.s	?ok
	move.b	#0,d0
?ok:
	move.w	d0,count_0(a0)
	move.b	lig_timer(pc,d0.w),d1
	move.b	d1,change_timer(a0)	; next timer
	lsl.w	#3,d0		; * 8
	lea	lig_tbl,a1
	adda.w	d0,a1
	move.w	(a1)+,palbuf+32*1+2*11	; set new color
	move.w	(a1)+,palbuf+32*1+2*12	; set new color
	move.w	(a1)+,palbuf+32*1+2*13	; set new color
	move.w	(a1),palbuf+32*1+2*14	; set new color
	move.b	#1,d0
	lea	palbuf+32*1,a2
	jmp	restore

lig_timer:
	dc.b	10,4,4,4,4,4,10,4,4,4,4,4
lig_tbl:
	dc.w	$022,$024,$024,$024	; 0
	dc.w	$024,$026,$048,$06a	; 1
	dc.w	$248,$04a,$26a,$28c	; 2
	dc.w	$248,$06c,$2ac,$4ce	; 3
	dc.w	$46a,$28e,$4ce,$8ce	; 4
	dc.w	$68c,$4ae,$6ce,$8ee	; 5
	dc.w	$8ce,$8ee,$aee,$cee	; 6
	dc.w	$68c,$4ae,$6ce,$8ee	; 7
	dc.w	$46a,$28e,$4ce,$8ce	; 8
	dc.w	$248,$06c,$2ac,$4ce	; 9
	dc.w	$248,$04a,$26a,$28c	;10
	dc.w	$024,$026,$048,$06a	;11

;---------------------------------------
;	ランプ
;---------------------------------------
lam:
	move.b	#15,typenum(a0)
	move.w	#10,d0
	jsr	act_for
	move.w	#_mah+144,d0
	bsr	set_mac
	jsr	act_next	; wait count 60

	tst.w	title_flg
	ble.s	?ok
	cmpi.w	#3,title_flg
	beq.s	?ok
	move.w	#_mah+144,d0
	bsr	set_mac
	rts			; wait fade
?ok:
	move.w	#_mah+144,d0
	bsr	set_mac
	tst.b	change_timer(a0)
	beq.s	?cge
	subi.b	#1,change_timer(a0)
	rts
?cge:
	addi.w	#1,count_0(a0)
	move.w	count_0(a0),d0
	andi.w	#00000001b,d0
	move.b	#10,change_timer(a0)	; next timer
	lsl.w	#3,d0		; * 8
	lea	lam_tbl,a1
	adda.w	d0,a1
	move.w	(a1)+,palbuf+32*1+2*1	; set new color
	move.w	(a1)+,palbuf+32*1+2*2	; set new color
	move.w	(a1)+,palbuf+32*1+2*4	; set new color
	move.w	(a1),palbuf+32*1+2*5	; set new color
	move.b	#1,d0
	lea	palbuf+32*1,a2
	jmp	restore
lam_tbl:
	dc.w	$006,$048,$800,$a40	; 0
	dc.w	$00e,$00e,$e60,$e60	; 1

;---------------------------------------
;	スパーク
;---------------------------------------
spark:
	move.w	#_mah+169,d0
	bsr	set_mac		; set position
	cmpi.w	#2,count_1(a0)	; put ?
	bge.s	?put
	move.b	#0,chrstatus(a0)
?put:
	tst.b	change_timer(a0)
	beq.s	?nt
	subi.b	#1,change_timer(a0)
	rts

?nt:
	move.w	count_1(a0),d0
	addi.b	#1,d0
	andi.b	#00000111b,d0	; 0 ~ 7
	move.w	d0,count_1(a0)
	add.w	d0,d0		; d0 * 2
	move.w	spark_tbl(pc,d0.w),d0
	move.b	d0,typenum(a0)
	lsr	#8,d0
	move.b	d0,change_timer(a0)
	rts
spark_tbl:
	dc.b	25,51,25,51,3,51,3,52,3,53,3,51,3,52,3,53

;---------------------------------------
;	ポジション
;	d0 : h pos
;---------------------------------------

set_mac:
	add.w	line_h,d0
	move.w	d0,px_h(a0)
	bmi.s	?not_put
	move.b	#10000000b,chrstatus(a0)
?not_put:
	rts

	.global	set_machin,set_t_face
set_machin:
	di
	lea	LOG_00,a0
	lea	ptn_a+(13*128+64+24)*2,a1	;dist
	move.w	#$0000,d0		;base cell
	move.w	#24-1,d1		; H size
	move.w	#8-1,d2			; V size
	jsr	mapdevr_box
	ei
	rts
set_t_face:
	di
	lea	FACE_00,a0
	lea	ptn_b+128*2,a1	;dist
	move.w	#$6000,d0		;base cell
	move.w	#40-1,d1		; H size
	move.w	#23-1,d2		; V size
	jsr	mapdevr_box
	movea.l	#$0ff3728,a1
	moveq	#6-1,d0
?lp:
	clr.l	(a1)+			; mask bag
	dbra	d0,?lp
	ei
	rts

;-------------------------------------
;	１行表示 （１＊１　ＡＳＣＩＩ）
;		a1: tbl top
;		d5: distination
;-------------------------------------
print_line:
	lea	ascii_tbl,a2
	clr.w	d1
	move.w	#$e500,d0
?print_lp:
	move.b	(a1)+,d1	; get data
	bmi.s	?end
	move.b	(a2,d1.w),d0
	di
	jsr	setwrt
	move.w	d0,vdp_data
	ei
	add.w	#2,d5
	bra.s	?print_lp	
?end:
	rts

;-------------------------------------
;	１行削除 （１＊１　ＡＳＣＩＩ）
;		a1: tbl top
;		d5: distination
;-------------------------------------
erace_line:
	move.w	#$e500,d0
?erace_lp:
	move.b	(a1)+,d1	; get data
	bmi.s	?end
	di
	jsr	setwrt
	move.w	d0,vdp_data
	ei
	add.w	#2,d5
	bra.s	?erace_lp	
?end:
	rts

;--------------------------------
;	隠しコマンドの設定
;--------------------------------
set_secret:
;	move.b	port_vr,d0
;	andi.b	#$c0,d0
;	beq.b	?nt
;	
;	move.w	sdtest_flg,d0
;	not	d0
;	move.w	d0,sdtest_flg
	jmp	set_ramcrc

?nt
;	rts


;set_secret:
;	move.b	keydt0,d0
;	or.b	keydt0_b,d0
;	andi.b	#01110100b,d0
;	bne	?nt
;	rts
;?nt:
;	move.w	count_2(a0),d1
;	move.b	tbl_secret(pc,d1.w),d2
;	cmp.b	d2,d0
;	beq	nt_set_secret
;	clr.w	count_2(a0)
	rts
	
;nt_set_secret:
;	addq.w	#1,d1
;	move.b	tbl_secret(pc,d1.w),d0
;	bmi	?nt
;	move.w	d1,count_2(a0)
;	rts
;?nt:
;	clr.w	count_2(a0)
;	
;	move.b	#$5b,d0
;	jsr	sout
;	
;	move.w	sdtest_flg,d0
;	not	d0
;	move.w	d0,sdtest_flg
;	jmp	set_ramcrc
	
;------------------------------------------------ 隠しcommand tbl
tbl_secret:
	
;ＡＡ左
	dc.b	01000000b,	01000000b,	00000100b
;ＢＢ左
	dc.b	00010000b,	00010000b,	00000100b
;ＣＣ
	dc.b	00100000b,	00100000b
	dc.b	$ff
	
;--------------------------------------
;	タイトル終了(メニューへ)
;--------------------------------------
nt_title:
	move.b	#00000001b,player_flg
	move.b	#00000001b,exercise_flg
	move.b	keydt0_b,d0
	btst	#_start,d0
	bne	?nt
	eori.b	#00000001b,player_flg
	eori.b	#00000001b,exercise_flg
?nt:
	move.b	#_piro,d0
	jsr	sout
	
	clr.b	drvstp
	clr.b	drvcmf
	jmp	kill_act
	
;------------------------------------
;	ラスタスクロールの設定
;------------------------------------
set_mirage:
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	ori.b	#00000011b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+11
	rts
	
;-------------------------------------
;	ラスタスクロールの解除
;-------------------------------------
reset_mirage:
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	andi.b	#11111100b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+11
	jmp	clear_scroll


;------------------------------------
;	ロボトニック（オープニング）
;------------------------------------
set_robotonic:
	move.w	#0,monster_req
	lea	act_robo,a1
	jsr	make_sact
	bcs	?nt
	move.b	#43,chrnum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.w	#128+8*2,px_h(a1)
	move.w	#128+8*12,py_h(a1)
	move.l	#robo_tbl,table_pc(a1)
?nt:
	rts

set_robocont:
	move.w	#0,monster_req
	lea	act_robo,a1
	jsr	make_sact
	bcs	?nt
	move.b	#27,chrnum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.w	#128+8*13,px_h(a1)
	move.w	#128+8*2,py_h(a1)
	move.l	#robo_tblc,table_pc(a1)
?nt:
	rts

set_endrobo:
	move.w	#0,monster_req
	lea	act_robo,a1
	jsr	make_sact
	bcs	?nt
	move.b	#43,chrnum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.w	#128+8*4,px_h(a1)
	move.w	#128+8*12,py_h(a1)
	move.l	#robo_tble,table_pc(a1)
?nt:
	rts

act_robo:
	jsr	act_next
	move.b	monster_req+1,d0
	bpl	?nt0
	
	lea	tbl_monster_command,a1
	andi.b	#01111111b,d0
	lsl.w	#2,d0
	movea.l	(a1,d0.w),a2
	jsr	(a2)				; 操作
	move.b	#0,monster_req+1
?nt0:
	tst.b	change_timer(a0)
	beq	?nt_pat_set
	subq.b	#1,change_timer(a0)
	rts
?nt_pat_set:
	movea.l	table_pc(a0),a2		; a2 <- patturn change table address
	cmpi.b	#$fe,(a2)
	bne	?set0
	rts				; end

?set0:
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
	rts

robo_cg:
	dc.l	bgrtn00,bgrtn01,bgrtn02,bgrtn03
	dc.l	bgrtn04,bgrtn05,bgrtn06,bgrtn07
	dc.l	bgrtn08,bgrtn09,bgrtn10,bgrtn11,bgrtn12
	dc.l	bgrtn13,bgrtn14,bgrtn15,bgrtn16
	dc.l	bgrtn17,bgrtn18,bgrtn19,bgrtn20
	dc.l	bgrtn21,bgrtn22,bgrtn23

robo_tbl:
	dc.w	0+50*$100
	dc.w	1+6*$100
	dc.w	2+6*$100
	dc.w	3+6*$100
	dc.w	4+12*$100
	dc.w	5+17*$100
	dc.w	6+8*$100
	dc.w	7+17*$100
	dc.w	6+8*$100
	dc.w	8+16*$100
	dc.w	9+7*$100
	dc.w	10+8*$100
	dc.w	11+7*$100
	dc.w	12+20*$100
	dc.w	0+15*$100
	dc.w	1+6*$100
	dc.w	2+6*$100
	dc.w	3+6*$100
	dc.w	4+12*$100
	dc.w	5+17*$100
	dc.w	6+8*$100
	dc.w	7+17*$100
	dc.w	6+8*$100
	dc.w	8+17*$100
	dc.w	0+8*$100
	dc.w	13+21*$100
	dc.w	14+7*$100
	dc.w	15+7*$100
	dc.w	16+7*$100
	dc.w	13+21*$100
	dc.w	14+7*$100
	dc.w	15+7*$100
	dc.w	16+7*$100
	dc.w	13+21*$100
	dc.w	0+16*$100
	dc.w	1+6*$100
	dc.w	2+6*$100
	dc.w	3+6*$100
	dc.w	4+8*$100
	dc.w	5+8*$100
	dc.w	6+10*$100
	dc.w	4+8*$100
	dc.w	5+8*$100
	dc.w	6+10*$100
	dc.w	4+8*$100
	dc.w	5+12*$100
	dc.w	6+5*$100
	dc.w	4+8*$100
	dc.w	5+12*$100
	dc.w	6+8*$100
	dc.w	0+10*$100
	dc.w	$ff00
	dc.l	robo_tbl

robo_tblc:
	dc.w	0+4*$100
	dc.w	1+4*$100
	dc.w	2+4*$100
	dc.w	3+4*$100
	dc.w	4+4*$100
	dc.w	5+4*$100
	dc.w	6+4*$100
	dc.w	7+4*$100
	dc.w	6+4*$100
	dc.w	8+4*$100
	dc.w	9+4*$100
	dc.w	10+4*$100
	dc.w	11+4*$100
	dc.w	12+4*$100
	dc.w	0+4*$100
	dc.w	13+4*$100
	dc.w	14+4*$100
	dc.w	15+4*$100
	dc.w	16+4*$100
	dc.w	13+4*$100
	dc.w	14+4*$100
	dc.w	15+4*$100
	dc.w	16+4*$100
	dc.w	13+4*$100
	dc.w	0+4*$100
	dc.w	$ff00
	dc.l	robo_tblc

robo_tble:
	dc.w	0+50*$100
	dc.w	1+6*$100
	dc.w	2+6*$100
	dc.w	3+6*$100
	dc.w	4+12*$100
	dc.w	5+17*$100
	dc.w	6+8*$100
	dc.w	7+17*$100
	dc.w	6+8*$100
	dc.w	8+16*$100
	dc.w	9+7*$100
	dc.w	10+8*$100
	dc.w	11+7*$100
	dc.w	12+20*$100
	dc.w	10+8*$100
	dc.w	11+9*$100
	dc.w	12+20*$100
	dc.w	10+9*$100
	dc.w	11+10*$100
	dc.w	12+30*$100
	dc.w	0+10*$100
	dc.w	$fe00

robo_jmp:
	dc.w	14+14*$100
	dc.w	15+18*$100
	dc.w	16+22*$100
	dc.w	17+4*$100
	dc.w	18+4*$100
	dc.w	$fe00
;-------------------------------------------------
;	オープニングデモ
;-------------------------------------------------
	public	opendemo_init
opendemo_init:
	lea	bgopnchr,a0
	lea	work_free+$1800,a4
	di
	jsr	bitdevr			; bit data を展開
	ei

	move.b	#16,monster		; open robo
	move.w	#128+10*9,monster_pos	; use fukidashi
	lea	print,a1
	jsr	make_sact

	moveq	#0,d0
	move.w	d0,line_v
	move.w	d0,line_h
	move.l	d0,ctrl_adr
	move.l	d0,ctrl_cnt
	move.w	#0,field_cnt
	jsr	set_lamp		;ぴかぴかランプ
	bsr	set_robotonic		; ロボトニック

	lea	opendemo,a1
	jmp	make_sact

;---------------------------------
;	
;---------------------------------
address:	set	*
	bra	opendemo_00
	bra	opendemo_01

	public	opendemo
opendemo:
	move.w	ctrl_adr,d0
	jmp	address(pc,d0.w)
;-------------------------------------
;	初期化
opendemo_00:
;	lea	tbl_palette,a2
;	moveq	#0,d0
;	jsr	restore
	
;	move.w	#60*30,ctrl_cnt+2
	addq	#4,ctrl_adr
	rts
opendemo_01:
	addq	#4,ctrl_cnt+0
	moveq	#0,d0
	move.w	ctrl_cnt+0,d0


	move.b	keydt0,d0
	or.b	keydt0_b,d0
	andi.b	#11110000b,d0
	beq.b	?nt00
	clr.b	drvstp
	clr.b	drvcmf
	jmp	kill_act
?nt00
	tst.b	monster			; monster initalised
	bne	?exit
;	subq	#1,ctrl_cnt+2			; timer -1
;	bpl	?exit
;
;	rts


	clr.b	drvstp
	move.b	democnt,d0		; d0.b <- DEMO の種類(0..1)
	addq.b	#1,d0


	move.b	d0,drvcmf
	andi.b	#1,d0
	move.b	d0,democnt
	cmpi.b	#2,drvcmf
	beq	?nt
	jmp	kill_act
?exit
	rts
;------------------------------------------------ auto demo ;
?nt:

	moveq	#0,d0
	move.b	facecnt,d0
	addq.b	#1,d0
	andi.b	#3,d0
	move.b	d0,facecnt
	addq.b	#3,d0
	move.b	d0,stage

	move.b	d0,stage
	lea	tbl_monster_sequence,a1
	move.b	(a1,d0.w),monster
	
	jmp	kill_act

tbl_monster_sequence:
	dc.b	0		; スケルトン
	dc.b	4		; ナスグレイブ
	dc.b	13		; マミー
	dc.b	3		; ドラコケンタウロス
	dc.b	1		; すけとうだら
	dc.b	14		; スキヤポテス
	
	dc.b	7		; ハーピー
	dc.b	6		; さそりまん
	dc.b	15		; パノッティ
	dc.b	2		; ゾンビ
	dc.b	5		; ウイッチ
	
	dc.b	8		; ぞう大魔王
	dc.b	9		; シェゾ
	dc.b	10		; ミノタウロス
	dc.b	11		; ルルー
	dc.b	12		; サタン
;-----------------------------------------------------------
;	オープニングデモの小物たち
;-----------------------------------------------------------
	public	set_lamp

set_lamp:
	movem.l	d0-d7/a0-a6,-(sp)
	lea	lmpdat,a2
	lea	lmpprg,a3
	moveq	#14-1,d6
loop:	set	*

	move.l	(a3)+,a1
	jsr	make_sact
	bcs.b	?nt
	move.b	#$80,chrstatus(a1)

	move.b	#64,chrnum(a1)
	move.w	(a2)+,px_h(a1)
	move.w	(a2)+,d2

	tst.b	field_cnt
	beq.b	?nt0
	addi.w	#-28*8,d2
?nt0

	move.w	d2,py_h(a1)
	move.b	(a2)+,typenum(a1)
	move.b	(a2)+,change_timer(a1)
	move.l	(a2)+,table_pc(a1)
	move.w	#0,count_0(a1)
;	move.w	#$1,dx_h(a1)
?nt	
	dbra	d6,loop

	lea	beltctl,a1
	jsr	make_act
	bcs.b	blt_exit
	move.w	#0,count_0(a1)
	move.w	#0,count_1(a1)

blt_exit
	movem.l	(sp)+,d0-d7/a0-a6
	rts

;-----------------------------------------------------
	public	beltctl
beltctl:
	addq	#1,count_0(a0)
	move.w	count_0(a0),d0
	andi.w	#1,d0
	bne.b	beltctl_exit	
	addq	#1,count_1(a0)
	di
	movem.l	d0-d7/a0-a6,-(sp)

	lea	vdp_data,a4
	move.w	count_1(a0),d0
	andi.w	#$f,d0
	asl.w	#3,d0

	move.w	#(($200+$0f3)*$20)+20,d5
	jsr	setwrt
	move.w	belt_anm+0(pc,d0.w),(a4)
	move.w	belt_anm+2(pc,d0.w),(a4)
	move.w	belt_anm+0(pc,d0.w),(a4)
	move.w	belt_anm+2(pc,d0.w),(a4)

	move.w	#(($200+$0f4)*$20)+20,d5
	jsr	setwrt
	move.w	belt_anm+4(pc,d0.w),(a4)
	move.w	belt_anm+6(pc,d0.w),(a4)
	move.w	belt_anm+4(pc,d0.w),(a4)
	move.w	belt_anm+6(pc,d0.w),(a4)

	movem.l	(sp)+,d0-d7/a0-a6
	ei
beltctl_exit
	rts

belt_anm:	
 dc.l	$bb777777,$77777777
 dc.l	$7bb77777,$77777777
 dc.l	$77bb7777,$77777777
 dc.l	$777bb777,$77777777
 dc.l	$7777bb77,$77777777
 dc.l	$77777bb7,$77777777
 dc.l	$777777bb,$77777777
 dc.l	$7777777b,$b7777777
 dc.l	$77777777,$bb777777
 dc.l	$77777777,$7bb77777
 dc.l	$77777777,$77bb7777
 dc.l	$77777777,$777bb777
 dc.l	$77777777,$7777bb77
 dc.l	$77777777,$77777bb7
 dc.l	$77777777,$777777bb
 dc.l	$b7777777,$7777777b


;-----------------------------------------------------
poko_act
llmp_act
slmp_act
metr_act
kemu_act
powa_act
lebe_act
	jmp	pat_set
	rts



;---------------------------------------------------
;	塵
;---------------------------------------------------
	public	kira_act
kira_act:

	subq	#1,count_0(a0)
	bpl.b	kira_exit

	jsr	rnd
	andi.w	#$0f,d0
	addi.w	#$0f,d0
	move.w	d0,count_0(a0)


	lea	tiri_act,a1
	jsr	make_sact
	bcs.b	kira_exit
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	#120,count_0(a1)
	move.b	#$b3,chrstatus(a1)
	move.b	#64,chrnum(a1)
	move.b	#46,typenum(a1)
	move.b	#02,change_timer(a1)
	move.l	#kira_anm,table_pc(a1)
	move.l	#-$08000,dy_h(a1)
;	move.w	#$100,sdy(a1)
;	move.w	#$180,scy(a1)
kira_exit
	rts



tiri_act:
	move.b	#$bf,chrstatus(a0)
	jsr	chrmove
	jsr	pat_set	
	subq	#1,count_0(a0)
	bpl.b	kira_exit
	
	jmp	kill_act

;-------------------------------------------------
;	豆ぷよ達
;-------------------------------------------------
been_act
	addq	#1,count_0(a0)
	move.w	count_0(a0),d0
	andi.w	#$7f,d0
	bne.b	been_exit

	lea	mame_act,a1
	jsr	make_sact
	bcs.b	been_exit
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	#$0000,dx_h(a1)
	move.w	#$8000,dx_l(a1)
	move.w	#$05*30,count_0(a1)

	move.b	#64,chrnum(a1)
	move.b	#08,change_timer(a1)

	move.b	#35,typenum(a1)			;赤
	move.l	#been_anm,table_pc(a1)
	jsr	rnd
	andi.b	#1,d0
	beq.b	been_exit
	move.b	#37,typenum(a1)		;青
	move.l	#been_anm2,table_pc(a1)
been_exit
	rts

mame_act
	move.b	#$83,chrstatus(a0)

	jsr	chrmove
	jsr	pat_set
	subq	#1,count_0(a0)
	bpl.b	been_exit

;	move.l	#been_anm,table_pc(a0)
	move.w	#09*30,count_0(a0)
	jsr	act_next

	jsr	chrmove
	jsr	pat_set
	subq	#1,count_0(a0)
	bpl.b	been_exit

	move.l	#robo_anm,table_pc(a0)
	move.w	#08*30,count_0(a0)
	jsr	act_next

	jsr	chrmove
	jsr	pat_set
	subq	#1,count_0(a0)
	bpl.b	been_exit


	jmp	kill_act			

	move.l	#robo_anm,table_pc(a0)
	move.w	#05*30,count_0(a0)
	jsr	act_next

	jsr	chrmove
	jsr	pat_set
	subq	#1,count_0(a0)
	bpl.w	been_exit
	jmp	kill_act				

;---------------------------------------------------
;	データマクロ
;---------------------------------------------------
dfkomo:	macro	x,y,typ,tim,adr
	dc.w	x,y
	dc.b	typ,tim
	dc.l	adr
	endm


lmpprg:
	dc.l	kira_act
	dc.l	poko_act
	dc.l	llmp_act
	dc.l	slmp_act
	dc.l	slmp_act
	dc.l	slmp_act
	dc.l	slmp_act
	dc.l	slmp_act
	dc.l	metr_act
	dc.l	kemu_act
	dc.l	kemu_act
	dc.l	powa_act
	dc.l	lebe_act
	dc.l	been_act

;	ランプデータ
lmpdat:
;		.w   .w    .b    .b      .l 
;		xpos ypos type  time    anm_data 
	dfkomo	$164,$0a8, 00,	$01,	kira_anm
	dfkomo	$110,$130, 54,	$10,	lebe_anm
	dfkomo	$17e,$0a0, 25,	$30,	poko_anm
	dfkomo	$0ef,$0b3, 01,	$20,	llmp_anm
	dfkomo	$0ac,$0bd, 05,	$10,	slmp_anm0
	dfkomo	$0bc,$0ba, 06,	$28,	slmp_anm1
	dfkomo	$0ce,$0bd, 07,	$42,	slmp_anm2
	dfkomo	$13e,$0cd, 06,	$08,	slmp_anm3
	dfkomo	$1a6,$0cd, 05,	$15,	slmp_anm4
	dfkomo	$0f2,$0c7, 22,	$30,	metr_anm
	dfkomo	$152,$0a0, 16,	$20,	kemu_anm0
	dfkomo	$1ba,$0a0, 18,	$10,	kemu_anm0
	dfkomo	$130,$0a8, 00,	$30,	powa_anm
	dfkomo	$080,$0fc, 00,	$01,	null_anm

null_anm
	dc.w	$00+$01*$100
	dc.w	$ff00
	dc.l	null_anm

kira_anm
	dc.w	46+02*$100
	dc.w	47+03*$100
	dc.w	48+02*$100
	dc.w	49+03*$100
	dc.w	50+02*$100
	dc.w	51+03*$100
	dc.w	52+02*$100
	dc.w	53+03*$100
	dc.w	$ff00
	dc.l	kira_anm
 	

llmp_anm
	dc.w	04+03*$100
	dc.w	01+04*$100
	dc.w	02+05*$100
	dc.w	03+03*$100
	dc.w	02+04*$100
	dc.w	01+05*$100
	dc.w	$ff00
	dc.l	llmp_anm

slmp_anm0
slmp_anm1
slmp_anm2
slmp_anm3
slmp_anm4
	dc.w	05+03*$100
	dc.w	06+04*$100
	dc.w	07+05*$100
	dc.w	$ff00
	dc.l	slmp_anm4

metr_anm
	dc.w	22+03*$100
	dc.w	23+04*$100
	dc.w	24+05*$100
	dc.w	23+07*$100
	dc.w	$ff00
	dc.l	metr_anm

kemu_anm0
kemu_anm1
	dc.w	16+03*$100
	dc.w	17+04*$100
	dc.w	18+05*$100
	dc.w	19+04*$100
	dc.w	20+05*$100
	dc.w	$ff00
	dc.l	kemu_anm0

poko_anm
	dc.w	25+03*$100
	dc.w	26+04*$100
	dc.w	27+05*$100
	dc.w	$ff00
	dc.l	poko_anm


powa_anm
	dc.w	28+03*$100
	dc.w	29+03*$100
	dc.w	30+03*$100
	dc.w	31+03*$100
	dc.w	32+03*$100
	dc.w	33+03*$100
	dc.w	00+60*$100
	dc.w	$ff00
	dc.l	powa_anm


lebe_anm
	dc.w	54+30*$100
	dc.w	55+28*$100
	dc.w	56+50*$100
	dc.w	55+10*$100
	dc.w	54+20*$100
	dc.w	55+20*$100
	dc.w	$ff00
	dc.l	lebe_anm


been_anm:
	dc.w	34+07*$100
	dc.w	35+08*$100
	dc.w	36+07*$100
	dc.w	35+08*$100
	dc.w	$ff00
	dc.l	been_anm

been_anm2:
	dc.w	37+06*$100
	dc.w	38+07*$100
	dc.w	39+05*$100
	dc.w	38+07*$100
	dc.w	$ff00
	dc.l	been_anm2



robo_anm:

	dc.w	40+07*$100
	dc.w	41+08*$100
	dc.w	42+07*$100
	dc.w	43+08*$100
	dc.w	44+07*$100
	dc.w	45+08*$100
	dc.w	$ff00
	dc.l	robo_anm







	rts

set_kemuri:




	rts

;------------------------------------------------------------
;	デモフィールド画面
;------------------------------------------------------------
cp0:		set	$0000
cp1:		set	$2000
cp2:		set	$4000
cp3:		set	$6000
pri:		set	$8000
off:		set	0
chrtop:		set	$100
chrtop2:	set	$200
;	fix1_amap	40x28cell cp0
;	fix1_bmap	40x28cell cp1
;	cgtop = $0200 .. 512 cell ( obj/fix1_all.s28)

	public	set_field_mapa
	public	set_field_mapb0
	public	set_field_mapb1
	public	set_field_mapb2

	public	set_menu_mapa
	public	set_menu_mapa2
	public	set_over_mapa,set_over_mapb
	public	set_lank_mapb
	public	set_field_chr
set_field_chr:
	tst.b	field_cnt
	beq.b	field_chr0
	lea	fix2_chr_all,a0
	move.w	#chrtop2*$20,d0
	di
	jsr	bitdev
	ei
	lea	bgopnchr,a0
	move.w	#$90*$20,d0
	bra	_ld_cmm_

field_chr0
	lea	fix1_chr_all,a0
	move.w	#chrtop*$20,d0
	bra	_ld_cmm_
	public	set_koware_chr
set_koware_chr:
	lea	fix3_chr_fix,a0
	move.w	#chrtop2*$20,d0
;	bra	_ld_cmm_

_ld_cmm_
	di
	jsr	bitdev	
	ei
	rts
;---------------------------------------------------
;	field map
;	field_cnt=0 yama
;		 =1 kikai 
set_field_mapa:
	tst.b	field_cnt
	beq.b	field_mapa_0
	bra	field_mapa_2

field_mapa_0
	lea	ptn_a+(36*64+00)*2,a1 	;表示位置 
	lea	fix1_amap,a0
	move.w	#pri+cp0+chrtop,d0		;base cell
	move.w	#40-1,d1		; H size
	move.w	#28-1,d2		; V size
	bra	_amap_

field_mapa_2
	lea	fix2_amap,a0
	lea	ptn_a+(36*64+00)*2,a1
	move.w	#cp0+chrtop2,d0
	move.w	#40-1,d1
	move.w	#19-1,d2
	lea	fix2_amap_pri,a3
	bra	_amap_pri
;-------------------------------------------------------
set_field_mapb0:
	tst.b	field_cnt
	bne.b	field_mapb0_2
field_mapb0_0
	lea	ptn_b+(44*64+00)*2,a1 	;表示位置 
	lea	fix1_bmap_kumo,a0
	move.w	#cp1+chrtop,d0		;base cell
	move.w	#32-1,d1		; H size
	move.w	#11-1,d2		; V size
	bra	_amap_
field_mapb0_2
	lea	fix2_bmap_kabe,a0
	lea	ptn_b+(44*64+00)*2,a1
	move.w	#cp3+chrtop2,d0
	move.w	#40-1,d1
	move.w	#19-1,d2
	bra	_amap_
;------------------------------------------------------	
set_field_mapb1:
	tst.b	field_cnt
	bne.b	field_mapb1_2
field_mapb1_0
	lea	ptn_b+(44*64+32)*2,a1
	lea	fix1_bmap_kumo,a0
	move.w	#cp1+chrtop,d0
	move.w	#32-1,d1
	move.w	#11-1,d2
	bra	_amap_
field_mapb1_2
	lea	fix2_bmap_yuka,a0
	lea	ptn_a+(55*64+00)*2,a1
	move.w	#cp0+chrtop2,d0
	move.w	#40-1,d1
	move.w	#09-1,d2
	bra	_amap_

set_field_mapb2:
	tst.b	field_cnt
	bne.b	field_map_nop
	lea	ptn_b+(55*64+00)*2,a1		;+11
	lea	fix1_bmap_yama,a0
	move.w	#cp1+chrtop,d0
	move.w	#40-1,d1
;	move.w	#10-1,d2
	move.w	#9-1,d2
	bra	_bmap2_
field_map_nop
	rts

set_menu_mapa:
	lea	ptn_a+(03*128+03)*2,a1	;メニューボード
	lea	fix5_amap_menu,a0
	move.w	#pri+cp3+chrtop+$090,d0
	move.w	#34-1,d1
	move.w	#20-1,d2
	bra	_amap_

set_menu_mapa2:
	lea	ptn_a+(06*128+47)*2,a1	;メニューボード
	lea	fix5_amap_start,a0
	move.w	#pri+cp3+chrtop+$090,d0
	move.w	#26-1,d1
	move.w	#12-1,d2
	bra	_amap_

set_over_mapa:
	lea	ptn_a+(00*64+00)*2,a1	;コンティニュー _A
	lea	fix4_amap_robo,a0
	move.w	#off+cp0+$2a0,d0
	move.w	#40-1,d1
	move.w	#28-1,d2
	lea	fix4_amap_pri,a3
	bra	_amap_pri

set_over_mapb:
	lea	ptn_b+(00*64+00)*2,a1	;continue _B
	lea	fix4_bmap_kabe,a0
	move.w	#off+cp1+$2a0,d0
	move.w	#40-1,d1
	move.w	#15-1,d2
	bra	_amap_

set_lank_mapb:
	lea	ptn_b+(00*64+00)*2,a1
	lea	fix6_bmap_board,a0
	move.w	#off+cp3+$280,d0
	move.w	#40-1,d1
	move.w	#28-1,d2
;	bra	_amap_


_amap_
	di
	jsr	mapdevr_box
	ei
	rts
_amap_pri
	di
	jsr	mapdevr_box_pri
	ei
	rts
;------------------------------------------

set_mapb_star:
	push	a0
	lea	ptn_b+(44*64+00)*2,a1
	lea	fix7_bmap_star,a0
	move.w	#off+cp2+$000,d0
	move.w	#40-1,d1
	move.w	#10-1,d2
	bsr	_amap_
	pop	a0
	rts

set_chr_star:
	push	a0
	lea	fix7_chr_fix,a0
	moveq	#0,d0
	jsr	bitdev
	pop	a0
	rts


;^^---------------------------------

	public	set_menu_mapb0,set_menu_mapb1
	public	set_menu_mapb2,set_menu_mapb3
	public	set_menu_mapb4




set_menu_mapb4:
	lea	ptn_b+(19*128+00)*2,a1		;+11
	lea	fix5_bmap_yama,a0
	move.w	#cp1+$190,d0
	move.w	#40-1,d1
	move.w	#10-1,d2
	bra	_bmap2_

set_menu_mapb0
	lea	ptn_b+(00*128+00)*2,a1
	bra	_menu_b_kumo
set_menu_mapb1:
	lea	ptn_b+(00*128+32)*2,a1		;+11
	bra	_menu_b_kumo
set_menu_mapb2
	lea	ptn_b+(00*128+64)*2,a1
	bra	_menu_b_kumo
set_menu_mapb3:
	lea	ptn_b+(00*128+96)*2,a1		;+11
_menu_b_kumo
	lea	fix5_bmap_kumo,a0
	move.w	#cp1+$190,d0
	move.w	#32-1,d1
	move.w	#19-1,d2
_bmap2_
	di
	jsr	mapdevr_box
	ei
	rts
;--------------------------------------------
chrtop:		set	$200
	public	set_amap_kikai,set_amap_kikai2,set_amap_kikai3
set_amap_kikai3:
	lea	fix3_amap,a0
	lea	ptn_a+(36*64+00)*2,a1
	bra.b	sak_01
set_amap_kikai2:
	lea	fix3_amap,a0
	bra	sak_00
set_amap_kikai:
	lea	fix2_amap,a0
sak_00
	lea	ptn_a+(00*64+00)*2,a1
sak_01
	di
	move.w	#cp0+chrtop,d0
	move.w	#40-1,d1
	move.w	#19-1,d2
	lea	fix2_amap_pri,a3
	jsr	mapdevr_box_pri
	ei
	rts

	public	set_bmap_kabe,set_bmap_kabe2,set_bmap_kabe3
set_bmap_kabe3:
	lea	fix3_bmap_kabe,a0
	lea	ptn_b+(44*64+00)*2,a1
	bra.b	sbk_01
set_bmap_kabe2:
	lea	fix3_bmap_kabe,a0
	bra.b	sbk_00
set_bmap_kabe:
	lea	fix2_bmap_kabe,a0
sbk_00
	lea	ptn_b+(00*64+00)*2,a1
sbk_01
	di
	move.w	#cp3+chrtop,d0
	move.w	#40-1,d1
	move.w	#19-1,d2
	jsr	mapdevr_box
	ei
	rts

	public	set_bmap_yuka,set_bmap_yuka2,set_bmap_yuka3
set_bmap_yuka3:
	lea	fix3_bmap_yuka,a0
	lea	ptn_a+(55*64+00)*2,a1
	bra.b	sby_01
set_bmap_yuka2:
	lea	fix3_bmap_yuka,a0
	bra.b	sby_00
set_bmap_yuka:
	lea	fix2_bmap_yuka,a0
sby_00
	lea	ptn_b+(19*64+00)*2,a1
sby_01
	di
	move.w	#cp0+chrtop,d0
	move.w	#40-1,d1
	move.w	#09-1,d2
	jsr	mapdevr_box
	ei
	rts

	public	clearscreen
clearscreen:
	moveq	#0,d0
	jmp	vdpcom

;------------------------------------------------
;	フィールド上の研究所
;------------------------------------------------

	public	robokichi_init
robokichi_init:
	tst.b	field_cnt
	bne	field_demo_2

field_demo_0

	lea	?act,a1
	jsr	make_sact
	bcs.b	?nt
	move.b	#64,chrnum(a1)
	move.b	#57,typenum(a1)
	move.l	#?anm,table_pc(a1)
	move.b	#$080,chrstatus(a1)
	move.b	#$20,change_timer(a1)
	move.w	#-$020,py_h(a1)
	move.w	#+$0f1,px_h(a1)	
?nt
	rts
?act
	jmp	pat_set
	rts
?anm
	dc.w	57+03*$100
	dc.w	$ff00
	dc.l	?anm

;----------------------------------------
field_demo_2
	jmp	set_lamp		;ぴかぴかランプ
;-----------------------------------
	public	robokichi_init2
robokichi_init2:

	lea	?act,a1
	jsr	make_sact
	bcs.b	?nt
	move.b	#64,chrnum(a1)
	move.b	#67,typenum(a1)
	move.l	#?anm,table_pc(a1)
	move.b	#$080,chrstatus(a1)
	move.b	#$20,change_timer(a1)
	move.w	#-$020,py_h(a1)
	move.w	#+$0f2,px_h(a1)	
?nt
	rts
?act
	jmp	pat_set
	rts
?anm
	dc.w	67+03*$100
	dc.w	$ff00
	dc.l	?anm

;---------------------------------------------------
	public	robokichi_kemuri_init
robokichi_kemuri_init:

	lea	?act,a1
	jsr	make_sact
	bcs.b	?nt
	move.b	#64,chrnum(a1)
	move.b	#68,typenum(a1)
	move.l	#?kem,table_pc(a1)
	move.b	#$80,chrstatus(a1)
	move.b	#$03,change_timer(a1)
	move.w	#$ffc6,py_h(a1)
	move.w	#$00e2,px_h(a1)	
?nt
	rts
?act
	jmp	pat_set
	rts
?kem:
	dc.w	68+05*$100
	dc.w	69+04*$100
	dc.w	70+05*$100
	dc.w	71+04*$100
	dc.w	72+05*$100
	dc.w	$ff00
	dc.l	?kem
	public	robokichi_kemu2_init
robokichi_kemu2_init:
	lea	?act,a1
	jmp	make_act

?act
	tst.b	title_flg
	bne.w	?nt

	addq	#1,count_0(a0)
	move.w	count_0(a0),d0
	andi.w	#7,d0
	bne.b	?nt

	lea	?kemact,a1
	jsr	make_sact
	bcs.b	?nt

	move.b	#64,chrnum(a1)
	move.b	#79,typenum(a1)
;	move.l	#?kem,table_pc(a1)
	move.b	#$80,chrstatus(a1)
	move.b	#$03,change_timer(a1)
	move.w	#0,count_0(a1)

	jsr	rnd
	andi.w	#$001f,d0
	addi.w	#-$040,d0
	move.w	d0,py_h(a1)
	jsr	rnd
	andi.w	#$001f,d0
	addi.w	#+$0e2,d0
	move.w	d0,px_h(a1)
?nt
	rts

?kemact:
	tst.b	title_flg
	bne.s	?nt0
	addq	#1,count_1(a0)
	move.w	count_1(a0),d1
	andi.w	#3,d1
	bne.b	?nt0

	moveq	#0,d0
	move.w	count_0(a0),d0
	move.b	?kem(pc,d0.w),d0
	bmi.b	?kill
	move.b	d0,typenum(a0)
	addq	#1,count_0(a0)
?nt0
	rts
?kill
	jmp	kill_act
?kem:
	dc.b	79,80,81,82,-1

;---------------------------------------------------
;---------------------------------------------------
;	流星と星のまばたきを制御する
;---------------------------------------------------
;	ctrl_cnt+00	流れ星の発生頻度 $00,$3f,$7f,$ff,$1ff
;	        +02	Dust Color
;	        +04	Dust & Color Kill Switch (0:off / 1:on)
;		+06	Karbancle

_cp2_00:	set	(02*16+00)*2
_cp2_01:	set	(02*16+01)*2
_cp2_02:	set	(02*16+02)*2
_cp2_03:	set	(02*16+03)*2
_cp2_04:	set	(02*16+04)*2
_cp2_05:	set	(02*16+05)*2
_cp2_06:	set	(02*16+06)*2
_cp2_07:	set	(02*16+07)*2
_cp2_08:	set	(02*16+08)*2
_cp2_09:	set	(02*16+09)*2
_cp2_10:	set	(02*16+10)*2
_cp2_11:	set	(02*16+11)*2
_cp2_12:	set	(02*16+12)*2
_cp2_13:	set	(02*16+13)*2
_cp2_14:	set	(02*16+14)*2
_cp2_15:	set	(02*16+15)*2
dustdata:	set	*
	dc.w	$07f,$0ff,$1ff,$1ff



	public	stardust_init
stardust_init:
	move.w	#0,ctrl_cnt+4			; kill sw= off
	move.w	#1,ctrl_cnt+6

	lea	dustact,a1			;流星
	jsr	make_act
	bcs.b	?nx
	move.w	#08*60,count_0(a1)
	move.w	#$1ff,ctrl_cnt+0
;;	moveq	#0,d0
;;	move.b	difficulty,d0
;;	add.w	d0,d0
;;	move.w	dustdata(pc,d0.w),ctrl_cnt+0

?nx
	lea	?cpact,a1		;まばたき
	jmp	make_act


;-------------------------------------------

?cpact:
	moveq	#0,d0
	move.l	d0,count_0(a0)		;dust color cnt.
	
	move.w	#12*60,d0
	jsr	act_for
	jsr	act_next

?loop
	addi.w	#$0080,px_h(a0)		;star flash #0
	addi.w	#$00c0,px_l(a0)		;star flash #1
	addi.w	#$0060,py_h(a0)		;star flash #2	
	addi.w	#$0100,py_l(a0)		;star flash #3

	move.b	px_h(a0),d0
	lea	starcol+00,a1
	bsr	_set_col_
	move.w	(a1),palbuf+_cp2_04

;	move.b	px_l(a0),d0
;	lea	starcol+08,a1
;	bsr	_set_col_
;	move.w	(a1),palbuf+_cp2_06

	move.b	py_h(a0),d0
	lea	starcol+16,a1
	bsr	_set_col_
	move.w	(a1),palbuf+_cp2_06

;	move.b	py_l(a0),d0
;	lea	starcol+24,a1
;	bsr	_set_col_
;	move.w	(a1),palbuf+_cp2_07

	move.w	ctrl_cnt+2,d0
	
	lea	dustcol,a1
	move.w	d0,d1
	asl.w	#3,d0
	add.w	d1,d1
	add.w	d1,d1
	add.w	d1,d0		;x10
	adda.w	d0,a1				
	move.w	(a1)+,palbuf+_cp2_03
	move.w	(a1)+,palbuf+_cp2_10
	move.w	(a1)+,palbuf+_cp2_12
	move.w	(a1)+,palbuf+_cp2_13
	move.w	(a1)+,palbuf+_cp2_14
	move.w	(a1)+,palbuf+_cp2_15

	lea	palbuf+02*32,a2
	moveq	#2,d0			;cp2
	jsr	restore

	tst.w	ctrl_cnt+4
	bne.b	?kill
	rts
?kill
	jmp	kill_act	

_set_col_:
	andi.w	#7,d0
	add.w	d0,d0
	adda.w	d0,a1
	rts

;--------------------------------------------
;	STARDUST
;	流    星
;--------------------------------------------
dustact:
	subq	#1,count_0(a0)
	bpl	?nt	
	jsr	act_next
?next
	jsr	rnd
	andi.w	#7,d0
	move.w	d0,ctrl_cnt+2	; dust color

	jsr	rnd
	and.w	ctrl_cnt+0,d0
	addi.w	#1*60,d0

	move.w	d0,count_0(a0)	;next stardust
	jsr	act_next

	tst.w	ctrl_cnt+4	; kill switch
	bne	?kill

	subq	#1,count_0(a0)
	bpl	?nt

	lea	stardust,a1
	jsr	make_sact
	bcs	?nt0
;;	move.w	#-$040,py_h(a1)
;;	move.w	#+$140,px_h(a1)
	jsr	rnd
	andi.w	#$3f,d0
	subi.w	#$1f,d0
	addi.w	#+$160,d0
	move.w	d0,px_h(a1)

	jsr	rnd
	andi.w	#$1f,d0
	subi.w	#$0f,d0
	addi.w	#-$050,d0
	move.w	d0,py_h(a1)
	jsr	rnd
	andi.l	#3,d0
	add.w	d0,d0
	addi.l	#star_ptn,d0
	move.l	d0,table_pc(a1)

		
	move.b	#64,chrnum(a1)
	move.b	#73,typenum(a1)
	move.b	#$80,chrstatus(a1)
	move.b	#$01,change_timer(a1)
	move.w	#0,count_0(a1)
;-----------------------------
	jsr	rnd
	andi.w	#$1ff,d0
	addi.w	#$100,d0
	move.w	d0,d1		; speed

	jsr	rnd
	andi.w	#$03f,d0
	addi.w	#$0c9,d0
	move.w	d0,d7

	jsr	sin
	move.l	d2,dx_h(a1)
	move.w	d7,d0
	jsr	cos
	move.l	d2,dy_h(a1)

?nt0
	jmp	?next		;kill_act
?nt:
	rts
?kill:
	jmp	kill_act
;----------------
	public	stardust
stardust:
	move.b	#$bf,chrstatus(a0)
	jsr	chrmove
	jsr	pat_set
	bcs.b	?kill
	rts
?kill
	jmp	kill_act

;---------------------------------------------------
star_ptn:
	dc.w	73+01*$100
	dc.w	84+01*$100
	dc.w	85+01*$100
	dc.w	86+02*$100
	dc.w	87+04*$100
	dc.w	88+07*$100
	dc.w	89+08*$100
	dc.w	87+03*$100
	dc.w	85+02*$100
	dc.w	73+01*$100

	dc.w	$ff00
	dc.l	star_ptn
;---------------------------------------------------
 
starcol:
 dc.w	$422,$222,$422,$442,$422,$424,$422,$402		;no.02 (422)
 dc.w	$866,$846,$866,$a64,$866,$846,$866,$864		;no.04 (866)
 dc.w	$a08,$a28,$a08,$a28,$a08,$a28,$a08,$a28		;no.05 (a08)
 dc.w	$eee,$eec,$ece,$eee,$eec,$ece,$eee,$cee		;no.07 (eee)

dustcol:
;no.	03   10   12   13   14   15
 dc.w	$400,$640,$864,$a86,$ca8,$eea
 dc.w	$040,$064,$486,$6a8,$8ca,$aee
 dc.w	$004,$406,$648,$86a,$a8c,$eae
 dc.w	$440,$664,$886,$aa8,$cca,$eec
 dc.w	$044,$466,$688,$8aa,$acc,$cee
 dc.w	$404,$646,$868,$a8a,$cac,$ece
 dc.w	$400,$600,$820,$a40,$c80,$ee0
 dc.w	$040,$060,$082,$0a4,$0c8,$0ee


;------------------------------------
;	カーバンクルのＡＣＴ
;------------------------------------


	public	final_kar_init1
final_kar_init1:
	move.w	#30*60,d0		; wait time (act_for)

	tst.b	difficulty
	bne.b	?nt

	lea	?act,a1
	jsr	make_act

	move.w	#50*60,d0		; wait time (act_for)
	rts

;-----------------------------

?act:
	move.w	#0,ctrl_cnt+6
	jsr	act_next
?lp

	lea	cast_kar2,a1
	jsr	make_act
	bcs.b	?nt
	move.w	ctrl_cnt+6,d0
	move.w	d0,count_1(a1)
	addq	#1,d0
	cmpi.w	#7,d0
	beq.b	?kill
	move.w	d0,ctrl_cnt+6

	jsr	rnd
	andi.w	#$3f,d0
	addi.w	#$3f,d0
	move.w	d0,count_0(a0)
	jsr	act_next

	subq	#1,count_0(a0)
	bmi.b	?lp
?nt
	rts
?kill
	jmp	kill_act



;-----------------------------------
tbl0:	set	*
;               h_pos     v_pos
	dc.w	021*8+128,028*8
	dc.w	004*8+128,022*8
	dc.w	008*8+128,024*8
	dc.w	016*8+128,026*8
	dc.w	024*8+128,023*8
	dc.w	032*8+128,025*8
	dc.w	038*8+128,027*8
	dc.w	-1

cast_kar2:
	move.l	#?ptbl0,table_pc(a0)
	move.w	#64*2,d0
	jsr	act_for
	jsr	act_next
	

	move.b	#10010101b,chrstatus(a0)
	move.b	#8,chrnum(a0)
	move.b	#0,typenum(a0)

	move.w	count_1(a0),d0
	asl.w	#2,d0
	move.w	tbl0+0(pc,d0.w),px_h(a0)	;x
	move.w	tbl0+2(pc,d0.w),count_0(a0)	;y
	move.w	#128-8*30,py_h(a0)

	move.w	#-1,scy(a0)
	move.w	#16*$100,sdy(a0)
	jsr	act_next
	
	move.w	scx(a0),py_h(a0)
	jsr	chrmove
	jsr	pat_set
	move.w	py_h(a0),scx(a0)
	addi.w	#128-8*30,py_h(a0)
	move.w	scx(a0),d0
	cmp.w	count_0(a0),d0
	bcc	?nt
	rts
?nt:
	move.l	#?ptbl,table_pc(a0)
	jsr	rnd
	andi.w	#3,d0
	asl.w	#6,d0
	addi.w	#32*60,d0
	move.w	d0,count_0(a0)
	move.b	#_land,d0
	jsr	sout
	jsr	act_next

	jsr	pat_set
	subq	#1,count_0(a0)
	bpl.b	?exi	

	move.l	#?ptbl3,table_pc(a0)
	move.b	#64,chrnum(a0)
	move.b	#91+9,typenum(a0)
	jsr	act_next
	jmp	pat_set

?exi
	rts

?ptbl
	dc.w	00+8*$100
	dc.w	01+8*$100
	dc.w	02+12*$100
	dc.w	01+8*$100
	
	dc.w	00+8*$100
	dc.w	03+8*$100
	dc.w	04+12*$100
	dc.w	03+8*$100
	dc.w	$ff00
	dc.l	?ptbl
?ptbl0:
	dc.w	05+1*$100
	dc.w	06+1*$100
	dc.w	07+1*$100
	dc.w	08+1*$100
	dc.w	$ff00
	dc.l	?ptbl0

;----------------
_se:	set	0+91
_so:	set	1+91
_ta:	set	2+91
_ti:	set	3+91
_L:	set	4+91
_tu:	set	5+91
_te:	set	6+91
_ka:	set	7+91
_ki:	set	8+91
_ku:	set	9+91
_ke:	set	10+91
_ko:	set	11+91



?ptbl1:
	dc.w	_se+34*$100	; いねむり
	dc.w	_so+38*$100
	dc.w	_se+34*$100
	dc.w	_so+38*$100
	dc.w	_se+34*$100
	dc.w	_so+48*$100
	dc.w	_ta+08*$100
	dc.w	_ti+32*$100
	dc.w	_L+008*$100
	dc.w	$ff00
	dc.l	?ptbl1

?ptbl2:
	dc.w	_tu+24*$100	;寝る
	dc.w	_te+24*$100
	dc.w	$ff00
	dc.l	?ptbl2


?ptbl3:
;	dc.w	_L+8*$100	; あくび
	dc.w	_ku+08*$100
	dc.w	_ki+16*$100
	dc.w	_ke+04*$100
	dc.w	_ko+04*$100
	dc.w	_ke+04*$100
	dc.w	_ko+04*$100
	dc.w	_ke+04*$100
	dc.w	_ko+04*$100
	dc.w	_ke+02*$100
	dc.w	_ko+02*$100
	dc.w	_ki+08*$100
	dc.w	_ku+16*$100
	dc.w	$ff00
	dc.l	?ptbl2
