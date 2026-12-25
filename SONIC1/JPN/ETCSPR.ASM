	list off
	include	equ.lib
	include macro.lib
	list on

	.public	hashira,water,bou,ben,boupat,benpat,scoli,scolipat
	.extern	frameout,frameoutchk,atariridesub,atariridesub2
	.extern	actionsub,patchg,soundset,scronchk

*	globals	on

;------------------------------------------------------------------------------
hashira:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	hashira_move_tbl(pc,d0.w),d1
	jmp	hashira_move_tbl(pc,d1.w)
hashira_move_tbl:
	dc.w	hashirainit-hashira_move_tbl
	dc.w	hashiramove-hashira_move_tbl
hashirainit:
	addq.b	#word,r_no0(a0)
	move.l	#hashirapat,patbase(a0)
	move.w	#$83cc,sproffset(a0)
	move.b	#$20/2,sprhsize(a0)
*	move.b	#0,sprpri(a0)
hashiramove:
	move.l	scra_h_posit,d1
	add.l	d1,d1
	swap	d1
	neg.w	d1
	move.w	d1,hposi(a0)
	move.l	scra_v_posit,d1
	add.l	d1,d1
	swap	d1
	andi.w	#$3f,d1
	neg.w	d1
	addi.w	#$100,d1
	move.w	d1,vposi(a0)
	bra.w	actionsub

;------------------------------------------------------------------------------
hashirapat:
	dc.w	hashirasp0-hashirapat

hashirasp0	equ	$
; HASHIRA          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$09

	dc.b	$80,$0f,$00,$00,$f0
	dc.b	$a0,$0f,$10,$00,$f0
	dc.b	$c0,$0f,$00,$00,$f0
	dc.b	$e0,$0f,$10,$00,$f0
	dc.b	$00,$0f,$00,$00,$f0
	dc.b	$20,$0f,$10,$00,$f0
	dc.b	$40,$0f,$00,$00,$f0
	dc.b	$60,$0f,$10,$00,$f0
	dc.b	$7f,$0f,$00,$00,$f0

;------------------------------------------------------------------------------
xoffset		equ	$30
wflag		equ	$32
;------------------------------------------------------------------------------
water:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	water_move_tbl(pc,d0.w),d1
	jmp	water_move_tbl(pc,d1.w)
water_move_tbl:
	dc.w	waterinit-water_move_tbl
	dc.w	watermove-water_move_tbl
waterinit:
	addq.b	#word,r_no0(a0)
	move.l	#waterpat,patbase(a0)
	move.w	#$c300,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$100/2,sprhsize(a0)
	move.w	xposi(a0),xoffset(a0)
watermove:
	move.w	scra_h_posit,d1
	andi.w	#$ffe0,d1
	add.w	xoffset(a0),d1
	btst.b	#0,gametimer+1
	beq.b	?jump
	addi.w	#32,d1
?jump:
	move.w	d1,xposi(a0)
	move.w	waterposi,d1
	move.w	d1,yposi(a0)
	*
	tst.b	wflag(a0)
	bne.b	?jump0
	btst.b	#7,swdata1+1
	beq.b	?jump1
	addq.b	#3,patno(a0)
	move.b	#1,wflag(a0)
	bra.b	?jump2
?jump0:
	tst.w	pauseflag		; master cut
	bne.b	?jump2			; master cut
	move.b	#0,wflag(a0)
	subq.b	#3,patno(a0)
?jump1:
	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#3,patno(a0)
	bcs.b	?jump2
	move.b	#0,patno(a0)
?jump2:
	bra.w	actionsub

;------------------------------------------------------------------------------
waterpat:
	dc.w	watersp0-waterpat
	dc.w	watersp1-waterpat
	dc.w	watersp2-waterpat
	dc.w	watersp3-waterpat
	dc.w	watersp4-waterpat
	dc.w	watersp5-waterpat

watersp0	equ	$
; SUIMEN1          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$03

	dc.b	$f8+5,$0d,$00,$00,$a0
	dc.b	$f8+5,$0d,$00,$00,$e0
	dc.b	$f8+5,$0d,$00,$00,$20

watersp1	equ	$
; SUIMEN2          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$03

	dc.b	$f8+5,$0d,$00,$08,$a0
	dc.b	$f8+5,$0d,$00,$08,$e0
	dc.b	$f8+5,$0d,$00,$08,$20

watersp2	equ	$
; SUIMEN3          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$03

	dc.b	$f8+5,$0d,$08,$00,$a0
	dc.b	$f8+5,$0d,$08,$00,$e0
	dc.b	$f8+5,$0d,$08,$00,$20

watersp3	equ	$
; SUIMEN1          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$06

	dc.b	$f8+5,$0d,$00,$00,$a0
	dc.b	$f8+5,$0d,$00,$00,$c0
	dc.b	$f8+5,$0d,$00,$00,$e0
	dc.b	$f8+5,$0d,$00,$00,$00
	dc.b	$f8+5,$0d,$00,$00,$20
	dc.b	$f8+5,$0d,$00,$00,$40

watersp4	equ	$
; SUIMEN2          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$06

	dc.b	$f8+5,$0d,$00,$08,$a0
	dc.b	$f8+5,$0d,$00,$08,$c0
	dc.b	$f8+5,$0d,$00,$08,$e0
	dc.b	$f8+5,$0d,$00,$08,$00
	dc.b	$f8+5,$0d,$00,$08,$20
	dc.b	$f8+5,$0d,$00,$08,$40

watersp5	equ	$
; SUIMEN3          Ｈサイズ 032 Ｖサイズ 016
	dc.b	$06

	dc.b	$f8+5,$0d,$08,$00,$a0
	dc.b	$f8+5,$0d,$08,$00,$c0
	dc.b	$f8+5,$0d,$08,$00,$e0
	dc.b	$f8+5,$0d,$08,$00,$00
	dc.b	$f8+5,$0d,$08,$00,$20
	dc.b	$f8+5,$0d,$08,$00,$40

;------------------------------------------------------------------------------
boutimer	equ	$30
tsukamuflag	equ	$32
bou:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bou_move_tbl(pc,d0.w),d1
	jmp	bou_move_tbl(pc,d1.w)
bou_move_tbl:
	dc.w	bouinit-bou_move_tbl
	dc.w	boumove-bou_move_tbl
	dc.w	boumove2-bou_move_tbl
bouinit:
	addq.b	#word,r_no0(a0)
	move.l	#boupat,patbase(a0)
	move.w	#$43de,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	#33+$c0,colino(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	mulu	#60,d0
	move.w	d0,boutimer(a0)
boumove:
	tst.b	tsukamuflag(a0)
*	tst.b	playerflag
	beq.b	?jump4
	tst.w	boutimer(a0)
	beq.b	?jump0
	subq.w	#1,boutimer(a0)
	bne.b	?jump0
	move.b	#1,patno(a0)
	bra.b	?jump3
?jump0:
	lea	playerwk,a1
	move.w	yposi(a0),d0
	subi.w	#$18,d0
	btst.b	#0,swdata1+0
	beq.b	?jump1
	subq.w	#1,yposi(a1)
	cmp.w	yposi(a1),d0
	bcs.b	?jump1
	move.w	d0,yposi(a1)
?jump1:
	addi.w	#$24,d0
	btst.b	#1,swdata1+0
	beq.b	?jump2
	addq.w	#1,yposi(a1)
	cmp.w	yposi(a1),d0
	bcc.b	?jump2
	move.w	d0,yposi(a1)
?jump2:
	move.b	swdata+1,d0
	andi.w	#$70,d0
	beq.b	?end
?jump3:
	clr.b	colino(a0)
	addq.b	#word,r_no0(a0)
	clr.b	playerflag
	clr.b	waterstop
	clr.b	tsukamuflag(a0)
	bra.b	?end
?jump4:
	tst.b	colicnt(a0)
	beq.b	?end
	lea	playerwk,a1
	move.w	xposi(a0),d0
	addi.w	#$14,d0
	cmp.w	xposi(a1),d0
	bcc.b	?end
	clr.b	colicnt(a0)
	cmpi.b	#word*2,r_no0(a1)
	bcc.b	?end
	clr.w	xspeed(a1)
	clr.w	yspeed(a1)
	move.w	xposi(a0),d0
	addi.w	#$14,d0
	move.w	d0,xposi(a1)
	bclr.b	#cd_right,cddat(a1)
	move.b	#17,mstno(a1)
	move.b	#1,playerflag
	move.b	#1,waterstop
	move.b	#1,tsukamuflag(a0)
?end:
boumove2:
	bra.w	frameoutchk

;------------------------------------------------------------------------------
boupat:
	dc.w	bousp0-boupat
	dc.w	bousp1-boupat

bousp0	equ	$
; BOU1             Ｈサイズ 008 Ｖサイズ 032
	dc.b	$02

	dc.b	$e0,$03,$00,$00,$fc
	dc.b	$00,$03,$10,$00,$fc

bousp1	equ	$
; BOU2             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$04

	dc.b	$e0,$01,$00,$00,$fc
	dc.b	$f0,$05,$00,$04,$fc
	dc.b	$00,$05,$10,$04,$fc
	dc.b	$10,$01,$10,$00,$fc


;------------------------------------------------------------------------------
bentimer	equ	$30
bentimer_m	equ	$32
ben:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ben_move_tbl(pc,d0.w),d1
	jmp	ben_move_tbl(pc,d1.w)
ben_move_tbl:
	dc.w	beninit-ben_move_tbl
	dc.w	benmove-ben_move_tbl
beninit:
	addq.b	#word,r_no0(a0)
	move.l	#benpat,patbase(a0)
	move.w	#$4328,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$50/2,sprhsize(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	mulu	#60,d0
	move.w	d0,bentimer_m(a0)
benmove:
	subq.w	#1,bentimer(a0)
	bpl.b	?jump2
	move.w	bentimer_m(a0),bentimer(a0)
	bchg.b	#0,mstno(a0)
	tst.b	actflg(a0)
	bpl.b	?jump2
	move.w	#$bb,d0
	jsr	soundset
?jump2:
	lea	benchg,a1
	bsr.w	patchg
	clr.b	waterstop
	tst.b	patno(a0)
	bne.b	?jump3
	move.w	playerwk+xposi,d0
	cmp.w	xposi(a0),d0
	bcc.b	?jump3
	move.b	#1,waterstop
	move.w	#($10+22)/2,d1
	move.w	#$40/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
?jump3:
	bra.w	frameoutchk
;------------------------------------------------------------------------------
benchg:
	dc.w	benchg0-benchg,benchg1-benchg
benchg0:
	dc.b	04-1	;timer
	dc.b	00,01,02,-2,01
benchg1:
	dc.b	04-1	;timer
	dc.b	02,01,00,-2,01
;------------------------------------------------------------------------------
benpat:
	dc.w	bensp0-benpat
	dc.w	bensp1-benpat
	dc.w	bensp2-benpat

bensp0	equ	$
; BEN1             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$e0,$07,$00,$00,$f8
	dc.b	$00,$07,$10,$00,$f8

bensp1	equ	$
; BEN2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$da,$0f,$00,$08,$f8+3
	dc.b	$06,$0f,$10,$08,$f8+3

bensp2	equ	$
; BEN3             Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$d8,$0d,$00,$18,$00
	dc.b	$18,$0d,$10,$18,$00

;------------------------------------------------------------------------------
scoli:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	scoli_move_tbl(pc,d0.w),d1
	jmp	scoli_move_tbl(pc,d1.w)
scoli_move_tbl:
	dc.w	scoliinit-scoli_move_tbl
	dc.w	scolimove-scoli_move_tbl
scoliinit:
	addq.b	#word,r_no0(a0)
	move.l	#scolipat,patbase(a0)
	move.w	#$8680,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
*	move.b	#4,sprpri(a0)
	move.b	userflag(a0),d0
	move.b	d0,d1
	andi.w	#$f0,d0
	addi.w	#$10,d0
	lsr.w	#1,d0
	move.b	d0,sprhsize(a0)
	andi.w	#$0f,d1
	addq.w	#1,d1
	lsl.w	#4-1,d1
	move.b	d1,sprvsize(a0)
scolimove:
	bsr.w	scronchk
	bne.b	?jump3			;z=0:ok	z=1:no
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub2
?jump3:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	tst.w	editmode
	beq.b	?jump
	jmp	actionsub
?jump:
	rts
?frameout:
	jmp	frameout
;------------------------------------------------------------------------------
scolipat:
	dc.w	scolisp0-scolipat
	dc.w	scolisp1-scolipat
	dc.w	scolisp2-scolipat
scolisp0	equ	$
	dc.b	$04
	dc.b	$f0,$05,$00,$18,$f0
	dc.b	$f0,$05,$00,$18,$00
	dc.b	$00,$05,$00,$18,$f0
	dc.b	$00,$05,$00,$18,$00
scolisp1	equ	$
	dc.b	$04
	dc.b	$e0,$05,$00,$18,$c0
	dc.b	$e0,$05,$00,$18,$30
	dc.b	$10,$05,$00,$18,$c0
	dc.b	$10,$05,$00,$18,$30
scolisp2	equ	$
	dc.b	$04
	dc.b	$e0,$05,$00,$18,$80
	dc.b	$e0,$05,$00,$18,$70
	dc.b	$10,$05,$00,$18,$80
	dc.b	$10,$05,$00,$18,$70

;------------------------------------------------------------------------------
	end

