	list off
	include	equ.lib
	include macro.lib
	list on

	.public	turi,yturi
	.extern	frameout,frameout2,speedset2,rideplayset2
	.extern	actionsub,actwkchk2,atariridechk,rideonset,ridechk,atariridesub
	.extern	playdieset,soundset

yposi_m		equ	$30
ylength		equ	$32
ylength_m	equ	$34
turi_flag	equ	$36
turi_timer	equ	$38
turi_switch	equ	$3a
actwkadr	equ	$3c
*	globals	on

;------------------------------------------------------------------------------
turi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	turi_move_tbl(pc,d0.w),d1
	jmp	turi_move_tbl(pc,d1.w)
turi_move_tbl:
	dc.w	turiinit-turi_move_tbl
	dc.w	turimove-turi_move_tbl
	dc.w	turimove2-turi_move_tbl
	dc.w	turimove3-turi_move_tbl
	dc.w	turimove4-turi_move_tbl
turiswitchtbl:
	dc.b	$00,$00		;0:
	dc.b	$01,$00		;1:
turiinittbl:
	dc.b	word*1,$00,0	*hontai
	dc.b	word*2,$1c,1	*toge
	dc.b	word*4,$cc,3	*bou
	dc.b	word*3,$f0,2	*tukene
turiinittbl2:
	dc.w	$7000,$a000,$5000,$7800,$3800,$5800,$b800
turiinit:
	moveq	#0,d0
	move.b	userflag(a0),d0
	bpl.b	?jump0
	andi.w	#$7f,d0
	add.w	d0,d0
	lea	turiswitchtbl(pc,d0.w),a2
	move.b	(a2)+,turi_switch(a0)
	move.b	(a2)+,d0
	move.b	d0,userflag(a0)
?jump0:
	andi.b	#$0f,d0
	add.w	d0,d0
	move.w	turiinittbl2(pc,d0.w),d2
	tst.w	d0
	bne.b	?jump00
	move.w	d2,ylength(a0)
?jump00:
	lea	turiinittbl,a2
	movea.l	a0,a1
	moveq	#4-1,d1
	bra.b	?jump
?loop:
	bsr.w	actwkchk2
	bne.w	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	(a2)+,r_no0(a1)
	move.b	#turi_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	yposi(a0),d0
	move.w	d0,yposi(a1)
	move.l	#turipat,patbase(a1)
	move.w	#$0300,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.w	yposi(a1),yposi_m(a1)
	move.b	userflag(a0),userflag(a1)
	move.b	#$20/2,sprhsize(a1)
	move.w	d2,ylength_m(a1)
	move.b	#4,sprpri(a1)
	move.b	(a2)+,patno(a1)
	cmpi.b	#1,patno(a1)
	bne.b	?jump2
	subq.w	#1,d1
	move.b	userflag(a0),d0
	andi.w	#$f0,d0
	cmpi.w	#$20,d0
	beq.b	?jump
	move.b	#$70/2,sprhsize(a1)
	move.b	#16+$80,colino(a1)
	addq.w	#1,d1
?jump2:
	move.l	a0,actwkadr(a1)
	dbra	d1,?loop
	move.b	#3,sprpri(a1)
?worknai:
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.b	#$0e,d0
	lea	?turiinittbl3(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2)+,patno(a0)
	bra.b	?end
?turiinittbl3:
	dc.b	$70/2,0
	dc.b	$60/2,9
	dc.b	$20/2,10
?end:
turimove:
	bsr.w	turikind
	move.w	yposi(a0),rideposi
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$18/2,d2
	move.w	#$0d,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	cmpi.b	#$10,ylength(a0)
	bcc.b	?jump
	movea.l	a0,a2
	lea	playerwk,a0
	jsr	playdieset
	movea.l	a2,a0
?jump:
	bsr.w	actionsub
	bra.w	turifoutchk
turimove4:
	move.b	#$100/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
*kusari
	move.l	actwkadr(a0),a1
	move.b	ylength(a1),d0		*$00~$70
	lsr.b	#5,d0
	addq.b	#3,d0
	move.b	d0,patno(a0)
turimove2:
	move.l	actwkadr(a0),a1
	moveq	#0,d0
	move.b	ylength(a1),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
turimove3:
	bsr.w	actionsub
*	bra.w	turifoutchk
turifoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts

turikind:
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	add.w	d0,d0
	move.w	turikindtbl(pc,d0.w),d1
	jmp	turikindtbl(pc,d1.w)
turikindtbl:
	dc.w	turi_swi-turikindtbl		;0
	dc.w	turi_tim-turikindtbl		;1
	dc.w	turi_tim-turikindtbl		;2
	dc.w	turi_wait-turikindtbl		;3
	dc.w	turi_tim-turikindtbl		;4
	dc.w	turi_wait-turikindtbl		;5
	dc.w	turi_tim-turikindtbl		;6
turi_swi:
	lea	switchflag,a2
	moveq	#0,d0
	move.b	turi_switch(a0),d0
	tst.b	(a2,d0.w)
*	tst.w	switchflag
	beq.b	?jump3
	tst.w	rideposi
	bpl.b	?jump1
	cmpi.b	#$10,ylength(a0)
	beq.b	?jump2
?jump1:
	tst.w	ylength(a0)
	beq.b	?jump2
	move.b	systemtimer+3,d0
	andi.b	#$0f,d0
	bne.b	?jump_sd
	tst.b	actflg(a0)
	bpl.b	?jump_sd
	move.w	#$c7,d0
	jsr	soundset
?jump_sd:
	sub.w	#$080,ylength(a0)
	bcc.b	?end
	move.w	#$000,ylength(a0)
?jump2:
	move.w	#0,yspeed(a0)
	bra.b	?end
?jump3:
	move.w	ylength_m(a0),d1
	cmp.w	ylength(a0),d1
	beq.b	?end
	move.w	yspeed(a0),d0
	addi.w	#$70,yspeed(a0)
	add.w	d0,ylength(a0)
	cmp.w	ylength(a0),d1
	bhi.b	?end
	move.w	d1,ylength(a0)
	move.w	#0,yspeed(a0)
	tst.b	actflg(a0)
	bpl.b	?end
	move.w	#$bd,d0
	jsr	soundset
?end:
turikindsub:
	moveq	#0,d0
	move.b	ylength(a0),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts
turi_tim:
	tst.w	turi_flag(a0)
	beq.b	?jump2
	tst.w	turi_timer(a0)
	beq.b	?jump
	subq.w	#1,turi_timer(a0)
	bra.b	?end
?jump:
	move.b	systemtimer+3,d0
	andi.b	#$0f,d0
	bne.b	?jump_sd
	tst.b	actflg(a0)
	bpl.b	?jump_sd
	move.w	#$c7,d0
	jsr	soundset
?jump_sd:
	sub.w	#$080,ylength(a0)
	bcc.b	?end
	move.w	#$000,ylength(a0)
	move.w	#0,yspeed(a0)
	move.w	#0,turi_flag(a0)
	bra.b	?end
?jump2:
	move.w	ylength_m(a0),d1
	cmp.w	ylength(a0),d1
	beq.b	?end
	move.w	yspeed(a0),d0
	addi.w	#$70,yspeed(a0)
	add.w	d0,ylength(a0)
	cmp.w	ylength(a0),d1
	bhi.b	?end
	move.w	d1,ylength(a0)
	move.w	#0,yspeed(a0)
	move.w	#1,turi_flag(a0)
	move.w	#1*60,turi_timer(a0)
	tst.b	actflg(a0)
	bpl.b	?end
	move.w	#$bd,d0
	jsr	soundset
?end:
	bra.w	turikindsub
turi_wait:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#$90,d0
	bcc.b	?end
	addq.b	#1,userflag(a0)
?end:
	bra.w	turikindsub

;------------------------------------------------------------------------------
xposi_m		equ	$30
xlength		equ	$32
xlength_m	equ	$34
yturi_flag	equ	$36
yturi_timer	equ	$38
xposi_mm	equ	$3a
;------------------------------------------------------------------------------
yturi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yturi_move_tbl(pc,d0.w),d1
	jmp	yturi_move_tbl(pc,d1.w)
yturi_move_tbl:
	dc.w	yturiinit-yturi_move_tbl
	dc.w	yturimove-yturi_move_tbl
	dc.w	yturimove2-yturi_move_tbl
	dc.w	yturimove3-yturi_move_tbl
	dc.w	yturimove4-yturi_move_tbl
yturiinittbl:
	dc.b	word*1,$04,0	*hontai
	dc.b	word*2,$e4,1	*toge
	dc.b	word*4,$34,3	*bou
	dc.b	word*3,$28,2	*tukene
yturiinittbl2:
	dc.w	$3800,$a000,$5000
yturiinit:
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	yturiinittbl2(pc,d0.w),d2
	lea	yturiinittbl,a2
	movea.l	a0,a1
	moveq	#4-1,d1
	bra.b	?jump
?loop:
	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	(a2)+,r_no0(a1)
	move.b	#yturi_act,actno(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	xposi(a0),d0
	move.w	d0,xposi(a1)
	move.l	#yturipat,patbase(a1)
	move.w	#$0300,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.w	xposi(a1),xposi_m(a1)
	move.w	xposi(a0),xposi_mm(a1)
	move.b	userflag(a0),userflag(a1)
	move.b	#$40/2,sprhsize(a1)
	move.w	d2,xlength_m(a1)
	move.b	#4,sprpri(a1)
	cmpi.b	#1,(a2)
	bne.b	?jump2
	move.b	#17+$80,colino(a1)
?jump2:
	move.b	(a2)+,patno(a1)
	move.l	a0,actwkadr(a1)
	dbra	d1,?loop
	move.b	#3,sprpri(a1)
?worknai:
	move.b	#$20/2,sprhsize(a0)
yturimove:
	move.w	xposi(a0),-(sp)
	bsr.w	yturikind
	move.w	#($18+22)/2,d1
	move.w	#$40/2,d2
	move.w	#$20,d3
	move.w	(sp)+,d4
	bsr.w	atariridesub
	bsr.w	actionsub
	bra.w	yturifoutchk
yturimove4:
*kusari
	move.l	actwkadr(a0),a1
	move.b	xlength(a1),d0		*$00~$70
	addi.b	#$10,d0
	lsr.b	#5,d0
	addq.b	#3,d0
	move.b	d0,patno(a0)
yturimove2:
	move.l	actwkadr(a0),a1
	moveq	#0,d0
	move.b	xlength(a1),d0
	neg.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
yturimove3:
	bsr.w	actionsub
*	bra.w	yturifoutchk
yturifoutchk:
	move.w	xposi_mm(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts

yturikind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	yturikindtbl(pc,d0.w),d1
	jmp	yturikindtbl(pc,d1.w)
yturikindtbl:
	dc.w	yturi_tim-yturikindtbl		;0
	dc.w	yturi_tim-yturikindtbl		;1
yturi_tim:
	tst.w	yturi_flag(a0)
	beq.b	?jump2
	tst.w	yturi_timer(a0)
	beq.b	?jump
	subq.w	#1,yturi_timer(a0)
	bra.b	?end
?jump:
	sub.w	#$080,xlength(a0)
	bcc.b	?end
	move.w	#$000,xlength(a0)
	move.w	#0,xspeed(a0)
	move.w	#0,yturi_flag(a0)
	bra.b	?end
?jump2:
	move.w	xlength_m(a0),d1
	cmp.w	xlength(a0),d1
	beq.b	?end
	move.w	xspeed(a0),d0
	addi.w	#$70,xspeed(a0)
	add.w	d0,xlength(a0)
	cmp.w	xlength(a0),d1
	bhi.b	?end
	move.w	d1,xlength(a0)
	move.w	#0,xspeed(a0)
	move.w	#1,yturi_flag(a0)
	move.w	#1*60,yturi_timer(a0)
?end:
yturikindsub:
	moveq	#0,d0
	move.b	xlength(a0),d0
	neg.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	rts

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
*$051b-$0300=$021b
*$051b-$02fd=$021e
turipat:
	dc.w	turisp0-turipat
	dc.w	turisp1-turipat
	dc.w	turisp2-turipat
	dc.w	turisp3-turipat
	dc.w	turisp4-turipat
	dc.w	turisp5-turipat
	dc.w	turisp6-turipat
	dc.w	turisp7-turipat
	dc.w	turisp8-turipat
	dc.w	turisp9-turipat
	dc.w	turisp10-turipat

turisp0	equ	$
; FE_A             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$05

	dc.b	$f4,$06,$00,$00,$c8
	dc.b	$f4,$0a,$00,$06,$d8
	dc.b	$ec,$0f,$00,$0f,$f0
	dc.b	$f4,$0a,$08,$06,$10
	dc.b	$f4,$06,$08,$00,$28

turisp1	equ	$
; toge             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$05

	dc.b	$f0,$03,$12,$1f,$d4
	dc.b	$f0,$03,$12,$1f,$e8
	dc.b	$f0,$03,$12,$1f,$fc
	dc.b	$f0,$03,$12,$1f,$10
	dc.b	$f0,$03,$12,$1f,$24

turisp2	equ	$
; FE_A             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$01

	dc.b	$dc,$0f,$10,$0f,$f0

turisp3	equ	$
; FE_D             Ｈサイズ 008 Ｖサイズ 016
	dc.b	$02

	dc.b	$00,$01,$00,$3f,$fc
	dc.b	$10,$01,$00,$3f,$fc

turisp4	equ	$
; FE_D             Ｈサイズ 008 Ｖサイズ 016
	dc.b	$04

	dc.b	$e0,$01,$00,$3f,$fc
	dc.b	$f0,$01,$00,$3f,$fc
	dc.b	$00,$01,$00,$3f,$fc
	dc.b	$10,$01,$00,$3f,$fc

turisp5	equ	$
; FE_D             Ｈサイズ 008 Ｖサイズ 016
	dc.b	$06

	dc.b	$c0,$01,$00,$3f,$fc
	dc.b	$d0,$01,$00,$3f,$fc
	dc.b	$e0,$01,$00,$3f,$fc
	dc.b	$f0,$01,$00,$3f,$fc
	dc.b	$00,$01,$00,$3f,$fc
	dc.b	$10,$01,$00,$3f,$fc

turisp6	equ	$
; FE_D             Ｈサイズ 008 Ｖサイズ 016
	dc.b	$08

	dc.b	$a0,$01,$00,$3f,$fc
	dc.b	$b0,$01,$00,$3f,$fc
	dc.b	$c0,$01,$00,$3f,$fc
	dc.b	$d0,$01,$00,$3f,$fc
	dc.b	$e0,$01,$00,$3f,$fc
	dc.b	$f0,$01,$00,$3f,$fc
	dc.b	$00,$01,$00,$3f,$fc
	dc.b	$10,$01,$00,$3f,$fc

turisp7	equ	$
turisp8	equ	$
; FE_D             Ｈサイズ 008 Ｖサイズ 016
	dc.b	$0a

	dc.b	$80,$01,$00,$3f,$fc
	dc.b	$90,$01,$00,$3f,$fc
	dc.b	$a0,$01,$00,$3f,$fc
	dc.b	$b0,$01,$00,$3f,$fc
	dc.b	$c0,$01,$00,$3f,$fc
	dc.b	$d0,$01,$00,$3f,$fc
	dc.b	$e0,$01,$00,$3f,$fc
	dc.b	$f0,$01,$00,$3f,$fc
	dc.b	$00,$01,$00,$3f,$fc
	dc.b	$10,$01,$00,$3f,$fc

turisp9	equ	$
; FE_A             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$05

	dc.b	$f4,$06,$00,$00,$c8+8
	dc.b	$f4,$0a,$00,$06,$d8+8
	dc.b	$f4,$0a,$08,$06,$10-8
	dc.b	$f4,$06,$08,$00,$28-8
	dc.b	$ec,$0f,$00,$0f,$f0

turisp10	equ	$
; FE_C             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$ec,$0f,$00,$2f,$f0

;------------------------------------------------------------------------------
yturipat:
	dc.w	yturisp0-yturipat
	dc.w	yturisp1-yturipat
	dc.w	yturisp2-yturipat
	dc.w	yturisp3-yturipat
	dc.w	yturisp4-yturipat
	dc.w	yturisp5-yturipat
	dc.w	yturisp6-yturipat
	dc.w	yturisp7-yturipat
	dc.w	yturisp8-yturipat

yturisp0	equ	$
; FE_B             Ｈサイズ 032 Ｖサイズ 064
	dc.b	$03

	dc.b	$e0,$0b,$00,$1f,$f4
	dc.b	$00,$0b,$10,$1f,$f4
	dc.b	$f0,$03,$00,$2b,$0c

yturisp1	equ	$
; toge             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$03

	dc.b	$e8,$0c,$12,$1b,$f0
	dc.b	$fc,$0c,$12,$1b,$f0
	dc.b	$10,$0c,$12,$1b,$f0

yturisp2	equ	$
; FE_B             Ｈサイズ 032 Ｖサイズ 064
	dc.b	$01

	dc.b	$f0,$03,$08,$2b,$fc

yturisp3	equ	$
; FE_E             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$05,$00,$41,$e0
	dc.b	$f8,$05,$00,$41,$f0

yturisp4	equ	$
; FE_E             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$04

	dc.b	$f8,$05,$00,$41,$e0
	dc.b	$f8,$05,$00,$41,$f0
	dc.b	$f8,$05,$00,$41,$00
	dc.b	$f8,$05,$00,$41,$10

yturisp5	equ	$
; FE_E             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$06

	dc.b	$f8,$05,$00,$41,$e0
	dc.b	$f8,$05,$00,$41,$f0
	dc.b	$f8,$05,$00,$41,$00
	dc.b	$f8,$05,$00,$41,$10
	dc.b	$f8,$05,$00,$41,$20
	dc.b	$f8,$05,$00,$41,$30

yturisp6	equ	$
; FE_E             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$08

	dc.b	$f8,$05,$00,$41,$e0
	dc.b	$f8,$05,$00,$41,$f0
	dc.b	$f8,$05,$00,$41,$00
	dc.b	$f8,$05,$00,$41,$10
	dc.b	$f8,$05,$00,$41,$20
	dc.b	$f8,$05,$00,$41,$30
	dc.b	$f8,$05,$00,$41,$40
	dc.b	$f8,$05,$00,$41,$50

yturisp7	equ	$
yturisp8	equ	$
; FE_E             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$08

	dc.b	$f8,$05,$00,$41,$e0
	dc.b	$f8,$05,$00,$41,$f0
	dc.b	$f8,$05,$00,$41,$00
	dc.b	$f8,$05,$00,$41,$10
	dc.b	$f8,$05,$00,$41,$20
	dc.b	$f8,$05,$00,$41,$30
	dc.b	$f8,$05,$00,$41,$40
	dc.b	$f8,$05,$00,$41,$50
	dc.b	$f8,$05,$00,$41,$60
	dc.b	$f8,$05,$00,$41,$70

;------------------------------------------------------------------------------
	end
turisp1	equ	$
; FE_B             Ｈサイズ 032 Ｖサイズ 064
	dc.b	$03

	dc.b	$e0,$0b,$00,$1f,$f0
	dc.b	$00,$0b,$10,$1f,$f0
	dc.b	$f0,$03,$00,$2b,$08

turisp2	equ	$
; FE_C             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$2f,$f0

turisp4	equ	$
; FE_E             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f0,$05,$00,$41,$f8

