	list off
	include	equ.lib
	include macro.lib
	list on

	.public	kassya,kassyapat,kassyaspdset
	.extern	frameout,frameout2,speedset2,sinset,emycol_r,emycol_d
	.extern	actionsub,actwkchk,rideonchk,ridechk,rideplayset,asettbl
	.extern	frameoutchk,soundset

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
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
?jump:
	bra.w	actionsub
?frameout:
	cmpi.b	#2,stageno+1
	bne.b	?jump2
*	tst.b	frameoutflag(a0)
*	beq.b	?jump2
	cmpi.w	#-$80,d0
	bcc.b	?jump
?jump2:
	move.b	kassya_no(a0),d0
	bpl.w	frameout
	andi.w	#$7f,d0
	lea	kassyaflag0,a2
	bclr.b	#0,(a2,d0.w)
	bra.w	frameout
kassya_move_tbl:
	dc.w	kassyainit-kassya_move_tbl
	dc.w	kassyadai-kassya_move_tbl
	dc.w	kassyaride-kassya_move_tbl
	dc.w	kassyamove-kassya_move_tbl
kassyainit:
	move.b	userflag(a0),d0
	bmi.w	kassyainit2
	addq.b	#word,r_no0(a0)
*	move.b	#$00,userflag(a0)
	move.l	#kassyapat,patbase(a0)
	move.w	#$43f6,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	cmpi.b	#$7f,userflag(a0)
	bne.b	?jump0
	addq.b	#word*2,r_no0(a0)
	move.w	#$03f6,sproffset(a0)
	move.b	#1,sprpri(a0)
	bra.w	kassyamove
?jump0:
	move.b	#4,patno(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.w	d0,d1
	lsr.w	#4-1,d0
	andi.w	#$0f*2,d0
	lea	kassyapositbl(pc),a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,movecnt(a0)
	move.w	(a2)+,xposi_m(a0)
	move.l	a2,moveadr(a0)
	andi.w	#$0f,d1
	lsl.w	#2,d1
	move.b	d1,movecnt(a0)
	move.b	#4,movecntadd(a0)
	tst.b	kassyaflag
	beq.b	?jump
	move.b	#1,kassya_flag(a0)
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
	move.w	0(a2,d1.w),movexposi(a0)
	move.w	2(a2,d1.w),moveyposi(a0)
	bsr.w	kassyaspdset
	bra.w	kassyadai
kassyainit2:
	move.b	d0,kassya_no(a0)
	andi.w	#$7f,d0
	lea	kassyaflag0,a2
	bset.b	#0,(a2,d0.w)
	bne.w	frameout
	add.w	d0,d0
	andi.w	#$0f*2,d0

	comment				@
	move.w	d0,-(sp)
	lea	kassyapositbl(pc),a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d1
	move.w	(a2)+,d2
	lsr.w	#2,d1
	subq.w	#1,d1
	movea.l	a0,a1
	ori.b	#af_scra,actflg(a0)
	moveq	#0,d3
	cmpi.b	#$84,kassya_no(a0)
	bcs.b	?jump
	moveq	#1,d3
	bra.b	?jump
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	#kassya_act,actno(a1)
	move.w	(a2)+,xposi(a1)
	move.w	(a2)+,yposi(a1)
	move.w	d2,xposi_m(a1)
	move.b	d3,frameoutflag(a1)
	addq.b	#word*3,r_no0(a1)
	move.l	#kassyapat,patbase(a1)
	move.w	#$03f6,sproffset(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#3,sprpri(a1)
?worknai:
	dbra	d1,?loop
	move.w	(sp)+,d0
					@
	addi.w	#7*4*2*2,d0
	lea	asettbl,a2
	adda.w	(a2,d0.w),a2
	move.w	(a2)+,d1
	movea.l	a0,a1
	bra.b	?jump2
?loop2:
	bsr.w	actwkchk
	bne.b	?worknai2		;z=0:ok	z=1:no
?jump2:
	move.b	#kassya_act,actno(a1)
	move.w	(a2)+,xposi(a1)
	move.w	(a2)+,yposi(a1)
	move.w	(a2)+,d0
	move.b	d0,userflag(a1)
*	move.b	d3,frameoutflag(a1)
?worknai2:
	dbra	d1,?loop2
	addq.l	#4,sp
*	move.b	#1,kassyasound(a0)
	rts
*	bra.w	kassyamove
kassyadai:
	comment				@
	tst.b	kassyasound(a0)
	beq.b	?jump
*	tst.b	actflg(a0)
*	bpl.b	?jump
	move.b	systemtimer+3,d0
	andi.b	#$7,d0
	bne.b	?jump
	move.w	#$bf,d0
	jsr	soundset
?jump:
					@
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	rideonchk
	bra.w	kassyasub
kassyaride:
	comment				@
	tst.b	kassyasound(a0)
	beq.b	?jump
*	tst.b	actflg(a0)
*	bpl.b	?jump
	move.b	systemtimer+3,d0
	andi.b	#$7,d0
	bne.b	?jump
	move.w	#$bf,d0
	jsr	soundset
?jump:
					@
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	ridechk
	move.w	xposi(a0),-(sp)
	bsr.w	kassyasub
	move.w	(sp)+,d2
	jmp	rideplayset
kassyamove:
	move.w	gametimer,d0
	andi.w	#$03,d0
	bne.b	?end
	moveq	#1,d1
	tst.b	kassyaflag
	beq.b	?jump
	neg.b	d1
?jump:
	add.b	d1,patno(a0)
	andi.b	#3,patno(a0)
?end:
	addq.l	#4,sp
	bra.w	frameoutchk
;------------------------------------------------------------------------------
kassyasub:
	tst.b	switchflag+14
	beq.b	?jump
	tst.b	kassya_flag(a0)
	bne.b	?jump
	move.b	#1,kassya_flag(a0)
	move.b	#1,kassyaflag
	neg.b	movecntadd(a0)
	bra.b	?jump1
?jump:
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
	move.w	0(a1,d1.w),movexposi(a0)
	move.w	2(a1,d1.w),moveyposi(a0)
	bsr.w	kassyaspdset
?end:
	bsr.w	speedset2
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
	dc.w	kassyaposi_3-kassyapositbl
	dc.w	kassyaposi_4-kassyapositbl
	dc.w	kassyaposi_5-kassyapositbl

*	dc.w	$1078,$021a,$10be,$0260,$10be,$0394
*	dc.w	$108c,$03c6,$1022,$0390,$1022,$0246
kassyaposi_0:	*stage 1
	dc.w	6*4
	dc.w	$1000+112
	dc.w	$1000+120,$0200+026
	dc.w	$1000+190,$0200+096
	dc.w	$1000+190,$0300+147
	dc.w	$1000+140,$0300+197
	dc.w	$1000+034,$0300+144
	dc.w	$1000+034,$0200+068
kassyaposi_1:	*stage 1
	dc.w	5*4
	dc.w	$1200+128
	dc.w	$1200+126,$0200+128
	dc.w	$1200+206,$0200+208
	dc.w	$1200+206,$0400+110
	dc.w	$1200+050,$0400+032
	dc.w	$1200+050,$0200+204
kassyaposi_2:	*stage 2
	dc.w	4*4
	dc.w	$0d00+104
	dc.w	$0d00+034,$0400+130
	dc.w	$0d00+034,$0500+222
	dc.w	$0d00+174,$0500+222
	dc.w	$0d00+174,$0400+130
kassyaposi_3:	*stage 2
	dc.w	4*4
	dc.w	$0d00+160
	dc.w	$0d00+098,$0300+162
	dc.w	$0d00+238,$0300+162
	dc.w	$0d00+238,$0400+222
	dc.w	$0d00+098,$0400+222
kassyaposi_4:	*stage 3
	dc.w	5*4
	dc.w	$0d00+000
	dc.w	$0c00+172,$0200+066
	dc.w	$0d00+222,$0200+066
	dc.w	$0d00+222,$0300+222
	dc.w	$0c00+082,$0300+222
	dc.w	$0c00+082,$0200+156
kassyaposi_5:	*stage 3
	dc.w	4*4
	dc.w	$1300+000
	dc.w	$1200+082,$0200+010
	dc.w	$1300+222,$0200+010
	dc.w	$1300+222,$0200+190
	dc.w	$1200+082,$0200+190

;------------------------------------------------------------------------------
kassyapat:
	dc.w	kassyasp0-kassyapat
	dc.w	kassyasp1-kassyapat
	dc.w	kassyasp2-kassyapat
	dc.w	kassyasp3-kassyapat
	dc.w	kassyasp4-kassyapat
kassyasp0	equ	$
; KASSYA1          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$00,$f0

kassyasp1	equ	$
; KASSYA2          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$10,$f0

kassyasp2	equ	$
; KASSYA3          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$20,$f0

kassyasp3	equ	$
; KASSYA3          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$30,$f0

kassyasp4	equ	$
; K_DAI            Ｈサイズ 032 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$0d,$00,$40,$f0

;------------------------------------------------------------------------------
	end
