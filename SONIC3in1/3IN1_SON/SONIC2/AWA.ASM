;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	awa,awapat,awapat2
	xref	frameout,patchg,speedset2,random,plairset,dualmodesub
	xref	actionsub,soundset,sinset,actwkchk,awasintbl

awacoliflag	equ	$2e
xposi_m		equ	$30
awacounter	equ	$32
awacounter2	equ	$34
awaflag		equ	$36
awatimer	equ	$38
awatimer_m	equ	$3a
awatbladr	equ	$3c

jumpflag	equ	$3c		;1: jumpflag
falltimer	equ	$2e		;2: fall timer

plawacounter	equ	$32

playerflag	equ	$2a		;1: playerflag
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
	move.w	#$855b,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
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
	move.b	#1,awacoliflag(a0)
awamove2:
	move.w	waterposi,d0
	cmp.w	yposi(a0),d0
	bcs.b	?jump
?jump0:
	move.b	#word*3,r_no0(a0)
	addq.b	#3,mstno(a0)
	bra.w	awamove3
?jump:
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
	cmpi.b	#word*3,r_no0(a0)
	beq.b	awamove3
?end:
	jsr	speedset2	;@@@	bsr.w	speedset2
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
frameout_:			;@@@
	jmp	frameout	;@@@	bra.w	frameout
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
	move.b	actno(a0),actno(a1)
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
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
	move.w	waterposi,d0
	cmp.w	yposi(a0),d0
	bcs.w	actionsub_	;@@@	bcs.w	actionsub
	rts
actionsub_:			;@@@
	jmp	actionsub	;@@@
awatbl:
	dc.b	0,1,0,0,0,0,1,0
	dc.b	0,0,0,1,0,1,0,0,1,0
;;;	even
;------------------------------------------------------------------------------
awacoli:
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
*	bsr.b	?sub
?sub:
	tst.b	playerflag(a1)
	bmi.w	?jump
	move.w	xposi(a1),d0
	move.w	xposi(a0),d1
	subi.w	#$10,d1
	cmp.w	d0,d1
	bcc.w	?jump
	addi.w	#$20,d1
	cmp.w	d0,d1
	bcs.w	?jump
	move.w	yposi(a1),d0
	move.w	yposi(a0),d1
	cmp.w	d0,d1
	bcc.w	?jump
	addi.w	#$10,d1
	cmp.w	d0,d1
	bcs.w	?jump

	bsr.w	plairset
	move.w	#$ad,d0
	jsr	soundset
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
	cmpi.b	#play00_act,(a1)
	bne.b	?jump2
	bclr.b	#cd_ball,cddat(a1)
	move.b	#19,sprvs(a1)
	move.b	#09,sprhs(a1)
	subq.w	#19-14,yposi(a1)
	bra.b	?jump0
?jump2:
	move.b	#15,sprvs(a1)
	move.b	#09,sprhs(a1)
	subq.w	#15-14,yposi(a1)
?jump0:
	cmpi.b	#word*3,r_no0(a0)
	beq.b	?jump
	move.b	#word*3,r_no0(a0)
	addq.b	#3,mstno(a0)
?jump:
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
	dc.b	06,07,-4
awachg6:
	dc.b	16-1	;timer
	dc.b	14,15,-1
;;;	even
;------------------------------------------------------------------------------
awapat:
	dc.w	awasp00-awapat
	dc.w	awasp01-awapat
	dc.w	awasp02-awapat
	dc.w	awasp03-awapat
	dc.w	awasp04-awapat
	dc.w	awasp05-awapat
	dc.w	awasp06-awapat
	dc.w	awasp07-awapat
	dc.w	awasp08-awapat
	dc.w	awasp09-awapat
	dc.w	awasp10-awapat
	dc.w	awasp11-awapat
	dc.w	awasp12-awapat
	dc.w	awasp13-awapat
	dc.w	awasp14-awapat
	dc.w	awasp15-awapat
	dc.w	awasp16-awapat
awapat2:
	dc.w	awasp00-awapat2
	dc.w	awasp01-awapat2
	dc.w	awasp02-awapat2
	dc.w	awasp03-awapat2
	dc.w	awasp04-awapat2
	dc.w	awasp05-awapat2
	dc.w	awasp06-awapat2
	dc.w	awasp07-awapat2
	dc.w	awasp082-awapat2
	dc.w	awasp092-awapat2
	dc.w	awasp102-awapat2
	dc.w	awasp112-awapat2
	dc.w	awasp122-awapat2
	dc.w	awasp132-awapat2
	dc.w	awasp14-awapat2
	dc.w	awasp15-awapat2
	dc.w	awasp16-awapat2
;
;	Map table
;
awasp00:
; A1               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0000+$8d,$fc

awasp01:
awasp02:
; A3               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0001+$8d,$fc

awasp03:
; A4               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0002+$8d,$f8

awasp04:
; A5               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0006+$8d,$f8

awasp05:
; A6               Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$001c,$f4

awasp06:
; AWA1             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0008,$f0

awasp07:
; AWA2             Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0018,$f0
	spno	$f0,$05,$0818,$00
	spno	$00,$05,$1018,$f0
	spno	$00,$05,$1818,$00

awasp08:
awasp09:
awasp10:
awasp11:
awasp12:
awasp13:
; 0                Hsize 016 Vsize 024
; 1                Hsize 016 Vsize 024
; 2                Hsize 016 Vsize 024
; 3                Hsize 016 Vsize 024
; 4                Hsize 016 Vsize 024
; 5                Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$1f41,$f8

awasp14:
; KIHO1            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

awasp15:
; KIHO2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

awasp16:
	dc.b	00,$00

awasp082:
awasp092:
awasp102:
awasp112:
awasp122:
awasp132:
; 0                Hsize 016 Vsize 024
; 1                Hsize 016 Vsize 024
; 2                Hsize 016 Vsize 024
; 3                Hsize 016 Vsize 024
; 4                Hsize 016 Vsize 024
; 5                Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$1f31,$f8

;------------------------------------------------------------------------------
	ifnz	0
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

awasp0:
; A01              Ｈサイズ 008 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$00,$0000,$fc

awasp1:
; A02              Ｈサイズ 008 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$00,$0001,$fc

awasp2:
; A03              Ｈサイズ 008 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$00,$0002,$fc

awasp3:
; A04              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$0003,$f8

awasp4:
; A05              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$0007,$f8

awasp5:
; A06              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$0a,$000b,$f4

awasp6:
; A07              Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$01

	spno	$f0,$0f,$0014,$f0

awasp7:
; A08              Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$04

	spno	$f0,$05,$0024,$f0
	spno	$f0,$05,$0824,$00
	spno	$00,$05,$1024,$f0
	spno	$00,$05,$1824,$00

awasp8:
; A09              Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$04

	spno	$f0,$05,$0028,$f0
	spno	$f0,$05,$0828,$00
	spno	$00,$05,$1028,$f0
	spno	$00,$05,$1828,$00

awasp9:
; N01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$002c,$f8

awasp10:
; N02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$0032,$f8

awasp11:
; N03              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$0038,$f8

awasp12:
; N04              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$003e,$f8

awasp13:
; N05              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$2044,$f8

awasp14:
; N06              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$204a,$f8

awasp15:
; N07              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$2050,$f8

awasp16:
; N08              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$2056,$f8

awasp17:
; N09              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$205c,$f8

awasp18:
; N10              Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$2062,$f8

awasp19:
; KIHOU1           Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$0068,$f8

awasp20:
; KIHOU2           Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$006c,$f8

awasp21:
; KIHOU3           Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$0070,$f8

awasp22:
	dc.b	00,$00
	endif

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
