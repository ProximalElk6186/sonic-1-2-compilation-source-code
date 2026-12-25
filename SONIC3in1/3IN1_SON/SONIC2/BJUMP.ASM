;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bjump,bjumppat
	xref	frameout,frameout2,speedset2,dualmodesub,atariridesub2,frameoutchk
	xref	actionsub,atariridesub,patchg,soundset,atariridesub3,atariridesub_t2

*	globals	on

speed_m		equ	$30

direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer
dashmode	equ	$39		;1: dash mode
;------------------------------------------------------------------------------
;userflag	nnnnabjs
;------------------------------------------------------------------------------
bjump:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bjump_move_tbl(pc,d0.w),d1
	jsr	bjump_move_tbl(pc,d1.w)
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
bjump_move_tbl:
	dc.w	bjumpinit-bjump_move_tbl
	dc.w	bjumpmove-bjump_move_tbl
bjumpinittbl:
	dc.w	-$0400
	dc.w	-$0a00	;0:
	dc.w	-$0800	;2:
bjumpinit:
	addq.b	#word,r_no0(a0)
	move.l	#bjumppat,patbase(a0)
	move.w	#$0440,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$38/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	bset.b	#7,cddat(a0)

	move.b	userflag(a0),d0
	andi.w	#$02,d0
	move.w	bjumpinittbl(pc,d0.w),speed_m(a0)
bjumpmove:
	lea	bjumpchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	move.w	#($38+22)/2,d1
	move.w	#$10/2,d2
	move.w	xposi(a0),d4
	lea	bjumptbl(pc),a2
	tst.b	patno(a0)
	beq.b	?jump0
	lea	bjumptbl2(pc),a2
?jump0:
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)

	jsr	atariridesub_t2	;@@@	bsr.w	atariridesub_t2
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	bsr.b	?sub
?jump:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	jsr	atariridesub_t2	;@@@	bsr.w	atariridesub_t2
	btst.b	#cd_rideon2,cddat(a0)
	beq.b	?jump2
	bsr.b	?sub
?jump2:
	rts
?sub:
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump3
	move.w	xposi(a0),d0
	subi.w	#16,d0
	cmp.w	xposi(a1),d0
	bcs.b	?jump4
	rts
?jump3:
	move.w	xposi(a0),d0
	addi.w	#16,d0
	cmp.w	xposi(a1),d0
	bcc.b	?jump4
	rts
?jump4:
	cmpi.b	#1,mstno(a0)
	beq.b	?jump41
	move.w	#$0100,mstno(a0)
	rts
?jump41:
	tst.b	patno(a0)
	beq.b	?jump42
	rts
?jump42:
	move.w	xposi(a0),d0
	subi.w	#$1c,d0
	sub.w	xposi(a1),d0
	neg.w	d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump43
	not.w	d0
	addi.w	#($38+22)/2,d0
?jump43:
	tst.w	d0
	bpl.b	?jump44
	moveq	#0,d0
?jump44:
	lea	bjumpjtbl,a3
	move.b	(a3,d0.w),d0
	move.w	#-$400,yspeed(a1)
	sub.b	d0,yspeed(a1)

*	move.w	speed_m(a0),yspeed(a1)
*	move.w	speed_m(a0),xspeed(a1)
	bset.b	#cd_right,cddat(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump5
	bclr.b	#cd_right,cddat(a1)
	neg.b	d0
?jump5:
	move.w	xspeed(a1),d1
	bpl.b	?jump51
	neg.w	d1
?jump51:
	cmpi.w	#$400,d1
	bcs.b	?jump52
	sub.b	d0,xspeed(a1)
?jump52:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#16,mstno(a1)
	move.b	#word,r_no0(a1)
	move.b	#0,dashmode(a1)
	move.b	userflag(a0),d0
	btst	#0,d0	;@@@	btst.b	#0,d0
	beq.b	?jump33
	move.w	#1,mspeed(a1)
	move.b	#1,direc+1(a1)
	move.b	#0,mstno(a1)
	move.b	#2-1,direccnt(a1)
	move.b	#8,direcspd(a1)
	btst	#1,d0	;@@@	btst.b	#1,d0
	bne.b	?jump30
	move.b	#4-1,direccnt(a1)
?jump30:
	btst.b	#cd_right,cddat(a1)
	beq.b	?jump33
	neg.b	direc+1(a1)
	neg.w	mspeed(a1)
?jump33:
	andi.b	#$0c,d0
	cmpi.b	#$04,d0
	bne.b	?jump6
*a coli
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
?jump6:
	cmpi.b	#$08,d0
	bne.b	?jump7
*b coli
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump7:
	move.w	#$cc,d0
	jmp	soundset

;------------------------------------------------------------------------------
bjumpjtbl:
	dc.b	00,00,00,00,00,00,00,00
	dc.b	00,00,00,00,00,00,00,00
	dc.b	00,00,00,00,00,00,00,00
	dc.b	01,01,01,01,01,01,01,01
	dc.b	01,01,01,01,01,01,01,01
	dc.b	02,02,02,02,02,02,02,02
	dc.b	03,03,03,03,03,03,04,04
	dc.b	00,00,00,00,00,00,00,00
	dc.b	00,00,00,00,00,00,00,00

;------------------------------------------------------------------------------
bjumptbl:
	dc.b	000+8,000+8,000+8,000+8,000+8,000+8
	dc.b	000+8,001+8,002+8,003+8,004+8,005+8,006+8,007+8
	dc.b	008+8,008+8,009+8,010+8,011+8,012+8,012+8,013+8
	dc.b	013+8,014+8,015+8,016+8,016+8,016+8,016+8,016+8
	dc.b	016+8,016+8,016+8,016+8
	dc.b	016+8,016+8,016+8,016+8,016+8,016+8
;;;	even
bjumptbl2:
	dc.b	000+8,000+8,000+8,000+8,000+8,000+8
	dc.b	000+8,001+8,002+8,003+8,004+8,004+8,004+8,004+8
	dc.b	005+8,005+8,005+8,005+8,005+8,005+8,006+8,006+8
	dc.b	007+8,007+8,008+8,008+8,008+8,008+8,007+8,007+8
	dc.b	006+8,006+8,005+8,005+8
	dc.b	005+8,005+8,005+8,005+8,005+8,005+8
;;;	even
;------------------------------------------------------------------------------
bjumpchg:
	dc.w	bjumpchg0-bjumpchg
	dc.w	bjumpchg1-bjumpchg
bjumpchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
bjumpchg1:
	dc.b	04-1	;timer
	dc.b	01,00,-3,00
;;;	even
;------------------------------------------------------------------------------
bjumppat:
	dc.w	bjumpsp00-bjumppat
	dc.w	bjumpsp01-bjumppat
bjumpsp00:
; ITABANE1         Hsize 056 Vsize 016
	dc.b	$00,$02

	spno	$e8,$09,$0000,$e4
	spno	$e8,$0d,$0006,$fc

bjumpsp01:
; ITABANE2         Hsize 056 Vsize 016
	dc.b	$00,$02

	spno	$e8,$09,$000e,$e4
	spno	$e8,$0d,$0014,$fc

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
