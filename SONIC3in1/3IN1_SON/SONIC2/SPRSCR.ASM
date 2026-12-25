;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	sprscr,sprscre,sprmapset,scrwkchk
	xref	actionsub,frameout,marupat,sinset,mapdevr
	xref	spatsetsub,rotmaptbl,soundset
*	xref	metpat,ringpat,bobinpat
	xref	ringpat,bobinpat
	xref	rotmaptbl0,rotmaptbl1,rotmaptbl2
	xref	rotmaptbl3,rotmaptbl4,rotmaptbl5

sprpatmax	equ	78
;-------------------------------------------------------
;	sprite scroll
;-------------------------------------------------------
sprmax		equ	80
sprscr:
	bsr.w	sprscractcnt
	bsr.w	scrcnt
	move.w	d5,-(sp)
	lea	ram80,a1
	move.b	rotdir,d0
	andi.b	#$fc,d0
	jsr	sinset
	move.w	d0,d4
	move.w	d1,d5
	muls	#$18,d4
	muls	#$18,d5

	moveq	#0,d2
	move.w	scra_h_posit,d2
	divu	#$18,d2
	swap	d2
	neg.w	d2
	addi.w	#-$0b4,d2
	moveq	#0,d3
	move.w	scra_v_posit,d3
	divu	#$18,d3
	swap	d3
	neg.w	d3
	addi.w	#-$0b4,d3
	move.w	#16-1,d7
?loop:
	movem.w	d0-d2,-(sp)
	movem.w	d0-d1,-(sp)
	neg.w	d0
	muls	d2,d1
	muls	d3,d0
	move.l	d0,d6
	add.l	d1,d6
	movem.w	(sp)+,d0-d1
	muls	d2,d0
	muls	d3,d1
	add.l	d0,d1
	move.l	d6,d2
	move.w	#16-1,d6
?loop2:
	move.l	d2,d0
	asr.l	#8,d0
	move.w	d0,(a1)+
	move.l	d1,d0
	asr.l	#8,d0
	move.w	d0,(a1)+
	add.l	d5,d2
	add.l	d4,d1
	dbra	d6,?loop2
	movem.w	(sp)+,d0-d2
	addi.w	#$18,d3
	dbra	d7,?loop
	move.w	(sp)+,d5
sprscre:
sprscrset:
	lea	mapwk,a0
	moveq	#0,d0
	move.w	scra_v_posit,d0
	divu	#$18,d0
	mulu	#16*8,d0
	adda.l	d0,a0
	moveq	#0,d0
	move.w	scra_h_posit,d0
	divu	#$18,d0
	adda.w	d0,a0
	lea	ram80,a4
*	lea	rotmaptbl,a0
*	lea	sprbuf,a2
*	moveq	#0,d5			;link data init

*	bchg.b	#0,sprflip
*	bne.b	sprscrset2
	move.w	#16-1,d7
?loop:
	move.w	#16-1,d6
?loop2:
	moveq	#0,d0
	move.b	(a0)+,d0
	beq.b	?jump
	cmpi.b	#sprpatmax,d0
	bhi.b	?jump
	move.w	(a4),d3		;hposi
	addi.w	#$120,d3
	cmpi.w	#$080-$10,d3
	bcs.b	?jump
	cmpi.w	#$1c0+$10,d3
	bcc.b	?jump
	move.w	2(a4),d2	;vposi
	addi.w	#$0f0,d2
	cmpi.w	#$080-$10,d2
	bcs.b	?jump
	cmpi.w	#$160+$10,d2
	bcc.b	?jump
	lea	scractwk,a5
	lsl.w	#3,d0
	lea	(a5,d0.w),a5
	move.l	(a5)+,a1
	move.w	(a5)+,d1
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	movea.w	(a5)+,a3
	moveq	#0,d1
	move.b	(a1)+,d1		;read counter
	subq.b	#1,d1
	bmi.b	?jump
	jsr	spatsetsub
?jump:
	addq.w	#4,a4
	dbra	d6,?loop2
	lea	128-16(a0),a0
	dbra	d7,?loop

	move.b	d5,linkdata
	cmpi.b	#sprmax,d5
	beq.b	?end
	move.l	#0,(a2)			;sprite end set
	rts
?end:
	move.b	#0,-5(a2)		; link data clear
	rts

;------------------------------------------------------------------------------
	ifnz	0
	comment				@
sprscrset2:
	adda.w	#128*15+16,a0
	adda.w	#$400-4,a4
	move.w	#16-1,d7
?loop:
	move.w	#16-1,d6
?loop2:
	move.b	-(a0),d0
	beq.b	?jump
	move.w	(a4),d3		;hposi
	addi.w	#$120,d3
	cmpi.w	#$080-$10,d3
	bcs.b	?jump
	cmpi.w	#$1c0+$10,d3
	bcc.b	?jump
	move.w	2(a4),d2	;vposi
	addi.w	#$0f0,d2
	cmpi.w	#$080-$10,d2
	bcs.b	?jump
	cmpi.w	#$160+$10,d2
	bcc.b	?jump
	movea.l	a5,a1
	moveq	#0,d1
	move.b	(a1)+,d1		;read counter
	subq.b	#1,d1
	bmi.b	?jump
	bsr.w	spatsetsub
?jump:
	subq.w	#4,a4
	dbra	d6,?loop2
	suba.w	#128-16,a0
	dbra	d7,?loop

	move.b	d5,linkdata
	cmpi.b	#sprmax,d5
	beq.b	?end
	move.l	#0,(a2)			;sprite end set
	rts
?end:
	move.b	#0,-5(a2)		; link data clear
	rts
					@
	endif
;------------------------------------------------------------------------------
sprscractcnt:
	lea	scractwk+8*1+4,a1
	moveq	#0,d0
	move.b	rotdir,d0
	lsr.b	#2,d0
	andi.w	#$0f,d0
	moveq	#36-1,d1
?loop:
	move.w	d0,(a1)
	addq.w	#8,a1
	dbra	d1,?loop
	lea	scractwk+5,a1
*ring
	subq.b	#1,sys_pattim2
	bpl.b	?jump2
	move.b	#8-1,sys_pattim2
	addq.b	#1,sys_patno2
	andi.b	#3,sys_patno2
?jump2:
	move.b	sys_patno2,58*8(a1)	*ring
*gole
	subq.b	#1,sys_pattim3
	bpl.b	?jump4
	move.b	#8-1,sys_pattim3
	addq.b	#1,sys_patno3
	andi.b	#1,sys_patno3
?jump4:
	move.b	sys_patno3,d0
	move.b	d0,39*8(a1)	*gole
	move.b	d0,44*8(a1)	*hashira
	move.b	d0,41*8(a1)	*speed up
	move.b	d0,42*8(a1)	*speed down
	move.b	d0,59*8(a1)	*houseki
	move.b	d0,60*8(a1)	*houseki
	move.b	d0,61*8(a1)	*houseki
	move.b	d0,62*8(a1)	*houseki
	move.b	d0,63*8(a1)	*houseki
	move.b	d0,64*8(a1)	*houseki
*break
	subq.b	#1,sys_pattim4
	bpl.b	?jump5
	move.b	#5-1,sys_pattim4
	addq.b	#1,sys_patno4
	andi.b	#3,sys_patno4
?jump5:
	move.b	sys_patno4,d0
	move.b	d0,45*8(a1)	*break1
	move.b	d0,46*8(a1)	*break2
	move.b	d0,47*8(a1)	*break3
	move.b	d0,48*8(a1)	*break4
	;
	subq.b	#1,sys_pattim
	bpl.b	?jump3
	move.b	#8-1,sys_pattim
	subq.b	#1,sys_patno
	andi.b	#7,sys_patno
?jump3:
	lea	scractwk+8*2+6,a1
	lea	scractofftbl,a0
	moveq	#0,d0
	move.b	sys_patno,d0
	add.w	d0,d0
	lea	(a0,d0.w),a0

	move.w	(a0),(a1)
	move.w	2(a0),8*1(a1)
	move.w	4(a0),8*2(a1)
	move.w	6(a0),8*3(a1)
	move.w	8(a0),8*4(a1)
	move.w	10(a0),8*5(a1)
	move.w	12(a0),8*6(a1)
	move.w	14(a0),8*7(a1)
	adda.w	#32,a0
	adda.w	#9*8,a1

	move.w	(a0),(a1)
	move.w	2(a0),8*1(a1)
	move.w	4(a0),8*2(a1)
	move.w	6(a0),8*3(a1)
	move.w	8(a0),8*4(a1)
	move.w	10(a0),8*5(a1)
	move.w	12(a0),8*6(a1)
	move.w	14(a0),8*7(a1)
	adda.w	#32,a0
	adda.w	#9*8,a1

	move.w	(a0),(a1)
	move.w	2(a0),8*1(a1)
	move.w	4(a0),8*2(a1)
	move.w	6(a0),8*3(a1)
	move.w	8(a0),8*4(a1)
	move.w	10(a0),8*5(a1)
	move.w	12(a0),8*6(a1)
	move.w	14(a0),8*7(a1)
	adda.w	#32,a0
	adda.w	#9*8,a1

	move.w	(a0),(a1)
	move.w	2(a0),8*1(a1)
	move.w	4(a0),8*2(a1)
	move.w	6(a0),8*3(a1)
	move.w	8(a0),8*4(a1)
	move.w	10(a0),8*5(a1)
	move.w	12(a0),8*6(a1)
	move.w	14(a0),8*7(a1)
	adda.w	#32,a0
	adda.w	#9*8,a1
	rts
scractofftbl:
	dc.w	$0142,$6142,$0142,$0142,$0142,$0142,$0142,$6142
	dc.w	$0142,$6142,$0142,$0142,$0142,$0142,$0142,$6142

	dc.w	$2142,$0142,$2142,$2142,$2142,$2142,$2142,$0142
	dc.w	$2142,$0142,$2142,$2142,$2142,$2142,$2142,$0142

	dc.w	$4142,$2142,$4142,$4142,$4142,$4142,$4142,$2142
	dc.w	$4142,$2142,$4142,$4142,$4142,$4142,$4142,$2142

	dc.w	$6142,$4142,$6142,$6142,$6142,$6142,$6142,$4142
	dc.w	$6142,$4142,$6142,$6142,$6142,$6142,$6142,$4142


	ifnz	0
	comment				@
*	dc.w	$0142,$0142,$0142,$0142,$2142,$2142,$2142,$2142
*	dc.w	$0142,$0142,$0142,$0142,$2142,$2142,$2142,$2142

*	dc.w	$2142,$2142,$2142,$2142,$0142,$0142,$0142,$0142
*	dc.w	$2142,$2142,$2142,$2142,$0142,$0142,$0142,$0142

*	dc.w	$4142,$4142,$4142,$4142,$2142,$2142,$2142,$2142
*	dc.w	$4142,$4142,$4142,$4142,$2142,$2142,$2142,$2142

	dc.w	$0142,$0142,$0142,$2142,$0142,$0142,$0142,$0142
	dc.w	$2142,$2142,$2142,$0142,$2142,$2142,$2142,$2142
	dc.w	$4142,$4142,$4142,$2142,$4142,$4142,$4142,$4142
	dc.w	$6142,$6142,$6142,$2142,$6142,$6142,$6142,$6142
					@
	endif
;------------------------------------------------------------------------------
scrwkchk:
;z=0:ok	z=1:no
	lea	scrcntwk,a2
	move.w	#32-1,d0
?loop:
	tst.b	(a2)
	beq.b	?jump
	addq.w	#8,a2
	dbra	d0,?loop
?jump:
	rts
;------------------------------------------------------------------------------
scrcnt:
	lea	scrcntwk,a0
	move.w	#32-1,d7
?loop:
	moveq	#0,d0
	move.b	(a0),d0
	beq.b	?jump
	lsl.w	#2,d0
	movea.l	scracttbl-4(pc,d0.w),a1
	jsr	(a1)
?jump:
	addq.w	#8,a0
	dbra	d7,?loop
	rts
scracttbl:
	dc.l	scr_ring		;01
	dc.l	scr_bobin		;02
	dc.l	scr_1up			;03
	dc.l	scr_revers		;04
	dc.l	scr_houseki		;05
	dc.l	scr_break		;06
;------------------------------------------------------------------------------
scr_ring:
	subq.b	#1,2(a0)
	bpl.b	?end
	move.b	#6-1,2(a0)
	moveq	#0,d0
	move.b	3(a0),d0
	addq.b	#1,3(a0)
	movea.l	4(a0),a1
	move.b	scr_ringtbl(pc,d0.w),d0
	move.b	d0,(a1)
	bne.b	?jump
	clr.l	(a0)
	clr.l	4(a0)
?jump:
?end:
	rts
scr_ringtbl:
	dc.b	66,67,68,69,00
;;;	even
;------------------------------------------------------------------------------
scr_bobin:
	subq.b	#1,2(a0)
	bpl.b	?end
	move.b	#8-1,2(a0)
	moveq	#0,d0
	move.b	3(a0),d0
	addq.b	#1,3(a0)
	movea.l	4(a0),a1
	move.b	scr_bobintbl(pc,d0.w),d0
	bne.b	?jump
	clr.l	(a0)
	clr.l	4(a0)
	move.b	#37,(a1)
	rts
?jump:
	move.b	d0,(a1)
?end:
	rts
scr_bobintbl:
	dc.b	50,51,50,51,00
;;;	even
;------------------------------------------------------------------------------
scr_1up:
	subq.b	#1,2(a0)
	bpl.b	?end
	move.b	#6-1,2(a0)
	moveq	#0,d0
	move.b	3(a0),d0
	addq.b	#1,3(a0)
	movea.l	4(a0),a1
	move.b	scr_1uptbl(pc,d0.w),d0
	move.b	d0,(a1)
	bne.b	?jump
	clr.l	(a0)
	clr.l	4(a0)
?jump:
?end:
	rts
scr_1uptbl:
	dc.b	70,71,72,73,00
;;;	even
;------------------------------------------------------------------------------
scr_revers:
	subq.b	#1,2(a0)
	bpl.b	?end
	move.b	#8-1,2(a0)
	moveq	#0,d0
	move.b	3(a0),d0
	addq.b	#1,3(a0)
	movea.l	4(a0),a1
	move.b	scr_reverstbl(pc,d0.w),d0
	bne.b	?jump
	clr.l	(a0)
	clr.l	4(a0)
	move.b	#43,(a1)
	rts
?jump:
	move.b	d0,(a1)
?end:
	rts
scr_reverstbl:
	dc.b	43,49,43,49,00
;;;	even
;------------------------------------------------------------------------------
scr_houseki:
	subq.b	#1,2(a0)
	bpl.b	?end
	move.b	#6-1,2(a0)
	moveq	#0,d0
	move.b	3(a0),d0
	addq.b	#1,3(a0)
	movea.l	4(a0),a1
	move.b	scr_housekitbl(pc,d0.w),d0
	move.b	d0,(a1)
	bne.b	?jump
	clr.l	(a0)
	clr.l	4(a0)
	move.b	#word*2,playerwk+r_no0
	move.w	#$a8,d0
	jsr	soundset
?jump:
?end:
	rts
scr_housekitbl:
	dc.b	70,71,72,73,00
;;;	even
;------------------------------------------------------------------------------
scr_break:
	subq.b	#1,2(a0)
	bpl.b	?end
	move.b	#2-1,2(a0)
	moveq	#0,d0
	move.b	3(a0),d0
	addq.b	#1,3(a0)
	movea.l	4(a0),a1
	move.b	scr_breaktbl(pc,d0.w),d0
	move.b	d0,(a1)
	bne.b	?jump
	move.b	4(a0),(a1)
	clr.l	(a0)
	clr.l	4(a0)
?jump:
?end:
	rts
scr_breaktbl:
	dc.b	75,76,77,78,75,76,77,78,00
;;;	even
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
sprmapsettbl:
	dc.l	rotmaptbl0,rotmaptbl1,rotmaptbl2,rotmaptbl3
	dc.l	rotmaptbl4,rotmaptbl5
sprplaypositbl:
	dc.w	$03D0,$02E0,$0328,$0574,$04E4,$02E0
	dc.w	$03AD,$02E0,$0340,$06B8,$049B,$0358
sprmapset:
	moveq	#0,d0
	move.b	spstageno,d0
	addq.b	#1,spstageno
	cmpi.b	#6,spstageno
	bcs.b	?jump
	move.b	#0,spstageno
?jump:
	cmpi.b	#6,chaoscnt
	beq.b	?jump2
	moveq	#0,d1
	move.b	chaoscnt,d1
	subq.b	#1,d1
	bcs.b	?jump2
	lea	chaosflag,a3
?loop0:
	cmp.b	(a3,d1.w),d0
	bne.b	?jump0
	bra.b	sprmapset
?jump0:
	dbra	d1,?loop0
?jump2:
	lsl.w	#2,d0
	lea	sprplaypositbl(pc,d0.w),a1
	move.w	(a1)+,playerwk+xposi
	move.w	(a1)+,playerwk+yposi
	movea.l	sprmapsettbl(pc,d0.w),a0
	lea	mapwk+$4000,a1
	move.w	#$0000,d0
	jsr	mapdevr

	lea	mapwk,a1
	move.w	#128*128/4-1,d0
?loop:
	clr.l	(a1)+
	dbra	d0,?loop
	lea	mapwk+32*128+32,a1
*	lea	rotmaptbl,a0
	lea	mapwk+$4000,a0
	moveq	#64-1,d1
?loop1:
	moveq	#64-1,d2
?loop2:
	move.b	(a0)+,(a1)+
	dbra	d2,?loop2
	lea	128-64(a1),a1
	dbra	d1,?loop1
scrpatset:
	lea	scractwk+8,a1
	lea	scrpattbl,a0
	moveq	#sprpatmax-1,d1
?loop:
	move.l	(a0)+,(a1)+
	move.w	#$000,(a1)+
	move.b	-4(a0),-1(a1)
	move.w	(a0)+,(a1)+
	dbra	d1,?loop
scrcntclr:
	lea	scrcntwk,a1
	move.w	#32*2-1,d1
?loop:
	clr.l	(a1)+
	dbra	d1,?loop
	rts

dclw	macro	dclw1,dclw2,dclw3
	dc.l	(dclw1)*$1000000+(dclw2)
	dc.w	(dclw3)
	endm
scrpattbl:
	dclw	0,metpat,$0142		;01:
	dclw	0,metpat,$0142		;02:
	dclw	0,metpat,$0142		;03:
	dclw	0,metpat,$0142		;04:
	dclw	0,metpat,$0142		;05:
	dclw	0,metpat,$0142		;06:
	dclw	0,metpat,$0142		;07:
	dclw	0,metpat,$0142		;08:
	dclw	0,metpat,$0142		;09:
	dclw	0,metpat,$2142		;10:
	dclw	0,metpat,$2142		;11:
	dclw	0,metpat,$2142		;12:
	dclw	0,metpat,$2142		;13:
	dclw	0,metpat,$2142		;14:
	dclw	0,metpat,$2142		;15:
	dclw	0,metpat,$2142		;16:
	dclw	0,metpat,$2142		;17:
	dclw	0,metpat,$2142		;18:
	dclw	0,metpat,$4142		;19:
	dclw	0,metpat,$4142		;20:
	dclw	0,metpat,$4142		;21:
	dclw	0,metpat,$4142		;22:
	dclw	0,metpat,$4142		;23:
	dclw	0,metpat,$4142		;24:
	dclw	0,metpat,$4142		;25:
	dclw	0,metpat,$4142		;26:
	dclw	0,metpat,$4142		;27:
	dclw	0,metpat,$6142		;28:
	dclw	0,metpat,$6142		;29:
	dclw	0,metpat,$6142		;30:
	dclw	0,metpat,$6142		;31:
	dclw	0,metpat,$6142		;32:
	dclw	0,metpat,$6142		;33:
	dclw	0,metpat,$6142		;34:
	dclw	0,metpat,$6142		;35:
	dclw	0,metpat,$6142		;36:
	dclw	0,bobinpat,$023b	;37:
	dclw	0,warppat,$0570		;38:
	dclw	0,golepat,$0251		;39:
	dclw	0,sp1uppat,$0370	;40:
	dclw	0,spuppat,$0263		;41:
	dclw	0,spdownpat,$0263	;42:
	dclw	0,sprevpat,$22f0	;43:
	dclw	0,sphashpat,$0470	;44:
	dclw	0,breakpat,$05f0	;45:
	dclw	0,breakpat,$65f0	;46:
	dclw	0,breakpat,$25f0	;47:
	dclw	0,breakpat,$45f0	;48:
	dclw	0,sprevpat,$02f0	;49:
	dclw	1,bobinpat,$023b	;50:
	dclw	2,bobinpat,$023b	;51:
	dclw	0,zonepat,$0797		;52:
	dclw	0,zonepat,$07a0		;53:
	dclw	0,zonepat,$07a9		;54:
	dclw	0,zonepat,$0797		;55:
	dclw	0,zonepat,$07a0		;56:
	dclw	0,zonepat,$07a9		;57:

	dclw	0,ringpat,$27b2		;58:
	dclw	0,hous2pat,$0770	;59:
	dclw	0,hous2pat,$2770	;60:
	dclw	0,hous2pat,$4770	;61:
	dclw	0,hous2pat,$6770	;62:
	dclw	0,hous0pat,$0770	;63:
	dclw	0,hous1pat,$0770	;64:
	dclw	0,derupat,$04f0		;65:

	dclw	4,ringpat,$27b2		;66:
	dclw	5,ringpat,$27b2		;67:
	dclw	6,ringpat,$27b2		;68:
	dclw	7,ringpat,$27b2		;69:
	dclw	0,koukapat,$23f0	;70:
	dclw	1,koukapat,$23f0	;71:
	dclw	2,koukapat,$23f0	;72:
	dclw	3,koukapat,$23f0	;73:
	dclw	2,derupat,$04f0		;74:

	dclw	0,breakpat,$05f0	;75:
	dclw	0,breakpat,$65f0	;76:
	dclw	0,breakpat,$25f0	;77:
	dclw	0,breakpat,$45f0	;78:

metpat:

sp1uppat:
warppat:
derupat:
sprevpat:
zonepat:
golepat:
	dc.w	golesp0-golepat
	dc.w	golesp1-golepat
	dc.w	derusp2-derupat
golesp0:
; GOAL_B1          Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$00,$f4

golesp1:
; GOAL_B1          Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$09,$f4

derusp2:
	dc.b	$00
;;;	even

breakpat:
sphashpat:
koukapat:
	dc.w	sphashsp0-sphashpat
	dc.w	sphashsp1-sphashpat
	dc.w	koukasp2-sphashpat
	dc.w	koukasp3-sphashpat
sphashsp0:
koukasp0:
;                  Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$00,$f4

sphashsp1:
koukasp1:
;                  Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$08,$00,$f4

koukasp2:
;                  Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$18,$00,$f4

koukasp3:
;                  Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$10,$00,$f4
;;;	even

spuppat:
	dc.w	spupsp0-spuppat
	dc.w	spupsp1-spuppat
spupsp0:
;                  Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$00,$f4

spupsp1:
;                  Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$12,$f4
;;;	even

spdownpat:
	dc.w	spdownsp0-spdownpat
	dc.w	spdownsp1-spdownpat
spdownsp0:
;                  Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$09,$f4

spdownsp1:
;                  Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$12,$f4
;;;	even

hous0pat:
	dc.w	sphoussp0-hous0pat
	dc.w	sphoussp3-hous0pat
hous1pat:
	dc.w	sphoussp1-hous1pat
	dc.w	sphoussp3-hous1pat
hous2pat:
	dc.w	sphoussp2-hous2pat
	dc.w	sphoussp3-hous2pat

sphoussp0:
; BH02             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

sphoussp1:
; BH03             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$04,$f8

sphoussp2:
; HOUSEKI          Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$08,$f8

sphoussp3:
; FBH01            Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$0c,$f8


;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------





sprmapset:
	lea	mapwk,a1
	move.w	#128*128/4-1,d0
?loop:
	clr.l	(a1)+
	dbra	d0,?loop
	lea	mapwk+46*128+46,a1
	lea	rotmaptbl,a0
	moveq	#36-1,d1
?loop1:
	moveq	#36/4-1,d2
?loop2:
	move.l	(a0)+,(a1)+
	dbra	d2,?loop2
	lea	128-36(a1),a1
	dbra	d1,?loop1
scrpatset:
	lea	scractwk+8,a1
	lea	scrpattbl,a0
	moveq	#28-1,d1
?loop:
	move.l	(a0)+,(a1)+
	move.w	#$000,(a1)+
	move.b	-4(a0),-1(a1)
	move.w	(a0)+,(a1)+
	dbra	d1,?loop
scrcntclr:
	lea	scrcntwk,a1
	move.w	#32*2-1,d1
?loop:
	clr.l	(a1)+
	dbra	d1,?loop
	rts

sprmapset2:
	lea	mapwk+32*128+32,a1
	lea	rotmaptbl,a0
	moveq	#64-1,d1
?loop1:
	moveq	#64/4-1,d2
?loop2:
	move.l	(a0)+,(a1)+
	dbra	d2,?loop2
	lea	64(a1),a1
	dbra	d1,?loop1
	rts

	end

	dc.w	$FFE8,$0000,$FFE8,$0000		*-$18,$000	$0000,$0100
	dc.w	$FFF0,$FFEF,$FFEF,$FFEF		*-$10,-$11
	dc.w	$0000,$FFE8,$0000,$FFE8		*$000,-$18	$0100,$0000
	dc.w	$0011,$FFF0,$0011,$FFEF		*$011,-$10
	dc.w	$0018,$0000,$0018,$0000		*$018,$000	$0000,-$100
	dc.w	$0011,$0011,$0010,$0011		*$011,$011
	dc.w	$0000,$0018,$0000,$0018		*$000,$018	-$100,$0000
	dc.w	$FFEF,$0011,$FFEF,$0010		*-$11,$011

sprscr1:
	lea	rotmaptbl,a1
	lea	ram80,a2
	moveq	#0,d0
	move.b	rotdir,d0
	lsl.w	#3,d0
	adda.w	d0,a2
	movea.l	a2,a3

	move.b	rotdir,d0
	bsr.w	sinset

	move.w	#-$0c,d2	*-$0b4,d2
	move.w	#-$0c,d3	*-$0b4,d3
	move.w	#02-1,d4
	move.w	#02-1,d5
?loop:
	movem.w	d2/d4,-(sp)
?loop2:
	movem.w	d0-d1,-(sp)
	neg.w	d0
	muls	d2,d1
	muls	d3,d0
	add.l	d1,d0
	asr.l	#8,d0
*	addi.w	#$120,d0
	move.w	d0,(a2)+
	movem.w	(sp)+,d0-d1
	movem.w	d0-d1,-(sp)
	muls	d2,d0
	muls	d3,d1
	add.l	d1,d0
	asr.l	#8,d0
*	addi.w	#$0f0,d0
	move.w	d0,(a2)+
	movem.w	(sp)+,d0-d1
	addi.w	#$18,d2
	dbra	d4,?loop2
	movem.w	(sp)+,d2/d4
	addi.w	#$18,d3
	dbra	d5,?loop

	move.w	(a3)+,d2
	sub.w	2(a3),d2
	move.w	d2,(a2)+
	move.w	(a3)+,d2
	sub.w	2(a3),d2
	move.w	d2,(a2)+
	addq.w	#4,a3
	move.w	(a3)+,d2
	sub.w	2(a3),d2
	move.w	d2,(a2)+
	move.w	(a3)+,d2
	sub.w	2(a3),d2
	move.w	d2,(a2)+
	move.l	#0,(a2)+
	move.l	#0,(a2)+
	rts

sprscr2:


*	lea	rotbuf,a0
	moveq.l	#0,d2
	moveq.l	#0,d3
	moveq.l	#0,d4
	moveq.l	#0,d5
	move.w	#254,d7
?loop:
	add.l	d0,d2		;$0081_0000
	add.l	d1,d3		;$0100_0000
	move.l	d5,d6
	move.l	d2,d4		;$0081_0000
	move.l	d3,d5		;$0100_0000
	swap	d4		;$0000_0081
	move.w	d4,d5		;$0100_0081
	asl.w	#8,d5		;$0100_8100
	asr.l	#8,d5		;$0001_0081
	sub.l	d5,d6		;$0000_0000
	move.w	d6,(a0)+
	dbra	d7,?loop


;xposiw = xposi*cos+yposi*sin
;yposiw = xposi*-sin+yposi*cos

	move.b	rotdir,d0
	bsr.w	sinset
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	move.w	rottest,d4
	muls	d4,d0
	muls	d4,d1
	asr.l	#8,d0
	asr.l	#8,d1
	addi.w	#$0000,d2
	addi.w	#$0000,d3
	movem.w	d0-d1,-(sp)
	neg.w	d0
	muls	d2,d1
	muls	d3,d0
	add.l	d1,d0
	asr.l	#8,d0
	addi.w	#$120,d0
	move.w	d0,hposi(a0)
	movem.w	(sp)+,d0-d1
	muls	d2,d0
	muls	d3,d1
	add.l	d1,d0
	asr.l	#8,d0
	addi.w	#$0f0,d0
	move.w	d0,vposi(a0)
	*
	bsr.w	actionsub
	move.b	rotdir,d0
	lsr.b	#2,d0
	andi.b	#$0f,d0
	move.b	d0,patno(a0)

	end

SD:FF8010  FFE8  0000  FFE8  0000   0000  0000  0000  0000   ?h..?h..........
SD:FF8110  FFF0  FFEF  FFEF  FFEF   0000  0000  0000  0000   ?p?o?o?o........
SD:FF8210  0000  FFE8  0000  FFE8   0000  0000  0000  0000   ..?h..?h........
SD:FF8310  0011  FFF0  0011  FFEF   0000  0000  0000  0000   ..?p..?o........
SD:FF8410  0018  0000  0018  0000   0000  0000  0000  0000   ................
SD:FF8510  0011  0011  0010  0011   0000  0000  0000  0000   ................
SD:FF8610  0000  0018  0000  0018   0000  0000  0000  0000   ................
SD:FF8710  FFEF  0011  FFEF  0010   0000  0000  0000  0000   ?o..?o..........

ERX68K>d 0ff8000,-2
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8000  006C  003C  0084  003C   006C  0054  0084  0054   ?l.<...<?l.T...T
SD:FF8010  FFE8  0000  FFE8  0000   0000  0000  0000  0000   ?h..?h..........
SD:FF8020  007E  002B  0096  002E   007C  0043  0094  0045   .~.+.....|.C...E
SD:FF8030  FFE8  FFFD  FFE8  FFFE   0000  0000  0000  0000   ?h.}?h.~........
SD:FF8040  0091  001D  00A9  0021   008D  0034  00A4  0039   .....).!..?4.$?9
SD:FF8050  FFE8  FFFC  FFE9  FFFB   0000  0000  0000  0000   ?h.|?i.{........
SD:FF8060  00A8  0010  00BF  0017   00A1  0027  00B8  002E   .(.......!.'?8..
SD:FF8070  FFE9  FFF9  FFE9  FFF9   0000  0000  0000  0000   ?i?y?i?y........
SD:FF8080  00BE  0005  00D4  000E   00B5  001B  00CB  0025   .>...T..?5...K.%
SD:FF8090  FFEA  FFF7  FFEA  FFF6   0000  0000  0000  0000   ?j?w?j?v........
SD:FF80A0  00D6  FFFD  00EB  0008   00CA  0012  00E0  001D   .V.}?k...J...`..
SD:FF80B0  FFEB  FFF5  FFEA  FFF5   0000  0000  0000  0000   ?k?u?j?u........
SD:FF80C0  00EE  FFF7  0102  0004   00E1  000A  00F5  0018   ?n?w....?a..?u..
SD:FF80D0  FFEC  FFF3  FFEC  FFF2   0000  0000  0000  0000   ?l?s?l?r........
SD:FF80E0  0107  FFF3  0119  0002   00F8  0006  010A  0015   ..?s....?x......
SD:FF80F0  FFEE  FFF1  FFEE  FFF1   0000  0000  0000  0000   ?n?q?n?q........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8100  0120  FFF1  0130  0002   010F  0002  0120  0013   . ?q?0....... ..
SD:FF8110  FFF0  FFEF  FFEF  FFEF   0000  0000  0000  0000   ?p?o?o?o........
SD:FF8120  0138  FFF3  0147  0006   0126  0002  0135  0015   ?8?s.G...&..?5..
SD:FF8130  FFF1  FFED  FFF1  FFED   0000  0000  0000  0000   ?q?m?q?m........
SD:FF8140  0151  FFF7  015E  000A   013D  0004  014A  0018   .Q?w.^...=...J..
SD:FF8150  FFF3  FFED  FFF3  FFEC   0000  0000  0000  0000   ?s?m?s?l........
SD:FF8160  0169  FFFD  0175  0012   0154  0008  015F  001D   ?i.}?u...T..._..
SD:FF8170  FFF4  FFEB  FFF5  FFEB   0000  0000  0000  0000   ?t?k?u?k........
SD:FF8180  0181  0005  018A  001B   016B  000E  0174  0025   ........?k..?t.%
SD:FF8190  FFF7  FFEA  FFF7  FFE9   0000  0000  0000  0000   ?w?j?w?i........
SD:FF81A0  0197  0010  019E  0027   0180  0017  0187  002E   .......'........
SD:FF81B0  FFF9  FFE9  FFF9  FFE9   0000  0000  0000  0000   ?y?i?y?i........
SD:FF81C0  01AE  001D  01B2  0034   0196  0021  019B  0039   ....?2?4...!..?9
SD:FF81D0  FFFC  FFE9  FFFB  FFE8   0000  0000  0000  0000   .|?i.{?h........
SD:FF81E0  01C1  002B  01C3  0043   01A9  002E  01AB  0045   .A.+.C.C.)...+.E
SD:FF81F0  FFFE  FFE8  FFFE  FFE9   0000  0000  0000  0000   .~?h.~?i........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8200  01D4  003C  01D4  0054   01BC  003C  01BC  0054   .T.<.T.T.<.<.<.T
SD:FF8210  0000  FFE8  0000  FFE8   0000  0000  0000  0000   ..?h..?h........
SD:FF8220  01E4  004E  01E1  0066   01CC  004C  01CA  0064   ?d.N?a?f.L.L.J?d
SD:FF8230  0003  FFE8  0002  FFE8   0000  0000  0000  0000   ..?h..?h........
SD:FF8240  01F2  0061  01EE  0079   01DB  005D  01D6  0074   ?r?a?n?y.[.].V?t
SD:FF8250  0004  FFE8  0005  FFE9   0000  0000  0000  0000   ..?h..?i........
SD:FF8260  01FF  0078  01F8  008F   01E8  0071  01E1  0088   ..?x?x..?h?q?a..
SD:FF8270  0007  FFE9  0007  FFE9   0000  0000  0000  0000   ..?i..?i........
SD:FF8280  020A  008E  0201  00A4   01F4  0085  01EA  009B   .......$?t..?j..
SD:FF8290  0009  FFEA  000A  FFEA   0000  0000  0000  0000   ..?j..?j........
SD:FF82A0  0212  00A6  0207  00BB   01FD  009A  01F2  00B0   ...&...;.}..?r?0
SD:FF82B0  000B  FFEB  000B  FFEA   0000  0000  0000  0000   ..?k..?j........
SD:FF82C0  0218  00BE  020B  00D2   0205  00B1  01F7  00C5   ...>...R..?1?w.E
SD:FF82D0  000D  FFEC  000E  FFEC   0000  0000  0000  0000   ..?l..?l........
SD:FF82E0  021C  00D7  020D  00E9   0209  00C8  01FA  00DA   ...W..?i...H?z.Z
SD:FF82F0  000F  FFEE  000F  FFEE   0000  0000  0000  0000   ..?n..?n........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8300  021E  00F0  020D  0100   020D  00DF  01FC  00F0   ..?p......._.|?p
SD:FF8310  0011  FFF0  0011  FFEF   0000  0000  0000  0000   ..?p..?o........
SD:FF8320  021C  0108  0209  0117   020D  00F6  01FA  0105   ..........?v?z..
SD:FF8330  0013  FFF1  0013  FFF1   0000  0000  0000  0000   ..?q..?q........
SD:FF8340  0218  0121  0205  012E   020B  010D  01F7  011A   ...!........?w..
SD:FF8350  0013  FFF3  0014  FFF3   0000  0000  0000  0000   ..?s..?s........
SD:FF8360  0212  0139  01FD  0145   0207  0124  01F2  012F   ..?9.}.E...$?r./
SD:FF8370  0015  FFF4  0015  FFF5   0000  0000  0000  0000   ..?t..?u........
SD:FF8380  020A  0151  01F4  015A   0201  013B  01EA  0144   ...Q?t.Z...;?j.D
SD:FF8390  0016  FFF7  0017  FFF7   0000  0000  0000  0000   ..?w..?w........
SD:FF83A0  01FF  0167  01E8  016E   01F8  0150  01E1  0157   ..?g?h?n?x.P?a.W
SD:FF83B0  0017  FFF9  0017  FFF9   0000  0000  0000  0000   ..?y..?y........
SD:FF83C0  01F2  017E  01DB  0182   01EE  0166  01D6  016B   ?r.~.[..?n?f.V?k
SD:FF83D0  0017  FFFC  0018  FFFB   0000  0000  0000  0000   ...|...{........
SD:FF83E0  01E4  0191  01CC  0193   01E1  0179  01CA  017B   ?d...L..?a?y.J.{
SD:FF83F0  0018  FFFE  0017  FFFE   0000  0000  0000  0000   ...~...~........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8400  01D4  01A4  01BC  01A4   01D4  018C  01BC  018C   .T.$.<.$.T...<..
SD:FF8410  0018  0000  0018  0000   0000  0000  0000  0000   ................
SD:FF8420  01C1  01B4  01A9  01B1   01C3  019C  01AB  019A   .A?4.)?1.C...+..
SD:FF8430  0018  0003  0018  0002   0000  0000  0000  0000   ................
SD:FF8440  01AE  01C2  0196  01BE   01B2  01AB  019B  01A6   ...B...>?2.+...&
SD:FF8450  0018  0004  0017  0005   0000  0000  0000  0000   ................
SD:FF8460  0197  01CF  0180  01C8   019E  01B8  0187  01B1   ...O...H..?8..?1
SD:FF8470  0017  0007  0017  0007   0000  0000  0000  0000   ................
SD:FF8480  0181  01DA  016B  01D1   018A  01C4  0174  01BA   ...Z?k.Q...D?t.:
SD:FF8490  0016  0009  0016  000A   0000  0000  0000  0000   ................
SD:FF84A0  0169  01E2  0154  01D7   0175  01CD  015F  01C2   ?i?b.T.W?u.M._.B
SD:FF84B0  0015  000B  0016  000B   0000  0000  0000  0000   ................
SD:FF84C0  0151  01E8  013D  01DB   015E  01D5  014A  01C7   .Q?h.=.[.^.U.J.G
SD:FF84D0  0014  000D  0014  000E   0000  0000  0000  0000   ................
SD:FF84E0  0138  01EC  0126  01DD   0147  01D9  0135  01CA   ?8?l.&.].G.Y?5.J
SD:FF84F0  0012  000F  0012  000F   0000  0000  0000  0000   ................
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8500  0120  01EE  010F  01DD   0130  01DD  0120  01CC   . ?n...]?0.]. .L
SD:FF8510  0011  0011  0010  0011   0000  0000  0000  0000   ................
SD:FF8520  0107  01EC  00F8  01D9   0119  01DD  010A  01CA   ..?l?x.Y...]...J
SD:FF8530  000F  0013  000F  0013   0000  0000  0000  0000   ................
SD:FF8540  00EE  01E8  00E1  01D5   0102  01DB  00F5  01C7   ?n?h?a.U...[?u.G
SD:FF8550  000D  0013  000D  0014   0000  0000  0000  0000   ................
SD:FF8560  00D6  01E2  00CA  01CD   00EB  01D7  00E0  01C2   .V?b.J.M?k.W.`.B
SD:FF8570  000C  0015  000B  0015   0000  0000  0000  0000   ................
SD:FF8580  00BE  01DA  00B5  01C4   00D4  01D1  00CB  01BA   .>.Z?5.D.T.Q.K.:
SD:FF8590  0009  0016  0009  0017   0000  0000  0000  0000   ................
SD:FF85A0  00A8  01CF  00A1  01B8   00BF  01C8  00B8  01B1   .(.O.!?8...H?8?1
SD:FF85B0  0007  0017  0007  0017   0000  0000  0000  0000   ................
SD:FF85C0  0091  01C2  008D  01AB   00A9  01BE  00A4  01A6   ...B...+.).>.$.&
SD:FF85D0  0004  0017  0005  0018   0000  0000  0000  0000   ................
SD:FF85E0  007E  01B4  007C  019C   0096  01B1  0094  019A   .~?4.|....?1....
SD:FF85F0  0002  0018  0002  0017   0000  0000  0000  0000   ................
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8600  006C  01A4  006C  018C   0084  01A4  0084  018C   ?l.$?l.....$....
SD:FF8610  0000  0018  0000  0018   0000  0000  0000  0000   ................
SD:FF8620  005B  0191  005E  0179   0073  0193  0075  017B   .[...^?y?s..?u.{
SD:FF8630  FFFD  0018  FFFE  0018   0000  0000  0000  0000   .}...~..........
SD:FF8640  004D  017E  0051  0166   0064  0182  0069  016B   .M.~.Q?f?d..?i?k
SD:FF8650  FFFC  0018  FFFB  0017   0000  0000  0000  0000   .|...{..........
SD:FF8660  0040  0167  0047  0150   0057  016E  005E  0157   .@?g.G.P.W?n.^.W
SD:FF8670  FFF9  0017  FFF9  0017   0000  0000  0000  0000   ?y..?y..........
SD:FF8680  0035  0151  003E  013B   004B  015A  0055  0144   ?5.Q.>.;.K.Z.U.D
SD:FF8690  FFF7  0016  FFF6  0016   0000  0000  0000  0000   ?w..?v..........
SD:FF86A0  002D  0139  0038  0124   0042  0145  004D  012F   .-?9?8.$.B.E.M./
SD:FF86B0  FFF5  0015  FFF5  0016   0000  0000  0000  0000   ?u..?u..........
SD:FF86C0  0027  0121  0034  010D   003A  012E  0048  011A   .'.!?4...:...H..
SD:FF86D0  FFF3  0014  FFF2  0014   0000  0000  0000  0000   ?s..?r..........
SD:FF86E0  0023  0108  0032  00F6   0036  0117  0045  0105   .#..?2?v?6...E..
SD:FF86F0  FFF1  0012  FFF1  0012   0000  0000  0000  0000   ?q..?q..........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8700  0021  00F0  0032  00DF   0032  0100  0043  00F0   .!?p?2._?2...C?p
SD:FF8710  FFEF  0011  FFEF  0010   0000  0000  0000  0000   ?o..?o..........
SD:FF8720  0023  00D7  0036  00C8   0032  00E9  0045  00DA   .#.W?6.H?2?i.E.Z
SD:FF8730  FFED  000F  FFED  000F   0000  0000  0000  0000   ?m..?m..........
SD:FF8740  0027  00BE  003A  00B1   0034  00D2  0048  00C5   .'.>.:?1?4.R.H.E
SD:FF8750  FFED  000D  FFEC  000D   0000  0000  0000  0000   ?m..?l..........
SD:FF8760  002D  00A6  0042  009A   0038  00BB  004D  00B0   .-.&.B..?8.;.M?0
SD:FF8770  FFEB  000C  FFEB  000B   0000  0000  0000  0000   ?k..?k..........
SD:FF8780  0035  008E  004B  0085   003E  00A4  0055  009B   ?5...K...>.$.U..
SD:FF8790  FFEA  0009  FFE9  0009   0000  0000  0000  0000   ?j..?i..........
SD:FF87A0  0040  0078  0057  0071   0047  008F  005E  0088   .@?x.W?q.G...^..
SD:FF87B0  FFE9  0007  FFE9  0007   0000  0000  0000  0000   ?i..?i..........
SD:FF87C0  004D  0061  0064  005D   0051  0079  0069  0074   .M?a?d.].Q?y?i?t
SD:FF87D0  FFE9  0004  FFE8  0005   0000  0000  0000  0000   ?i..?h..........
SD:FF87E0  005B  004E  0073  004C   005E  0066  0075  0064   .[.N?s.L.^?f?u?d
SD:FF87F0  FFE8  0002  FFE9  0002   0000  0000  0000  0000   ?h..?i..........

ERX68K>d 0ff8000,-2
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8000  FFF4  FFF4  000C  FFF4   FFF4  000C  000C  000C   ?t?t..?t?t......
SD:FF8010  FFE8  0000  FFE8  0000   0000  ffe8  0000  ffe8   ?h..?h..........
SD:FF8020  FFF5  FFF2  000D  FFF5   FFF2  000A  000A  000D   ?u?r..?u?r......
SD:FF8030  FFE8  FFFD  FFE8  FFFD   0003  ffe8  0003  ffe8   ?h.}?h.}........
SD:FF8040  FFF6  FFF1  000E  FFF6   FFF1  0009  0009  000E   ?v?q..?v?q......
SD:FF8050  FFE8  FFFB  FFE8  FFFB   0005  0000  0000  0000   ?h.{?h.{........
SD:FF8060  FFF8  FFF1  000E  FFF8   FFF1  0007  0007  000E   ?x?q..?x?q......
SD:FF8070  FFEA  FFF9  FFEA  FFF9   0000  0000  0000  0000   ?j?y?j?y........
SD:FF8080  FFF9  FFF0  000F  FFF9   FFF0  0006  0006  000F   ?y?p..?y?p......
SD:FF8090  FFEA  FFF7  FFEA  FFF7   0000  0000  0000  0000   ?j?w?j?w........
SD:FF80A0  FFFB  FFEF  0010  FFFB   FFEF  0004  0004  0010   .{?o...{?o......
SD:FF80B0  FFEB  FFF4  FFEB  FFF4   0000  0000  0000  0000   ?k?t?k?t........
SD:FF80C0  FFFC  FFEF  0010  FFFC   FFEF  0003  0003  0010   .|?o...|?o......
SD:FF80D0  FFEC  FFF3  FFEC  FFF3   0000  0000  0000  0000   ?l?s?l?s........
SD:FF80E0  FFFE  FFEF  0010  FFFE   FFEF  0001  0001  0010   .~?o...~?o......
SD:FF80F0  FFEE  FFF1  FFEE  FFF1   0000  0000  0000  0000   ?n?q?n?q........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8100  0000  FFEF  0010  0000   FFEF  0000  0000  0010   ..?o....?o......
SD:FF8110  FFF0  FFEF  FFEF  FFF0   0000  0000  0000  0000   ?p?o?o?p........
SD:FF8120  0001  FFEF  0010  0001   FFEF  FFFE  FFFE  0010   ..?o....?o.~.~..
SD:FF8130  FFF1  FFEE  FFF1  FFEE   0000  0000  0000  0000   ?q?n?q?n........
SD:FF8140  0003  FFEF  0010  0003   FFEF  FFFC  FFFC  0010   ..?o....?o.|.|..
SD:FF8150  FFF3  FFEC  FFF3  FFEC   0000  0000  0000  0000   ?s?l?s?l........
SD:FF8160  0004  FFEF  0010  0004   FFEF  FFFB  FFFB  0010   ..?o....?o.{.{..
SD:FF8170  FFF4  FFEB  FFF4  FFEB   0000  0000  0000  0000   ?t?k?t?k........
SD:FF8180  0006  FFF0  000F  0006   FFF0  FFF9  FFF9  000F   ..?p....?p?y?y..
SD:FF8190  FFF7  FFEA  FFF7  FFEA   0000  0000  0000  0000   ?w?j?w?j........
SD:FF81A0  0007  FFF1  000E  0007   FFF1  FFF8  FFF8  000E   ..?q....?q?x?x..
SD:FF81B0  FFF9  FFEA  FFF9  FFEA   0000  0000  0000  0000   ?y?j?y?j........
SD:FF81C0  0009  FFF1  000E  0009   FFF1  FFF6  FFF6  000E   ..?q....?q?v?v..
SD:FF81D0  FFFB  FFE8  FFFB  FFE8   0000  0000  0000  0000   .{?h.{?h........
SD:FF81E0  000A  FFF2  000D  000A   FFF2  FFF5  FFF5  000D   ..?r....?r?u?u..
SD:FF81F0  FFFD  FFE8  FFFD  FFE8   0000  0000  0000  0000   .}?h.}?h........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8200  000C  FFF4  000C  000C   FFF4  FFF4  FFF4  000C   ..?t....?t?t?t..
SD:FF8210  0000  FFE8  0000  FFE8   0000  0000  0000  0000   ..?h..?h........
SD:FF8220  000D  FFF5  000A  000D   FFF5  FFF2  FFF2  000A   ..?u....?u?r?r..
SD:FF8230  0003  FFE8  0003  FFE8   0000  0000  0000  0000   ..?h..?h........
SD:FF8240  000E  FFF6  0009  000E   FFF6  FFF1  FFF1  0009   ..?v....?v?q?q..
SD:FF8250  0005  FFE8  0005  FFE8   0000  0000  0000  0000   ..?h..?h........
SD:FF8260  000E  FFF8  0007  000E   FFF8  FFF1  FFF1  0007   ..?x....?x?q?q..
SD:FF8270  0007  FFEA  0007  FFEA   0000  0000  0000  0000   ..?j..?j........
SD:FF8280  000F  FFF9  0006  000F   FFF9  FFF0  FFF0  0006   ..?y....?y?p?p..
SD:FF8290  0009  FFEA  0009  FFEA   0000  0000  0000  0000   ..?j..?j........
SD:FF82A0  0010  FFFB  0004  0010   FFFB  FFEF  FFEF  0004   ...{.....{?o?o..
SD:FF82B0  000C  FFEB  000C  FFEB   0000  0000  0000  0000   ..?k..?k........
SD:FF82C0  0010  FFFC  0003  0010   FFFC  FFEF  FFEF  0003   ...|.....|?o?o..
SD:FF82D0  000D  FFEC  000D  FFEC   0000  0000  0000  0000   ..?l..?l........
SD:FF82E0  0010  FFFE  0001  0010   FFFE  FFEF  FFEF  0001   ...~.....~?o?o..
SD:FF82F0  000F  FFEE  000F  FFEE   0000  0000  0000  0000   ..?n..?n........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8300  0010  0000  0000  0010   0000  FFEF  FFEF  0000   ..........?o?o..
SD:FF8310  0010  FFF0  0011  FFEF   0000  0000  0000  0000   ..?p..?o........
SD:FF8320  0010  0001  FFFE  0010   0001  FFEF  FFEF  FFFE   .....~....?o?o.~
SD:FF8330  0012  FFF1  0012  FFF1   0000  0000  0000  0000   ..?q..?q........
SD:FF8340  0010  0003  FFFC  0010   0003  FFEF  FFEF  FFFC   .....|....?o?o.|
SD:FF8350  0014  FFF3  0014  FFF3   0000  0000  0000  0000   ..?s..?s........
SD:FF8360  0010  0004  FFFB  0010   0004  FFEF  FFEF  FFFB   .....{....?o?o.{
SD:FF8370  0015  FFF4  0015  FFF4   0000  0000  0000  0000   ..?t..?t........
SD:FF8380  000F  0006  FFF9  000F   0006  FFF0  FFF0  FFF9   ....?y....?p?p?y
SD:FF8390  0016  FFF7  0016  FFF7   0000  0000  0000  0000   ..?w..?w........
SD:FF83A0  000E  0007  FFF8  000E   0007  FFF1  FFF1  FFF8   ....?x....?q?q?x
SD:FF83B0  0016  FFF9  0016  FFF9   0000  0000  0000  0000   ..?y..?y........
SD:FF83C0  000E  0009  FFF6  000E   0009  FFF1  FFF1  FFF6   ....?v....?q?q?v
SD:FF83D0  0018  FFFB  0018  FFFB   0000  0000  0000  0000   ...{...{........
SD:FF83E0  000D  000A  FFF5  000D   000A  FFF2  FFF2  FFF5   ....?u....?r?r?u
SD:FF83F0  0018  FFFD  0018  FFFD   0000  0000  0000  0000   ...}...}........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8400  000C  000C  FFF4  000C   000C  FFF4  FFF4  FFF4   ....?t....?t?t?t
SD:FF8410  0018  0000  0018  0000   0000  0000  0000  0000   ................
SD:FF8420  000A  000D  FFF2  000A   000D  FFF5  FFF5  FFF2   ....?r....?u?u?r
SD:FF8430  0018  0003  0018  0003   0000  0000  0000  0000   ................
SD:FF8440  0009  000E  FFF1  0009   000E  FFF6  FFF6  FFF1   ....?q....?v?v?q
SD:FF8450  0018  0005  0018  0005   0000  0000  0000  0000   ................
SD:FF8460  0007  000E  FFF1  0007   000E  FFF8  FFF8  FFF1   ....?q....?x?x?q
SD:FF8470  0016  0007  0016  0007   0000  0000  0000  0000   ................
SD:FF8480  0006  000F  FFF0  0006   000F  FFF9  FFF9  FFF0   ....?p....?y?y?p
SD:FF8490  0016  0009  0016  0009   0000  0000  0000  0000   ................
SD:FF84A0  0004  0010  FFEF  0004   0010  FFFB  FFFB  FFEF   ....?o.....{.{?o
SD:FF84B0  0015  000C  0015  000C   0000  0000  0000  0000   ................
SD:FF84C0  0003  0010  FFEF  0003   0010  FFFC  FFFC  FFEF   ....?o.....|.|?o
SD:FF84D0  0014  000D  0014  000D   0000  0000  0000  0000   ................
SD:FF84E0  0001  0010  FFEF  0001   0010  FFFE  FFFE  FFEF   ....?o.....~.~?o
SD:FF84F0  0012  000F  0012  000F   0000  0000  0000  0000   ................
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8500  0000  0010  FFEF  0000   0010  0000  0000  FFEF   ....?o........?o
SD:FF8510  0011  0010  0010  0011   0000  0000  0000  0000   ................
SD:FF8520  FFFE  0010  FFEF  FFFE   0010  0001  0001  FFEF   .~..?o.~......?o
SD:FF8530  000F  0012  000F  0012   0000  0000  0000  0000   ................
SD:FF8540  FFFC  0010  FFEF  FFFC   0010  0003  0003  FFEF   .|..?o.|......?o
SD:FF8550  000D  0014  000D  0014   0000  0000  0000  0000   ................
SD:FF8560  FFFB  0010  FFEF  FFFB   0010  0004  0004  FFEF   .{..?o.{......?o
SD:FF8570  000C  0015  000C  0015   0000  0000  0000  0000   ................
SD:FF8580  FFF9  000F  FFF0  FFF9   000F  0006  0006  FFF0   ?y..?p?y......?p
SD:FF8590  0009  0016  0009  0016   0000  0000  0000  0000   ................
SD:FF85A0  FFF8  000E  FFF1  FFF8   000E  0007  0007  FFF1   ?x..?q?x......?q
SD:FF85B0  0007  0016  0007  0016   0000  0000  0000  0000   ................
SD:FF85C0  FFF6  000E  FFF1  FFF6   000E  0009  0009  FFF1   ?v..?q?v......?q
SD:FF85D0  0005  0018  0005  0018   0000  0000  0000  0000   ................
SD:FF85E0  FFF5  000D  FFF2  FFF5   000D  000A  000A  FFF2   ?u..?r?u......?r
SD:FF85F0  0003  0018  0003  0018   0000  0000  0000  0000   ................
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8600  FFF4  000C  FFF4  FFF4   000C  000C  000C  FFF4   ?t..?t?t......?t
SD:FF8610  0000  0018  0000  0018   0000  0000  0000  0000   ................
SD:FF8620  FFF2  000A  FFF5  FFF2   000A  000D  000D  FFF5   ?r..?u?r......?u
SD:FF8630  FFFD  0018  FFFD  0018   0000  0000  0000  0000   .}...}..........
SD:FF8640  FFF1  0009  FFF6  FFF1   0009  000E  000E  FFF6   ?q..?v?q......?v
SD:FF8650  FFFB  0018  FFFB  0018   0000  0000  0000  0000   .{...{..........
SD:FF8660  FFF1  0007  FFF8  FFF1   0007  000E  000E  FFF8   ?q..?x?q......?x
SD:FF8670  FFF9  0016  FFF9  0016   0000  0000  0000  0000   ?y..?y..........
SD:FF8680  FFF0  0006  FFF9  FFF0   0006  000F  000F  FFF9   ?p..?y?p......?y
SD:FF8690  FFF7  0016  FFF7  0016   0000  0000  0000  0000   ?w..?w..........
SD:FF86A0  FFEF  0004  FFFB  FFEF   0004  0010  0010  FFFB   ?o...{?o.......{
SD:FF86B0  FFF4  0015  FFF4  0015   0000  0000  0000  0000   ?t..?t..........
SD:FF86C0  FFEF  0003  FFFC  FFEF   0003  0010  0010  FFFC   ?o...|?o.......|
SD:FF86D0  FFF3  0014  FFF3  0014   0000  0000  0000  0000   ?s..?s..........
SD:FF86E0  FFEF  0001  FFFE  FFEF   0001  0010  0010  FFFE   ?o...~?o.......~
SD:FF86F0  FFF1  0012  FFF1  0012   0000  0000  0000  0000   ?q..?q..........
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FF8700  FFEF  0000  0000  FFEF   0000  0010  0010  0000   ?o....?o........
SD:FF8710  FFEF  0011  FFF0  0010   0000  0000  0000  0000   ?o..?p..........
SD:FF8720  FFEF  FFFE  0001  FFEF   FFFE  0010  0010  0001   ?o.~..?o.~......
SD:FF8730  FFEE  000F  FFEE  000F   0000  0000  0000  0000   ?n..?n..........
SD:FF8740  FFEF  FFFC  0003  FFEF   FFFC  0010  0010  0003   ?o.|..?o.|......
SD:FF8750  FFEC  000D  FFEC  000D   0000  0000  0000  0000   ?l..?l..........
SD:FF8760  FFEF  FFFB  0004  FFEF   FFFB  0010  0010  0004   ?o.{..?o.{......
SD:FF8770  FFEB  000C  FFEB  000C   0000  0000  0000  0000   ?k..?k..........
SD:FF8780  FFF0  FFF9  0006  FFF0   FFF9  000F  000F  0006   ?p?y..?p?y......
SD:FF8790  FFEA  0009  FFEA  0009   0000  0000  0000  0000   ?j..?j..........
SD:FF87A0  FFF1  FFF8  0007  FFF1   FFF8  000E  000E  0007   ?q?x..?q?x......
SD:FF87B0  FFEA  0007  FFEA  0007   0000  0000  0000  0000   ?j..?j..........
SD:FF87C0  FFF1  FFF6  0009  FFF1   FFF6  000E  000E  0009   ?q?v..?q?v......
SD:FF87D0  FFE8  0005  FFE8  0005   0000  0000  0000  0000   ?h..?h..........
SD:FF87E0  FFF2  FFF5  000A  FFF2   FFF5  000D  000D  000A   ?r?u..?r?u......
SD:FF87F0  FFE8  0003  FFE8  0003   0000  0000  0000  0000   ?h..?h..........
