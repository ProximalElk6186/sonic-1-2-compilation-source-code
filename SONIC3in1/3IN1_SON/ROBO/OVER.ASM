;========================================
;	ƒQ[ƒ€ƒI[ƒo[ŠÖ˜A‚Ìˆ—
;========================================
	
europe_sw	equ	0		;USA=0	EUROPE=1		

	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	include	.\INC\sound.inc
	include	.\INC\graph.inc

	include	.\INC\password.tbl

	
	public	set_overact,	gameover,	over_endless0
	
	extern	rank0_init
	extern	add_score
	extern	tbl_monster_init,	put_battlecnt
	extern	ptbl_monster,	monster_parts,	aruru_parts
	extern	tbl_face_init,	face_init1,	tbl_monster_sequence
	extern	set_battle_credit,	check_credit
	extern	put_wait_init
	extern	get_keydat,	value_init,	get_next0,	lp_retry
	extern	get_blockadr,	get_blockloc
	extern	set_lanking,	input1_init
	extern	put_puyo,	set_stgclr_bgm
	
	extern	act_init,	put_battle_star,	tbl_palette
	extern	make_act,	make_sact,	act_next_cancel
	extern	kill_act,	kill_act0,	kill_act1,	bitdev
	extern	act_for,	act_next,	chrmove,	pat_set

_bell_pass:	set	$70
_bell_allclr:	set	$70


;------------------------------------------------
;	‰Ô‰Î‚Ì‚`‚b‚s‰Šú‰»(player#0ê—p)
;------------------------------------------------
flower_init:
	eori.b	#00000001b,player(a0)
	bsr	get_blockloc
	eori.b	#00000001b,player(a0)
	addi.w	#8*2,d0
	move.w	d0,d3
	
	move.w	#4-1,d1
?lp:
	lea	flower,a1
	bsr	make_act
	bcs	?nt
	
	move.b	#00001111b,chrstatus(a1)
	move.b	#37,chrnum(a1)
	move.b	d1,typenum(a1)
	move.w	d1,d2
	lsl.w	#4,d2
	jsr	rnd
	andi.b	#00001111b,d0
	or.b	d0,d2
	move.w	d2,count_0(a1)
	
	move.w	#16*4,d0
	jsr	rnd_max
	add.w	d3,d0
	move.w	d0,px_h(a1)
	move.w	#128+8*28,py_h(a1)
	move.w	#-4,dy_h(a1)
	move.w	#-1,scy(a1)
	move.w	#12*$100,sdy(a1)
	move.w	px_h(a1),scx(a1)
	move.w	#1,dx_h(a1)
	move.w	#32*$100,sdx(a1)
?nt:
	dbra	d1,?lp
	rts
	
;---------------------------
;	‰Ô‰Î‚Ì‚`‚b‚s
;---------------------------
flower:
	move.w	#$18,d0
	jsr	act_for
	jsr	act_next

	tst.w	count_0(a0)
	beq	?nt0
	subq.w	#1,count_0(a0)
	rts
?nt0:
	ori.b	#10000000b,chrstatus(a0)
	move.w	#64,count_0(a0)
	bsr	act_next
	
	bsr	chrmove
	subq.w	#1,count_0(a0)
	beq	?nt
	rts
?nt:
	move.b	#00000000b,chrstatus(a0)
	move.w	#8,d0
	bsr	act_for
	bsr	act_next
	
flower0_init:
	clr.w	d0
	move.b	typenum(a0),d0
	lsl.w	#2,d0
	movea.l	ptbl_flower(pc,d0.w),a2
	move.w	#8-1,d3
	
lp_flower:
	lea	flower0,a1
	bsr	make_act
	bcs	?nt
	
	move.b	#10000111b,chrstatus(a1)
	move.b	chrnum(a0),chrnum(a1)
	move.b	typenum(a0),typenum(a1)
	move.l	a2,table_pc(a1)
	
	move.w	px_h(a0),px_h(a1)
	move.w	py_h(a0),py_h(a1)
	move.w	#-1,scy(a1)
	move.w	#8*$100,sdy(a1)
	
	move.b	d3,d0
	lsl.b	#5,d0
	move.w	#1*$100,d1
	jsr	sin
	move.l	d2,dx_h(a1)
	jsr	cos
	move.l	d2,dy_h(a1)
?nt:
	dbra	d3,lp_flower
	
	move.b	#_flower,d0
	jsr	sout
	bra	kill_act
	
ptbl_flower:
	dc.l	?ptbl0,	?ptbl1,	?ptbl2,	?ptbl3
?ptbl0:
	dc.w	0+08*$100
	dc.w	4+32*$100
	dc.w	8+64*$100
	dc.w	$fe00
?ptbl1:
	dc.w	1+08*$100
	dc.w	5+32*$100
	dc.w	9+64*$100
	dc.w	$fe00
?ptbl2:
	dc.w	2+08*$100
	dc.w	6+32*$100
	dc.w	10+64*$100
	dc.w	$fe00
?ptbl3:
	dc.w	3+08*$100
	dc.w	7+32*$100
	dc.w	11+64*$100
	dc.w	$fe00
	
;----------------------------------
;	‚Q‚o‘Îí‚Ì‰Ô‰Î‰Šú‰»
;----------------------------------
flower_init_battle:
	lea	?tbl,a2			; location_y table
	move.w	#128+16*2,d1
	tst.b	player(a0)
	bne	?nt
	move.w	#128+16*14,d1
?nt:
	move.w	#4-1,d0
?lp:
	lea	flower_battle,a1
	jsr	make_act
	bcs	?nt0
	
	move.b	#37,chrnum(a1)
	move.b	d0,typenum(a1)
	
	push	d0
	jsr	rnd
	andi.w	#$003f,d0
	add.w	d1,d0
	move.w	d0,px_h(a1)
	pop	d0
	
	move.w	d0,d2
	lsl.w	#4,d2
	move.w	d2,count_0(a1)
	move.w	(a2)+,py_h(a1)
?nt0:
	dbra	d0,?lp
	rts
?tbl:
	dc.w	128+8*4,	128+8*7,	128+8*6,	128+8*5
	
flower_battle:
	tst.w	count_0(a0)
	beq	flower0_init
	subq.w	#1,count_0(a0)
	rts
	
;-------------------------------
;	¬‚³‚¢‰Ô‰Î‚`‚b‚s
;-------------------------------
flower0:
	bsr	chrmove
	bcs	kill_act
	bsr	pat_set
	bcs	kill_act
	rts
	
;------------------------------------------------------
;	©•ª‚ÌƒtƒB[ƒ‹ƒh‚ğ‰Šú‰»(message •\¦•”•ª‚Ì‚İ)
;------------------------------------------------------
clear_field:
	move.w	#$8000+10,d0
	swap	d0
	move.b	player(a0),d0
	jmp	vdpcoms
	
;-------------------------------------------
;	‚x‚n‚t@‚v‚h‚m•\¦‚Ì‰Šú‰»
;-------------------------------------------

win_init:
	lea	win,a1
	bra	make_sact
	nop
	nop
	nop
	nop


	
	if	0
	bcc	?nt
	rts
?nt:
	move.b	#24,chrnum(a1)
	move.l	a0,table_sv(a1)
	move.b	player(a0),d0
eori.b	#00000001b,d0
	move.b	d0,player(a1)
	rts
	endif
	
;----------------------------------------
;	‚x‚n‚t@‚v‚h‚m•\¦‚`‚b‚s
;----------------------------------------


win:


	move.w	#10,count_0(a0)
	jsr	act_next
	
	move.w	#$9b00,d0
	move.b	count_0+1(a0),d0
	swap	d0
	jsr	vdpcoms
	
	subq.w	#1,count_0(a0)
	beq	nt_win
	rts
nt_win:
	jsr	act_next
	
	move.w	#$8000+12,d0
	swap	d0
	move.w	#$0f00,d0
	jmp	vdpcoms
	
;-------------------------------------------------------
;	‚â‚Á‚½I‚`‚b‚s‚Æ‚Î‚½‚ñ‚«‚ã[‚`‚b‚s‚Ì‰Šú‰»
;-------------------------------------------------------
yatta_init:
	movem.l	a0,-(sp)
	lea	bg06,a0
	move.w	#$2000*2,d0
	jsr	vopen			; grafic “WŠJ
	lea	bgall,a0
	move.w	#$2000*1,d0
	di
	jsr	bitdev			; grafic “WŠJ
	ei
	lea	tbl_palette,a2
	adda.l	#76*$20,a2
	move.b	#3,d0			; color bank 3
	jsr	restore			; set color
	movem.l	(sp)+,a0
	
	lea	yatta,a1
	bsr	make_sact
	bcs	?nt
	move.b	#10000000b,chrstatus(a1)
	move.b	#39,chrnum(a1)
	move.l	a0,table_sv(a1)
	move.b	player(a0),player(a1)
	eori.b	#00000001b,player(a1)
	move.b	#$ff,chrstatus+1(a1)	; flg set

	move.l	a1,a2
	lea	yatta_puyo,a1		; ‚‚Œ‚Œ@‚’‚‰‚‡‚ˆ‚”‚Ì‚Õ‚æ
	bsr	make_sact
	bcs	?nt
	move.b	#10000000b,chrstatus(a1)
	move.b	#39,chrnum(a1)
	move.b	#18,typenum(a1)
	move.w	#75,count_1(a1)
	move.w	#31,count_2(a1)
	move.l	a2,table_sv(a1)
	move.l	#tbl_yatta_puyo,table_pc(a1)
	moveq	#2-1,d1
	lea	?pos_tbl,a3
?lp:
	lea	kira,a1		; ‚‚Œ‚Œ@‚’‚‰‚‡‚ˆ‚”‚Ì”½Ë
	bsr	make_sact
	bcs	?nt
	move.b	#00000000b,chrstatus(a1)
	move.b	#39,chrnum(a1)
	move.b	#21,typenum(a1)
	move.l	a2,table_sv(a1)
	move.b	(a3)+,count_1+1(a1)	; x offset
	move.b	(a3)+,count_2+1(a1)	; y offset
	jsr	rnd
	andi.b	#00111111b,d0
	move.b	d0,change_timer(a1)
	dbra	d1,?lp

	lea	batan,a1
	bsr	make_sact
	bcs	?nt
	move.b	#10010011b,chrstatus(a1)
	move.b	#39,chrnum(a1)
	move.b	#1,typenum(a1)
	move.l	a0,table_sv(a1)
	move.b	player(a0),player(a1)
	move.b	#$ff,chrstatus+1(a1)	; flg set
	move.l	#tbl_batan,table_pc(a1)

	move.l	a1,a2
	lea	yatta_puyo,a1		; ‚n‚ˆ@‚‚‚Ì‚Õ‚æ
	bsr	make_sact
	bcs	?nt
	move.b	#10000000b,chrstatus(a1)
	move.b	#39,chrnum(a1)
	move.b	#25,typenum(a1)
	move.w	#76,count_1(a1)
	move.w	#47,count_2(a1)
	move.l	a2,table_sv(a1)
	move.l	#tbl_batan_puyo,table_pc(a1)

	moveq	#2-1,d1
?lp2:
	lea	yuge,a1			; “’‹C
	bsr	make_sact
	bcs	?nt
	move.b	#00000000b,chrstatus(a1)
	move.b	#39,chrnum(a1)
	move.b	#30,typenum(a1)
	move.l	a2,table_sv(a1)
	move.w	(a3)+,count_1(a1)	; x offset
	move.w	(a3)+,count_2(a1)	; y offset
	move.l	(a3),table_pc(a1)
	move.l	(a3)+,angle(a1)		; save table top
	dbra	d1,?lp2
?nt:
	rts

?pos_tbl:
	dc.b	44,4,82,2		; ”½Ë
	dc.w	60,2
	dc.l	tbl_yuge
	dc.w	$fffb,55		; “’‹C
	dc.l	tbl_yugev

;------------------------------
;	¯‚Ì‚`‚b‚s‰Šú‰»
;------------------------------
star_init:
	move.w	#32-1,d0
	lea	ptbl_star,a2
	
lp_star_init:
	lea	star,a1
	jsr	make_act
	bcs	?nt
	
	move.l	a0,table_sv(a1)
	move.b	chrnum(a0),chrnum(a1)
	move.w	px_h(a0),scx(a1)
	addi.w	#8*6,scx(a1)		; ’†S
	move.w	scy(a0),scy(a1)
	addi.w	#8*3,scy(a1)
	
	move.b	d0,d1
	lsl.b	#4,d1
	move.b	d0,d2
	lsr.b	#1,d2
	andi.b	#00001000b,d2
	or.b	d2,d1
	move.b	d1,angle(a1)
	
	move.w	d0,d1
	andi.b	#00010000b,d1
	move.w	#8,d2
	lsl.w	d2,d1
	addi.w	#8*4*$100,d1
	move.w	d1,dist(a1)
	
	move.w	d0,d1
	lsl.b	#2,d1
	andi.b	#00001100b,d1
	move.l	(a2,d1.w),table_pc(a1)
	
	move.b	#1,dx_h(a1)
	cmpi.b	#16,d0
	bcc	?nt
	move.b	#-1,dx_h(a1)
?nt:
	dbra	d0,lp_star_init
	rts
	
;------------------------
;	¯‚Ì‚`‚b‚s
;------------------------
star:
	jsr	pat_set
	move.b	#10000000b,chrstatus(a0)
	jsr	act_next
	
	move.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act

	jsr	pat_set
	move.b	angle(a0),d0
	move.w	dist(a0),d1
	jsr	sin
	swap	d2
	add.w	scx(a0),d2
	move.w	d2,px_h(a0)
	
	addi.b	#$28,d0
	asr.w	#1,d1
	jsr	cos
	swap	d2
	add.w	scy(a0),d2
	move.w	d2,py_h(a0)
	
	move.b	dx_h(a0),d0
	add.b	d0,angle(a0)
	
?nt:
	rts
	
ptbl_star:
	dc.l	?ptbl0,	?ptbl1,	?ptbl2,	?ptbl3,	?ptbl4
?ptbl0:
	dc.w	03+04*$100
	dc.w	04+04*$100
	dc.w	05+04*$100
	dc.w	$ff00
	dc.l	?ptbl0
?ptbl1:
	dc.w	08+04*$100
	dc.w	07+04*$100
	dc.w	06+04*$100
	dc.w	$ff00
	dc.l	?ptbl1
?ptbl2:
	dc.w	09+04*$100
	dc.w	10+04*$100
	dc.w	11+04*$100
	dc.w	$ff00
	dc.l	?ptbl2
?ptbl3:
	dc.w	14+04*$100
	dc.w	13+04*$100
	dc.w	12+04*$100
	dc.w	$ff00
	dc.l	?ptbl3
?ptbl4:
	dc.w	15+04*$100
	dc.w	16+04*$100
	dc.w	17+04*$100
	dc.w	$ff00
	dc.l	?ptbl4
	
;-----------------------------
;	‚â‚Á‚½I‚`‚b‚s
;-----------------------------
yatta:
	bsr	get_blockloc
;	addi.w	#16*3,d0
	move.w	d0,px_h(a0)
	addi.w	#16*4+8,d1
	move.w	d1,scy(a0)
	bsr	star_init
	bsr	act_next
	
	movea.l	table_sv(a0),a1
	btst	#2,chrstatus+1(a1)
	beq	kill_act
	
	btst	#1,chrstatus+1(a1)
	beq	nt_yatta
	
	move.b	angle(a0),d0
	ori.b	#10000000b,d0
	move.w	#16*$100,d1
	jsr	sin
	swap	d2
	add.w	scy(a0),d2
	move.w	d2,py_h(a0)
	add.b	#4,angle(a0)
	rts
	
nt_yatta:
	move.b	#0,chrstatus+1(a0)		; q‹Ÿ‚ÍI‚í‚è
	move.b	#10000000b,chrstatus(a0)
	move.b	#41,chrnum(a0)
	move.l	#ptbl_overfont,table_pc(a0)	; game over ‚Ì•¶š
	move.w	scy(a0),py_h(a0)
	addi.w	#16*3,px_h(a0)
;	addi.w	#8*4,py_h(a0)
	subi.w	#8,py_h(a0)

	bsr	act_next
	jmp	pat_set

;------------------------------------
;	‚‚Œ‚Œ@‚’‚‰‚‡‚ˆ‚”@‚Ì‚Õ‚æ
;------------------------------------
yatta_puyo:
	move.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act

	move.w	px_h(a1),d0	; set position
	add.w	count_1(a0),d0
	move.w	d0,px_h(a0)
	move.w	py_h(a1),d0
	add.w	count_2(a0),d0
	move.w	d0,py_h(a0)
	jmp	pat_set

tbl_yatta_puyo:
	dc.w	18+60*$100
	dc.w	19+08*$100
	dc.w	18+05*$100
	dc.w	20+05*$100
	dc.w	19+05*$100
	dc.w	18+05*$100
	dc.w	19+05*$100
	dc.w	$ff00
	dc.l	tbl_yatta_puyo
tbl_batan_puyo:
	dc.w	25+30*$100
	dc.w	26+07*$100
	dc.w	27+05*$100
	dc.w	28+04*$100
	dc.w	27+03*$100
	dc.w	26+03*$100
	dc.w	25+03*$100
	dc.w	29+03*$100
	dc.w	25+03*$100
	dc.w	26+03*$100
	dc.w	25+03*$100
	dc.w	29+03*$100
	dc.w	$ff00
	dc.l	tbl_batan_puyo
	
;---------------------------------
;	”½Ë‚`‚b‚s
;---------------------------------
kira:
	move.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act

	move.w	px_h(a1),d0	; set position
	add.w	count_1(a0),d0
	move.w	d0,px_h(a0)
	move.w	py_h(a1),d0
	add.w	count_2(a0),d0
	move.w	d0,py_h(a0)
	tst.b	change_timer(a0)	; check timer
	beq.s	?nt
	subi.b	#1,change_timer(a0)
	rts
?nt:
	move.b	count_0(a0),d0		; now mode
	beq.s	?set1
	cmpi.b	#1,d0
	beq.s	?set2
	move.b	#0,count_0(a0)		; init mode 
	move.b	#0,chrstatus(a0)	; not put
	jsr	rnd
	andi.b	#00111111b,d0
	addi.b	#100-32,d0		; 100 +- 32
	move.b	d0,change_timer(a0)	; set timer
	rts

?set2:
	move.b	#22,typenum(a0)
	bra.s	?set3
?set1:
	move.b	#10000000b,chrstatus(a0) ; put please
	move.b	#21,typenum(a0)		; set kirari
?set3:
	addi.b	#1,count_0(a0)		; set next mode
	move.b	#5,change_timer(a0)
	rts


;---------------------------------
;	‚Î‚½‚ñ‚«‚ã[‚`‚b‚s
;---------------------------------
check_batan:
	movea.l	table_sv(a0),a1
	btst	#2,chrstatus+1(a1)
	beq	?nt
	btst	#1,chrstatus+1(a1)
	beq	?nt
	rts
?nt:
	pop	d0
	clr.b	chrstatus+1(a0)		; q‹Ÿ‚ÍQ‚éŠÔ
	bra	kill_act
batan:
	bsr	get_blockloc
	sub.w	#16,d0
	move.w	d0,px_h(a0)
	addi.w	#16*(4-7),d1
	move.w	d1,py_h(a0)
	move.l	#32*$10000/32,dx_h(a0)
	move.l	#16*$10000/32,dy_h(a0)
	move.w	#6,count_1(a0)
lp_batan:
	move.w	#32,count_0(a0)
	bsr	act_next
	
	bsr	check_batan
	tst.w	count_0(a0)
	beq	?nt
	jsr	chrmove
	jsr	pat_set
	subq.w	#1,count_0(a0)
	rts
?nt:
	tst.w	count_1(a0)
	beq	nt_batan
	subq.w	#1,count_1(a0)
	move.l	dx_h(a0),d0
	neg.l	d0
	move.l	d0,dx_h(a0)
	bra	lp_batan
nt_batan:
	move.l	dx_h(a0),d0
	neg.l	d0
	move.l	d0,dx_h(a0)
	move.w	#32/2,d0
	bsr	act_for
	jsr	chrmove
	jsr	pat_set
	bsr	act_next
	
;------------------------------------------------ ;
lp_batan0:
	bsr	act_next
	bsr	check_batan
	cmpi.w	#128+16,py_h(a0)
	bcs	?nt
	subq.w	#1,py_h(a0)
	rts
?nt:
	move.b	#10000101b,chrstatus(a0)
	clr.l	dy_h(a0)
	move.w	#32*$100,sdy(a0)
	move.w	#$ffff,scy(a0)
	bsr	act_next
	
	bsr	check_batan
	jsr	chrmove
	jsr	pat_set
	cmpi.w	#128+16*5,py_h(a0)
	bcc	?nt0
	rts
?nt0:
	move.w	#128+16*5,py_h(a0)
	bra	lp_batan0
	
tbl_batan:
	dc.w	01+30*$100
	dc.w	23+10*$100
	dc.w	01+05*$100
	dc.w	24+13*$100
	dc.w	$ff00
	dc.l	tbl_batan
;---------------------------------
;	“’‹C‚`‚b‚s
;---------------------------------
yuge:
	move.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act

	move.w	px_h(a1),d0	; set position
	add.w	count_1(a0),d0
	move.w	d0,px_h(a0)
	move.w	py_h(a1),d0
	add.w	count_2(a0),d0
	move.w	d0,py_h(a0)
	tst.b	count_3(a0)	; check flg
	bne.s	?act
	cmpi.b	#24,typenum(a1)	; e‚ª‚‚ˆ@‚‚‚Ì‚R‚©
	bne.s	?wait
	cmpi.b	#12,change_timer(a1)
	bne.s	?wait
	move.b	#1,count_3(a0)	; set flg
?wait:
	rts
?act:
	move.b	#10000000b,chrstatus(a0) ; put please
	jsr	pat_set
	bcc.s	?end
	move.b	#00000000b,chrstatus(a0) ; clr please
	clr.b	count_3(a0)	; clr flg
	move.l	angle(a0),d0
	move.l	d0,table_pc(a0)	; set start table
?end:
	rts

tbl_yuge:
	dc.w	30+4*$100
	dc.w	31+5*$100
	dc.w	32+6*$100
	dc.w	33+7*$100
	dc.w	$fe00

tbl_yugev:
	dc.w	34+4*$100
	dc.w	35+5*$100
	dc.w	36+6*$100
	dc.w	37+7*$100
	dc.w	$fe00

;-----------------------------------------------
;	‚s‚q‚x@‚`‚f‚`‚h‚m•\¦‚`‚b‚s‰Šú‰»
;-----------------------------------------------
fukidashi_init:
	lea	fukidashi,a1
	jsr	make_sact
	bcc	?nt
	rts
?nt:
	move.l	a0,table_sv(a1)
	move.b	#39,chrnum(a1)
	move.b	#2,typenum(a1)
	move.w	#128+8*19,px_h(a1)
	move.w	#128+8*17+4,py_h(a1)
	rts
	
fukidashi:
	move.w	#64,d0
	jsr	rnd_max
	addi.w	#32,d0
	move.w	d0,count_0(a0)
	bsr	act_next
	
	tst.w	count_0(a0)
	beq	?nt
	subq.w	#1,count_0(a0)
	rts
?nt:
	move.b	#10000000b,chrstatus(a0)
	move.w	#48,d0
	bsr	act_for
	bsr	act_next
	move.b	#00000000b,chrstatus(a0)
	bra	fukidashi
	
;---------------------------------------------
;	ƒQ[ƒ€ƒI[ƒo[‚Ì‰‰o‚`‚b‚s‰Šú‰»
;---------------------------------------------
set_overact:
	bsr	get_blockadr
	adda.l	#12*2,a2		; a2 <- block data address
	move.w	#12*12-2,d0
?lp:
	move.b	(a2,d0.w),d1
	beq	?nt
	andi.b	#01110000b,d1
	cmpi.b	#01100000b,d1
	beq	?nt
	
	andi.b	#11110011b,(a2,d0.w)
	;andi.b	#01110000b,(a2,d0.w)
	;ori.b	#00000101b,(a2,d0.w)
?nt:
	subq.w	#2,d0
	bcc	?lp
	
	di
	bsr	put_puyo
	ei
	
;------------------------------------------------ °‚ğ•ö‚·ACTì¬ ;
	clr.w	d3			; act number counter
	
	lea	kuzusu,a1
	bsr	make_sact
	bcs	?nt0
	
	addq.w	#1,d3
	move.l	a0,table_sv(a1)			; act work address of "game"
	move.l	#ptbl_kuzusu,table_pc(a1)
	move.b	#$ff,chrnum(a1)
	
;------------------------------------------------ scroll ‚·‚é‚`‚b‚sì¬
?nt0:
	bsr	get_blockadr
	adda.l	#12*2,a2
	
	andi.w	#$007f,d0
	move.w	d0,d2			; d2.w <- scroll data offset address
	bsr	get_blockloc
	addi.w	#23,d0			; d0.w <- base_x
	lea	tbl_over,a3
	
	move.w	#6-1,d1
?lp0:
	lea	over,a1
	bsr	make_sact
	bcs	?nt1
	
	bsr	get_overclr			; get puyo color
	
	addq.w	#1,d3
	move.l	a0,table_sv(a1)			; act work address of "game"
	move.b	#00000100b,chrstatus(a1)
	move.w	d0,px_h(a1)
	;move.w	#0,py_h(a1)
	;move.w	#0,dy_h(a1)
	move.w	#32*$100,sdy(a1)		; ***
	move.w	#$ffff,scy(a1)
	move.w	d2,table_pc(a1)			; scroll data offset address
	
	move.w	d1,d4
	lsl.w	#1,d4
	move.w	12*0(a3,d4.w),count_act(a1)
	move.w	12*1(a3,d4.w),sdx(a1)		; —H—ì‚Õ‚æ‚Ì‰Á‘¬“x
	
?nt1:
	addi.w	#10,d0
	addq.w	#4,d2
	adda.l	#2,a2
	dbra	d1,?lp0
	move.w	d3,count_0(a0)
	rts
	
;------------------------------
;	ƒQ[ƒ€ƒI[ƒo[
;------------------------------
gameover:
	cmpi.b	#1,gamemode
	bcc	?nt0
	jsr	clrsd
	bsr	act_next
?nt0:
	bsr	set_over
	bsr	set_overact
	bsr	act_next
	
	tst.w	count_0(a0)
	beq	?nt
	rts
?nt:
	bsr	value_init		; field initialize
	di
	bsr	put_puyo
	ei
	bsr	act_next
	
	bsr	get_blockadr
	andi.w	#$007f,d0		; d0.w <- scroll data offset address
	move.w	#6-1,d1
	lea	line_v+0,a2
?lp:
	clr.l	(a2,d0.w)
	addq.w	#4,d0
	dbra	d1,?lp
	
;----------------------------------------------  Šeƒ‚[ƒh‚Ìˆ—‚Ö•ªŠò
	clr.w	d0
	move.b	gamemode,d0
	andi.b	#00000011b,d0
	lsl.b	#2,d0
	movea.l	?tbl(pc,d0.w),a2
	jmp	(a2)
?tbl:
	dc.l	over_scenario,	over_battle
	dc.l	over_endless,	over_endless
tbl_over:
	dc.w	16*2,	16*1+4,	16*0,	16*0+4,	16*1,	16*2+4
tbl_over0:
	dc.w	11*$100,9*$100,	7*$100,	8*$100,	10*$100,11*$100
	
;---------------------------------------
;	ƒQ[ƒ€ƒI[ƒo[’¼Œã‚Ìˆ—
;---------------------------------------
set_over:
	clr.w	d0
	move.b	gamemode,d0
	;andi.b	#00000011b,d0
	lsl.b	#2,d0
	movea.l	?tbl(pc,d0.w),a2
	jmp	(a2)
?tbl:
	dc.l	setover_scenario,	setover_battle
	dc.l	setover_endless,	setover_endless
	dc.l	setover_demo
	
;----------------------------
;	ƒI[ƒgƒfƒ‚I—¹
;----------------------------
setover_demo:
	movea.l	table_sv(a0),a1
	bsr	kill_act1
	
	clr.b	drvcmf
	clr.b	drvstp
	rts
	
;-------------------------------------------
;	ƒVƒiƒŠƒIƒ‚[ƒhI—¹’¼Œã‚Ìˆ—
;-------------------------------------------
setover_scenario:
	move.w	#$ffff,overflg+0
	clr.w	pauseflg0
	
	move.b	player(a0),d0
	eori.b	#00000001b,d0
	move.b	d0,drvcmf		; Ÿ”s‚ğflag ‚É”½‰f‚³‚¹‚é
	move.b	d0,continue_flg
	
	clr.w	d0
	move.b	player(a0),d0
	lsl.b	#1,d0
	ori.b	#00000001b,d0
	move.w	d0,facereq
	
	clr.l	scoresv+0
	clr.w	scoresv+4
	tst.b	player(a0)
	bne	setover_scenario1
	
;-------------------------------
;	ƒvƒŒ[ƒ„[‚Ì”s–k
;-------------------------------
setover_scenario0:
	if	0				; rank ‰º‚°‚È‚¢
	cmpi.b	#final_stage-4,stage
	bcc	?nt
	move.b	dipsw_rank0,d0
	sub.b	dipsw_rank,d0
	cmpi.b	#3*2,d0
	bcc	?nt
	addq.b	#2,dipsw_rank0
	endif
?nt:
	movea.l	table_sv(a0),a1
	bsr	kill_act1
	
	;move.b	#vc_batan,d0
	;jsr	voiceout
	bsr	robo_win	

	move.b	#_kuzusu,d0
	jmp	sout
	
;----------------------------------
;	“GƒLƒƒƒ‰ƒNƒ^‚Ì”s–k
;----------------------------------
;------------------------------------------------score ‚ÌŒp³‚È‚Ç
setover_scenario1:


	jsr	rank0_init
	moveq	#0,d0
	move.w	gametime,d0		; d0.w <- game time(sec.)

	if	europe_sw
	mulu	#6,d0
	divu	#5,d0			; * 6 / 5	
	endif

	cmpi.w	#1000,d0
	bcs	?nt
	move.w	#999,d0
?nt:
	move.w	d0,puyonum(a0)		; puyonum(a0) <- game time
	bsr	get_stage_bonus		; d0.l <- bonus
	move.w	d0,point(a0)		; point(a0).w <- bonus
	
	movea.l	table_sv(a0),a1
	move.l	score(a1),score(a0)	; monster's score <- player's score
	
	move.l	score(a1),scoresv+0
	add.l	d0,scoresv+0
	cmpi.l	#99999999+1,scoresv+0
	bcs	?nt0
	move.l	#99999999,scoresv+0
?nt0:
	move.w	puyonum(a1),scoresv+4
	cmpi.b	#final_stage,stage
	beq	?nt1
	cmpi.b	#2,stage
	beq	?nt1
?back:
	bsr	kill_act1
	bsr	win_init
	bsr	flower_init
	bsr	robo_loss		;ƒƒ{ƒgƒjƒbƒN•‰‚¯‚½‚Æ‚«‚Ì‹©‚Ñº

;	move.b	#_win,d0
;	jmp	bgmout
	jmp	set_stgclr_bgm

	
;------------------------------------------------ ranking check etc. ;
?nt1:
	movem.l	a0-a1,-(sp)
	movea.l	a1,a0
	move.l	scoresv+0,score(a0)
	move.b	gamemode,lanknum+0
	bsr	set_lanking
	movem.l	(sp)+,a0-a1
	bra	?back

;---------------------------------
;	ƒƒ{ƒgƒjƒbƒN•‰‚¯‚½‚Æ‚«‚Ì‹©‚Ñº

robo_loss:
	move.b	monster,d0	;
	cmpi.b	#12,d0
	bne.b	?nt
	lea	?act,a1
	jmp	make_act

?act
	move.w	#16,count_0(a0)
	jsr	act_next
	subq	#1,count_0(a0)
	bpl.b	?nt
	move.b	#$90,d0
	jsr	sout
	jmp	kill_act
?nt
	rts

;----------------------------------------
;	ƒƒ{ƒgƒjƒbƒNŸ‚¿Î‚¢
	public	robo_win
robo_win:
	move.b	monster,d0	;
	cmpi.b	#12,d0
	bne.b	?nt
	lea	?act,a1
	jmp	make_act

?act
	move.w	#32,count_0(a0)
	jsr	act_next
	subq	#1,count_0(a0)
	bpl.b	?nt
	move.b	#$6b,d0
	jsr	sout
	jmp	kill_act
?nt
	rts



	
;---------------------------------------
;	‘Îíƒ‚[ƒhI—¹’¼Œã‚Ìˆ—
;---------------------------------------
setover_battle:
	clr.w	d0
	move.b	player(a0),d0
	lea	overflg,a1
	move.b	#$ff,(a1,d0.w)
	clr.w	pauseflg0
	
	movea.l	table_sv(a0),a1
	bsr	kill_act1
	
	move.b	#_kuzusu,d0
	jsr	sout
	
	move.b	#3,monster	; arms
;	bsr	select_monster
	clr.w	d0
	move.b	player(a0),d0
	eori.b	#00000001b,d0
	lea	battle_cnt,a1
	addq.b	#1,(a1,d0.w)		; ***
	cmpi.b	#99+1,(a1,d0.w)
	bcs	?nt
	clr.w	(a1)
	move.b	#1,(a1,d0.w)
;	move.b	#12,monster		; ƒTƒ^ƒ“
?nt:
	bra	flower_init_battle
	
;------------------------------------------------ ƒLƒƒƒ‰ƒNƒ^‚ğŒˆ‚ß‚é ;
;select_monster:
;	lea	tbl_monster_sequence,a1
;	move.w	#15,d0
;	jsr	rnd_max
;	move.b	(a1,d0.w),monster	; ƒTƒ^ƒ“ˆÈŠO
;	rts
	
;----------------------------------------------
;	ƒGƒ“ƒhƒŒƒXƒ‚[ƒhI—¹’¼Œã‚Ìˆ—
;----------------------------------------------
setover_endless:
	clr.w	d0
	move.b	player(a0),d0
	lea	overflg,a1
	lea	pauseflg0,a2
	move.b	#$ff,(a1,d0.w)
	clr.b	(a2,d0.w)
	
	move.b	#_kuzusu,d0
	jmp	sout
	
;-------------------------------------------------
;	ƒQ[ƒ€ŠÔ‚Ì•\¦
;	input)	puyonum(a0).w <- game time
;-------------------------------------------------

put_gametime:
	nop
	nop
	nop

	move.w	#$9800,d0
	swap	d0
	move.w	puyonum(a0),d0
	jsr	vdpcoms
	
	nop
	nop


	move.b	#_window,d0
	jmp	sout
	
;-------------------------------------------
;	ƒXƒe[ƒWI—¹ƒ{[ƒiƒX‚ğ‹‚ß‚é
;	input)	puyonum(a0) <- game time
;	output)	d0.l <- bonus point
;-------------------------------------------
get_stage_bonus:
	clr.w	d0
	move.b	level_scenario,d0
	addq.b	#1,d0
	mulu	#10,d0
	addi.w	#110,d0
	sub.w	puyonum(a0),d0
	bcc	?nt
	clr.w	d0
?nt:
	mulu	d0,d0
	mulu	#3,d0
	rts
	
;-----------------------------------------------------
;	ƒXƒe[ƒWI—¹ƒ{[ƒiƒX‚ğ‰ÁZ‚·‚é
;	input)	point(a0) <- bonus point left
;		count_1(a0) <- bonus add value
;-----------------------------------------------------
add_stage_bonus:
	clr.l	d0
	move.w	point(a0),d0
	bne	?nt
	rts				; I—¹
?nt:
	cmp.w	count_1(a0),d0
	bcs	?nt0
	move.w	count_1(a0),d0
?nt0:
	sub.w	d0,point(a0)
	jsr	add_score
	
	move.b	count_0+1(a0),d0
	andi.b	#00000011b,d0
	bne	?nt1
	
	move.b	#_point,d0
	jsr	sout
?nt1:
	move.w	#$9900,d0
	swap	d0
	move.w	point(a0),d0
	jmp	vdpcoms

	

;------------------------------------------
;	PASS WORD PRINT
;------------------------------------------
get_password:
	moveq	#0,d0
	move.w	#$9e00,d0
	swap	d0
	jsr	vdpcoms
	moveq	#_bell_pass,d0
	jmp	sout

;--------------------------------------------
;	ƒVƒiƒŠƒIƒ‚[ƒh‚ÌƒQ[ƒ€ƒI[ƒo[
;--------------------------------------------
over_scenario:
	tst.b	player(a0)
	beq	over_scenario0
	
;------------------------------------------------ player win ;
	move.b	#0,player(a0)
	
	move.w	#96,d0
	jsr	act_for
	jsr	act_next_cancel
	bsr	put_gametime
	
	move.w	#32,d0
	jsr	act_for
	jsr	act_next
	
	tst.w	point(a0)
	beq	?no_bonus
	
;----------------------------------------------- bonus ‰ÁZ
	move.w	#$9900,d0
	swap	d0
	move.w	point(a0),d0
	jsr	vdpcoms
	move.b	#_bonus,d0
	jsr	sout
	
	move.w	point(a0),d0
	lsr.w	#7,d0
	bne	?nt
	move.w	#1,d0
?nt:
	move.w	d0,count_1(a0)
	move.w	#64*2,count_0(a0)
	move.w	#60*1,d0
	jsr	act_for
	jsr	act_next
	
	bsr	get_keydat
	andi.b	#11110000b,d0
	bne	?nt0
	subq.w	#1,count_0(a0)
	beq	?nt0
	
	cmpi.w	#64*30,count_0(a0)
	bcs	add_stage_bonus
	rts
?nt0:
	clr.l	d0
	move.w	point(a0),d0
	jsr	add_score
	move.l	#$9900*$10000,d0
	jsr	vdpcoms
	bra	nt_over_scenario
	
;------------------------------------------------ bonus ‚È‚µ
?no_bonus:
	move.l	#($8000+05)*$10000,d0
	jsr	vdpcoms
	move.b	#$5e,d0
	jsr	sout
	
	move.w	#64*1,d0
	jsr	act_for
	jsr	act_next_cancel
	;bra	nt_over_scenario
	
;------------------------------------------------ ;
nt_over_scenario:
;------------------------------------------------ Print PassWord
	public	allclrpos
allclrpos:

	move.b	stage,d0
	cmpi.b	#final_stage,d0
	beq.b	?all_msg

	bsr	get_password
	bra.b	?n_o_sc00
?all_msg
	move.l	#($8000+22)*$10000,d0		;all clear msg.
	jsr	vdpcoms
	moveq	#_bell_allclr,d0
	jsr	sout

	move.w	#02*60,d0
	jsr	act_for
	jsr	act_next
	clr.b	chrstatus+1(a0)
	bsr	act_next		; kill win act
	
	clr.b	drvstp
	bra	kill_act
;----------------------------------------
?n_o_sc00
	jsr	act_next

	move.w	#10,count_act(a0)
	jsr	act_next_cancel

	clr.b	chrstatus+1(a0)
	bsr	act_next		; kill win act
	
	clr.b	drvstp
	bra	kill_act
	
	
;------------------------------------------------ player lose ;
over_scenario0:
	move.b	#00000001b,chrstatus+1(a0)
	bsr	overfont_init
	
	move.w	#64*2,d0
	jsr	act_for
	jsr	act_next_cancel
	
	move.b	gamemode,lanknum+0
	bsr	set_lanking
	bcc	?nt
	bsr	input1_init		; name entry act init
?nt:
	bsr	act_next
	
	btst	#1,chrstatus+1(a0)
	beq	?nt0
	rts
?nt0:
	bsr	value_init		; delete name entry
	di
	bsr	put_puyo
	ei
	clr.b	chrstatus+1(a0)
	bsr	act_next		; kill win act
	
	clr.b	drvstp
	bra	kill_act

;------------------------------------------------
;	‘Îíƒ‚[ƒh‚ÌƒQ[ƒ€ƒI[ƒo[‚ÌƒJ[ƒoƒ“ƒNƒ‹
;------------------------------------------------

kar_init:
	lea	?act,a1
	jsr	make_sact
	bcs	?nt
	
	move.l	a0,table_sv(a1)
	move.b	#25,chrnum(a1)
	move.b	#10000000b,chrstatus(a1)
	move.w	#128+8*20,px_h(a1)
	move.w	#128+8*17,py_h(a1)
	move.l	#ptbl_kar,table_pc(a1)
?nt:
	rts
?act:
	jsr	pat_set
	rts
	
ptbl_kar:
	dc.w	14+12*$100
	dc.w	53+10*$100
	dc.w	15+12*$100
	dc.w	54+10*$100
	dc.w	$ff00
	dc.l	ptbl_kar
	
;----------------------------------------
;	‘Îíƒ‚[ƒh‚ÌƒQ[ƒ€ƒI[ƒo[
;----------------------------------------
over_battle:
	move.w	actid(a0),d0
	move.b	player(a0),d1
	push	d0-d1/a0
	jsr	act_init
	pop	d0-d1/a0
	move.w	d0,actid(a0)
	move.b	d1,player(a0)
	bsr	act_next
	
	move.w	#23,d0
	jsr	vdpcom			; ˜g‚Ì‰Šú‰»
	bsr	act_next
	
;	lea	tbl_palette,a2
;	adda.l	#32*4,a2
;	move.b	#0,d0
;	jsr	restore
	bsr	act_next
	
;	bsr	face_over_init
	move.w	#4,d0
	bsr	act_for
	bsr	act_next
	
	move.w	#2,facereq
	move.b	#00001110b,chrstatus+1(a0)
	bsr	yatta_init
	jsr	put_battlecnt
	bsr	act_next
	bsr	kar_init
	
;	bsr	aruru_init
;	bsr	act_next
	
;	bsr	monster_init
;	bsr	act_next
	
;------------------------------------------------ ;
	clr.w	d0
	move.b	player(a0),d0
	lea	battle_credit,a1
	subq.b	#1,(a1,d0.w)
	bne	over_battle1		; 3‰ñí
	
	bsr	set_battle_credit
	ori.b	#00000001b,chrstatus+1(a0)
	bsr	overfont_init
	
	move.w	#64*2,d0
	bsr	act_for
	bsr	act_next_cancel
	
	move.w	#64*10,count_1(a0)
	andi.b	#11110111b,chrstatus+1(a0)
	move.w	#128,d4
	move.w	#ptn_a+128*25+2*17,d5
	move.w	#10100101b*$100,d6
	jsr	put_wait_init
	bsr	act_next
	
	jsr	fukidashi_init
	bsr	act_next
	
	bsr	get_keydat
	btst	#_start,d0
	beq	?nt
	jsr	check_credit
	bcs	?nt
	bra	nt_over_battle		; continue
?nt:
	tst.w	count_1(a0)
	beq	nt_over_battle0		; no continue
	
;--------------------------------------------------- count Œp‘±
over_battle0:
	subq.w	#1,count_1(a0)
	andi.b	#01110000b,d0
	beq	?nt
	andi.b	#11000000b,count_1+1(a0)
?nt:
	bsr	clear_field
	move.w	#$8000+8,d0
	jsr	check_credit
	bcs	?nt0
	move.w	#$8000+9,d0
?nt0:
	swap	d0
	move.w	#$0f00,d0
	move.b	player(a0),d0
	jmp	vdpcoms
	
;------------------------------------------------ no continue ;
nt_over_battle0:
	bsr	clear_field
	andi.b	#11111101b,chrstatus+1(a0)
	move.w	#3,facereq
	bsr	act_next
	
	;move.b	#vc_ara,d0
	;jsr	voiceout
	
	move.w	#64*2,d0
	bsr	act_for
	bsr	act_next_cancel
	
	clr.b	drvstp
	move.b	#$ff,drvcmf
	bra	kill_act
	
;------------------------------------------------ continue ;
nt_over_battle:
	move.b	#_piro,d0
	jsr	sout
	clr.b	drvstp
	clr.b	drvcmf
	bra	kill_act
	
;------------------------------------------------ 3‰ñí ;
over_battle1:
	move.w	#64*4,d0
	bsr	act_for
	bsr	act_next_cancel
	
	clr.b	drvstp
	clr.b	drvcmf
	bra	kill_act
	
;------------------------------------------------
;	ƒGƒ“ƒhƒŒƒXƒ‚[ƒh‚ÌƒQ[ƒ€ƒI[ƒo[
;------------------------------------------------
over_endless:
	move.b	#00000001b,chrstatus+1(a0)
	bsr	overfont_init
	
	move.w	#64*3,d0
	jsr	act_for
	jsr	act_next
	
	move.b	#1,lanknum+0
	bsr	set_lanking
	bcc	?nt
	bsr	input1_init			; name entry act init
?nt:
	bsr	act_next
	
	btst	#1,chrstatus+1(a0)
	beq	?nt0
	rts
?nt0:
	bsr	value_init		; delete name entry
	di
	bsr	put_puyo
	ei
	;move.b	#7,d0
	
;------------------------------------------------ wait start buttom ;
over_endless0:
	;move.b	d0,rensacnt(a0)
	move.w	#64*7,count_0(a0)
	bsr	act_next
	
	move.b	gameflg,d0
	eori.b	#00000011b,d0
	beq	nt_over_endless0	; no continue
	
	bsr	get_keydat
	btst	#_start,d0
	beq	over_endless1
	jsr	check_credit
	bcs	over_endless1
	bra	nt_over_endless		; continue
	
;------------------------------------------------ count Œp‘±
over_endless1:
	subq.w	#1,count_0(a0)
	bcc	?nt
	
	move.w	#0,count_0(a0)
	move.b	player(a0),d0
	addq.b	#1,d0			; d0.b <- 00000001b or 00000010b
	or.b	d0,gameflg
?nt:
	bsr	clear_field
	move.w	#$8000+23,d0
	jsr	check_credit
	bcc	?nt0
	move.b	#7,d0
?nt0:
	swap	d0
	move.w	#$0f00,d0
	move.b	player(a0),d0
	jmp	vdpcoms
	
;------------------------------------------------ try again ;
nt_over_endless:
	move.b	player(a0),d0
	addq.b	#1,d0			; d0.b <- 00000001b or 00000010b
	not.b	d0
	and.b	d0,gameflg
	
	move.b	#_piro,d0
	jsr	sout
	
	bclr	#0,chrstatus+1(a0)
	bsr	act_next
	
	move.w	#$8400,d0
	move.b	player(a0),d0
	swap	d0
	move.b	#5,d0
	jsr	vdpcoms
	bsr	score_init
	
	bsr	value_init
	di
	bsr	put_puyo		; delete "push start"
	ei
	bra	lp_retry
	
;------------------------------------------------ no continue ;
nt_over_endless0:
	clr.b	drvstp
	bclr	#0,chrstatus+1(a0)
	bsr	act_next
	bra	kill_act
	
;------------------------------
;	ƒXƒRƒA‚ÌÄİ’è
;------------------------------
score_init:
	clr.b	level_l(a0)
	clr.b	level_h(a0)
	clr.l	score(a0)
	clr.l	scorecnt(a0)
	clr.w	puyonum(a0)
	clr.w	puyocnt(a0)
	
	movea.l	table_pc(a0),a1
	move.w	#$ffff,nextptr(a1)
	clr.w	nextcnt(a1)
	clr.b	nextflg(a1)
	
	move.w	#4,d2
lp_score_init:
	bsr	get_next0
	move.b	d0,nextclr0+0(a1,d2.w)
	move.b	d1,nextclr0+1(a1,d2.w)
	subq.w	#2,d2
	bcc	lp_score_init
	rts
	
;-----------------------------------------
;	ˆê”Ôã‚Ì‚Õ‚æ‚ÌF‚ğ‹‚ß‚é
;-----------------------------------------
get_overclr:
	movem.l	d0-d2,-(sp)
	move.w	#12-1,d0
	clr.w	d1
	clr.b	d2
?lp:
	move.b	(a2,d1.w),d2
	beq	?nt
	andi.b	#01110000b,d2
	cmpi.b	#01100000b,d2
	bne	?nt0
?nt:
	addi.w	#12,d1
	dbra	d0,?lp
	
	move.w	#5,d0
	jsr	rnd_max
	move.b	?tbl(pc,d0.w),d2
?nt0:
	lsr.b	#4,d2
	move.b	d2,chrnum(a1)
	movem.l	(sp)+,d0-d2
	rts
?tbl:
	dc.b	0*16,	1*16,	3*16,	4*16,	5*16,	2*16
	
;-------------------------------------------------
;	‚f‚`‚l‚d‚n‚u‚d‚qƒtƒHƒ“ƒg‚Ì‰Šú‰»
;-------------------------------------------------
overfont_init:
	lea	overfont,a1
	bsr	make_sact
	bcs	?nt
	
	move.l	a0,table_sv(a1)
	move.b	player(a0),player(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	#41,chrnum(a1)
	bsr	get_blockloc
	addi.w	#16*3,d0
	move.w	d0,px_h(a1)
	addi.w	#16*4,d1
;	cmpi.b	#1,gamemode	; battle ?
;	bne.s	?nt0
;	addi.w	#8*5,d1		; ‚TƒZƒ‹‰º
;?nt0:
	move.w	d1,scy(a1)
	move.w	#128+8*29,py_h(a1)
	move.l	#ptbl_overfont,table_pc(a1)
?nt:
	rts
	
;------------------------------------------------
;	‚f‚`‚l‚d‚n‚u‚d‚qƒtƒHƒ“ƒg‚Ì‚`‚b‚s
;------------------------------------------------
overfont:
	movem.l	table_sv(a0),a1
	btst	#0,chrstatus+1(a1)
	beq	kill_act
	
	bsr	pat_set
	move.w	scy(a0),d0
	cmp.w	py_h(a0),d0
	bcs	?nt
	rts
?nt:
	subq.w	#1,py_h(a0)
	rts
	
ptbl_overfont:
	dc.w	0+64*$100
	dc.w	1+01*$100
	dc.w	2+02*$100
	dc.w	1+01*$100
	
	dc.w	0+32*$100
	dc.w	1+01*$100
	dc.w	2+02*$100
	dc.w	1+01*$100
	dc.w	0+00*$100
	dc.w	1+01*$100
	dc.w	2+02*$100
	dc.w	1+01*$100
	
	dc.w	0+16*$100
	dc.w	1+01*$100
	dc.w	2+02*$100
	dc.w	1+01*$100
	
	dc.w	0+96*$100
	dc.w	1+01*$100
	dc.w	2+02*$100
	dc.w	1+01*$100
	dc.w	0+00*$100
	dc.w	1+01*$100
	dc.w	2+02*$100
	dc.w	1+01*$100
	
	dc.w	$ff00
	dc.l	ptbl_overfont
	
;----------------------------
;	°‚ğ•ö‚·‚`‚b‚s
;----------------------------
	.global	kuzusu
kuzusu:
	bsr	pat_set
	bcs	nt_kuzusu
	
	move.b	typenum(a0),d0
	cmp.b	chrnum(a0),d0
	bne	?nt
	rts
?nt:
	move.b	d0,chrnum(a0)
	movea.l	table_sv(a0),a1
	
	swap	d0
	move.w	#$8400,d0
	move.b	player(a1),d0
	swap	d0
	jmp	vdpcoms
	
nt_kuzusu:
	movea.l	table_sv(a0),a1
	subi.w	#1,count_0(a1)
	bra	kill_act
	
ptbl_kuzusu:
	dc.w	0+6*$100
	dc.w	1+5*$100
	dc.w	2+4*$100
	dc.w	3+3*$100
	dc.w	4+2*$100
	dc.w	$fe00
	
;----------------------------------------
;	ƒXƒNƒ[ƒ‹‚µ‚Ä—‚¿‚é‚`‚b‚s
;----------------------------------------
over:
	bsr	act_next
	
	move.l	py_h(a0),d0
	add.l	dy_h(a0),d0
	move.l	d0,py_h(a0)
	swap	d0
	cmpi.w	#16*13,d0
	bcc	nt_over
	
	bsr	chrmove
	move.w	py_h(a0),d0
	lea	line_v,a2
	move.w	table_pc(a0),d1
	neg.w	d0
	move.w	d0,(a2,d1.w)
	rts
nt_over:
	bsr	check_ghost
	bcc	?nt
	bsr	ghost_init
?nt:
	movea.l	table_sv(a0),a1
	subi.w	#1,count_0(a1)
	bra	kill_act
	
;----------------------------------------------------
;	—H—ì‚Õ‚æ‚`‚b‚s‚ğ”­¶‚³‚¹‚é‚©ƒ`ƒFƒbƒN
;	output)	cy <- 0 : ”­¶‚³‚¹‚È‚¢
;		   <- 1 : ”­¶‚³‚¹‚é
;----------------------------------------------------
check_ghost:
	movea.l	table_sv(a0),a1
	clr.w	d0
	move.b	gamemode,d0
	lsl.b	#1,d0
	or.b	player(a1),d0
	move.b	?tbl(pc,d0.w),d1
	subq.b	#1,d1			; 0 : ”­¶‚³‚¹‚é
	rts
	
?tbl:
	dc.b	0,	$ff		; scenario mode
	dc.b	$ff,	$ff		; battle mode
	dc.b	0,	0		; endless mode
	dc.b	0,	0		; mission mode
	dc.b	0,	0		; auto demo and explain mode
	
;------------------------------------
;	‚Õ‚æ‚Ì—H—ì‚`‚b‚s‰Šú‰»
;------------------------------------
ghost_init:
	btst	#1,gamemode
	beq	?nt
	;rts
?nt:
	move.w	#4-1,d0
	
lp_ghost_init:
	lea	ghost,a1
	bsr	make_act
	bcc	?nt
	rts
?nt:
	move.w	#$ffff,scy(a1)
	move.w	sdx(a0),sdy(a1)
	move.w	#-3,dy_h(a1)
	
	move.b	chrnum(a0),chrnum(a1)
	move.w	#128+8*28-1,py_h(a1)
	move.b	tbl_ghost_init(pc,d0.w),typenum(a1)
	move.w	px_h(a0),scx(a1)
	move.b	px_h+1(a0),angle(a1)
	move.w	d0,d1
	lsl.w	#2,d1
	addi.w	#1,d1
	move.w	d1,count_0(a1)
	dbra	d0,lp_ghost_init
	
	movea.l	a1,a2
	lea	ghost0,a1
	bsr	make_act
	bcc	?nt0
	rts
?nt0:
	move.b	#$ff,chrstatus+1(a2)
	move.l	a2,table_sv(a1)
	move.b	#10000000b,chrstatus(a1)
	move.b	#6,chrnum(a1)
	move.b	#17,typenum(a1)
	move.l	#ptbl_ghost,table_pc(a1)
	rts
	
tbl_ghost_init:
	dc.b	8,	4,	5,	6
	
ghost:
	subq.w	#1,count_0(a0)
	beq	?nt
	rts
?nt:
	move.b	#10000101b,chrstatus(a0)
	bsr	act_next
	
	bsr	chrmove
	bcs	nt_ghost
	
	move.b	angle(a0),d0
	move.w	#16*$100,d1
	jsr	sin
	swap	d2
	add.w	scx(a0),d2
	move.w	d2,px_h(a0)
	addq.b	#5,angle(a0)
	rts
	
nt_ghost:
	clr.b	chrstatus+1(a0)
	bsr	act_next
	bra	kill_act
	
ghost0:
	movea.l	table_sv(a0),a1
	tst.b	chrstatus+1(a1)
	beq	kill_act
	
	bsr	pat_set
	move.w	px_h(a1),px_h(a0)
	move.w	py_h(a1),py_h(a0)
	rts
	
ptbl_ghost:
	dc.w	17+03*$100
	dc.w	18+01*$100
	dc.w	19+02*$100
	dc.w	18+01*$100
	dc.w	$ff00
	dc.l	ptbl_ghost
	
;-------------------------------------------------------------------- ;
