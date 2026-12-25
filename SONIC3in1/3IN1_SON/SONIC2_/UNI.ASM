;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	uni,unipat
	xref	actionsub,frameout,speedset,speedset2,patchg
	xref	actwkchk2,frameout2,frameoutchk,sinset,dualmodesub

*xposi_m		equ	$30		;2:
*yposi_m		equ	$32		;2:
*uni_time	equ	$34		;2:
*uni_flag	equ	$36		;1:
direcadd	equ	$36		;1:
uniballsuu	equ	$37		;5:
actwkadr	equ	$3c		;4:

*	globals	on
;------------------------------------------------------------------------------
uni:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	uni_move_tbl(pc,d0.w),d1
	jmp	uni_move_tbl(pc,d1.w)
uni_move_tbl:
	dc.w	uniinit-uni_move_tbl
	dc.w	uniwait-uni_move_tbl
	dc.w	unimove-uni_move_tbl
	dc.w	uniball-uni_move_tbl
	dc.w	unishot-uni_move_tbl
uniinit:
	move.l	#unipat,patbase(a0)
	move.w	#$0429,sproffset(a0)
	cmpi.b	#5,stageno
	beq.s	.jump0
	move.w	#$2429,sproffset(a0)
.jump0:
	cmpi.b	#2-1,stageno
	bne.s	.jump00
	move.w	#$0467,sproffset(a0)
.jump00:
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#11,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	moveq	#0,d2
	lea	uniballsuu(a0),a2
	movea.l	a2,a3
	addq.w	#1,a2
	moveq	#4-1,d1
.loop:
	bsr.w	actwkchk2
	bne.s	.worknai		;z=0:ok	z=1:no
	addq.b	#1,(a3)
	move.w	a1,d5
	subi.w	#actwk&$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
	move.b	actno(a0),actno(a1)
	move.b	#word*3,r_no0(a1)
*	move.w	xposi(a0),xposi_m(a1)
*	move.w	yposi(a0),yposi_m(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	ori.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#3,patno(a1)
	move.b	#24+$80,colino(a1)
	move.b	d2,direc(a1)
	addi.b	#$40,d2
	move.l	a0,actwkadr(a1)
	dbra	d1,.loop
.worknai:
	moveq	#1,d0
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump
	neg.w	d0
.jump:
	move.b	d0,direcadd(a0)

	move.b	userflag(a0),r_no0(a0)
	addq.b	#word,r_no0(a0)
	move.w	#-$40,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.s	.jump2
	neg.w	xspeed(a0)
.jump2:
	rts
uniwait:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.s	.jump
	neg.w	d0
.jump:
	cmpi.w	#20*8,d0
	bcc.s	.end
	move.w	playerwk+yposi,d0
	sub.w	yposi(a0),d0
	bcc.s	.jump2
	neg.w	d0
.jump2:
	cmpi.w	#10*8,d0
	bcc.s	.end
	tst.w	editmode
	bne.s	.end
	move.b	#1,mstno(a0)
.end:
	lea	unichg,a1
	bsr.w	patchg
	bra.w	unisub
unimove:
	bsr.w	speedset2
unisub:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	.frameout
	bra.w	actionsub
.frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.frameout2
	bclr.b	#7,2(a2,d0.w)
.frameout2:
	lea	uniballsuu(a0),a2
	moveq	#0,d2
	move.b	(a2)+,d2
	subq.w	#1,d2
	bcs.s	.end
.loop:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a1
	bsr.w	frameout2
	dbra	d2,.loop
.end:
	bra.w	frameout
uniball:
	movea.l	actwkadr(a0),a1
	cmpi.b	#uni_act,actno(a1)
	bne.w	frameout
	cmpi.b	#2,patno(a1)
	bne.s	.jump
	cmpi.b	#$40,direc(a0)
	bne.s	.jump
	addq.b	#word,r_no0(a0)
	subq.b	#1,uniballsuu(a1)
	bne.s	.jump2
	addq.b	#word,r_no0(a1)
.jump2:
	move.w	#-$200,xspeed(a0)
	btst.b	#cd_right,cddat(a1)
	beq.s	.jump0
	neg.w	xspeed(a0)
.jump0:
	bra.w	actionsub
.jump:
	move.b	direc(a0),d0
	jsr	sinset
	asr.w	#4,d1
	add.w	xposi(a1),d1
	move.w	d1,xposi(a0)
	asr.w	#4,d0
	add.w	yposi(a1),d0
	move.w	d0,yposi(a0)
	move.b	direcadd(a1),d0
	add.b	d0,direc(a0)
	bra.w	actionsub
unishot:
	bsr.w	speedset2
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
unichg:
	dc.w	unichg0-unichg,unichg1-unichg
unichg0:
	dc.b	16-1	;timer
	dc.b	00,-1
unichg1:
	dc.b	16-1	;timer
	dc.b	01,02,-2,01
	even
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
unipat:
	dc.w	unisp0-unipat
	dc.w	unisp1-unipat
	dc.w	unisp2-unipat
	dc.w	unisp3-unipat

;
;	マップ　テーブル
;
unisp0:
; U01              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$0a,$0000,$f4

unisp1:
; U02              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$0a,$2009,$f4

unisp2:
; U03              Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$0a,$0012,$f4

unisp3:
; U04              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$001b,$f8

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
