	list off
	include	equ.lib
	include macro.lib
	list on

	.public	fcol,scdcnv,scdchk,scdchk_r
	.extern	scddirtbl,scdtblwk,scdtblwk2,scdtbl

*	globals	on

updotmax	equ	-14
downdotmax	equ	14
jumpdotmax	equ	14

hitcolflag	equ	14		; hit colition flag
rideonflag	equ	13		; ride on flag check
udrevers	equ	12		; block up&down revers
lrrevers	equ	11		; block left&right revers

fcolflag	equ	$38		;1: foot colition flag

;sprvo		equ	$1c		;1: v_offset
;sprho		equ	$1d		;1: h_offset
;sprvs		equ	$1e		;1: v_size
;sprhs		equ	$1f		;1: h_size
;------------------------------------------------------------------------------
;	foot colition
;
fcol:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	moveq	#0,d0
	move.b	d0,dirstk
	move.b	d0,dirstk+2
	rts
?jump:
	moveq	#3,d0
	move.b	d0,dirstk
	move.b	d0,dirstk+2
	move.b	direc(a0),d0
	addi.b	#$20,d0
	bpl.b	?jump3
	move.b	direc(a0),d0
	bpl.b	?jump2
	subq.b	#1,d0
?jump2:
 	addi.b	#$20,d0
	bra.b	?jump5
?jump3:
	move.b	direc(a0),d0
	bpl.b	?jump4
	addq.b	#1,d0
?jump4:
 	addi.b	#$20-1,d0
?jump5:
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
	neg.w	d0
	add.w	d0,d3			; xposi
	lea	dirstk+2,a4
	move.w	#16,a3
	move.w	#$0000,d6
	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	;
	move.w	(sp)+,d0
	bsr.w	dirchk
	tst.w	d1
	beq.b	?end
	bpl.b	?down
?up:
	cmpi.w	#updotmax,d1
	blt.b	nomoveh
	add.w	d1,yposi(a0)
?end:
	rts
?down:
	cmpi.w	#downdotmax,d1
	bgt.b	?downmove
?down2:
	add.w	d1,yposi(a0)
	rts
?downmove:
	tst.b	fcolflag(a0)
	bne.b	?down2
	bset.b	#cd_jump,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	move.b	#1,mstno+1(a0)
	rts
nomoveh:
	rts
	move.l	xposi(a0),d2
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,d2
	move.l	d2,xposi(a0)

	move.w	#$0038,d0
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,d3
	move.l	d3,yposi(a0)
	rts
nomovev:
	rts
	move.l	yposi(a0),d3
	move.w	yspeed(a0),d0
	sub.w	#$0038,d0
	move.w	d0,yspeed(a0)
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,d3
	move.l	d3,yposi(a0)
	rts
nomove:
	rts
	move.l	xposi(a0),d2
	move.l	yposi(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,d2
	move.w	yspeed(a0),d0
*	add.w	#$0038,d0
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,d3
	move.l	d2,xposi(a0)
	move.l	d3,yposi(a0)
	rts
dirchk:
	move.b	dirstk+2,d2
	cmp.w	d0,d1
	ble.b	?jump		*>=
	move.b	dirstk+0,d2
	move.w	d0,d1
?jump:
	btst.l	#0,d2
	bne.b	?jump2
	move.b	d2,direc(a0)
	rts
?jump2:
	move.b	direc(a0),d2
	addi.b	#$20,d2
	andi.b	#$c0,d2
	move.b	d2,direc(a0)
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
	moveq	#rideonflag,d5		; ride on flag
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
	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk_r
	move.w	(sp)+,d0
	bsr.w	dirchk
	tst.w	d1
	beq.b	?end
	bpl.b	?down
?up:
	cmpi.w	#updotmax,d1
	blt.w	nomovev
	add.w	d1,xposi(a0)
?end:
	rts
?down:
	cmpi.w	#downdotmax,d1
	bgt.b	?downmove
?down2:
	add.w	d1,xposi(a0)
	rts
?downmove:
	tst.b	fcolflag(a0)
	bne.b	?down2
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
	move.w	#$1000,d6
	moveq	#rideonflag,d5		; ride on flag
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
	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk
	move.w	(sp)+,d0
	bsr.w	dirchk
	tst.w	d1
	beq.b	?end
	bpl.b	?down
?up:
	cmpi.w	#updotmax,d1
	blt.w	nomoveh
	sub.w	d1,yposi(a0)
?end:
	rts
?down:
	cmpi.w	#downdotmax,d1
	bgt.b	?downmove
?down2:
	sub.w	d1,yposi(a0)
	rts
?downmove:
	tst.b	fcolflag(a0)
	bne.b	?down2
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
	move.w	#$0800,d6
	moveq	#rideonflag,d5		; ride on flag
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
	moveq	#rideonflag,d5		; ride on flag
	bsr.w	scdchk_r
	move.w	(sp)+,d0
	bsr.w	dirchk
	tst.w	d1
	beq.b	?end
	bpl.b	?down
?up:
	cmpi.w	#updotmax,d1
	blt.w	nomovev
	sub.w	d1,xposi(a0)
?end:
	rts
?down:
	cmpi.w	#downdotmax,d1
	bgt.b	?downmove
?down2:
	sub.w	d1,xposi(a0)
	rts
?downmove:
	tst.b	fcolflag(a0)
	bne.b	?down2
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
	lsr.w	#1,d0
	andi.w	#$0380,d0
	move.w	d3,d1			; xposi
	lsr.w	#8,d1
	andi.w	#$007f,d1
	add.w	d1,d0
	moveq	#-1,d1			; $ffffffff
	lea	mapwka,a1
	move.b	(a1,d0.w),d1
	beq.b	?end
	bmi.b	?jump
	subq.b	#1,d1
	ext.w	d1
	ror.w	#7,d1
	;
	move.w	d2,d0			; yposi
	add.w	d0,d0			;	lsl.w	#1,d0
	andi.w	#$01e0,d0
	add.w	d0,d1
	move.w	d3,d0			; xposi
	lsr.w	#3,d0
	andi.w	#$001e,d0
	add.w	d0,d1
?end:
	move.l	d1,a1
	rts
?jump:
	andi.w	#$7f,d1
*	move.b	#$35,d1
	btst.b	#af_loop,actflg(a0)	;loop flag check
	beq.b	?jump2
	addq.w	#1,d1
	cmpi.w	#$28+1,d1
	bne.b	?jump2
	move.w	#$51,d1
*	move.b	#$36,d1
?jump2:
	subq.b	#1,d1
*	ext.w	d1
	ror.w	#7,d1
	;
	move.w	d2,d0			; yposi
	add.w	d0,d0
	andi.w	#$01e0,d0
	add.w	d0,d1
	move.w	d3,d0			; xposi
	lsr.w	#3,d0
	andi.w	#$001e,d0
	add.w	d0,d1
	move.l	d1,a1
	rts

* scroll colition data check subroutine
*	in	d2 = yposi
*		d3 = xposi
*	out	d1 = kuikomi/atarinasi data
*	break	d0,a1
*ブロックのｓｃｄチェックサブルーチン
*a3 = 16 or -16
*d6 = 0 or $1000
scdchk:
	bsr.b	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$07ff,d0
	beq.b	?end
	btst.l	d5,d4			; colition flag check
	bne.b	?jump
?end:
	add.w	a3,d2
	bsr.w	scdchk2
	sub.w	a3,d2
	addi.w	#16,d1
	rts
?jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.b	?end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d3,d1			; xposi
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.b	?jump2
	not.w	d1
	neg.b	(a4)
?jump2:
	btst.l	#udrevers,d4		; block up&down revers check
	beq.b	?jump6
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
?jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#udrevers,d4		; block up&down revers check
	beq.b	?jump3
	neg.w	d0
?jump3:
	tst.w	d0
	beq.b	?end
	bmi.b	?jump4
	cmpi.b	#$10,d0
	beq.b	?jump5
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
?jump4:
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	?end
?jump5:
	sub.w	a3,d2
	bsr.w	scdchk2
	add.w	a3,d2
	subi.w	#16,d1
	rts
scdchk2:
	bsr.w	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$07ff,d0
	beq.b	?end
	btst.l	d5,d4			; colition flag check
	bne.b	?jump
?end:
	move.w	#15,d1
	move.w	d2,d0			; yposi
	andi.w	#15,d0
	sub.w	d0,d1
	rts
?jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.b	?end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d3,d1			; xposi
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.b	?jump2
	not.w	d1
	neg.b	(a4)
?jump2:
	btst.l	#udrevers,d4		; block up&down revers check
	beq.b	?jump6
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
?jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#udrevers,d4		; block up&down revers check
	beq.b	?jump3
	neg.w	d0
?jump3:
	tst.w	d0
	beq.b	?end
	bmi.b	?jump4
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
?jump4:
	move.w	d2,d1			; yposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	?end
	not.w	d1
	rts

* scroll colition data check subroutine
*	in	d2 = yposi
*		d3 = xposi
*	out	d1 = kuikomi/atarinasi data
*	break	d0,a1
*ブロックのｓｃｄチェックサブルーチン（９０度回転版）
scdchk_r:
	bsr.w	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$07ff,d0
	beq.b	?end
	btst.l	d5,d4			; colition flag check
	bne.b	?jump
?end:
	add.w	a3,d3
	bsr.w	scdchk2_r
	sub.w	a3,d3
	addi.w	#16,d1
	rts
?jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.b	?end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d2,d1			; yposi
	btst.l	#udrevers,d4		; block up&down revers check
	beq.b	?jump2
	not.w	d1
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
?jump2:
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.b	?jump6
	neg.b	(a4)
?jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk2,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.b	?jump3
	neg.w	d0
?jump3:
	tst.w	d0
	beq.b	?end
	bmi.b	?jump4
	cmpi.b	#$10,d0
	beq.b	?jump5
	move.w	d3,d1			; xposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
?jump4:
	move.w	d3,d1			; xposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	?end
?jump5:
	sub.w	a3,d3
	bsr.w	scdchk2_r
	add.w	a3,d3
	subi.w	#16,d1
	rts
scdchk2_r:
	bsr.w	scramapad
	move.w	(a1),d0
	move.w	d0,d4
	andi.w	#$07ff,d0
	beq.b	?end
	btst.l	d5,d4			; colition flag check
	bne.b	?jump
?end:
	move.w	#15,d1
	move.w	d3,d0			; xposi
	andi.w	#15,d0
	sub.w	d0,d1
	rts
?jump:
	movea.l	scdadr,a2
	move.b	(a2,d0.w),d0
	andi.w	#$00ff,d0
	beq.b	?end
	lea	scddirtbl,a2
	move.b	(a2,d0.w),(a4)		;dirstk
	lsl.w	#4,d0
	move.w	d2,d1			; yposi
	btst.l	#udrevers,d4		; block up&down revers check
	beq.b	?jump2
	not.w	d1
	addi.b	#$40,(a4)
	neg.b	(a4)
	subi.b	#$40,(a4)
?jump2:
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.b	?jump6
	neg.b	(a4)
?jump6:
	andi.w	#$0f,d1
	add.w	d0,d1
	lea	scdtblwk2,a2
	move.b	(a2,d1.w),d0
	ext.w	d0
	eor.w	d6,d4
	btst.l	#lrrevers,d4		; block left&right revers check
	beq.b	?jump3
	neg.w	d0
?jump3:
	tst.w	d0
	beq.b	?end
	bmi.b	?jump4
	move.w	d3,d1			; xposi
	andi.w	#15,d1
	add.w	d1,d0
	move.w	#15,d1
	sub.w	d0,d1
	rts
?jump4:
	move.w	d3,d1			; xposi
	andi.w	#15,d1
	add.w	d1,d0
	bpl.w	?end
	not.w	d1
	rts



;　ｓｃｄを９０度回転させたデータの作成
scdcnv:
*	nop
	rts
	lea	scdtbl,a1
	lea	scdtblwk,a2
	move.w	#$100-1,d3
?loop:
	moveq	#16,d5
	move.w	#16-1,d2
?loop0:
	moveq	#0,d4
	move.w	#16-1,d1
?loop2:
	move.w	(a1)+,d0
	lsr.l	d5,d0
	addx.w	d4,d4
	dbra	d1,?loop2
	move.w	d4,(a2)+
	suba.w	#$20,a1
	subq.w	#1,d5
	dbra	d2,?loop0
	adda.w	#$20,a1
	dbra	d3,?loop
*	rts
scdcnv2:
	lea	scdtblwk,a1
	lea	scdtblwk2,a2
	bsr.b	scdcnv2sub
	lea	scdtbl,a1
	lea	scdtblwk,a2
scdcnv2sub:
	move.w	#$20/2*$100-1,d3
?loop:
	moveq	#0,d2
	move.w	#16-1,d1
	move.w	(a1)+,d0
	beq.b	?jump4
	bmi.b	?minus
?loop2:
	lsr.w	#1,d0
	bcc.b	?jump2
	addq.b	#1,d2
?jump2:
	dbra	d1,?loop2
	bra.b	?jump5
?minus:
	cmpi.w	#$ffff,d0
	beq.b	?jump
?loop3:
	lsl.w	#1,d0
	bcc.b	?jump3
	subq.b	#1,d2
?jump3:
	dbra	d1,?loop3
	bra.b	?jump5
?jump:
	move.w	#$0010,d0
?jump4:
	move.w	d0,d2
?jump5:
	move.b	d2,(a2)+
	dbra	d3,?loop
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

	end
