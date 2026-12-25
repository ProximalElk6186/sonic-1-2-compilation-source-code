	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.extern	sync,divdevcnt
	.public colorset,colorset2,fadein,fadeout,fadein0,fadein1,fadeout1
	.public	flashin,flashout,flashout1
	.public	lclchg,clchgctr,clchgadva,colorset3,colorset4

;-------------------------------------------------------
;	color change controle
;-------------------------------------------------------
clchgctr:
	moveq	#0,d2	;keep
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	move.w	clchgctrtbl(pc,d0.w),d0
	jmp	clchgctrtbl(pc,d0.w)
clchgctrtbl:
	dc.w	clchgst1-clchgctrtbl
	dc.w	clchgst2-clchgctrtbl
	dc.w	clchgst3-clchgctrtbl
	dc.w	clchgst4-clchgctrtbl
	dc.w	clchgst5-clchgctrtbl
	dc.w	clchgst6-clchgctrtbl
	dc.w	clchgst7-clchgctrtbl
clchgadva:
	lea	cladva,a0
	bra.b	clchgstsub
clchgst7:
clchgst1:
;zone 1 color change
	lea	clst1_1,a0
clchgstsub:
	subq.w	#1,clchgtim		; color change timer
	bpl.b	?end
	move.w	#6-1,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addq.w	#1,clchgcnt		; color change counter
	andi.w	#3,d0
	lsl.w	#3,d0
*	lea	clst1_1,a0
	lea	colorwk+$28*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
	;
?end:
	rts
clchgst2:
;zone 2 color change
	subq.w	#1,clchgtim		; color change timer
	bpl.b	?jump
	move.w	#3-1,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addq.w	#1,clchgcnt		; color change counter
	andi.w	#3,d0
	lsl.w	#3,d0
	lea	clst2_1,a0
	cmpi.b	#3,stageno+1
	bne.b	?jump0
	lea	clst2_4,a0
?jump0:
	lea	colorwk+$2b*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
	lea	colorwk3+$2b*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
?jump:
	move.w	gametimer,d0
	andi.w	#7,d0
	move.b	clchgst2tbl(pc,d0.w),d0
	beq.b	?end
	moveq	#1,d1
	tst.b	kassyaflag
	beq.b	?jump2
	neg.w	d1
?jump2:
	move.w	clchgcnt1,d0		; color change counter
	andi.w	#3,d0
	add.w	d1,d0
	cmpi.w	#3,d0
	bcs.b	?jump3
	move.w	d0,d1
	moveq	#0,d0
	tst.w	d1
	bpl.b	?jump3
	moveq	#3-1,d0
?jump3:
	move.w	d0,clchgcnt1		; color change counter
	add.w	d0,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	lea	clst2_2,a0
	lea	colorwk+$3b*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.w	4(a0,d0.w),(a1)
	lea	clst2_3,a0
	lea	colorwk3+$3b*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.w	4(a0,d0.w),(a1)
	;
?end:
	rts
clchgst2tbl:
	dc.b	1,0,0,1,0,0,1,0
clchgst3:
;zone 3 color change
	rts
clchgst4:
;zone 4 color change
	subq.w	#1,clchgtim		; color change timer
	bpl.b	?end
	move.w	#08-1,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addq.w	#1,d0
	cmpi.w	#6,d0
	bcs.b	?jump
	moveq	#0,d0
?jump:
	move.w	d0,clchgcnt		; color change counter

	move.w	d0,d1
	add.w	d1,d1
	add.w	d1,d0
	add.w	d0,d0
	lea	clst4_1,a0
	lea	colorwk+$2b*2,a1
	move.w	0(a0,d0.w),(a1)
	move.l	2(a0,d0.w),4(a1)
	;
?end:
	rts
clchgst5:
;zone 5 color change
	subq.w	#1,clchgtim		; color change timer
	bpl.b	?end
	move.w	#6-1,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addq.w	#1,clchgcnt		; color change counter
	andi.w	#3,d0
	lsl.w	#2,d0
	move.w	d0,d1
	add.w	d0,d0
	lea	clst5_1,a0
	lea	colorwk+$37*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
	;
	lea	clst5_2,a0
	lea	colorwk+$3b*2,a1
	move.w	0(a0,d1.w),(a1)
	move.w	2(a0,d1.w),4(a1)
	;
?end:
	rts
clchgst6:
;zone 6 color change
	lea	clchgst6tbl,a2
	tst.b	stageno+1
	beq.b	?jump0
	lea	clchgst6tbl2,a2
?jump0:
	lea	clchgcnt1,a1
	move.w	(a2)+,d1
?loop:
	subq.b	#1,(a1)			; color change timer
	bmi.b	?jump
	addq.l	#2,a1
	addq.l	#6,a2
	bra.b	?jump3
?jump:
	move.b	(a2)+,(a1)+		; color change timer
	;
	move.b	(a1),d0			; color change counter
	addq.b	#1,d0
	cmp.b	(a2)+,d0
	bcs.b	?jump2
	moveq	#0,d0
?jump2:
	move.b	d0,(a1)+		; color change counter
	;
	andi.w	#$0f,d0
	add.w	d0,d0
	movea.w	(a2)+,a0
	movea.w	(a2)+,a3
	move.w	0(a0,d0.w),(a3)
?jump3:
	dbra	d1,?loop
clchgst6_2:
	subq.w	#1,clchgtim		; color change timer
	bpl.b	?end
	lea	clst6_4,a0
	move.w	#02-1,clchgtim		; color change timer
	tst.b	stageno+1
	beq.b	?jump
	lea	clst6_d,a0
	move.w	#01-1,clchgtim		; color change timer
?jump:
	;
	moveq	#-1,d1
	tst.b	kassyaflag
	beq.b	?jump2
	neg.w	d1
?jump2:
	move.w	clchgcnt,d0		; color change counter
	andi.w	#3,d0
	add.w	d1,d0
	cmpi.w	#3,d0
	bcs.b	?jump3
	move.w	d0,d1
	moveq	#0,d0
	tst.w	d1
	bpl.b	?jump3
	moveq	#3-1,d0
?jump3:
	move.w	d0,clchgcnt		; color change counter
	add.w	d0,d0
*	lea	clst6_4,a0
	lea	colorwk+$2c*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.w	4(a0,d0.w),(a1)
?end:
	rts

*clchgst7:
;test stage color change
*	rts

cladva:
;adva color change
	dc.w	$c42,$e86,$eca,$eec	;0
	dc.w	$eec,$c42,$e86,$eca	;1
	dc.w	$eca,$eec,$c42,$e86	;2
	dc.w	$e86,$eca,$eec,$c42	;3

clst1_1:
;zone 1 color change
	dc.w	$a86,$e86,$ea8,$eca	;0
	dc.w	$eca,$a86,$e86,$ea8	;1
	dc.w	$ea8,$eca,$a86,$e86	;2
	dc.w	$e86,$ea8,$eca,$a86	;3

*	dc.w	$680,$8a2,$ac4,$ce6	;0
*	dc.w	$ce6,$680,$8a2,$ac4	;1
*	dc.w	$ac4,$ce6,$680,$8a2	;2
*	dc.w	$8a2,$ac4,$ce6,$680	;3

*	dc.w	$c42,$e86,$eca,$eec	;0
*	dc.w	$eec,$c42,$e86,$eca	;1
*	dc.w	$eca,$eec,$c42,$e86	;2
*	dc.w	$e86,$eca,$eec,$c42	;3

*	dc.w	$c20,$e62,$ea6,$eca	;0
*	dc.w	$eca,$c20,$e62,$ea6	;1
*	dc.w	$ea6,$eca,$c20,$e62	;2
*	dc.w	$e62,$ea6,$eca,$c20	;3
clst2_1:
;zone 2 color change
	dc.w	$680,$ce6,$ac4,$8a2	;0
	dc.w	$ce6,$ac4,$8a2,$680	;1
	dc.w	$ac4,$8a2,$680,$ce6	;2
	dc.w	$8a2,$680,$ce6,$ac4	;3
clst2_2:
;zone 2 color change
	dc.w	$aaa,$666,$222	;0
	dc.w	$666,$222,$aaa	;1
	dc.w	$222,$aaa,$666	;2
clst2_3:
;zone 2 color change
	dc.w	$8a8,$464,$020	;0
	dc.w	$464,$020,$8a8	;1
	dc.w	$020,$8a8,$464	;2
clst2_4:
;zone 6-3 color change
	dc.w	$ece,$e8c,$a48,$826	;0
	dc.w	$e8c,$a48,$826,$ece	;1
	dc.w	$a48,$826,$ece,$e8c	;2
	dc.w	$826,$ece,$e8c,$a48	;3
clst3_1:
;zone 3 color change
	dc.w	$eee,$008,$00e,$04e,$08e,$0ee	;0
	dc.w	$0ee,$eee,$008,$00e,$04e,$08e	;1
	dc.w	$08e,$0ee,$eee,$008,$00e,$04e	;2
	dc.w	$04e,$08e,$0ee,$eee,$008,$00e	;3
	dc.w	$00e,$04e,$08e,$0ee,$eee,$008	;4
	dc.w	$008,$00e,$04e,$08e,$0ee,$eee	;5
clst4_1:
;zone 4 color change
	dc.w	$ee0,$006,$066	;0
	dc.w	$aa0,$00a,$022	;1
	dc.w	$660,$00e,$066	;2
	dc.w	$220,$00a,$0aa	;3
	dc.w	$660,$006,$0ee	;4
	dc.w	$aa0,$002,$0aa	;5
clst5_1:
;zone 5 color change
	dc.w	$0ee,$0aa,$066,$022	;0
	dc.w	$0aa,$066,$022,$0ee	;1
	dc.w	$066,$022,$0ee,$0aa	;2
	dc.w	$022,$0ee,$0aa,$066	;3
clst5_2:
;zone 5 color change
	dc.w	$00e,$eee	;0
	dc.w	$66e,$e88	;1
	dc.w	$eee,$c00	;2
	dc.w	$66e,$e88	;3
*	dc.w	$00e,$eee,$e88	;0
*	dc.w	$66e,$e88,$e22	;1
*	dc.w	$eee,$c00,$c00	;2
*	dc.w	$66e,$e88,$e22	;3

;zone 6 color change
clchgst6tbl:
	dc.w	9-1
	dc.w	(08-1)*$100+$08,clst6_1.and.$ffff,(colorwk+$28*2).and.$ffff
	dc.w	(14-1)*$100+$08,clst6_2.and.$ffff,(colorwk+$29*2).and.$ffff
	dc.w	(15-1)*$100+$08,clst6_3.and.$ffff,(colorwk+$37*2).and.$ffff
	dc.w	(12-1)*$100+$08,clst6_5.and.$ffff,(colorwk+$38*2).and.$ffff
	dc.w	(08-1)*$100+$08,clst6_6.and.$ffff,(colorwk+$39*2).and.$ffff
	dc.w	(29-1)*$100+$10,clst6_7.and.$ffff,(colorwk+$3f*2).and.$ffff

	dc.w	(04-1)*$100+$03,clst6_8.and.$ffff,(colorwk+$3c*2).and.$ffff
	dc.w	(04-1)*$100+$03,clst6_9.and.$ffff,(colorwk+$3d*2).and.$ffff
	dc.w	(04-1)*$100+$03,clst6_a.and.$ffff,(colorwk+$3e*2).and.$ffff
clchgst6tbl2:
	dc.w	7-1
	dc.w	(08-1)*$100+$08,clst6_1.and.$ffff,(colorwk+$28*2).and.$ffff
	dc.w	(14-1)*$100+$08,clst6_2.and.$ffff,(colorwk+$29*2).and.$ffff

	dc.w	(10-1)*$100+$08,clst6_b.and.$ffff,(colorwk+$38*2).and.$ffff
*	dc.w	(07-1)*$100+$02,clst6_c.and.$ffff,(colorwk+$39*2).and.$ffff
	dc.w	(08-1)*$100+$08,clst6_6.and.$ffff,(colorwk+$39*2).and.$ffff

	dc.w	(04-1)*$100+$03,clst6_8.and.$ffff,(colorwk+$3c*2).and.$ffff
	dc.w	(04-1)*$100+$03,clst6_9.and.$ffff,(colorwk+$3d*2).and.$ffff
	dc.w	(04-1)*$100+$03,clst6_a.and.$ffff,(colorwk+$3e*2).and.$ffff

;zone 6 color change
clst6_1:	*$38
	dc.w	$044,$ea0,$044,$ea0,$0e8,$0e8,$044,$e4e
clst6_2:	*$39
	dc.w	$0ee,$08e,$00e,$008,$008,$00e,$08e,$0ee
clst6_3:	*$47
	dc.w	$00a,$00a,$008,$006,$004,$004,$006,$008
clst6_4:	*$3c $3d $3e
	dc.w	$caa,$866,$422,$caa,$866,$422

clst6_5:	*$48
	dc.w	$00e,$00e,$00a,$008,$006,$006,$008,$00a
clst6_6:	*$49
	dc.w	$ce6,$ce6,$ac4,$8a2,$680,$680,$8a2,$ac4
clst6_7:	*$4f
	dc.w	$ea0,$e86,$e6a,$e4e,$88e,$4ae,$2ce,$0ee
	dc.w	$0ee,$2ce,$4ae,$88e,$e4e,$e6a,$e86,$ea0
clst6_8:	*$4c $4d $4e
	dc.w	$eae
clst6_9:	*$4c $4d $4e
	dc.w	$e4e
clst6_a:	*$4c $4d $4e
	dc.w	$808,$eae,$e4e

clst6_b:	*$48
	dc.w	$ea0,$ea0,$a64,$64a,$00e,$00e,$64a,$a64
*clst6_c:	*$49
*	dc.w	$048,$08e

clst6_d:	*$3c $3d $3e
	dc.w	$eec,$aa6,$660,$eec,$aa6,$660

;-------------------------------------------------------
;	fade in color change
;-------------------------------------------------------
fadein:
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
fadein0:
	moveq	#0,d0
	lea	colorwk,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	moveq	#0,d1
	move.b	colorcnt,d0
?loop:
	move.w	d1,(a0)+
	dbra	d0,?loop
	;
	move.w	#7*3-1+1,d4			; counter
?loop1:
	move.b	#fadeint_fl,int_flg
	bsr.w	sync
	bsr.b	fadein1
	bsr.w	divdevcnt
	dbra	d4,?loop1
	rts
fadein1:
	moveq	#0,d0
	lea	colorwk,a0
	lea	colorwk2,a1
	move.b	startcolor,d0
	adda.w	d0,a0
	adda.w	d0,a1
	move.b	colorcnt,d0
?loop2:
	bsr.b	fadein2
	dbra	d0,?loop2
	cmpi.b	#2-1,stageno
	bne.b	?end
	moveq	#0,d0
	lea	colorwk3,a0
	lea	colorwk4,a1
	move.b	startcolor,d0
	adda.w	d0,a0
	adda.w	d0,a1
	move.b	colorcnt,d0
?loop3:
	bsr.b	fadein2
	dbra	d0,?loop3
?end:
	rts
fadein2:
	move.w	(a1)+,d2
	move.w	(a0),d3
	cmp.w	d2,d3
	beq.b	?end
	move.w	d3,d1
	addi.w	#$200,d1
	cmp.w	d2,d1
	bhi.b	?jump2
	move.w	d1,(a0)+
	rts
?jump2:
	move.w	d3,d1
	addi.w	#$020,d1
	cmp.w	d2,d1
	bhi.b	?jump3
	move.w	d1,(a0)+
	rts
?jump3:
	addq.w	#2,(a0)+
	rts
?end:
	addq.w	#2,a0
	rts
;-------------------------------------------------------
;	fade out color change
;-------------------------------------------------------
fadeout:
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
fadeout0:
	move.w	#7*3-1+1,d4			; counter
?loop1:
	move.b	#fadeint_fl,int_flg
	bsr.w	sync
	bsr.b	fadeout1
	bsr.w	divdevcnt
	dbra	d4,?loop1
	rts
fadeout1:
	moveq	#0,d0
	lea	colorwk,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.b	colorcnt,d0
?loop2:
	bsr.b	fadeout2
	dbra	d0,?loop2
*	cmpi.b	#2-1,stageno
*	bne.b	?end
	moveq	#0,d0
	lea	colorwk3,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.b	colorcnt,d0
?loop3:
	bsr.b	fadeout2
	dbra	d0,?loop3
?end:
	rts
fadeout2:
	move.w	(a0),d2
	beq.b	?end
	move.w	d2,d1
	andi.w	#$00e,d1
	beq.b	?jump2
	subq.w	#$002,(a0)+
	rts
?jump2:
	move.w	d2,d1
	andi.w	#$0e0,d1
	beq.b	?jump3
	subi.w	#$020,(a0)+
	rts
?jump3:
	move.w	d2,d1
	andi.w	#$e00,d1
	beq.b	?end
	subi.w	#$200,(a0)+
	rts
?end:
	addq.w	#2,a0
	rts

;-------------------------------------------------------
;	flash in color change
;-------------------------------------------------------
flashin:
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
flashin0:
	moveq	#0,d0
	lea	colorwk,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.w	#$0eee,d1
	move.b	colorcnt,d0
?loop:
	move.w	d1,(a0)+
	dbra	d0,?loop
	;
	move.w	#7*3-1+1,d4			; counter
?loop1:
	move.b	#fadeint_fl,int_flg
	bsr.w	sync
	bsr.b	flashin1
	bsr.w	divdevcnt
	dbra	d4,?loop1
	rts
flashin1:
	moveq	#0,d0
	lea	colorwk,a0
	lea	colorwk2,a1
	move.b	startcolor,d0
	adda.w	d0,a0
	adda.w	d0,a1
	move.b	colorcnt,d0
?loop2:
	bsr.b	flashin2
	dbra	d0,?loop2
	cmpi.b	#2-1,stageno
	bne.b	?end
	moveq	#0,d0
	lea	colorwk3,a0
	lea	colorwk4,a1
	move.b	startcolor,d0
	adda.w	d0,a0
	adda.w	d0,a1
	move.b	colorcnt,d0
?loop3:
	bsr.b	flashin2
	dbra	d0,?loop3
?end:
	rts
flashin2:
	move.w	(a1)+,d2
	move.w	(a0),d3
	cmp.w	d2,d3
	beq.b	?end
	move.w	d3,d1
	subi.w	#$200,d1
	bcs.b	?jump2
	cmp.w	d2,d1
	bcs.b	?jump2
	move.w	d1,(a0)+
	rts
?jump2:
	move.w	d3,d1
	subi.w	#$020,d1
	bcs.b	?jump3
	cmp.w	d2,d1
	bcs.b	?jump3
	move.w	d1,(a0)+
	rts
?jump3:
	subq.w	#2,(a0)+
	rts
?end:
	addq.w	#2,a0
	rts
;-------------------------------------------------------
;	flash out color change
;-------------------------------------------------------
flashout:
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
flashout0:
	move.w	#7*3-1+1,d4			; counter
?loop1:
	move.b	#fadeint_fl,int_flg
	bsr.w	sync
	bsr.b	flashout1
	bsr.w	divdevcnt
	dbra	d4,?loop1
	rts
flashout1:
	moveq	#0,d0
	lea	colorwk,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.b	colorcnt,d0
?loop2:
	bsr.b	flashout2
	dbra	d0,?loop2
*	cmpi.b	#2-1,stageno
*	bne.b	?end
	moveq	#0,d0
	lea	colorwk3,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.b	colorcnt,d0
?loop3:
	bsr.b	flashout2
	dbra	d0,?loop3
?end:
	rts
flashout2:
	move.w	(a0),d2
	cmpi.w	#$eee,d2
	beq.b	?end
	move.w	d2,d1
	andi.w	#$00e,d1
	cmpi.w	#$00e,d1
	beq.b	?jump2
	addq.w	#$002,(a0)+
	rts
?jump2:
	move.w	d2,d1
	andi.w	#$0e0,d1
	cmpi.w	#$0e0,d1
	beq.b	?jump3
	addi.w	#$020,(a0)+
	rts
?jump3:
	move.w	d2,d1
	andi.w	#$e00,d1
	cmpi.w	#$e00,d1
	beq.b	?end
	addi.w	#$200,(a0)+
	rts
?end:
	addq.w	#2,a0
	rts

;-------------------------------------------------------
;	logo color change
;-------------------------------------------------------
;	move.w	#-10,clchgcnt		; color change counter
lclchg:
	tst.b	clchgtim+1		; color change timer
	bne.b	lclchg2
	lea	colorwk+$10*2,a1
	lea	cllogo,a0
	moveq	#6-1,d1
	move.w	clchgcnt,d0		; color change counter
?jump:
	bpl.b	?jump2
	addq.w	#2,a0
	subq.w	#1,d1
	addq.w	#2,d0
	bra.b	?jump
?jump2:
?loop2:
	move.w	d0,d2
	andi.w	#$1e,d2
	bne.b	?jump3
	addq.w	#2,d0
?jump3:
	cmpi.w	#$30*2,d0
	bcc.b	?jump4
	move.w	(a0)+,(a1,d0.w)
?jump4:
	addq.w	#2,d0
	dbra	d1,?loop2
	move.w	clchgcnt,d0		; color change counter
	addq.w	#2,d0
	move.w	d0,d2
	andi.w	#$1e,d2
	bne.b	?jump5
	addq.w	#2,d0
?jump5:
	cmpi.w	#$32*2,d0
	blt.b	?jump6
	move.w	#$401,clchgtim		; color change timer
	moveq	#-12,d0
?jump6:
	move.w	d0,clchgcnt		; color change counter
?end:
	moveq	#1,d0
	rts
lclchg2:
	subq.b	#1,clchgtim		; color change timer
	bpl.b	?end
	move.b	#05-1,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addi.w	#12,d0
	cmpi.w	#4*12,d0
	bcs.b	?jump
	moveq	#0,d0
	rts
?jump:
	move.w	d0,clchgcnt		; color change counter
	lea	cllogo2,a0
	lea	(a0,d0.w),a0
	lea	colorwk+$02*2,a1
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.w	(a0)+,(a1)
	lea	colorwk+$10*2,a1
	moveq	#0,d0
	moveq	#15*3-1,d1
?loop:
	move.w	d0,d2
	andi.w	#$1e,d2
	bne.b	?jump3
	addq.w	#2,d0
?jump3:
	move.w	(a0),(a1,d0.w)
	addq.w	#2,d0
	dbra	d1,?loop
?end:
	moveq	#1,d0
	rts
cllogo:
	dc.w	$0eee,$0eea,$0ee4,$0ec0,$0ee4,$0eea
cllogo2:
	dc.w	$0eec,$0eea,$0eea,$0eea,$0eea,$0eea
	dc.w	$0eec,$0eea,$0ee4,$0ec0,$0ec0,$0ec0
	dc.w	$0eec,$0eea,$0ee4,$0ec0,$0ea0,$0e60
	dc.w	$0eea,$0ee4,$0ec0,$0ea0,$0e80,$0e00

;-------------------------------------------------------
;	color set
;-------------------------------------------------------
;00	logo
;01	adva
;02	game

cdat	macro	x,y,z
	dc.l	x
	dc.w	y.and.$ffff,z-1
	endm

colorset:
	lea	colortbl,a1
	lsl.w	#3,d0
	adda.w	d0,a1
	movea.l	(a1)+,a2
	movea.w	(a1)+,a3
	adda.w	#$80,a3
	move.w	(a1)+,d7
?loop:
	move.l	(a2)+,(a3)+
	dbra	d7,?loop
	rts
colorset2:
	lea	colortbl,a1
	lsl.w	#3,d0
	adda.w	d0,a1
	movea.l	(a1)+,a2
	movea.w	(a1)+,a3
	move.w	(a1)+,d7
?loop:
	move.l	(a2)+,(a3)+
	dbra	d7,?loop
	rts
colorset3:
	lea	colortbl,a1
	lsl.w	#3,d0
	adda.w	d0,a1
	movea.l	(a1)+,a2
	movea.w	(a1)+,a3
	suba.w	#$80,a3
	move.w	(a1)+,d7
?loop:
	move.l	(a2)+,(a3)+
	dbra	d7,?loop
	rts
colorset4:
	lea	colortbl,a1
	lsl.w	#3,d0
	adda.w	d0,a1
	movea.l	(a1)+,a2
	movea.w	(a1)+,a3
	suba.w	#$100,a3
	move.w	(a1)+,d7
?loop:
	move.l	(a2)+,(a3)+
	dbra	d7,?loop
	rts

colortbl:
	cdat	logocolor ,colorwk+00*2,64/2	; 0 logo color
	cdat	advacolor ,colorwk+00*2,64/2	; 1 adva color
	cdat	advacolor2,colorwk+00*2,64/2	; 2 adva color 2
	cdat	gamecolor ,colorwk+00*2,16/2	; 3 game color
	cdat	zone1color,colorwk+16*2,48/2	; 4 zone 1 color
	cdat	zone2color,colorwk+16*2,48/2	; 5 zone 2 color
	cdat	zone3color,colorwk+16*2,48/2	; 6 zone 3 color
	cdat	zone4color,colorwk+16*2,48/2	; 7 zone 4 color
	cdat	zone5color,colorwk+16*2,48/2	; 8 zone 5 color
	cdat	zone6color,colorwk+16*2,48/2	; 9 zone 6-1 color
	cdat	specolor  ,colorwk+00*2,64/2	;10 special color
	cdat	watercolor,colorwk+00*2,64/2	;11 water color
	cdat	zone7color,colorwk+16*2,48/2	;12 zone 6-3 color
	cdat	watercolor2,colorwk+00*2,64/2	;13 water 6-3 color
	cdat	zone6color2,colorwk+16*2,48/2	;14 zone 6-2 color
	cdat	gamecolor2,colorwk+00*2,16/2	;15 game zone 2 color
	cdat	gamecolor3,colorwk+00*2,16/2	;16 game zone 6-3 color
	cdat	specolor2 ,colorwk+00*2,64/2	;17 special color 2
	cdat	contcolor ,colorwk+00*2,32/2	;18 continue color
	cdat	endcolor  ,colorwk+00*2,64/2	;19 ending color

logocolor:
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee

**	dc.w	$0eee,$0eee,$0eea,$0ee4,$0ec0,$0ea0,$0e80,$0e60	;logo
**	dc.w	$0e00,$0e40,$0000,$0000,$0000,$0000,$0000,$0000
*	dc.w	$0000,$0eee,$0ec0,$0ea0,$0e80,$0e60,$0e40,$0e20 ;logo
*	dc.w	$0e00,$0c00,$0a00,$0800,$0600,$0000,$0000,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

*	dc.w	$0000,$0eee,$0eec,$0eca,$0ea8,$0e86,$0e64,$0e42
*	dc.w	$002e,$0000,$08ee,$08ee,$04ce,$02ae,$008e,$0000
*	dc.w	$0000,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
*	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
*	dc.w	$0800,$0eee,$0ec0,$0ea0,$0e80,$0e60,$0e40,$0e20
*	dc.w	$0e00,$0c00,$0a00,$0000,$0000,$0000,$0000,$0000

advacolor:
	dc.w	$0a20,$0600,$0c00,$0e44,$0e66,$0e88,$0eee,$00ae
	dc.w	$006a,$0026,$00ee,$0eaa,$000c,$0006,$0002,$0000
	dc.w	$0000,$0c00,$0e22,$0e44,$0e66,$0e88,$0eee,$0aaa
	dc.w	$0888,$0666,$0444,$0248,$08ae,$068c,$0000,$000e
	dc.w	$0800,$0002,$0eee,$0026,$0048,$006c,$008e,$00ce
	dc.w	$0c42,$0e86,$0eca,$0eec,$0040,$0060,$00a4,$00e8
	dc.w	$0c82,$0a02,$0c42,$0e86,$0eca,$0eec,$0eee,$0eac
	dc.w	$0e8a,$0e68,$00e8,$00a4,$0002,$0026,$006c,$00ce

advacolor2:
	dc.w	$0000,$0000,$0002,$0002,$0224,$0224,$0446,$0446
	dc.w	$0224,$0224,$0446,$0668,$0224,$0002,$0000,$0000
	dc.w	$0000,$0000,$0002,$0224,$0224,$0446,$0668,$0224
	dc.w	$0446,$0224,$0002,$0224,$0446,$0224,$0000,$0224
	dc.w	$0000,$00ee,$0000,$0000,$0000,$0000,$00ee,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0eec,$0000,$0000,$0000,$0000,$0eec,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

gamecolor:
	dc.w	$0000,$0000,$0822,$0a44,$0c66,$0e88,$0eee,$0aaa	;player
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$0004,$00ee

*	dc.w	$0800,$0000,$0608,$082a,$0a4c,$0c6e,$0eee,$0aaa
*	dc.w	$0888,$0444,$0ae4,$06a2,$00ee,$0088,$0044,$0000
zone1color:	;zone 1 color
	dc.w	$0800,$0000,$0242,$0464,$0686,$08c8,$0eee,$0aaa
	dc.w	$0888,$0444,$08ea,$046a,$00ee,$0088,$0044,$000e
	dc.w	$0e80,$0002,$0eee,$0026,$0048,$006c,$008e,$00ce
	dc.w	$0a86,$0e86,$0ea8,$0eca,$0040,$0060,$00a4,$00e8
	dc.w	$0c82,$0a02,$0c42,$0e86,$0eca,$0eec,$0eee,$0eac
	dc.w	$0e8a,$0e68,$00e8,$00a4,$0002,$0026,$006c,$00ce

zone2color:	;zone 2 color
	dc.w	$0800,$0000,$0626,$0a2a,$0c4c,$0e8e,$0eee,$0aaa
	dc.w	$0888,$0444,$08e0,$0260,$00ee,$0088,$0044,$000e
	dc.w	$0000,$0026,$0048,$006a,$028c,$04ce,$06ee,$0000
	dc.w	$0486,$0080,$0040,$0680,$0ce6,$0ac4,$08a2,$0eee
	dc.w	$0000,$0000,$0002,$0024,$0046,$0822,$0a66,$0eaa
	dc.w	$0428,$064a,$0a8e,$0aaa,$0666,$0222,$0068,$0eee

watercolor:	;zone 2 water color
	dc.w	$0000,$0000,$0220,$0442,$0662,$0884,$0eee,$0aaa	;player
	dc.w	$0888,$0444,$06aa,$0266,$0048,$0024,$0002,$00ee
	dc.w	$0800,$0000,$0226,$022a,$044c,$088e,$0eee,$0aaa
	dc.w	$0888,$0444,$06c0,$0240,$00ea,$0084,$0040,$000e
	dc.w	$0000,$0000,$0020,$0042,$0064,$0286,$04a8,$0000
	dc.w	$0264,$0040,$0020,$0680,$0ce6,$0ac4,$08a2,$0eee
	dc.w	$0000,$0000,$0000,$0020,$0242,$0240,$0462,$0684
	dc.w	$0224,$0446,$0668,$0026,$0048,$006a,$0464,$0888

zone3color:	;zone 3 color
	dc.w	$0800,$0000,$0626,$0a2a,$0c4c,$0e8e,$0eee,$0aaa
	dc.w	$0888,$0444,$08ea,$046a,$00ee,$0088,$0044,$000e
	dc.w	$0a00,$0202,$0eee,$0624,$0846,$0a68,$0c8a,$0eac
	dc.w	$0040,$0686,$08a8,$0aca,$0464,$0062,$00a4,$00e8
	dc.w	$0a00,$0402,$0eee,$0004,$0008,$000e,$008e,$00ee
	dc.w	$0820,$0a60,$0c80,$0ea0,$00a4,$00e8,$0ec0,$0624

zone4color:	;zone 4 color
	dc.w	$0800,$0000,$0260,$06a0,$08c0,$0ae0,$0eee,$0aaa
	dc.w	$0888,$0444,$08ea,$046a,$00ee,$0088,$0044,$000e
	dc.w	$0000,$0222,$0444,$0666,$0888,$0aaa,$0ccc,$06a8
	dc.w	$0486,$0264,$0042,$0ee0,$0020,$000e,$00ee,$0eee
	dc.w	$0000,$0002,$0224,$0446,$0000,$0000,$0022,$0602
	dc.w	$0400,$0a22,$0a44,$0a66,$0000,$0024,$0044,$0000

zone5color:	;zone 5 color
	dc.w	$0800,$0000,$0626,$0a2a,$0c4c,$0e8e,$0eee,$0aaa
	dc.w	$0888,$0444,$08ea,$046a,$00ee,$0088,$0044,$000e
	dc.w	$0626,$0000,$0eee,$08ae,$048c,$024a,$0028,$0006
	dc.w	$0004,$06c6,$0282,$0040,$0ac8,$0684,$0240,$0000
	dc.w	$0626,$0000,$0648,$066c,$08ae,$0aee,$0eee,$00ee
	dc.w	$00aa,$0066,$0022,$000e,$0404,$0eee,$0e48,$0202

zone6color:	;zone 6-1 color
	dc.w	$0800,$0000,$0626,$0a2a,$0c4c,$0e8e,$0eee,$0aaa
	dc.w	$0888,$0444,$08e0,$0260,$00ee,$0088,$0044,$000e
	dc.w	$0046,$0000,$0eee,$0220,$0442,$0664,$0886,$0cca
	dc.w	$0044,$00ee,$000e,$000a,$0caa,$0866,$0422,$0006
	dc.w	$0046,$0000,$0eee,$0002,$0024,$0068,$028a,$000a
	dc.w	$000e,$0ce6,$008a,$00ce,$0eae,$0e4e,$0808,$0ea0

zone6color2:	;zone 6-2 color
	dc.w	$0800,$0000,$0626,$0a2a,$0c4c,$0e8e,$0eee,$0aaa
	dc.w	$0888,$0444,$08e0,$0260,$00ee,$0088,$0044,$000e
	dc.w	$0046,$0000,$0eee,$0220,$0442,$0664,$0886,$0cca
	dc.w	$0044,$00ee,$000e,$000a,$0caa,$0866,$0422,$0006
	dc.w	$0046,$0000,$08a8,$0000,$0000,$0020,$0242,$0464
	dc.w	$0ea0,$0048,$000a,$0006,$0eae,$0e4e,$0808,$0002

specolor:	;special stage color
	dc.w	$0400,$0000,$0822,$0a44,$0c66,$0e88,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$0004,$00ee
	dc.w	$0400,$0000,$0024,$0068,$00ac,$02ee,$0eee,$0aaa
	dc.w	$0888,$0444,$0ae4,$06a2,$00ee,$0088,$0044,$0000
	dc.w	$0400,$0000,$0204,$0628,$0a4c,$0c6e,$0ece,$0800
	dc.w	$0c42,$0e86,$0eca,$0eec,$0000,$0ee0,$0aa0,$0440
	dc.w	$0400,$0000,$0060,$00a0,$00c6,$00ea,$0aec,$0eea
	dc.w	$0ee0,$0aa0,$0880,$0660,$0440,$0ee0,$0aa0,$0440

zone7color:	;zone 6-3 color
	dc.w	$0800,$0000,$0626,$0a2a,$0c4c,$0e8e,$0eee,$0aaa
	dc.w	$0888,$0444,$08e0,$0260,$00ee,$0088,$0044,$000e
	dc.w	$0000,$0444,$0666,$0888,$0aaa,$0ccc,$0eee,$0000
	dc.w	$0c8c,$0a6a,$0848,$0ece,$0e8c,$0a48,$0826,$0eee
	dc.w	$0000,$0000,$0020,$0240,$0462,$0882,$0cc6,$0eea
	dc.w	$0282,$04a4,$08e8,$0aaa,$0666,$0222,$0684,$0eee

watercolor2:	;zone 6-3 water color
	dc.w	$0000,$0000,$0a26,$0c48,$0e6a,$0e8c,$0ece,$0cac	;player
	dc.w	$0868,$0646,$0cae,$086c,$060c,$0426,$0004,$00ee
	dc.w	$0800,$0000,$0226,$022a,$044c,$088e,$0eee,$0aaa
	dc.w	$0888,$0444,$06c0,$0240,$00ea,$0084,$0040,$000e
	dc.w	$0000,$0202,$0404,$0626,$0848,$0a6a,$0c8c,$0000
	dc.w	$0848,$0626,$0404,$0ece,$0e8c,$0a48,$0826,$0eee
	dc.w	$0000,$0000,$0000,$0200,$0402,$0644,$0866,$0a88
	dc.w	$0264,$0486,$06a8,$0026,$0048,$006a,$0604,$0aaa

gamecolor2:	;zone 2 water color
	dc.w	$0000,$0000,$0220,$0442,$0662,$0884,$0eee,$0aaa	;player
	dc.w	$0888,$0444,$06aa,$0266,$0048,$0024,$0002,$00ee

gamecolor3:	;zone 6-3 water color
	dc.w	$0000,$0000,$0a26,$0c48,$0e6a,$0e8c,$0ece,$0cac	;player
	dc.w	$0868,$0646,$0cae,$086c,$060c,$0426,$0004,$00ee

specolor2:	;special stage color
	dc.w	$0eee,$0eaa,$0eaa,$00ee,$00ee,$00ee,$08a0,$0ac0
	dc.w	$0ce0,$0eaa,$0024,$0068,$00ac,$02ee,$0eee,$04c0
	dc.w	$0eee,$0000,$0822,$0a44,$0c66,$0e88,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$0004,$0000
	dc.w	$0eee,$0000,$0204,$0628,$0a4c,$0c6e,$0ece,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0eee,$0000,$0060,$00a0,$00c6,$00ea,$0aec,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

*	dc.w	$0eee,$0eaa,$0eaa,$00ee,$00ee,$00ee,$08a0,$0ac0
*	dc.w	$0ce0,$0eaa,$0822,$0a44,$0c66,$0e88,$0eee,$04c0
*	dc.w	$0eee,$0000,$0024,$0068,$00ac,$02ee,$0eee,$0aaa
*	dc.w	$0888,$0444,$0000,$046a,$000e,$0008,$0004,$0000
*	dc.w	$0eee,$0000,$0204,$0628,$0a4c,$0c6e,$0ece,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
*	dc.w	$0eee,$0000,$0060,$00a0,$00c6,$00ea,$0aec,$0000
*	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

contcolor:	;continue color
	dc.w	$0000,$0000,$0822,$0a44,$0c66,$0e88,$0eee,$0aaa	;player
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$0004,$00ee
	dc.w	$0000,$0000,$0424,$0848,$0a6a,$0e8e,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$00ee,$0088,$0044,$0000

endcolor:	;ending color
	dc.w	$0e80,$0000,$0822,$0a44,$0c66,$0e88,$0eee,$0aaa	;player
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$0004,$00ee
	dc.w	$0e80,$0000,$0608,$082a,$0a4c,$0c6e,$0eee,$0aae
	dc.w	$066c,$022a,$08ea,$046a,$00ee,$0088,$0044,$000e
	dc.w	$0e80,$0002,$0eee,$0026,$0048,$006c,$008e,$00ce
	dc.w	$0a86,$0e86,$0ea8,$0eca,$0040,$0060,$00a4,$00e8
	dc.w	$0c82,$0a02,$0c42,$0e86,$0eca,$0eec,$0eee,$0eac
	dc.w	$0e8a,$0e68,$00e8,$00a4,$0002,$0026,$006c,$00ce

