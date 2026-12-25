;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	fjump,fjumppat
	xref	frameout,frameout2,speedset2,dualmodesub,atariridesub2
	xref	actionsub,atariridesub,patchg,soundset,atariridesub3,atariridesub_t2

speed_m		equ	$30

direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer

auto_framein	equ	2*2
;------------------------------------------------------------------------------
;userflag	nnnnabjs
;------------------------------------------------------------------------------
fjump:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fjump_move_tbl(pc,d0.w),d1
	jsr	fjump_move_tbl(pc,d1.w)
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	jmp	actionsub	;@@@	bra.w	actionsub
?frameoutd:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
	jmp	actionsub	;@@@	bra.w	actionsub
frameout_:			;@@@
	jmp	frameout	;@@@

fjump_move_tbl:
	dc.w	fjumpinit-fjump_move_tbl
	dc.w	fjumpmove-fjump_move_tbl
fjumptbl:
	dc.w	-$1000	;0:
	dc.w	-$0a80	;2:
fjumpinit:
	addq.b	#word,r_no0(a0)
	move.l	#fjumppat,patbase(a0)
	move.w	#$03e0,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	userflag(a0),d0
	andi.w	#$02,d0
	move.w	fjumptbl(pc,d0.w),speed_m(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
fjumpmove:
	cmpi.b	#1,patno(a0)
	beq.b	?jump2

	move.w	#($20+22)/2,d1
	move.w	#$10/2,d2
	move.w	#$10,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	bsr.w	?sub
?jump:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	btst.b	#cd_rideon2,cddat(a0)
	beq.b	?jump2
	bsr.b	?sub
?jump2:
	move.w	xposi(a0),d4
	move.w	d4,d5
	subi.w	#$10,d4
	addi.w	#$10,d5

	move.w	yposi(a0),d2
	move.w	d2,d3
	addi.w	#$30,d3

	move.w	playerwk+xposi,d0
	cmp.w	d4,d0
	bcs.b	?jump20
	cmp.w	d5,d0
	bcc.b	?jump20
	move.w	playerwk+yposi,d0
	cmp.w	d2,d0
	bcs.b	?jump20
	cmp.w	d3,d0
	bcc.b	?jump20
	cmpi.b	#$02,mstno+1(a0)
	beq.b	?jump20
	move.b	#$02,mstno(a0)
?jump20:
	move.w	playerwk2+xposi,d0
	cmp.w	d4,d0
	bcs.b	?jump21
	cmp.w	d5,d0
	bcc.b	?jump21
	move.w	playerwk2+yposi,d0
	cmp.w	d2,d0
	bcs.b	?jump21
	cmp.w	d3,d0
	bcc.b	?jump21
	cmpi.w	#auto_framein,automode
	beq.w	?jump21
	cmpi.b	#$03,mstno+1(a0)
	beq.b	?jump21
	move.b	#$03,mstno(a0)
?jump21:
	lea	fjumpchg,a1
	jmp	patchg	;@@@	bra.w	patchg
	rts
?sub:
	move.w	#$0100,mstno(a0)
	addq.w	#4,yposi(a1)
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

;------------------------------------------------------------------------------
fjumpchg:
	dc.w	fjumpchg0-fjumpchg,fjumpchg1-fjumpchg
	dc.w	fjumpchg2-fjumpchg,fjumpchg3-fjumpchg
fjumpchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
fjumpchg1:
	dc.b	01-1	;timer
	dc.b	03,-3,00
fjumpchg2:
fjumpchg3:
	dc.b	06-1	;timer
	dc.b	01,02,02,02,04,-3,00
;;;	even
;------------------------------------------------------------------------------
fjumppat:
	dc.w	fjumpsp00-fjumppat
	dc.w	fjumpsp01-fjumppat
	dc.w	fjumpsp02-fjumppat
	dc.w	fjumpsp03-fjumppat
	dc.w	fjumpsp04-fjumppat
fjumpsp00:
; 1                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0d,$0000,$f0

fjumpsp01:
fjumpsp04:
; 2                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$e0,$07,$0008,$f0
	spno	$e0,$07,$0808,$00

fjumpsp02:
; 3                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$e0,$07,$0010,$f0
	spno	$e0,$07,$0810,$00

fjumpsp03:
; 4                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0d,$0018,$f0

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
