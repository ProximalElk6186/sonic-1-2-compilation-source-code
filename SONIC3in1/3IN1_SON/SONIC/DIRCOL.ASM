	list off
	include	equ.lib
	include macro.lib
	list on

	.public	dircol,dircolm,dircol2
	.public	dircol_u,dircol_l2,dircol_r2,dircol_d
	.public	emycol_d,emycol_d2,emycol_r,emycol_l,emycol_u
	.extern	scdchk,scdchk_r
hitcolflag	equ	14		; hit colition flag
rideonflag	equ	13		; ride on flag check
udrevers	equ	12		; block up&down revers
lrrevers	equ	11		; block left&right revers

*	globals	on

;------------------------------------------------------------------------------
;	direction colition
;
dircol:
	comment				@
	tst.w	xspeed(a0)
	beq.b	?zero
	bpl.b	?puls
?minus:
	tst.w	yspeed(a0)
	beq.w	dircol_l
	bpl.w	dircol_dl
	bra.w	dircol_ul
?puls:
	tst.w	yspeed(a0)
	beq.w	dircol_r
	bpl.w	dircol_dr
	bra.w	dircol_ur
?zero:
	tst.w	yspeed(a0)
	beq.b	?end
	bpl.w	dircol_d
	bra.w	dircol_u
?end:
	moveq	#0,d1
	rts
					@
dircolm:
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
	bpl.b	?jump3
	move.b	d1,d0
	bpl.b	?jump2
	subq.b	#1,d0
?jump2:
 	addi.b	#$20,d0
	bra.b	?jump5
?jump3:
	move.b	d1,d0
	bpl.b	?jump4
	addq.b	#1,d0
?jump4:
 	addi.b	#$20-1,d0
?jump5:

*	addi.b	#$20,d0
	andi.b	#$c0,d0
	beq.w	dircol_d3
	cmpi.b	#$80,d0
	beq.w	dircol_u3
	andi.b	#$38,d1
	bne.b	?jump
	addq.w	#8,d2
?jump:
	cmpi.b	#$40,d0
	beq.w	dircol_l3
	bra.w	dircol_r3

	comment				@
	move.b	#10,sprvs(a0)
	move.b	#04,sprhs(a0)
	bsr.w	dircol2
	btst.b	#cd_ball,cddat(a0)
	bne.b	?change
	move.b	#18,sprvs(a0)
	move.b	#09,sprhs(a0)		;05
	rts
?change:
	move.b	#14,sprvs(a0)
	move.b	#07,sprhs(a0)		;05
	rts

	addi.b	#$20,d0
	andi.b	#$c0,d0
	cmpi.b	#$40,d0
	beq.w	dircol_l2
	cmpi.b	#$80,d0
	beq.w	dircol_u2
	cmpi.b	#$c0,d0
	beq.w	dircol_r2
	bra.w	dircol_d2
					@

dircol2:
	move.b	d0,dirstk
	move.b	d0,dirstk+2
	addi.b	#$20,d0
	andi.b	#$c0,d0

*	cmpi.b	#$00,d0
*	beq.w	dircol_d
	cmpi.b	#$40,d0
*	bcs.w	dircol_dl
	beq.w	dircol_l
	cmpi.b	#$80,d0
*	bcs.w	dircol_ul
	beq.w	dircol_u
	cmpi.b	#$c0,d0
*	bcs.w	dircol_ur
	beq.w	dircol_r
*	bra.w	dircol_dr
* down check
dircol_d:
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
	moveq	#rideonflag,d5		; ride on flag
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
	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	;
	move.w	(sp)+,d0
	move.b	#$00,d2
dircolchk:
	move.b	dirstk+2,d3
	cmp.w	d0,d1
	ble.b	?jump		*>=
	move.b	dirstk+0,d3
*n4/28	move.w	d0,d1
	exg	d0,d1
?jump:
	btst.l	#0,d3
	beq.b	?jump2
	move.b	d2,d3
?jump2:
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
*	moveq	#rideonflag,d5		; ride on flag
	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk
	move.b	#$00,d2
dircolchk1:
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.b	?jump2
	move.b	d2,d3
?jump2:
	rts

* down check
emycol_d:
	move.w	xposi(a0),d3
emycol_d2:
	move.w	yposi(a0),d2
	moveq	#0,d0
	move.b	sprvs(a0),d0
	ext.w	d0
	add.w	d0,d2			; yposi
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#16,a3
	move.w	#$0000,d6
	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.b	?jump2
	move.b	#$00,d3
?jump2:
	rts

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
	moveq	#hitcolflag,d5		; hit colition flag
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
	moveq	#hitcolflag,d5		; hit colition flag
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
	moveq	#hitcolflag,d5		; hit colition flag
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
	beq.b	?jump2
	move.b	#$c0,d3
?jump2:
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
	move.w	#$1000,d6
	moveq	#hitcolflag,d5		; hit colition flag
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
	move.w	#$1000,d6
	moveq	#hitcolflag,d5		; hit colition flag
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
	move.w	#$1000,d6
	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk
	move.b	#$80,d2
	bra.w	dircolchk1

* up check
emycol_u:
	move.w	yposi(a0),d2
	move.w	xposi(a0),d3
	moveq	#0,d0
	move.b	sprvs(a0),d0
	ext.w	d0
	sub.w	d0,d2			; yposi
	eori.w	#$000f,d2
	lea	dirstk,a4
	move.w	#-16,a3
	move.w	#$1000,d6
	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.b	?jump2
	move.b	#$80,d3
?jump2:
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
	move.w	#$0800,d6
	moveq	#hitcolflag,d5		; hit colition flag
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
	move.w	#$0800,d6
	moveq	#hitcolflag,d5		; hit colition flag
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
	move.w	#$0800,d6
	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk_r
	move.b	#$40,d2
	bra.w	dircolchk1

* left check
emycol_l:
	add.w	xposi(a0),d3
	move.w	yposi(a0),d2
*	moveq	#0,d0
*	move.b	sprvs(a0),d0
*	ext.w	d0
*	add.w	d0,d2			; yposi
	lea	dirstk,a4
	move.b	#0,(a4)
	move.w	#-16,a3
	move.w	#$0800,d6
	moveq	#hitcolflag,d5		; hit colition flag
	bsr.w	scdchk_r
	move.b	dirstk+0,d3
	btst.l	#0,d3
	beq.b	?jump2
	move.b	#$40,d3
?jump2:
	rts

