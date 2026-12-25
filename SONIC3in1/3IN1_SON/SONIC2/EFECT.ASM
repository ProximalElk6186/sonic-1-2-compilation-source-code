;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	efectwrt,efectblockset,efectwrtsub
	xref	dmactrset,bitdevr
	xref	takicg,himawaricg,hanacg,yogancg1,yogancg2,efirecg,bomcg
	xref	bigringcg
	xref	efect00acg,efect00bcg,efect00ccg,efect00dcg
	xref	efect00ecg,efect00fcg,efect00gcg
	xref	efect04acg,efect04bcg,efect04ccg,efect04dcg,efect04ecg
	xref	efect08acg,efect08bcg
	xref	efect0aacg,efect0abcg,efect0accg,efect0adcg,efect0aecg
	xref	efect0cacg,efect0cbcg,efect0cccg
	xref	efect0dacg
	xref	efect0facg,efect0fbcg,efect0fccg

;------------------------------------------------------------------------------
;	efect cg write controle
;
efectwrt:
*	bsr.w	efectmove
*	tst.w	pauseflag
*	bne.b	?end
*	lea	vdp_data,a6
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	add.w	d0,d0
	move.w	efecttbl+2(pc,d0.w),d1
	lea	efecttbl(pc,d1.w),a2
	move.w	efecttbl(pc,d0.w),d0
	jmp	efecttbl(pc,d0.w)
?end:
	rts
efecttbl:
	dc.w	efstage00-efecttbl,efecttbl00-efecttbl
	dc.w	efstage01-efecttbl,efecttbl01-efecttbl
	dc.w	efstage02-efecttbl,efecttbl02-efecttbl
	dc.w	efstage03-efecttbl,efecttbl03-efecttbl
	dc.w	efstage04-efecttbl,efecttbl04-efecttbl
	dc.w	efstage05-efecttbl,efecttbl05-efecttbl
	dc.w	efstage06-efecttbl,efecttbl06-efecttbl
	dc.w	efstage07-efecttbl,efecttbl07-efecttbl
	dc.w	efstage08-efecttbl,efecttbl08-efecttbl
	dc.w	efstage09-efecttbl,efecttbl09-efecttbl
	dc.w	efstage0a-efecttbl,efecttbl0a-efecttbl
	dc.w	efstage0b-efecttbl,efecttbl0b-efecttbl
	dc.w	efstage0c-efecttbl,efecttbl0c-efecttbl
	dc.w	efstage0d-efecttbl,efecttbl0d-efecttbl
	dc.w	efstage0e-efecttbl,efecttbl0e-efecttbl
	dc.w	efstage0f-efecttbl,efecttbl0f-efecttbl
	dc.w	efstage10-efecttbl,efecttbl10-efecttbl

efstage01:
efstage02:
efstage03:
efstage06:
efstage09:
efstage0b:
efstage10:
	rts

	ifnz	0
efstage0d:
*chemical plant
	lea	efectwk,a3
	move.w	(a2)+,d6
?loop:
*	move.w	scrb_h_posit,debugwork+0
	move.w	scra_h_posit,d0
	lsr.w	#4,d0
*	moveq	#0,d0
	sub.w	scrb_h_posit,d0
*	move.w	d0,debugwork+2
	andi.w	#3,d0
	cmp.b	1(a3),d0
	beq.b	?jump2
	move.b	d0,1(a3)
?jump1:
	move.b	8(a2,d0.w),d0
	lsl.w	#5,d0
	move.w	4(a2),d2
	move.l	(a2),d1
	andi.l	#$00ffffff,d1
	add.l	d0,d1
	moveq	#0,d3
	move.b	7(a2),d3
	lsl.w	#5-1,d3
	jsr	dmactrset
?jump2:
	move.b	6(a2),d0
	tst.b	(a2)
	bpl.b	?jump3
	add.b	d0,d0
?jump3:
	addq.b	#1,d0
	andi.w	#$00fe,d0
	lea	8(a2,d0.w),a2
	addq.w	#2,a3
	dbra	d6,?loop
	rts
	endif

efstage07:
;hill top
	tst.w	dualmode		; dual mode check
	bne.w	efectwrtsub
	lea	efectwk,a3
	moveq	#0,d0
	move.w	scra_h_posit,d1
	neg.w	d1
	asr.w	#3,d1

	move.w	scra_h_posit,d0
	lsr.w	#4,d0
*	moveq	#0,d0
	add.w	d1,d0
	subi.w	#$10,d0
	divu	#48,d0
	swap	d0
	cmp.b	1(a3),d0
	beq.b	?jump2
	move.b	d0,1(a3)
?jump1:
	move.w	d0,d2
	andi.w	#7,d0
	add.w	d0,d0
	add.w	d0,d0
	add.w	d0,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	andi.w	#$38,d2
	lsr.w	#2,d2
	add.w	d2,d0
	lea	efect07chatbl(pc,d0.w),a4
	moveq	#6-1,d5
	move.w	#$500*$20,d4
?loop2:
	moveq	#-1,d1
	move.w	(a4)+,d1
	andi.l	#$00ffffff,d1
	move.w	d4,d2
	moveq	#$80/2,d3
	jsr	dmactrset
	addi.w	#4*$20,d4
	dbra	d5,?loop2
?jump2:
	bra.w	efstage07_2
efect07chatbl:
	dc.w	$01*$80,$03*$80,$05*$80,$0b*$80,$0c*$80,$0e*$80
	dc.w	$01*$80,$03*$80,$05*$80,$0b*$80,$0c*$80,$0e*$80
	dc.w	$13*$80,$15*$80,$17*$80,$19*$80,$1a*$80,$1b*$80
	dc.w	$13*$80,$15*$80,$17*$80,$19*$80,$1a*$80,$1b*$80
	dc.w	$1d*$80,$23*$80,$24*$80,$25*$80,$26*$80,$27*$80
	dc.w	$1d*$80,$23*$80,$24*$80,$25*$80,$26*$80,$27*$80
	dc.w	$28*$80,$29*$80,$2a*$80,$2b*$80,$2c*$80,$32*$80
	dc.w	$28*$80,$29*$80,$2a*$80,$2b*$80,$2c*$80,$32*$80
	dc.w	$3a*$80,$3b*$80,$3c*$80,$3f*$80,$48*$80,$4b*$80
	dc.w	$3a*$80,$3b*$80,$3c*$80,$3f*$80,$48*$80,$4b*$80
	dc.w	$4c*$80,$4d*$80,$4f*$80,$56*$80,$5e*$80,$65*$80
	dc.w	$4c*$80,$4d*$80,$4f*$80,$56*$80,$5e*$80,$65*$80
	dc.w	$6c*$80,$6d*$80,$6f*$80,$79*$80,$7a*$80,$7e*$80
	dc.w	$6c*$80,$6d*$80,$6f*$80,$79*$80,$7a*$80,$7e*$80
	dc.w	$7f*$80,$81*$80,$89*$80,$8b*$80,$91*$80,$92*$80
	dc.w	$7f*$80,$81*$80,$89*$80,$8b*$80,$91*$80,$92*$80

efstage07_2:
	lea	hscrollwork,a1
	move.w	scra_h_posit,d2
	neg.w	d2
	asr.w	#3,d2

	ifnz	0
	move.w	(a1),d0
	add.w	2(a1),d0
	add.w	4(a1),d0
	add.w	d2,d0
	cmp.w	$20(a1),d0
	beq.b	?jump4
	move.w	d0,$20(a1)
	endif

	move.l	a2,-(sp)
	lea	efect00gcg,a0
	lea	mapwk+$f8*$80,a2
	moveq	#16-1,d1
?loop3:
	move.w	(a1)+,d0
	neg.w	d0
	add.w	d2,d0
	andi.w	#$001f,d0
	lsr.w	#1,d0
	bcc.b	?jump
	addi.w	#$20*16,d0
?jump:
	lea	(a0,d0.w),a4
	lsr.w	#1,d0
	bcs.b	?jump2
	move.l	(a4)+,(a2)+
	adda.w	#$40-4,a2
	move.l	(a4)+,(a2)+
	adda.w	#$40-4,a2
	move.l	(a4)+,(a2)+
	adda.w	#$40-4,a2
	move.l	(a4)+,(a2)+
	suba.w	#$c0,a2
	adda.w	#$20,a0
	dbra	d1,?loop3
	bra.b	?jump3
?jump2:
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	adda.w	#$40-4,a2
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	adda.w	#$40-4,a2
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	adda.w	#$40-4,a2
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
	move.b	(a4)+,(a2)+
*	adda.w	#$40-4,a2
*	suba.w	#$100-4,a2
	suba.w	#$c0,a2
	adda.w	#$20,a0
	dbra	d1,?loop3
?jump3:
*	moveq	#-1,d1
*	move.w	#$f8*$80,d1
*	andi.l	#$00ffffff,d1
	move.l	#$00ff7c00,d1
	move.w	#$518*$20,d2
	move.w	#$100/2,d3
	jsr	dmactrset
	movea.l	(sp)+,a2
?jump4:
	addq.w	#2,a3
	bra.w	efectwrtsub2

efstage0c:
*casino night
	tst.b	bossstart
	beq.b	?jump
	rts
?jump:
	lea	efecttbl0c,a2
	tst.w	dualmode		; dual mode check
	beq.b	efectwrtsub
	lea	efecttbl0cd,a2
	bra.b	efectwrtsub

efstage0f:
*neo green hill
	tst.b	bossstart
	beq.b	efectwrtsub
	rts
efstage00:
*green hill
efstage04:
*metropolis
efstage05:
*metropolis
efstage08:
*hidden palace
efstage0a:
*oil ocean
efstage0d:
efstage0e:
*chemical plant

efectwrtsub:
	lea	efectwk,a3
efectwrtsub2:
	move.w	(a2)+,d6
?loop:
	subq.b	#1,(a3)
	bcc.b	?jump2
	;
	moveq	#0,d0
	move.b	1(a3),d0
	cmp.b	6(a2),d0
	bcs.b	?jump
	moveq	#0,d0
	move.b	d0,1(a3)
?jump:
	addq.b	#1,1(a3)
	;
	move.b	(a2),(a3)
	bpl.b	?jump1
	add.w	d0,d0
	move.b	9(a2,d0.w),(a3)
?jump1:
	move.b	8(a2,d0.w),d0
	lsl.w	#5,d0
	move.w	4(a2),d2
	move.l	(a2),d1
	andi.l	#$00ffffff,d1
	add.l	d0,d1
	moveq	#0,d3
	move.b	7(a2),d3
	lsl.w	#5-1,d3
	jsr	dmactrset
*	bsr.w	?sub
?jump2:
	move.b	6(a2),d0
	tst.b	(a2)
	bpl.b	?jump3
	add.b	d0,d0
?jump3:
	addq.b	#1,d0
	andi.w	#$00fe,d0
	lea	8(a2,d0.w),a2
	addq.w	#2,a3
	dbra	d6,?loop
	rts

	ifnz	0
?sub:
	andi.l	#$ffff,d2
	lsl.l	#2,d2
	lsr.w	#2,d2
	swap	d2
	ori.l	#$40000000,d2
	di
	move.l	d2,vdp_cmd
	movea.l	d1,a1
	subq.w	#1,d3
?loop2:
	move.w	(a1)+,vdp_data
	dbra	d3,?loop2
	ei
	rts
	endif

;------------------------------------------------------------------------------
efecttbl00:
;green hill
	dc.w	05-1

	dc.l	(-1)*$1000000+efect00acg
	dc.w	$394*$20
	dc.b	6,2
	dc.b	00*2,128-1,01*2,20-1,00*2,08-1,01*2,08-1,00*2,08-1,01*2,08-1

	dc.l	(-1)*$1000000+efect00bcg
	dc.w	$396*$20
	dc.b	8,2
	dc.b	01*2,128-1,00*2,12-1,01*2,12-1,00*2,12-1
	dc.b	01*2,06-1,00*2,06-1,01*2,06-1,00*2,06-1

	dc.l	(08-1)*$1000000+efect00ccg
	dc.w	$398*$20
	dc.b	2,2
	dc.b	00*2,01*2

	dc.l	(-1)*$1000000+efect00dcg
	dc.w	$39a*$20
	dc.b	8,2
	dc.b	00*2,128-1,01*2,08-1,00*2,08-1,01*2,08-1
	dc.b	00*2,08-1,01*2,12-1,00*2,12-1,01*2,12-1

	dc.l	(-1)*$1000000+efect00ecg
	dc.w	$39c*$20
	dc.b	6,2
	dc.b	00*2,24-1,01*2,10-1,02*2,12-1,03*2,24-1,02*2,12-1,01*2,10-1

efecttbl04:
efecttbl05:
;metropolis
	dc.w	04-1

	dc.l	(01-1)*$1000000+efect04acg
	dc.w	$34c*$20
	dc.b	8,16
	dc.b	00*16,01*16,02*16,03*16,04*16,05*16,06*16,07*16

	dc.l	(14-1)*$1000000+efect04bcg
	dc.w	$340*$20
	dc.b	6,12
	dc.b	00*12,01*12,02*12,03*12,02*12,01*12

	dc.l	(-1)*$1000000+efect04ccg
	dc.w	$35c*$20
	dc.b	4,06
	dc.b	00*06,20-1,01*06,8-1,02*06,20-1,01*06,8-1

	dc.l	(-1)*$1000000+efect04ccg
	dc.w	$362*$20
	dc.b	4,06
	dc.b	02*06,20-1,01*06,8-1,00*06,20-1,01*06,8-1

*	dc.l	(06-1)*$1000000+efect04dcg
*	dc.w	$368*$20
*	dc.b	4,08
*	dc.b	00*08,01*08,02*08,03*08

*	dc.l	(06-1)*$1000000+efect04dcg
*	dc.w	$370*$20
*	dc.b	4,08
*	dc.b	00*08,01*08,02*08,03*08

efecttbl07:
;hill top
	dc.w	05-1

	dc.l	(-1)*$1000000+efect00acg
	dc.w	$394*$20
	dc.b	6,2
	dc.b	00*2,128-1,01*2,20-1,00*2,08-1,01*2,08-1,00*2,08-1,01*2,08-1

	dc.l	(-1)*$1000000+efect00bcg
	dc.w	$396*$20
	dc.b	8,2
	dc.b	01*2,128-1,00*2,12-1,01*2,12-1,00*2,12-1
	dc.b	01*2,06-1,00*2,06-1,01*2,06-1,00*2,06-1

	dc.l	(08-1)*$1000000+efect00ccg
	dc.w	$398*$20
	dc.b	2,2
	dc.b	00*2,01*2

	dc.l	(-1)*$1000000+efect00dcg
	dc.w	$39a*$20
	dc.b	8,2
	dc.b	00*2,128-1,01*2,08-1,00*2,08-1,01*2,08-1
	dc.b	00*2,08-1,01*2,12-1,00*2,12-1,01*2,12-1

	dc.l	(-1)*$1000000+efect00ecg
	dc.w	$39c*$20
	dc.b	6,2
	dc.b	00*2,24-1,01*2,10-1,02*2,12-1,03*2,24-1,02*2,12-1,01*2,10-1

	ifnz	0
	dc.l	(16-1)*$1000000+$ff0080		;efect00fcg
	dc.w	$500*$20
	dc.b	2,4
	dc.b	00*24,00*24

	dc.l	(16-1)*$1000000+$ff0280		;efect00fcg
	dc.w	$504*$20
	dc.b	2,4
	dc.b	00*24,00*24

	dc.l	(16-1)*$1000000+$ff0380		;efect00fcg
	dc.w	$508*$20
	dc.b	2,4
	dc.b	00*24,00*24

	dc.l	(16-1)*$1000000+$ff0580		;efect00fcg
	dc.w	$50c*$20
	dc.b	2,4
	dc.b	00*24,00*24

	dc.l	(16-1)*$1000000+$ff0600		;efect00fcg
	dc.w	$510*$20
	dc.b	2,4
	dc.b	00*24,00*24

	dc.l	(16-1)*$1000000+$ff0880		;efect00fcg
	dc.w	$514*$20
	dc.b	2,4
	dc.b	00*24,00*24

	dc.l	(1-1)*$1000000+$ff7c00		;efect00gcg
	dc.w	$518*$20
	dc.b	2,8
	dc.b	00*8,00*8
	endif

efecttbl08:
;hidden palace
	dc.w	03-1

	dc.l	(09-1)*$1000000+efect08bcg
	dc.w	$2e8*$20
	dc.b	6,8
	dc.b	00*8,00*8,01*8,02*8,02*8,01*8

	dc.l	(09-1)*$1000000+efect08bcg
	dc.w	$2f0*$20
	dc.b	6,8
	dc.b	01*8,02*8,02*8,01*8,00*8,00*8

	dc.l	(09-1)*$1000000+efect08bcg
	dc.w	$2f8*$20
	dc.b	6,8
	dc.b	02*8,01*8,00*8,00*8,01*8,02*8

efecttbl0a:
;oil ocean
	dc.w	05-1

	dc.l	(-1)*$1000000+efect0aacg
	dc.w	$2b6*$20
	dc.b	4,4
	dc.b	00*4,12-1,01*4,06-1,02*4,10-1,01*4,04-1

	dc.l	(7-1)*$1000000+efect0abcg
	dc.w	$2ba*$20
	dc.b	4,4
	dc.b	00*4,01*4,02*4,03*4

	dc.l	(7-1)*$1000000+efect0accg
	dc.w	$2be*$20
	dc.b	4,4
	dc.b	00*4,01*4,02*4,03*4

	dc.l	(18-1)*$1000000+efect0adcg
	dc.w	$2c2*$20
	dc.b	6,16
	dc.b	00*16,01*16,02*16,03*16,02*16,01*16

	dc.l	(18-1)*$1000000+efect0aecg
	dc.w	$2d2*$20
	dc.b	6,16
	dc.b	00*16,01*16,02*16,03*16,02*16,01*16

efecttbl0c:
;casino night
	dc.w	02-1

	dc.l	(-1)*$1000000+efect0cacg
	dc.w	$540*$20
	dc.b	16,16
	dc.b	$00,200-1,$10,06-1,$20,06-1,$30,06-1
	dc.b	$40,200-1,$50,06-1,$20,06-1,$60,06-1
	dc.b	$00,006-1,$10,06-1,$20,06-1,$30,06-1
	dc.b	$40,006-1,$50,06-1,$20,06-1,$60,06-1

	dc.l	(-1)*$1000000+efect0cacg
	dc.w	$330*$20
	dc.b	16,16
	dc.b	$70,006-1,$80,06-1,$20,06-1,$90,06-1
	dc.b	$a0,006-1,$b0,06-1,$20,06-1,$c0,06-1
	dc.b	$70,200-1,$80,06-1,$20,06-1,$90,06-1
	dc.b	$a0,200-1,$b0,06-1,$20,06-1,$c0,06-1

efecttbl0cd:
;casino night dual mode
	dc.w	02-1

	dc.l	(-1)*$1000000+efect0cacg
	dc.w	$740*$20
	dc.b	16,16
	dc.b	$00,200-1,$10,06-1,$20,06-1,$30,06-1
	dc.b	$40,200-1,$50,06-1,$20,06-1,$60,06-1
	dc.b	$00,006-1,$10,06-1,$20,06-1,$30,06-1
	dc.b	$40,006-1,$50,06-1,$20,06-1,$60,06-1

	dc.l	(-1)*$1000000+efect0cacg
	dc.w	$330*$20
	dc.b	16,16
	dc.b	$70,006-1,$80,06-1,$20,06-1,$90,06-1
	dc.b	$a0,006-1,$b0,06-1,$20,06-1,$c0,06-1
	dc.b	$70,200-1,$80,06-1,$20,06-1,$90,06-1
	dc.b	$a0,200-1,$b0,06-1,$20,06-1,$c0,06-1


	ifnz	0

	dc.l	(-1)*$1000000+efect0cacg
	dc.w	$530*$20
	dc.b	16,4
	dc.b	$00,200-1,$10,06-1,$10,06-1,$10,06-1
	dc.b	$00,200-1,$10,06-1,$10,06-1,$10,06-1
	dc.b	$00,006-1,$10,06-1,$10,06-1,$10,06-1
	dc.b	$00,006-1,$10,06-1,$10,06-1,$10,06-1

	dc.l	(-1)*$1000000+efect0cacg
	dc.w	$534*$20
	dc.b	16,4
	dc.b	$04,200-1,$14,06-1,$20,06-1,$28,06-1
	dc.b	$30,200-1,$38,06-1,$20,06-1,$40,06-1
	dc.b	$04,006-1,$14,06-1,$20,06-1,$28,06-1
	dc.b	$30,006-1,$38,06-1,$20,06-1,$40,06-1

	dc.l	(-1)*$1000000+efect0cacg
	dc.w	$538*$20
	dc.b	16,4
	dc.b	$08,200-1,$18,06-1,$24,06-1,$2c,06-1
	dc.b	$34,200-1,$3c,06-1,$24,06-1,$44,06-1
	dc.b	$08,006-1,$18,06-1,$24,06-1,$2c,06-1
	dc.b	$34,006-1,$3c,06-1,$24,06-1,$44,06-1

	dc.l	(-1)*$1000000+efect0cacg
	dc.w	$53c*$20
	dc.b	16,4
	dc.b	$0c,200-1,$1c,06-1,$1c,06-1,$1c,06-1
	dc.b	$0c,200-1,$1c,06-1,$1c,06-1,$1c,06-1
	dc.b	$0c,006-1,$1c,06-1,$1c,06-1,$1c,06-1
	dc.b	$0c,006-1,$1c,06-1,$1c,06-1,$1c,06-1


	dc.l	(-1)*$1000000+efect0cbcg
	dc.w	$520*$20
	dc.b	16,4
	dc.b	$00,006-1,$10,06-1,$10,06-1,$10,06-1
	dc.b	$30,006-1,$10,06-1,$10,06-1,$10,06-1
	dc.b	$00,200-1,$10,06-1,$10,06-1,$10,06-1
	dc.b	$30,200-1,$10,06-1,$10,06-1,$10,06-1

	dc.l	(-1)*$1000000+efect0cbcg
	dc.w	$524*$20
	dc.b	16,4
	dc.b	$04,006-1,$14,06-1,$20,06-1,$28,06-1
	dc.b	$34,006-1,$40,06-1,$20,06-1,$48,06-1
	dc.b	$04,200-1,$14,06-1,$20,06-1,$28,06-1
	dc.b	$34,200-1,$40,06-1,$20,06-1,$48,06-1

	dc.l	(-1)*$1000000+efect0cbcg
	dc.w	$528*$20
	dc.b	16,4
	dc.b	$08,006-1,$18,06-1,$24,06-1,$2c,06-1
	dc.b	$38,006-1,$44,06-1,$24,06-1,$4c,06-1
	dc.b	$08,200-1,$18,06-1,$24,06-1,$2c,06-1
	dc.b	$38,200-1,$44,06-1,$24,06-1,$4c,06-1

	dc.l	(-1)*$1000000+efect0cbcg
	dc.w	$52c*$20
	dc.b	16,4
	dc.b	$0c,006-1,$1c,06-1,$1c,06-1,$1c,06-1
	dc.b	$3c,006-1,$1c,06-1,$1c,06-1,$1c,06-1
	dc.b	$0c,200-1,$1c,06-1,$1c,06-1,$1c,06-1
	dc.b	$3c,200-1,$1c,06-1,$1c,06-1,$1c,06-1

blue
	spno	$f0,$03,$0000,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0000,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0010,$f0

	spno	$f0,$03,$0004,$f8
	spno	$f0,$03,$0014,$f8
	spno	$f0,$03,$0020,$f8
	spno	$f0,$03,$0028,$f8
	spno	$f0,$03,$0030,$f8
	spno	$f0,$03,$0038,$f8
	spno	$f0,$03,$0020,$f8
	spno	$f0,$03,$0040,$f8

	spno	$f0,$03,$0008,$00
	spno	$f0,$03,$0018,$00
	spno	$f0,$03,$0024,$00
	spno	$f0,$03,$002c,$00
	spno	$f0,$03,$0034,$00
	spno	$f0,$03,$003c,$00
	spno	$f0,$03,$0024,$00
	spno	$f0,$03,$0044,$00

	spno	$f0,$03,$000c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$000c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$001c,$08


pink
	spno	$f0,$03,$0000,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0030,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0010,$f0
	spno	$f0,$03,$0010,$f0

	spno	$f0,$03,$0004,$f8
	spno	$f0,$03,$0014,$f8
	spno	$f0,$03,$0020,$f8
	spno	$f0,$03,$0028,$f8
	spno	$f0,$03,$0034,$f8
	spno	$f0,$03,$0040,$f8
	spno	$f0,$03,$0020,$f8
	spno	$f0,$03,$0048,$f8

	spno	$f0,$03,$0008,$00
	spno	$f0,$03,$0018,$00
	spno	$f0,$03,$0024,$00
	spno	$f0,$03,$002c,$00
	spno	$f0,$03,$0038,$00
	spno	$f0,$03,$0044,$00
	spno	$f0,$03,$0024,$00
	spno	$f0,$03,$004c,$00

	spno	$f0,$03,$000c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$003c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$001c,$08
	spno	$f0,$03,$001c,$08

	endif

efecttbl0d:
;chemical plant
	dc.w	01-1

	dc.l	(05-1)*$1000000+efect0dacg
	dc.w	$370*$20
	dc.b	8,2
	dc.b	00*2,01*2,02*2,03*2,04*2,05*2,06*2,07*2

efecttbl0e:
;death egg
	dc.w	01-1

	dc.l	(05-1)*$1000000+efect0dacg
	dc.w	$326*$20
	dc.b	8,2
	dc.b	00*2,01*2,02*2,03*2,04*2,05*2,06*2,07*2

	ifnz	0
	dc.w	08-1

	dc.l	(08-1)*$1000000+efect0dacg
	dc.w	$480*$20
	dc.b	2,4
	dc.b	00*4,01*4

	dc.l	(08-1)*$1000000+efect0dbcg
	dc.w	$484*$20
	dc.b	3,8
	dc.b	00*8,01*8,02*8,0

	dc.l	(08-1)*$1000000+efect0dccg
	dc.w	$48c*$20
	dc.b	4,2
	dc.b	00*2,01*2,00*2,02*2

	dc.l	(12-1)*$1000000+efect0ddcg
	dc.w	$48e*$20
	dc.b	4,2
	dc.b	00*2,01*2,02*2,01*2

	dc.l	(16-1)*$1000000+efect0decg
	dc.w	$490*$20
	dc.b	10,1
	dc.b	00*1,00*1,01*1,02*1,03*1,04*1,05*1,04*1,05*1,04*1

	dc.l	(04-1)*$1000000+efect0dfcg
	dc.w	$491*$20
	dc.b	4,4
	dc.b	00*4,01*4,02*4,01*4

	dc.l	(08-1)*$1000000+efect0dgcg
	dc.w	$495*$20
	dc.b	6,3
	dc.b	00*3,01*3,02*3,03*3,04*3,05*3

	dc.l	(08-1)*$1000000+efect0dhcg
	dc.w	$498*$20
	dc.b	4,1
	dc.b	00*1,01*1,02*1,03*1
	endif

efecttbl0f:
;neo green hill
	dc.w	04-1

	dc.l	(06-1)*$1000000+efect0facg
	dc.w	$557*$20
	dc.b	2,4
	dc.b	00*4,01*4

	dc.l	(06-1)*$1000000+efect0facg
	dc.w	$430*$20
	dc.b	2,4
	dc.b	01*4,00*4

	dc.l	(06-1)*$1000000+efect0fbcg
	dc.w	$42c*$20
	dc.b	2,4
	dc.b	00*4,01*4

	dc.l	(06-1)*$1000000+efect0fccg
	dc.w	$428*$20
	dc.b	2,4
	dc.b	00*4,01*4


efecttbl01:
efecttbl02:
efecttbl03:
efecttbl06:
efecttbl09:
efecttbl0b:
efecttbl10:



;------------------------------------------------------------------------------
efectmove:
	cmpi.b	#$0d,stageno
	beq.b	?jump
?end:
	rts
?jump:
	move.w	scra_h_posit,d0
	cmpi.w	#$1940,d0
	bcs.b	?end
	cmpi.w	#$1f80,d0
	bcc.b	?end

	subq.b	#1,efectmovetimer
	bpl.b	?end
	move.b	#8-1,efectmovetimer
	move.b	#1,efectmoveflag
	lea	mapwk+$ea*$80,a1
	bsr.b	?sub
	lea	mapwk+$fa*$80,a1
?sub:
	move.w	#8-1,d1
?loop:
	move.w	(a1),d0
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	$80-7*2(a1),(a1)+	;@@@	move.w	($80-7*2)(a1),(a1)+
	adda.w	#$80-8*2,a1
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	$80-7*2(a1),(a1)+	;@@@	move.w	($80-7*2)(a1),(a1)+
	adda.w	#$80-8*2,a1
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	$80-7*2(a1),(a1)+	;@@@	move.w	($80-7*2)(a1),(a1)+
	adda.w	#$80-8*2,a1
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	2(a1),(a1)+
	move.w	d0,(a1)+
	suba.w	#$80*3,a1
	dbra	d1,?loop
	rts

;------------------------------------------------------------------------------
efectblockset:
	cmpi.b	#$07,stageno		;hill top zone check
	bne.b	?jump
	bsr.w	efect07cgset
	move.b	#-1,efectwk+1
	move.w	#-1,hscrollwork+$20
?jump:
	cmpi.b	#$0d,stageno		;chemical plant zone check
	bne.b	?jump2
	move.b	#-1,efectwk+1
?jump2:
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	move.w	efectblocktbl(pc,d0.w),d0
	lea	efectblocktbl(pc,d0.w),a0
	tst.w	dualmode		; dual mode check
	beq.b	?jump3
	cmpi.b	#$0c,stageno		;casino night zone check
	bne.b	?jump3
	lea	zone0cpcblkd,a0
?jump3:
	tst.w	(a0)
	beq.b	?end
	lea	blockwk,a1
	adda.w	(a0)+,a1
	move.w	(a0)+,d1
	tst.w	dualmode		; dual mode check
	bne.b	?loop2
?loop:
	move.w	(a0)+,(a1)+
	dbra	d1,?loop
?end:
	rts
?loop2:
	move.w	(a0)+,d0
	move.w	d0,d1
	andi.w	#$f800,d0
	andi.w	#$07ff,d1
	lsr.w	#1,d1
	or.w	d1,d0
	move.w	d0,(a1)+
	dbra	d1,?loop2
	rts

efectblocktbl:
	dc.w	zone00pcblk-efectblocktbl
	dc.w	zone01pcblk-efectblocktbl
	dc.w	zone02pcblk-efectblocktbl
	dc.w	zone03pcblk-efectblocktbl
	dc.w	zone04pcblk-efectblocktbl
	dc.w	zone05pcblk-efectblocktbl
	dc.w	zone06pcblk-efectblocktbl
	dc.w	zone07pcblk-efectblocktbl
	dc.w	zone08pcblk-efectblocktbl
	dc.w	zone09pcblk-efectblocktbl
	dc.w	zone0apcblk-efectblocktbl
	dc.w	zone0bpcblk-efectblocktbl
	dc.w	zone0cpcblk-efectblocktbl
	dc.w	zone0dpcblk-efectblocktbl
	dc.w	zone0epcblk-efectblocktbl
	dc.w	zone0fpcblk-efectblocktbl
	dc.w	zone10pcblk-efectblocktbl


c	set	$0394-2
d	set	$0500
zone00pcblk:
zone07pcblk:
;green hill & hill top
	dc.w	$2f1*8
	dc.w	$0f*8/2-1

	dc.w	$4000+d,$4004+d,$4001+d,$4005+d	; $0055
	dc.w	$4008+d,$400c+d,$4009+d,$400d+d	; $0056
	dc.w	$4010+d,$4014+d,$4011+d,$4015+d	; $0057

	dc.w	$4002+d,$4006+d,$4003+d,$4007+d	; $0058
	dc.w	$400a+d,$400e+d,$400b+d,$400f+d	; $0059
	dc.w	$4012+d,$4016+d,$4013+d,$4017+d	; $005a

	dc.w	$6018+d,$601a+d,$6019+d,$601b+d	; $005b
	dc.w	$601c+d,$601e+d,$601d+d,$601f+d	; $005c

	dc.w	$400a+c,$480a+c,$400b+c,$480b+c	; $005d
	dc.w	$004158,$400a+c,$004159,$400b+c	; $005e
	dc.w	$480a+c,$004958,$480b+c,$004959	; $005f

	dc.w	$6002+c,$6802+c,$6003+c,$6803+c	; $0060
	dc.w	$e004+c,$e804+c,$e005+c,$e805+c	; $0061
	dc.w	$6006+c,$6806+c,$6007+c,$6807+c	; $0062
	dc.w	$e008+c,$e808+c,$e009+c,$e809+c	; $0063


c	set	$0340
d	set	$035c
zone04pcblk:
zone05pcblk:
;metropolis
	dc.w	$2e6*8
	dc.w	$1a*8/2-1

	dc.w	$2000+d,$2800+d,$2001+d,$2801+d	; $0054
	dc.w	$2002+d,$2802+d,$2003+d,$2803+d	; $0055

	dc.w	$601a+c,$601a+c,$601b+c,$601b+c	; $005c
	dc.w	$6018+c,$6018+c,$6019+c,$6019+c	; $005d
	dc.w	$6016+c,$6016+c,$6017+c,$6017+c	; $005e
	dc.w	$6014+c,$6014+c,$6015+c,$6015+c	; $005f
	dc.w	$6012+c,$6012+c,$6013+c,$6013+c	; $0060
	dc.w	$6010+c,$6010+c,$6011+c,$6011+c	; $0061
	dc.w	$600e+c,$600e+c,$600f+c,$600f+c	; $0062
	dc.w	$600c+c,$600c+c,$600d+c,$600d+c	; $0063

	dc.w	$2004+d,$2804+d,$2005+d,$2805+d	; $0056
	dc.w	$2006+d,$2806+d,$2007+d,$2807+d	; $0057
	dc.w	$2008+d,$2808+d,$2009+d,$2809+d	; $0054
	dc.w	$200a+d,$280a+d,$200b+d,$280b+d	; $0055

	dc.w	$00c000,$00c000,$c000+c,$c001+c	; $0058	lavabub
	dc.w	$00c000,$00c000,$c002+c,$c003+c	; $0059
	dc.w	$c004+c,$c005+c,$c008+c,$c009+c	; $005a
	dc.w	$c006+c,$c007+c,$c00a+c,$c00b+c	; $005b

	dc.w	$e01a+c,$e01a+c,$e01b+c,$e01b+c	; $005c
	dc.w	$e018+c,$e018+c,$e019+c,$e019+c	; $005d
	dc.w	$e016+c,$e016+c,$e017+c,$e017+c	; $005e
	dc.w	$e014+c,$e014+c,$e015+c,$e015+c	; $005f
	dc.w	$e012+c,$e012+c,$e013+c,$e013+c	; $0060
	dc.w	$e010+c,$e010+c,$e011+c,$e011+c	; $0061
	dc.w	$e00e+c,$e00e+c,$e00f+c,$e00f+c	; $0062
	dc.w	$e00c+c,$e00c+c,$e00d+c,$e00d+c	; $0063


c	set	$02e8
zone08pcblk:
;hidden palace
	dc.w	$2e2*8
	dc.w	$1e*8/2-1

	dc.w	$6000+c,$6001+c,$6002+c,$6003+c	; $0000
	dc.w	$6004+c,$6005+c,$6006+c,$6007+c	; $0001
	dc.w	$6008+c,$6009+c,$600a+c,$600b+c	; $0002
	dc.w	$600c+c,$600d+c,$600e+c,$600f+c	; $0003
	dc.w	$6010+c,$6011+c,$6012+c,$6013+c	; $0004
	dc.w	$6014+c,$6015+c,$6016+c,$6017+c	; $0005

	dc.w	$4000+c,$4001+c,$4002+c,$4003+c	; $0006
	dc.w	$4004+c,$4005+c,$4006+c,$4007+c	; $0007
	dc.w	$4008+c,$4009+c,$400a+c,$400b+c	; $0008
	dc.w	$400c+c,$400d+c,$400e+c,$400f+c	; $0009
	dc.w	$4010+c,$4011+c,$4012+c,$4013+c	; $000a
	dc.w	$4014+c,$4015+c,$4016+c,$4017+c	; $000b


	dc.w	$6000+0,$6000+c,$6000+0,$6002+c	; $000c	@@@	dc.w	$600000,$6000+c,$600000,$6002+c	; $000c
	dc.w	$6001+c,$6004+c,$6003+c,$6006+c	; $000d
	dc.w	$6005+c,$6000+0,$6007+c,$6000+0	; $000e	@@@	dc.w	$6005+c,$600000,$6007+c,$600000	; $000e

	dc.w	$6000+0,$6008+c,$6000+0,$600a+c	; $000f	@@@	dc.w	$600000,$6008+c,$600000,$600a+c	; $000f
	dc.w	$6009+c,$600c+c,$600b+c,$600e+c	; $0010
	dc.w	$600d+c,$6000+0,$600f+c,$6000+0	; $000e	@@@	dc.w	$600d+c,$600000,$600f+c,$600000	; $000e

	dc.w	$6000+0,$6010+c,$6000+0,$6012+c	; $0012	@@@	dc.w	$600000,$6010+c,$600000,$6012+c	; $0012
	dc.w	$6011+c,$6014+c,$6013+c,$6016+c	; $0013
	dc.w	$6015+c,$6000+0,$6017+c,$6000+0	; $0014	@@@	dc.w	$6015+c,$600000,$6017+c,$600000	; $0014


	dc.w	$4000+0,$4000+c,$4000+0,$4002+c	; $0015	@@@	dc.w	$400000,$4000+c,$400000,$4002+c	; $0015
	dc.w	$4001+c,$4004+c,$4003+c,$4006+c	; $0016
	dc.w	$4005+c,$4000+0,$4007+c,$4000+0	; $0017	@@@	dc.w	$4005+c,$400000,$4007+c,$400000	; $0017

	dc.w	$4000+0,$4008+c,$4000+0,$400a+c	; $0018	@@@	dc.w	$400000,$4008+c,$400000,$400a+c	; $0018
	dc.w	$4009+c,$400c+c,$400b+c,$400e+c	; $0019
	dc.w	$400d+c,$4000+0,$400f+c,$4000+0	; $001a	@@@	dc.w	$400d+c,$400000,$400f+c,$400000	; $001a

	dc.w	$4000+0,$4010+c,$4000+0,$4012+c	; $001b	@@@	dc.w	$400000,$4010+c,$400000,$4012+c	; $001b
	dc.w	$4011+c,$4014+c,$4013+c,$4016+c	; $001c
	dc.w	$4015+c,$4000+0,$4017+c,$4000+0	; $001d	@@@	dc.w	$4015+c,$400000,$4017+c,$400000	; $001d


*	dc.w	$4015+d,$4016+d,$4017+d,$4018+d	; $001e
*	dc.w	$4019+d,$401a+d,$401b+d,$401c+d	; $001f
*	dc.w	$401d+d,$401e+d,$4014+d,$401f+d	; $0020
*	dc.w	$4020+d,$501c+d,$4021+d,$4022+d	; $0021

*	dc.w	$4014+d,$4023+d,$4014+d,$4024+d	; $0022
*	dc.w	$4025+d,$4026+d,$4027+d,$4028+d	; $0023
*	dc.w	$4014+d,$4029+d,$4014+d,$4014+d	; $0024
*	dc.w	$402a+d,$402b+d,$4014+d,$4014+d	; $0025

*	dc.w	$4014+d,$4014+d,$4014+d,$4014+d	; $0026
*	dc.w	$4014+d,$4014+d,$4014+d,$4014+d	; $0027

c	set	$02b6
zone0apcblk:
;oil ocean
	dc.w	$2f4*8
	dc.w	$0c*8/2-1

	dc.w	$8000+c,$8002+c,$8001+c,$8003+c	; $0008
	dc.w	$e004+c,$e005+c,$e006+c,$e007+c	; $0009
	dc.w	$4000+0,$6008+c,$4000+0,$600a+c	; $000a	@@@	dc.w	$400000,$6008+c,$400000,$600a+c	; $000a
	dc.w	$6009+c,$4000+0,$600b+c,$4000+0	; $000b	@@@	dc.w	$6009+c,$400000,$600b+c,$400000	; $000b

	dc.w	$c00c+c,$c00d+c,$c014+c,$c015+c	; $000c
	dc.w	$c00e+c,$c00f+c,$c016+c,$c017+c	; $000d
	dc.w	$c010+c,$c011+c,$c018+c,$c019+c	; $000e
	dc.w	$c012+c,$c013+c,$c01a+c,$c01b+c	; $000f

	dc.w	$c01c+c,$c01d+c,$c024+c,$c025+c	; $0010
	dc.w	$c01e+c,$c01f+c,$c026+c,$c027+c	; $0011
	dc.w	$c020+c,$c021+c,$c028+c,$c029+c	; $0012
	dc.w	$c022+c,$c023+c,$c02a+c,$c02b+c	; $0013

c	set	$0330
d	set	$0540
zone0cpcblk:
;casino night
	dc.w	$2ec*8
	dc.w	$14*8/2-1

	dc.w	$0010+d,$0014+d,$0011+d,$0015+d	; $0058 roulette
	dc.w	$0018+d,$001c+d,$0019+d,$001d+d	; $0059
	dc.w	$0012+d,$0016+d,$0013+d,$0017+d	; $005a
	dc.w	$001a+d,$001e+d,$001b+d,$001f+d	; $005b

	dc.w	$0020+d,$0024+d,$0021+d,$0025+d	; $005c roulette
	dc.w	$0028+d,$002c+d,$0029+d,$002d+d	; $005d
	dc.w	$0022+d,$0026+d,$0023+d,$0027+d	; $005e
	dc.w	$002a+d,$002e+d,$002b+d,$002f+d	; $005f

	dc.w	$0030+d,$0034+d,$0031+d,$0035+d	; $0060 roulette
	dc.w	$0038+d,$003c+d,$0039+d,$003d+d	; $0061
	dc.w	$0032+d,$0036+d,$0033+d,$0037+d	; $0062
	dc.w	$003a+d,$003e+d,$003b+d,$003f+d	; $0063

	dc.w	$e000+d,$e004+d,$e001+d,$e005+d	; $0054 pink
	dc.w	$e008+d,$e00c+d,$e009+d,$e00d+d	; $0055
	dc.w	$e002+d,$e006+d,$e003+d,$e007+d	; $0056
	dc.w	$e00a+d,$e00e+d,$e00b+d,$e00f+d	; $0057

	dc.w	$e000+c,$e004+c,$e001+c,$e005+c	; $0050 blue
	dc.w	$e008+c,$e00c+c,$e009+c,$e00d+c	; $0051
	dc.w	$e002+c,$e006+c,$e003+c,$e007+c	; $0052
	dc.w	$e00a+c,$e00e+c,$e00b+c,$e00f+c	; $0053

c	set	$0330
d	set	$0740
zone0cpcblkd:
;casino night
	dc.w	$2ec*8
	dc.w	$14*8/2-1

	dc.w	$0010+d,$0014+d,$0011+d,$0015+d	; $0058 roulette
	dc.w	$0018+d,$001c+d,$0019+d,$001d+d	; $0059
	dc.w	$0012+d,$0016+d,$0013+d,$0017+d	; $005a
	dc.w	$001a+d,$001e+d,$001b+d,$001f+d	; $005b

	dc.w	$0020+d,$0024+d,$0021+d,$0025+d	; $005c roulette
	dc.w	$0028+d,$002c+d,$0029+d,$002d+d	; $005d
	dc.w	$0022+d,$0026+d,$0023+d,$0027+d	; $005e
	dc.w	$002a+d,$002e+d,$002b+d,$002f+d	; $005f

	dc.w	$0030+d,$0034+d,$0031+d,$0035+d	; $0060 roulette
	dc.w	$0038+d,$003c+d,$0039+d,$003d+d	; $0061
	dc.w	$0032+d,$0036+d,$0033+d,$0037+d	; $0062
	dc.w	$003a+d,$003e+d,$003b+d,$003f+d	; $0063

	dc.w	$e000+d,$e004+d,$e001+d,$e005+d	; $0054 pink
	dc.w	$e008+d,$e00c+d,$e009+d,$e00d+d	; $0055
	dc.w	$e002+d,$e006+d,$e003+d,$e007+d	; $0056
	dc.w	$e00a+d,$e00e+d,$e00b+d,$e00f+d	; $0057

	dc.w	$e000+c,$e004+c,$e001+c,$e005+c	; $0050 blue
	dc.w	$e008+c,$e00c+c,$e009+c,$e00d+c	; $0051
	dc.w	$e002+c,$e006+c,$e003+c,$e007+c	; $0052
	dc.w	$e00a+c,$e00e+c,$e00b+c,$e00f+c	; $0053


c	set	$0370-1
zone0dpcblk:
;chemical plant
	dc.w	$2ff*8
	dc.w	$01*8/2-1

	dc.w	$4001+c,$4002+c,$4001+c,$4002+c	; $0009

c	set	$0326-1
zone0epcblk:
;death egg
	dc.w	$2ff*8
	dc.w	$01*8/2-1

	dc.w	$4001+c,$4002+c,$4001+c,$4002+c	; $0009


c	set	$0428-1
d	set	$0557-1
zone0fpcblk:
;neo green hill
	dc.w	$2f8*8
	dc.w	$08*8/2-1

	dc.w	$c001+c,$c002+c,$c003+c,$c004+c	; $005c
	dc.w	$c005+c,$c006+c,$c007+c,$c008+c	; $005d
	dc.w	$c009+c,$c00a+c,$c00b+c,$c00c+c	; $005e
	dc.w	$c00d+d,$c00e+d,$c00f+d,$c010+d	; $005f
	dc.w	$4001+c,$4002+c,$4003+c,$4004+c	; $0060
	dc.w	$4005+c,$4006+c,$4007+c,$4008+c	; $0061
	dc.w	$4009+c,$400a+c,$400b+c,$400c+c	; $0062
	dc.w	$400d+d,$400e+d,$400f+d,$4010+d	; $0063


zone01pcblk:
zone02pcblk:
zone03pcblk:
zone06pcblk:
zone09pcblk:
zone0bpcblk:
zone10pcblk:
	dc.w	0

;------------------------------------------------------------------------------
efect07cgset:
	lea	efect00fcg,a0
	lea	actwk20,a4
	jsr	bitdevr		;@@@	bsr.w	bitdevr

	lea	actwk20,a1
	lea	efect07chatbl,a4
	moveq	#0,d2
	moveq	#8-1,d4
?loop:
	moveq	#6-1,d3
?loop1:
	moveq	#-1,d0
	move.w	(a4)+,d0
	movea.l	d0,a2
	moveq	#$80/4-1,d1
?loop2:
	move.l	(a1),(a2)+
	move.l	d2,(a1)+
	dbra	d1,?loop2
	dbra	d3,?loop1
	adda.w	#2*6,a4
	dbra	d4,?loop
	rts

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
