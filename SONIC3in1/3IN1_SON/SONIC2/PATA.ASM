;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	pata,patapat
	xref	frameout,frameoutchk,atariridesub
	xref	actionsub,patchg,soundset,dualmodesub

patatimer	equ	$30
patatimer_m	equ	$32
pataflag	equ	$34
pataand		equ	$36
;------------------------------------------------------------------------------
pata:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	pata_move_tbl(pc,d0.w),d1
	jmp	pata_move_tbl(pc,d1.w)
pata_move_tbl:
	dc.w	patainit-pata_move_tbl
	dc.w	patamove-pata_move_tbl
patainit:
	addq.b	#word,r_no0(a0)
	move.l	#patapat,patbase(a0)
	move.w	#$643c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$100/2,sprhsize(a0)
patamove:
	tst.b	pataflag(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	userflag(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.b	?jump2
	move.b	#1,pataflag(a0)
	bchg.b	#0,mstno(a0)
	tst.b	actflg(a0)
	bpl.b	?jump2
	move.w	#$bb,d0
	jsr	soundset
?jump2:
	lea	patachg,a1
	jsr	patchg
	tst.b	patno(a0)
	bne.b	?jump3
	move.w	#($80+22)/2,d1
	move.w	#$10/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?jump3:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?jump4
	move.b	d0,d1
	andi.b	#$08,d0
	beq.b	?jump31
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
?jump31:
	andi.b	#$10,d1
	beq.b	?jump32
	lea	playerwk2,a1
	bclr.b	#cd_rideon,cddat(a1)
?jump32:
	andi.b	#$e7,cddat(a0)
?jump4:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

;------------------------------------------------------------------------------
patachg:
	dc.w	patachg0-patachg,patachg1-patachg
patachg0:
	dc.b	04-1	;timer
	dc.b	04,03,02,01,00,-2,01
patachg1:
	dc.b	04-1	;timer
	dc.b	00,01,02,03,04,-2,01
;;;	even
;------------------------------------------------------------------------------
patapat:
	dc.w	patasp00-patapat
	dc.w	patasp01-patapat
	dc.w	patasp02-patapat
	dc.w	patasp03-patapat
	dc.w	patasp04-patapat
patasp00:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$08

	spno	$f8,$05,$0000,$c0
	spno	$f8,$05,$0000,$d0
	spno	$f8,$05,$0000,$e0
	spno	$f8,$05,$0000,$f0
	spno	$f8,$05,$0000,$00
	spno	$f8,$05,$0000,$10
	spno	$f8,$05,$0000,$20
	spno	$f8,$05,$0000,$30

patasp01:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$08

	spno	$00-08,$05,$0000,$c8-08
	spno	$06-08,$05,$0000,$d6-08
	spno	$0c-08,$05,$0000,$e5-08
	spno	$12-08,$05,$0000,$f4-08
	spno	$12-08,$05,$0000,$0c-08
	spno	$0c-08,$05,$0000,$1b-08
	spno	$06-08,$05,$0000,$2a-08
	spno	$00-08,$05,$0000,$38-08

patasp02:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$08

	spno	$00-08,$05,$0000,$c8-08
	spno	$0b-08,$05,$0000,$d3-08
	spno	$16-08,$05,$0000,$de-08
	spno	$21-08,$05,$0000,$e9-08
	spno	$21-08,$05,$0000,$17-08
	spno	$16-08,$05,$0000,$22-08
	spno	$0b-08,$05,$0000,$2d-08
	spno	$00-08,$05,$0000,$38-08

patasp03:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$08

	spno	$00-08,$05,$0000,$c8-08
	spno	$0e-08,$05,$0000,$ce-08
	spno	$1d-08,$05,$0000,$d4-08
	spno	$2c-08,$05,$0000,$da-08
	spno	$2c-08,$05,$0000,$26-08
	spno	$1d-08,$05,$0000,$2c-08
	spno	$0e-08,$05,$0000,$32-08
	spno	$00-08,$05,$0000,$38-08

patasp04:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$08

	spno	$f8,$05,$0000,$c0
	spno	$08,$05,$0000,$c0
	spno	$18,$05,$0000,$c0
	spno	$28,$05,$0000,$c0
	spno	$f8,$05,$0000,$30
	spno	$08,$05,$0000,$30
	spno	$18,$05,$0000,$30
	spno	$28,$05,$0000,$30

;------------------------------------------------------------------------------
*fe0000	ffc8 0000 ffd8 0000 ffe8 0000 fff8 0000
*fe0100	ffc8 0000 ffd6 0006 ffe5 000c fff4 0012
*fe0200	ffc8 0000 ffd3 000b ffde 0016 ffe9 0021
*fe0300	ffc8 0000 ffce 000e ffd4 001d ffda 002c
*fe0400	ffc8 0000 ffc8 0010 ffc8 0020 ffc8 0030
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end



;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	pata,patapat
	xref	frameout,frameoutchk,frameoutchkn,atariridesub,frameout2
	xref	actionsub,patchg,soundset,dualmodesub,actionsub3,actwkchk2
	xref	sinset

patatimer	equ	$30
patatimer_m	equ	$32
pataflag	equ	$34
pataand		equ	$36
dirspeed	equ	$38
actwkadr	equ	$3c
;------------------------------------------------------------------------------
pata:
	btst.b	#af_manyspr,actflg(a0)
	bne.w	?jump
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	pata_move_tbl(pc,d0.w),d1
	jmp	pata_move_tbl(pc,d1.w)
?jump:
	move.w	#$500/2,d0
	bra.w	actionsub3
pata_move_tbl:
	dc.w	patainit-pata_move_tbl
	dc.w	patamove-pata_move_tbl
patainit:
	addq.b	#word,r_no0(a0)
	move.l	#patapat,patbase(a0)
	move.w	#$643c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$100/2,sprhsize(a0)

	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no

	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	bset.b	#af_manyspr,actflg(a1)

	move.b	#$100/2,sprhsize_ms(a1)
	move.b	#0,patno_ms(a1)

	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	move.w	d2,xposi(a1)
	move.w	d3,yposi(a1)
	subi.w	#$38,d2

	moveq	#8,d1
	move.b	d1,manysprcnt(a1)
	subq.w	#1,d1
	lea	sprpositbl(a1),a2
?loop:
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	#$0001,(a2)+
	addi.w	#$10,d2
	dbra	d1,?loop
	move.l	a1,actwkadr(a0)

*	move.b	#$080/2,sprvsize_ms(a1)
*	bset.b	#af_sprvsize,actflg(a1)
?worknai:
	move.w	#$100,dirspeed(a0)
patamove:
	bsr.w	patamovedown
	tst.b	pataflag(a0)
	bne.b	?jump3
	lea	switchflag,a2
	moveq	#0,d0
	move.b	userflag(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.b	?jump2
	move.b	#1,pataflag(a0)
	tst.b	actflg(a0)
	bpl.b	?jump2
	move.w	#$bb,d0
	jsr	soundset
?jump2:
	move.w	#($80+22)/2,d1
	move.w	#$10/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?jump3:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?jump4
	move.b	d0,d1
	andi.b	#$08,d0
	beq.b	?jump31
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
?jump31:
	andi.b	#$10,d1
	beq.b	?jump32
	lea	playerwk2,a1
	bclr.b	#cd_rideon,cddat(a1)
?jump32:
	andi.b	#$e7,cddat(a0)
?jump4:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
patafoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	bra.w	actionsub
?frameoutd:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	bra.w	actionsub
?frameout:
	movea.l	actwkadr(a0),a1
	bsr.w	frameout2
	bra.w	frameout

;------------------------------------------------------------------------------
patamovedown:
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
	move.b	direc(a0),d0
	bsr.w	sinset
	move.w	xposi(a0),d3
	subi.w	#$38,d3
	move.w	yposi(a0),d2
	moveq	#0,d6
	movea.l	actwkadr(a0),a1
	move.b	manysprcnt(a1),d6

	moveq	#0,d4
	move.b	direc(a0),d4
	add.w	d4,d4
	add.w	d4,d4
	add.w	d4,d4
	add.w	d4,d4
	lea	$fe0000,a3
	lea	(a3,d4.w),a3

	move.l	d0,(a1)+
	move.l	d1,(a1)

	moveq	#4-1,d6

	asl.w	#4,d0
	ext.l	d0
	asl.l	#8,d0
	asl.w	#4,d1
	ext.l	d1
	asl.l	#8,d1
	moveq	#0,d4
	moveq	#0,d5
	lea	sprpositbl(a1),a2
?loop:
	movem.l	d4-d5,-(sp)
	swap	d4
	swap	d5
	subi.w	#$38,d5
	move.w	d5,(a3)+
	addi.w	#$38,d5
	move.w	d4,(a3)+

	add.w	d2,d4
	add.w	d3,d5
	move.w	d5,(a2)+	;xposi(a1)
	move.w	d4,(a2)+	;yposi(a1)
	movem.l	(sp)+,d4-d5
	add.l	d0,d4
	add.l	d1,d5
	addq.w	#2,a2
	dbra	d6,?loop
?end:
	rts
;------------------------------------------------------------------------------
patachg:
	dc.w	patachg0-patachg,patachg1-patachg
patachg0:
	dc.b	04-1	;timer
	dc.b	02,01,00,-2,01
patachg1:
	dc.b	04-1	;timer
	dc.b	00,01,02,-2,01
;;;	even
;------------------------------------------------------------------------------
patapat:
	dc.w	patasp00-patapat
	dc.w	patasp01-patapat
	dc.w	patasp02-patapat
patasp00:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$08

	spno	$f8,$05,$0000,$c0
	spno	$f8,$05,$0000,$d0
	spno	$f8,$05,$0000,$e0
	spno	$f8,$05,$0000,$f0
	spno	$f8,$05,$0000,$00
	spno	$f8,$05,$0000,$10
	spno	$f8,$05,$0000,$20
	spno	$f8,$05,$0000,$30

patasp01:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

patasp02:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$08

	spno	$f8,$05,$0000,$c0
	spno	$08,$05,$0000,$c0
	spno	$18,$05,$0000,$c0
	spno	$28,$05,$0000,$c0
	spno	$f8,$05,$0000,$30
	spno	$08,$05,$0000,$30
	spno	$18,$05,$0000,$30
	spno	$28,$05,$0000,$30

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
