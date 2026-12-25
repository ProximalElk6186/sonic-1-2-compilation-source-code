;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	door,door0bpat,door07,door07pat
	xref	frameout,frameout2,speedset2
	xref	actionsub,actwkchk2
	xref	frameoutchk,patchg,atariridesub,dualmodesub

*	globals	on

yoffset		equ	$30		;2:
yposi_m		equ	$32		;2:
actwkadr	equ	$34		;4:
xposi_l		equ	$38		;2:
xposi_r		equ	$3a		;2:

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
door:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	door_move_tbl(pc,d0.w),d1
	jmp	door_move_tbl(pc,d1.w)
door_move_tbl:
	dc.w	doorinit-door_move_tbl
	dc.w	doormove-door_move_tbl
doorinit:
	addq.b	#word,r_no0(a0)
	move.l	#door0bpat,patbase(a0)
	move.w	#$4000,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$a0/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
doormove:
	tst.b	r_no1(a0)
	bne.b	?downmove
?upmove:
	addq.w	#1,yoffset(a0)
	cmpi.w	#12*8,yoffset(a0)
	bne.b	?jump3
	move.b	#word,r_no1(a0)
	bra.b	?jump3
?downmove:
	subq.w	#8,yoffset(a0)
	bhi.b	?jump3
	move.w	#0,yoffset(a0)
	move.b	#0,r_no1(a0)
?jump3:
	move.w	yposi_m(a0),d0
	sub.w	yoffset(a0),d0
	move.w	d0,yposi(a0)

	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$80/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	bra.w	frameoutchk
;------------------------------------------------------------------------------
door0bpat:
	dc.w	door0bsp00-door0bpat
door0bsp00:
; DOOR             Hsize 032 Vsize 160
	dc.b	$00,$06

	spno	$b0,$09,$001a,$f0
	spno	$c0,$0f,$0020,$f0
	spno	$e0,$0f,$0030,$f0
	spno	$00,$0f,$1030,$f0
	spno	$20,$0f,$1020,$f0
	spno	$40,$09,$101a,$f0

;------------------------------------------------------------------------------
	ifnz	0
door0dpat:
	dc.w	door0dsp00-door0dpat
door0dsp00:
; DOOR             Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$0000,$f8
	endif
;------------------------------------------------------------------------------
door07:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	door07_move_tbl(pc,d0.w),d1
	jmp	door07_move_tbl(pc,d1.w)
door07_move_tbl:
	dc.w	door07init-door07_move_tbl
	dc.w	door07move-door07_move_tbl
door07init:
	addq.b	#word,r_no0(a0)
	move.l	#door07pat,patbase(a0)
	move.w	#$2426,sproffset(a0)
	move.b	#$10/2,sprhsize(a0)
	cmpi.b	#$04,stageno
	beq.b	?jump0
	cmpi.b	#$05,stageno
	bne.b	?jump
?jump0:
	move.w	#$6000,sproffset(a0)
	move.b	#$18/2,sprhsize(a0)
?jump:
	cmpi.b	#$0d,stageno
	bne.b	?jump1
	move.w	#$2394,sproffset(a0)
	move.b	#$10/2,sprhsize(a0)
?jump1:
*** yama ******************************************************************
	cmpi.b	#$0e,stageno
	bne.b	?jump10
	move.w	#$2328,sproffset(a0)
	move.b	#$10/2,sprhsize(a0)
?jump10
*********************************************************************************

	cmpi.b	#$0f,stageno
	bne.b	?jump2
	move.w	#$23f8,sproffset(a0)
	move.b	#$10/2,sprhsize(a0)
?jump2:
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	userflag(a0),patno(a0)

	move.w	xposi(a0),d2
	move.w	d2,d3
	subi.w	#$200,d2
	addi.w	#$18,d3
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump3
	subi.w	#$18-$200,d2
	addi.w	#$200-$18,d3
?jump3:
	move.w	d2,xposi_l(a0)
	move.w	d3,xposi_r(a0)
door07move:
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump0
	move.w	xposi_l(a0),d2
	move.w	xposi(a0),d3
	tst.b	r_no1(a0)
	beq.b	?jump00
	move.w	xposi_r(a0),d3
	bra.b	?jump00
?jump0:
	move.w	xposi(a0),d2
	move.w	xposi_r(a0),d3
	tst.b	r_no1(a0)
	beq.b	?jump00
	move.w	xposi_l(a0),d2
?jump00:
	move.w	yposi_m(a0),d4
	move.w	d4,d5
	subi.w	#$20,d4
	addi.w	#$20,d5
	move.b	#0,r_no1(a0)
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
	bsr.b	?sub

	tst.b	r_no1(a0)
	beq.b	?downmove
?upmove:
	cmpi.w	#$40,yoffset(a0)
	beq.b	?end
	addq.w	#8,yoffset(a0)
	bra.b	?jump3
?downmove:
	tst.w	yoffset(a0)
	beq.b	?end
	subq.w	#8,yoffset(a0)
?jump3:
	move.w	yposi_m(a0),d0
	sub.w	yoffset(a0),d0
	move.w	d0,yposi(a0)
?end:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$40/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	bra.w	frameoutchk
?sub:
	move.w	xposi(a1),d0
	cmp.w	d2,d0
*** yama ************************************************************************
*	bcs.b	?jump
	blt.w	?jump
*********************************************************************************
	cmp.w	d3,d0
	bcc.w	?jump
	move.w	yposi(a1),d0
	cmp.w	d4,d0
	bcs.w	?jump
	cmp.w	d5,d0
	bcc.w	?jump
	tst.b	playerflag(a1)
	bmi.b	?jump
	move.b	#word,r_no1(a0)
?jump:
	rts

;------------------------------------------------------------------------------
door07pat:
	dc.w	door07sp00-door07pat
	dc.w	door04sp00-door07pat
	dc.w	door0dsp00-door07pat
	dc.w	door0fsp00-door07pat
door07sp00:
; DOOR             Hsize 016 Vsize 064
	dc.b	$00,$04

	spno	$e0,$05,$0000,$f8
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8
	spno	$10,$05,$0000,$f8

door04sp00:
; VDOOR.DS         Hsize 024 Vsize 064
	dc.b	$00,$02

	spno	$e0,$0b,$005f,$f4
	spno	$00,$0b,$005f,$f4

door0dsp00:
; DOOR             Hsize 016 Vsize 064
	dc.b	$00,$02

	spno	$e0,$07,$0000,$f8
	spno	$00,$07,$0000,$f8

door0fsp00:
; DOOR             Hsize 016 Vsize 064
	dc.b	$00,$02

	spno	$e0,$07,$0000,$f8
	spno	$00,$07,$0000,$f8

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

	lea	doorchg,a1
	bsr.w	patchg

	tst.b	patno(a0)
	bne.b	?jump3
	move.w	#($0c+22)/2,d1
	move.w	#$40/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
?jump3:
;------------------------------------------------------------------------------
doorchg:
	dc.w	doorchg0-doorchg,doorchg1-doorchg
doorchg0:
	dc.b	01-1	;timer
	dc.b	08,07,06,05,04,03,02,01,00,-2,01
doorchg1:
	dc.b	01-1	;timer
	dc.b	00,01,02,03,04,05,06,07,08,-2,01
;;;	even
;------------------------------------------------------------------------------
