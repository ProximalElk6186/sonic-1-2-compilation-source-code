;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	dircolm,dircolj,fastcol_d
	xdef	dircol_u,dircol_l2,dircol_r2,dircol_d,plycol_d,plycol_d2
	xdef	emycol_d,emycol_d2,emycol_d3,emycol_r,emycol_l,emycol_u
	xdef	plycol_d1,plycol_ds
	xref	scdchk,scdchk_r,scdchk_fast
;hitcolflagb	equ	15		; hit colition flag
;rideonflagb	equ	14		; ride on flag check
;hitcolflag	equ	13		; hit colition flag
;rideonflag	equ	12		; ride on flag check
;udrevers	equ	11		; block up&down revers
;lrrevers	equ	10		; block left&right revers

*	globals	on

;------------------------------------------------------------------------------
;	direction colition
;
*player move
dircolm:
	move.l	#zonescdwk,scdadr
	cmpi.b	#rideonflag,rideonwk(a0)
	beq.s	.jump1
	move.l	#zonescdwkb,scdadr
.jump1:
*	moveq	#hitcolflag,d5		; hit colition flag
	move.b	hitcolwk(a0),d5

	move.l	xposi(a0),d3
	move.l	yposi(a0),d2
	move.w	xspeed(a0),d1
	ext.l	d1
	asl.l	#8,d1
	add.l	d1,d3
	move.w	yspeed(a0),d1
	ext.l	d1
	asl.l	#8,d1
	add.l	d1,d2
	swap	d2
	swap	d3
	move.b	d0,dirstk
	move.b	d0,dirstk+2
	move.b	d0,d1

	addi.b	#$20,d0
	bpl.s	.jump3
	move.b	d1,d0
	bpl.s	.jump2
	subq.b	#1,d0
.jump2:
 	addi.b	#$20,d0
	bra.s	.jump5
.jump3:
	move.b	d1,d0
	bpl.s	.jump4
	addq.b	#1,d0
.jump4:
 	addi.b	#$20-1,d0
.jump5:
	andi.b	#$c0,d0
	beq.w	dircol_d3
	cmpi.b	#$80,d0
	beq.w	dircol_u3
	andi.b	#$38,d1
	bne.s	.jump
	addq.w	#8,d2
.jump:
	cmpi.b	#$40,d0
	beq.w	dircol_l3
	bra.w	dircol_r3

*player jump
dircolj:
	move.l	#zonescdwk,scdadr
	cmpi.b	#rideonflag,rideonwk(a0)
	beq.s	.jump1
	move.l	#zonescdwkb,scdadr
.jump1:
*	moveq	#hitcolflag,d5		; hit colition flag
	move.b	hitcolwk(a0),d5

	move.b	d0,dirstk
	move.b	d0,dirstk+2
	addi.b	#$20,d0
	andi.b	#$c0,d0

	cmpi.b	#$40,d0
	beq.w	dircol_l
	cmpi.b	#$80,d0
	beq.w	dircol_u
	cmpi.b	#$c0,d0
	beq.w	dircol_r
* down check
dircol_d:
* down right check
	move.l	#zonescdwk,scdadr
	cmpi.b	#rideonflag,rideonwk(a0)
	beq.s	.jump1
	move.l	#zonescdwkb,scdadr
.jump1:
*	moveq	#rideonflag,d5		; ride on flag
	move.b	rideonwk(a0),d5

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
	sub.w	d0,d3			; xposi
	lea	dirstk+2,a4
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	;
	move.w	(sp)+,d0
	move.b	#$00,d2
dircolchk:
	move.b	dirstk+2,d3
	cmp.w	d0,d1
	ble.s	.jump		*>=
	move.b	dirstk+0,d3
*n4/28	move.w	d0,d1
	exg	d0,d1
.jump:
	btst.l	#0,d3
	beq.s	.jump2
	move.b	d2,d3
.jump2:
	rts

dircoloff	equ	$4
* down check
dircol_d2:
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
dircol_d3:
	addi.w	#10,d2
	lea	dirstk,a4
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk
	move.b	#$00,d2
dircolchk1:
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.s	.jump2
	move.b	d2,d3
.jump2:
	rts

* center check
plycol_ds:
	move.w	xposi(a0),d3
	move.w	yposi(a0),d2
	subq.w	#4,d2
	move.l	#zonescdwk,scdadr
	cmpi.b	#hitcolflag,hitcolwk(a0)
	beq.s	.jump1
	move.l	#zonescdwkb,scdadr
.jump1:
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#hitcolflag,d5		; hit colition flag
	move.b	hitcolwk(a0),d5
	bsr.w	scdchk
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.s	.jump2
	move.b	#$00,d3
.jump2:
	rts

* down check
plycol_d:
	move.w	xposi(a0),d3
plycol_d1:
	move.w	yposi(a0),d2
	moveq	#0,d0
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d2			; yposi
plycol_ds2:
	move.l	#zonescdwk,scdadr
	cmpi.b	#rideonflag,rideonwk(a0)
	beq.s	.jump1
	move.l	#zonescdwkb,scdadr
.jump1:
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#rideonflag,d5		; ride on flag
	move.b	rideonwk(a0),d5
	bsr.w	scdchk
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.s	.jump2
	move.b	#$00,d3
.jump2:
	rts

* down check
plycol_d2:
	move.w	xposi(a1),d3
	move.w	yposi(a1),d2
	moveq	#0,d0
	move.b	sprvs(a1),d0
	ext.w	d0
	add.w	d0,d2			; yposi
	move.l	#zonescdwk,scdadr
	cmpi.b	#rideonflag,rideonwk(a1)
	beq.s	.jump1
	move.l	#zonescdwkb,scdadr
.jump1:
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#rideonflag,d5		; ride on flag
	move.b	rideonwk(a1),d5
	bsr.w	scdchk
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.s	.jump2
	move.b	#$00,d3
.jump2:
	rts

* down check
emycol_d:
	move.w	xposi(a0),d3
emycol_d2:
	move.w	yposi(a0),d2
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d2			; yposi
*	move.l	#zonescdwk,scdadr
*	cmpi.b	#rideonflag,rideonwk(a0)
*	beq.s	.jump1
*	move.l	#zonescdwkb,scdadr
*.jump1:
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#16,a3
	move.w	#$0000,d6
	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.s	.jump2
	move.b	#$00,d3
.jump2:
	rts

emycol_d3:
	move.w	xposi(a1),d3
	move.w	yposi(a1),d2
	move.b	sprvs(a1),d0
	ext.w	d0
	add.w	d0,d2			; yposi
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#16,a3
	move.w	#$0000,d6
	moveq	#rideonflag,d5		; ride on flag
	bra.w	scdchk

* down check
fastcol_d:
	move.w	xposi(a0),d3
	move.w	yposi(a0),d2
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d2			; yposi
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#16,a3
	move.w	#$0000,d6
	moveq	#rideonflag,d5		; ride on flag
	bra.w	scdchk_fast

* right check
dircol_r:
* right up check
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprhs(a0),d0
	ext.w	d0
	sub.w	d0,d2			; yposi
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d3			; xposi
	lea	dirstk,a4
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#hitcolflag,d5		; hit colition flag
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
*	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk_r
	move.w	(sp)+,d0
	move.b	#$c0,d2
	bra.w	dircolchk

* right check
dircol_r2:
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
dircol_r3:
	addi.w	#10,d3
	lea	dirstk,a4
	move.w	#16,a3
	move.w	#$0000,d6
*	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk_r
	move.b	#$c0,d2
	bra.w	dircolchk1

* right check
emycol_r:
	add.w	xposi(a0),d3
	move.w	yposi(a0),d2
*	moveq	#0,d0
*	move.b	sprvs(a0),d0
*	ext.w	d0
*	add.w	d0,d2			; yposi
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#16,a3
	move.w	#$0000,d6
	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk_r
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.s	.jump2
	move.b	#$c0,d3
.jump2:
	rts

* up check
dircol_u:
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
*	moveq	#hitcolflag,d5		; hit colition flag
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
*	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk
	move.w	(sp)+,d0
	move.b	#$80,d2
	bra.w	dircolchk

* up check
dircol_u2:
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
dircol_u3:
	subi.w	#10,d2
	eori.w	#$000f,d2
	lea	dirstk,a4
	move.w	#-16,a3
	move.w	#$0800,d6
*	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk
	move.b	#$80,d2
	bra.w	dircolchk1

* up check
emycol_u:
*	move.l	#zonescdwk,scdadr
*	cmpi.b	#rideonflag,rideonwk(a0)
*	beq.s	.jump1
*	move.l	#zonescdwkb,scdadr
*.jump1:
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprvs(a0),d0
	ext.w	d0
	sub.w	d0,d2			; yposi
	eori.w	#$000f,d2
	lea	dirstk,a4
	move.w	#-16,a3
	move.w	#$0800,d6
	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.s	.jump2
	move.b	#$80,d3
.jump2:
	rts

* left check
dircol_l:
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
*	moveq	#hitcolflag,d5		; hit colition flag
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
*	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk_r
	move.w	(sp)+,d0
	move.b	#$40,d2
	bra.w	dircolchk

* left check
dircol_l2:
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
dircol_l3:
	subi.w	#10,d3
	eori.w	#$000f,d3
	lea	dirstk,a4
	move.w	#-16,a3
	move.w	#$0400,d6
*	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk_r
	move.b	#$40,d2
	bra.w	dircolchk1

* left check
emycol_l:
*	move.l	#zonescdwk,scdadr
*	cmpi.b	#rideonflag,rideonwk(a0)
*	beq.s	.jump1
*	move.l	#zonescdwkb,scdadr
*.jump1:
	add.w	xposi(a0),d3
	move.w	yposi(a0),d2
*	moveq	#0,d0
*	move.b	sprvs(a0),d0
*	ext.w	d0
*	add.w	d0,d2			; yposi
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#-16,a3
	move.w	#$0400,d6
	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk_r
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.s	.jump2
	move.b	#$40,d3
.jump2:
	rts

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
