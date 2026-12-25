;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	leaf
	xref	actionsub,frameout,speedset2,dualmodesub,random
	xref	soundset,actwkchk,frameoutchk,scopecpat,sinset

leafflag	equ	$2e
xposi_m		equ	$30
yposi_m		equ	$34
direcadd	equ	$38
direc2		equ	$39
direcadd2	equ	$3a

actwkadr	equ	$3c

;------------------------------------------------------------------------------
leaf:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	leaf_move_tbl(pc,d0.w),d1
	jmp	leaf_move_tbl(pc,d1.w)
leaf_move_tbl:
	dc.w	leafinit-leaf_move_tbl
	dc.w	leafmove-leaf_move_tbl
	dc.w	leafmove2-leaf_move_tbl
leafinittbl:
	*	 40*40  80*40 100*40
	dc.b	$c0+22,$c0+20,$c0+21
;;;	even
leafinit:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.b	leafinittbl(pc,d0.w),colino(a0)

	move.l	#scopecpat,patbase(a0)
	move.w	#$8680,sproffset(a0)
	move.b	#af_scra+$80,actflg(a0)
	move.b	#$100/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),patno(a0)
leafmove:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
*	tst.w	editmode
*	beq.b	?jump
*	bsr.w	actionsub
*?jump:
	move.b	colicnt(a0),d0
	beq.b	?end
	move.w	leafflag(a0),d0
	beq.b	?jump000
	add.b	gametimer+1,d0
	andi.w	#$0f,d0
	bne.b	?jump00
?jump000:
	lea	playerwk,a2
	bclr.b	#0,colicnt(a0)
	beq.b	?jump01
	bsr.b	?sub
	tst.w	leafflag(a0)
	bne.b	?jump01
	move.w	gametimer,leafflag(a0)
	bra.b	?jump01
?jump00:
	addi.w	#$08,d0
	andi.w	#$0f,d0
	bne.b	?jump01
	lea	playerwk2,a2
	bclr.b	#1,colicnt(a0)
	beq.b	?jump01
	bsr.b	?sub
	tst.w	leafflag(a0)
	bne.b	?jump01
	move.w	gametimer,leafflag(a0)
?jump01:
	clr.b	colicnt(a0)
	rts
?end:
	clr.w	leafflag(a0)
	rts
?sub:
	move.w	xspeed(a2),d0
	bpl.b	?jump1
	neg.w	d0
?jump1:
	cmpi.w	#$200,d0
	bcc.b	?jump12
	move.w	yspeed(a2),d0
	bpl.b	?jump11
	neg.w	d0
?jump11:
	cmpi.w	#$200,d0
	bcs.b	?end
?jump12:
	lea	leafspdtbl,a3
	moveq	#4-1,d6
?loop:
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.w	?worknai		;z=0:ok	z=1:no
	move.b	#leaf_act,actno(a1)
	move.b	#word*2,r_no0(a1)
	move.w	xposi(a2),xposi(a1)
	move.w	yposi(a2),yposi(a1)
	jsr	random	;@@@	bsr.w	random
	andi.w	#$0f,d0
	subq.w	#8,d0
	add.w	d0,xposi(a1)
	swap	d0
	andi.w	#$0f,d0
	subq.w	#8,d0
	add.w	d0,yposi(a1)
	move.w	(a3)+,xspeed(a1)
	move.w	(a3)+,yspeed(a1)
	btst.b	#cd_right,cddat(a2)
	beq.b	?jump2
	neg.w	xspeed(a1)
?jump2:
*	move.w	d2,xspeed(a1)
*	move.w	d3,yspeed(a1)
	move.w	xposi(a1),xposi_m(a1)
	move.w	yposi(a1),yposi_m(a1)
	andi.b	#1,d0
	move.b	d0,patno(a1)
	move.l	#leafpat,patbase(a1)
	move.w	#$e410,sproffset(a1)
	move.b	#af_scra+$80,actflg(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#1,sprpri(a1)
	move.b	#4,direcadd(a1)
*	move.b	#-4,direcadd2(a1)
	move.b	d1,direc(a0)
*	swap	d1
*	move.b	d1,direc2(a0)
?worknai:
	dbra	d6,?loop
	move.w	#$e5,d0			;leaf sound
	jmp	soundset

leafspdtbl:
	dc_2w	-$100/2,-$100/2
	dc_2w	$0180/2,-$080/2
	dc_2w	-$180/2,$0080/2
	dc_2w	$0100/2,$0100/2

;;;	dc.w	-$100/2,-$100/2	@@@
;;;	dc.w	$0180/2,-$080/2
;;;	dc.w	-$180/2,$0080/2
;;;	dc.w	$0100/2,$0100/2

leafmove2:
	move.b	direcadd(a0),d0
	add.b	d0,direc(a0)
*	move.b	direcadd2(a0),d0
*	add.b	d0,direc2(a0)
	add.b	systemtimer+3,d0
	andi.w	#$1f,d0
	bne.b	?jump
	add.b	d7,d0
	andi.b	#1,d0
	beq.b	?jump
	neg.b	direcadd(a0)
*	neg.b	direcadd2(a0)
?jump:
	move.l	xposi_m(a0),d2
	move.l	yposi_m(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi_m(a0)
	move.l	d3,yposi_m(a0)
	swap	d2
	andi.w	#$0003,d3
	addq.w	#4,d3
	add.w	d3,yspeed(a0)

	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr.w	sinset
	asr.w	#6,d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
*	move.b	direc2(a0),d0
*	bsr.w	sinset
	asr.w	#6,d1
	add.w	yposi_m(a0),d1
	move.w	d1,yposi(a0)

	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#12-1,pattim(a0)
	bchg.b	#1,patno(a0)
?jump2:
	tst.b	actflg(a0)
	bpl.w	frameout_	;@@@	bpl.w	frameout
	jmp	actionsub	;@@@	bra.w	actionsub
frameout_:			;@@@
	jmp	frameout	;@@@
;------------------------------------------------------------------------------
leafpat:
	dc.w	leafsp00-leafpat
	dc.w	leafsp01-leafpat
	dc.w	leafsp02-leafpat
	dc.w	leafsp03-leafpat
leafsp00:
; HA1              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0000,$fc

leafsp01:
; HA2              Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0001,$f8

leafsp02:
; HA11             Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0003,$f8

leafsp03:
; HA22             Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0005,$f8

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
