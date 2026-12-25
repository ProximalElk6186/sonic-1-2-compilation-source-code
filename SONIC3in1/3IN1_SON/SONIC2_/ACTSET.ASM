;	addsym
	nolist
	include	"equ.lib"
*** yama ************************************************************************
	include	"y_equ.lib"
*********************************************************************************
	include "macro.lib"
	list

	section	code

	xdef	actsetchk,actwkchk,actwkchk2
	xref	asettbl

asetsize	equ	6

*	globals	on

;------------------------------------------------------------------------------
actsetchk:
	moveq	#0,d0
	move.b	actset_rno,d0
	move.w	actsetchk_tbl(pc,d0.w),d0
	jmp	actsetchk_tbl(pc,d0.w)
actsetchk_tbl:
	dc.w	actsetinit-actsetchk_tbl
	dc.w	actset-actsetchk_tbl
	dc.w	actsetd-actsetchk_tbl
actsetinit:
	addq.b	#word,actset_rno
	move.w	stageno,d0
*	tst.w	dualmode		; dual mode check
*	beq.s	.jumpd
*	cmpi.b	#$0c,stageno
*	bne.s	.jumpd
*	andi.w	#$00ff,d0
*	addi.w	#$300,d0
*.jumpd:
	ror.b	#1,d0
	lsr.w	#6,d0
	lea	asettbl,a0
	movea.l	a0,a1
	adda.w	(a0,d0.w),a0
	tst.w	dualmode		; dual mode check
	beq.s	.jumpd2
	cmpi.b	#$0c,stageno
	bne.s	.jumpd2
	lea	asettbl030,a0
	tst.b	stageno+1
	beq.s	.jumpd2
	lea	asettbl031,a0
.jumpd2:
	move.l	a0,asetadr
	move.l	a0,asetadr2
	move.l	a0,asetadrf
	move.l	a0,asetadrf2

	lea	flagworkcnt,a2
	move.w	#$0101,(a2)+
	move.w	#$17e/4-1,d0
.loop0:
	clr.l	(a2)+
	dbra	d0,.loop0

	lea	flagworkcnt,a2
	moveq	#0,d2
	move.w	scra_h_posit,d6
	subi.w	#$0080,d6
	bcc.s	.jump0
	moveq	#0,d6
.jump0:
	andi.w	#$ff80,d6
	movea.l	asetadr,a0
.loop:
	cmp.w	(a0),d6
	bls.s	.jump
	tst.b	2(a0)
	bpl.s	.jump1
	move.b	(a2),d2			*flagworkcnt
	addq.b	#1,(a2)
.jump1:
	addq.w	#asetsize,a0
	bra.s	.loop
.jump:
	move.l	a0,asetadr
	move.l	a0,asetadrf

	movea.l	asetadr2,a0
	subi.w	#$0080,d6
	bcs.s	.jump2
.loop2:
	cmp.w	(a0),d6
	bls.s	.jump2
	tst.b	2(a0)
	bpl.s	.jump3
	addq.b	#1,1(a2)
.jump3:
	addq.w	#asetsize,a0
	bra.s	.loop2
.jump2:
	move.l	a0,asetadr2
	move.l	a0,asetadrf2

	move.w	#-1,asetposi
	move.w	#-1,asetposi2

	tst.w	dualmode		; dual mode check
	beq.s	actset
	addq.b	#word,actset_rno
	bra.w	actsetdinit
actset:
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	move.w	d1,scrahposit		;scrolla h frame out position

	lea	flagworkcnt,a2
	moveq	#0,d2
	move.w	scra_h_posit,d6
	andi.w	#$ff80,d6
	cmp.w	asetposi,d6
	beq.w	actsetend
	bge.s	rightcheck
leftcheck:
	move.w	d6,asetposi
	movea.l	asetadr2,a0
	subi.w	#$080,d6
	bcs.s	.jump
.loop:
	cmp.w	-asetsize(a0),d6
*	bgt.s	.jump
	bge.s	.jump
	subq.w	#asetsize,a0
	tst.b	2(a0)
	bpl.s	.jump1
	subq.b	#1,1(a2)
	move.b	1(a2),d2		*flagworkcnt
.jump1:
	bsr.w	actnoset
	bne.s	.jump0
.jump00:
	subq.w	#asetsize,a0
	bra.s	.loop
.jump0:
	tst.b	2(a0)
	bpl.s	.jump000
	addq.b	#1,1(a2)
.jump000:
	addq.w	#asetsize,a0
.jump:
	move.l	a0,asetadr2

	movea.l	asetadr,a0
	addi.w	#$0280+$0080,d6
.loop2:
	cmp.w	-asetsize(a0),d6
	bgt.s	.jump2
*	bge.s	.jump2
	tst.b	2-asetsize(a0)
	bpl.s	.jump3
	subq.b	#1,(a2)
.jump3:
	subq.w	#asetsize,a0
	bra.s	.loop2
.jump2:
	move.l	a0,asetadr
	rts
rightcheck:
	move.w	d6,asetposi
	movea.l	asetadr,a0
	addi.w	#$0280,d6
.loop:
	cmp.w	(a0),d6
*	bcs.s	.jump
	bls.s	.jump
	tst.b	2(a0)
	bpl.s	.jump1
	move.b	(a2),d2			*flagworkcnt
	addq.b	#1,(a2)
.jump1:
	bsr.w	actnoset
	beq.s	.loop
.jump:
	move.l	a0,asetadr

	movea.l	asetadr2,a0
	subi.w	#$0080+$0280,d6
	bcs.s	.jump2
.loop2:
	cmp.w	(a0),d6
*	bcs.s	.jump2
	bls.s	.jump2
	tst.b	2(a0)
	bpl.s	.jump3
	addq.b	#1,1(a2)
.jump3:
	addq.w	#asetsize,a0
	bra.s	.loop2
.jump2:
	move.l	a0,asetadr2
actsetend:
	rts

;------------------------------------------------------------------------------
actsetdinit:
	moveq	#-1,d0
	move.l	d0,actsetno
	move.l	d0,actsetno+4
	move.l	d0,actsetno+8
	move.l	d0,actsetno+12

	move.w	#0,asetposi
	move.w	#0,asetposi2

	lea	flagworkcnt,a2
	move.w	(a2),flagworkcnt2
	moveq	#0,d2
	lea	flagworkcnt,a5
	lea	asetadr,a4
	lea	actsetno1,a1
	lea	actsetno2,a6
	moveq	#-2,d6
	bsr.w	rightcheckd
	lea	actsetno1,a1
	moveq	#-1,d6
	bsr.w	rightcheckd
	lea	actsetno1,a1
	moveq	#0,d6
	bsr.w	rightcheckd

	lea	flagworkcnt2,a5
	lea	asetadrf,a4
	lea	actsetno2,a1
	lea	actsetno1,a6
	moveq	#-2,d6
	bsr.w	rightcheckd
	lea	actsetno2,a1
	moveq	#-1,d6
	bsr.w	rightcheckd
	lea	actsetno2,a1
	moveq	#0,d6
	bsr.w	rightcheckd

;------------------------------------------------------------------------------
actsetd:
	move.w	scra_h_posit,d1
*	subi.w	#$0100,d1
	andi.w	#$ff00,d1
	move.w	d1,scrahposit		;scrolla h frame out position

	move.w	sc2a_h_posit,d1
*	subi.w	#$0100,d1
	andi.w	#$ff00,d1
	move.w	d1,sc2ahposit		;scrolla h frame out position

	move.b	scra_h_posit,d6
	andi.w	#$00ff,d6
	move.w	asetposi,d0
	cmp.w	asetposi,d6
	beq.s	.jump
	move.w	d6,asetposi
	lea	flagworkcnt,a5
	lea	asetadr,a4
	lea	actsetno1,a1
	lea	actsetno2,a6
	bsr.s	actsetdsub
.jump:
	move.b	sc2a_h_posit,d6
	andi.w	#$00ff,d6
	move.w	asetposi2,d0
	cmp.w	asetposi2,d6
	beq.s	.jump2
	move.w	d6,asetposi2
	lea	flagworkcnt2,a5
	lea	asetadrf,a4
	lea	actsetno2,a1
	lea	actsetno1,a6
	bsr.s	actsetdsub
.jump2:
*	move.w	flagworkcnt,debugwork+0
*	move.w	flagworkcnt2,debugwork+2
	rts
actsetdsub:
	lea	flagworkcnt,a2
	moveq	#0,d2
	cmp.w	d0,d6
	beq.w	actsetend
	bge.w	rightcheckd
leftcheckd:
*	subq.w	#$01,d6
*	bcs.s	.jump
	move.b	2(a1),d2
	move.b	1(a1),2(a1)
	move.b	(a1),1(a1)
	move.b	d6,(a1)

	cmp.b	(a6),d2
	beq.s	.jump1
	cmp.b	1(a6),d2
	beq.s	.jump1
	cmp.b	2(a6),d2
	beq.s	.jump1
	bsr.w	actsetframeout
	bra.s	.jump2
.jump1:
	bsr.w	actsetfreechk
.jump2:
	bsr.w	actsetnochk
	bne.s	.jump30

	movea.l	4(a4),a0		;asetadr2,a0
*	subq.w	#$01,d6
*	bcs.s	.jump
.loop20:
	cmp.b	-asetsize(a0),d6
	bne.s	.jump20
	tst.b	2-asetsize(a0)
	bpl.s	.jump21
	subq.b	#1,1(a5)
.jump21:
	subq.w	#asetsize,a0
	bra.s	.loop20
.jump20:
	move.l	a0,4(a4)		;asetadr2
	bra.s	.jump
.jump30:
	movea.l	4(a4),a0		;asetadr2,a0
*	subq.w	#$01,d6
*	bcs.s	.jump6
	move.b	d6,(a1)
.loop:
	cmp.b	-asetsize(a0),d6
	bne.s	.jump6
	subq.w	#asetsize,a0
	tst.b	2(a0)
	bpl.s	.jump3
	subq.b	#1,1(a5)
	move.b	1(a5),d2		*flagworkcnt
.jump3:
	bsr.w	actnoset2
	bne.s	.jump4
	subq.w	#asetsize,a0
	bra.s	.loop
.jump4:
	tst.b	2(a0)
	bpl.s	.jump5
	addq.b	#1,1(a5)
.jump5:
	addq.w	#asetsize,a0
.jump6:
	move.l	a0,4(a4)		;asetadr2

.jump:
	movea.l	(a4),a0			;asetadr,a0
	addq.w	#$0003,d6
.loop2:
	cmp.b	-asetsize(a0),d6
	bne.s	.jump8
	tst.b	2-asetsize(a0)
	bpl.s	.jump7
	subq.b	#1,(a5)
.jump7:
	subq.w	#asetsize,a0
	bra.s	.loop2
.jump8:
	move.l	a0,(a4)			;asetadr
	rts
rightcheckd:
	addq.w	#$02,d6
	move.b	(a1),d2
	move.b	1(a1),(a1)
	move.b	2(a1),1(a1)
	move.b	d6,2(a1)

	cmp.b	(a6),d2
	beq.s	.jump1
	cmp.b	1(a6),d2
	beq.s	.jump1
	cmp.b	2(a6),d2
	beq.s	.jump1
	bsr.w	actsetframeout
	bra.s	.jump2
.jump1:
	bsr.w	actsetfreechk
.jump2:
	bsr.w	actsetnochk
	bne.s	.jump30
	movea.l	(a4),a0			;asetadr,a0
*	addq.w	#$02,d6
.loop20:
	cmp.b	(a0),d6
	bne.s	.jump20
	tst.b	2(a0)
	bpl.s	.jump21
	addq.b	#1,(a5)
.jump21:
	addq.w	#asetsize,a0
	bra.s	.loop20
.jump20:
	move.l	a0,(a4)			;asetadr
	bra.s	.jump

.jump30:
	movea.l	(a4),a0			;asetadr,a0
*	addq.w	#$02,d6
	move.b	d6,(a1)
.loop:
	cmp.b	(a0),d6
	bne.s	.jump4
	tst.b	2(a0)
	bpl.s	.jump3
	move.b	(a5),d2			*flagworkcnt
	addq.b	#1,(a5)
.jump3:
	bsr.w	actnoset2
	beq.s	.loop
.jump4:
	move.l	a0,(a4)			;asetadr
.jump:
	movea.l	4(a4),a0		;asetadr2,a0
	subq.w	#3,d6
	bcs.s	.jump6
.loop2:
	cmp.b	(a0),d6
	bne.s	.jump6
	tst.b	2(a0)
	bpl.s	.jump5
	addq.b	#1,1(a5)
.jump5:
	addq.w	#asetsize,a0
	bra.s	.loop2
.jump6:
	move.l	a0,4(a4)		;asetadr2
actsetdend:
	rts

;------------------------------------------------------------------------------
actsetnochk:
	move.l	a1,-(sp)
	lea	actsetno,a1
	cmp.b	(a1)+,d6
	beq.s	.jump
	cmp.b	(a1)+,d6
	beq.s	.jump
	cmp.b	(a1)+,d6
	beq.s	.jump
	cmp.b	(a1)+,d6
	beq.s	.jump
	cmp.b	(a1)+,d6
	beq.s	.jump
	cmp.b	(a1)+,d6
	beq.s	.jump
	moveq	#1,d0
.jump:
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
actsetfreechk:
	lea	actsetno,a1
	lea	actwk38,a3
	tst.b	(a1)+
	bmi.s	.jump
	lea	actwk44,a3
	tst.b	(a1)+
	bmi.s	.jump
	lea	actwk50,a3
	tst.b	(a1)+
	bmi.s	.jump
	lea	actwk5c,a3
	tst.b	(a1)+
	bmi.s	.jump
	lea	actwk68,a3
	tst.b	(a1)+
	bmi.s	.jump
	lea	actwk74,a3
	tst.b	(a1)+
	bmi.s	.jump
	nop
	nop
.jump:
	subq.w	#1,a1
*	move.b	d6,-(a1)
	rts
;------------------------------------------------------------------------------
actsetframeout:
	lea	actsetno,a1
	lea	actwk38,a3
	cmp.b	(a1)+,d2
	beq.s	.frameout1
	lea	actwk44,a3
	cmp.b	(a1)+,d2
	beq.s	.frameout1
	lea	actwk50,a3
	cmp.b	(a1)+,d2
	beq.s	.frameout1
	lea	actwk5c,a3
	cmp.b	(a1)+,d2
	beq.s	.frameout1
	lea	actwk68,a3
	cmp.b	(a1)+,d2
	beq.s	.frameout1
	lea	actwk74,a3
	cmp.b	(a1)+,d2
	beq.s	.frameout1
	nop
	nop

.frameout1:
	move.b	#-1,-(a1)
	movem.l	a1/a3,-(sp)
	moveq	#0,d1
	moveq	#12-1,d2
.frameoutloop:
	tst.b	(a3)
	beq.s	.frameout3
	movea.l	a3,a1
*	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a1),d0
	beq.s	.frameout2
	bclr.b	#7,2(a2,d0.w)
.frameout2:
	moveq	#actwide/4-1,d0
.frameoutloop2
	move.l	d1,(a1)+
	dbra	d0,.frameoutloop2
.frameout3:
	lea	actwide(a3),a3
	dbra	d2,.frameoutloop
	moveq	#0,d2
	movem.l	(sp)+,a1/a3
	rts
;------------------------------------------------------------------------------
actnoset:
	tst.b	2(a0)
	bpl.s	.jump2
*	tst.b	2(a2,d2.w)
*	bmi.s	.jump2
	bset.b	#7,2(a2,d2.w)
	beq.s	.jump2
	addq.w	#asetsize,a0
	moveq	#0,d0
	rts
.jump2:
	bsr.w	actwkchk
	bne.s	.worknai
	move.w	(a0)+,xposi(a1)
	move.w	(a0)+,d0
	bpl.s	.jump3
	move.b	d2,cdsts(a1)
.jump3:
	move.w	d0,d1
	andi.w	#$0fff,d0
	move.w	d0,yposi(a1)
	rol.w	#3,d1
	andi.b	#$03,d1
	move.b	d1,actflg(a1)
	move.b	d1,cddat(a1)

*	move.b	(a0)+,d0
*	bpl.s	.jump3
*	andi.b	#$7f,d0
*	move.b	d2,cdsts(a1)
*.jump3:
*	move.b	d0,actno(a1)
	move.b	(a0)+,actno(a1)
	move.b	(a0)+,userflag(a1)
	moveq	#0,d0
.worknai:
	rts
;------------------------------------------------------------------------------
actnoset2:
	tst.b	2(a0)
	bpl.s	.jump
	bset.b	#7,2(a2,d2.w)
	beq.s	.jump
	addq.w	#asetsize,a0
	moveq	#0,d0
	rts
.jump:
	btst.b	#4,2(a0)
	beq.s	.jump1
	bsr.w	actwkchk
	bne.s	.worknai
	bra.s	.jump2
.jump1:
	bsr.w	actwkchk3
	bne.s	.worknai
.jump2:
	move.w	(a0)+,xposi(a1)
	move.w	(a0)+,d0
	bpl.s	.jump3
	move.b	d2,cdsts(a1)
.jump3:
	move.w	d0,d1
	andi.w	#$0fff,d0
	move.w	d0,yposi(a1)
	rol.w	#3,d1
	andi.b	#$03,d1
	move.b	d1,actflg(a1)
	move.b	d1,cddat(a1)
*	move.b	(a0)+,d0
*	bpl.s	.jump3
*	andi.b	#$7f,d0
* 	move.b	d2,cdsts(a1)
*.jump3:
*	move.b	d0,actno(a1)
	move.b	(a0)+,actno(a1)
	move.b	(a0)+,userflag(a1)
	moveq	#0,d0
.worknai:
	rts
;------------------------------------------------------------------------------
actwkchk:
;z=0:ok	z=1:no
	lea	actwk10,a1
	move.w	#96-1+16,d0
	tst.w	dualmode		; dual mode check
	beq.s	.jumpd
	move.w	#40-1,d0
.jumpd:
.loop:
	tst.b	(a1)			;actno
	beq.s	.jump
	lea	actwide(a1),a1
	dbra	d0,.loop
.jump:
	rts
;------------------------------------------------------------------------------
actwkchk2:
;z=0:ok	z=1:no
	movea.l	a0,a1
	move.w	#(actwk10&$ffff)+actwide*(96+16),d0
	sub.w	a0,d0
	lsr.w	#6,d0
	subq.w	#1,d0
	bcs.s	.jump
.loop:
	tst.b	(a1)			;actno
	beq.s	.jump
	lea	actwide(a1),a1
	dbra	d0,.loop
.jump:
	rts
;------------------------------------------------------------------------------
actwkchk3:
;z=0:ok	z=1:no
	movea.l	a3,a1
	move.w	#12-1,d0
.loop:
	tst.b	(a1)			;actno
	beq.s	.jump
	lea	actwide(a1),a1
	dbra	d0,.loop
.jump:
	rts
;------------------------------------------------------------------------------
norv		equ	$0000		* no revers
lrrv		equ	$2000		* left&right revers
udrv		equ	$4000		* up&down revers
alrv		equ	$6000		* all revers
dual		equ	$1000		* dual mode
nflag		equ	$0000		* no flag
sflag		equ	$8000		* set flag

rollj		equ	$01
acoli		equ	$04
bcoli		equ	$08

nnaav		equ	$00
nnabv		equ	$08
nnbav		equ	$10
nnbbv		equ	$18
npaav		equ	$20
npabv		equ	$28
npbav		equ	$30
npbbv		equ	$38
pnaav		equ	$40
pnabv		equ	$48
pnbav		equ	$50
pnbbv		equ	$58
ppaav		equ	$60
ppabv		equ	$68
ppbav		equ	$70
ppbbv		equ	$78

nnaah		equ	$04
nnabh		equ	$0c
nnbah		equ	$14
nnbbh		equ	$1c
npaah		equ	$24
npabh		equ	$2c
npbah		equ	$34
npbbh		equ	$3c
pnaah		equ	$44
pnabh		equ	$4c
pnbah		equ	$54
pnbbh		equ	$5c
ppaah		equ	$64
ppabh		equ	$6c
ppbah		equ	$74
ppbbh		equ	$7c

	include	"zone03act.lib"
;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
