;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	fcol,scdcnv,scdchk,scdchk_r,scdchk_fast
	xref	scddirtbl,scdtblwk,scdtblwk2,scdtbl

*	globals	on

updotmax	equ	-14
downdotmax	equ	14
downdotmax_lr	equ	14		;08
jumpdotmax	equ	14

;hitcolflagb	equ	15		; hit colition flag
;rideonflagb	equ	14		; ride on flag check
;hitcolflag	equ	13		; hit colition flag
;rideonflag	equ	12		; ride on flag check
;udrevers	equ	11		; block up&down revers
;lrrevers	equ	10		; block left&right revers

fcolflag	equ	$38		;1: foot colition flag

;sprvo		equ	$1c		;1: v_offset
;sprho		equ	$1d		;1: h_offset
;sprvs		equ	$1e		;1: v_size
;sprhs		equ	$1f		;1: h_size
;------------------------------------------------------------------------------
;	foot colition
;
fcol:
	move.l	#zonescdwk,scdadr
	cmpi.b	#rideonflag,rideonwk(a0)
	beq.s	.jump1
	move.l	#zonescdwkb,scdadr
.jump1:
*	moveq	#rideonflag,d5		; ride on flag
	move.b	rideonwk(a0),d5

	btst.b	#cd_rideon,cddat(a0)
	beq.s	.jump
	moveq	#0,d0
	move.b	d0,dirstk
	move.b	d0,dirstk+2
	rts
.jump:
	moveq	#3,d0
	move.b	d0,dirstk
	move.b	d0,dirstk+2
	move.b	direc(a0),d0
	addi.b	#$20,d0
	bpl.s	.jump3
	move.b	direc(a0),d0
	bpl.s	.jump2
	subq.b	#1,d0
.jump2:
 	addi.b	#$20,d0
	bra.s	.jump5
.jump3:
	move.b	direc(a0),d0
	bpl.s	.jump4
	addq.b	#1,d0
.jump4:
 	addi.b	#$20-1,d0
.jump5:
	andi.b	#$c0,d0
	cmpi.b	#$40,d0
	beq.w	fcol_l
	cmpi.b	#$80,d0
	beq.w	fcol_u
	cmpi.b	#$c0,d0
	beq.w	fcol_r
* down check
fcol_d:
* down right check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d2			; yposi
	move.b	sprhs(a0),d0
	ext.w	d0
	add.w	d0,d3			; xposi
	lea	dirstk,a4
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	move.w	d1,-(sp)
* down left check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d2			; yposi
	move.b	sprhs(a0),d0
	ext.w	d0
	neg.w	d0
	add.w	d0,d3			; xposi
	lea	dirstk+2,a4
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	;
	move.w	(sp)+,d0
	bsr.w	dirchk
	tst.w	d1
	beq.s	.end
	bpl.s	.down
.up:
	cmpi.w	#updotmax,d1
	blt.s	.end
	add.w	d1,yposi(a0)
.end:
	rts
.down:
	move.b	xspeed(a0),d0
	bpl.s	.down1
	neg.b	d0
.down1:
	addq.b	#4,d0
	cmpi.b	#downdotmax,d0
	bcs.s	.down3
	move.b	#downdotmax,d0
.down3:
	cmp.b	d0,d1
	bgt.s	.downmove

*	cmpi.w	#downdotmax,d1
*	bgt.s	.downmove
.down2:
	add.w	d1,yposi(a0)
	rts
.downmove:
	tst.b	fcolflag(a0)
	bne.s	.down2
	bset.b	#cd_jump,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	move.b	#1,mstno+1(a0)
	rts

dirchk:
	move.b	dirstk+2,d2
	cmp.w	d0,d1
	ble.s	.jump		*>=
	move.b	dirstk+0,d2
	move.w	d0,d1
.jump:
	btst.l	#0,d2
	bne.s	.jump2
	move.b	d2,d0
	sub.b	direc(a0),d0
	bpl.s	.jump1
	neg.b	d0
.jump1:
	cmpi.b	#$20,d0
	bcc.s	.jump2
	move.b	d2,direc(a0)

*	cmpa.w	#playerwk,a0
*	bne.s	.end
*	move.b	playerwk+direc,debugwork+0
*	move.b	dirstk+0,debugwork+2
*	move.b	dirstk+2,debugwork+3
	rts
.jump2:
	move.b	direc(a0),d2
	addi.b	#$20,d2
	andi.b	#$c0,d2
	move.b	d2,direc(a0)

*	cmpa.w	#playerwk,a0
*	bne.s	.end
*	move.b	playerwk+direc,debugwork+1
*	move.b	dirstk+0,debugwork+2
*	move.b	dirstk+2,debugwork+3
*.end:
	rts

* right check
fcol_r:
* right up check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprhs(a0),d0
	ext.w	d0
	neg.w	d0
	add.w	d0,d2			; yposi
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d3			; xposi
	lea	dirstk,a4
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk_r
	move.w	d1,-(sp)
* right down check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprhs(a0),d0
	ext.w	d0
	add.w	d0,d2			; yposi
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d3			; xposi
	lea	dirstk+2,a4
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk_r
	move.w	(sp)+,d0
	bsr.w	dirchk
	tst.w	d1
	beq.s	.end
	bpl.s	.down
.up:
	cmpi.w	#updotmax,d1
	blt.s	.end
	add.w	d1,xposi(a0)
.end:
	rts
.down:
	move.b	yspeed(a0),d0
	bpl.s	.down1
	neg.b	d0
.down1:
	addq.b	#4,d0
	cmpi.b	#downdotmax,d0
	bcs.s	.down3
	move.b	#downdotmax,d0
.down3:
	cmp.b	d0,d1
	bgt.s	.downmove

*	cmpi.w	#downdotmax_lr,d1
*	bgt.s	.downmove
.down2:
	add.w	d1,xposi(a0)
	rts
.downmove:
	tst.b	fcolflag(a0)
	bne.s	.down2
	bset.b	#cd_jump,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	move.b	#1,mstno+1(a0)
	rts

* up check
fcol_u:
* up right check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprvs(a0),d0
	ext.w	d0
	sub.w	d0,d2			; yposi
	eori.w	#$000f,d2
	move.b	sprhs(a0),d0
	ext.w	d0
	add.w	d0,d3			; xposi
	lea	dirstk,a4
	move.w	#-16,a3
	move.w	#$0800,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	move.w	d1,-(sp)
* up left check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprvs(a0),d0
	ext.w	d0
	sub.w	d0,d2			; yposi
	eori.w	#$000f,d2
	move.b	sprhs(a0),d0
	ext.w	d0
	sub.w	d0,d3			; xposi
	lea	dirstk+2,a4
	move.w	#-16,a3
	move.w	#$0800,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	move.w	(sp)+,d0
	bsr.w	dirchk
	tst.w	d1
	beq.s	.end
	bpl.s	.down
.up:
	cmpi.w	#updotmax,d1
	blt.s	.end
	sub.w	d1,yposi(a0)
.end:
	rts
.down:
	move.b	xspeed(a0),d0
	bpl.s	.down1
	neg.b	d0
.down1:
	addq.b	#4,d0
	cmpi.b	#downdotmax,d0
	bcs.s	.down3
	move.b	#downdotmax,d0
.down3:
	cmp.b	d0,d1
	bgt.s	.downmove

*	cmpi.w	#downdotmax,d1
*	bgt.s	.downmove
.down2:
	sub.w	d1,yposi(a0)
	rts
.downmove:
	tst.b	fcolflag(a0)
	bne.s	.down2
	bset.b	#cd_jump,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	move.b	#1,mstno+1(a0)
	rts
* left check
fcol_l:
* left up check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprhs(a0),d0
	ext.w	d0
	sub.w	d0,d2			; yposi
	move.b	sprvs(a0),d0
	ext.w	d0
	sub.w	d0,d3			; xposi
	eori.w	#$000f,d3
	lea	dirstk,a4
	move.w	#-16,a3
	move.w	#$0400,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk_r
	move.w	d1,-(sp)
* left down check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprhs(a0),d0
	ext.w	d0
	add.w	d0,d2			; yposi
	move.b	sprvs(a0),d0
	ext.w	d0
	sub.w	d0,d3			; xposi
	eori.w	#$000f,d3
	lea	dirstk+2,a4
	move.w	#-16,a3
	move.w	#$0400,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk_r
	move.w	(sp)+,d0
	bsr.w	dirchk
	tst.w	d1
	beq.s	.end
	bpl.s	.down
.up:
	cmpi.w	#updotmax,d1
	blt.s	.end
	sub.w	d1,xposi(a0)
.end:
	rts
.down:
	move.b	yspeed(a0),d0
	bpl.s	.down1
	neg.b	d0
.down1:
	addq.b	#4,d0
	cmpi.b	#downdotmax,d0
	bcs.s	.down3
	move.b	#downdotmax,d0
.down3:
	cmp.b	d0,d1
	bgt.s	.downmove

*	cmpi.w	#downdotmax_lr,d1
*	bgt.s	.downmove
.down2:
	sub.w	d1,xposi(a0)
	rts
.downmove:
	tst.b	fcolflag(a0)
	bne.s	.down2
	bset.b	#cd_jump,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	move.b	#1,mstno+1(a0)
	rts


* scrolla map address calcu subroutine
*	in	d2 = yposi
*		d3 = xposi
*	out	a1 = scroll map work address
*	break	d0,d1	*nothing
scramapad:
	move.w	d2,d0			; yposi
	add.w	d0,d0
	andi.w	#$0f00,d0
	move.w	d3,d1			; xposi
	lsr.w	#3,d1
	move.w	d1,d4
	lsr.w	#4,d1
	andi.w	#$007f,d1
	add.w	d1,d0
	moveq	#-1,d1			; $ffffffff
	clr.w	d1
	lea	mapwka,a1
	move.b	(a1,d0.w),d1
	add.w	d1,d1
	move.w	.tbl(pc,d1.w),d1
*	lsl.w	#7,d1
	;
	move.w	d2,d0			; yposi
	andi.w	#$0070,d0
	add.w	d0,d1
	andi.w	#$000e,d4
	add.w	d4,d1
	move.l	d1,a1
	rts
.tbl:
	dc.w	$00*$80,$01*$80,$02*$80,$03*$80,$04*$80,$05*$80,$06*$80,$07*$80
	dc.w	$08*$80,$09*$80,$0a*$80,$0b*$80,$0c*$80,$0d*$80,$0e*$80,$0f*$80
	dc.w	$10*$80,$11*$80,$12*$80,$13*$80,$14*$80,$15*$80,$16*$80,$17*$80
	dc.w	$18*$80,$19*$80,$1a*$80,$1b*$80,$1c*$80,$1d*$80,$1e*$80,$1f*$80
	dc.w	$20*$80,$21*$80,$22*$80,$23*$80,$24*$80,$25*$80,$26*$80,$27*$80
	dc.w	$28*$80,$29*$80,$2a*$80,$2b*$80,$2c*$80,$2d*$80,$2e*$80,$2f*$80
	dc.w	$30*$80,$31*$80,$32*$80,$33*$80,$34*$80,$35*$80,$36*$80,$37*$80
	dc.w	$38*$80,$39*$80,$3a*$80,$3b*$80,$3c*$80,$3d*$80,$3e*$80,$3f*$80
	dc.w	$40*$80,$41*$80,$42*$80,$43*$80,$44*$80,$45*$80,$46*$80,$47*$80
	dc.w	$48*$80,$49*$80,$4a*$80,$4b*$80,$4c*$80,$4d*$80,$4e*$80,$4f*$80
	dc.w	$50*$80,$51*$80,$52*$80,$53*$80,$54*$80,$55*$80,$56*$80,$57*$80
	dc.w	$58*$80,$59*$80,$5a*$80,$5b*$80,$5c*$80,$5d*$80,$5e*$80,$5f*$80
	dc.w	$60*$80,$61*$80,$62*$80,$63*$80,$64*$80,$65*$80,$66*$80,$67*$80
	dc.w	$68*$80,$69*$80,$6a*$80,$6b*$80,$6c*$80,$6d*$80,$6e*$80,$6f*$80
	dc.w	$70*$80,$71*$80,$72*$80,$73*$80,$74*$80,$75*$80,$76*$80,$77*$80
	dc.w	$78*$80,$79*$80,$7a*$80,$7b*$80,$7c*$80,$7d*$80,$7e*$80,$7f*$80
	dc.w	$80*$80,$81*$80,$82*$80,$83*$80,$84*$80,$85*$80,$86*$80,$87*$80
	dc.w	$88*$80,$89*$80,$8a*$80,$8b*$80,$8c*$80,$8d*$80,$8e*$80,$8f*$80
	dc.w	$90*$80,$91*$80,$92*$80,$93*$80,$94*$80,$95*$80,$96*$80,$97*$80
	dc.w	$98*$80,$99*$80,$9a*$80,$9b*$80,$9c*$80,$9d*$80,$9e*$80,$9f*$80
	dc.w	$a0*$80,$a1*$80,$a2*$80,$a3*$80,$a4*$80,$a5*$80,$a6*$80,$a7*$80
	dc.w	$a8*$80,$a9*$80,$aa*$80,$ab*$80,$ac*$80,$ad*$80,$ae*$80,$af*$80
	dc.w	$b0*$80,$b1*$80,$b2*$80,$b3*$80,$b4*$80,$b5*$80,$b6*$80,$b7*$80
	dc.w	$b8*$80,$b9*$80,$ba*$80,$bb*$80,$bc*$80,$bd*$80,$be*$80,$bf*$80
	dc.w	$c0*$80,$c1*$80,$c2*$80,$c3*$80,$c4*$80,$c5*$80,$c6*$80,$c7*$80
	dc.w	$c8*$80,$c9*$80,$ca*$80,$cb*$80,$cc*$80,$cd*$80,$ce*$80,$cf*$80
	dc.w	$d0*$80,$d1*$80,$d2*$80,$d3*$80,$d4*$80,$d5*$80,$d6*$80,$d7*$80
	dc.w	$d8*$80,$d9*$80,$da*$80,$db*$80,$dc*$80,$dd*$80,$de*$80,$df*$80
	dc.w	$e0*$80,$e1*$80,$e2*$80,$e3*$80,$e4*$80,$e5*$80,$e6*$80,$e7*$80
	dc.w	$e8*$80,$e9*$80,$ea*$80,$eb*$80,$ec*$80,$ed*$80,$ee*$80,$ef*$80
	dc.w	$f0*$80,$f1*$80,$f2*$80,$f3*$80,$f4*$80,$f5*$80,$f6*$80,$f7*$80
	dc.w	$f8*$80,$f9*$80,$fa*$80,$fb*$80,$fc*$80,$fd*$80,$fe*$80,$ff*$80

* scroll colition data check subroutine
*	in	d2 = yposi
*		d3 = xposi
*	out	d1 = kuikomi/atarinasi data
*	break	d0,a1
*a3 = 16 or -16
*d6 = 0 or $1000
scdchk:
	bsr.w	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$03ff,d0
	beq.s	.end
	btst.l	d5,d4			; colition flag check
	bne.s	.jump
.end:
	add.w	a3,d2
	bsr.w	scdchk2
	sub.w	a3,d2
	addi.w	#16,d1
	rts
.jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.s	.end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d3,d1			; xposi
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.s	.jump2
	not.w	d1
	neg.b	(a4)
.jump2:
	btst.l	#udrevers,d4		; block up&down revers check
	beq.s	.jump6
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
.jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#udrevers,d4		; block up&down revers check
	beq.s	.jump3
	neg.w	d0
.jump3:
	tst.w	d0
	beq.s	.end
	bmi.s	.jump4
	cmpi.b	#$10,d0
	beq.s	.jump5
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
.jump4:
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	.end
.jump5:
	sub.w	a3,d2
	bsr.w	scdchk2
	add.w	a3,d2
	subi.w	#16,d1
	rts
scdchk2:
	bsr.w	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$03ff,d0
	beq.s	.end
	btst.l	d5,d4			; colition flag check
	bne.s	.jump
.end:
	move.w	#15,d1
	move.w	d2,d0			; yposi
	andi.w	#15,d0
	sub.w	d0,d1
	rts
.jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.s	.end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d3,d1			; xposi
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.s	.jump2
	not.w	d1
	neg.b	(a4)
.jump2:
	btst.l	#udrevers,d4		; block up&down revers check
	beq.s	.jump6
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
.jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#udrevers,d4		; block up&down revers check
	beq.s	.jump3
	neg.w	d0
.jump3:
	tst.w	d0
	beq.s	.end
	bmi.s	.jump4
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
.jump4:
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	.end
	not.w	d1
	rts

scdchk_fast:
	bsr.w	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$03ff,d0
	beq.s	.end
	btst.l	d5,d4			; colition flag check
	bne.s	.jump
.end:
*	add.w	a3,d2
*	bsr.w	scdchk2
*	sub.w	a3,d2
*	addi.w	#16,d1
	move.w	#16,d1
	rts
.jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.s	.end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d3,d1			; xposi
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.s	.jump2
	not.w	d1
	neg.b	(a4)
.jump2:
	btst.l	#udrevers,d4		; block up&down revers check
	beq.s	.jump6
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
.jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#udrevers,d4		; block up&down revers check
	beq.s	.jump3
	neg.w	d0
.jump3:
	tst.w	d0
	beq.s	.end
	bmi.s	.jump4
	cmpi.b	#$10,d0
	beq.s	.jump5
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
.jump4:
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	.end
.jump5:
	sub.w	a3,d2
	bsr.w	scdchk2
	add.w	a3,d2
	subi.w	#16,d1
	rts

* scroll colition data check subroutine
*	in	d2 = yposi
*		d3 = xposi
*	out	d1 = kuikomi/atarinasi data
*	break	d0,a1
scdchk_r:
	bsr.w	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$03ff,d0
	beq.s	.end
	btst.l	d5,d4			; colition flag check
	bne.s	.jump
.end:
	add.w	a3,d3
	bsr.w	scdchk2_r
	sub.w	a3,d3
	addi.w	#16,d1
	rts
.jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.s	.end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d2,d1			; yposi
	btst.l	#udrevers,d4		; block up&down revers check
	beq.s	.jump2
	not.w	d1
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
.jump2:
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.s	.jump6
	neg.b	(a4)
.jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk2,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.s	.jump3
	neg.w	d0
.jump3:
	tst.w	d0
	beq.s	.end
	bmi.s	.jump4
	cmpi.b	#$10,d0
	beq.s	.jump5
	move.w	d3,d1			; xposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
.jump4:
	move.w	d3,d1			; xposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	.end
.jump5:
	sub.w	a3,d3
	bsr.w	scdchk2_r
	add.w	a3,d3
	subi.w	#16,d1
	rts
scdchk2_r:
	bsr.w	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$03ff,d0
	beq.s	.end
	btst.l	d5,d4			; colition flag check
	bne.s	.jump
.end:
	move.w	#15,d1
	move.w	d3,d0			; xposi
	andi.w	#15,d0
	sub.w	d0,d1
	rts
.jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.s	.end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d2,d1			; yposi
	btst.l	#udrevers,d4		; block up&down revers check
	beq.s	.jump2
	not.w	d1
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
.jump2:
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.s	.jump6
	neg.b	(a4)
.jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk2,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.s	.jump3
	neg.w	d0
.jump3:
	tst.w	d0
	beq.s	.end
	bmi.s	.jump4
	move.w	d3,d1			; xposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
.jump4:
	move.w	d3,d1			; xposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	.end
	not.w	d1
	rts


	ifne	0
	xref	scdtbl1		;,scdtbl3
	xref	scddirtbl	;,scddirtbl2
scdcnv:
	rts

	lea	scdtbl1,a1
	lea	scdtblwk,a2
	move.w	#$1000/2-1,d1
.loop:
	move.w	(a1)+,(a2)+
	dbra	d1,.loop

	lea	scdtblwk2,a2
	move.w	#$1000/2-1,d1
.loop2:
	move.w	(a1)+,(a2)+
	dbra	d1,.loop2

	lea	scddirtbl,a1
	lea	scddirtbl,a2
	move.w	#$100/2-1,d1
.loop3:
	move.w	(a1)+,(a2)+
	dbra	d1,.loop3
	rts
	endc

*	ifne	0
scdcnv:
*	nop
	rts
	lea	scdtbl,a1
	lea	scdtblwk,a2
	move.w	#$100-1,d3
.loop:
	moveq	#16,d5
	move.w	#16-1,d2
.loop0:
	moveq	#0,d4
	move.w	#16-1,d1
.loop2:
	move.w	(a1)+,d0
	lsr.l	d5,d0
	addx.w	d4,d4
	dbra	d1,.loop2
	move.w	d4,(a2)+
	suba.w	#$20,a1
	subq.w	#1,d5
	dbra	d2,.loop0
	adda.w	#$20,a1
	dbra	d3,.loop
*	rts
scdcnv2:
	lea	scdtblwk,a1
	lea	scdtblwk2,a2
	bsr.s	scdcnv2sub
	lea	scdtbl,a1
	lea	scdtblwk,a2
scdcnv2sub:
	move.w	#$20/2*$100-1,d3
.loop:
	moveq	#0,d2
	move.w	#16-1,d1
	move.w	(a1)+,d0
	beq.s	.jump4
	bmi.s	.minus
.loop2:
	lsr.w	#1,d0
	bcc.s	.jump2
	addq.b	#1,d2
.jump2:
	dbra	d1,.loop2
	bra.s	.jump5
.minus:
	cmpi.w	#$ffff,d0
	beq.s	.jump
.loop3:
	lsl.w	#1,d0
	bcc.s	.jump3
	subq.b	#1,d2
.jump3:
	dbra	d1,.loop3
	bra.s	.jump5
.jump:
	move.w	#$0010,d0
.jump4:
	move.w	d0,d2
.jump5:
	move.b	d2,(a2)+
	dbra	d3,.loop
	rts

*d0
*d1
*d2	yposi
*d3	xposi
*d4	yposi
*d5	xposi
*d6
*d7	action
*a0	action
*a1	scroll map
*a2
*a3
*a4
*a5
*a6

*	include	scdtbl.lib
*	endc
;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
03,d0
	add.w	d0,d0
	move.w	.tbl(pc,d0.w),colisize(a0)

	move.w	