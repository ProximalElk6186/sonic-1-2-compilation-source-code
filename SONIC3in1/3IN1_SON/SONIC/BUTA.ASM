	list off
	include	equ.lib
	include macro.lib
	list on

	.public	buta,bbomb,bakuha,yarare,butapat,yarare2
	.extern	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	.extern	actwkchk,emycol_d,soundset,random,frameoutchk

buta_time	equ	$30
buta_flag	equ	$32

bbomb_time	equ	$30

emytensuu	equ	$3e

*	globals	on
;------------------------------------------------------------------------------
buta:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	buta_move_tbl(pc,d0.w),d1
	jmp	buta_move_tbl(pc,d1.w)
buta_move_tbl:
	dc.w	butainit-buta_move_tbl
	dc.w	butamove-buta_move_tbl
butainit:
	move.b	#19,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.l	#butapat,patbase(a0)
	move.w	#$2302,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#5,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no0(a0)
?end:
	rts
butamove:
	lea	butachg,a1
	bsr.w	patchg
	cmpi.b	#1,patno(a0)
	bne.b	?jump
	tst.b	buta_flag(a0)
	beq.b	?butasub
	bra.b	?end
?jump:
	clr.b	buta_flag(a0)
?end:
	bra.w	frameoutchk

?butasub:
	move.b	#1,buta_flag(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#bbomb_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	#-$100,xspeed(a1)
	move.w	#$000,yspeed(a1)
	moveq	#-4,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump2
	neg.w	d0
	neg.w	xspeed(a1)
?jump2:
	add.w	d0,xposi(a1)
	addi.w	#$0c,yposi(a1)
	move.b	userflag(a0),userflag(a1)
?worknai:
	bra.b	?end

;------------------------------------------------------------------------------
bbomb:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bbomb_move_tbl(pc,d0.w),d1
	jmp	bbomb_move_tbl(pc,d1.w)
bbomb_move_tbl:
	dc.w	bbombinit-bbomb_move_tbl
	dc.w	bbombmove-bbomb_move_tbl
bbombinit:
	addq.b	#word,r_no0(a0)
	move.b	#7,sprvs(a0)
	move.l	#butapat,patbase(a0)
	move.w	#$2302,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$87,colino(a0)
	move.b	#$10/2,sprhsize(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	mulu	#60,d0
	move.w	d0,bbomb_time(a0)
*	move.w	#60*8,bbomb_time(a0)
	move.b	#4,patno(a0)
bbombmove:
	jsr	speedset
	tst.w	yspeed(a0)
	bmi.b	?jump1
	jsr	emycol_d
	tst.w	d1
	bpl.b	?jump1
	add.w	d1,yposi(a0)
	move.w	#-$300,yspeed(a0)
	tst.b	d3
	beq.b	?jump1
	bmi.b	?jump
	tst.w	xspeed(a0)
	bpl.b	?jump1
	neg.w	xspeed(a0)
	bra.b	?jump1
?jump:
	tst.w	xspeed(a0)
	bmi.b	?jump1
	neg.w	xspeed(a0)
?jump1:
	subq.w	#1,bbomb_time(a0)
	bpl.b	?jump2
	move.b	#bakuha_act,actno(a0)
*	move.b	#$00,r_no0(a0)
*	bra.w	bakuha
	move.b	#yarare2_act,actno(a0)
	move.b	#0,r_no0(a0)
	bra.w	yarare2
?jump2:
	subq.b	#1,pattim(a0)
	bpl.b	?jump3
	move.b	#6-1,pattim(a0)
	bchg.b	#0,patno(a0)
?jump3:
	bsr.w	actionsub
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	bcs.w	frameout
	rts
;------------------------------------------------------------------------------
bakuha:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bakuha_move_tbl(pc,d0.w),d1
	jmp	bakuha_move_tbl(pc,d1.w)
bakuha_move_tbl:
	dc.w	bakuhainit-bakuha_move_tbl
	dc.w	bakuhamove-bakuha_move_tbl
bakuhainit:
	addq.b	#word,r_no0(a0)
	move.l	#bakuhapat,patbase(a0)
	move.w	#$041c,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#0,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	#10-1,pattim(a0)
	move.b	#0,patno(a0)
	move.w	#$a5,d0
	jsr	soundset
bakuhamove:
	subq.b	#1,pattim(a0)
	bpl.b	?jump
	move.b	#10-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#4,patno(a0)
	beq.w	frameout
?jump:
	bra.w	actionsub
;------------------------------------------------------------------------------
yarare:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yarare_move_tbl(pc,d0.w),d1
	jmp	yarare_move_tbl(pc,d1.w)
yarare_move_tbl:
	dc.w	yarareinit-yarare_move_tbl
	dc.w	yarareinit2-yarare_move_tbl
	dc.w	yararemove-yarare_move_tbl
yarareinit:
	addq.b	#word,r_no0(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#usagi_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	emytensuu(a0),emytensuu(a1)
?worknai:
yarareinit2:
	addq.b	#word,r_no0(a0)
	move.l	#yararepat,patbase(a0)
	move.w	#$05a0,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#0,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	#8-1,pattim(a0)
	move.b	#0,patno(a0)
	move.w	#$c1,d0		*	af,d0
	jsr	soundset
yararemove:
	subq.b	#1,pattim(a0)
	bpl.b	?jump
	move.b	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#5,patno(a0)
	beq.w	frameout
?jump:
	bra.w	actionsub
;------------------------------------------------------------------------------
yarare2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yarare2_move_tbl(pc,d0.w),d1
	jmp	yarare2_move_tbl(pc,d1.w)
yarare2_move_tbl:
	dc.w	yarare2init-yarare2_move_tbl
	dc.w	yararemove-yarare2_move_tbl
yarare2init:
	addq.b	#word,r_no0(a0)
	move.l	#yarare2pat,patbase(a0)
	move.w	#$05a0,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#0,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	#8-1,pattim(a0)
	move.b	#0,patno(a0)
	move.w	#$c4,d0
	jmp	soundset
;------------------------------------------------------------------------------
butachg:
	dc.w	butachg0-butachg
butachg0:
	dc.b	10-1	;timer
	dc.b	00,00,02,02,03,02,00,00,02,02,03,02
	dc.b	00,00,02,02,03,02,00,00,01,-1
;------------------------------------------------------------------------------
*	lea	bakuhachg,a1
*	bsr.w	patchg
*bakuhachg:
*	dc.w	bakuhachg0-bakuhachg
*bakuhachg0:
*	dc.b	10	;timer
*	dc.b	00,01,02,03,-1
;------------------------------------------------------------------------------
butapat:
	dc.w	butasp0-butapat
	dc.w	butasp1-butapat
	dc.w	butasp2-butapat
	dc.w	butasp3-butapat
	dc.w	butasp4-butapat
	dc.w	butasp5-butapat

butasp0	equ	$
; BU01             Ｈサイズ 024 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec+3,$09,$00,$00,$f4
	dc.b	$fc+3,$0a,$00,$06,$f4

butasp1	equ	$
; BU02             Ｈサイズ 024 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec+3,$09,$00,$00,$f4
	dc.b	$fc+3,$0a,$00,$0f,$f4

butasp2	equ	$
; BU03             Ｈサイズ 024 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0+4,$09,$00,$00,$f4
	dc.b	$00+4,$09,$00,$18,$f4

butasp3	equ	$
; BU04             Ｈサイズ 024 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec-8,$09,$00,$00,$f4
	dc.b	$fc-8,$0a,$00,$1e,$f4

butasp4	equ	$
; B01              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$27,$f8

butasp5	equ	$
; B02              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$2b,$f8

;------------------------------------------------------------------------------
bakuhapat:
	dc.w	bakuhasp0-bakuhapat
	dc.w	bakuhasp1-bakuhapat
	dc.w	bakuhasp2-bakuhapat
	dc.w	bakuhasp3-bakuhapat

bakuhasp0	equ	$
; B01              Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$00,$f4

bakuhasp1	equ	$
; B02              Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$09,$f4

bakuhasp2	equ	$
; B03              Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$12,$f4

bakuhasp3	equ	$
; B04              Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$1b,$f4

;------------------------------------------------------------------------------
yararepat:
	dc.w	yararesp0-yararepat
	dc.w	yararesp1-yararepat
	dc.w	yararesp2-yararepat
	dc.w	yararesp3-yararepat
	dc.w	yararesp4-yararepat
yararesp0	equ	$
; B01              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$09,$00,$00,$f4

yararesp1	equ	$
; B02              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$06,$f0

yararesp2	equ	$
; B03              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$16,$f0

yararesp3	equ	$
; B04              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04

	dc.b	$ec,$0a,$00,$26,$ec
	dc.b	$ec,$05,$00,$2f,$04
	dc.b	$04,$05,$18,$2f,$ec
	dc.b	$fc,$0a,$18,$26,$fc

yararesp4	equ	$
; B05              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04

	dc.b	$ec,$0a,$00,$33,$ec
	dc.b	$ec,$05,$00,$3c,$04
	dc.b	$04,$05,$18,$3c,$ec
	dc.b	$fc,$0a,$18,$33,$fc

yarare2pat:
	dc.w	yararesp0-yarare2pat
	dc.w	yararesp6-yarare2pat
	dc.w	yararesp7-yarare2pat
	dc.w	yararesp3-yarare2pat
	dc.w	yararesp4-yarare2pat
yararesp6	equ	$
; B02              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$40,$f0

yararesp7	equ	$
; B03              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$50,$f0

;------------------------------------------------------------------------------
	end

	comment				@
*	moveq	#0,d0
*	move.b	r_no1(a0),d0
*	move.w	butamove_tbl(pc,d0.w),d1
*	jsr	butamove_tbl(pc,d1.w)
butamove_tbl:
	dc.w	buta_0-butamove_tbl
	dc.w	buta_1-butamove_tbl
buta_0:	;wait
	subq.w	#1,buta_time(a0)
	bpl.b	?jump2
	addq.b	#word,r_no1(a0)
	move.w	#16*4*4-1,buta_time(a0)
	move.w	#$040,xspeed(a0)
	move.b	#1,mstno(a0)
	bchg.b	#cd_right,cddat(a0)
	bne.b	?jump
	neg.w	xspeed(a0)
?jump:
	move.b	#0,buta_flag(a0)
	rts
?jump2:
	tst.b	buta_flag(a0)
	bne.b	?end
	cmpi.b	#2,patno(a0)
	beq.b	?atack
?end:
	rts
?atack:
	move.b	#1,buta_flag(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#bbomb_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$10,yposi(a1)
?worknai:
	rts

buta_1:	;move
	subq.w	#1,buta_time(a0)
	bmi.b	?jump
	bsr.w	speedset2
*	bsr.w	fcol
	jsr	emycol_d
*	tst.w	d1
*	bpl.b	?jump2
	add.w	d1,yposi(a0)
	rts
?jump:
	subq.b	#word,r_no1(a0)
	move.w	#60-1,buta_time(a0)
	move.w	#$000,xspeed(a0)
	move.b	#0,mstno(a0)
	tst.b	actflg(a0)
	bpl.b	?jump2
*	btst.b	#cd_right,cddat(a0)
*	bne.b	?jump2
	move.b	#2,mstno(a0)
?jump2:
	rts

butaatack:
	bsr.w	actionsub
	rts
butadie:
	bsr.w	frameout
	rts
					@
