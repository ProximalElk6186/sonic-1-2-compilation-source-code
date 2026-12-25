	list off
	include	equ.lib
	include macro.lib
	list on

	.public	awa,awapat
	.extern	frameout,patchg,speedset2,random,plairset
	.extern	actionsub,soundset,sinset,actwkchk,awasintbl

awacoliflag	equ	$2e
xposi_m		equ	$30
awacounter	equ	$32
awacounter2	equ	$34
awaflag		equ	$36
awatimer	equ	$38
awatimer_m	equ	$3a
awatbladr	equ	$3c

jumpflag	equ	$3c		;1: jumpflag
falltimer	equ	$3e		;2: fall timer

plawacounter	equ	$32

*	globals	on
;------------------------------------------------------------------------------
awa:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	awa_move_tbl(pc,d0.w),d1
	jmp	awa_move_tbl(pc,d1.w)
awa_move_tbl:
	dc.w	awainit-awa_move_tbl
	dc.w	awamove-awa_move_tbl
	dc.w	awamove2-awa_move_tbl
	dc.w	awamove3-awa_move_tbl
	dc.w	awamove4-awa_move_tbl
	dc.w	awamaster-awa_move_tbl
awainit:
	addq.b	#word,r_no0(a0)
	move.l	#awapat,patbase(a0)
	move.w	#$8348,sproffset(a0)
	move.b	#af_scra+$80,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	userflag(a0),d0
	bpl.b	?jump
	addq.b	#word*4,r_no0(a0)
	andi.w	#$7f,d0
	move.b	d0,awacounter(a0)
	move.b	d0,awacounter+1(a0)
	move.b	#6,mstno(a0)
	bra.w	awamaster
?jump:
	move.b	d0,mstno(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	#-$88,yspeed(a0)
	jsr	random
	move.b	d0,direc(a0)
awamove:
	lea	awachg,a1
	jsr	patchg
	cmpi.b	#6,patno(a0)
	bne.b	awamove2
*	move.b	#24+$c0,colino(a0)
	move.b	#1,awacoliflag(a0)
awamove2:
	move.w	waterposi,d0
	cmp.w	yposi(a0),d0
	bcs.b	?jump
?jump0:
	move.b	#word*3,r_no0(a0)
	addq.b	#3,mstno(a0)
*	clr.b	colino(a0)
	bra.w	awamove3
?jump:
*	move.b	direc(a0),d0
*	addq.b	#2,direc(a0)
*	jsr	sinset
*	asr.w	#6,d0

	move.b	direc(a0),d0
	addq.b	#1,direc(a0)
	andi.w	#$7f,d0
	lea	awasintbl,a1
	move.b	(a1,d0.w),d0
	ext.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)

	tst.b	awacoliflag(a0)
	beq.b	?end
	bsr.w	awacoli
	beq.b	?end
*	tst.b	colicnt(a0)
*	beq.b	?end
*	clr.b	colicnt(a0)
*	clr.b	colino(a0)
	bsr.w	plairset
	move.w	#$ad,d0
	jsr	soundset
	lea	playerwk,a1
*air
	clr.w	xspeed(a1)
	clr.w	yspeed(a1)
	clr.w	mspeed(a1)
	move.b	#21,mstno(a1)
	move.w	#12*3-1,falltimer(a1)
	move.b	#0,jumpflag(a1)
	bclr.b	#cd_push,cddat(a1)
	bclr.b	#cd_ballj,cddat(a1)
	btst.b	#cd_ball,cddat(a1)
	beq.w	?jump0
	bclr.b	#cd_ball,cddat(a1)
	move.b	#19,sprvs(a1)
	move.b	#09,sprhs(a1)
	subq.w	#19-14,yposi(a1)
	bra.w	?jump0
?end:
	bsr.w	speedset2
	tst.b	actflg(a0)
	bpl.b	?frameout
	jmp	actionsub
?frameout
	jmp	frameout
awamove3:
	lea	awachg,a1
	jsr	patchg
	tst.b	actflg(a0)
	bpl.b	?frameout
	jmp	actionsub
?frameout
	jmp	frameout
awamove4:
	bra.w	frameout
;------------------------------------------------------------------------------
awamaster:
	tst.w	awaflag(a0)
	bne.b	?jump
	move.w	waterposi,d0
	cmp.w	yposi(a0),d0
	bcc.w	awafoutchk
	tst.b	actflg(a0)
	bpl.w	awafoutchk
	subq.w	#1,awatimer(a0)
	bpl.w	?end
	move.w	#1,awaflag(a0)
?jump00:
	jsr	random
	move.w	d0,d1
	andi.w	#$07,d0
	cmpi.w	#6,d0
	bcc.b	?jump00
	move.b	d0,awacounter2(a0)
	andi.w	#$3*4,d1
	lea	awatbl,a1
	adda.w	d1,a1
	move.l	a1,awatbladr(a0)
	subq.b	#1,awacounter(a0)
	bpl.b	?jump0
	move.b	awacounter+1(a0),awacounter(a0)
	bset.b	#7,awaflag(a0)
?jump0:
	bra.b	?jump2
?jump:
	subq.w	#1,awatimer(a0)
	bpl.w	?end
?jump2:
	jsr	random
	andi.w	#$1f,d0
	move.w	d0,awatimer(a0)

	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#awa_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	jsr	random
	andi.w	#15,d0
	subq.w	#8,d0
	add.w	d0,xposi(a1)
	move.w	yposi(a0),yposi(a1)
	moveq	#0,d0
	move.b	awacounter2(a0),d0
	movea.l	awatbladr(a0),a2
	move.b	(a2,d0.w),userflag(a1)
	btst.b	#7,awaflag(a0)
	beq.b	?jump5
	jsr	random
	andi.w	#3,d0
	bne.b	?jump4
	bset.b	#6,awaflag(a0)
	bne.b	?jump5
	move.b	#2,userflag(a1)
?jump4:
	tst.b	awacounter2(a0)
	bne.b	?jump5
	bset.b	#6,awaflag(a0)
	bne.b	?jump5
	move.b	#2,userflag(a1)
?jump5:
?worknai:
	subq.b	#1,awacounter2(a0)
	bpl.b	?end
	jsr	random
	andi.w	#$7f,d0
	addi.w	#$80,d0
	add.w	d0,awatimer(a0)
	clr.w	awaflag(a0)
?end:
	lea	awachg,a1
	jsr	patchg
awafoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	move.w	waterposi,d0
	cmp.w	yposi(a0),d0
	bcs.w	actionsub
	rts

awatbl:
	dc.b	0,1,0,0,0,0,1,0
	dc.b	0,0,0,1,0,1,0,0,1,0

;------------------------------------------------------------------------------
awacoli:
	tst.b	playerflag
	bmi.b	?jump
	lea	playerwk,a1
	move.w	xposi(a1),d0
	move.w	xposi(a0),d1
	subi.w	#$10,d1
	cmp.w	d0,d1
	bcc.b	?jump
	addi.w	#$20,d1
	cmp.w	d0,d1
	bcs.b	?jump
	move.w	yposi(a1),d0
	move.w	yposi(a0),d1
*	subi.w	#$10,d1
	cmp.w	d0,d1
	bcc.b	?jump
*	addi.w	#$20,d1
	addi.w	#$10,d1
	cmp.w	d0,d1
	bcs.b	?jump
	moveq	#1,d0
	rts
?jump:
	moveq	#0,d0
	rts
;------------------------------------------------------------------------------
awachg:
	dc.w	awachg0-awachg,awachg1-awachg
	dc.w	awachg2-awachg,awachg3-awachg
	dc.w	awachg4-awachg,awachg5-awachg
	dc.w	awachg6-awachg
awachg0:
	dc.b	15-1	;timer
	dc.b	00,01,02,-4
awachg1:
	dc.b	15-1	;timer
	dc.b	01,02,03,04,-4
awachg2:
	dc.b	15-1	;timer
	dc.b	02,03,04,05,06,-4
awachg3:
awachg4:
	dc.b	05-1	;timer
	dc.b	-4
awachg5:
	dc.b	05-1	;timer
	dc.b	06,07,08,-4
awachg6:
	dc.b	16-1	;timer
	dc.b	19,20,21,-1
;------------------------------------------------------------------------------
awapat:
	dc.w	awasp0-awapat
	dc.w	awasp1-awapat
	dc.w	awasp2-awapat
	dc.w	awasp3-awapat
	dc.w	awasp4-awapat
	dc.w	awasp5-awapat
	dc.w	awasp6-awapat
	dc.w	awasp7-awapat
	dc.w	awasp8-awapat
	dc.w	awasp9-awapat
	dc.w	awasp10-awapat
	dc.w	awasp11-awapat
	dc.w	awasp12-awapat
	dc.w	awasp13-awapat
	dc.w	awasp14-awapat
	dc.w	awasp15-awapat
	dc.w	awasp16-awapat
	dc.w	awasp17-awapat
	dc.w	awasp18-awapat
	dc.w	awasp19-awapat
	dc.w	awasp20-awapat
	dc.w	awasp21-awapat
	dc.w	awasp22-awapat

awasp0	equ	$
; A01              Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$00,$00,$00,$fc

awasp1	equ	$
; A02              Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$00,$00,$01,$fc

awasp2	equ	$
; A03              Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$00,$00,$02,$fc

awasp3	equ	$
; A04              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$03,$f8

awasp4	equ	$
; A05              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$07,$f8

awasp5	equ	$
; A06              Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$0b,$f4

awasp6	equ	$
; A07              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$14,$f0

awasp7	equ	$
; A08              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$05,$00,$24,$f0
	dc.b	$f0,$05,$08,$24,$00
	dc.b	$00,$05,$10,$24,$f0
	dc.b	$00,$05,$18,$24,$00

awasp8	equ	$
; A09              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$05,$00,$28,$f0
	dc.b	$f0,$05,$08,$28,$00
	dc.b	$00,$05,$10,$28,$f0
	dc.b	$00,$05,$18,$28,$00

awasp9	equ	$
; N01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$2c,$f8

awasp10	equ	$
; N02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$32,$f8

awasp11	equ	$
; N03              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$38,$f8

awasp12	equ	$
; N04              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$3e,$f8

awasp13	equ	$
; N05              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$20,$44,$f8

awasp14	equ	$
; N06              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$20,$4a,$f8

awasp15	equ	$
; N07              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$20,$50,$f8

awasp16	equ	$
; N08              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$20,$56,$f8

awasp17	equ	$
; N09              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$20,$5c,$f8

awasp18	equ	$
; N10              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$20,$62,$f8

awasp19	equ	$
; KIHOU1           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$68,$f8

awasp20	equ	$
; KIHOU2           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$6c,$f8

awasp21	equ	$
; KIHOU3           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$70,$f8

awasp22	equ	$
	dc.b	$00

;------------------------------------------------------------------------------
	end

