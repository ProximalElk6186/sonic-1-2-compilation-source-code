	list off
	include	equ.lib
	include macro.lib
	list on

	.public	imo,imopat
	.extern	actionsub,frameout,speedset2,patchg
	.extern	emycol_d,actwkchk2,speedset,sinset

yposi_m		equ	$2a
imo_time	equ	$2a
imo_flag	equ	$2b
yposibuf	equ	$2c
yposibufcnt	equ	$3c
actwkadr	equ	$3c

*	globals	on
;------------------------------------------------------------------------------
imo:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	imo_move_tbl(pc,d0.w),d1
	jmp	imo_move_tbl(pc,d1.w)
imo_move_tbl:
	dc.w	imoinit-imo_move_tbl
	dc.w	imomove-imo_move_tbl
	dc.w	imokarada2-imo_move_tbl
	dc.w	imokarada-imo_move_tbl
	dc.w	imokarada2-imo_move_tbl
	dc.w	imodai-imo_move_tbl
	dc.w	imohajike-imo_move_tbl
imoend:
	rts
imoinit:
	move.b	#07,sprvs(a0)
	move.b	#08,sprhs(a0)
	jsr	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	imoend
	add.w	d1,yposi(a0)
*	move.w	yposi(a0),yposi_m(a0)
	clr.w	yspeed(a0)
	addq.b	#word,r_no0(a0)
	move.l	#imopat,patbase(a0)
	move.w	#$22b0,sproffset(a0)
	cmpi.b	#6-1,stageno
	beq.b	?jump0
	move.w	#$24ff,sproffset(a0)
?jump0:
	andi.b	#$3,actflg(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	actflg(a0),cddat(a0)
	move.b	#4,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#11,colino(a0)
	move.w	xposi(a0),d2
	moveq	#$0c,d5
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d5
?jump:
	move.b	#word*2,d6
	moveq	#0,d3
	moveq	#4,d4
	movea.l	a0,a2
	moveq	#3-1,d1
?loop:
	jsr	actwkchk2
*	bne.b	?worknai		;z=0:ok	z=1:no
	bne.w	imoframeout
	move.b	#imo_act,actno(a1)
	move.b	d6,r_no0(a1)
	addq.b	#word,d6
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#5,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#$c0+11,colino(a1)
	add.w	d5,d2
	move.w	d2,xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	cddat(a0),actflg(a1)
	move.b	#8,patno(a1)
	move.l	a2,actwkadr(a1)
	move.b	d4,yposibufcnt(a1)
	addq.b	#4,d4
	movea.l	a1,a2
*?worknai:
	dbra	d1,?loop
	move.b	#8-1,imo_time(a0)
	clr.b	yposibufcnt(a0)
imomove:
	tst.b	cddat(a0)
	bmi.w	imohajikesub2
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	imomove_tbl(pc,d0.w),d1
	jsr	imomove_tbl(pc,d1.w)
	move.b	imo_flag(a0),d1
	bpl.b	?jump2
	lea	imopattbl,a1
	move.b	direc(a0),d0
	andi.w	#$7f,d0
	addi.b	#4,direc(a0)
	move.b	(a1,d0.w),d0
	bpl.b	?jump
	bclr.b	#7,imo_flag(a0)
	bra.b	?jump2
?jump:
	andi.b	#$10,d1
	add.b	d1,d0
	move.b	d0,patno(a0)
?jump2:
imoframeoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	jmp	actionsub
?frameout:
imoframeout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	move.b	#word*5,r_no0(a0)
	rts
imodai:
	jmp	frameout
imomove_tbl:
	dc.w	imo_0-imomove_tbl
	dc.w	imo_1-imomove_tbl

imo_0:	;wait
	subq.b	#1,imo_time(a0)
	bmi.b	?jump0
	rts
?jump0:
	addq.b	#word,r_no1(a0)
	move.b	#16,imo_time(a0)
	move.w	#-$c0,xspeed(a0)
	move.w	#$40,mspeed(a0)
	bchg.b	#4,imo_flag(a0)
	bne.b	?jump
	clr.w	xspeed(a0)
	neg.w	mspeed(a0)
?jump:
	bset.b	#7,imo_flag(a0)
*0c0 080 040 000
*000 040 080 0c0

imo_1:	;move
	subq.b	#1,imo_time(a0)
	bmi.b	?jump
	tst.w	xspeed(a0)
	beq.b	?end
?loop:
*	move.l	xposi(a0),-(sp)
	move.l	xposi(a0),d2
	move.l	d2,d3
	move.w	xspeed(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	neg.w	d0
?jump0:
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.l	d2,xposi(a0)
	swap	d3
	cmp.w	xposi(a0),d3
	beq.b	?end
	jsr	emycol_d
*	move.l	(sp)+,d2
	cmpi.w	#-8,d1
	blt.b	?jump2
	cmpi.w	#12,d1
	bge.b	?jump2
	add.w	d1,yposi(a0)
*	swap	d2
*	cmp.w	xposi(a0),d2
*	beq.b	?end
	moveq	#0,d0
	move.b	yposibufcnt(a0),d0
	addq.b	#1,yposibufcnt(a0)
	andi.b	#15,yposibufcnt(a0)
	move.b	d1,yposibuf(a0,d0.w)
?end:
	rts
?jump:
	subq.b	#word,r_no1(a0)
	move.b	#8-1,imo_time(a0)
	clr.w	xspeed(a0)
	clr.w	mspeed(a0)
	rts
?jump2:
*	swap	d2
*	cmp.w	xposi(a0),d2
*	beq.b	?jump3
*	swap	d2
*	move.l	d2,xposi(a0)
	moveq	#0,d0
	move.b	yposibufcnt(a0),d0
	move.b	#$80,yposibuf(a0,d0.w)
	neg.w	xposi+2(a0)
	beq.b	?jump4
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump4
	subq.w	#1,xposi(a0)
	addq.b	#1,yposibufcnt(a0)
	moveq	#0,d0
	move.b	yposibufcnt(a0),d0
	clr.b	yposibuf(a0,d0.w)
?jump4:
	bchg.b	#cd_right,cddat(a0)
	move.b	cddat(a0),actflg(a0)
	addq.b	#1,yposibufcnt(a0)
	andi.b	#15,yposibufcnt(a0)
	rts
*	bra.w	?loop
*	addq.b	#1,imo_time(a0)
*?jump3:
*	rts

imokarada:
	move.l	actwkadr(a0),a1
	move.b	imo_flag(a1),imo_flag(a0)
	bpl.b	?jump2
	lea	imopattbl,a1
	move.b	direc(a0),d0
	andi.w	#$7f,d0
	addi.b	#4,direc(a0)
	tst.b	4(a1,d0.w)
	bpl.b	?jump
	addi.b	#4,direc(a0)
?jump:
	move.b	(a1,d0.w),d0
	addq.b	#8,d0
	move.b	d0,patno(a0)
?jump2:
imokarada2:
	move.l	actwkadr(a0),a1
	tst.b	cddat(a0)
	bmi.w	imohajikesub
	move.b	imo_flag(a1),imo_flag(a0)
	move.b	r_no1(a1),r_no1(a0)
	beq.w	?jump3
	move.w	mspeed(a1),mspeed(a0)
	move.w	xspeed(a1),d0
	add.w	mspeed(a0),d0
	move.w	d0,xspeed(a0)
?loop:
	move.l	xposi(a0),d2
	move.l	d2,d3
	move.w	xspeed(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	neg.w	d0
?jump0:
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.l	d2,xposi(a0)
	swap	d3
	cmp.w	xposi(a0),d3
	beq.b	?jump3
	moveq	#0,d0
	move.b	yposibufcnt(a0),d0
	move.b	yposibuf(a1,d0.w),d1
	cmpi.b	#$80,d1
	bne.b	?jump1
*	swap	d3
*	move.l	d3,xposi(a0)
*	clr.b	yposibuf(a1,d0.w)
	move.b	d1,yposibuf(a0,d0.w)
	neg.w	xposi+2(a0)
	beq.b	?jump5
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump5
	cmpi.w	#-$c0,xspeed(a0)
	bne.b	?jump5
	subq.w	#1,xposi(a0)
	addq.b	#1,yposibufcnt(a0)
	moveq	#0,d0
	move.b	yposibufcnt(a0),d0
	clr.b	yposibuf(a0,d0.w)
?jump5:
	bchg.b	#cd_right,cddat(a0)
	move.b	cddat(a0),actflg(a0)
	addq.b	#1,yposibufcnt(a0)
	andi.b	#15,yposibufcnt(a0)
*	bra.b	?loop
	bra.b	?jump3
?jump1:
*	swap	d3
*	cmp.w	xposi(a0),d3
*	beq.b	?jump3
	ext.w	d1
	add.w	d1,yposi(a0)
	addq.b	#1,yposibufcnt(a0)
	andi.b	#15,yposibufcnt(a0)
	move.b	d1,yposibuf(a0,d0.w)
?jump3:
	cmpi.b	#word*6,r_no0(a1)
	beq.b	imohajikesub
	cmpi.b	#yarare_act,actno(a1)
	beq.b	?jump4
	cmpi.b	#word*5,r_no0(a1)
	bne.b	?end
?jump4:
	move.b	#word*5,r_no0(a0)
?end:
	jmp	actionsub

*imoyararesub:
*	cmpi.b	#yarare_act,actno(a1)
*	beq.b	?jump4
*	move.b	#word*5,r_no0(a0)
*?end:
*	jmp	actionsub

imohajiketbl:
	dc.w	-$200,-$180,$180,$200
imohajikesub:
	bset.b	#cd_die,cddat(a1)
imohajikesub2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	imohajiketbl-2(pc,d0.w),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
?jump:
	move.w	d0,xspeed(a0)
	move.w	#-$400,yspeed(a0)
	move.b	#word*6,r_no0(a0)
	andi.b	#$f8,patno(a0)
imohajike:
	jsr	speedset
	tst.w	yspeed(a0)
	bmi.b	?jump
	jsr	emycol_d
	tst.w	d1
	bpl.b	?jump
	add.w	d1,yposi(a0)
	move.w	#-$400,yspeed(a0)
?jump:
	tst.b	actflg(a0)
	bpl.w	imoframeout
	jmp	actionsub

;------------------------------------------------------------------------------
imopattbl:
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$01
	dc.b	$01,$01,$01,$01,$01,$01,$02,$02
	dc.b	$02,$02,$02,$03,$03,$03,$03,$03

	dc.b	$04,$04,$04,$04,$04,$04,$05,$05
	dc.b	$05,$05,$05,$06,$06,$06,$06,$06
	dc.b	$06,$06,$07,$07,$07,$07,$07,$07
	dc.b	$07,$07,$07,$07,$ff,$07,$07,$ff

	dc.b	$07,$07,$07,$07,$07,$07,$07,$07
	dc.b	$07,$07,$07,$07,$07,$07,$07,$06
	dc.b	$06,$06,$06,$06,$06,$06,$05,$05
	dc.b	$05,$05,$05,$04,$04,$04,$04,$04

	dc.b	$04,$03,$03,$03,$03,$03,$02,$02
	dc.b	$02,$02,$02,$01,$01,$01,$01,$01
	dc.b	$01,$01,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$ff,$00,$00,$ff

;------------------------------------------------------------------------------
imopat:
	dc.w	imosp0-imopat
	dc.w	imosp1-imopat
	dc.w	imosp2-imopat
	dc.w	imosp3-imopat
	dc.w	imosp4-imopat
	dc.w	imosp5-imopat
	dc.w	imosp6-imopat
	dc.w	imosp7-imopat
	dc.w	imosp8-imopat
	dc.w	imosp9-imopat
	dc.w	imosp10-imopat
	dc.w	imosp11-imopat
	dc.w	imosp12-imopat
	dc.w	imosp13-imopat
	dc.w	imosp14-imopat
	dc.w	imosp15-imopat
	dc.w	imosp16-imopat
	dc.w	imosp17-imopat
	dc.w	imosp18-imopat
	dc.w	imosp19-imopat
	dc.w	imosp20-imopat
	dc.w	imosp21-imopat
	dc.w	imosp22-imopat
	dc.w	imosp23-imopat

imosp0	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-0,$06,$00,$00,$f8

imosp1	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-1,$06,$00,$00,$f8

imosp2	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-2,$06,$00,$00,$f8

imosp3	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-3,$06,$00,$00,$f8

imosp4	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-4,$06,$00,$00,$f8

imosp5	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-5,$06,$00,$00,$f8

imosp6	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-6,$06,$00,$00,$f8

imosp7	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-7,$06,$00,$00,$f8

imosp8	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8-0,$05,$00,$0c,$f8

imosp9	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8-1,$05,$00,$0c,$f8

imosp10	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8-2,$05,$00,$0c,$f8

imosp11	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8-3,$05,$00,$0c,$f8

imosp12	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8-4,$05,$00,$0c,$f8

imosp13	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8-5,$05,$00,$0c,$f8

imosp14	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8-6,$05,$00,$0c,$f8

imosp15	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8-7,$05,$00,$0c,$f8

imosp16	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-0,$06,$00,$06,$f8

imosp17	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-1,$06,$00,$06,$f8

imosp18	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-2,$06,$00,$06,$f8

imosp19	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-3,$06,$00,$06,$f8

imosp20	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-4,$06,$00,$06,$f8

imosp21	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-5,$06,$00,$06,$f8

imosp22	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-6,$06,$00,$06,$f8

imosp23	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f2-7,$06,$00,$06,$f8

;------------------------------------------------------------------------------
	end

	lea	$ffa000,a1
	moveq	#0,d0
	move.b	direc(a0),d0
	move.w	d0,d2
	addi.b	#2,direc(a0)
	jsr	sinset
	move.w	d0,d1
	asr.w	#6,d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	neg.w	d1
	asr.w	#6,d1
	addq.w	#4,d1
	move.w	d1,(a1,d2.w)
