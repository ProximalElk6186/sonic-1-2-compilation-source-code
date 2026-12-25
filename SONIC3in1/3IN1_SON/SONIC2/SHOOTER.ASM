;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	shooter
	xref	frameoutchkn,speedset2,soundset,sinset,actionsub,patchg

shooter_mode	equ	$2c		;1:
shooter_mode2	equ	$36		;1:

moveflag	equ	$01		;1:
movetimer	equ	$02		;2:
movecnt		equ	$04		;2:
moveadr		equ	$06		;4:
movedirec	equ	$01		;1:

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
shooter:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	shooter_move_tbl(pc,d0.w),d1
	jsr	shooter_move_tbl(pc,d1.w)
	move.b	shooter_mode(a0),d0
	add.b	shooter_mode2(a0),d0
	beq.w	frameoutchkn_	;@@@	beq.w	frameoutchkn
	lea	shooterchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	actionsub	;@@@	bra.w	actionsub
shooter_move_tbl:
	dc.w	shooterinit-shooter_move_tbl
	dc.w	shootermove-shooter_move_tbl
shooterinit:
	addq.b	#word,r_no0(a0)
	move.l	#shooterpat,patbase(a0)
	move.w	#$656b,sproffset(a0)
*	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#5,sprpri(a0)
shootermove:
	lea	playerwk,a1
	lea	shooter_mode(a0),a4
	bsr.b	?sub
	lea	playerwk2,a1
	lea	shooter_mode2(a0),a4
?sub:
	moveq	#0,d0
	move.b	(a4),d0
	move.w	shootermove_tbl(pc,d0.w),d0
	jmp	shootermove_tbl(pc,d0.w)
shootermove_tbl:
	dc.w	shootermove1-shootermove_tbl
	dc.w	shootermove2-shootermove_tbl
	dc.w	shootermove3-shootermove_tbl
shootermove1:
	tst.w	editmode
	bne.w	?end

	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addq.w	#3,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	addi.w	#$10-1-5,d0
?jump:
	cmpi.w	#$10,d0
	bcc.b	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	addi.w	#$20,d1
	cmpi.w	#$40,d1
	bcc.b	?end
	tst.b	playerflag(a1)
	bne.b	?end
*	cmpi.b	#7,userflag(a0)
*	bne.b	?jump2
*	cmpi.w	#50,plring
*	bcs.b	?end
?jump2:
	addq.b	#word,(a4)
	move.b	#$81,playerflag(a1)
	move.b	#2,mstno(a1)
	move.w	#$800,mspeed(a1)
	move.w	#$000,xspeed(a1)
	move.w	#$000,yspeed(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	clr.b	movedirec(a4)
	move.w	#$be,d0
	jsr	soundset
*	move.b	#1,patno(a0)
	move.w	#$0100,mstno(a0)
?end:
	rts
shootermove2:
	move.b	movedirec(a4),d0
	addq.b	#2,movedirec(a4)
	jsr	sinset
	asr.w	#5,d0
	move.w	yposi(a0),d2
	sub.w	d0,d2
	move.w	d2,yposi(a1)
	cmpi.b	#$80,movedirec(a4)
	bne.b	?end

	bsr.w	shooterconnect
	addq.b	#word,(a4)
	move.w	#$bc,d0
	jsr	soundset
?end:
	rts
shootermove3:
	subq.b	#1,movetimer(a4)
	bpl.b	?jump3
?jump1:
	move.l	moveadr(a4),a2
	move.w	(a2)+,d4
	move.w	d4,xposi(a1)
	move.w	(a2)+,d5
	move.w	d5,yposi(a1)

*	tst.b	moveflag(a4)
	tst.b	userflag(a0)
	bpl.b	?jump2
	subq.w	#8,a2
?jump2:
	move.l	a2,moveadr(a4)

	subq.w	#4,movecnt(a4)
	beq.b	?end

	move.w	(a2)+,d4
	move.w	(a2)+,d5
	move.w	#$1000,d2
	bra.w	shooterspdset
?jump3:
	move.l	xposi(a1),d2
	move.l	yposi(a1),d3
	move.w	xspeed(a1),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a1),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi(a1)
	move.l	d3,yposi(a1)
	rts
?end:
	andi.w	#$7ff,yposi(a1)
	clr.b	(a4)
	clr.b	playerflag(a1)
	btst.b	#4,userflag(a0)
	bne.b	?jump4
	move.w	#$000,xspeed(a1)
	move.w	#$000,yspeed(a1)
?jump4:
	rts

shooterconnect:
	move.b	userflag(a0),d0
	bpl.b	?jump
	neg.b	d0
	andi.w	#$000f,d0
*	move.b	#-4,moveflag(a4)
	add.w	d0,d0
	lea	shooterpositbl,a2
	adda.w	(a2,d0.w),a2

	move.w	(a2)+,d0
	subq.w	#4,d0
	move.w	d0,movecnt(a4)
	lea	(a2,d0.w),a2
	move.w	(a2)+,d4
	move.w	d4,xposi(a1)
	move.w	(a2)+,d5
	move.w	d5,yposi(a1)
	subq.w	#8,a2
	bra.b	?jump2
?jump:
	andi.w	#$000f,d0
	add.w	d0,d0
	lea	shooterpositbl,a2
	adda.w	(a2,d0.w),a2

	move.w	(a2)+,movecnt(a4)
	subq.w	#4,movecnt(a4)

	move.w	(a2)+,d4
	move.w	d4,xposi(a1)
	move.w	(a2)+,d5
	move.w	d5,yposi(a1)
?jump2:
	move.l	a2,moveadr(a4)
	move.w	(a2)+,d4
	move.w	(a2)+,d5
	move.w	#$1000,d2
*	bsr.w	shooterspdset
*	rts

shooterspdset:
	moveq	#0,d0
	move.w	d2,d3
	move.w	d4,d0			;movexposi(a0),d0
	sub.w	xposi(a1),d0
	bge.b	?jump
	neg.w	d0
	neg.w	d2
?jump:
	moveq	#0,d1
	move.w	d5,d1			;moveyposi(a0),d1
	sub.w	yposi(a1),d1
	bge.b	?jump2
	neg.w	d1
	neg.w	d3
?jump2:
	cmp.w	d0,d1
	bcs.b	?yposi	*x>y
?xposi:
	moveq	#0,d1
	move.w	d5,d1			;moveyposi(a0),d1
	sub.w	yposi(a1),d1
	swap	d1
	divs	d3,d1
*$0200 0007
	moveq	#0,d0
	move.w	d4,d0			;movexposi(a0),d0
	sub.w	xposi(a1),d0
	beq.b	?xposi2
	swap	d0
	divs	d1,d0
?xposi2:
	move.w	d0,xspeed(a1)
	move.w	d3,yspeed(a1)
	tst.w	d1
	bpl.b	?xposi3
	neg.w	d1
?xposi3:
	move.w	d1,movetimer(a4)
	rts
?yposi:
	moveq	#0,d0
	move.w	d4,d0			;movexposi(a0),d0
	sub.w	xposi(a1),d0
	swap	d0
	divs	d2,d0
*$0200 0007
	moveq	#0,d1
	move.w	d5,d1			;moveyposi(a0),d1
	sub.w	yposi(a1),d1
	beq.b	?yposi2
	swap	d1
	divs	d0,d1
?yposi2:
	move.w	d1,yspeed(a1)
	move.w	d2,xspeed(a1)
	tst.w	d0
	bpl.b	?yposi3
	neg.w	d0
?yposi3:
	move.w	d0,movetimer(a4)
	rts
shooterpositbl:
	dc.w	shooterposi_0-shooterpositbl
	dc.w	shooterposi_1-shooterpositbl
	dc.w	shooterposi_2-shooterpositbl
	dc.w	shooterposi_3-shooterpositbl
	dc.w	shooterposi_4-shooterpositbl
	dc.w	shooterposi_5-shooterpositbl
	dc.w	shooterposi_6-shooterpositbl
	dc.w	shooterposi_7-shooterpositbl
	dc.w	shooterposi_8-shooterpositbl
	dc.w	shooterposi_9-shooterpositbl
	dc.w	shooterposi_a-shooterpositbl
	dc.w	shooterposi_b-shooterpositbl
	dc.w	shooterposi_c-shooterpositbl
;zone04 stage0
shooterposi_0:
	dc.w	6*4
	dc.w	$07a8,$0270
	dc.w	$0750,$0270
	dc.w	$0740,$0280
	dc.w	$0740,$03e0
	dc.w	$0750,$03f0
	dc.w	$07a8,$03f0
shooterposi_1:
	dc.w	2*4
	dc.w	$0c58,$05f0
	dc.w	$0e28,$05f0
shooterposi_2:
	dc.w	6*4
	dc.w	$1828,$06b0
	dc.w	$17d0,$06b0
	dc.w	$17c0,$06c0
	dc.w	$17c0,$07e0
	dc.w	$17b0,$07f0
	dc.w	$1758,$07f0
;zone04 stage1
shooterposi_3:
	dc.w	2*4
	dc.w	$05d8,$0370
	dc.w	$0780,$0370
shooterposi_4:
	dc.w	2*4
	dc.w	$05d8,$05f0
	dc.w	$0700,$05f0
shooterposi_5:
	dc.w	6*4
	dc.w	$0bd8,$01f0
	dc.w	$0c30,$01f0
	dc.w	$0c40,$01e0
	dc.w	$0c40,$00c0
	dc.w	$0c50,$00b0
	dc.w	$0ca8,$00b0
shooterposi_6:
	dc.w	6*4
	dc.w	$1728,$0330
	dc.w	$15d0,$0330
	dc.w	$15c0,$0320
	dc.w	$15c0,$0240
	dc.w	$15d0,$0230
	dc.w	$1628,$0230
shooterposi_7:
	dc.w	6*4
	dc.w	$06d8,$01f0
	dc.w	$0730,$01f0
	dc.w	$0740,$01e0
	dc.w	$0740,$0100
	dc.w	$0750,$00f0
	dc.w	$07a8,$00f0
shooterposi_8:
	dc.w	6*4
	dc.w	$07d8,$0330
	dc.w	$0828,$0330
	dc.w	$0840,$0340
	dc.w	$0840,$0458
	dc.w	$0828,$0470
	dc.w	$07d8,$0470
shooterposi_9:
	dc.w	6*4
	dc.w	$0fd8,$03b0
	dc.w	$1028,$03b0
	dc.w	$1040,$0398
	dc.w	$1040,$02c4
	dc.w	$1058,$02b0
	dc.w	$10a8,$02b0
shooterposi_a:
	dc.w	6*4
	dc.w	$0fd8,$04b0
	dc.w	$1028,$04b0
	dc.w	$1040,$04c0
	dc.w	$1040,$05d8
	dc.w	$1058,$05f0
	dc.w	$10a8,$05f0
shooterposi_b:
	dc.w	6*4
	dc.w	$2058,$0430
	dc.w	$20a8,$0430
	dc.w	$20c0,$0418
	dc.w	$20c0,$02c0
	dc.w	$20d0,$02b0
	dc.w	$2128,$02b0
shooterposi_c:
	dc.w	6*4
	dc.w	$2328,$05b0
	dc.w	$22d0,$05b0
	dc.w	$22c0,$05a0
	dc.w	$22c0,$04c0
	dc.w	$22d0,$04b0
	dc.w	$2328,$04b0

;------------------------------------------------------------------------------
shooterchg:
	dc.w	shooterchg0-shooterchg,shooterchg1-shooterchg
shooterchg0:
	dc.b	32-1	;timer
	dc.b	00,-1
shooterchg1:
	dc.b	02-1	;timer
	dc.b	01,00,00,00,00,00,01,00,00,00,01,00,00,01,00,-2,02
;;;	even
;------------------------------------------------------------------------------
shooterpat:
	dc.w	shootersp00-shooterpat
	dc.w	shootersp01-shooterpat
shootersp00:
	dc.b	$00,$00
shootersp01:
; FLASH            Hsize 016 Vsize 016
	dc.b	$00,$06

	spno	$e0,$05,$0000,$ec
	spno	$e0,$05,$0000,$f8
	spno	$f0,$05,$0000,$ec
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0000,$ec
	spno	$00,$05,$0000,$f8


;------------------------------------------------------------------------------
frameoutchkn_:			;@@@
	jmp	frameoutchkn	;@@@
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
