;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	dash,dash0dpat
	xref	frameout,dualmodesub,frameoutchk
	xref	actionsub,soundset

*	globals	on

speed_m		equ	$30

falltimer	equ	$2e		;2: fall timer
;------------------------------------------------------------------------------
dash:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	dash_move_tbl(pc,d0.w),d1
	jmp	dash_move_tbl(pc,d1.w)
dash_move_tbl:
	dc.w	dashinit-dash_move_tbl
	dc.w	dashmove-dash_move_tbl
dashtbl:
	dc.w	$1000	;0:
	dc.w	$0a00	;2:
dashinit:
	addq.b	#word,r_no0(a0)
	move.l	#dash0dpat,patbase(a0)
	move.w	#$e39c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#1,sprpri(a0)

	move.b	userflag(a0),d0
	andi.w	#$02,d0
	move.w	dashtbl(pc,d0.w),speed_m(a0)
dashmove:
	move.b	gametimer+1,d0
	andi.b	#2,d0
	move.b	d0,patno(a0)

	move.w	xposi(a0),d0
	move.w	d0,d1
	subi.w	#$10,d0
	addi.w	#$10,d1
	move.w	yposi(a0),d2
	move.w	d2,d3
	subi.w	#$10,d2
	addi.w	#$10,d3

	lea	playerwk,a1
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump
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
	bsr.w	dashsub
	move.w	(sp)+,d0
?jump:
	lea	playerwk2,a1
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump2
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
	bsr.w	dashsub
?jump2:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

dashsub:
	move.w	xspeed(a1),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump1
	neg.w	d0
?jump1:
	cmpi.w	#$1000,d0
	bge.b	?jump7

	move.w	speed_m(a0),xspeed(a1)
	bclr.b	#cd_right,cddat(a1)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump2
	bset.b	#cd_right,cddat(a1)
	neg.w	xspeed(a1)
?jump2:
	move.w	#1*15,falltimer(a1)
	move.w	xspeed(a1),mspeed(a1)

	ifnz	0
	move.b	userflag(a0),d0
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
	endif

*	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push2,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
?jump7:
	move.w	#$cc,d0
	jmp	soundset

;------------------------------------------------------------------------------
dash0dpat:
	dc.w	dash0dsp00-dash0dpat
	dc.w	dash0dsp00-dash0dpat
	dc.w	dash0dsp01-dash0dpat
dash0dsp00:
; DASH             Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$0000,$e8
	spno	$f8,$05,$0000,$08

dash0dsp01:
	dc.b	$00,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
