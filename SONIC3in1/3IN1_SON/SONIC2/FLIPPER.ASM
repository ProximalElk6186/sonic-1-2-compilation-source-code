;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	flipper,flipperpat
	xref	frameout,frameout2,speedset2,dualmodesub
	xref	actionsub,patchg,soundset,atariridesub3,atariridesub_t
	xref	frameoutchk,sinset

speed_m		equ	$30
rideon_time	equ	$32
xposi_m		equ	$34
flipperflag	equ	$36
flipperflags	equ	$38

flippertbladr	equ	$3c

playerflag	equ	$2a		;1: playerflag
direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer
;------------------------------------------------------------------------------
;userflag	nnnnabjs
;------------------------------------------------------------------------------
flipper:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	flipper_move_tbl(pc,d0.w),d1
	jsr	flipper_move_tbl(pc,d1.w)
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
flipper_move_tbl:
	dc.w	flipperinit-flipper_move_tbl
	dc.w	flippermove-flipper_move_tbl
	dc.w	flippermove2-flipper_move_tbl
flipperinit:
	addq.b	#word,r_no0(a0)
	move.l	#flipperpat,patbase(a0)
	move.w	#$43b2,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#4,sprpri(a0)

	tst.b	userflag(a0)
	beq.b	?jump
	addq.b	#word,r_no0(a0)
	move.b	#2,mstno(a0)
	bra.w	flippermove2
?jump:
;------------------------------------------------------------------------------
flippermove:
	tst.w	editmode
	bne.b	?end
	lea	flippertbl0,a2
	move.b	patno(a0),d0
	beq.b	?jump2
	lea	flippertbl1,a2
	subq.b	#1,d0
	beq.b	?jump2
	lea	flippertbl2,a2
?jump2:
*	move.l	a2,flippertbladr(a0)
*	move.l	flippertbladr(a0),a2
	move.w	#($30+22)/2,d1
	move.w	#$0c/2,d2
	move.w	xposi(a0),d4
	jsr	atariridesub_t	;@@@	bsr.w	atariridesub_t

	lea	flipperflag(a0),a3
	lea	playerwk,a1
	move.w	swdata,d5
	moveq	#cd_rideon,d6
	bsr.b	?sub
	addq.w	#1,a3
	lea	playerwk2,a1
	move.w	swdata2,d5
	moveq	#cd_rideon2,d6
	bsr.b	?sub

	tst.b	flipperflags(a0)
	beq.b	?jump3
	clr.b	flipperflags(a0)
	bsr.w	?shoot2
	subq.w	#1,a3
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	bsr.w	?shoot2
?jump3:
	lea	flipperchg,a1
	jmp	patchg	;@@@	bra.w	patchg
?end:
	rts
?sub:
	move.b	(a3),d0
	bne.b	?wait
	btst.b	d6,cddat(a0)
	beq.b	?end
?rideon:
	move.b	#$01,playerflag(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
	bset.b	#cd_ball,cddat(a1)
	bne.b	?rideon2
	addq.w	#19-14,yposi(a1)
?rideon2:
	addq.b	#1,(a3)
	rts
?wait:
*	subq.b	#1,d0
*	bne.w	?joycheck
	andi.w	#$0070,d5		;a b c button check
	bne.b	?shoot
	btst.b	d6,cddat(a0)
	bne.b	?wait1
	move.b	#$00,playerflag(a1)
	move.b	#0,(a3)
	rts
?wait1:
	moveq	#0,d1
	move.b	patno(a0),d1
	subq.w	#1,d1
	bset.b	#cd_left,cddat(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?wait2
	neg.w	d1
	bclr.b	#cd_right,cddat(a1)
?wait2:
	add.w	d1,xposi(a1)
	lsl.w	#8,d1
	move.w	d1,xspeed(a1)
	move.w	d1,mspeed(a1)
	move.w	#0,yspeed(a1)
	rts
?shoot:
	move.b	#1,flipperflags(a0)
	rts
?shoot2:
	bclr.b	d6,cddat(a0)
	beq.w	?end
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?shoot3
	neg.w	d0
?shoot3:
	addi.w	#($30+22)/2,d0
	move.w	d0,d2
	cmpi.w	#$40,d2
	bcs.b	?shoot4
	move.w	#$40,d2
?shoot4:
	lsl.w	#5,d2
	addi.w	#$800,d2
	neg.w	d2
	asr.w	#2,d0
	addi.w	#$40,d0
	jsr	sinset	;@@@	bsr.w	sinset
	muls	d2,d0
	muls	d2,d1
	asr.l	#8,d0
	asr.l	#8,d1
	move.w	d0,yspeed(a1)
	btst.b	#cd_right,cddat(a0)
	beq.b	?shoot5
	neg.w	d1
?shoot5:
	move.w	d1,xspeed(a1)

*	move.w	#-$800,yspeed(a1)
*	move.w	#$0,xspeed(a1)
*	move.w	#$800,mspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	move.b	#$00,playerflag(a1)
	move.b	#1,mstno(a0)
	move.b	#0,(a3)
	move.w	#$e3,d0
	jmp	soundset
*?joycheck:
*	andi.w	#$7000,d5		;a b c button check
*	bne.b	?joycheck2
*	move.b	#0,(a3)
*	move.b	#0,mstno(a0)
*?joycheck2:
*	rts
;------------------------------------------------------------------------------
flippermove2:
	move.w	#($10+22)/2,d1
	move.w	#$30/2,d2
	move.w	#$19,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	btst.b	#cd_push,cddat(a0)
	beq.b	?jump2
	bsr.b	flippersub
?jump2:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	btst.b	#cd_push2,cddat(a0)
	beq.b	?jump4
	bsr.b	flippersub
?jump4:
	lea	flipperchg,a1
	jmp	patchg	;@@@	bra.w	patchg
flippersub:
	move.w	#$0300,mstno(a0)
	move.w	#-$1000,xspeed(a1)
	addq.w	#8,xposi(a1)
	bset.b	#cd_right,cddat(a1)
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcc.b	?jump2
	bclr.b	#cd_right,cddat(a1)
	subi.w	#8*2,xposi(a1)
	neg.w	xspeed(a1)
	move.w	#$0400,mstno(a0)
?jump2:
	move.w	#1*15,falltimer(a1)
	move.w	xspeed(a1),mspeed(a1)

	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
	bset.b	#cd_ball,cddat(a1)
	bne.b	?jump3
	addq.w	#19-14,yposi(a1)
?jump3:
	move.w	#$e3,d0
	jmp	soundset

;------------------------------------------------------------------------------
flippertbl0:
	dc.b	05+2,05+2,05+2,05+2,05+2,05+2
	dc.b	05+2,06+2,07+2,08+2,09+2,08+2,07+2,06+2
	dc.b	05+2,04+2,03+2,02+2,01+2,00+2,-1+2,-2+2
	dc.b	-3+2,-4+2,-5+2,-6+2,-7+2,-8+2,-9+2,-10+2
	dc.b	-11+2,-12+2,-13+2,-14+2,-15+2,-16+2

flippertbl1:
	dc.b	06,06,06,06,06,06
	dc.b	07,08,09,09,09,09,09,09
	dc.b	08,08,08,08,08,08,07,07
	dc.b	07,07,06,06,06,06,05,05
	dc.b	04,04,04,04,04,04

flippertbl2:
	dc.b	03+2,03+2,03+2,03+2,03+2,04+2
	dc.b	05+2,06+2,07+2,08+2,09+2,09+2,10+2,10+2
	dc.b	11+2,11+2,12+2,12+2,13+2,13+2,14+2,14+2
	dc.b	15+2,15+2,16+2,16+2,15+2,15+2,14+2,14+2
	dc.b	14+2,14+2,14+2,14+2,14+2,14+2

;------------------------------------------------------------------------------
flipperchg:
	dc.w	flipperchg0-flipperchg,flipperchg1-flipperchg
	dc.w	flipperchg2-flipperchg,flipperchg3-flipperchg
	dc.w	flipperchg4-flipperchg
flipperchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
flipperchg1:
	dc.b	04-1	;timer
	dc.b	01,02,01,-3,00
flipperchg2:
	dc.b	16-1	;timer
	dc.b	04,-1
flipperchg3:
	dc.b	01-1	;timer
	dc.b	05,04,03,03,03,03,-3,02
flipperchg4:
	dc.b	01-1	;timer
	dc.b	03,04,05,05,05,05,-3,02
;;;	even
;------------------------------------------------------------------------------
flipperpat:
	dc.w	flippersp00-flipperpat
	dc.w	flippersp01-flipperpat
	dc.w	flippersp02-flipperpat
	dc.w	flippersp03-flipperpat
	dc.w	flippersp04-flipperpat
	dc.w	flippersp05-flipperpat

flippersp00:
; F2               Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0+0+7,$0b,$000c,$e8-1
	spno	$f8-1+7,$01,$0018,$00-1
	spno	$f8+2+7,$05,$001a,$08-1

flippersp01:
; F1               Hsize 048 Vsize 016
	dc.b	$00,$02

	spno	$f8,$0d,$0000,$e8
	spno	$f8,$05,$0008,$08

flippersp02:
; F2               Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0+0-7,$0b,$100c,$e8-1
	spno	$f8+1-7,$01,$1018,$00-1
	spno	$f8-2-7,$05,$101a,$08-1

flippersp03:
; F4               Hsize 024 Vsize 048
	dc.b	$00,$03

	spno	$e8-1,$09,$0024,$f4+2-5
	spno	$f8-1,$09,$002a,$f4-5
	spno	$08-1,$05,$0030,$f4-5

flippersp04:
; F3               Hsize 016 Vsize 048
	dc.b	$00,$04

	spno	$e8,$03,$001e,$f8
	spno	$e8,$03,$081e,$00
	spno	$08,$01,$0022,$f8
	spno	$08,$01,$0822,$00

flippersp05:
; F4               Hsize 024 Vsize 048
	dc.b	$00,$03

	spno	$e8-1,$09,$0824,$f4-2+5
	spno	$f8-1,$09,$082a,$f4+5
	spno	$08-1,$05,$0830,$f4+5+8


;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
