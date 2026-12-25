;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	sjump,banepat
	xref	frameoutchk,speedset2,dualmodesub,atariridesub2
	xref	actionsub,atariridesub,patchg,soundset,atariridesub3
	xref	atariridesub_t2

speed_m		equ	$30

direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer
;------------------------------------------------------------------------------
;userflag	nnnnabjs
;------------------------------------------------------------------------------
sjump:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	sjump_move_tbl(pc,d0.w),d1
	jsr	sjump_move_tbl(pc,d1.w)
	jmp	frameoutchk
sjump_move_tbl:
	dc.w	sjumpinit-sjump_move_tbl
	dc.w	sjumpmove-sjump_move_tbl
	dc.w	sdashmove-sjump_move_tbl
	dc.w	sjumprmove-sjump_move_tbl
	dc.w	sjump45move-sjump_move_tbl
	dc.w	sjump45rmove-sjump_move_tbl
sjumpinit:
	addq.b	#word,r_no0(a0)
	move.l	#banepat,patbase(a0)
	move.w	#$045c,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)

	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.w	#7*2,d0
	move.w	sjumpinit_tbl(pc,d0.w),d0
	jmp	sjumpinit_tbl(pc,d0.w)
sjumpinit_tbl:
	dc.w	sjump_init-sjumpinit_tbl	;$00:
	dc.w	sdash_init-sjumpinit_tbl	;$10:
	dc.w	sjumpr_init-sjumpinit_tbl	;$20:
	dc.w	sjump45_init-sjumpinit_tbl	;$30:
	dc.w	sjump45r_init-sjumpinit_tbl	;$40:
sdash_init:
	move.b	#word*2,r_no0(a0)
	move.b	#2,mstno(a0)
	move.b	#3,patno(a0)
	move.w	#$0470,sproffset(a0)
	move.b	#$10/2,sprhsize(a0)
	bra.b	sjumpinit_end

sjumpr_init:
	move.b	#word*3,r_no0(a0)
	move.b	#6,patno(a0)
	bset.b	#1,cddat(a0)
	bra.b	sjumpinit_end

sjump45_init:
	move.b	#word*4,r_no0(a0)
	move.b	#4,mstno(a0)
	move.b	#7,patno(a0)
	move.w	#$043c,sproffset(a0)
	bra.b	sjumpinit_end

sjump45r_init:
	move.b	#word*5,r_no0(a0)
	move.b	#4,mstno(a0)
	move.b	#10,patno(a0)
	move.w	#$043c,sproffset(a0)
	bset.b	#1,cddat(a0)
sjump_init:
sjumpinit_end:
	move.b	userflag(a0),d0
	andi.w	#$02,d0
	move.w	sjumptbl(pc,d0.w),speed_m(a0)
	btst.l	#1,d0
	beq.b	?jump2
	bset.b	#5,sproffset(a0)
	move.l	#banepat2,patbase(a0)
?jump2:
	bsr.w	dualmodesub
	rts
sjumptbl:
	dc.w	-$1000	;0:
	dc.w	-$0a00	;2:
sjumpmove:
	move.w	#($20+22)/2,d1
	move.w	#$10/2,d2
	move.w	#$10,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.w	atariridesub3
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	bsr.b	?sub
?jump:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	bsr.w	atariridesub3
	btst.b	#cd_rideon2,cddat(a0)
	beq.b	?jump2
	bsr.b	?sub
?jump2:
	lea	sjumpchg,a1
	bra.w	patchg
?sub:
	move.w	#$0100,mstno(a0)
	addq.w	#8,yposi(a1)
	move.w	speed_m(a0),yspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#16,mstno(a1)
	move.b	#word,r_no0(a1)
	move.b	userflag(a0),d0
	bpl.b	?jump3
	move.w	#0,xspeed(a1)
?jump3:
	btst	#0,d0	;@@@	btst.b	#0,d0
	beq.b	?jump33
	move.w	#1,mspeed(a1)
	move.b	#1,direc+1(a1)
	move.b	#0,mstno(a1)
	move.b	#1-1,direccnt(a1)
	move.b	#4,direcspd(a1)
	btst	#1,d0	;@@@	btst.b	#1,d0
	bne.b	?jump30
	move.b	#2-1,direccnt(a1)
?jump30:
	btst.b	#cd_right,cddat(a1)
	beq.b	?jump33
	neg.b	direc+1(a1)
	neg.w	mspeed(a1)
?jump33:
	andi.b	#$0c,d0
	cmpi.b	#$04,d0
	bne.b	?jump4
*a coli
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
?jump4:
	cmpi.b	#$08,d0
	bne.b	?jump5
*b coli
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump5:
	move.w	#$cc,d0
	jmp	soundset

sdashmove:
	move.w	#($10+22)/2,d1
	move.w	#$1c/2,d2
	move.w	#$0f,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.w	atariridesub3
	btst.b	#cd_push,cddat(a0)
	beq.b	?jump2
	move.b	cddat(a0),d1
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcs.b	?jump
	eor.b	#1,d1
?jump:
	andi.b	#1,d1
	bne.b	?jump2
	bsr.b	sdashsub
?jump2:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	bsr.w	atariridesub3
	btst.b	#cd_push2,cddat(a0)
	beq.b	?jump4
	move.b	cddat(a0),d1
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcs.b	?jump3
	eor.b	#1,d1
?jump3:
	andi.b	#1,d1
	bne.b	?jump4
	bsr.b	sdashsub
?jump4:
	bsr.w	sdashcolichk
	lea	sjumpchg,a1
	bra.w	patchg
sdashsub:
	move.w	#$0300,mstno(a0)
	move.w	speed_m(a0),xspeed(a1)
	addq.w	#8,xposi(a1)
	bset.b	#cd_right,cddat(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump2
	bclr.b	#cd_right,cddat(a1)
	subi.w	#8*2,xposi(a1)
	neg.w	xspeed(a1)
?jump2:
	move.w	#1*15,falltimer(a1)
	move.w	xspeed(a1),mspeed(a1)

	btst.b	#cd_ball,cddat(a1)
	bne.b	?jump3
	move.b	#0,mstno(a1)
?jump3:
	move.b	userflag(a0),d0
	bpl.b	?jump4
	move.w	#0,yspeed(a1)
?jump4:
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
	bne.b	?jump5
*a coli
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
?jump5:
	cmpi.b	#$08,d0
	bne.b	?jump6
*b coli
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump6:
*	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push2,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	move.w	#$cc,d0
	jmp	soundset

sdashcolichk:
	cmpi.b	#$03,mstno(a0)
	beq.w	?end

	move.w	xposi(a0),d0
	move.w	d0,d1
	addi.w	#$28,d1
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	move.w	d0,d1
	subi.w	#$28,d0
?jump0:
	move.w	yposi(a0),d2
	move.w	d2,d3
	subi.w	#$18,d2
	addi.w	#$18,d3

	lea	playerwk,a1
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump
	move.w	mspeed(a1),d4
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump00
	neg.w	d4
?jump00:
	tst.w	d4
	bmi.b	?jump
	move.w	xposi(a1),d4
	cmp.w	d0,d4
	bcs.w	?jump
	cmp.w	d1,d4
	bcc.w	?jump
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	bcs.w	?jump
	cmp.w	d3,d4
	bcc.w	?jump
	move.w	d0,-(sp)
	bsr.w	sdashsub
	move.w	(sp)+,d0
?jump:
	lea	playerwk2,a1
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump2
	move.w	mspeed(a1),d4
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump01
	neg.w	d4
?jump01:
	tst.w	d4
	bmi.b	?jump2
	move.w	xposi(a1),d4
	cmp.w	d0,d4
	bcs.w	?jump2
	cmp.w	d1,d4
	bcc.w	?jump2
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	bcs.w	?jump2
	cmp.w	d3,d4
	bcc.w	?jump2
	bsr.w	sdashsub
?jump2:
?end:
	rts

sjumprmove:
	move.w	#($20+22)/2,d1
	move.w	#$10/2,d2
	move.w	#$10,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.w	atariridesub3
	cmp.w	#-2,d4
	bne.b	?jump
	bsr.b	?sub
?jump:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	bsr.w	atariridesub3
	cmp.w	#-2,d4
	bne.b	?jump2
	bsr.b	?sub
?jump2:
	lea	sjumpchg,a1
	bra.w	patchg
?sub:
	move.w	#$0100,mstno(a0)
	subq.w	#8,yposi(a1)
	move.w	speed_m(a0),yspeed(a1)
	neg.w	yspeed(a1)
	move.b	userflag(a0),d0
	bpl.b	?jump3
	move.w	#0,xspeed(a1)
?jump3:
	btst	#0,d0	;@@@	btst.b	#0,d0
	beq.b	?jump33
	move.w	#1,mspeed(a1)
	move.b	#1,direc+1(a1)
	move.b	#0,mstno(a1)
	move.b	#1-1,direccnt(a1)
	move.b	#4,direcspd(a1)
	btst	#1,d0	;@@@	btst.b	#1,d0
	bne.b	?jump30
	move.b	#2-1,direccnt(a1)
?jump30:
	btst.b	#cd_right,cddat(a1)
	beq.b	?jump33
	neg.b	direc+1(a1)
	neg.w	mspeed(a1)
?jump33:
	andi.b	#$0c,d0
	cmpi.b	#$04,d0
	bne.b	?jump4
*a coli
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
?jump4:
	cmpi.b	#$08,d0
	bne.b	?jump5
*b coli
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump5:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	move.w	#$cc,d0
	jmp	soundset

sjump45move:
	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	xposi(a0),d4
	lea	sjump45tbl(pc),a2

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)

	bsr.w	atariridesub_t2
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	bsr.b	?sub
?jump:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	bsr.w	atariridesub_t2
	btst.b	#cd_rideon2,cddat(a0)
	beq.b	?jump2
	bsr.b	?sub
?jump2:
	lea	sjumpchg,a1
	bra.w	patchg
?sub:
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump3
	move.w	xposi(a0),d0
	subq.w	#4,d0
	cmp.w	xposi(a1),d0
	bcs.b	?jump4
	rts
?jump3:
	move.w	xposi(a0),d0
	addq.w	#4,d0
	cmp.w	xposi(a1),d0
	bcc.b	?jump4
	rts
?jump4:
	move.w	#$0500,mstno(a0)
	move.w	speed_m(a0),yspeed(a1)
	move.w	speed_m(a0),xspeed(a1)
	addq.w	#6,yposi(a1)
	addq.w	#6,xposi(a1)
	bset.b	#cd_right,cddat(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump5
	bclr.b	#cd_right,cddat(a1)
	subi.w	#6*2,xposi(a1)
	neg.w	xspeed(a1)
?jump5:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#16,mstno(a1)
	move.b	#word,r_no0(a1)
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

sjump45rmove:
	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	xposi(a0),d4
	lea	sjump45tbl2(pc),a2

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)

	bsr.w	atariridesub_t2
	cmp.w	#-2,d4
	bne.b	?jump
	bsr.b	?sub
?jump:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	bsr.w	atariridesub_t2
	cmp.w	#-2,d4
	bne.b	?jump2
	bsr.b	?sub
?jump2:
	lea	sjumpchg,a1
	bra.w	patchg
	rts
?sub:
	move.w	#$0500,mstno(a0)
	move.w	speed_m(a0),yspeed(a1)
	neg.w	yspeed(a1)
	move.w	speed_m(a0),xspeed(a1)
	subq.w	#6,yposi(a1)
	addq.w	#6,xposi(a1)
	bset.b	#cd_right,cddat(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump5
	bclr.b	#cd_right,cddat(a1)
	subi.w	#6*2,xposi(a1)
	neg.w	xspeed(a1)
?jump5:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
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
sjump45tbl:
	dc.b	16,16,16,16,16,16
	dc.b	16,16,16,16,16,16,14,12
	dc.b	10,08,06,04,02,00,-2,-4
	dc.b	-4,-4,-4,-4,-4,-4

sjump45tbl2:
	dc.b	-12,-16,-16,-16,-16,-16
	dc.b	-16,-16,-16,-16,-16,-16,-14,-12
	dc.b	-10,-08,-06,-04,-02,00,02,04
	dc.b	04,04,04,04,04,04

;------------------------------------------------------------------------------
sjumpchg:
	dc.w	sjumpchg0-sjumpchg,sjumpchg1-sjumpchg
	dc.w	sjumpchg2-sjumpchg,sjumpchg3-sjumpchg
	dc.w	sjumpchg4-sjumpchg,sjumpchg5-sjumpchg
sjumpchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
sjumpchg1:
	dc.b	01-1	;timer
	dc.b	01,00,00,02,02,02,02,02,02,-3,00
sjumpchg2:
	dc.b	16-1	;timer
	dc.b	03,-1
sjumpchg3:
	dc.b	01-1	;timer
	dc.b	04,03,03,05,05,05,05,05,05,-3,02
sjumpchg4:
	dc.b	16-1	;timer
	dc.b	07,-1
sjumpchg5:
	dc.b	01-1	;timer
	dc.b	08,07,07,09,09,09,09,09,09,-3,04
;;;	even
;------------------------------------------------------------------------------
banepat:
	dc.w	banevsp00-banepat
	dc.w	banevsp01-banepat
	dc.w	banevsp02-banepat
	dc.w	banehsp00-banepat
	dc.w	banehsp01-banepat
	dc.w	banehsp02-banepat
	dc.w	banevsp03-banepat
	dc.w	bane45sp00-banepat
	dc.w	bane45sp01-banepat
	dc.w	bane45sp02-banepat
	dc.w	bane45sp03-banepat

banepat2:
	dc.w	banevsp00-banepat2
	dc.w	banevsp01-banepat2
	dc.w	banevsp02-banepat2
	dc.w	banehsp00-banepat2
	dc.w	banehsp01-banepat2
	dc.w	banehsp02-banepat2
	dc.w	banevsp03-banepat2
	dc.w	bane45sp00c-banepat2
	dc.w	bane45sp01c-banepat2
	dc.w	bane45sp02c-banepat2
	dc.w	bane45sp03c-banepat2

banevsp00:
; VANE_V1          Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f0,$0d,$0000,$f0
; BANE_V2          Hsize 016 Vsize 016
	spno	$00,$05,$0008,$f8

banevsp01:
; VANE_V1          Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0000,$f0

banevsp02:
; VANE_V1          Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$e0,$0d,$0000,$f0
; BANE_V3          Hsize 016 Vsize 032
	spno	$f0,$07,$000c,$f8


banehsp00:
; BANE_H1          Hsize 008 Vsize 032
	dc.b	$00,$02

	spno	$f0,$03,$0000,$00
; BANE_H2          Hsize 008 Vsize 016
	spno	$f8,$01,$0004,$f8

banehsp01:
; BANE_H1          Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$0000,$f8

banehsp02:
; BANE_H1          Hsize 008 Vsize 032
	dc.b	$00,$02

	spno	$f0,$03,$0000,$10
; BANE_H3          Hsize 024 Vsize 016
	spno	$f8,$09,$0006,$f8



banevsp03:
; VANE_V1          Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$00,$0d,$1000,$f0
; BANE_V2          Hsize 016 Vsize 016
	spno	$f0,$05,$1008,$f8



bane45sp00:
; BANE_45?1        Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$0d,$0000,$f0
	spno	$00,$05,$0008,$00
; BANE_45?2        Hsize 016 Vsize 016
	spno	$fb,$05,$000c,$f6
; 45_DAI           Hsize 016 Vsize 016
	spno	$00,$05,$201c,$f0

bane45sp01:
; BANE_45?1        Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0+6,$0d,$0000,$f0-6
	spno	$00+6,$05,$0008,$00-6
; 45_DAI           Hsize 016 Vsize 016
	spno	$00,$05,$201c,$f0

bane45sp02:
; BANE_45?1        Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$e6,$0d,$0000,$fb
	spno	$f6,$05,$0008,$0b
; BANE_45?3        Hsize 024 Vsize 032
	spno	$f3,$0b,$0010,$f6
; 45_DAI           Hsize 016 Vsize 016
	spno	$00,$05,$201c,$f0


bane45sp03:
; BANE_45?1        Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$00,$0d,$1000,$f0
	spno	$f0,$05,$1008,$00
; BANE_45?2        Hsize 016 Vsize 016
	spno	$f5,$05,$100c,$f6
; 45_DAI           Hsize 016 Vsize 016
	spno	$f0,$05,$301c,$f0

bane45sp00c:
; BANE_45?1        Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$0d,$0000,$f0
	spno	$00,$05,$0008,$00
; BANE_45?2        Hsize 016 Vsize 016
	spno	$fb,$05,$000c,$f6
; 45_DAI           Hsize 016 Vsize 016
	spno	$00,$05,$001c,$f0

bane45sp01c:
; BANE_45?1        Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0+6,$0d,$0000,$f0-6
	spno	$00+6,$05,$0008,$00-6
; 45_DAI           Hsize 016 Vsize 016
	spno	$00,$05,$001c,$f0

bane45sp02c:
; BANE_45?1        Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$e6,$0d,$0000,$fb
	spno	$f6,$05,$0008,$0b
; BANE_45?3        Hsize 024 Vsize 032
	spno	$f3,$0b,$0010,$f6
; 45_DAI           Hsize 016 Vsize 016
	spno	$00,$05,$001c,$f0


bane45sp03c:
; BANE_45?1        Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$00,$0d,$1000,$f0
	spno	$f0,$05,$1008,$00
; BANE_45?2        Hsize 016 Vsize 016
	spno	$f5,$05,$100c,$f6
; 45_DAI           Hsize 016 Vsize 016
	spno	$f0,$05,$101c,$f0

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
