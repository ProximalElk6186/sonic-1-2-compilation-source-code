;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	kassya,kassyapat,kassyaspdset
	xref	frameout,frameout2,speedset2,sinset
	xref	actionsub,actwkchk,ridechksub
	xref	frameoutchk,soundset,dualmodesub,dualmodesub2

kassyasound	equ	$2c		;2:
frameoutflag	equ	$2e		;1:
kassya_no	equ	$2f		;1:
xposi_m		equ	$30		;2:
yposi_m		equ	$32		;2:
movexposi	equ	$34		;2:
moveyposi	equ	$36		;2:
movecnt		equ	$38		;2:
movecntadd	equ	$3a		;1:
kassya_flag	equ	$3b		;1:
moveadr		equ	$3c		;4:

*	globals	on

;------------------------------------------------------------------------------
kassya:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	kassya_move_tbl(pc,d0.w),d1
	jsr	kassya_move_tbl(pc,d1.w)
kassyafoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
?jump:
	jmp	actionsub	;@@@	bra.w	actionsub
?frameout:
*	cmpi.b	#2,stageno+1
*	bne.b	?jump2
*	cmpi.w	#-$80,d0
*	bcc.b	?jump
*?jump2:
*	move.b	kassya_no(a0),d0
*	bpl.w	frameout
*	andi.w	#$7f,d0
*	lea	kassyaflag0,a2
*	bclr.b	#0,(a2,d0.w)
	jmp	frameout	;@@@	bra.w	frameout
kassya_move_tbl:
	dc.w	kassyainit-kassya_move_tbl
	dc.w	kassyamove-kassya_move_tbl
kassyainit:
	move.b	userflag(a0),d0
	bmi.w	kassyainit2
	addq.b	#word,r_no0(a0)
	move.l	#kassyapat,patbase(a0)
	move.w	#$63f9,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#0,patno(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.w	d0,d1
	lsr.w	#4-1,d0
	andi.w	#$0f*2,d0
	lea	kassyapositbl(pc),a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,movecnt(a0)
	move.l	a2,moveadr(a0)
	andi.w	#$0f,d1
	lsl.w	#2,d1
	move.b	d1,movecnt(a0)
	move.b	#4,movecntadd(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
*	tst.b	kassyaflag
*	beq.b	?jump
*	move.b	#1,kassya_flag(a0)
	neg.b	movecntadd(a0)
	moveq	#0,d1
	move.b	movecnt(a0),d1
	add.b	movecntadd(a0),d1
	cmp.b	movecnt+1(a0),d1
	bcs.b	?jump2
	move.b	d1,d0
	moveq	#0,d1
	tst.b	d0
	bpl.b	?jump2
	move.b	movecnt+1(a0),d1
	subq.b	#4,d1
?jump2:
	move.b	d1,movecnt(a0)
?jump:
	move.w	0(a2,d1.w),d0
	add.w	xposi_m(a0),d0
	move.w	d0,movexposi(a0)
	move.w	2(a2,d1.w),d0
	add.w	yposi_m(a0),d0
	move.w	d0,moveyposi(a0)
	bsr.w	kassyaspdset
	bra.w	kassyamove
kassyainit2:
*	move.b	d0,kassya_no(a0)
	andi.w	#$7f,d0
*	lea	kassyaflag0,a2
*	bset.b	#0,(a2,d0.w)
*	bne.w	frameout
	add.w	d0,d0
	lea	kassyatbl,a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d1
	movea.l	a0,a1
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	bra.b	?jump2
?loop2:
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai2		;z=0:ok	z=1:no
?jump2:
	move.b	#kassya_act,actno(a1)
	move.w	(a2)+,d0
	add.w	d2,d0
	move.w	d0,xposi(a1)
	move.w	(a2)+,d0
	add.w	d3,d0
	move.w	d0,yposi(a1)
	move.w	d2,xposi_m(a1)
	move.w	d3,yposi_m(a1)
	move.w	(a2)+,d0
	move.b	d0,userflag(a1)
	move.b	cddat(a0),cddat(a1)
?worknai2:
	dbra	d1,?loop2
*	bra.w	frameout
	addq.l	#4,sp
	rts
kassyamove:
	move.w	xposi(a0),-(sp)
	bsr.w	kassyasub
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#8,d3
	move.w	(sp)+,d4
	jmp	ridechksub	;@@@	bra.w	ridechksub

;------------------------------------------------------------------------------
kassyasub:
*	tst.b	switchflag+14
*	beq.b	?jump
*	tst.b	kassya_flag(a0)
*	bne.b	?jump
*	move.b	#1,kassya_flag(a0)
*	move.b	#1,kassyaflag
*	neg.b	movecntadd(a0)
*	bra.b	?jump1
*?jump:
	move.w	xposi(a0),d0
	cmp.w	movexposi(a0),d0
	bne.b	?end
	move.w	yposi(a0),d0
	cmp.w	moveyposi(a0),d0
	bne.b	?end
?jump1:
	moveq	#0,d1
	move.b	movecnt(a0),d1
	add.b	movecntadd(a0),d1
	cmp.b	movecnt+1(a0),d1
	bcs.b	?jump2
	move.b	d1,d0
	moveq	#0,d1
	tst.b	d0
	bpl.b	?jump2
	move.b	movecnt+1(a0),d1
	subq.b	#4,d1
?jump2:
	move.b	d1,movecnt(a0)
	movea.l	moveadr(a0),a1
	move.w	0(a1,d1.w),d0
	add.w	xposi_m(a0),d0
	move.w	d0,movexposi(a0)
	move.w	2(a1,d1.w),d0
	add.w	yposi_m(a0),d0
	move.w	d0,moveyposi(a0)
	bsr.w	kassyaspdset
?end:
	jsr	speedset2	;@@@	bsr.w	speedset2
	rts
kassyaspdset:
	moveq	#0,d0
	move.w	#-$100,d2
	move.w	xposi(a0),d0
	sub.w	movexposi(a0),d0
	bcc.b	?jump
	neg.w	d0
	neg.w	d2
?jump:
	moveq	#0,d1
	move.w	#-$100,d3
	move.w	yposi(a0),d1
	sub.w	moveyposi(a0),d1
	bcc.b	?jump2
	neg.w	d1
	neg.w	d3
?jump2:
	cmp.w	d0,d1
	bcs.b	?yposi	*x>y
?xposi:
	move.w	xposi(a0),d0
	sub.w	movexposi(a0),d0
	beq.b	?xposi2
	ext.l	d0
	asl.l	#8,d0
	divs	d1,d0	*x/y
	neg.w	d0
?xposi2:
	move.w	d0,xspeed(a0)
	move.w	d3,yspeed(a0)
	swap	d0
	move.w	d0,xposi+2(a0)
	clr.w	yposi+2(a0)
	rts
?yposi:
	move.w	yposi(a0),d1
	sub.w	moveyposi(a0),d1
	beq.b	?yposi2
	ext.l	d1
	asl.l	#8,d1
	divs	d0,d1	*y/x
	neg.w	d1
?yposi2:
	move.w	d1,yspeed(a0)
	move.w	d2,xspeed(a0)
	swap	d1
	move.w	d1,yposi+2(a0)
	clr.w	xposi+2(a0)
	rts

kassyapositbl:
	dc.w	kassyaposi_0-kassyapositbl
	dc.w	kassyaposi_1-kassyapositbl
	dc.w	kassyaposi_2-kassyapositbl
kassyaposi_0:	;chank 2
	dc.w	10*4
	dc.w	$40-$40,$000
	dc.w	$2a-$40,$00a
	dc.w	$20-$40,$020
	dc.w	$20-$40,$0e0
	dc.w	$2a-$40,$0f6
	dc.w	$40-$40,$100
	dc.w	$56-$40,$0f6
	dc.w	$60-$40,$0e0
	dc.w	$60-$40,$020
	dc.w	$56-$40,$00a

kassyaposi_1:	;chank 3
	dc.w	10*4
	dc.w	$40-$40,$000
	dc.w	$2a-$40,$00a
	dc.w	$20-$40,$020
	dc.w	$20-$40,$160
	dc.w	$2a-$40,$176
	dc.w	$40-$40,$180
	dc.w	$56-$40,$176
	dc.w	$60-$40,$160
	dc.w	$60-$40,$020
	dc.w	$56-$40,$00a

kassyaposi_2:	;chank 4
	dc.w	10*4
	dc.w	$40-$40,$000
	dc.w	$2a-$40,$00a
	dc.w	$20-$40,$020
	dc.w	$20-$40,$1e0
	dc.w	$2a-$40,$1f6
	dc.w	$40-$40,$200
	dc.w	$56-$40,$1f6
	dc.w	$60-$40,$1e0
	dc.w	$60-$40,$020
	dc.w	$56-$40,$00a

;------------------------------------------------------------------------------
kassyatbl:
	dc.w	kassya410-kassyatbl
	dc.w	kassya411-kassyatbl
	dc.w	kassya412-kassyatbl
kassya410:	;chank 2
	dc.w	8-1
	dc.w	$0000+$40-$40,$0000+$000,$01
	dc.w	$0000+$20-$40,$0000+$03a,$03
	dc.w	$0000+$20-$40,$0000+$080,$03
	dc.w	$0000+$20-$40,$0000+$0c6,$03
	dc.w	$0000+$40-$40,$0000+$100,$06
	dc.w	$0000+$60-$40,$0000+$0c6,$08
	dc.w	$0000+$60-$40,$0000+$080,$08
	dc.w	$0000+$60-$40,$0000+$03a,$08
kassya411:	;chank 3
	dc.w	8-1
	dc.w	$0000+$40-$40,$0000+$000,$11
	dc.w	$0000+$20-$40,$0000+$05a,$13
	dc.w	$0000+$20-$40,$0000+$0c0,$13
	dc.w	$0000+$20-$40,$0000+$126,$13
	dc.w	$0000+$40-$40,$0000+$180,$16
	dc.w	$0000+$60-$40,$0000+$126,$18
	dc.w	$0000+$60-$40,$0000+$0c0,$18
	dc.w	$0000+$60-$40,$0000+$05a,$18
kassya412:	;chank 4
	dc.w	8-1
	dc.w	$0000+$40-$40,$0000+$000,$21
	dc.w	$0000+$20-$40,$0000+$07a,$23
	dc.w	$0000+$20-$40,$0000+$100,$23
	dc.w	$0000+$20-$40,$0000+$186,$23
	dc.w	$0000+$40-$40,$0000+$200,$26
	dc.w	$0000+$60-$40,$0000+$186,$28
	dc.w	$0000+$60-$40,$0000+$100,$28
	dc.w	$0000+$60-$40,$0000+$07a,$28
;------------------------------------------------------------------------------
kassyapat:
	dc.w	kassyasp0-kassyapat
kassyasp0:
; PULLCAR.DS       Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$0000,$f0
	spno	$f8,$05,$0800,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
