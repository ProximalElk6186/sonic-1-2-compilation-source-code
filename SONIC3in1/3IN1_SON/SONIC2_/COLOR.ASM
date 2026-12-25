;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xref	sync,divdevcnt
	xdef	colorset,colorset2,fadein,fadeout,fadein0,fadein1,fadeout1
	xdef	flashin,flashout,flashout1
*** yama ************************************************************************
	xdef	flashout2,fadein2,flashin2
*********************************************************************************
	xdef	lclchg,clchgctr,clchgadva,colorset3,colorset4

playerflag	equ	$2a		;1: playerflag
;-------------------------------------------------------
;	color change controle
;-------------------------------------------------------
clchgctr:
	bsr.w	clchgsupersonic
	moveq	#0,d2	;keep
	moveq	#0,d0
	move.b	stageno,d0
*	bne.s	.end
	add.w	d0,d0
	move.w	clchgctrtbl(pc,d0.w),d0
	jmp	clchgctrtbl(pc,d0.w)
.end:
	rts
clchgctrtbl:
	dc.w	clchgzone00-clchgctrtbl
	dc.w	clchgzone01-clchgctrtbl
	dc.w	clchgzone02-clchgctrtbl
	dc.w	clchgzone03-clchgctrtbl
	dc.w	clchgzone04-clchgctrtbl
	dc.w	clchgzone05-clchgctrtbl
	dc.w	clchgzone06-clchgctrtbl
	dc.w	clchgzone07-clchgctrtbl
	dc.w	clchgzone08-clchgctrtbl
	dc.w	clchgzone09-clchgctrtbl
	dc.w	clchgzone0a-clchgctrtbl
	dc.w	clchgzone0b-clchgctrtbl
	dc.w	clchgzone0c-clchgctrtbl
	dc.w	clchgzone0d-clchgctrtbl
	dc.w	clchgzone0e-clchgctrtbl
	dc.w	clchgzone0f-clchgctrtbl
	dc.w	clchgzone10-clchgctrtbl
clchgzone01:
clchgzone03:
clchgzone09:
	rts

clchgadva:
clchgzone00:
;green hill color change
	lea	clzone00_1,a0
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.end
	move.w	#8-1,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addq.w	#1,clchgcnt		; color change counter
	andi.w	#3,d0
	lsl.w	#3,d0
	move.l	0(a0,d0.w),colorwk+$13*2
	move.l	4(a0,d0.w),colorwk+$1e*2
	;
.end:
	rts

clchgzone02:
;wood
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.jump2
	move.w	#3-1,clchgtim		; color change timer
	;
	lea	clzone02_1,a0
	move.w	clchgcnt,d0		; color change counter
	subq.w	#2,clchgcnt		; color change counter
	bcc.s	.jump
	move.w	#3*2,clchgcnt
.jump:
	lea	colorwk+$33*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
.jump2:
	rts

clchgzone04:
clchgzone05:
;metropolis
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.jump2
	move.w	#18-1,clchgtim		; color change timer
	;
	lea	clzone04_1,a0
	move.w	clchgcnt,d0		; color change counter
	addq.w	#2,clchgcnt		; color change counter
	cmpi.w	#6*2,clchgcnt
	bcs.s	.jump
	move.w	#0,clchgcnt
.jump:
	lea	colorwk+$25*2,a1
	move.w	0(a0,d0.w),(a1)
.jump2:
	subq.w	#1,clchgtim2		; color change timer
	bpl.s	.jump4
	move.w	#3-1,clchgtim2		; color change timer
	;
	lea	clzone04_2,a0
	move.w	clchgcnt2,d0		; color change counter
	addq.w	#2,clchgcnt2		; color change counter
	cmpi.w	#3*2,clchgcnt2
	bcs.s	.jump3
	move.w	#0,clchgcnt2
.jump3:
	lea	colorwk+$21*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.w	4(a0,d0.w),(a1)
.jump4:
	subq.w	#1,clchgtim3		; color change timer
	bpl.s	.jump6
	move.w	#10-1,clchgtim3		; color change timer
	;
	lea	clzone04_3,a0
	move.w	clchgcnt3,d0		; color change counter
	addq.w	#2,clchgcnt3		; color change counter
	cmpi.w	#10*2,clchgcnt3
	bcs.s	.jump5
	move.w	#0,clchgcnt3
.jump5:
	lea	colorwk+$2f*2,a1
	move.w	0(a0,d0.w),(a1)
.jump6:
	rts

clchgzone07:
;hill top color change
	lea	clzone00_2,a0
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.end
	move.w	#0,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addq.w	#1,clchgcnt		; color change counter
	andi.w	#15,d0
	move.b	clchgzone07tbl(pc,d0.w),clchgtim+1
	lsl.w	#3,d0
	move.l	0(a0,d0.w),colorwk+$13*2
	move.l	4(a0,d0.w),colorwk+$1e*2
	;
.end:
	rts
clchgzone07tbl:
	dc.b	12-1,12-1,12-1,11-1
	dc.b	09-1,11-1,12-1,12-1
	dc.b	12-1,12-1,14-1,16-1
	dc.b	14-1,12-1,12-1,12-1


clchgzone08:
;zone08 color change
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.jump2
	move.w	#5-1,clchgtim		; color change timer
	;
	lea	clzone08_1,a0
	move.w	clchgcnt,d0		; color change counter
	subq.w	#2,clchgcnt		; color change counter
	bcc.s	.jump
	move.w	#6,clchgcnt
.jump:
	lea	colorwk+$39*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
	lea	clzone08_2,a0
	lea	colorwk3+$39*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
	;
.jump2:
	rts

clchgzone0a:
;zone0a
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.end
	move.w	#8-1,clchgtim		; color change timer
	;
	lea	clzone0a_1,a0
	move.w	clchgcnt,d0		; color change counter
	addq.w	#2,clchgcnt		; color change counter
	andi.w	#3*2,clchgcnt
	lea	colorwk+$2a*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
.end:
	rts

clchgzone0b:
;zone0b
	tst.b	bossstart
	bne.s	.end
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.end
	move.w	#2-1,clchgtim		; color change timer
	;
	lea	clzone0b_1,a0
	move.w	clchgcnt,d0		; color change counter
	addq.w	#2,clchgcnt		; color change counter
	andi.w	#3*2,clchgcnt
	move.w	0(a0,d0.w),colorwk+$1b*2
.end:
	rts

clchgzone0c:
;zone0c color change
	subq.w	#1,clchgtim		; color change timer
	bpl.w	.jump4
	move.w	#8-1,clchgtim		; color change timer
	;
	lea	clzone0c_1,a0
	move.w	clchgcnt,d0		; color change counter
	addq.w	#2,clchgcnt		; color change counter
	cmpi.w	#3*2,clchgcnt
	bcs.s	.jump
	move.w	#0,clchgcnt
.jump:
	lea	(a0,d0.w),a0
	lea	colorwk,a1
	move.w	00(a0),$25*2(a1)
	move.w	06(a0),$26*2(a1)
	move.w	12(a0),$27*2(a1)
	move.w	18(a0),$2b*2(a1)
	move.w	24(a0),$2c*2(a1)
	move.w	30(a0),$2d*2(a1)

	lea	clzone0c_2,a0
	lea	(a0,d0.w),a0
	move.w	00(a0),$32*2(a1)
	move.w	06(a0),$33*2(a1)
	move.w	12(a0),$34*2(a1)

	lea	clzone0c_3,a0
	move.w	clchgcnt1,d0		; color change counter
	addq.w	#2,clchgcnt1		; color change counter
	cmpi.w	#18*2,clchgcnt1
	bcs.s	.jump3
	move.w	#0,clchgcnt1
.jump3:
	lea	colorwk+$39*2,a1
	move.w	02*2(a0,d0.w),(a1)+
	move.w	01*2(a0,d0.w),(a1)+
	move.w	00*2(a0,d0.w),(a1)+
.jump4:
	tst.b	bossstart
	beq.w	.end
	subq.w	#1,clchgtim2		; color change timer
	bpl.w	.end
	move.w	#4-1,clchgtim2		; color change timer

	move.w	clchgcnt2,d0		; color change counter
	addq.w	#2,clchgcnt2		; color change counter
	cmpi.w	#3*2,clchgcnt2
	bcs.s	.jump5
	move.w	#0,clchgcnt2
.jump5:
	lea	clzone0c_4,a0
	lea	(a0,d0.w),a0
	lea	colorwk,a1
	move.w	00(a0),$12*2(a1)
	move.w	06(a0),$13*2(a1)
	move.w	12(a0),$14*2(a1)

	lea	clzone0c_5,a0
	move.w	clchgcnt3,d0		; color change counter
	addq.w	#2,clchgcnt3		; color change counter
	cmpi.w	#10*2,clchgcnt3
	bcs.s	.jump6
	move.w	#0,clchgcnt3
.jump6:
	move.w	(a0,d0.w),$1e*2(a1)

	lea	clzone0c_6,a0
	move.w	clchgcnt4,d0		; color change counter
	addq.w	#2,clchgcnt4		; color change counter
	andi.w	#7*2,clchgcnt4
	move.w	(a0,d0.w),$1f*2(a1)
.end:
	rts


	ifne	0
clchgzone0c:
;zone0c color change
	subq.w	#1,clchgtim		; color change timer
	bpl.w	clchgzone0cend
	move.w	#6-1,clchgtim		; color change timer
	;
	tst.b	stageno+1
	bne.w	clchgzone0c2
	;
	lea	clzone0c_1,a0
	move.w	clchgcnt,d0		; color change counter
	addq.w	#2,clchgcnt		; color change counter
	cmpi.w	#3*2,clchgcnt
	bcs.s	.jump
	move.w	#0,clchgcnt
.jump:
	lea	(a0,d0.w),a0
	lea	colorwk,a1
	move.w	00(a0),$2d*2(a1)
	move.w	06(a0),$39*2(a1)
	move.w	12(a0),$3a*2(a1)
	move.w	18(a0),$3b*2(a1)
	move.w	24(a0),$3e*2(a1)
	move.w	30(a0),$3f*2(a1)
	;
	lea	clzone0c_2,a0
	move.w	clchgcnt1,d0		; color change counter
	addq.w	#2,clchgcnt1		; color change counter
	cmpi.w	#10*2,clchgcnt1
	bcs.s	.jump2
	move.w	#0,clchgcnt1
.jump2:
	move.w	0(a0,d0.w),colorwk+$3d*2
	;
	lea	clzone0c_3,a0
clchgzone0c1:
	move.w	clchgcnt2,d0		; color change counter
	addq.w	#2,clchgcnt2		; color change counter
	cmpi.w	#12*2,clchgcnt2
	bcs.s	.jump3
	move.w	#0,clchgcnt2
.jump3:
	lea	colorwk+$2e*2,a1
	move.w	00(a0,d0.w),(a1)+
	move.w	12(a0,d0.w),(a1)+
	;
	lea	clzone0c_4,a0
	move.w	clchgcnt3,d0		; color change counter
	addq.w	#2,d0
	move.w	d0,d1
	andi.w	#$07*2,d1
	bne.s	.jump5
	subq.w	#1,clchgcnt4
	bpl.s	.jump4
	move.w	#10-1,clchgcnt4
	bra.s	.jump5
.jump4:
	subq.w	#4*2,d0
.jump5:
	andi.w	#32*2-2,d0
	move.w	d0,clchgcnt3
	lea	colorwk+$31*2,a1
	move.w	00(a0,d0.w),(a1)+
	move.w	32(a0,d0.w),(a1)+
	move.w	64(a0,d0.w),(a1)+
	move.w	96(a0,d0.w),(a1)+
clchgzone0cend:
	rts
clchgzone0c2:
	lea	clzone0c_1,a0
	move.w	clchgcnt,d0		; color change counter
	addq.w	#2,clchgcnt		; color change counter
	cmpi.w	#3*2,clchgcnt
	bcs.s	.jump
	move.w	#0,clchgcnt
.jump:
	lea	(a0,d0.w),a0
	lea	colorwk,a1
	move.w	36(a0),$2d*2(a1)
	move.w	06(a0),$39*2(a1)
	move.w	12(a0),$3a*2(a1)
	move.w	18(a0),$3b*2(a1)
	move.w	42(a0),$3d*2(a1)
	move.w	24(a0),$3e*2(a1)
	move.w	30(a0),$3f*2(a1)
	;
	lea	clzone0c_5,a0
	bra.w	clchgzone0c1
	endc

clchgzone0d:
clchgzone0e:
;zone0d color change
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.jump4
	move.w	#8-1,clchgtim		; color change timer
	;
	lea	clzone0d_1,a0
	move.w	clchgcnt,d0		; color change counter
	addq.w	#6,clchgcnt		; color change counter
	cmpi.w	#9*6,clchgcnt
	bcs.s	.jump
	move.w	#0,clchgcnt
.jump:
	lea	colorwk+$3c*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.w	4(a0,d0.w),(a1)
	;
	lea	clzone0d_2,a0
	move.w	clchgcnt2,d0		; color change counter
	addq.w	#2,clchgcnt2		; color change counter
	cmpi.w	#21*2,clchgcnt2
	bcs.s	.jump3
	move.w	#0,clchgcnt2
.jump3:
	move.w	0(a0,d0.w),colorwk+$3f*2
	;
	lea	clzone0d_3,a0
	move.w	clchgcnt3,d0		; color change counter
	addq.w	#2,clchgcnt3		; color change counter
	andi.w	#$0f*2,clchgcnt3
	move.w	0(a0,d0.w),colorwk+$2f*2
.jump4:
	rts

clchgzone0f:
;neo green hill color change
	lea	clzone0f_1,a0
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.end
	move.w	#6-1,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addq.w	#1,clchgcnt		; color change counter
	andi.w	#3,d0
	lsl.w	#3,d0
	lea	colorwk+$22*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
	;
.end:
	rts

clchgzone06:
clchgzone10:
;zone10 color change
	subq.w	#1,clchgtim		; color change timer
	bpl.s	.jump2
	move.w	#2-1,clchgtim		; color change timer
	;
	lea	clzone10_1,a0
	tst.b	clselectflag		; color change select flag
	beq.s	.jump0
	move.w	#6-1,clchgtim		; color change timer
	lea	clzone10_2,a0
.jump0:
	move.w	clchgcnt,d0		; color change counter
	addq.w	#8,clchgcnt		; color change counter
	cmpi.w	#4*8,clchgcnt
	bcs.s	.jump1
	move.w	#0,clchgcnt
.jump1:
	lea	colorwk+$27*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
.jump2:
	subq.w	#1,clchgtim2		; color change timer
	bpl.s	.jump4
	move.w	#4-1,clchgtim2		; color change timer
	;
	lea	clzone10_3,a0
	move.w	clchgcnt2,d0		; color change counter
	addq.w	#2,clchgcnt2		; color change counter
	cmpi.w	#34*2,clchgcnt2
	bcs.s	.jump3
	move.w	#0,clchgcnt2
.jump3:
	move.w	0(a0,d0.w),colorwk+$2e*2
.jump4:
	subq.w	#1,clchgtim3		; color change timer
	bpl.s	.jump6
	move.w	#6-1,clchgtim3		; color change timer
	;
	lea	clzone10_4,a0
	move.w	clchgcnt3,d0		; color change counter
	addq.w	#2,clchgcnt3		; color change counter
	cmpi.w	#$0c*2,clchgcnt3
	bcs.s	.jump5
	move.w	#0,clchgcnt3
.jump5:
	move.w	0(a0,d0.w),colorwk+$2f*2
.jump6:
	rts


cladva:
;adva color change
	dc.w	$c42,$e86,$eca,$eec	;0
	dc.w	$eec,$c42,$e86,$eca	;1
	dc.w	$eca,$eec,$c42,$e86	;2
	dc.w	$e86,$eca,$eec,$c42	;3


clzone00_1:
;zone00 color change
clzone0f_1:
;zone0f color change
	dc.w	$a86,$e86,$ea8,$eca	;0
	dc.w	$eca,$a86,$e86,$ea8	;1
	dc.w	$ea8,$eca,$a86,$e86	;2
	dc.w	$e86,$ea8,$eca,$a86	;3

clzone00_2:
;zone00 color change
	dc.w	$00e,$06e,$0ae,$0ee	;0
	dc.w	$0ee,$00e,$06e,$0ae	;1
	dc.w	$2ce,$0ee,$00e,$06e	;2
	dc.w	$06e,$4ee,$8ee,$02e	;3

	dc.w	$04e,$08e,$6ee,$aee	;4
	dc.w	$8ee,$02e,$06e,$4ee	;5
	dc.w	$2ce,$0ee,$00e,$06e	;6
	dc.w	$06e,$2ce,$0ee,$00e	;7

	dc.w	$00e,$06e,$0ae,$0ee	;8
	dc.w	$0ce,$00c,$04e,$08e	;9
	dc.w	$06e,$0ac,$00a,$02e	;10
	dc.w	$00c,$04c,$08e,$008	;11

	dc.w	$00a,$02e,$06e,$0ac	;12
	dc.w	$0ce,$00c,$04e,$08e	;13
	dc.w	$0ae,$0ee,$00e,$06e	;14
	dc.w	$06e,$0ae,$0ee,$00e	;15

clzone02_1:
;zone02 color change
	dc.w	$0248,$046a,$048c,$06ce,$0248,$046a,$048c,$06ce

clzone04_1:
;zone04 color change
	dc.w	$0006,$0008,$000a,$000c,$000a,$0008

clzone04_2:
;zone04 color change
	dc.w	$0422,$0866,$0ecc,$0422,$0866,$0ecc

clzone04_3:
;zone04 color change
	dc.w	$00a0,$0000,$00ee,$0000,$002e
	dc.w	$0000,$0e2e,$0000,$0e80,$0000

clzone08_1:
;zone08 color change
	dc.w	$0e44,$0e82,$0ea8,$0eee,$0e44,$0e82,$0ea8,$0eee
clzone08_2:
	dc.w	$0e84,$0ea6,$0ec6,$0ee6,$0e84,$0ea6,$0ec6,$0ee6


clzone0a_1:
;zone0a color change
	dc.w	$0400,$0602,$0804,$0806,$0400,$0602,$0804,$0806

clzone0b_1:
;zone0b color change
	dc.w	$000c,$006e,$00ce,$08ee

clzone0c_1:
;zone0c color changes
	dc.w	$00e,$0ee,$06e	; palette 00 $05
	dc.w	$06e,$00e,$0ee	; palette 00 $06
	dc.w	$0ee,$06e,$00e	; palette 00 $07
	dc.w	$0ec,$080,$0c4	; palette 00 $0b
	dc.w	$0c4,$0ec,$080	; palette 00 $0c
	dc.w	$080,$0c4,$0ec	; palette 00 $0d

clzone0c_2:
	dc.w	$c06,$c0a,$c2e	; palette 10 $02
	dc.w	$c0a,$c2e,$c06	; palette 10 $03
	dc.w	$c2e,$c06,$c0a	; palette 10 $04

clzone0c_3:
; palette 10 $09 $0a $0b
	dc.w	$08e,$0ae,$0ec,$eee,$0ea,$0e4,$6c0,$cc4,$e80
	dc.w	$e40,$e04,$c08,$c2e,$80e,$40e,$00e,$04e,$06e
	dc.w	$08e,$0ae

clzone0c_4:
	dc.w	$06e,$0ae,$0ee	; palette 20 $02
	dc.w	$0ae,$0ee,$06e	; palette 20 $03
	dc.w	$0ee,$06e,$0ae	; palette 20 $04

clzone0c_5:
; palette 20 $0e
	dc.w	$a0e,$c0c,$ea0,$0ae,$0ea,$ae0,$0ea,$0ae,$ea0,$c0c

clzone0c_6:
; palette 20 $0f
	dc.w	$00e,$00c,$00a,$008,$006,$008,$00a,$00c


	ifne	0
clzone0c_1:
;zone0c color changes
	dc.w	$000,$088,$0ee	; palette 00 $0d
	dc.w	$088,$eee,$0cc	; palette 10 $09
	dc.w	$0cc,$088,$eee	; palette 10 $0a
	dc.w	$eee,$0cc,$088	; palette 10 $0b
	dc.w	$e00,$800,$000	; palette 10 $0e
	dc.w	$00e,$008,$000	; palette 10 $0f

	dc.w	$0e0,$082,$000	; palette 00 $0d
	dc.w	$0ee,$088,$000	; palette 10 $0d

clzone0c_2:
	dc.w	$0e0,$0a0,$060,$000,$000,$000,$000,$000
	dc.w	$060,$0a0				; palette 10 $0d

clzone0c_3:
	dc.w	$eee,$ec0,$860,$000,$680,$ce0,$eee,$ce0
	dc.w	$680,$000,$860,$ec0			; palette 00 $0e
	dc.w	$eee,$c6e,$82a,$000,$068,$0cc,$eee,$0cc
	dc.w	$068,$000,$82a,$c6e			; palette 00 $0f

clzone0c_4
	dc.w	$840,$060,$ca0,$0c0,$840,$ec8,$ca0,$c80	; palette 00 $01
	dc.w	$480,$ec8,$a4c,$c80,$408,$80a,$a4c,$c6e
	dc.w	$044,$80a,$088,$c6e,$044,$066,$088,$0cc
	dc.w	$040,$066,$080,$0cc,$040,$060,$080,$0c0
	;
	dc.w	$c80,$040,$ec8,$080,$c80,$840,$ec8,$ca0	; palette 00 $02
	dc.w	$c6e,$840,$80a,$ca0,$c6e,$408,$80a,$a4c
	dc.w	$0cc,$408,$066,$a4c,$0cc,$044,$066,$088
	dc.w	$0c0,$044,$060,$080,$0c0,$040,$060,$080
	;
	dc.w	$ca0,$0c0,$840,$060,$ca0,$c80,$840,$ec8	; palette 00 $03
	dc.w	$a4c,$c80,$408,$ec8,$a4c,$c6e,$408,$80a
	dc.w	$088,$c6e,$044,$80a,$088,$0cc,$044,$066
	dc.w	$080,$0cc,$040,$066,$080,$0c0,$040,$060
	;
	dc.w	$ec8,$080,$c80,$640,$ec8,$ca0,$c80,$840	; palette 00 $04
	dc.w	$80a,$ca0,$c6e,$840,$80a,$a4c,$c6e,$408
	dc.w	$066,$a4c,$0cc,$408,$066,$088,$0cc,$044
	dc.w	$060,$088,$0c0,$044,$060,$080,$0c0,$040

clzone0c_5:
	dc.w	$eee,$c6e,$82a,$000,$068,$0cc,$eee,$0cc
	dc.w	$068,$000,$82a,$c6e			; palette 00 $0e
	dc.w	$eee,$0ee,$088,$000,$086,$0ec,$eee,$0ec
	dc.w	$086,$000,$088,$0ee			; palette 00 $0f
	endc

clzone0d_1:
;zone0d color changes
	dc.w	$e40,$c00,$c00
	dc.w	$e60,$c20,$c00
	dc.w	$e40,$e40,$c00
	dc.w	$c20,$e60,$c20
	dc.w	$c00,$e40,$c40
	dc.w	$c00,$c20,$e40
	dc.w	$c00,$c00,$e60
	dc.w	$c20,$c00,$e40
	dc.w	$e20,$c00,$c20

clzone0d_2:
;zone0d color change
	dc.w	$0e0,$0c2,$0a4,$086,$068,$04a,$02c,$00e
	dc.w	$20c,$40a,$608,$806,$a04,$c02,$e00,$c20

	dc.w	$a40,$860,$680,$4a0,$2c0

clzone0d_3:
;zone0d color change
	dc.w	$00e,$00c,$00a,$008,$006,$004,$002,$004
	dc.w	$006,$008,$00a,$00c,$00e,$02e,$04e,$02e

clzone10_1:
;zone10 color change
	dc.w	$4ee,$2ae,$06e,$02c
	dc.w	$eee,$4ee,$2ae,$06e
	dc.w	$4ee,$2ae,$06e,$02c
	dc.w	$2ae,$06e,$02c,$028
clzone10_2:
;zone10 color change
	dc.w	$000,$444,$444,$444
	dc.w	$444,$000,$444,$444
	dc.w	$444,$444,$000,$444
	dc.w	$444,$444,$444,$000
clzone10_3:
;zone10 color change
	dc.w	$0e0,$0a0,$060,$020,$000,$200,$600,$a20
	dc.w	$e60,$a20,$600,$200,$000,$002,$006,$00a
	dc.w	$00e,$04e,$00e,$00a,$006,$002,$000,$022
	dc.w	$066,$0aa,$0ee,$0aa,$066,$022,$000,$020
	dc.w	$060,$0a0
clzone10_4:
;zone10 color change
	dc.w	$ec0,$000,$e0e,$000,$0ee,$000,$0e0,$000
	dc.w	$08e,$000,$eee,$000

clchgsupersonic:
;super sonic color change
	move.b	clchgflagss,d0
	beq.s	.end
	bmi.w	.jump2
	subq.b	#1,d0
	bne.s	.jump1
	;
	subq.b	#1,clchgtimss		; color change timer
	bpl.s	.end
	move.b	#4-1,clchgtimss		; color change timer
	;
	lea	clsupersonic,a0
	move.w	clchgcntss,d0		; color change counter
	addq.w	#8,clchgcntss		; color change counter
	cmpi.w	#6*8,clchgcntss
	bcs.s	.jump
	move.b	#-1,clchgflagss
	move.b	#$00,playerwk+playerflag
.jump:
	lea	colorwk+$02*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
.end:
	rts
.jump1:
	subq.b	#1,clchgtimss		; color change timer
	bpl.s	.end
	move.b	#4-1,clchgtimss		; color change timer
	;
	lea	clsupersonic,a0
	move.w	clchgcntss,d0		; color change counter
	subq.w	#8,clchgcntss		; color change counter
	bcc.s	.jump11
	move.b	#0,clchgcntss
	move.b	#0,clchgflagss
.jump11:
	lea	colorwk+$02*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
	lea	clsupersonicwd,a0
	cmpi.b	#$0d,stageno
	beq.s	.jump12
	cmpi.b	#$0f,stageno
	bne.s	.end
	lea	clsupersonicwf,a0
.jump12:
	lea	colorwk3+$02*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)
	rts
.jump2:
	subq.b	#1,clchgtimss		; color change timer
	bpl.s	.end
	move.b	#8-1,clchgtimss		; color change timer
	;
	lea	clsupersonic,a0
	move.w	clchgcntss,d0		; color change counter
	addq.w	#8,clchgcntss		; color change counter
	cmpi.w	#15*8,clchgcntss
	bcs.s	.jump3
	move.w	#6*8,clchgcntss
.jump3:
	lea	colorwk+$02*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)

	lea	clsupersonicwd,a0
	cmpi.b	#$0d,stageno
	beq.s	.jump4
	cmpi.b	#$0f,stageno
	bne.w	.end
	lea	clsupersonicwf,a0
.jump4:
	lea	colorwk3+$02*2,a1
	move.l	0(a0,d0.w),(a1)+
	move.l	4(a0,d0.w),(a1)

	rts
clsupersonic:
	dc.w	$a22,$c42,$e44,$e66	;00:
	dc.w	$844,$a64,$e66,$e88	;01:
	dc.w	$666,$a86,$e88,$eaa	;02:
	dc.w	$488,$aa8,$eaa,$ecc	;03:
	dc.w	$4aa,$aca,$ecc,$eee	;04:
	dc.w	$4cc,$aec,$eee,$eee	;05:

	dc.w	$4ee,$aee,$eee,$eee	;06:
	dc.w	$6ee,$eee,$eee,$eee	;07:
	dc.w	$8ee,$eee,$eee,$eee	;08:
	dc.w	$6ee,$cee,$eee,$eee	;09:
	dc.w	$4ee,$aee,$eee,$eee	;10:
	dc.w	$2ee,$8ee,$cee,$eee	;11:
	dc.w	$0ee,$6ee,$aee,$eee	;12:
	dc.w	$0ee,$4ee,$8ee,$cee	;13:
	dc.w	$0ee,$6ee,$aee,$eee	;14:
	dc.w	$0ee,$8ee,$cee,$eee	;15:

	ifne	0
clsupersonicw8:
*water08  
        dc.w    $a20,$a40,$c60,$e80     ;00:
        dc.w    $c42,$c62,$e82,$ea2     ;01:
        dc.w    $e64,$e84,$ea4,$ec4     ;02:
        dc.w    $e86,$ea6,$ec6,$ec6     ;03:
	dc.w	$e86,$ec8,$ec8,$ec8	;04:
	dc.w	$e86,$eca,$eca,$eca	;05:
 	dc.w 	$e86,$eca,$eca,$eca	;06:
	dc.w	$e86,$eca,$eca,$eca	;07:
	endc

clsupersonicwd:
*water0d  
        dc.w    $e08,$e28,$e2a,$e4c     ;00:
        dc.w    $c2a,$e4a,$e4c,$e6e     ;01:
        dc.w    $a4c,$e6c,$e6e,$e8e     ;02:
        dc.w    $a6e,$e8e,$e8e,$e8e     ;03:
	dc.w	$a6e,$e8e,$e8e,$e8e	;04:
	dc.w	$a6e,$e8e,$e8e,$e8e	;05:

 	dc.w 	$a6e,$e8e,$e8e,$e8e	;06:
	dc.w	$a6e,$e8e,$e8e,$e8e	;07:
	dc.w	$c8e,$eae,$eae,$eae	;08:
	dc.w	$c8e,$eae,$eae,$eae	;09:
	dc.w	$eae,$eae,$eae,$eae	;10:
	dc.w	$eae,$eae,$eae,$eae	;11:
	dc.w	$eae,$eae,$eae,$eae	;12:
	dc.w	$eae,$eae,$eae,$eae	;13:
	dc.w	$eae,$eae,$eae,$eae	;14:
	dc.w	$eae,$eae,$eae,$eae	;15:

clsupersonicwf:
*water0f  
        dc.w    $a24,$c44,$e46,$e68     ;00:
        dc.w    $c46,$e66,$e68,$e8a     ;01:
        dc.w    $e68,$e88,$e8a,$eac     ;02:
        dc.w    $e68,$e88,$e8a,$eac     ;03:
        dc.w    $e88,$eaa,$eac,$ecc     ;04:
        dc.w    $e88,$eaa,$eac,$ecc     ;05:

	dc.w	$ea8,$ecc,$ecc,$ecc	;06:
	dc.w	$ea8,$ecc,$ecc,$ecc	;07:
	dc.w	$ea8,$ecc,$ecc,$ecc	;08:
	dc.w	$eca,$ecc,$ecc,$ecc	;09:
 	dc.w 	$ecc,$ecc,$ecc,$ecc	;10:
	dc.w	$ecc,$ecc,$ecc,$ecc	;11:
	dc.w	$ecc,$ecc,$ecc,$ecc	;12:
 	dc.w 	$ecc,$ecc,$ecc,$ecc	;13:
	dc.w	$eca,$ecc,$ecc,$ecc	;14:
	dc.w	$ea8,$ecc,$ecc,$ecc	;15:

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
.loop:
	move.w	d1,(a0)+
	dbra	d0,.loop
	;
	move.w	#7*3-1+1,d4			; counter
.loop1:
	move.b	#fadeint_fl,int_flg
	bsr.w	sync
	bsr.s	fadein1
	bsr.w	divdevcnt
	dbra	d4,.loop1
	rts
fadein1:
	moveq	#0,d0
	lea	colorwk,a0
	lea	colorwk2,a1
	move.b	startcolor,d0
	adda.w	d0,a0
	adda.w	d0,a1
	move.b	colorcnt,d0
.loop2:
	bsr.s	fadein2
	dbra	d0,.loop2
	tst.b	watermode
	beq.s	.end
	moveq	#0,d0
	lea	colorwk3,a0
	lea	colorwk4,a1
	move.b	startcolor,d0
	adda.w	d0,a0
	adda.w	d0,a1
	move.b	colorcnt,d0
.loop3:
	bsr.s	fadein2
	dbra	d0,.loop3
.end:
	rts
fadein2:
	move.w	(a1)+,d2
	move.w	(a0),d3
	cmp.w	d2,d3
	beq.s	.end
	move.w	d3,d1
	addi.w	#$200,d1
	cmp.w	d2,d1
	bhi.s	.jump2
	move.w	d1,(a0)+
	rts
.jump2:
	move.w	d3,d1
	addi.w	#$020,d1
	cmp.w	d2,d1
	bhi.s	.jump3
	move.w	d1,(a0)+
	rts
.jump3:
	addq.w	#2,(a0)+
	rts
.end:
	addq.w	#2,a0
	rts
;-------------------------------------------------------
;	fade out color change
;-------------------------------------------------------
fadeout:
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
fadeout0:
	move.w	#7*3-1+1,d4			; counter
.loop1:
	move.b	#fadeint_fl,int_flg
	bsr.w	sync
	bsr.s	fadeout1
	bsr.w	divdevcnt
	dbra	d4,.loop1
	rts
fadeout1:
	moveq	#0,d0
	lea	colorwk,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.b	colorcnt,d0
.loop2:
	bsr.s	fadeout2
	dbra	d0,.loop2
*	tst.b	watermode
*	beq.s	.end
	moveq	#0,d0
	lea	colorwk3,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.b	colorcnt,d0
.loop3:
	bsr.s	fadeout2
	dbra	d0,.loop3
.end:
	rts
fadeout2:
	move.w	(a0),d2
	beq.s	.end
	move.w	d2,d1
	andi.w	#$00e,d1
	beq.s	.jump2
	subq.w	#$002,(a0)+
	rts
.jump2:
	move.w	d2,d1
	andi.w	#$0e0,d1
	beq.s	.jump3
	subi.w	#$020,(a0)+
	rts
.jump3:
	move.w	d2,d1
	andi.w	#$e00,d1
	beq.s	.end
	subi.w	#$200,(a0)+
	rts
.end:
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
.loop:
	move.w	d1,(a0)+
	dbra	d0,.loop
	;
	move.w	#7*3-1+1,d4			; counter
.loop1:
	move.b	#fadeint_fl,int_flg
	bsr.w	sync
	bsr.s	flashin1
	bsr.w	divdevcnt
	dbra	d4,.loop1
	rts
flashin1:
	moveq	#0,d0
	lea	colorwk,a0
	lea	colorwk2,a1
	move.b	startcolor,d0
	adda.w	d0,a0
	adda.w	d0,a1
	move.b	colorcnt,d0
.loop2:
	bsr.s	flashin2
	dbra	d0,.loop2
	tst.b	watermode
	beq.s	.end
	moveq	#0,d0
	lea	colorwk3,a0
	lea	colorwk4,a1
	move.b	startcolor,d0
	adda.w	d0,a0
	adda.w	d0,a1
	move.b	colorcnt,d0
.loop3:
	bsr.s	flashin2
	dbra	d0,.loop3
.end:
	rts
flashin2:
	move.w	(a1)+,d2
	move.w	(a0),d3
	cmp.w	d2,d3
	beq.s	.end
	move.w	d3,d1
	subi.w	#$200,d1
	bcs.s	.jump2
	cmp.w	d2,d1
	bcs.s	.jump2
	move.w	d1,(a0)+
	rts
.jump2:
	move.w	d3,d1
	subi.w	#$020,d1
	bcs.s	.jump3
	cmp.w	d2,d1
	bcs.s	.jump3
	move.w	d1,(a0)+
	rts
.jump3:
	subq.w	#2,(a0)+
	rts
.end:
	addq.w	#2,a0
	rts
;-------------------------------------------------------
;	flash out color change
;-------------------------------------------------------
flashout:
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
flashout0:
	move.w	#7*3-1+1,d4			; counter
.loop1:
	move.b	#fadeint_fl,int_flg
	bsr.w	sync
	bsr.s	flashout1
	bsr.w	divdevcnt
	dbra	d4,.loop1
	rts
flashout1:
	moveq	#0,d0
	lea	colorwk,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.b	colorcnt,d0
.loop2:
	bsr.s	flashout2
	dbra	d0,.loop2
*	tst.b	watermode
*	beq.s	.end
	moveq	#0,d0
	lea	colorwk3,a0
	move.b	startcolor,d0
	adda.w	d0,a0
	move.b	colorcnt,d0
.loop3:
	bsr.s	flashout2
	dbra	d0,.loop3
.end:
	rts
flashout2:
	move.w	(a0),d2
	cmpi.w	#$eee,d2
	beq.s	.end
	move.w	d2,d1
	andi.w	#$00e,d1
	cmpi.w	#$00e,d1
	beq.s	.jump2
	addq.w	#$002,(a0)+
	rts
.jump2:
	move.w	d2,d1
	andi.w	#$0e0,d1
	cmpi.w	#$0e0,d1
	beq.s	.jump3
	addi.w	#$020,(a0)+
	rts
.jump3:
	move.w	d2,d1
	andi.w	#$e00,d1
	cmpi.w	#$e00,d1
	beq.s	.end
	addi.w	#$200,(a0)+
	rts
.end:
	addq.w	#2,a0
	rts

;-------------------------------------------------------
;	logo color change
;-------------------------------------------------------
;	move.w	#-10,clchgcnt		; color change counter
lclchg:
	tst.b	clchgtim+1		; color change timer
	bne.s	lclchg2
	lea	colorwk+$10*2,a1
	lea	cllogo,a0
	moveq	#6-1,d1
	move.w	clchgcnt,d0		; color change counter
.jump:
	bpl.s	.jump2
	addq.w	#2,a0
	subq.w	#1,d1
	addq.w	#2,d0
	bra.s	.jump
.jump2:
.loop2:
	move.w	d0,d2
	andi.w	#$1e,d2
	bne.s	.jump3
	addq.w	#2,d0
.jump3:
	cmpi.w	#$30*2,d0
	bcc.s	.jump4
	move.w	(a0)+,(a1,d0.w)
.jump4:
	addq.w	#2,d0
	dbra	d1,.loop2
	move.w	clchgcnt,d0		; color change counter
	addq.w	#2,d0
	move.w	d0,d2
	andi.w	#$1e,d2
	bne.s	.jump5
	addq.w	#2,d0
.jump5:
	cmpi.w	#$32*2,d0
	blt.s	.jump6
	move.w	#$401,clchgtim		; color change timer
	moveq	#-12,d0
.jump6:
	move.w	d0,clchgcnt		; color change counter
.end:
	moveq	#1,d0
	rts
lclchg2:
	subq.b	#1,clchgtim		; color change timer
	bpl.s	.end
	move.b	#05-1,clchgtim		; color change timer
	;
	move.w	clchgcnt,d0		; color change counter
	addi.w	#12,d0
	cmpi.w	#4*12,d0
	bcs.s	.jump
	moveq	#0,d0
	rts
.jump:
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
.loop:
	move.w	d0,d2
	andi.w	#$1e,d2
	bne.s	.jump3
	addq.w	#2,d0
.jump3:
	move.w	(a0),(a1,d0.w)
	addq.w	#2,d0
	dbra	d1,.loop
.end:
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

cdat	macro
	dc.l	(\1)
	dc.w	(\2)&$ffff,(\3)-1
	endm

colorset:
	lea	colortbl,a1
	lsl.w	#3,d0
	adda.w	d0,a1
	movea.l	(a1)+,a2
	movea.w	(a1)+,a3
	adda.w	#$80,a3
	move.w	(a1)+,d7
.loop:
	move.l	(a2)+,(a3)+
	dbra	d7,.loop
	rts
colorset2:
	lea	colortbl,a1
	lsl.w	#3,d0
	adda.w	d0,a1
	movea.l	(a1)+,a2
	movea.w	(a1)+,a3
	move.w	(a1)+,d7
.loop:
	move.l	(a2)+,(a3)+
	dbra	d7,.loop
	rts
colorset3:
	lea	colortbl,a1
	lsl.w	#3,d0
	adda.w	d0,a1
	movea.l	(a1)+,a2
	movea.w	(a1)+,a3
	suba.l	#$a80,a3
	move.w	(a1)+,d7
.loop:
	move.l	(a2)+,(a3)+
	dbra	d7,.loop
	rts
colorset4:
	lea	colortbl,a1
	lsl.w	#3,d0
	adda.w	d0,a1
	movea.l	(a1)+,a2
	movea.w	(a1)+,a3
	suba.l	#$b00,a3
	move.w	(a1)+,d7
.loop:
	move.l	(a2)+,(a3)+
	dbra	d7,.loop
	rts

colortbl:
	cdat	logocolor,colorwk+00*2,64/2	; 0 logo color
	cdat	advacolor,colorwk+16*2,16/2	; 1 adva color
	cdat	advacolor2,colorwk+00*2,64/2	; 2 adva color 2
	cdat	gamecolor,colorwk+00*2,32/2	; 3 game color
	cdat	zone00color,colorwk+16*2,48/2	; 4 zone 00 color
	cdat	zone01color,colorwk+16*2,48/2	; 5 zone 01 color
	cdat	zone02color,colorwk+16*2,48/2	; 6 zone 02 color
	cdat	zone03color,colorwk+16*2,48/2	; 7 zone 03 color
	cdat	zone04color,colorwk+16*2,48/2	; 8 zone 04 color
	cdat	zone05color,colorwk+16*2,48/2	; 9 zone 05 color
	cdat	zone06color,colorwk+16*2,48/2	;10 zone 06 color
	cdat	zone07color,colorwk+16*2,48/2	;11 zone 07 color
	cdat	zone08color,colorwk+16*2,48/2	;12 zone 08 color
	cdat	zone09color,colorwk+16*2,48/2	;13 zone 09 color
	cdat	zone0acolor,colorwk+16*2,48/2	;14 zone 0a color
	cdat	zone0bcolor,colorwk+16*2,48/2	;15 zone 0b color
	cdat	zone0ccolor,colorwk+16*2,48/2	;16 zone 0c color
	cdat	zone0dcolor,colorwk+16*2,48/2	;17 zone 0d color
	cdat	zone0ecolor,colorwk+16*2,48/2	;18 zone 0e color
	cdat	zone0fcolor,colorwk+16*2,48/2	;19 zone 0f color
	cdat	zone10color,colorwk+16*2,48/2	;20 zone 10 color
	cdat	water08color,colorwk+00*2,64/2	;21 water 08 color
	cdat	water0dcolor,colorwk+00*2,64/2	;22 water 0d color
	cdat	water0fcolor,colorwk+00*2,64/2	;23 water 0f color
	cdat	specolornorm,colorwk+00*2,48/2	;24 special color 1st 3 palettes
	cdat	boss0bcolor,colorwk+16*2,16/2	;25 boss 0b color
	cdat	boss0ccolor,colorwk+16*2,16/2	;26 boss 0c color
	cdat	specolorb0,colorwk+48*2,16/2	;27 special color stage0 foreground
	cdat	specolorb1,colorwk+48*2,16/2	;28 special color stage1 foreground
	cdat	specolorb2,colorwk+48*2,16/2	;29 special color stage2 foreground
	cdat	specolorb3,colorwk+48*2,16/2	;30 special color stage3 foreground
	cdat	specolorb4,colorwk+48*2,16/2	;31 special color stage4 foreground
	cdat	specolorb5,colorwk+48*2,16/2	;32 special color stage5 foreground
	cdat	specolorb6,colorwk+48*2,16/2	;33 special color stage6 foreground
	cdat	specolorb7,colorwk+48*2,16/2	;34 special color stage7 foreground
	cdat	specolorb8,colorwk+48*2,16/2	;35 special color stage8 foreground
	cdat	specolorb9,colorwk+48*2,16/2	;36 special color stage9 foreground
	cdat	boss0acolor,colorwk+16*2,16/2	;37 boss 0c color
	cdat	resultcolor,colorwk+00*2,64/2	;38 result color
	cdat	sp_end_color,colorwk+00*2,64/2	;39 special stage result  hamano

*** yama ************************************************************************
logocolor:
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee

	dc.w	$0eee,$0eec,$0ec8,$0ea6,$0e84,$0e62,$0e60,$0e60
	dc.w	$0eee,$0eec,$0ec8,$0ea6,$0e84,$0e62,$0e60,$0e60

	dc.w	$0000,$0000,$0a22,$0c42,$0e44,$0e66,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$00ae,$008e

	dc.w	$0000,$0000,$0060,$0080,$00a0,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$048e,$00ee,$0088,$06ae,$0000

	ifne	0
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	dc.w	$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee,$0eee
	endc
*********************************************************************************

advacolor:
	dc.w	$0e20,$0000,$0222,$0a66,$0ea8,$0eca,$0eee,$00ae
	dc.w	$008e,$006c,$08ce,$0eec,$004a,$0006,$0000,$0000

*	dc.w	$0c00,$0002,$0800,$0026,$0048,$006c,$008e,$00ae
*	dc.w	$04a0,$0040,$0060,$0080,$00a0,$06a4,$0000,$0000
*	dc.w	$0c8c,$0800,$0000,$0a66,$0ea8,$0eca,$0eee,$00ae
*	dc.w	$008e,$006c,$08ce,$0eec,$004a,$0006,$0000,$0000
*	dc.w	$0c00,$0c00,$0e22,$0e44,$0e66,$0e88,$0eee,$0aaa
*	dc.w	$0888,$0666,$0024,$0248,$08ae,$068c,$0000,$0eca
*	dc.w	$0c00,$0600,$0c00,$0e44,$0e66,$0e88,$0eee,$00ae
*	dc.w	$006a,$0026,$00ee,$0eaa,$000c,$0006,$0002,$0000

advacolor2:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0eee
	dc.w	$0c00,$0024,$0246,$0468,$068a,$08ac,$0ace,$08ac
	dc.w	$068a,$0468,$0ace,$0ace,$0246,$0024,$0000,$0000
	dc.w	$0c00,$0024,$0246,$0468,$068a,$08ac,$0ace,$08ac
	dc.w	$068a,$0468,$0024,$0246,$08ac,$068a,$0000,$00ee
	dc.w	$0c00,$0024,$0246,$0468,$068a,$08ac,$0ace,$08ac
	dc.w	$068a,$0468,$0ace,$0ace,$0468,$0246,$0002,$0000

gamecolor:
	dc.w	$0000,$0000,$0a22,$0c42,$0e44,$0e66,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$00ae,$008e
	dc.w	$0c20,$0000,$0e62,$0a86,$0e86,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0e86,$00ee,$0088,$0ea8,$0eca
*	dc.w	$0c00,$0c00,$0e22,$0e44,$0e66,$0e88,$0eee,$0aaa
*	dc.w	$0888,$0666,$0024,$0248,$08ae,$068c,$0000,$0eca
*	dc.w	$0c00,$0600,$0c00,$0e44,$0e66,$0e88,$0eee,$00ae
*	dc.w	$006a,$0026,$00ee,$0eaa,$000c,$0006,$0002,$0000

zone01color:	;zone 01 color
zone03color:	;zone 03 color
zone09color:	;zone 09 color

zone00color:	;zone 00 color
	dc.w	$0c20,$0000,$0e62,$0a86,$0e86,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0e86,$00ee,$0088,$0ea8,$0eca
	dc.w	$0c20,$0002,$0800,$0026,$0048,$006c,$008e,$00ae
	dc.w	$04a0,$0040,$0060,$0080,$00a0,$06a4,$00c6,$00e8
	dc.w	$0c20,$0800,$0000,$0e86,$0eca,$020a,$0eee,$0e6e
	dc.w	$0c4c,$0a2a,$0eec,$0080,$064e,$042c,$00a0,$00e8

zone02color:	;zone 02 color
	dc.w	$0002,$0000,$0e64,$0a68,$0e86,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0000,$00ee,$0088,$0ea8,$0eca
	dc.w	$0e88,$0204,$0026,$0248,$046a,$048c,$06ce,$0002
	dc.w	$0000,$0220,$0040,$0060,$0080,$02a0,$06e0,$0a0c
	dc.w	$0e88,$0222,$0424,$0248,$046a,$048c,$06ce,$0402
	dc.w	$0200,$0646,$0060,$0040,$0000,$0220,$0240,$0460

zone04color:	;zone 04 color
zone05color:	;zone 05 color
	dc.w	$0000,$0000,$0262,$02a2,$08e4,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0222,$00ee,$0088,$000e,$0000
	dc.w	$0000,$0866,$0ecc,$0422,$0048,$0008,$0ace,$0004
	dc.w	$0008,$0862,$0642,$0420,$0006,$006e,$000e,$00a0
	dc.w	$0000,$0000,$0ce2,$08c0,$0480,$0260,$0eee,$04ac
	dc.w	$006a,$0026,$0048,$0004,$0040,$0020,$004e,$000e

zone06color:	;zone 06 color
	dc.w	$0000,$0000,$0060,$0080,$00a0,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0008,$00ee,$0088,$000e,$0000
	dc.w	$0e44,$0000,$0e64,$0e86,$0ea8,$0eca,$0eee,$04ee
	dc.w	$02ae,$006e,$002c,$0444,$0888,$0aaa,$00e0,$0ec0
	dc.w	$0e44,$0000,$0244,$0268,$048a,$04ac,$0eee,$0caa
	dc.w	$0a88,$0866,$0022,$0002,$0026,$002a,$004e,$000c

zone07color:	;zone 07 color
	dc.w	$0e42,$0000,$0200,$000e,$006e,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0e86,$00ee,$0088,$00ae,$00ee
	dc.w	$0e42,$0200,$0e86,$0640,$0860,$0a82,$0ca4,$0ec6
	dc.w	$0024,$0040,$0062,$0082,$00a4,$006c,$00c4,$00e8
	dc.w	$0e42,$0004,$0e64,$0e86,$0ea8,$0028,$0eec,$0e6e
	dc.w	$0c4c,$0a2a,$0eca,$0080,$026e,$004c,$00a4,$00e8

zone08color:	;zone 08 color
	dc.w	$0800,$0000,$0242,$0464,$0686,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$08ea,$046a,$00ee,$0088,$0044,$000e

	dc.w	$0200,$0402,$0604,$0806,$0808,$0602,$0620,$0202
	dc.w	$0640,$0026,$0068,$028a,$06ce,$0024,$0046,$04ac
	dc.w	$0200,$0020,$0040,$0060,$0080,$00c0,$04e6,$0eee
	dc.w	$0602,$0e44,$0e82,$0ea8,$0eee,$0024,$0046,$04ac

water08color:	;zone 08 water color
	dc.w	$0000,$0402,$0a20,$0a40,$0c60,$0e80,$0eca,$0ca8	;player
	dc.w	$0a84,$0860,$0aa8,$0884,$0428,$0424,$08aa,$088a
	dc.w	$0000,$0202,$0242,$0464,$0686,$0442,$0eaa,$0d88
	dc.w	$0d66,$0a22,$0666,$046a,$06ca,$0484,$0eee,$000e

	dc.w	$0400,$0a20,$0c22,$0e26,$0e28,$0a22,$0a40,$0c22
	dc.w	$0a60,$0e28,$0e4a,$0e6a,$0caa,$0e24,$0e26,$0e8a
	dc.w	$0400,$0440,$0660,$0880,$08a0,$08c0,$0ae4,$0eea
	dc.w	$0a60,$0e84,$0ea6,$0ec6,$0ee6,$0e6a,$0e8a,$0caa

zone0acolor:	;zone 0a color
	dc.w	$006e,$0000,$040a,$082e,$0c8e,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$048e,$00ee,$0088,$06ae,$08ce
	dc.w	$006e,$0200,$0402,$0602,$0804,$0824,$0846,$0a68
	dc.w	$0c8a,$0eee,$0400,$0602,$0804,$0806,$0400,$00ee
	dc.w	$006e,$0202,$0024,$0026,$0046,$0068,$028a,$04ac
	dc.w	$06ce,$0cee,$0020,$0040,$0060,$00a0,$06e6,$0e0e

zone0bcolor:	;zone 0b color
*	dc.w	$0002,$0000,$006c,$008e,$00ce,$0044,$0eee,$0aaa
*	dc.w	$0888,$0444,$0666,$0006,$00ee,$0088,$002e,$002a
	dc.w	$0002,$0000,$0a22,$0c42,$0e64,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$000e,$00ee,$0088,$0ea8,$0eca
	dc.w	$0000,$0020,$006c,$004a,$0026,$0200,$0ce6,$06c4
	dc.w	$0482,$0a60,$0060,$06ee,$04ce,$00aa,$0c8e,$0a6c
	dc.w	$0000,$008e,$006c,$004a,$0026,$0402,$00c0,$0060
	dc.w	$0200,$0604,$0826,$0a48,$0ee0,$0a60,$0000,$00ee

zone0ccolor:	;zone 0c stage 0 color
	dc.w	$0000,$0000,$000a,$002e,$006c,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0006,$00ee,$0088,$0ea8,$0c22
	dc.w	$0000,$0000,$0e20,$0e62,$0ec8,$000e,$006e,$00ee
	dc.w	$0a20,$000e,$0eee,$00ec,$00c4,$0080,$026e,$0008
	dc.w	$0000,$0000,$0c06,$0c0a,$0c2e,$0068,$008a,$04ac
	dc.w	$02ce,$00ec,$00ae,$006e,$0eee,$0022,$0a20,$000e

zone0dcolor:	;zone 0d color
	dc.w	$0002,$0000,$0008,$002c,$006e,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0000,$00ee,$0088,$0ea8,$0000
	dc.w	$0002,$0000,$0006,$0044,$0086,$00aa,$00cc,$00ce
	dc.w	$008e,$004e,$002c,$002a,$0008,$0004,$0eee,$000e
	dc.w	$0002,$0000,$0222,$0444,$0888,$0aaa,$0eee,$0e40
	dc.w	$0c00,$0800,$00ce,$028e,$0e40,$0c00,$0c00,$00e0

water0dcolor:	;zone 0d water color
	dc.w	$0802,$0802,$0e08,$0e28,$0e2a,$0e4c,$0e8e,$0e4e
	dc.w	$0e2e,$0e0a,$0e8e,$0c4e,$080e,$080e,$088e,$086e
	dc.w	$0802,$0802,$0e2c,$0e2c,$0e4e,$0a0a,$0e8e,$0e4e
	dc.w	$0e2e,$0e0a,$0e0c,$0c08,$0a8e,$0a2e,$0a06,$0a06
	dc.w	$0802,$0802,$0804,$0802,$0804,$0808,$082a,$082c
	dc.w	$080c,$080c,$082a,$0828,$0806,$0804,$0c4c,$080c
	dc.w	$0802,$0802,$0c08,$0e0a,$0e2e,$0e4e,$0e8e,$0e4e
	dc.w	$0e0c,$0c08,$0a6e,$0a2e,$0e4e,$0e4e,$0e4e,$0a86

zone0ecolor:	;zone 0e color
	dc.w	$0aee,$0000,$0026,$004e,$006e,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$002a,$00ee,$0088,$002e,$0000
	dc.w	$0000,$0000,$0002,$0024,$0046,$0068,$008a,$00ce
	dc.w	$0eca,$0ea6,$0e80,$0e64,$0e40,$0c00,$0eee,$000e
	dc.w	$0000,$0000,$0642,$0864,$0a86,$0ca8,$0eca,$0e40
	dc.w	$0c00,$0800,$00ce,$028e,$0e40,$0c00,$0c00,$00e0

zone0fcolor:	;zone 0f color
	dc.w	$0020,$0000,$0a22,$0e42,$0e86,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0006,$00ee,$0088,$002e,$002a
	dc.w	$0020,$0022,$0a86,$0e86,$0ea8,$0eca,$06ee,$06cc
	dc.w	$02aa,$0044,$0066,$00e8,$00c4,$0080,$0040,$0000
	dc.w	$0020,$0002,$06e2,$02c0,$000e,$0008,$02ae,$008c
	dc.w	$006a,$0024,$0048,$00e8,$00c4,$0080,$0040,$0800

water0fcolor:	;zone 0f water color
	dc.w	$0020,$0000,$0a24,$0c44,$0e46,$0e68,$0ecc,$0ca8	;player
	dc.w	$0a86,$0642,$0cae,$086a,$060e,$0408,$068c,$046a
	dc.w	$0020,$0200,$0e22,$0e42,$0e86,$0444,$0eee,$0eaa
	dc.w	$0c88,$0844,$0a66,$0806,$04ee,$0488,$082e,$0a2a
	dc.w	$0020,$0022,$0cc8,$0884,$0a84,$0ca6,$0ce8,$0ac8
	dc.w	$08a4,$0240,$0662,$04e8,$02c4,$0080,$0040,$0060
	dc.w	$0020,$0002,$06e8,$02c0,$060e,$0408,$086c,$064a
	dc.w	$0428,$0004,$0206,$04e8,$02c4,$0080,$0040,$0800

zone10color:	;zone 10 stage 1 color
	dc.w	$0000,$0000,$0060,$0080,$00a0,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$048e,$00ee,$0088,$06ae,$0000
	dc.w	$0e44,$0000,$0e64,$0e86,$0ea8,$0eca,$0eee,$04ee
	dc.w	$02ae,$006e,$002c,$0444,$0888,$0aaa,$00e0,$0ec0
	dc.w	$0e44,$0000,$0244,$0268,$048a,$04ac,$0eee,$0caa
	dc.w	$0a88,$0866,$0022,$0002,$0026,$002a,$004e,$000c

boss0bcolor:	;boss 0b color
	dc.w	$0002,$0000,$006c,$008e,$00ce,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0006,$00ee,$0088,$002e,$002a

boss0ccolor:	;boss 0c color
	dc.w	$0000,$0000,$006e,$00ae,$00ee,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0ec0,$00ee,$0088,$0a0e,$00e0

boss0acolor:	;boss 0a color
	dc.w	$006e,$0000,$0e80,$0ec0,$0eea,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$048e,$00ee,$0088,$06ae,$08ce

resultcolor:
	dc.w	$0c20,$0000,$0a22,$0c42,$0e44,$0e66,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$00ae,$008e
	dc.w	$0c20,$0000,$0e62,$0a86,$0e86,$0044,$0eee,$0aaa
	dc.w	$0888,$0444,$0666,$0e86,$00ee,$0088,$0ea8,$0eca
	dc.w	$0c20,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0c20,$0000,$0600,$0c20,$0a00,$0eee,$00ee,$0000
	dc.w	$0000,$0000,$0000,$0000,$0e60,$0800,$000e,$0008

;------------------------------------------------------------------------------
specolornorm:	;special stage color
	dc.w	$0000,$00ee,$00e8,$00e4,$00c0,$06a0,$04a0,$0640	;background
	dc.w	$0862,$0a84,$0ca6,$0c8a,$0cae,$06ee,$0eee,$0eee

	dc.w	$0400,$0000,$0600,$0a22,$0c42,$0e64,$0e86,$0ea8	;sonic.bomb,intro
	dc.w	$0eee,$0aaa,$0888,$0444,$000e,$0008,$08ae,$046a

	dc.w	$0400,$0000,$0026,$004a,$006c,$008e,$00ae,$00ce ;miles,enemy,score
	dc.w	$0eee,$0eca,$0ca8,$0864,$000e,$0008,$08ae,$046a ;rings,explosion

specolorb0:
	dc.w	$0000,$0ca0,$02ae,$0a80,$028c,$026a,$0860,$00ee ;foreground,intro
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee
	
specolorb1:	;special stage color
	dc.w	$0000,$080c,$008e,$060a,$006c,$004a,$0408,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

specolorb2:	;special stage color
	dc.w	$0000,$004c,$02ae,$002a,$028c,$026a,$0028,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

specolorb3:	;special stage color
	dc.w	$0000,$0acc,$02ae,$08aa,$028c,$026a,$0688,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

specolorb4:	;special stage color
	dc.w	$0000,$008e,$04e0,$006c,$02a0,$0080,$004a,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

specolorb5:	;special stage color
	dc.w	$0000,$00a6,$02ae,$0084,$028c,$026a,$0064,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

specolorb6:	;special stage color
	dc.w	$0000,$0888,$0caa,$0666,$0a88,$0866,$0444,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

specolorb7:	;special stage color
	dc.w	$0000,$0c08,$0e2e,$0a06,$0c2c,$0a2a,$0804,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

specolorb8:	;special stage color
	dc.w	$0000,$00ac,$02ae,$006a,$028c,$026a,$0048,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

specolorb9:	;special stage color
	dc.w	$0000,$08c0,$0ee2,$06a0,$0cc2,$0aa2,$0680,$00ee
	dc.w	$0888,$0444,$0eee,$00ee,$0088,$0044,$0004,$0eee

;------------------------------------------------------------------------------
sp_end_color:
	dc.w	$0eee,$0eee,$0000,$0000,$0000,$0000,$0e0e,$0e0e
	dc.w	$0e0e,$0000,$0000,$0000,$000e,$0008,$0000,$0000
	dc.w	$0eee,$04ee,$0000,$0000,$0000,$0000,$0eee,$0ccc
	dc.w	$0aaa,$0888,$0000,$0000,$0ec0,$0ea0,$0000,$0000
	dc.w	$0eee,$0eee,$0000,$0e80,$0ec0,$0ee8,$0eee,$00ea
	dc.w	$00c6,$0082,$0a6e,$000e,$000a,$0000,$0000,$0000
	dc.w	$0eee,$0eee,$0000,$0806,$0c08,$0e6e,$0eee,$0aee
	dc.w	$00ce,$008a,$0eae,$0e6e,$0e4e,$0000,$0000,$0000

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
