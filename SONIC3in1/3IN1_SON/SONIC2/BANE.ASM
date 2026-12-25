;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bane,bane1pat,banebpat
	xref	frameout,frameout2,speedset2,dualmodesub,atariridesub_s
	xref	actionsub3,patchg,soundset,atariridesub,atariridesub3
	xref	frameoutchk

xposi_m		equ	$2e
speed_m		equ	$30
banetimer	equ	$32
banetimer2	equ	$33
yposi_m		equ	$34
baneflag	equ	$36
banelength	equ	$38
banectrflag	equ	$3a

playerflag	equ	$2a		;1: playerflag
direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer
;------------------------------------------------------------------------------
;userflag	nnnnabjs
;------------------------------------------------------------------------------
bane:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bane_move_tbl(pc,d0.w),d1
	jsr	bane_move_tbl(pc,d1.w)
	move.w	#$400/2,d0
*	bra.w	frameoutchk3
frameoutchk3:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	jmp	actionsub3	;@@@	bra.w	actionsub3
?frameoutd:
	move.w	xposi(a0),d1
	andi.w	#$ff80,d1
	sub.w	scrahposit,d1
	cmpi.w	#$280,d1
	bhi.w	?frameout
	jmp	actionsub3	;@@@	bra.w	actionsub3
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	jmp	frameout	;@@@	bra.w	frameout
bane_move_tbl:
	dc.w	baneinit-bane_move_tbl
	dc.w	banemove-bane_move_tbl
	dc.w	banemove2-bane_move_tbl
baneinit:
	addq.b	#word,r_no0(a0)
	move.l	#bane1pat,patbase(a0)
	move.w	#$0422,sproffset(a0)
	tst.b	userflag(a0)
	beq.b	?jump
	move.l	#banebpat,patbase(a0)
	move.w	#$0402,sproffset(a0)
?jump:
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub

	move.b	#af_scra,actflg(a0)
	bset.b	#af_manyspr,actflg(a0)
	move.b	#1,patno_ms(a0)

	tst.b	userflag(a0)
	beq.b	?jump2
	addq.b	#word,r_no0(a0)
	move.b	#$40/2,sprhsize_ms(a0)
	move.b	#$30/2,sprhsize(a0)

	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	addi.w	#$00,d3
	move.b	#1,manysprcnt(a0)
	lea	sprpositbl(a0),a2
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	#$0002,(a2)+

	bra.w	banemove2
?jump2:
	move.b	#$30/2,sprhsize_ms(a0)
	move.b	#$30/2,sprhsize(a0)

*	addi.w	#24,yposi(a0)
*	subi.w	#$18,yposi(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	addi.w	#$20,d3
	move.b	#1,manysprcnt(a0)
	lea	sprpositbl(a0),a2
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	#$0002,(a2)+
;------------------------------------------------------------------------------
banemove:
	move.b	#0,banectrflag(a0)
	move.w	yposi_m(a0),d0
	add.w	banelength(a0),d0
	move.w	d0,yposi(a0)
	move.b	#2,sprpositbl+5(a0)
	cmpi.w	#$10,banelength(a0)
	bcs.b	?jump
	move.b	#3,sprpositbl+5(a0)
?jump:
	move.w	#($30+22)/2,d1
	move.w	#$40/2,d2
	move.w	#$1d,d3
	move.w	xposi(a0),d4
	lea	baneflag(a0),a2
	lea	playerwk,a1
	move.w	swdata,d5
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.b	?sub
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	addq.w	#1,a2
	move.w	swdata2,d5
	moveq	#cd_rideon2,d6
	bsr.b	?sub
	tst.w	baneflag(a0)
	beq.b	?jump1
	tst.w	banelength(a0)
	beq.b	?jump2
	moveq	#0,d0
	cmpi.b	#1,baneflag(a0)
	bne.b	?jump00
	or.w	swdata,d0
?jump00:
	cmpi.b	#1,baneflag+1(a0)
	bne.b	?jump01
	or.w	swdata2,d0
?jump01:
	andi.w	#$7000,d0
	bne.b	?jump2
	move.w	#$0202,baneflag(a0)
	rts
?jump1:
	move.b	#1,patno_ms(a0)
	subq.w	#4,banelength(a0)
	bcc.b	?jump2
	clr.w	banelength(a0)
?jump2:
	rts
?sub:
	move.b	(a2),d0
	bne.b	?wait
?sub2:
	tst.w	editmode
	bne.b	?end
	tst.w	yspeed(a1)
	bmi.b	?end
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	btst.b	d6,cddat(a0)
	beq.b	?end
?rideon:
	move.b	#$81,playerflag(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	#0,xspeed(a1)
	move.w	#0,yspeed(a1)
	move.w	#0,mspeed(a1)
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
	addq.b	#1,(a2)
?end:
	rts
?wait:
	cmpi.b	#word*2,r_no0(a1)
	bcc.b	?end
	subq.b	#1,d0
	bne.w	?shoot
	tst.b	actflg(a1)
	bmi.b	?wait00
	bclr.b	d6,cddat(a0)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	move.b	#$00,playerflag(a1)
	move.b	#0,(a2)
	rts
?wait00:
	andi.w	#$7000,d5
	beq.b	?wait21
	tst.b	banectrflag(a0)
	bne.b	?wait21
	move.b	#1,banectrflag(a0)
	subq.b	#1,banetimer(a0)
	bpl.b	?wait1
	move.b	#3,banetimer(a0)
?wait0:
	cmpi.w	#$20,banelength(a0)
	beq.b	?wait1
	addq.w	#1,banelength(a0)
?wait1:
	subq.b	#1,banetimer2(a0)
	bpl.b	?wait2
	move.w	banelength(a0),d0
	subi.w	#$20,d0
	neg.w	d0
	lsr.w	#1,d0
	move.b	d0,banetimer2(a0)
	bchg.b	#2,patno_ms(a0)
	bra.b	?wait21
?wait2:
	move.b	#1,patno_ms(a0)
?wait21:
	move.w	yposi(a0),d0
	subi.w	#14+8+8+16,d0
	move.w	d0,yposi(a1)
	rts

?shoot:
	move.b	#0,(a2)
	bclr.b	d6,cddat(a0)
	beq.w	?sub2
	move.w	banelength(a0),d0
	addi.w	#$10,d0
	lsl.w	#7,d0
	neg.w	d0
	move.w	d0,yspeed(a1)
	move.w	#$0,xspeed(a1)
	move.w	#$800,mspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	move.b	#$00,playerflag(a1)
	move.w	#$e2,d0
	jmp	soundset
;------------------------------------------------------------------------------
banemove2:
	move.b	#0,banectrflag(a0)
	move.w	banelength(a0),d1
	lsr.w	#1,d1
	move.w	xposi_m(a0),d0
	sub.w	d1,d0
	move.w	d0,xposi(a0)
	move.w	yposi_m(a0),d0
	add.w	d1,d0
	move.w	d0,yposi(a0)

	move.b	#2,sprpositbl+5(a0)
	cmpi.w	#$10,banelength(a0)
	bcs.b	?jump
	move.b	#3,sprpositbl+5(a0)
?jump:
	move.w	#($30+22)/2,d1
	move.w	#$10/2,d2
	move.w	#$05,d3
	move.w	xposi(a0),d4
	lea	baneflag(a0),a2
	lea	playerwk,a1
	move.w	swdata,d5
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.b	?sub
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	addq.w	#1,a2
	move.w	swdata2,d5
	moveq	#cd_rideon2,d6
	bsr.b	?sub
	tst.w	baneflag(a0)
	beq.b	?jump1
	tst.w	banelength(a0)
	beq.b	?jump2
	moveq	#0,d0
	cmpi.b	#1,baneflag(a0)
	bne.b	?jump00
	or.w	swdata,d0
?jump00:
	cmpi.b	#1,baneflag+1(a0)
	bne.b	?jump01
	or.w	swdata2,d0
?jump01:
	andi.w	#$7000,d0
	bne.b	?jump2
	move.w	#$0202,baneflag(a0)
	rts
?jump1:
	move.b	#1,patno_ms(a0)
	subq.w	#4,banelength(a0)
	bcc.b	?jump2
	clr.w	banelength(a0)
?jump2:
	rts
?sub:
	move.b	(a2),d0
	bne.b	?wait
	tst.w	editmode
	bne.b	?end
	tst.w	yspeed(a1)
	bmi.b	?end
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3

	btst.b	d6,cddat(a0)		;cd_rideon
	bne.b	?rideon
	move.b	d6,d0
	addq.b	#2,d0
	btst.b	d0,cddat(a0)		;cd_push
	beq.b	?end
	bset.b	d6,cddat(a0)
?rideon:
	move.b	#$81,playerflag(a1)
	move.w	xposi(a0),xposi(a1)
	addi.w	#19,xposi(a1)
	move.w	yposi(a0),yposi(a1)
	subi.w	#19,yposi(a1)
	move.w	#0,xspeed(a1)
	move.w	#0,yspeed(a1)
	move.w	#0,mspeed(a1)
*	bclr.b	#cd_right,cddat(a1)
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
	addq.b	#1,(a2)
?end:
	rts
?wait:
	cmpi.b	#word*2,r_no0(a1)
	bcc.b	?end
	subq.b	#1,d0
	bne.w	?shoot
	tst.b	actflg(a1)
	bmi.b	?wait00
	bclr.b	d6,cddat(a0)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	move.b	#$00,playerflag(a1)
	move.b	#0,(a2)
	rts
?wait00:
	andi.w	#$7000,d5
	beq.b	?wait21
	tst.b	banectrflag(a0)
	bne.b	?wait21
	move.b	#1,banectrflag(a0)
	subq.b	#1,banetimer(a0)
	bpl.b	?wait1
	move.b	#3,banetimer(a0)
?wait0:
	cmpi.w	#$1c,banelength(a0)
	beq.b	?wait1
	addq.w	#1,banelength(a0)
?wait1:
	subq.b	#1,banetimer2(a0)
	bpl.b	?wait2
	move.w	banelength(a0),d0
	subi.w	#$1c,d0
	neg.w	d0
	lsr.w	#1,d0
	move.b	d0,banetimer2(a0)
	bchg.b	#2,patno_ms(a0)
	bra.b	?wait21
?wait2:
	move.b	#1,patno_ms(a0)
?wait21:
	move.w	xposi(a0),d0
	addi.w	#19,d0
	move.w	d0,xposi(a1)
	move.w	yposi(a0),d0
	subi.w	#19,d0
	move.w	d0,yposi(a1)
	rts

?shoot:
	move.b	#0,(a2)
	bclr.b	d6,cddat(a0)
	beq.w	?end
	move.w	banelength(a0),d0
	addi.w	#4,d0
	lsl.w	#7,d0
	move.w	d0,xspeed(a1)
	neg.w	d0
	move.w	d0,yspeed(a1)
	move.w	#$800,mspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	tst.b	userflag(a0)
	bpl.b	?shoot2
	neg.w	d0
	move.w	d0,mspeed(a1)
	bclr.b	#cd_right,cddat(a1)
	bclr.b	#cd_jump,cddat(a1)
	move.b	#$e0,direc(a1)
?shoot2:
	move.b	#word,r_no0(a1)
	move.b	#$00,playerflag(a1)
	move.w	#$e2,d0
	jmp	soundset
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
bane1pat:
	dc.w	bane1sp00-bane1pat
	dc.w	bane1sp01-bane1pat
	dc.w	bane1sp02-bane1pat
	dc.w	bane1sp03-bane1pat
	dc.w	bane1sp04-bane1pat
	dc.w	bane1sp05-bane1pat
bane1sp00:
; BANE1            Hsize 024 Vsize 064
	dc.b	$00,$04

	spno	$e0-24,$09,$0000,$f4
	spno	$f0-24,$09,$0006,$f4
	spno	$00-24,$09,$0006,$f4
	spno	$10-24,$09,$000c,$f4

bane1sp01:
; BANE1            Hsize 024 Vsize 064
	dc.b	$00,$01

	spno	$f8-24,$09,$0000,$f4

bane1sp02:
; BANE1            Hsize 024 Vsize 064
	dc.b	$00,$03

	spno	$e8-24,$09,$0006,$f4
	spno	$f8-24,$09,$0006,$f4
	spno	$08-24,$09,$000c,$f4

bane1sp03:
; BANE1            Hsize 024 Vsize 064
	dc.b	$00,$02

	spno	$f8-24,$09,$0006,$f4
	spno	$08-24,$09,$000c,$f4

bane1sp04:
bane1sp05:
; BANE1            Hsize 024 Vsize 064
	dc.b	$00,$01

	spno	$f8-24,$09,$2000,$f4


banebpat:
	dc.w	banebsp00-banebpat
	dc.w	banebsp01-banebpat
	dc.w	banebsp02-banebpat
	dc.w	banebsp03-banebpat
	dc.w	banebsp04-banebpat
	dc.w	banebsp05-banebpat
banebsp00:
; BANE_B1          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$0000,$f0
; BANE_B2          Hsize 032 Vsize 032
	spno	$00,$0f,$0010,$e0

banebsp01:
; BANE_B1          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

banebsp02:
banebsp03:
; BANE_B2          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$00,$0f,$0010,$e0

banebsp04:
banebsp05:
; BANE_B1          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$2000,$f0

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
