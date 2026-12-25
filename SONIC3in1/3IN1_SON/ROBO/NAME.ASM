
;==================================
;	パターンネーム設定
;==================================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	include	.\INC\fix1_sym.inc
	
	public	setptn,	setwrt,	setrd,	get_number
	extern	get_blockadr,	get_puyoadr,	title_back
	extern	make_sact,pat_set,puyoword
	include	.\INC\mes.asm
	
;---------------------------------------------------
;	パターンネームの設定(VDP command の設定)
;---------------------------------------------------
setptn:
	move.w	vdpreq,d0
	beq	nt_setptn
	
	move.w	vdpreq,vdpreq_sv
	clr.w	vdpreq
	
	clr.w	d2
	move.b	regsv+16,d2
	andi.b	#00000011b,d2
	lsl.b	#1,d2
	move.w	tbl_vdpadr(pc,d2.w),d1	; d1.w <- v-ram step number
	
	subq.w	#1,d0			; d0.w <- counter
	lea	vdpbuf,a2
	
lp_setptn:
	push	d0-d1/a2
	bsr	setptn0
	pop	d0-d1/a2
	
	adda.l	#4,a2
	dbra	d0,lp_setptn
	
nt_setptn:
	rts
	
tbl_vdpadr:
	dc.w	32*2,	64*2,	128*2,	128*2
	
;-------------------------------------------------
;	ＶＤＰコマンドの実行
;	input)	a2 <- command data address
;-------------------------------------------------
setptn0:
	move.b	(a2),d2
	bpl	vdpcom_nm
	;bra	vdpcom_sp
	
;=========================================
;	ぷよ専用コマンド
;	input)	d1.w <- v-ram step
;		d2.b <- command code
;=========================================
vdpcom_sp:
	andi.w	#$007f,d2		; d2.w <- command code
	lsl.w	#2,d2
	movea.l	tbl_vdpcom_sp(pc,d2.w),a4
	jmp	(a4)
	
tbl_vdpcom_sp:
	dc.l	put_mes,	put_score0,	put_score1,	put_window
	dc.l	put_flame,	put_face,	put_point0,	put_point1
	dc.l	put_level,	put_fall,	set_tomei,	put_menu_window
	dc.l	open_window,	close_window,	clear_window,	put_kusa
;($90..)
	dc.l	put_cast,	put_castwindow,	put_count,	put_puyonum
	dc.l	put_face_battle,		put_face_level
	dc.l	put_title_back,			put_stage
;($98..)
	dc.l	put_gametime,			put_bonus
;($9a..)
	dc.l	put_monster_name,		put_window_bonus
;($9c..)
	dc.l	put_title_kar
;($9d..)
	dc.l	mes_cset	
;($9e..)
	dc.l	put_password
;($9f..)
	dc.l	open_window2
;-----------------------------------------------
;	メッセージのカラーチェンジ
;	input)	d1.w <- v-ram step
;		a2 <- command data address
;-----------------------------------------------
mes_cset:
	move.w	#$44,d2			; only mes 17
	lea	tbl_mes,a3
	movea.l	(a3,d2.w),a4		; a4 <- message data address
;	move.b	#$ff,d4
	move.w	(a4)+,d0		; d0.w <- message number-1
	move.w	2(a2),d4		; eor number
	clr.l	d3
?lp_put_cset:
	andi.b	#00000001b,d3
	adda.l	d3,a4
	clr.b	d3
	move.w	(a4)+,d5		; d5.w <- v_ram address
	move.w	(a4)+,d2		; d2.w <- data
	eor.w	d4,d2			; cge color
?lp:
	move.b	(a4)+,d2
	addq.b	#1,d3
	cmpi.b	#$ff,d2			; end check
	beq	?nt
;	bsr	put_mes_sub
	bsr	setwrt			; write please
	add.w	d1,d5
	move.w	d2,vdp_data
	addq.b	#1,d2
	bsr	setwrt
	sub.w	d1,d5
	addq.w	#2,d5
	move.w	d2,vdp_data
	bra	?lp
?nt:
	dbra	d0,?lp_put_cset
	rts
	
;put_mes_sub:
;	and.b	d4,d2
;	cmpi.b	#$fe,d2
;	beq	?nt
;	rts
;?nt:
;	move.b	3(a2),d2
;	addi.b	#55,d2
;	lsl.b	#1,d2
;	rts
	
;-----------------------------------------------
;	タイトル画面のカーバンクルを描く
;-----------------------------------------------
put_title_kar:
	move.w	2(a2),d5
	lea	tbl_title_kar,a4
	clr.w	d0
	move.b	1(a2),d0
	mulu	#12,d0
	adda.w	d0,a4
	move.w	#3-1,d3
	move.w	#2-1,d4
	bra	setptn_word0
	
tbl_title_kar:
	dc.w	$424BH,$424CH,$424DH
	dc.w	$4257H,$4258H,$4259H
	
	dc.w	$424FH,$4250H,$4251H
	dc.w	$425BH,$425CH,$425DH
	
	dc.w	$4252H,$4253H,$4254H
	dc.w	$425EH,$425FH,$4260H
	
	dc.w	$4a51H,$4a50H,$4a4FH
	dc.w	$4a5DH,$4a5CH,$4a5BH
	
	dc.w	$4a4DH,$4a4CH,$4a4BH
	dc.w	$4a59H,$4a58H,$4a57H
	
;--------------------------------------------
;	ボーナス表示用ウインドウを描く
;--------------------------------------------
put_window_bonus:
	move.w	#ptn_a+128*4+2*2,d2
	tst.b	player_flg
	beq	?nt
	move.w	#ptn_a+128*4+26*2,d2
?nt:
	clr.w	d5
	move.b	1(a2),d5
	subq.b	#1,d5
	lsl.w	#7,d5
	add.w	d2,d5
	lea	?tbl_up,a4
	move.w	#12-1,d3
	move.w	#2-1,d4
	bsr	setptn_word0
	
	clr.w	d5
	move.b	1(a2),d5
	neg.b	d5
	addi.b	#10+8,d5
	lsl.w	#7,d5
	add.w	d2,d5
	lea	?tbl_down,a4
	move.w	#12-1,d3
	move.w	#2-1,d4
	bra	setptn_word0


	
_adr	defl	$c000+$100+4*21*2+64
	
?tbl_up:
	dc.w	_adr+00,_adr+01,_adr+01,_adr+01,_adr+01,_adr+01
	
	dc.w	_adr+01,_adr+01,_adr+01,_adr+01,_adr+01,_adr+02

?tbl_down:
	dc.w	_adr+03,_adr-61,_adr-61,_adr-61,_adr-61,_adr-61
	
	dc.w	_adr-61,_adr-61,_adr-61,_adr-61,_adr-61,_adr+04
	
	dc.w	_adr+05,_adr+06,_adr+06,_adr+06,_adr+06,_adr+06
	
	dc.w	_adr+06,_adr+06,_adr+06,_adr+06,_adr+06,_adr+07	


;--------------------------------------------
;	アルルと敵キャラクタの名前表示
;--------------------------------------------
put_monster_name:
	lea	mes_arle_name,a1
	move.w	#4-1,d0
	move.w	#10100101b*$100,d6
	move.w	#ptn_a+15*2+4*128,d5
	tst.b	player_flg
	beq	?nt
	move.w	#ptn_a+21*2+4*128,d5
?nt:
	bsr	print_str
	
	clr.w	d0

;	move.b	monster,d0
	move.b	stage,d0

;	lsl.w	#2,d0
	lea	mes_monster_name,a1
;	adda.w	d0,a1
	
	move.w	#4-1,d0
	move.w	#10100101b*$100,d6
	move.w	#ptn_a+15*2+4*128,d5
	tst.b	player_flg
	bne	?nt0
	move.w	#ptn_a+21*2+4*128,d5
?nt0:
	bsr	print_str
	rts
	
mes_arle_name:
	dc.b	0
	dc.b	$6e
	dc.b	(64+'p'-'a')*2
	dc.b	0
	
mes_monster_name:
	dc.b	(64+'d'-'a')*2
	dc.b	(64+'r'-'a')*2
	dc.b	0
	dc.b	(64+'r'-'a')*2
	
;	dc.b	(64+'t'-'a')*2
;	dc.b	(64+'a'-'a')*2
;	dc.b	(64+'r'-'a')*2
;	dc.b	(64+'a'-'a')*2
	
;	dc.b	(64+'z'-'a')*2
;	dc.b	(64+'o'-'a')*2
;	dc.b	(64+'m'-'a')*2
;	dc.b	(64+'b'-'a')*2
	
;	dc.b	(64+'a'-'a')*2		;stage 1
;	dc.b	(64+'r'-'a')*2
;	dc.b	(64+'m'-'a')*2
;	dc.b	(64+'s'-'a')*2
	
;	dc.b	(64+'f'-'a')*2
;	dc.b	(64+'r'-'a')*2
;	dc.b	(64+'a'-'a')*2
;	dc.b	(64+'k'-'a')*2
	
;	dc.b	(64+'h'-'a')*2
;	dc.b	(64+'m'-'a')*2
;	dc.b	(64+'p'-'a')*2
;	dc.b	(64+'t'-'a')*2
	
;	dc.b	(64+'c'-'a')*2
;	dc.b	(64+'c'-'a')*2
;	dc.b	(64+'n'-'a')*2
;	dc.b	(64+'t'-'a')*2
	
;	dc.b	(64+'d'-'a')*2
;	dc.b	(64+'a'-'a')*2
;	dc.b	(64+'v'-'a')*2
;	dc.b	(64+'y'-'a')*2
	
;	dc.b	(64+'s'-'a')*2
;	dc.b	(64+'k'-'a')*2
;	dc.b	(64+'w'-'a')*2
;	dc.b	(64+'l'-'a')*2
	
;	dc.b	(64+'d'-'a')*2
;	dc.b	(64+'m'-'a')*2
;	dc.b	(64+'i'-'a')*2
;	dc.b	(64+'t'-'a')*2
;	
;	dc.b	(64+'g'-'a')*2
;	dc.b	(64+'r'-'a')*2
;	dc.b	(64+'n'-'a')*2
;	dc.b	(64+'d'-'a')*2
	
;	dc.b	(64+'s'-'a')*2
;	dc.b	(64+'p'-'a')*2
;	dc.b	(64+'i'-'a')*2
;	dc.b	(64+'k'-'a')*2
	
;	dc.b	(64+'s'-'a')*2
;	dc.b	(64+'i'-'a')*2
;	dc.b	(64+'r'-'a')*2
;	dc.b	0
	
;	dc.b	(64+'d'-'a')*2
;	dc.b	(64+'b'-'a')*2
;	dc.b	(64+'r'-'a')*2
;	dc.b	(64+'e'-'a')*2
	
;	dc.b	(64+'s'-'a')*2
;	dc.b	(64+'c'-'a')*2
;	dc.b	(64+'r'-'a')*2
;	dc.b	(64+'t'-'a')*2
	
;	dc.b	(64+'d'-'a')*2
;	dc.b	(64+'r'-'a')*2
;	dc.b	0
;	dc.b	(64+'r'-'a')*2
	
;-------------------------------
;	ゲーム時間の表示
;-------------------------------
put_gametime:
	move.w	#ptn_a+128*10+2*3,d5
	move.w	#10100101b*$100,d6
	lea	?mes0,a1
	move.w	#10-1,d0
	bsr	print_bonus
	
	move.w	#ptn_a+128*12+2*3,d5
	move.w	#10100101b*$100,d6
	lea	?mes1,a1
	move.w	#10-1,d0
	bsr	print_bonus
	
	move.w	2(a2),d2
	move.w	#ptn_a+128*12+2*4,d5
	move.w	#10000101b*$100,d6
	bra	put_number
?mes0:
	dc.b	(64+'p'-'a')*2
	dc.b	(64+'l'-'a')*2
	dc.b	(64+'a'-'a')*2
	dc.b	(64+'y'-'a')*2
	dc.b	0
	dc.b	(64+'t'-'a')*2
	dc.b	(64+'i'-'a')*2
	dc.b	(64+'m'-'a')*2
	dc.b	(64+'e'-'a')*2
	dc.b	0
?mes1:
	dc.b	0,	0,	0,	0,	0,	0,	0
	dc.b	(64+'s'-'a')*2
	dc.b	(64+'e'-'a')*2
	dc.b	(64+'c'-'a')*2
	
;-------------------------------------
;	ボーナスポイントの表示
;-------------------------------------
put_bonus:
	move.w	#ptn_a+128*14+2*3,d5
	move.w	#10100101b*$100,d6
	lea	?mes0,a1
	move.w	#10-1,d0
	bsr	print_bonus
	
	move.w	#ptn_a+128*16+2*3,d5
	move.w	#10100101b*$100,d6
	lea	?mes1,a1
	move.w	#10-1,d0
	bsr	print_bonus
	
	move.w	2(a2),d2
	move.w	#ptn_a+128*16+2*4,d5
	move.w	#10000101b*$100,d6
	bra	put_number
?mes0:
	dc.b	(64+'b'-'a')*2
	dc.b	(64+'o'-'a')*2
	dc.b	(64+'n'-'a')*2
	dc.b	(64+'u'-'a')*2
	dc.b	(64+'s'-'a')*2
	dc.b	0,	0,	0,	0,	0
?mes1:
	dc.b	0,	0,	0,	0,	0,	0,	0
	dc.b	(64+'p'-'a')*2
	dc.b	(64+'t'-'a')*2
	dc.b	(64+'s'-'a')*2
*-----------------------------------------------------------
*	password print
*-----------------------------------------------------------


put_password:
;	move.b	stage,d0
;	cmpi.b	#2,d0
;	beq	pas_ms2			;all stage clear message

	move.w	#ptn_a+128*18+2*3,d5
	move.w	#10100101b*$100,d6
	lea	mes0_password,a1
	move.w	#10-1,d0
	bsr	print_bonus

	public	puyopass
puyopass:
	lea	puyoword,a1
	moveq	#0,d1

	move.b	stage,d1
	subq	#3,d1
	bpl.b	?skp0
	moveq	#0,d1
?skp0	
;	subq	#3,d1
	asl.w	#3,d1
	adda.w	d1,a1
	move.b	difficulty,d1

	neg.w	d1
	subq	#1,d1
	andi.w	#3,d1
	add.w	d1,d1
	move.w	0(a1,d1.w),d1	
	move.w	d1,pass_word


	lea	?anmtbl,a3		;アニメーションテーブル
	lea	?postbl,a2	
	moveq	#4-1,d0
?lp
	lea	?act,a1
	jsr	make_sact
	bcs.b	?nt

	rol.w	#4,d1
	move.b	d1,d2
	andi.w	#$f,d2
	move.b	?puyodt_chr(pc,d2.w),chrnum(a1)
	move.b	?puyodt_typ(pc,d2.w),typenum(a1)
	asl.w	#2,d2
	move.l	?anmtbl(pc,d2.w),table_pc(a1)
	
	move.b	#$080,chrstatus(a1)
	move.b	(a2)+,d2
	move.b	(a2)+,change_timer(a1)
	move.w	(a2)+,d2
	move.w	(a2)+,py_h(a1)

	tst.b	player_flg
	beq.b	?skp
	addi.w	#$0c0,d2
?skp
	move.w	d2,px_h(a1)	

?nt
	dbra	d0,?lp
	rts

?act
	jmp	pat_set


	rts





;----------------------------------------
;	puyo puyo table
;----------------------------------------
?puyodt_chr
;		0  1  2  3  4  5  6  puyo no. 
	dc.b	00,01,05,04,03,06,25,-1
?puyodt_typ
	dc.b	00,00,00,00,00,00,10,-1

;		type   time  h    v	
?postbl
	dc.w	$00*100+93,$0a8,$128
	dc.w	$00*100+62,$0b8,$128
	dc.w	$00*100+72,$0c8,$128
	dc.w	$00*100+35,$0d8,$128

;----------------------------------------
;	pattern chg. table
;----------------------------------------
_A:	set	00
_J:	set	09
_K:	set	10


?anmtbl:
	dc.l	?anm,?anm,?anm,?anm,?anm,?ojm,?kar
?anm
	dc.w	02+03*$100
	dc.w	00+01*$100
	dc.w	03+02*$100
	dc.w	00+01*$100

	dc.w	02+03*$100
	dc.w	00+01*$100
	dc.w	03+02*$100
	dc.w	00+60*$100

	dc.w	$ff00
	dc.l	?anm

?ojm
	dc.w	00+60*$100
	dc.w	00+60*$100
	dc.w	$ff00
	dc.l	?ojm

?kar
	dc.w	10+$023*$100
	dc.w	11+$023*$100

;	dc.w	12+$023+$100
;	dc.w	13+$03+$100

	dc.w	$ff00
	dc.l	?kar



;------------------------------------------
;	print 'PASSWORD' message data
;------------------------------------------
mes0_password:
	dc.b	0	
	dc.b	(64+'p'-'a')*2
	dc.b	(64+'a'-'a')*2
	dc.b	(64+'s'-'a')*2
	dc.b	(64+'s'-'a')*2
	dc.b	(64+'w'-'a')*2
	dc.b	(64+'o'-'a')*2
	dc.b	(64+'r'-'a')*2
	dc.b	(64+'d'-'a')*2
	dc.b	0


mes1_password:
	dc.b	0	
	dc.b	(64+'a'-'a')*2
	dc.b	(64+'l'-'a')*2
	dc.b	(64+'l'-'a')*2
	dc.b	0
	dc.b	(64+'c'-'a')*2
	dc.b	(64+'l'-'a')*2
	dc.b	(64+'e'-'a')*2
	dc.b	(64+'a'-'a')*2
	dc.b	(64+'r'-'a')*2

;---------------------------------------------------
;	all stage clear message
;---------------------------------------------------
pas_ms2:
	move.w	#ptn_a+128*18+2*3,d5
	move.w	#10100101b*$100,d6
	lea	mes1_password,a1
	move.w	#10-1,d0
	bsr	print_bonus
	rts






	
;---------------------------------------------------
;	数値を表示(word:５桁)
;	input)	d2.w <- number
;		d5.w <- destination address
;		d6.w <- data
;---------------------------------------------------
put_number:
	tst.b	player_flg
	beq	nt_put_number
	addi.w	#2*24,d5
	
nt_put_number:
	clr.l	strings+0
	move.b	#1*2,strings+4		; '0'
	lea	strings+5,a1
?lp:
	andi.l	#$ffff,d2
	beq	?nt
	
	divu	#10,d2
	swap	d2
	addq.b	#1,d2
	lsl.b	#1,d2
	move.b	d2,-(a1)
	swap	d2
	bra	?lp
?nt:
	lea	strings+0,a1
	move.w	#5-1,d0
	bra	print_str
	
;---------------------------
;	ステージ表示
;---------------------------
col	macro	_0,	_1,	_2,	_3,	_4,	_5,	_6,	_7
	dc.b	_3*64+_2*16+_1*4+_0
	dc.b	_7*64+_6*16+_5*4+_4
	endm
	
put_stage:
	bsr	set_stage_a
	bsr	put_stage_a
	bsr	put_stage_b
	rts
	
;------------------------------------------------ ;
set_stage_a:
;	cmpi.b	#2+1,stage
;	bcs	?lesson
	cmpi.b	#8+3+1,stage
	bcc	?stage10
	
	lea	mes_stage0,a1
	bsr	?sub
	
	move.b	stage,d0
	subq.b	#3,d0
	lea	strings+6,a1
	bra	nt_stage_a
	
?stage10:
	lea	mes_stage1,a1
	bsr	?sub
	
	move.b	stage,d0
	subi.b	#10+3,d0
	lea	strings+7,a1
	bra	nt_stage_a
;?lesson:
;;	lea	mes_lesson,a1
;	bsr	?sub

;	move.b	stage,d0
;	lea	strings+7,a1
;	bra	nt_stage_a
?sub:
	move.w	#8-1,d0
	lea	strings,a2
?lp:
	move.b	(a1)+,(a2)+
	dbra	d0,?lp
	rts
	
nt_stage_a:
;	addq.b	#2,d0
	addi.b	#53+2,d0
	lsl.b	#1,d0
	move.b	d0,(a1)
	rts
	
mes_stage0:
	dc.b	(64+'s'-'a')*2
	dc.b	(64+'t'-'a')*2
	dc.b	(64+'a'-'a')*2
	dc.b	(64+'g'-'a')*2
	dc.b	(64+'e'-'a')*2
	dc.b	0,	0,	0
	
mes_stage1:
	dc.b	(64+'s'-'a')*2
	dc.b	(64+'t'-'a')*2
	dc.b	(64+'a'-'a')*2
	dc.b	(64+'g'-'a')*2
	dc.b	(64+'e'-'a')*2
	dc.b	0
	dc.b	(54+1)*2,	0
	
;mes_lesson:
;	dc.b	(64+'l'-'a')*2
;;	dc.b	(64+'e'-'a')*2
;	dc.b	(64+'s'-'a')*2
;	dc.b	(64+'s'-'a')*2
;	dc.b	(64+'o'-'a')*2
;	dc.b	(64+'n'-'a')*2
;	dc.b	0,	0
	
;------------------------------------------------ ;
put_stage_a:
	move.w	#ptn_a+128*10+2*16,d5
	move.w	#11000101b*$100,d6
	move.w	#8-1,d0
	lea	strings,a1
	bra	print_str
	
;------------------------------------------------ ;
put_stage_b:
	move.w	#ptn_b+128*10+2*16,d5
	move.w	#8-1,d3
	move.w	#2-1,d4
;	cmpi.b	#2+1,stage
;	bcs	?nt0				; 練習ステージ
	move.w	#11000000b*$100,d6
	lea	?tbl0,a4
;	cmpi.b	#10+1,stage
;	bcs	?nt
;	lea	?tbl1,a4
?nt:
	bra	setptn_byte0
;?nt0:
;	lea	?tbl2,a4
;	lea	?tbl3,a5
;	move.w	#10000000b*$100,d6
;	bra	setptn_color0
?tbl0:
	DB	011H,012H,013H,014H,015H,016H,017H,018H
	DB	022H,023H,024H,025H,026H,027H,028H,029H
;?tbl1:
;	DB	04FH,04EH,04FH,04EH,04FH,04EH,04FH,04EH
;	DB	053H,052H,053H,052H,053H,052H,053H,052H
;?tbl2:
;	DB	00DH,00EH,015H,016H,00DH,00EH,015H,016H
;	DB	00FH,010H,017H,018H,00FH,010H,017H,018H
;?tbl3:
;	col	0,	0,	2,	2,	2,	2,	0,	0
;	col	0,	0,	2,	2,	2,	2,	0,	0
	
;--------------------------------------------------
;	文字列表示
;	input)	a1 <- message data address
;		d0.w <- length-1
;		d5.w <- destination address
;		d6.w <- data
;--------------------------------------------------
print_bonus:			; ボーナスポイント表示専用
	tst.b	player_flg
	beq	print_str
	addi.w	#2*24,d5
	
print_str:
	move.b	(a1)+,d6
	jsr	setwrt
	add.w	d1,d5
	move.w	d6,vdp_data
	addq.b	#1,d6
	jsr	setwrt
	sub.w	d1,d5
	addq.w	#2,d5
	move.w	d6,vdp_data
	dbra	d0,print_str
	rts
	
;---------------------------------
;	タイトルの背景表示
;---------------------------------
put_title_back:
	move.w	#40-1,d3
	move.w	#1-1,d4
	move.w	2(a2),d5
	andi.w	#$ff00,d5
	addi.w	#ptn_b,d5
	
	clr.w	d0
	move.b	3(a2),d0
	mulu	#80,d0
	lea	title_back,a4
	adda.w	d0,a4
	bra	setptn_word0
	
;------------------------------------------
;	１Ｐモードのブロック数表示
;------------------------------------------
put_puyonum:
	move.w	#ptn_a+128*14+2*15,d5
	move.w	#10000101b*$100,d6
	tst.b	1(a2)
	beq	?nt
	move.w	#ptn_a+128*14+2*21,d5
	move.w	#10100101b*$100,d6
?nt:
	move.w	2(a2),d2
	lea	number+4,a3
	clr.l	(a3)+
	bsr	get_number0
	
;------------------------------------------------ ;
	lea	number+4,a3
	move.w	#4-1,d0
	
lp_put_puyonum:
	bsr	setwrt
	add.w	d1,d5
	move.b	(a3)+,d6
	addq.b	#1,d6
	lsl.b	#1,d6
	move.w	d6,vdp_data
	addq.b	#1,d6
	
	bsr	setwrt
	sub.w	d1,d5
	move.w	d6,vdp_data
	
	addq.w	#2,d5
	dbra	d0,lp_put_puyonum
	rts
	
;--------------------------------------
;	メニューのウインドウ表示
;--------------------------------------
put_menu_window:
	move.w	#16,d3			; width_x
	move.w	#11-2,d4		; width_y
	move.w	#ptn_a+256*7+2*11,d5
	
;------------------------------------------------ 上の部分を表示 ;
	bsr	setwrt
	add.w	d1,d5
	
	move.w	#$c4d8,vdp_data
	
	move.w	d3,d0
	subq.w	#1,d0
?lp:
	move.w	#$c4d9,vdp_data
	dbra	d0,?lp
	
	move.w	#$c4da,vdp_data
	
;------------------------------------------------ 中央部を表示 ;
	move.w	d4,d0
	subq.w	#1,d0
	
lp_put_menu_window:
	bsr	setwrt
	move.w	#$c4db,vdp_data
	
	move.w	d3,d2
	subq.w	#1,d2
?lp:
	move.w	#$8500,vdp_data
	dbra	d2,?lp
	move.w	#$c4dc,vdp_data
	
	add.w	d1,d5
	dbra	d0,lp_put_menu_window
	
;------------------------------------------------ 下の部分を表示 ;
	bsr	setwrt
	move.w	#$c4dd,vdp_data
	
	move.w	d3,d0
	subq.w	#1,d0
?lp0:
	move.w	#$c4de,vdp_data
	dbra	d0,?lp0
	
	move.w	#$c4df,vdp_data
	rts
	
;-----------------------------------------
;	コンティニュータイムの表示
;-----------------------------------------
put_count:
	moveq	#0,d0
	move.b	1(a2),d0
	moveq	#70,d3
	mulu	d3,d0		;x 70 byte
	lea	fix4_amap_suu,a3
	adda.w	d0,a3
	move.w	#ptn_b+(14*64+06)*2,d5

	moveq	#7-1,d4
loop0:	set	*
	jsr	setwrt
	addi.w	#64*2,d5
	
	moveq	#05-1,d3
loop1:	set	*
	move.w	(a3)+,d0
	addi.w	#$e200,d0
	move.w	d0,vdp_data
	dbra	d3,loop1
	dbra	d4,loop0
	rts		
;-----------------------------------------------
;	敵キャラクタ選択用カーソルの表示
;-----------------------------------------------
	if	0
put_cursor:
	lea	vdp_data,a3
	move.w	2(a2),d5
	subi.w	#128+2,d5
	bsr	setwr
	addi.w	#128,d5
	move.w	#$c5b8,(a3)
	move.w	#10-1,d2
?lp:
	move.w	#$c5b9,(a3)
	dbra	d2,?lp
	move.w	#$c5ba,(a3)
	
	move.w	#7-1,d2
?lp0:
	bsr	setwrt
	addi.w	#2*11,d5
	move.w	#$c5bb,(a3)
	bsr	setwrt
	addi.w	#128-2*11,d5
	move.w	#$c5bc,(a3)
	dbra	d2,?lp0
	
	bsr	setwrt
	move.w	#$c5bd,(a3)
	move.w	#10-1,d2
?lp1:
	move.w	#$c5be,(a3)
	dbra	d2,?lp1
	move.w	#$c5bf,(a3)
	rts
	
;------------------------------------------------
;	敵キャラクタ選択用カーソルの消去
;------------------------------------------------
delete_cursor:
	lea	vdp_data,a3
	move.w	2(a2),d5
	subi.w	#128+2,d5
	bsr	setwrt
	addi.w	#128,d5
	
	move.w	#12-1,d2
?lp:
	move.w	#$8500,(a3)
	dbra	d2,?lp
	
	move.w	#7-1,d2
?lp0:
	bsr	setwrt
	addi.w	#2*11,d5
	move.w	#$8500,(a3)
	bsr	setwrt
	addi.w	#128-2*11,d5
	move.w	#$8500,(a3)
	dbra	d2,?lp0
	
	bsr	setwrt
	move.w	#12-1,d2
?lp1:
	move.w	#$8500,(a3)
	dbra	d2,?lp1
	rts
	endif
	
;------------------------------
;	草ガサガサの表示
;------------------------------
put_kusa:
	move.w	#7-1,d3				; size_x-1
	move.w	#3-1,d4				; size_y-1
	move.w	#ptn_a+2*28+128*(64-3),d5	; v-ram address
	
	move.w	#$e100,d6			; data
	lea	tbl_kusa0,a4			; source address
	tst.b	1(a2)
	beq	setptn_byte0
	
	move.w	#$e900,d6
	lea	tbl_kusa1,a4
	bra	setptn_byte0
	
tbl_kusa0:
	dc.b	$fc,	$fc,	$ca,	$c8,	$f1,	$c0,	$fc
	dc.b	$d5,	$d6,	$cd,	$ce,	$cf,	$d0,	$d1
	dc.b	$df,	$e5,	$dd,	$de,	$df,	$e0,	$e1
	
tbl_kusa1:
	dc.b	$fc,	$c0,	$f1,	$c8,	$ca,	$fc,	$fc
	dc.b	$d1,	$d0,	$cf,	$ce,	$cd,	$d6,	$d5
	dc.b	$e1,	$e0,	$df,	$de,	$dd,	$e5,	$df
	
;-------------------------------------------
;	地上デモウインドウ内のクリア
;-------------------------------------------
clear_window:
	bsr	get_windowdat
	subq.w	#2,d3
	subq.w	#2,d4
	addi.w	#128*1+2,d5
	move.w	#$83fb,d6
	bra	setptn_full0
	
;------------------------------------------
;	地上デモのウインドウを開く
;------------------------------------------
open_window:
	bsr	get_windowdat
	movem.l	d3-d5,-(sp)
	lea	work_rotate,a1
?lp:
	bsr	setrd
	add.w	d1,d5
	
	move.w	d3,d0
?lp0:
	move.w	vdp_data,d2
	move.w	d2,(a1)+
	dbra	d0,?lp0
	dbra	d4,?lp
	movem.l	(sp)+,d3-d5
	
;------------------------------------------------ up ;
open_window0:
	subq.w	#2,d3
	subq.w	#2,d4
	
	addq.w	#2,d5
	bsr	setwrt
	subq.w	#2,d5
	add.w	d1,d5
	move.w	d3,d0
?lp:
	move.w	#$e3f8,vdp_data
	dbra	d0,?lp
	
;------------------------------------------------ middle ;
?lp0:
	bsr	setwrt
	add.w	d1,d5
	
	move.w	#$e3fa,vdp_data
	move.w	d3,d0
?lp1:
	move.w	#$e3fb,vdp_data
	dbra	d0,?lp1
	move.w	#$e3fc,vdp_data
	dbra	d4,?lp0
	
;------------------------------------------------ down ;
	addq.w	#2,d5
	bsr	setwrt
	subq.w	#2,d5
	move.w	d3,d0
?lp2:
	move.w	#$e3fe,vdp_data
	dbra	d0,?lp2
	rts
	
;------------------------------------------
;	地上デモのウインドウを開く２
;------------------------------------------
open_window2:
	bsr	get_windowdat
	movem.l	d3-d5,-(sp)
	lea	work_rotate,a1
?lp:
	bsr	setrd
	add.w	d1,d5
	
	move.w	d3,d0
?lp0:
	move.w	vdp_data,d2
	move.w	d2,(a1)+
	dbra	d0,?lp0
	dbra	d4,?lp
	movem.l	(sp)+,d3-d5
	
;------------------------------------------------ up ;
open_window3:
	subq.w	#2,d3
	subq.w	#2,d4
	
	addq.w	#2,d5
	bsr	setwrt
	subq.w	#2,d5
	add.w	d1,d5
	move.w	d3,d0
?lp:
	move.w	#$e1f8,vdp_data
	dbra	d0,?lp
	
;------------------------------------------------ middle ;
?lp0:
	bsr	setwrt
	add.w	d1,d5
	
	move.w	#$e1fa,vdp_data
	move.w	d3,d0
?lp1:
	move.w	#$e1fb,vdp_data
	dbra	d0,?lp1
	move.w	#$e1fc,vdp_data
	dbra	d4,?lp0
	
;------------------------------------------------ down ;
	addq.w	#2,d5
	bsr	setwrt
	subq.w	#2,d5
	move.w	d3,d0
?lp2:
	move.w	#$e1fe,vdp_data
	dbra	d0,?lp2
	rts
	
;--------------------------------------------
;	地上デモのウインドウを閉じる
;--------------------------------------------
close_window:
	bsr	get_windowdat
	lea	work_rotate,a4
	bra	setptn_word0
	
;---------------------------------------------------
;	ウインドウのデータを求める
;	output)	d3.w <- size_x-1
;		d4.w <- size_y-1
;		d5.w <- patturn name address
;---------------------------------------------------
get_windowdat:
	clr.w	d3
	move.b	1(a2),d3
	move.w	d3,d4
	andi.b	#00011111b,d3		; d3.w <- width_x
	lsr.b	#5,d4			; d4.w <- width_y
	
	;lsl.w	#1,d3
	addq.w	#1,d3			; d3.w <- size_x-1
	;mulu	#3,d4			; d4.w <- size_y-1
	add.w	d4,d4			; d4.w <- size_y-1
	
	move.w	2(a2),d5		; d4.w <- patturn name base address
	rts
	
;-----------------------------------------------------
;	透明ぷよのパターンジェネレータ書き換え
;-----------------------------------------------------
set_tomei:
	clr.w	d5
	move.b	1(a2),d5
	lsl.w	#7,d5			; 32*4=128
	addi.w	#$2f8*32,d5
	bsr	setrd
	
	lea	vdp_data,a3
	lea	openbuf,a4
	move.w	#(32*4)/2-1,d0
?lp:
	move.w	(a3),(a4)+
	dbra	d0,?lp
	
;------------------------------------------------ ;
	move.w	#$32c*32,d5
	bsr	setwrt
	
	lea	openbuf,a4
	move.w	#(32*4)/2-1,d0
?lp0:
	move.w	(a4)+,(a3)
	dbra	d0,?lp0
	rts
	
;------------------------------------------------
;	落下ぷよの表示
;	input)	d1.w <- v-ram step
;		a2 <- command data address
;------------------------------------------------
put_fall:
	lea	$ff0000,a0
	clr.l	d0
	move.w	2(a2),d0
	adda.l	d0,a0			; a0 <- act work address
	bclr	#4,chrstatus+1(a0)
	
	jsr	get_blockadr
	movea.l	a2,a3
	movea.l	a2,a4
	
	addi.w	#$100*10+4*5,d0		; d0.w <- vram address
	adda.l	#12*1,a2		; a2 <- block data address
	adda.l	#fallbuf-block,a3	; a3 <- fall buffer address
	adda.l	#checkbuf+12-block,a4	; a4 <- check buffer address + 12*1
	
	move.w	#12*12-2,d2		; counter
	move.w	#5,d3			; pointer(location_x)
	move.w	#11*2,d4		; pointer(location_y)
	
lp_put_fall:
	move.b	0(a3,d2.w),d5		; d5.b <- fallbuf
	beq	nt_put_fall
	
;------------------------------------------------ ;
	bsr	put_fall0
	bset	#4,chrstatus+1(a0)
	
;------------------------------------------------ ;
nt_put_fall:
	subi.w	#2*2,d0
	dbra	d3,?nt
	
	move.w	#5,d3
	subi.w	#$100-4*6,d0
	subq.w	#2,d4
?nt:
	subq.w	#2,d2
	bcc	lp_put_fall
	rts
	
;----------------------------------------------
;	落ちるぷよを１匹表示
;	input)	d0.w <- vram address
;		d2.w <- counter
;		d3.w <- pointer(location_y)
;		d4.w <- pointer(location_y)
;		d5.b <- put fall data
;----------------------------------------------
put_fall0:
	clr.w	d7			; table pointer
	lsl.b	#1,d5			; fall data(何ブロック落ちるのか)*2
	move.b	1(a3,d2.w),d6		; d6.b <- fall counter
	cmp.b	d5,d6
	bcs	nt_put_fall0		; 落下中
	
	move.b	d6,d7
	sub.b	d5,d7
	addi.w	#1,d7			; d7.w <- patturn number table address
	move.b	d5,d6
	subi.b	#1,d6			; d6.b <- ofset line number
	
;------------------------------------------------ 落下中 ;
nt_put_fall0:
	clr.w	d1
	move.b	(a4,d2.w),d1		; d1.b <- puyo data
	lsr.b	#3,d1
	andi.b	#00001100b,d1
	movea.l	tbl_put_fall(pc,d1.w),a5
	move.b	(a5,d7.w),d5
	bpl	?nt
	
	clr.b	0(a3,d2.w)		; 落下終了
	rts
	
?nt:
	clr.w	d1
	move.b	d6,d1
	lsl.w	#7,d1
	add.w	d0,d1			; d1.w <- vram address
	
	add.b	d4,d6			; d6.b <- location_y
	cmpi.b	#3,d6
	bcs	?nt0
	move.b	#2,d6
?nt0:
	tst.w	d7
	beq	?nt1
	
	move.b	#1,d6
?nt1:
	andi.w	#$00ff,d6		; d6.w <- location_y
	lsl.w	#2,d6
	movea.l	?tbl(pc,d6.w),a5
	
	swap	d0
	move.b	(a4,d2.w),d0		; d0.b <- puyo data
	move.b	d0,d7
	andi.b	#01110000b,d7
	cmpi.b	#01100000b,d7
	beq	?nt2			; 透明ぷよ
	
	or.b	d5,d7
	move.b	d7,d0
?nt2:
	jsr	get_puyoadr		; d0.w <- puyo patturn address
	jsr	(a5)
	swap	d0
	
	addq.b	#1,1(a3,d2.w)
	rts
	
?tbl:
	dc.l	put_puyo12,	put_puyo11,	put_puyo10
	
tbl_put_fall:
	dc.l	?ptbl0,	?ptbl1,	?ptbl2,	?ptbl3
	
?ptbl0:
	dc.b	1
	dc.b	1,2,2,2,1,3,3,1,2,2,2,1,3,3,1,2,2,1,3,1,2,$ff
?ptbl1:
	dc.b	1
	dc.b	2,2,2,2,1,3,1,2,1,3,1,2,1,3,1,2,1,3,1,2,1,3,$ff
?ptbl2:
	dc.b	1
	dc.b	1,2,2,2,2,3,3,2,2,2,2,3,3,2,1,3,3,1,3,3,1,$ff
?ptbl3:
	dc.b	1
	dc.b	$ff
	
;------------------------------------------------
;	落下ぷよを１匹表示する
;	input)	d0.w <- puyo patturn address
;		d1.w <- vram address
;------------------------------------------------
put_puyo10:				; 下から3line表示
	move.w	d1,d5
	;addi.w	#128*0,d5
	bsr	setwrt
	
	move.w	#$83fe,vdp_data
	move.w	#$83fe,vdp_data
	
put_puyo11:				; 下から2line表示
	move.w	d1,d5
	addi.w	#128*1,d5
	bsr	setwrt
	
	move.w	d0,d5
	;addq.w	#0,d5
	move.w	d5,vdp_data
	addq.w	#2,d5
	move.w	d5,vdp_data
	
put_puyo12:				; 下から1line表示
	move.w	d1,d5
	addi.w	#128*2,d5
	bsr	setwrt
	
	move.w	d0,d5
	addq.w	#1,d5
	move.w	d5,vdp_data
	addi.w	#2,d5
	move.w	d5,vdp_data
	rts
	
;---------------------------------------
;	レベル選択カーソルの表示
;---------------------------------------
put_level:
	clr.w	d2
	move.b	1(a2),d2
	lsl.b	#2,d2
	lea	tbl_window,a4
	movea.l	(a4,d2.w),a3
	
	bsr	get_put_level
	
	move.w	2(a2),d6
	andi.w	#$8000,d6
	
	clr.w	d2
	move.b	3(a2),d2
	mulu	#4*12,d2
	lea	tbl_put_level,a4
	adda.w	d2,a4
	
;-------------------------------------------------------------------- ;
	move.w	#2-1,d2
	btst	#1,gamemode
	beq	lp_put_level
	move.w	#4-1,d2
	
lp_put_level:
	bsr	setwrt
	add.w	d1,d5
	move.w	#6-1,d0
?lp:
	move.w	(a4)+,d3
	or.w	d6,d3
	move.w	d3,vdp_data
	dbra	d0,?lp
	dbra	d2,lp_put_level
	rts
	
tbl_put_level:
	dc.w	0,$0000+$00,$0400+$64,$0400+$66,$0000+$00,0	; 1
	dc.w	0,$0000+$00,$0400+$65,$0400+$67,$0000+$00,0
	dc.w	0,0,0,0,0,0,0,0,0,0,0,0
	
	dc.w	0,$0000+$00,$0400+$68,$0400+$6a,$0000+$00,0	; 2
	dc.w	0,$0000+$00,$0400+$69,$0400+$6b,$0000+$00,0
	dc.w	0,0,0,0,0,0,0,0,0,0,0,0
	
	dc.w	0,$0000+$00,$0400+$6c,$0400+$6e,$0000+$00,0	; 3
	dc.w	0,$0000+$00,$0400+$6d,$0400+$6f,$0000+$00,0
	dc.w	$0400+$e0,$0500+$74,$0500+$6c,$0500+$6c,$0500+$6c,$0500+$6c
	dc.w	$0400+$e1,$0500+$75,$0500+$6d,$0500+$6d,$0500+$6d,$0500+$6d
	
	dc.w	0,$0000+$00,$0400+$70,$0400+$72,$0000+$00,0	; 4
	dc.w	0,$0000+$00,$0400+$71,$0400+$73,$0000+$00,0
	dc.w	0,0,0,0,0,0,0,0,0,0,0,0
	
	dc.w	0,$0000+$00,$0400+$74,$0400+$76,$0000+$00,0	; 5
	dc.w	0,$0000+$00,$0400+$75,$0400+$77,$0000+$00,0
	dc.w	$0400+$e0,$0500+$7e,$0500+$6c,$0500+$6c,$0500+$6c,$0500+$6c
	dc.w	$0400+$e1,$0500+$7f,$0500+$6d,$0500+$6d,$0500+$6d,$0500+$6d
	
;----------------------------------------------------
;	レベル選択カーソル表示アドレスを求める
;----------------------------------------------------
get_put_level:
	btst	#1,gamemode
	beq	?nt
	
	clr.w	d5
	move.b	3(a2),d5
	lsr.b	#1,d5
	lsl.w	#2,d5
	addq.b	#3,d5
	mulu	d1,d5
	addq.w	#2*1,d5
	add.w	0(a3),d5
	rts
	
;------------------------------------------------ battle ;
?nt:
	clr.w	d5
	move.b	3(a2),d5		; d5.w <- cursor position (0..4)
	mulu	#3,d5
	addq.b	#2,d5
	mulu	d1,d5
	addq.w	#2*1,d5
	add.w	0(a3),d5
	rts
	
;-------------------------------
;	ウインドウの表示
;-------------------------------
put_window:
	clr.w	d2
	move.b	gamemode,d2
	andi.b	#00000010b,d2
	or.b	1(a2),d2
	lsl.b	#2,d2
	lea	tbl_window,a4
	movea.l	(a4,d2.w),a3
	
	tst.b	3(a2)
	bmi	delete_window
	
	clr.w	d5
	move.b	3(a2),d5
	mulu	d1,d5
	add.w	0(a3),d5		; d5.w <- destination address
	
	move.w	2(a3),d3		; d3.w <- size_x
	move.w	4(a3),d4		; d4.w <- size_y
	
	clr.w	d2
	move.b	3(a2),d2
	lsl.b	#1,d2
	sub.w	d2,d4			; d4.w <- size_y-turn*2
	
	move.w	6(a3),d6		; d6.w <- data
	
	clr.w	d2
	move.b	3(a2),d2
	mulu	d3,d2			; d2.w <- size_x*turn
	lsl.w	#1,d2
	movea.l	8(a3),a4		; a4 <- source data address
	adda.w	d2,a4
	
;------------------------------------------------ 上の部分を表示 ;
	bsr	setwrt
	add.w	d1,d5
	
	move.w	d3,d0
	addq.w	#2-1,d0
?lp:
	move.w	d6,vdp_data
	dbra	d0,?lp
	
	bsr	setwrt
	add.w	d1,d5
	
	move.w	#$c4d8,vdp_data
	
	move.w	d3,d0
	subq.w	#1,d0
?lp0:
	move.w	#$c4d9,vdp_data
	dbra	d0,?lp0
	
	move.w	#$c4da,vdp_data
	
;------------------------------------------------ 中央部を表示 ;
	move.w	d4,d0
	subq.w	#1,d0
	bmi	nt_put_window
	
lp_put_window:
	bsr	setwrt
	move.w	#$c4db,vdp_data
	
	move.w	d3,d2
	subq.w	#1,d2
?lp:
	move.w	(a4)+,vdp_data
	dbra	d2,?lp
	move.w	#$c4dc,vdp_data
	
	add.w	d1,d5
	dbra	d0,lp_put_window
	
;------------------------------------------------ 下の部分を表示 ;
nt_put_window:
	bsr	setwrt
	move.w	#$c4dd,vdp_data
	
	move.w	d3,d0
	subq.w	#1,d0
?lp0:
	move.w	#$c4de,vdp_data
	dbra	d0,?lp0
	
	move.w	#$c4df,vdp_data
	
	add.w	d1,d5
	bsr	setwrt
	move.w	d3,d0
	addq.w	#2-1,d0
?lp:
	move.w	d6,vdp_data
	dbra	d0,?lp
	rts
	
;----------------------------------
;	ウインドウを消去する
;----------------------------------
delete_window:
	move.w	4(a3),d5
	lsr.w	#1,d5
	addq.w	#1,d5
	mulu	d1,d5
	add.w	0(a3),d5		; d5.w <- destination address
	move.w	6(a3),d6		; d6.w <- data
	move.w	2(a3),d3		; d3 <- size_x
	
	bsr	setwrt
	add.w	d1,d5
	
	move.w	d3,d0
	addq.w	#2-1,d0
?lp:
	move.w	d6,vdp_data
	dbra	d0,?lp
	
	bsr	setwrt
	move.w	d3,d0
	addq.w	#2-1,d0
?lp0:
	move.w	d6,vdp_data
	dbra	d0,?lp0
	rts
	
;------------------------------------------------ ;
tbl_window:
	dc.l	wd00,	wd01,	wd02,	wd03
	
wd00:					; level選択#0
	dc.w	ptn_a+2*3+128*5
	dc.w	6,	14
	dc.w	$8000
	dc.l	window0
	
wd01:					; level選択#1
	dc.w	ptn_a+2*29+128*5
	dc.w	6,	14
	dc.w	$8000
	dc.l	window0
	
;------------------------------------------------ endless,mission ;
wd02:					; level選択#0
	dc.w	ptn_a+2*3+128*5
	dc.w	6,	14
	dc.w	$8000
	dc.l	window1
	
wd03:					; level選択#1
	dc.w	ptn_a+2*29+128*5
	dc.w	6,	14
	dc.w	$8000
	dc.l	window1
	
;--------------------------------------------------
;	ウィンドウのパターンネームテーブル
;--------------------------------------------------
bl	macro
	dc.w	$0000+$00,$0000+$00,$0000+$00,$0000+$00,$0000+$00,$0000+$00
	endm
	
window0:
	dc.w	$0000+$00,$0000+$00,$0400+$64,$0400+$66,$0000+$00,$0000+$00 ; 1
	dc.w	$0000+$00,$0000+$00,$0400+$65,$0400+$67,$0000+$00,$0000+$00
	bl
	dc.w	$0000+$00,$0000+$00,$0400+$68,$0400+$6a,$0000+$00,$0000+$00 ; 2
	dc.w	$0000+$00,$0000+$00,$0400+$69,$0400+$6b,$0000+$00,$0000+$00
	bl
	dc.w	$0000+$00,$0000+$00,$0400+$6c,$0400+$6e,$0000+$00,$0000+$00 ; 3
	dc.w	$0000+$00,$0000+$00,$0400+$6d,$0400+$6f,$0000+$00,$0000+$00
	bl
	dc.w	$0000+$00,$0000+$00,$0400+$70,$0400+$72,$0000+$00,$0000+$00 ; 4
	dc.w	$0000+$00,$0000+$00,$0400+$71,$0400+$73,$0000+$00,$0000+$00
	bl
	dc.w	$0000+$00,$0000+$00,$0400+$74,$0400+$76,$0000+$00,$0000+$00 ; 5
	dc.w	$0000+$00,$0000+$00,$0400+$75,$0400+$77,$0000+$00,$0000+$00
	
window1:
	bl
	dc.w	$0000+$00,$0000+$00,$0400+$64,$0400+$66,$0000+$00,$0000+$00 ; 1
	dc.w	$0000+$00,$0000+$00,$0400+$65,$0400+$67,$0000+$00,$0000+$00
	bl
	bl
	dc.w	$0000+$00,$0000+$00,$0400+$6c,$0400+$6e,$0000+$00,$0000+$00 ; 3
	dc.w	$0000+$00,$0000+$00,$0400+$6d,$0400+$6f,$0000+$00,$0000+$00
	
	dc.w	$0400+$e0,$0500+$74,$0500+$6c,$0500+$6c,$0500+$6c,$0500+$6c
	dc.w	$0400+$e1,$0500+$75,$0500+$6d,$0500+$6d,$0500+$6d,$0500+$6d
	
	dc.w	$0000+$00,$0000+$00,$0400+$74,$0400+$76,$0000+$00,$0000+$00 ; 5
	dc.w	$0000+$00,$0000+$00,$0400+$75,$0400+$77,$0000+$00,$0000+$00
	
	dc.w	$0400+$e0,$0500+$7e,$0500+$6c,$0500+$6c,$0500+$6c,$0500+$6c
	dc.w	$0400+$e1,$0500+$7f,$0500+$6d,$0500+$6d,$0500+$6d,$0500+$6d
	
	bl
	
;-----------------------------------------------
;	ゲーム用フォント表示
;	input)	d1.w <- v-ram step
;		a2 <- command data address
;-----------------------------------------------
put_mes:
	clr.w	d2
	move.b	1(a2),d2		; d2.w <- message data number
	lsl.w	#2,d2
	lea	tbl_mes,a3
	movea.l	(a3,d2.w),a4		; a4 <- message data address
	
	move.b	2(a2),d4
	beq	?nt
	bmi	?nt
	move.b	intcnt_v+1,d4
	andi.b	#00010000b,d4
	beq	?nt
	move.b	#$ff,d4
?nt:
	not.b	d4
	
	move.w	(a4)+,d0		; d0.w <- message number-1
	clr.l	d3
	
lp_put_mes:
	andi.b	#00000001b,d3
	adda.l	d3,a4
	clr.b	d3
	move.w	(a4)+,d5		; d5.w <- v_ram address
	bne	?nt0
	bsr	put_mes_sub0
?nt0:
	move.w	(a4)+,d2		; d2.w <- data
?lp:
	move.b	(a4)+,d2
	addq.b	#1,d3
	cmpi.b	#$ff,d2
	beq	?nt
	bsr	put_mes_sub
	
	bsr	setwrt
	add.w	d1,d5
	move.w	d2,vdp_data
	addq.b	#1,d2
	bsr	setwrt
	sub.w	d1,d5
	addq.w	#2,d5
	move.w	d2,vdp_data
	bra	?lp
?nt:
	dbra	d0,lp_put_mes
	rts
	
put_mes_sub0:
	push	d0-d1
	move.w	#ptn_a+128*2+2*2,d5
	move.b	3(a2),d0
	move.b	player_flg,d1
	eor.b	d1,d0
	beq	?nt
	move.w	#ptn_a+128*2+2*26,d5
?nt:
	add.w	(a4)+,d5
	pop	d0-d1
	rts
	
put_mes_sub:
	and.b	d4,d2
	cmpi.b	#$fe,d2
	beq	?nt
	rts
?nt:
	move.b	3(a2),d2
	addi.b	#55,d2
	lsl.b	#1,d2
	rts
	
;------------------------------------
;	スコア表示(player#0)
;------------------------------------
put_score0:
	move.w	scoreloc,d5
	move.w	#10000101b*$100,d2
	bra	put_score
	
;------------------------------------
;	スコア表示(player#1)
;------------------------------------
put_score1:
	move.w	#ptn_a+17*2+24*128,d5
	tst.b	player_flg
	beq	?nt
	move.w	#ptn_a+15*2+22*128,d5
?nt:
	move.w	#10100101b*$100,d2
	;bra	put_score
	
put_score:
	movem.l	d2,-(sp)
	lea	$ff0000,a3
	clr.l	d3
	move.w	2(a2),d3
	move.l	score(a3,d3.l),d2
	bsr	get_number
	movem.l	(sp)+,d2
	
;------------------------------------------------ ;
nt_put_score:
	lea	number,a3
	
	clr.w	d3
	bsr	setwrt
?lp:
	bsr	?sub
	move.w	d2,vdp_data
	addq.w	#1,d3
	cmpi.w	#8,d3
	bcs	?lp
	
	clr.w	d3
	add.w	d1,d5
	bsr	setwrt
	
?lp0:
	bsr	?sub
	addq.b	#1,d2
	move.w	d2,vdp_data
	addq.w	#1,d3
	cmpi.w	#8,d3
	bcs	?lp0
	rts
	
?sub:
	move.b	(a3,d3.w),d2
	bmi	?nt
	addq.b	#1,d2
	lsl.b	#1,d2
	rts
	
?nt:
	clr.w	d4
	move.b	d2,d4
	andi.b	#01111111b,d4
	move.b	tbl_put_score(pc,d4.w),d2
	rts
	
tbl_put_score:
	dc.b	$00,	$4a
	
;----------------------------------
;	得点表示(player#0)
;----------------------------------
put_point0:
	move.w	scoreloc,d5
	move.w	#10000101b*$100,d2
	bra	put_point
	
;----------------------------------
;	得点表示(player#1)
;----------------------------------
put_point1:
	move.w	#10100101b*$100,d2
	move.w	#ptn_a+17*2+24*128,d5
	tst.b	player_flg
	beq	?nt
	move.w	#ptn_a+15*2+22*128,d5
?nt:
	;bra	put_point
	
put_point:
	movem.l	d2,-(sp)
	
	lea	number,a3
	move.w	#8-1,d2
?lp:
	move.b	#$80,(a3)+
	dbra	d2,?lp
	
	lea	number+8,a3
	lea	$ff0000,a4
	clr.l	d3
	move.w	2(a2),d3
	move.w	rate(a4,d3.l),d2
	beq	?nt
	
	movem.l	d3,-(sp)
	bsr	get_number0
	movem.l	(sp)+,d3
	move.b	#$81,-(a3)
?nt:
	clr.l	d2
	move.w	point(a4,d3.l),d2
	divu	#10000,d2
	swap	d2			; 4桁で切捨て
	bsr	get_number0
	
	movem.l	(sp)+,d2
	bra	nt_put_score
	
;----------------------------------------
;	床が崩れるパターンを表示
;----------------------------------------
put_flame:
	bsr	get_flamenum
	lsl.b	#1,d2
	or.b	1(a2),d2
	move.b	player_flg,d0
	eor.b	d0,d2
	lsl.w	#2,d2
	lea	tbl_put_flame,a4
	movea.l	(a4,d2),a3			; a3.l <- address table pointer
	
	clr.w	d2
	move.b	3(a2),d2			; d2.w <- turn
	move.w	4(a3),d0			; d0.w <- data size
	mulu	d0,d2
	movea.l	0(a3),a4
	adda.w	d2,a4				; a4 <- sourse address
	
	move.w	8(a3),d6			; d6.w <- data
	move.w	10(a3),d3			; d3.w <- size_x-1
	move.w	#2-1,d4				; d4.w <- size_y-1
	move.w	12(a3),d5			; d5.w <- destination address#0
	bsr	put_flame0
	
	tst.b	3(a2)
	beq	nt_put_flame0
	
	cmpi.b	#5,3(a2)
	beq	nt_put_flame1
	rts
	
;------------------------------------------------ turn#0 : 初期化 ;
nt_put_flame0:
	move.w	6(a3),d6			; d6.w <- data
	move.w	#12-1,d3			; d3.w <- size_x-1
	move.w	#2-1,d4				; d4.w <- size_y-1
	move.w	16(a3),d5			; d5.w <- destination address#1
	bsr	setptn_full0
	
	move.w	6(a3),d6			; d6.w <- data
	move.w	#12-1,d3			; d3.w <- size_x-1
	move.w	#38-1,d4			; d4.w <- size_y-1
	move.w	14(a3),d5			; d5.w <- destination address#2
	bsr	setptn_full0
	rts
	
;------------------------------------------------ turn#5 : 復帰 ;
nt_put_flame1:
	move.w	4(a3),d3
	mulu	#6,d3
	movea.l	0(a3),a4
	adda.w	d3,a4				; a4 <- source address
	
	move.w	6(a3),d6			; d6.w <- data
	move.w	#12-1,d3			; d3.w <- size_x-1
	move.w	#2-1,d4				; d4.w <- size_y-1
	move.w	16(a3),d5			; d5.w <- destination address#2
	bsr	put_flame0
	
	move.w	6(a3),d6			; d6.w <- data
	move.w	10(a3),d3			; d3.w <- size_x-1
	move.w	#2-1,d4				; d4.w <- size_y-1
	move.w	12(a3),d5			; d5.w <- destination address#0
	movea.l	0(a3),a4
	bsr	put_flame0
	rts
	
;------------------------------------------------ ;
put_flame0:
	cmpi.w	#16*2*2,4(a3)
	bcs	setptn_byte0
	bra	setptn_word0
	
;----------------------------------------------
;	枠の種類を求める
;	output)	d2.w <- flame number(0..3)
;----------------------------------------------
get_flamenum:
	clr.w	d2
	move.b	gamemode,d2
	andi.b	#00000011b,d2
	beq	nt_get_flamenum
	cmpi.b	#1,d2
	beq	nt_get_flamenum
;	beq	?nt			; 1p vs 2p mode
	move.b	#3,d2			; 1p mode
?nt:
	rts
	
;------------------------------------------------ vs.com mode ;
nt_get_flamenum:
	clr.w	d0
	move.b	stage,d0
	move.b	?tbl(pc,d0.w),d2
	rts
?tbl:
	dc.b	3,	3,	3
	dc.b	0,	0,	0,	0,	0,	0,	0,	0
	dc.b	0,	0,	0,	0
	dc.b	0
;	dc.b	2,	2,	2,	2
;	dc.b	2
	
;-------------------------------------------------------------------- ;
tbl_put_flame:
	dc.l	?fl00,	?fl01,	?fl02,	?fl03,	?fl04,	?fl05,	?fl06,	?fl07
	
?fl00:					; scenario mode (player_a)
?fl04:					; scenario mode2 (player_a)
?fl06:					; endless mode (player_a)
	dc.l	flame0
	dc.w	16*2			; data size
	dc.w	$c000,		$4000	; data(scroll_a,b)
	dc.w	16-1			; size_x-1
	dc.w	ptn_b+128*26+2*0,	ptn_a+128*26+2*2
	dc.w	ptn_a+128*0+2*2
?fl01:					; scenario mode (player_b)
?fl07:					; endless mode (player_b)
?fl05:					; scenario mode2 (player_b)
	dc.l	flame0
	dc.w	16*2			; data size
	dc.w	$c000,		$4000	; data(scroll_a,b)
	dc.w	16-1			; size_x-1
	dc.w	ptn_b+128*26+2*24,	ptn_a+128*26+2*26
	dc.w	ptn_a+128*0+2*26
?fl02:					; battle mode (player_a)
	dc.l	flame1
	dc.w	16*2			; data size
	dc.w	$e000,		$6000	; data(scroll_a,b)
	dc.w	16-1			; size_x-1
	dc.w	ptn_b+128*26+2*0,	ptn_a+128*26+2*2
	dc.w	ptn_a+128*0+2*2
?fl03:					; battle mode (player_b)
	dc.l	flame1
	dc.w	16*2			; data size
	dc.w	$e000,		$6000	; data(scroll_a,b)
	dc.w	16-1			; size_x-1
	dc.w	ptn_b+128*26+2*24,	ptn_a+128*26+2*26
	dc.w	ptn_a+128*0+2*26
;--------------------------------
;	敵キャラの顔を表示
;--------------------------------
put_face:
	rts
;----------------------------------------------
;	敵キャラの顔を表示(敵char紹介用)
;----------------------------------------------
put_cast:
	rts
	clr.w	d2
	move.b	monster,d2
	lsl.b	#2,d2			; d2.w <- monster*4
	
	lea	tbl_face,a4
	movea.l	(a4,d2.w),a3
	
	move.b	1(a2),d2
	lsl.b	#2,d2			; d2.w <- patturn number*4
	movea.l	(a3,d2.w),a4
	
	move.w	(a4)+,d3		; d3.w <- size_x-1
	move.w	(a4)+,d4		; d4.w <- size_y-1
	move.w	(a4)+,d5		; d5.w <- destination address
	addi.w	#128*32-2*9,d5
	move.w	#$8000,d6		; d6.w <- data
	bra	setptn_byte0
	
;---------------------------------------------
;	敵キャラの顔を表示(２人対戦用)
;---------------------------------------------
put_face_battle:
	clr.w	d2
	move.b	monster,d2
	lsl.b	#2,d2			; d2.w <- monster*4
	
	lea	tbl_face,a4
	movea.l	(a4,d2.w),a3
	
	move.b	1(a2),d2
	lsl.b	#2,d2			; d2.w <- patturn number*4
	movea.l	(a3,d2.w),a4
	
	move.w	(a4)+,d3		; d3.w <- size_x-1
	move.w	(a4)+,d4		; d4.w <- size_y-1
	move.w	(a4)+,d5		; d5.w <- destination address
	move.w	#$8100,d6		; d6.w <- data
	bra	setptn_byte0
	
;---------------------------------------------
;	敵キャラの顔を表示(レベル選択用)
;---------------------------------------------
put_face_level:
	if 0
	move.w	#3-1,d0
	move.w	#ptn_b+256*10+2*(0+4),d5
	swap	d5
	move.w	#ptn_a+256*10+2*(40+4),d5
	move.w	#$0400,d6
?lp:
	andi.w	#$0fff,d6
	ori.w	#$4000,d6
	cmp.b	1(a2),d0
	bne	?nt
	andi.w	#$0fff,d6
	ori.w	#$2000,d6
?nt:
	push	d0
	bsr	put_face_level0
	pop	d0
	dbra	d0,?lp
	rts
	
put_face_level0:
	move.w	#10-1,d3		; d3.w <- size_x-1
	move.w	#7-1,d4			; d4.w <- size_y-1
?lp:
	bsr	setwrt
	add.w	d1,d5
	move.w	d3,d0
?lp0:
	move.w	d6,vdp_data
	addq.b	#1,d6
	dbra	d0,?lp0
	dbra	d4,?lp
	subi.w	#256*7-2*11,d5
	endif
	if	0
	push	d5-d6
	move.w	#$6021,d6			; d6.w <- data
	move.w	#10-1,d3			; d3.w <- size_x-1
	move.w	#7-1,d4				; d4.w <- size_y-1
	swap	d5
	bsr	setptn_full0
	pop	d5-d6
	
	swap	d5
	addi.w	#2*11,d5
	swap	d5
	endif
	rts
	
;--------------------------------------------------
;	敵キャラクタ紹介用のウインドウを表示
;--------------------------------------------------
put_castwindow:
	clr.w	d3
	move.b	1(a2),d3		; d3.w <- size_x
	subq.w	#1,d3			; d3.w <- size_x-1
	move.w	2(a2),d5		; d5.w <- v-ram address
	
	bsr	setwrt
	add.w	d1,d5
	move.w	#$e011,vdp_data
	move.w	d3,d0
?lp:
	move.w	#$e012,vdp_data
	dbra	d0,?lp
	move.w	#$e811,vdp_data
	
;------------------------------------------------ middle ;
;	move.w	#2-1,d4
?lp0:
	bsr	setwrt
	add.w	d1,d5
	
	move.w	#$e013,vdp_data
	move.w	d3,d0
?lp1:
	move.w	#$e500,vdp_data
	dbra	d0,?lp1
	move.w	#$e813,vdp_data
;	dbra	d4,?lp0
	
;------------------------------------------------ down ;
	bsr	setwrt
	add.w	d1,d5
	move.w	#$f011,vdp_data
	move.w	d3,d0
?lp2:
	move.w	#$f012,vdp_data
	dbra	d0,?lp2
	move.w	#$f811,vdp_data
	rts
	
;===========================
;	汎用コマンド
;===========================
vdpcom_nm:
	movea.l	(a2),a3
	move.w	(a3)+,d2		; d2.w <- command code
	
	clr.w	d3
	move.b	(a3)+,d3
	subq.b	#1,d3			; d3.w <- size_x-1
	
	clr.w	d4
	move.b	(a3)+,d4
	subq.b	#1,d4			; d4.w <- size_y-1
	
	move.w	(a3)+,d5		; d5.w <- destination address
	movea.l	tbl_vdpcom_nm(pc,d2.w),a4
	jmp	(a4)
	
tbl_vdpcom_nm:
	dc.l	setptn_full,	setptn_byte,	setptn_word,	setptn_multi
	dc.l	setptn_color,	setptn_word2
	
;------------------------------------------------------
;	塗りつぶし
;	input)	d3.w <- size_x-1
;		d4.w <- size_y-1
;		d5.w <- destination address
;		a3 <- command data address
;------------------------------------------------------
setptn_full:
	move.w	(a3)+,d6		; d6.w <- data
	
setptn_full0:
	
?lp:
	bsr	setwrt
	clr.w	d0
	move.w	d3,d0
?lp0:
	move.w	d6,vdp_data
	dbra	d0,?lp0
	
	add.w	d1,d5
	dbra	d4,?lp
	rts
	
;----------------------------------------------------
;	バイト転送
;	input)	d3.w <- size_x-1
;		d4.w <- size_y-1
;		d5.w <- destination address
;		a3 <- command data address
;----------------------------------------------------
setptn_byte:
	movea.l	(a3)+,a4		; a4 <- source address
	move.w	(a3)+,d6		; d6.w <- data
	
setptn_byte0:
	
?lp:
	bsr	setwrt
	clr.w	d0
	move.w	d3,d0
?lp0:
	move.b	(a4)+,d6
	move.w	d6,vdp_data
	dbra	d0,?lp0
	
	add.w	d1,d5
	dbra	d4,?lp
	rts
	
;----------------------------------------------------
;	ワード転送
;	input)	d3.w <- size_x-1
;		d4.w <- size_y-1
;		d5.w <- destination address
;		a3 <- command data address
;----------------------------------------------------
setptn_word:
	movea.l	(a3)+,a4		; a4 <- source address
	
setptn_word0:
?lp:
	bsr	setwrt
	clr.w	d0
	move.w	d3,d0
?lp0:
	move.w	(a4)+,vdp_data
	dbra	d0,?lp0
	
	add.w	d1,d5
	dbra	d4,?lp
	rts
;----------------------------------
setptn_word2:
	movea.l	(a3)+,a4		; a4 <- source address
	move.w	(a3)+,d6
?lp:
	bsr	setwrt
	clr.w	d0
	move.w	d3,d0
?lp0:
	move.w	(a4)+,d2
	add.w	d6,d2
	move.w	d2,vdp_data
	dbra	d0,?lp0
	
	add.w	d1,d5
	dbra	d4,?lp
	rts


	
;----------------------------------------------------
;	重ね合わせ転送
;	input)	d3.w <- size_x-1
;		d4.w <- size_y-1
;		d5.w <- destination address
;		a3 <- command data address
;----------------------------------------------------
setptn_multi:
	movea.l	(a3)+,a4		; a4 <- source address#0
	movea.l	(a3)+,a5		; a5 <- source address#1
	move.w	(a3)+,d6		; d6.w <- data#0
	move.w	(a3)+,d2		; d2.w <- data#1
?lp:
	bsr	setwrt
	clr.w	d0
	move.w	d3,d0
?lp0:
	bsr	?sub
	dbra	d0,?lp0
	
	add.w	d1,d5
	dbra	d4,?lp
	rts
?sub:
	move.b	(a4)+,d6
	move.b	(a5)+,d2
	beq	?nt
	move.w	d2,vdp_data
	rts
?nt:
	move.w	d6,vdp_data
	rts
	
;----------------------------------------------------
;	カラーテーブル転送
;	input)	d3.w <- size_x-1
;		d4.w <- size_y-1
;		d5.w <- destination address
;		a3 <- command data address
;----------------------------------------------------
setptn_color:
	movea.l	(a3)+,a4		; a4 <- source address
	movea.l	(a3)+,a5		; a5 <- color table address
	move.w	(a3)+,d6		; d6.w <- data
	
setptn_color0:
	clr.b	d2			; d2.b <- pointer
	
lp_setptn_color:
	bsr	setwrt
	swap	d5
	clr.w	d0
	move.w	d3,d0
?lp:
	andi.b	#00000011b,d2
	bne	?nt
	move.b	(a5)+,d7
	ror.w	#1,d7
?nt:
	ror.w	#2,d7
	move.w	d7,d5
	andi.w	#01100000b*$100,d5
	or.w	d6,d5
	move.b	(a4)+,d5
	move.w	d5,vdp_data
	addq.b	#1,d2
	dbra	d0,?lp
	
	swap	d5
	add.w	d1,d5
	dbra	d4,lp_setptn_color
	rts
	
;------------------------------------------
;	２進 -> １０進変換 (long word)
;	input)	d2.l <- number
;	modifies)	d2-d4/a3
;------------------------------------------
get_number:
	divu	#10000,d2	; d2.l <- 下位4桁*$10000+上位4桁
	
	lea	number+8,a3
	move.w	#3-1,d3
	move.l	d2,d4
	swap	d4
	
?lp:
	andi.l	#$ffff,d4
	divu	#10,d4
	swap	d4
	move.b	d4,-(a3)
	swap	d4
	dbra	d3,?lp
	
	move.b	d4,-(a3)
	
	move.w	#3-1,d3
	move.w	d2,d4
	
?lp0:
	andi.l	#$ffff,d4
	divu	#10,d4
	swap	d4
	move.b	d4,-(a3)
	swap	d4
	dbra	d3,?lp0
	
	move.b	d4,-(a3)
	rts
	
;---------------------------------------
;	２進 -> １０進変換 (word)
;	input)	d2.w <- number
;		a3 <- data address
;	modifies)	d2/a3
;---------------------------------------
get_number0:
	andi.l	#$ffff,d2
	beq	?nt
	
	divu	#10,d2
	swap	d2
	move.b	d2,-(a3)
	swap	d2
	bra	get_number0
?nt:
	rts
	
;-------------------------------------------------------
;	指定したＶＲＡＭ書き込みアドレスをセット
;	input)	d5.w <- vram address
;	modifies)	only d7
;-------------------------------------------------------
setwrt:
	move.w	d5,d7
	andi.w	#$3fff,d7
	ori.w	#$4000,d7
	move.w	d7,vdp_control
	
	move.w	d5,d7
	rol.w	#2,d7
	andi.w	#$0003,d7
	move.w	d7,vdp_control
	rts
	
;-------------------------------------------------------
;	指定したＶＲＡＭ読み込みアドレスをセット
;	input)	d5.w <- vram address
;	modifies)	only d7
;-------------------------------------------------------
setrd:
	move.w	d5,d7
	andi.w	#$3fff,d7
	move.w	d7,vdp_control
	
	move.w	d5,d7
	rol.w	#2,d7
	andi.w	#$0003,d7
	move.w	d7,vdp_control
	rts
	
;-------------------------------------------
;	床が崩れるパターンのテーブル
;-------------------------------------------
	
;------------------------------------------------ scenario mode ;
flame0:
	dc.b	08eh,08fh,090H,091H,092H,093H,094H,095H		; 崩れる前
	dc.b	08eH,08fH,090h,091h,092h,093h,094h,095h
	dc.b	0a0h,0a1h,0a2H,0a3H,0a4H,0a5H,0a6H,0a7H
	dc.b	0a0H,0a1H,0a2h,0a3h,0a4h,0a5h,0a6h,0a7h
	
	dc.b	08eh,08fh,090h,091h,0b9h,0bah,0bbh,0bch		; 崩れる#0
	dc.b	0bdh,0beh,0bfh,0c0h,092h,093h,094h,095h
	dc.b	0a0h,0a1h,0a2h,0c1h,0c2h,0c3h,0c4h,0c5h
	dc.b	0c6h,0c7h,0c8h,0c9h,0a4h,0a5h,0a6h,0a7h
	
	dc.b	08eh,08fh,0cah,0cbh,0cch,0cdh,0ceh,077h		; 崩れる#1
	dc.b	0cfh,0d0h,0d1h,0d2h,0d3h,0d4h,094h,095h
	dc.b	0a0h,0a1h,0d5h,0d6h,0d7h,0d8h,0d9h,0dah
	dc.b	0dbh,0dch,0ddh,0deh,0dfh,0e0h,0a6h,0a7h
	
	dc.b	08eh,08fh,0e1h,0e2h,074h,075h,076h,077h		; 崩れる#2
	dc.b	078h,079h,07ah,07bh,074h,075h,094h,095h
	dc.b	0a0h,0a1h,0e3h,0e4h,0e5h,0e6h,0e7h,0e8h
	dc.b	0e9h,0eah,0ebh,0ech,0edh,0eeh,0a6h,0a7h
	
	dc.b	08eh,08fh,072h,073h,074h,075h,076h,077h		; 崩れる#3
	dc.b	078h,079h,07ah,07bh,074h,075h,094h,095h
	dc.b	0a0h,0a1h,084h,085h,086h,087h,088h,089h
	dc.b	08ah,08bh,08ch,08dh,086h,087h,0a6h,0a7h
	
	dc.b	08eh,08fh,090H,091H,092H,093H,094H,095H		; 初期化
	dc.b	08eH,08fH,090h,091h,092h,093h,094h,095h
	dc.b	0a0h,0a1h,0a2H,0a3H,0a4H,0a5H,0a6H,0a7H
	dc.b	0a0H,0a1H,0a2h,0a3h,0a4h,0a5h,0a6h,0a7h
	
	dc.b	003H,004H,005H,006H,007H,008H			; 上端初期化
	dc.b	001H,002H,003h,004h,005h,006h
	dc.b	013H,014H,015H,016H,017H,018H
	dc.b	011H,012H,013h,014h,015h,016h
	
;------------------------------------------------ battle mode ;
flame1:
	DB	01BH,018H,015H,014H,015H,016H,017H,018H
	DB	019H,015H,016H,01AH,01BH,018H,015H,01AH
	DB	03BH,038H,035H,034H,035H,036H,037H,038H
	DB	039H,035H,036H,03AH,03BH,038H,035H,034H
	
	DB	01BH,018H,015H,014H,015H,01CH,0FFH,0FFH
	DB	0FFH,0FFH,013H,01AH,01BH,018H,015H,01AH
	DB	03BH,038H,035H,034H,035H,03CH,013H,018H
	DB	019H,01CH,033H,03AH,03BH,038H,035H,034H
	
	DB	01BH,018H,015H,01CH,0FFH,0FFH,0FFH,0FFH
	DB	0FFH,0FFH,0FFH,0FFH,013H,018H,015H,01AH
	DB	03BH,038H,035H,03CH,013H,01CH,0FFH,0FFH
	DB	0FFH,0FFH,013H,01CH,033H,038H,035H,034H
	
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,013H,01AH
	DB	03BH,03CH,013H,01CH,000H,000H,000H,000H
	DB	000H,000H,000H,000H,013H,01CH,033H,034H
	
	DB	01BH,01CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,013H,01AH
	DB	03BH,03CH,000H,000H,000H,000H,000H,000H
	DB	000H,000H,000H,000H,000H,000H,033H,034H
	
	DB	01BH,018H,015H,014H,015H,016H,017H,018H
	DB	019H,015H,016H,01AH,01BH,018H,015H,01AH
	DB	03BH,038H,035H,034H,035H,036H,037H,038H
	DB	039H,035H,036H,03AH,03BH,038H,035H,034H
	
	DB	013H,014H,015H,016H,017H,016H
	DB	01CH,005H,002H,00AH,001H,002H
	DB	033H,034H,035H,036H,037H,036H
	DB	03CH,005H,001H,002H,006H,005H
	
;-----------------------------------
;	敵キャラの顔レイアウト
;-----------------------------------
tbl_face0:
	dc.w	10-1,	7-1,	ptn_a+128*(12+0)+2*(15+0)
	
	dc.b	$00,$01,$02,$03,$04,$05,$06,$07,$08,$09
	dc.b	$20,$21,$22,$23,$24,$25,$26,$27,$28,$29
	dc.b	$40,$41,$42,$43,$44,$45,$46,$47,$48,$49
	dc.b	$60,$61,$62,$63,$64,$65,$66,$67,$68,$69
	dc.b	$80,$81,$82,$83,$84,$85,$86,$87,$88,$89
	dc.b	$a0,$a1,$a2,$a3,$a4,$a5,$a6,$a7,$a8,$a9
	dc.b	$c0,$c1,$c2,$c3,$c4,$c5,$c6,$c7,$c8,$c9
	
tbl_face1:
	dc.w	10-1,	7-1,	ptn_a+128*(12+0)+2*(15+0)
	
	dc.b	$16,$17,$18,$19,$1a,$1b,$1c,$1d,$1e,$1f
	dc.b	$36,$37,$38,$39,$3a,$3b,$3c,$3d,$3e,$3f
	dc.b	$56,$57,$58,$59,$5a,$5b,$5c,$5d,$5e,$5f
	dc.b	$76,$77,$78,$79,$7a,$7b,$7c,$7d,$7e,$7f
	dc.b	$96,$97,$98,$99,$9a,$9b,$9c,$9d,$9e,$9f
	dc.b	$b6,$b7,$b8,$b9,$ba,$bb,$bc,$bd,$be,$bf
	dc.b	$d6,$d7,$d8,$d9,$da,$db,$dc,$dd,$de,$df
	
tbl_face:
	dc.l	face00,	face01,	face02,	face03,	face04,	face05,	face06,	face07
	dc.l	face08,	face09,	face10,	face11,	face12,	face13,	face14,	face15
	dc.l	face00		; アルル
	
;------------------------------------------------ マミー ;
face13:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11
	
;(瞳パチ#0)
?f02:
	dc.w	4-1,	2-1,	ptn_a+2*(15+3)+128*(12+2)
	DB	043H,044H,045H,046H
	DB	063H,064H,065H,066H
;(瞳パチ#1)
?f03:
	dc.w	4-1,	2-1,	ptn_a+2*(15+3)+128*(12+2)
	DB	00AH,00BH,00CH,00DH
	DB	02AH,02BH,02CH,02DH
;(瞳パチ#2)
?f04:
	dc.w	4-1,	2-1,	ptn_a+2*(15+3)+128*(12+2)
	DB	04AH,04BH,04CH,04DH
	DB	06AH,06BH,06CH,06DH
;(瞳パチ#3)
?f05:
	dc.w	4-1,	2-1,	ptn_a+2*(15+3)+128*(12+2)
	DB	00EH,00FH,010H,011H
	DB	02EH,02FH,030H,031H
;(瞳パチ#4)
?f06:
	dc.w	4-1,	2-1,	ptn_a+2*(15+3)+128*(12+2)
	DB	04EH,04FH,050H,051H
	DB	06EH,06FH,070H,071H
;(瞳パチ#5)
?f07:
	dc.w	4-1,	2-1,	ptn_a+2*(15+3)+128*(12+2)
	DB	08EH,08FH,090H,091H
	DB	0AEH,0AFH,0B0H,0B1H
	
;(悲しい#0)
?f08:
	dc.w	8-1,	3-1,	ptn_a+2*(15+1)+128*(12+2)
	DB	041H,042H,08AH,08BH,08CH,08DH,047H,048H
	DB	012H,013H,0AAH,0ABH,0ACH,0ADH,014H,015H
	DB	032H,033H,083H,084H,085H,086H,034H,035H
;(悲しい#1)
?f09:
	dc.w	8-1,	3-1,	ptn_a+2*(15+1)+128*(12+2)
	DB	041H,042H,0CAH,0CBH,0CCH,0CDH,047H,048H
	DB	052H,053H,0EAH,0EBH,0ECH,0EDH,054H,055H
	DB	072H,073H,083H,084H,085H,086H,074H,075H
;(悲しい#2)
?f10:
	dc.w	8-1,	3-1,	ptn_a+2*(15+1)+128*(12+2)
	DB	041H,042H,0CAH,0CBH,0CCH,0CDH,047H,048H
	DB	092H,093H,0EAH,0EBH,0ECH,0EDH,094H,095H
	DB	0B2H,0B3H,083H,084H,085H,086H,0B4H,0B5H
;(負けた)
?f11:
	dc.w	10-1,	7-1,	ptn_a+2*(15+0)+128*(12+0)
	DB	016H,017H,018H,019H,01AH,01BH,0F6H,0F7H,0D4H,0D5H
	DB	036H,037H,038H,039H,03AH,03BH,0D2H,0D3H,0F4H,0F5H
	DB	056H,0CEH,0CFH,059H,0D0H,0D1H,0F2H,0F3H,05EH,05FH
	DB	076H,0EEH,0EFH,079H,0F0H,0F1H,07CH,07DH,07EH,07FH
	DB	096H,097H,098H,099H,09AH,09BH,09CH,09DH,09EH,09FH
	DB	0B6H,0B7H,0B8H,0B9H,0BAH,0BBH,0BCH,0BDH,0BEH,0BFH
	DB	0D6H,0D7H,0D8H,0D9H,0DAH,0DBH,0DCH,0DDH,0DEH,0DFH
	
;------------------------------------------------ スキヤポテス ;
face14:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13
	
;(瞳#0)
?f02:
	dc.w	5-1,	3-1,	ptn_a+2*(15+2)+128*(12+1)
	DB	00AH,00BH,00CH,00DH,00EH
	DB	02AH,02BH,02CH,02DH,02EH
	DB	04AH,04BH,04CH,04DH,04EH
;(瞳#1)
?f03:
	dc.w	5-1,	3-1,	ptn_a+2*(15+2)+128*(12+1)
	DB	022H,06BH,06CH,06DH,06EH
	DB	08AH,08BH,08CH,08DH,08EH
	DB	0AAH,0ABH,0ACH,0ADH,0AEH
;(バタバタ#0)
?f04:
	dc.w	8-1,	6-1,	ptn_a+2*(15+1)+128*(12+1)
	DB	021H,0E0H,0E1H,0E2H,0E3H,0E4H,027H,028H
	DB	041H,0E5H,0E6H,0E7H,0E8H,0E9H,047H,048H
	DB	061H,0EAH,0EBH,0ECH,0EDH,0EEH,067H,068H
	DB	081H,082H,083H,0CEH,0CFH,086H,087H,088H
	DB	0A1H,0A2H,0A3H,0A4H,0A5H,0A6H,0A7H,0A8H
	DB	0C1H,0C2H,0C3H,0C4H,0C5H,0C6H,0C7H,0C8H
;(バタバタ#1)
?f05:
	dc.w	8-1,	6-1,	ptn_a+2*(15+1)+128*(12+1)
	DB	021H,0E0H,0E1H,0E2H,0E3H,0E4H,027H,028H
	DB	041H,0E5H,0E6H,0E7H,0E8H,0E9H,047H,048H
	DB	061H,0EAH,0EBH,0ECH,0EDH,0EEH,067H,068H
	DB	06FH,070H,083H,0CEH,0CFH,086H,014H,015H
	DB	08FH,090H,0A3H,0A4H,0A5H,0A6H,034H,035H
	DB	0AFH,0B0H,0C3H,0C4H,0C5H,0C6H,054H,055H
;(バタバタ#2)
?f06:
	dc.w	8-1,	6-1,	ptn_a+2*(15+1)+128*(12+1)
	DB	021H,0E0H,0E1H,0E2H,0E3H,0E4H,027H,028H
	DB	041H,0E5H,0E6H,0E7H,0E8H,0E9H,047H,048H
	DB	061H,0EAH,0EBH,0ECH,0EDH,0EEH,067H,068H
	DB	071H,072H,083H,0CEH,0CFH,086H,074H,075H
	DB	091H,092H,0A3H,0A4H,0A5H,0A6H,094H,095H
	DB	0B1H,0B2H,0C3H,0C4H,0C5H,0C6H,0B4H,0B5H
;(負け)
?f13:
	dc.w	7-1,	5-1,	ptn_a+2*(15+3)+128*(12+0)
	DB	019H,01AH,00FH,010H,011H,012H,013H
	DB	039H,03AH,02FH,030H,031H,032H,033H
	DB	059H,05AH,04FH,050H,051H,052H,053H
	DB	0D4H,0D5H,07BH,07CH,07DH,07EH,07FH
	DB	0F4H,0F5H,09BH,09CH,09DH,09EH,09FH
;(口#0)
?f07:
	dc.w	2-1,	1-1,	ptn_a+2*(15+4)+128*(12+4)
	DB	084H,085H
;(口#1)
?f08:
	dc.w	2-1,	1-1,	ptn_a+2*(15+4)+128*(12+4)
	DB	0CAH,0CBH
;(口#2)
?f09:
	dc.w	2-1,	1-1,	ptn_a+2*(15+4)+128*(12+4)
	DB	0CCH,0CDH
;(口#3)
?f10:
	dc.w	2-1,	1-1,	ptn_a+2*(15+4)+128*(12+4)
	DB	0CEH,0CFH
;(口#4)
?f11:
	dc.w	2-1,	1-1,	ptn_a+2*(15+4)+128*(12+4)
	DB	0D0H,0D1H
;(口#5)
?f12:
	dc.w	2-1,	1-1,	ptn_a+2*(15+4)+128*(12+4)
	DB	0D2H,0D3H
	
;------------------------------------------------ パノッティ ;
face15:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13,	?f14
;(通常#0)
?f02:
	dc.w	5-1,	2-1,	ptn_a+2*(15+2)+128*(12+4)
	DB	0AAH,0ABH,0ACH,0ADH,0AEH
	DB	0CAH,0CBH,0CCH,0CDH,0CEH
;(通常#1)
?f03:
	dc.w	5-1,	2-1,	ptn_a+2*(15+2)+128*(12+4)
	DB	0EAH,0EBH,0ECH,0EDH,0EEH
	DB	0E5H,0E6H,0E7H,0E8H,0E9H
;(うれしい#0)
?f04:
	dc.w	6-1,	2-1,	ptn_a+2*(15+2)+128*(12+4)
	DB	0E0H,0E1H,0E2H,0E3H,0E4H,087H
	DB	0E5H,0E6H,0E7H,0E8H,0E9H,0A7H
;(うれしい#1)
?f05:
	dc.w	6-1,	2-1,	ptn_a+2*(15+2)+128*(12+4)
	DB	0E0H,0FAH,0FBH,0FCH,0E4H,087H
	DB	0E5H,0E6H,0E7H,0E8H,0E9H,0A7H
;(うれしい#2)
?f06:
	dc.w	6-1,	2-1,	ptn_a+2*(15+2)+128*(12+4)
	DB	0E0H,0FDH,0FEH,0FFH,0E4H,087H
	DB	0E5H,0E6H,0E7H,0E8H,0E9H,0A7H
;(耳#0)
?f07:
	dc.w	10-1,	6-1,	ptn_a+2*(15+0)+128*(12+0)
	DB	000H,001H,002H,003H,004H,005H,006H,007H,008H,009H
	DB	020H,021H,022H,023H,024H,025H,026H,027H,028H,029H
	DB	040H,041H,042H,0EFH,044H,0F0H,046H,047H,048H,049H
	DB	060H,061H,0F1H,0F2H,064H,0F3H,0F4H,067H,068H,069H
	DB	080H,081H,0F5H,0F6H,0F7H,0F8H,0F9H,087H,088H,089H
	DB	0A0H,0A1H,0E5H,0E6H,0E7H,0E8H,0E9H,0A7H,0A8H,0A9H
;(耳#1)
?f08:
	dc.w	10-1,	6-1,	ptn_a+2*(15+0)+128*(12+0)
	DB	000H,001H,002H,003H,004H,005H,006H,007H,014H,015H
	DB	020H,091H,022H,023H,024H,025H,026H,027H,034H,035H
	DB	040H,0B1H,042H,0EFH,044H,0F0H,046H,047H,054H,055H
	DB	060H,0D1H,0F1H,0F2H,064H,0F3H,0F4H,067H,074H,075H
	DB	080H,081H,0F5H,0D3H,0D4H,0D5H,0F9H,087H,088H,089H
	DB	0A0H,0A1H,0E5H,0E6H,0E7H,0E8H,0E9H,0A7H,0A8H,0A9H
;(耳#2)
?f09:
	dc.w	10-1,	6-1,	ptn_a+2*(15+0)+128*(12+0)
	DB	000H,001H,002H,003H,004H,005H,006H,007H,014H,015H
	DB	020H,090H,022H,023H,024H,025H,026H,027H,012H,013H
	DB	050H,051H,042H,0EFH,044H,0F0H,046H,047H,032H,033H
	DB	070H,071H,0F1H,0F2H,064H,0F3H,0F4H,067H,052H,053H
	DB	080H,081H,0F5H,0F6H,0F7H,0F8H,0F9H,087H,088H,089H
	DB	0A0H,0A1H,0E5H,0E6H,0E7H,0E8H,0E9H,0A7H,0A8H,0A9H
;(耳#3)
?f10:
	dc.w	10-1,	6-1,	ptn_a+2*(15+0)+128*(12+0)
	DB	000H,001H,002H,003H,004H,005H,006H,007H,014H,015H
	DB	020H,090H,022H,023H,024H,025H,026H,027H,012H,013H
	DB	010H,011H,042H,0EFH,044H,0F0H,046H,047H,094H,095H
	DB	030H,031H,0F1H,0F2H,064H,0F3H,0F4H,067H,0B4H,0B5H
	DB	080H,081H,0F5H,0D3H,0D4H,0D5H,0F9H,087H,088H,089H
	DB	0A0H,0A1H,0E5H,0E6H,0E7H,0E8H,0E9H,0A7H,0A8H,0A9H
;(耳#4)
?f11:
	dc.w	10-1,	6-1,	ptn_a+2*(15+0)+128*(12+0)
	dc.b	000H,001H,002H,003H,004H,005H,006H,007H,014H,015H
	dc.b	08FH,090H,022H,023H,024H,025H,026H,027H,072H,073H
	dc.b	0AFH,0B0H,042H,0EFH,044H,0F0H,046H,047H,092H,093H
	dc.b	0CFH,0D0H,0F1H,0F2H,064H,0F3H,0F4H,067H,0B2H,0B3H
	dc.b	080H,081H,0F5H,0D3H,0D4H,0D5H,0F9H,087H,088H,089H
	dc.b	0A0H,0A1H,0E5H,0E6H,0E7H,0E8H,0E9H,0A7H,0A8H,0A9H
;(負けた#0)
?f12:
	dc.w	6-1,	3-1,	ptn_a+2*(15+1)+128*(12+3)
	dc.b	04CH,04DH,04EH,07AH,07BH,07CH
	dc.b	097H,098H,099H,09AH,00CH,00DH
	dc.b	0B7H,0B8H,0B9H,0BAH,02CH,02DH
;(負けた#1)
?f13:
	dc.w	6-1,	3-1,	ptn_a+2*(15+1)+128*(12+3)
	dc.b	077H,04AH,04BH,07AH,07BH,07CH
	dc.b	097H,06AH,06BH,00AH,00BH,09CH
	dc.b	0B7H,0B8H,0B9H,02AH,02BH,0BCH
;(負けた#2)
?f14:
	dc.w	6-1,	3-1,	ptn_a+2*(15+1)+128*(12+3)
	dc.b	077H,078H,02FH,07AH,07BH,07CH
	dc.b	097H,098H,04FH,00EH,00FH,09CH
	dc.b	0B7H,0B8H,06FH,02EH,0BBH,0BCH
	
;------------------------------------------------ スケルトン ;
face00:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13
	
?f02:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$43,$44,$45,$46,$47,$48
	dc.b	$63,$64,$65,$66,$67,$68
	
?f03:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$43,$44,$45,$46,$b4,$b5
	dc.b	$94,$95,$65,$66,$67,$68
	
?f04:
	dc.w	7-1,	4-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$63,$64,$65,$66,$14,$15,$34
	dc.b	$0d,$0e,$0f,$10,$11,$12,$13
	dc.b	$2d,$2e,$2f,$30,$31,$32,$33
	dc.b	$4d,$4e,$4f,$50,$51,$52,$53
	
?f05:
	dc.w	7-1,	4-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$63,$64,$65,$66,$54,$55,$34
	dc.b	$6d,$6e,$6f,$70,$71,$72,$73
	dc.b	$8d,$8e,$8f,$90,$91,$92,$93
	dc.b	$ad,$ae,$af,$b0,$b1,$b2,$b3
	
?f06:
	dc.w	7-1,	4-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$63,$64,$65,$66,$74,$75,$34
	dc.b	$cd,$ce,$cf,$d0,$d1,$d2,$d3
	dc.b	$ed,$ee,$ef,$f0,$f1,$f2,$f3
	dc.b	$f7,$f8,$f9,$fa,$fb,$fc,$fd
	
?f07:
	dc.w	3-1,	2-1,	ptn_a+128*(12+0)+2*(15+0)
	dc.b	$00,$01,$02
	dc.b	$20,$21,$22
	
?f08:
	dc.w	3-1,	2-1,	ptn_a+128*(12+0)+2*(15+0)
	dc.b	$0a,$0b,$0c
	dc.b	$2a,$2b,$2c
	
?f09:
	dc.w	3-1,	2-1,	ptn_a+128*(12+0)+2*(15+0)
	dc.b	$4a,$4b,$4c
	dc.b	$6a,$6b,$6c
	
?f10:
	dc.w	3-1,	2-1,	ptn_a+128*(12+0)+2*(15+0)
	dc.b	$8a,$8b,$8c
	dc.b	$aa,$ab,$ac
	
?f11:
	dc.w	3-1,	2-1,	ptn_a+128*(12+0)+2*(15+0)
	dc.b	$ca,$cb,$cc
	dc.b	$ea,$eb,$ec
	
?f12:
	dc.w	3-1,	2-1,	ptn_a+128*(12+0)+2*(15+0)
	dc.b	$e0,$e1,$e2
	dc.b	$e3,$e4,$e5
	
?f13:
	dc.w	3-1,	2-1,	ptn_a+128*(12+0)+2*(15+0)
	dc.b	$e6,$e7,$e8
	dc.b	$f4,$f5,$f6
	
;------------------------------------------------ すけとうだら ;
face01:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10
	
?f02:
	dc.w	5-1,	2-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$61,$62,$63,$64,$65
	dc.b	$81,$82,$83,$84,$85
	
?f03:
	dc.w	5-1,	2-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$0a,$0b,$0c,$0d,$0e
	dc.b	$2a,$2b,$2c,$2d,$2e
	
?f04:
	dc.w	5-1,	2-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$4a,$4b,$4c,$4d,$4e
	dc.b	$6a,$6b,$6c,$6d,$6e
	
?f05:
	dc.w	6-1,	3-1,	ptn_a+128*(12+2)+2*(15+0)
	dc.b	$10,$11,$12,$13,$14,$15
	dc.b	$30,$31,$32,$33,$34,$35
	dc.b	$80,$81,$82,$83,$84,$85
	
?f06:
	dc.w	6-1,	3-1,	ptn_a+128*(12+2)+2*(15+0)
	dc.b	$10,$11,$12,$13,$14,$15
	dc.b	$50,$51,$52,$53,$54,$55
	dc.b	$70,$71,$72,$73,$74,$75
	
?f07:
	dc.w	6-1,	3-1,	ptn_a+128*(12+2)+2*(15+0)
	dc.b	$10,$11,$12,$13,$14,$15
	dc.b	$90,$91,$92,$93,$94,$95
	dc.b	$b0,$b1,$b2,$b3,$b4,$b5
	
?f08:
	dc.w	5-1,	2-1,	ptn_a+128*(12+1)+2*(15+1)
	dc.b	$d0,$d1,$d2,$d3,$d4
	dc.b	$f0,$f1,$f2,$f3,$f4
	
?f09:
	dc.w	6-1,	4-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$61,$62,$63,$64,$65,$66
	dc.b	$81,$82,$83,$84,$85,$86
	dc.b	$a1,$a2,$a3,$a4,$a5,$a6
	dc.b	$c1,$c2,$c3,$c4,$c5,$c6
	
?f10:
	dc.w	6-1,	4-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f
	dc.b	$aa,$ab,$ac,$ad,$ae,$af
	dc.b	$ca,$cb,$cc,$cd,$ce,$cf
	dc.b	$ea,$eb,$ec,$ed,$ee,$ef
	
;------------------------------------------------ ゾンビ ;
face02:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07
	
?f02:
	dc.w	4-1,	3-1,	ptn_a+128*(12+3)+2*(15+4)
	dc.b	$64,$65,$66,$67
	dc.b	$84,$85,$86,$87
	dc.b	$a4,$a5,$a6,$a7
	
?f03:
	dc.w	4-1,	3-1,	ptn_a+128*(12+3)+2*(15+4)
	dc.b	$11,$12,$13,$14
	dc.b	$31,$32,$33,$34
	dc.b	$51,$52,$53,$54
	
?f04:
	dc.w	4-1,	3-1,	ptn_a+128*(12+3)+2*(15+4)
	dc.b	$71,$72,$73,$74
	dc.b	$91,$92,$93,$94
	dc.b	$b1,$b2,$b3,$b4
	
?f05:
	dc.w	7-1,	7-1,	ptn_a+128*(12+0)+2*(15+3)
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f,$10
	dc.b	$2a,$2b,$2c,$2d,$2e,$2f,$30
	dc.b	$4a,$4b,$4c,$4d,$4e,$4f,$50
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f,$70
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f,$90
	dc.b	$aa,$ab,$ac,$ad,$ae,$af,$b0
	dc.b	$ca,$cb,$cc,$cd,$ce,$cf,$d0
	
?f06:
	dc.w	3-1,	3-1,	ptn_a+128*(12+3)+2*(15+4)
	dc.b	$6b,$6c,$6d
	dc.b	$8b,$8c,$8d
	dc.b	$ab,$ac,$ad
	
?f07:
	dc.w	3-1,	3-1,	ptn_a+128*(12+3)+2*(15+4)
	dc.b	$d1,$d2,$d3
	dc.b	$f1,$f2,$f3
	dc.b	$f4,$f5,$f6
	
;------------------------------------------------ ドラコケンタウロス ;
face03:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13,	?f14,	?f15,	?f16
	
?f02:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$25,$26
	dc.b	$42,$43,$44,$45,$46
	dc.b	$62,$63,$64,$65,$66
	
?f03:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$25,$26
	dc.b	$0a,$0b,$0c,$0d,$0e
	dc.b	$2a,$2b,$2c,$2d,$2e
	
?f04:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$25,$26
	dc.b	$4a,$4b,$4c,$4d,$4e
	dc.b	$6a,$6b,$6c,$6d,$6e
	
?f05:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$83,$84,$a3,$a4
	
?f06:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$0f,$10,$a3,$a4
	
?f07:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$2f,$30,$a3,$a4
	
?f08:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$8a,$8b,$a3,$a4
	
?f09:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$aa,$ab,$a3,$a4
	
?f10:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$ca,$cb,$a3,$a4
	
?f11:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$11,$12,$13,$14,$15
	dc.b	$31,$32,$33,$34,$35
	dc.b	$51,$52,$53,$54,$55
	
?f12:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$71,$72,$73,$74,$75
	dc.b	$91,$92,$93,$94,$95
	dc.b	$b1,$b2,$b3,$b4,$b5
	
?f13:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$71,$72,$73,$74,$75
	dc.b	$d1,$d2,$d3,$d4,$d5
	dc.b	$6a,$6b,$6c,$6d,$6e
	
?f14:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$8c,$8d,$a3,$a4
	
?f15:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$ac,$ad,$a3,$a4
	
?f16:
	dc.w	2-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$cc,$cd,$ec,$ed
	
;------------------------------------------------ ナスグレイブ ;
face04:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	
?f02:
	dc.w	9-1,	6-1,	ptn_a+128*(12+1)+2*(15+1)
	dc.b	$21,$22,$23,$24,$25,$26,$27,$28,$29
	dc.b	$41,$42,$43,$44,$45,$46,$47,$48,$49
	dc.b	$61,$62,$63,$64,$65,$66,$67,$68,$69
	dc.b	$81,$82,$83,$84,$85,$86,$87,$88,$89
	dc.b	$a1,$a2,$a3,$a4,$a5,$a6,$a7,$a8,$a9
	dc.b	$c1,$c2,$c3,$c4,$c5,$c6,$c7,$c8,$c9
	
?f03:
	dc.w	9-1,	6-1,	ptn_a+128*(12+1)+2*(15+1)
	dc.b	$10,$11,$12,$24,$25,$26,$27,$28,$29
	dc.b	$30,$31,$32,$44,$45,$46,$47,$48,$49
	dc.b	$50,$51,$63,$64,$65,$66,$13,$14,$15
	dc.b	$70,$71,$83,$84,$85,$86,$33,$34,$35
	dc.b	$a1,$a2,$a3,$a4,$a5,$52,$53,$54,$55
	dc.b	$c1,$c2,$c3,$c4,$c5,$72,$73,$74,$75
	
?f04:
	dc.w	6-1,	4-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$e0,$e1,$25,$26,$27
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$2a,$2b,$2c,$2d,$2e,$2f
	dc.b	$82,$83,$84,$4d,$4e,$4f
	
?f05:
	dc.w	6-1,	4-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$4a,$4b,$4c,$25,$26,$27
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f
	dc.b	$aa,$ab,$ac,$ad,$ae,$af
	
?f07:
	dc.w	4-1,	4-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$90,$91,$92,$93
	dc.b	$ca,$cb,$cc,$cd
	dc.b	$ea,$eb,$ec,$ed
	dc.b	$f0,$f1,$f2,$f3
	
?f08:
	dc.w	4-1,	4-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$5b,$5c,$5d,$5e
	dc.b	$7b,$7c,$7d,$7e
	dc.b	$9b,$9c,$9d,$9e
	dc.b	$bb,$bc,$bd,$be
	
?f09:
	dc.w	4-1,	4-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$90,$91,$92,$93
	dc.b	$b0,$b1,$b2,$b3
	dc.b	$d0,$d1,$d2,$d3
	dc.b	$f0,$f1,$f2,$f3
?f06:
	dc.w	10-1,	7-1,	ptn_a+128*(12+0)+2*(15+0)
	
	dc.b	$16,$17,$18,$19,$1a,$1b,$1c,$1d,$1e,$1f
	dc.b	$36,$37,$38,$39,$3a,$3b,$3c,$3d,$3e,$3f
	dc.b	$56,$37,$37,$57,$58,$59,$5a,$37,$37,$5f
	dc.b	$76,$37,$37,$77,$78,$79,$7a,$37,$37,$7f
	dc.b	$96,$37,$37,$97,$98,$99,$9a,$37,$37,$9f
	dc.b	$b6,$37,$37,$b7,$b8,$b9,$ba,$37,$37,$bf
	dc.b	$d6,$d7,$d8,$d9,$da,$db,$dc,$dd,$de,$df
	
;------------------------------------------------ ウイッチ ;
face05:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13,	?f14,	?f15,	?f16
	
?f02:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$25,$26,$27
	dc.b	$42,$43,$44,$45,$46,$47
	dc.b	$62,$63,$64,$65,$66,$67
	
?f03:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$2a,$2b,$2c,$2d,$2e,$2f
	dc.b	$4a,$4b,$4c,$4d,$4e,$4f
	
?f04:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f
	dc.b	$aa,$ab,$ac,$ad,$ae,$af
	
?f05:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$84,$85
	
?f06:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$ca,$cb
	
?f07:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$ea,$eb
	
?f08:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+2)
	dc.b	$10,$11,$12,$13,$14,$15
	dc.b	$30,$31,$32,$33,$34,$35
	
?f09:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+2)
	dc.b	$50,$51,$52,$53,$54,$55
	dc.b	$70,$71,$72,$73,$74,$75
	
?f10:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+2)
	dc.b	$90,$91,$92,$93,$94,$95
	dc.b	$aa,$ab,$ac,$ad,$ae,$af
	
?f11:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$b0,$b1
	
?f12:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$d0,$d1
	
?f13:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$f0,$f1
	
?f14:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$b2,$b3
	
?f15:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$d2,$d3
	
?f16:
	dc.w	2-1,	1-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$f2,$f3
	
;------------------------------------------------ サソリマン ;
face06:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07
	
?f02:
	dc.w	6-1,	3-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$61,$62,$63,$64,$65,$66
	dc.b	$81,$82,$83,$84,$85,$86
	dc.b	$a1,$a2,$a3,$a4,$a5,$a6
	
?f03:
	dc.w	6-1,	3-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$2a,$2b,$2c,$2d,$2e,$2f
	dc.b	$4a,$4b,$4c,$4d,$4e,$4f
	
?f04:
	dc.w	6-1,	3-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f
	
?f05:
	dc.w	7-1,	4-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$10,$11,$12,$13,$14,$15,$90
	dc.b	$30,$31,$32,$33,$34,$35,$b0
	dc.b	$50,$51,$52,$53,$54,$55,$d0
	dc.b	$70,$71,$72,$73,$74,$75,$f0
	
?f06:
	dc.w	6-1,	3-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$aa,$ab,$ac,$ad,$ae,$af
	dc.b	$ca,$cb,$cc,$cd,$ce,$cf
	dc.b	$ea,$eb,$ec,$ed,$ee,$ef
	
?f07:
	dc.w	6-1,	3-1,	ptn_a+128*(12+3)+2*(15+1)
	dc.b	$aa,$ab,$ac,$ad,$ae,$af
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f
	
;------------------------------------------------ ハーピー ;
face07:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13
	
?f02:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$43,$44,$45,$46,$47,$48
	dc.b	$63,$64,$65,$66,$67,$68
	
?f03:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$2a,$2b,$2c,$2d,$2e,$2f
	
?f04:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$4a,$4b,$4c,$4d,$4e,$4f
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f
	
?f05:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$84,$85,$86
	dc.b	$a4,$a5,$a6
	
?f06:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$10,$11,$12
	dc.b	$30,$31,$32
	
?f07:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$50,$51,$52
	dc.b	$70,$71,$72
	
?f08:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$13,$14,$15
	dc.b	$33,$34,$35
	
?f09:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$53,$54,$55
	dc.b	$73,$74,$75
	
?f10:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+4)
	dc.b	$93,$94,$95
	dc.b	$b3,$b4,$b5
	
?f11:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f
	dc.b	$aa,$ab,$ac,$ad,$ae,$af
	
?f12:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$ca,$cb,$cc,$cd,$ce,$cf
	dc.b	$2a,$2b,$2c,$2d,$2e,$2f
	
?f13:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+3)
	dc.b	$ea,$eb,$ec,$ed,$ee,$ef
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f
	
;------------------------------------------------ ぞう大魔王 ;
face08:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10
	
?f02:
	dc.w	6-1,	4-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$25,$26,$27
	dc.b	$42,$43,$44,$45,$46,$47
	dc.b	$62,$63,$64,$65,$66,$67
	dc.b	$82,$83,$84,$85,$86,$87
	
?f03:
	dc.w	6-1,	4-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$0c,$0d,$0e
	dc.b	$42,$43,$44,$2c,$2d,$2e
	dc.b	$0a,$0b,$64,$4c,$4d,$4e
	dc.b	$2a,$2b,$84,$85,$86,$87
	
?f04:
	dc.w	6-1,	4-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$6c,$6d,$6e
	dc.b	$42,$43,$44,$8c,$8d,$8e
	dc.b	$4a,$4b,$64,$ac,$ad,$ae
	dc.b	$6a,$6b,$84,$85,$86,$87
	
?f05:
	dc.w	7-1,	5-1,	ptn_a+128*(12+2)+2*(15+0)
	dc.b	$40,$41,$42,$43,$44,$45,$46
	dc.b	$60,$61,$62,$63,$64,$65,$66
	dc.b	$80,$81,$82,$83,$84,$85,$86
	dc.b	$a0,$a1,$a2,$a3,$a4,$a5,$a6
	dc.b	$c0,$c1,$c2,$c3,$c4,$c5,$c6
	
?f06:
	dc.w	7-1,	5-1,	ptn_a+128*(12+2)+2*(15+0)
	dc.b	$40,$41,$42,$43,$44,$45,$46
	dc.b	$0f,$10,$11,$12,$13,$14,$15
	dc.b	$2f,$30,$31,$32,$33,$34,$35
	dc.b	$4f,$50,$51,$52,$53,$54,$55
	dc.b	$6f,$70,$71,$72,$73,$74,$75
	
?f07:
	dc.w	7-1,	5-1,	ptn_a+128*(12+2)+2*(15+0)
	dc.b	$8f,$90,$91,$92,$93,$94,$95
	dc.b	$af,$b0,$b1,$b2,$b3,$b4,$b5
	dc.b	$cf,$d0,$d1,$d2,$d3,$d4,$d5
	dc.b	$ef,$f0,$f1,$f2,$f3,$f4,$f5
	dc.b	$f6,$f7,$f8,$f9,$fa,$fb,$fc
	
?f08:
	dc.w	8-1,	6-1,	ptn_a+128*(12+1)+2*(15+0)
	dc.b	$20,$21,$22,$23,$24,$6c,$6d,$6e
	dc.b	$40,$41,$42,$43,$8a,$8b,$8d,$8e
	dc.b	$60,$61,$62,$63,$aa,$ab,$ad,$ae
	dc.b	$80,$81,$82,$83,$84,$85,$86,$87
	dc.b	$a0,$a1,$a2,$a3,$a4,$a5,$a6,$a7
	dc.b	$c0,$c1,$c2,$c3,$c4,$c5,$c6,$c7
	
?f09:
	dc.w	8-1,	6-1,	ptn_a+128*(12+1)+2*(15+0)
	dc.b	$20,$21,$22,$23,$24,$6c,$6d,$6e
	dc.b	$40,$41,$42,$43,$8a,$8b,$8d,$8e
	dc.b	$0f,$10,$11,$12,$aa,$ab,$ad,$ae
	dc.b	$2f,$30,$31,$32,$33,$34,$35,$87
	dc.b	$4f,$50,$51,$52,$53,$54,$55,$a7
	dc.b	$6f,$70,$71,$72,$73,$74,$75,$c7
	
?f10:
	dc.w	8-1,	6-1,	ptn_a+128*(12+1)+2*(15+0)
	dc.b	$20,$21,$22,$23,$24,$6c,$6d,$6e
	dc.b	$8f,$90,$91,$92,$8a,$8b,$8d,$8e
	dc.b	$af,$b0,$b1,$b2,$aa,$ab,$ad,$ae
	dc.b	$cf,$d0,$d1,$d2,$d3,$d4,$d5,$87
	dc.b	$ef,$f0,$f1,$f2,$f3,$f4,$f5,$a7
	dc.b	$f6,$f7,$f8,$f9,$fa,$fb,$fc,$c7
	
;------------------------------------------------ シェゾ ;
face09:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13,	?f14,	?f15,	?f16,	?f17
	dc.l	?f18,	?f19,	?f20
	
?f02:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$25,$26
	dc.b	$42,$43,$44,$45,$46
	dc.b	$62,$63,$64,$65,$66
	
?f03:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$0a,$0b,$0c,$0d,$0e
	dc.b	$2a,$2b,$2c,$2d,$2e
	dc.b	$4a,$4b,$4c,$65,$66
	
?f04:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$0a,$0b,$0c,$0d,$0e
	dc.b	$6a,$6b,$6c,$6d,$6e
	dc.b	$8a,$8b,$8c,$65,$66
	
?f05:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$0f,$10,$11,$12,$13
	dc.b	$2f,$30,$31,$32,$33
	dc.b	$4f,$50,$51,$14,$15
	
?f06:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$6f,$70,$71,$72,$73
	dc.b	$8f,$90,$91,$92,$93
	dc.b	$af,$b0,$b1,$14,$15
	
?f07:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$6f,$70,$71,$72,$73
	dc.b	$cf,$d0,$d1,$d2,$d3
	dc.b	$ef,$f0,$f1,$14,$15
	
?f08:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$0f,$10,$11,$12,$13
	dc.b	$2f,$30,$31,$32,$33
	dc.b	$4f,$50,$51,$d4,$d5
	
?f09:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$6f,$70,$71,$72,$73
	dc.b	$8f,$90,$91,$92,$93
	dc.b	$af,$b0,$b1,$d4,$d5
	
?f10:
	dc.w	5-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$6f,$70,$71,$72,$73
	dc.b	$cf,$d0,$d1,$d2,$d3
	dc.b	$ef,$f0,$f1,$d4,$d5
	
?f11:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+5)
	dc.b	$65,$66
	dc.b	$85,$86
	
?f12:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+5)
	dc.b	$aa,$ab
	dc.b	$ca,$cb
	
?f13:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+5)
	dc.b	$ac,$ad
	dc.b	$cc,$cd
	
?f14:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+5)
	dc.b	$14,$15
	dc.b	$34,$35
	
?f15:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+5)
	dc.b	$54,$55
	dc.b	$74,$75
	
?f16:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+5)
	dc.b	$94,$95
	dc.b	$b4,$b5
	
?f17:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+5)
	dc.b	$d4,$d5
	dc.b	$f4,$f5
	
?f18:
	dc.w	3-1,	1-1,	ptn_a+128*(12+3)+2*(15+4)
	dc.b	$7a,$7b,$7c
	
?f19:
	dc.w	3-1,	1-1,	ptn_a+128*(12+3)+2*(15+4)
	dc.b	$e0,$e1,$e2
	
?f20:
	dc.w	3-1,	1-1,	ptn_a+128*(12+3)+2*(15+4)
	dc.b	$e3,$e4,$e5
	
;------------------------------------------------ ミノタウロス ;
face10:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	
?f02:
	dc.w	2-1,	3-1,	ptn_a+128*(12+1)+2*(15+7)
	dc.b	$27,$28
	dc.b	$47,$48
	dc.b	$67,$68
	
?f03:
	dc.w	2-1,	3-1,	ptn_a+128*(12+1)+2*(15+7)
	dc.b	$0a,$0b
	dc.b	$2a,$2b
	dc.b	$4a,$4b
	
?f04:
	dc.w	2-1,	3-1,	ptn_a+128*(12+1)+2*(15+7)
	dc.b	$0c,$0d
	dc.b	$2c,$2d
	dc.b	$4c,$4d
	
?f05:
	dc.w	2-1,	3-1,	ptn_a+128*(12+1)+2*(15+7)
	dc.b	$0e,$0f
	dc.b	$2e,$2f
	dc.b	$4e,$4f
	
?f06:
	dc.w	5-1,	4-1,	ptn_a+128*(12+3)+2*(15+5)
	dc.b	$6a,$6b,$6c,$6d,$6e
	dc.b	$8a,$8b,$8c,$8d,$8e
	dc.b	$aa,$ab,$ac,$ad,$ae
	dc.b	$ca,$cb,$cc,$cd,$ce
	
?f07:
	dc.w	9-1,	6-1,	ptn_a+128*(12+0)+2*(15+1)
	
	dc.b	$01,$02,$03,$04,$05,$06,$07,$13,$14
	dc.b	$21,$22,$23,$24,$25,$26,$27,$33,$34
	dc.b	$41,$42,$43,$44,$45,$46,$47,$53,$54
	dc.b	$61,$62,$63,$64,$65,$66,$67,$68,$69
	dc.b	$10,$11,$12,$84,$85,$86,$87,$88,$89
	dc.b	$30,$31,$32,$a4,$a5,$a6,$a7,$a8,$a9
	
?f08:
	dc.w	4-1,	4-1,	ptn_a+128*(12+2)+2*(15+6)
	dc.b	$46,$2e,$2f,$49
	dc.b	$66,$4e,$4f,$69
	dc.b	$86,$87,$88,$89
	dc.b	$a6,$a7,$a8,$a9
	
?f09:
	dc.w	4-1,	4-1,	ptn_a+128*(12+2)+2*(15+6)
	dc.b	$46,$2e,$71,$72
	dc.b	$66,$4e,$91,$92
	dc.b	$af,$b0,$b1,$b2
	dc.b	$cf,$d0,$d1,$d2
	
;------------------------------------------------ ルルー ;
face11:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13,	?f14,	?f15,	?f16
	
?f02:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$22,$23,$24,$25,$26,$27
	dc.b	$42,$43,$44,$45,$46,$47
	dc.b	$62,$63,$64,$65,$66,$67
	
?f03:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$2a,$2b,$2c,$2d,$2e,$2f
	dc.b	$4a,$4b,$4c,$4d,$4e,$4f
	
?f04:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f
	
?f05:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$10,$11,$12,$13,$14,$15
	dc.b	$30,$31,$32,$33,$34,$35
	dc.b	$50,$51,$52,$53,$54,$55
	
?f06:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$10,$11,$12,$13,$14,$15
	dc.b	$70,$71,$72,$73,$74,$75
	dc.b	$4a,$4b,$4c,$4d,$4e,$4f
	
?f07:
	dc.w	6-1,	3-1,	ptn_a+128*(12+1)+2*(15+2)
	dc.b	$10,$11,$12,$13,$14,$15
	dc.b	$90,$91,$92,$93,$94,$95
	dc.b	$8a,$8b,$8c,$8d,$8e,$8f
	
?f08:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$63,$64
	dc.b	$83,$84
	
?f09:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$63,$64
	dc.b	$aa,$ab
	
?f10:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$ca,$cb
	dc.b	$ea,$eb
	
?f11:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$51,$52
	dc.b	$ac,$ad
	
?f12:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$51,$52
	dc.b	$ae,$af
	
?f13:
	dc.w	2-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$ce,$cf
	dc.b	$ee,$ef
	
?f14:
	dc.w	3-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$51,$52,$53
	dc.b	$cc,$cd,$85
	
?f15:
	dc.w	3-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$51,$52,$53
	dc.b	$b0,$b1,$b2
	
?f16:
	dc.w	3-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$d0,$d1,$d2
	dc.b	$f0,$f1,$f2
	
;------------------------------------------------ サタン様 ;
face12:
	dc.l	tbl_face0,	tbl_face1
	dc.l	?f02,	?f03,	?f04,	?f05,	?f06,	?f07,	?f08,	?f09
	dc.l	?f10,	?f11,	?f12,	?f13,	?f14,	?f15,	?f16
	
?f02:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+2)
	dc.b	$42,$43,$44,$45,$46,$47
	dc.b	$62,$63,$64,$65,$66,$67
	
?f03:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+2)
	dc.b	$0a,$0b,$0c,$0d,$0e,$0f
	dc.b	$2a,$2b,$2c,$2d,$2e,$2f
	
?f04:
	dc.w	6-1,	2-1,	ptn_a+128*(12+2)+2*(15+2)
	dc.b	$4a,$4b,$4c,$4d,$4e,$4f
	dc.b	$6a,$6b,$6c,$6d,$6e,$6f
	
?f05:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$83,$84,$85
	dc.b	$a3,$a4,$a5
	
?f06:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$8a,$8b,$8c
	dc.b	$aa,$ab,$ac
	
?f07:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$8d,$8e,$8f
	dc.b	$ad,$ae,$af
	
?f08:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$10,$11,$12
	dc.b	$30,$31,$32
	
?f09:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$50,$51,$52
	dc.b	$70,$71,$72
	
?f10:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$90,$91,$92
	dc.b	$b0,$b1,$b2
	
?f11:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$13,$14,$15
	dc.b	$33,$34,$35
	
?f12:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$53,$54,$55
	dc.b	$73,$74,$75
	
?f13:
	dc.w	3-1,	2-1,	ptn_a+128*(12+4)+2*(15+3)
	dc.b	$93,$94,$95
	dc.b	$b3,$b4,$b5
	
?f14:
	dc.w	5-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$79,$7a,$7b,$7c,$7d
	dc.b	$99,$9a,$9b,$9c,$9d
	
?f15:
	dc.w	5-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$ca,$cb,$cc,$cd,$ce
	dc.b	$ea,$eb,$ec,$ed,$ee
	
?f16:
	dc.w	5-1,	2-1,	ptn_a+128*(12+3)+2*(15+3)
	dc.b	$cf,$d0,$d1,$d2,$d3
	dc.b	$ef,$f0,$f1,$f2,$f3
	
;-------------------------------------------------------------------- ;

