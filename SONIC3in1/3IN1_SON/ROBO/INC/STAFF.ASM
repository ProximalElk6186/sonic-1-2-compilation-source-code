;===========================================
;	“ぷよぷよ”スタッフロール
;===========================================
	
roll_speed	equ	0	; 1でspeed 半分

	public	staffbuf0
	public	staffbuf1
	public	staffbuf2
	public	staffbuf3
	public	staffbuf4
	public	staffbuf5
	public	staffbuf6
	public	staffbuf7
	
;-----------------------------------
;	スタッフロールＡＣＴ
;-----------------------------------
staff:
	move.b	#$ff,chrstatus+1(a0)
	move.l	#tbl_staff,table_pc(a0)
	
;	move.w	#64*8,d0
	move.w	#64*12,d0
	jsr	act_for
	jsr	act_next

;	rts			; debug
	
	tst.w	count_0(a0)
	beq	?nt
	subq.w	#1,count_0(a0)
	rts
?nt:
	movea.l	table_pc(a0),a1	
	move.w	(a1)+,d0
	beq	nt_staff
	bmi	nt_staff0
	
;	if	roll_speed
;	lsl.w	#1,d0
	add.w	d0,d0
;	endif
	
	move.w	d0,count_0(a0)
	movea.l	(a1)+,a2
	move.l	a1,table_pc(a0)
	bra	staffchr_init
	
nt_staff:
;;	jsr	final_kar_init1		; move.w  #50*60,d0 act_for
	move.b	#$00,chrstatus+1(a0)
	move.w	#50*60,d0
	jsr	act_for
	jsr	act_next

	move.w	#$3f,ctrl_cnt+0
	jsr	sdfout
	move.w	#05*60,d0
	jsr	act_for
	jsr	act_next
	
	move.w	#-1,ctrl_cnt+4		; stardust kill
	clr.b	drvstp
	clr.b	drvcmf
	jmp	kill_act

	
nt_staff0:
	moveq	#0,d0
	move.b	difficulty,d0
	lsl.w	#2,d0
	move.l	?tbl(pc,d0.w),table_pc(a0)
	rts
?tbl:
	dc.l	tbl_staff0,	tbl_staff1,	tbl_staff2,	tbl_staff3

;---------------------------------------------------------
;	スタッフロールキャラクタのＡＣＴ初期化
;	input)	a2 <- staff charactor table address
;---------------------------------------------------------
staffchr_init:
	lea	staff_flg,a1
	move.w	#8-1,d0
?lp:
	tst.b	(a1,d0.w)
	beq	?nt
	dbra	d0,?lp
	rts
?nt:
	move.b	#$ff,(a1,d0.w)
	lea	staffchr,a1
	jsr	make_sact
	bcc	?nt0
	rts
?nt0:
	move.l	a0,table_pc(a1)
	move.b	#10010001b,chrstatus(a1)
	move.b	#7,chrnum(a1)
	move.b	d0,typenum(a1)
	move.w	d0,count_0(a1)		; entry number
	move.w	(a2)+,px_h(a1)
	move.w	#128+8*28,py_h(a1)
	move.l	#-1*$8000,dy_h(a1)
	
	if	roll_speed
	move.l	#-1*$4000,dy_h(a1)
	endif

	lea	ascii_tbl,a4
	lea	staffbuf0,a3
	mulu	#staffbuf_size,d0
	adda.l	d0,a3			; a3 <- charactor table address
	
	move.w	(a2)+,d0
	move.w	d0,(a3)+
	subq.w	#1,d0			; d0.w <- counter
	clr.w	d1			; d1.w <- ofset_x
	
lp_staffchr_init:
	moveq	#0,d2
	move.b	(a2)+,d2
	move.b	0(a4,d2.w),d2
	bne.b	?nt
	addq.w	#8,d1
	bra.b	lp_staffchr_init
?nt:
	public	stafftest
stafftest:
	ori.w	#$8500,d2		; cp
	move.w	#$120,(a3)+		; ofset_y
	move.b	#0,(a3)+		; size
	move.b	#0,(a3)+		; priority
	move.w	d2,(a3)+		; data
	move.w	d1,(a3)+		; ofset_x
	addq.w	#8,d1
	dbra	d0,lp_staffchr_init
	rts

;---------------------------------------------
;	スタッフロールキャラクタのＡＣＴ
;---------------------------------------------
staffchr:
	movea.l	table_pc(a0),a1
	tst.b	chrstatus+1(a1)
	beq	nt_staffchr0
	
	jsr	chrmove
	cmpi.w	#128-16,py_h(a0)
	bcs	nt_staffchr
	rts
	
nt_staffchr:
	lea	staff_flg,a1
	move.w	count_0(a0),d0
	clr.b	(a1,d0.w)
	jmp	kill_act
	
nt_staffchr0:
	jsr	act_next
	rts
	
;--------------------------------------
;	スタッフロールのテーブル
;--------------------------------------
_:	set	$45
_sega:	set	$51525354
_c:	set	$50
_1993:	set	$5860605a
_.:	set	$47
;--------------------------------------
dfname:	macro	name,time
	dc.w	time
	dc.l	name
	endm
;--------------------------------------
v_pos:	set	10*8

;	thank you fo your palying	(c)1993 compile / sega
tbl_staff0:
	dfname	ms_staff25,	02*8	;2
	dfname	ms_staff26,	06*8
	dfname	ms_sega,	03*4
	dfname	ms_compile,	v_pos
	dc.w	0
	
;	let's play hardest level.	(c)1993 compile / sega
tbl_staff1:
	dfname	ms_staff28,	02*8
	dfname	ms_staff29,	05*8
	dfname	ms_sega,	03*4
	dfname	ms_compile,	v_pos
	dc.w	0

;	let's play hard level.		(c)1993 compile / sega
tbl_staff2:
	dfname	ms_staff28,	02*8
	dfname	ms_staff30,	05*8
	dfname	ms_sega,	03*4
	dfname	ms_compile,	v_pos
	dc.w	0
	

;	let's play nomal level.		(c)1993 compile / sega
tbl_staff3:
	dfname	ms_staff28,	02*8
	dfname	ms_staff31,	05*8
	dfname	ms_sega,	03*4
	dfname	ms_compile,	v_pos
	dc.w	0
	
	
ms_staff25:
	dc.w	128+11*8,	09		; x座標、文字数
	dc.b	'Thank you' 
ms_staff26:
	dc.w	128+17*8,	12		; x座標、文字数
	dc.b	'for playing.'
	
ms_compile:
	dc.w	128+4*26,	14		; x座標、文字数
	dc.b	'@ 1993 COMPILE'

ms_sega:
	dc.w	128+4*29,	11		; x座標、文字数
	dc.b	'@ 1993 ',$7c,$7d,$7e,$7f
	
ms_staff28:
	dc.w	128+8*10,	09
	dc.b	'Let',$27,'s try'
	
ms_staff29:
	dc.w	128+8*16,	14
	dc.b	'hardest level.'
	
ms_staff30:
	dc.w	128+8*19,	11
	dc.b	'hard level.'
	
ms_staff31:
	dc.w	128+8*17,	13
	dc.b	'normal level.'

;--------------------------------------------
	
tbl_staff:
	dfname	?msg_staff,	30*8

	dfname	?msg_producer2,	08*8
	dfname	?nam_ishii,	04*8
	dfname	?nam_ohba,	04*8
	dfname	?nam_niitani,	12*8

	dfname	?msg_director,	08*8
	dfname	?nam_shinyu,	04*8
	dfname	?nam_yanagihori,04*8
	dfname	?nam_tsukamoto, 16*8
	
	dfname	?msg_graphic,	10*8
	dfname	?nam_segawa,	05*8
	dfname	?nam_yamaguchi,	05*8
	dfname	?nam_moriya,	05*8
	dfname	?nam_saka,	05*8
	dfname	?nam_comdes,	16*8

	dfname	?msg_program,	10*8
	dfname	?nam_ishihara,	04*8
	dfname	?nam_aoki,	04*8
	dfname	?nam_compro,	01*8
	dfname	?nam_compro2,	16*8

	dfname	?msg_music,	08*8
	dfname	?nam_hikichi,	01*8
	dfname	?msg_cube,	03*8
	dfname	?nam_nagao,	12*8

	dfname	?msg_special,	08*8
	dfname	?nam_yokoyama,	16*8

	dfname	?msg_soa,	12*8

	dfname	?msg_producer,	08*8
	dfname	?nam_max,	12*8

	dfname	?msg_design,	08*8
	dfname	?nam_max,	04*8
	dfname	?nam_brian,	04*8
	dfname	?nam_dave,	12*8

	dfname	?msg_sound,	08*8
	dfname	?nam_david,	16*8

	dc.w	$8000

;------------------------------------------------ dummy ;
pos0:	set	128+05*8
pos1:	set	128+18*8


?msg_staff:
	dc.w	pos0,		5
	dc.b	'STAFF'	
;         0123456789

?msg_producer:
	dc.w	pos0,		8
	dc.b	'PRODUCER'		

?msg_director:
	dc.w	pos0,		9
	dc.b	'DIRECTORS'

?msg_design:
	dc.w	pos0,		9
	dc.b	'DESIGNERS'

?msg_graphic:
	dc.w	pos0,		17
	dc.b	'GRAPHIC DESIGNERS'	

?msg_program:
	dc.w	pos0,		11
	dc.b	'PROGRAMMERS'

?msg_music:
	dc.w	pos0,		12
	dc.b	'MUSIC AND FX'	

?msg_sound:
	dc.w	pos0,		5
	dc.b	'SOUND'

?msg_special:
	dc.w	pos0,		17
	dc.b	'SPECIAL THANKS TO'

?msg_soa:
	dc.w	pos0,		15
	dc.b	'SEGA OF AMERICA'

?msg_cube:
	dc.w	pos1+12*8,	6
	dc.b	'-CUBE-'

	
?nam_shinyu:
	dc.w	pos1,	13		;新湯 
	dc.b	'Tetsuo Shinyu'

?nam_yanagihori:
	dc.w	pos1,		19	;柳堀
	dc.b	'Takayuki Yanagihori'

?nam_segawa:
	dc.w	pos1,		13	;瀬川 
	dc.b	'Takaya Segawa'

?nam_yamaguchi:
	dc.w	pos1,		15	;山口 
	dc.b	'Saori Yamaguchi'

?nam_moriya:
	dc.w	pos1,		14	;森屋 
	dc.b	'Hideaki Moriya'

?nam_saka:
	dc.w	pos1,		12	;坂 
	dc.b	'Keisuke Saka'

?nam_ishihara:
	dc.w	pos1,		15	;石原
	dc.b	'Manabu Ishihara'

?nam_aoki:
	dc.w	pos1,		12	;青木 
	dc.b	'Tsukasa Aoki'

?nam_nagao:
	dc.w	pos1,		14	;長尾 
	dc.b	'Masayuki Nagao'

?nam_hikichi:
	dc.w	pos1,		16	;曵地 
	dc.b	'Masanori Hikichi'
;	dc.b	'   ',$27,'CUBE',$27	;'CUBE'

?nam_yokoyama:
	dc.w	pos1,		16	;横山 
	dc.b	'Shinobu Yokoyama'

?nam_max:
	dc.w	pos1,		10
	dc.b	'Max Taylor'

?nam_brian:
	dc.w	pos1,		12
	dc.b	'Brian Ransom'

?nam_dave:
	dc.w	pos1,		11
	dc.b	'Dave Albert'

?nam_david:
	dc.w	pos1,		14
	dc.b	'David Javelosa'


?msg_producer2:
	dc.w	pos0,		9
	dc.b	'PRODUCERS'		

?nam_ishii:
	dc.w	pos1,		10	
	dc.b	'Yoji Ishii'

?nam_ohba:
	dc.w	pos1,		14
	dc.b	'Noriyoshi Ohba'

?nam_niitani:
	dc.w	pos1,		11
	dc.b	'Moo Niitani'

?nam_tsukamoto:
	dc.w	pos1,		12
	dc.b	'M. Tsukamoto'

?nam_comdes:
	dc.w	pos1,		18
	dc.b	"COMPILE'S DESIGNER"

?nam_compro:
	dc.w	pos1,		9
	dc.b	"COMPILE'S"

?nam_compro2:
	dc.w	pos1+5*8,	10
	dc.b	"PROGRAMMER"

;-------------------------------------------------------------------- ;
