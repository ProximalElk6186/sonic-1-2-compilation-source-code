;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	ita0c,ita0cpat
	xref	frameout,patchg,actwkchk,frameoutchk,dualmodesub
	xref	actionsub,soundset,atan,sinset,scoreups

ita0cflag	equ	$30


jumpflag	equ	$3c		;1: jumpflag

ita0cjump	equ	$0700
;------------------------------------------------------------------------------
ita0c:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ita0c_move_tbl(pc,d0.w),d1
	jmp	ita0c_move_tbl(pc,d1.w)
ita0c_move_tbl:
	dc.w	ita0cinit-ita0c_move_tbl
	dc.w	ita0cmove-ita0c_move_tbl
	dc.w	ita0cmove2-ita0c_move_tbl
ita0cinit:
	addq.b	#word,r_no0(a0)
	move.l	#ita0cpat,patbase(a0)
	move.w	#$43e6,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	#23+$c0,colino(a0)
	move.b	userflag(a0),d0
	rol.b	#2,d0
	andi.b	#$03,d0
	move.b	d0,mstno(a0)
ita0cmove:
	move.b	colicnt(a0),d0
	bne.w	?jmp
	tst.w	ita0cflag(a0)
	beq.b	?end
?jmp:
	lea	ita0cflag(a0),a4
	tst.b	(a4)
	beq.b	?jump000
	subq.b	#1,(a4)
	bra.b	?jump00
?jump000:
	lea	playerwk,a1
	bclr.b	#0,colicnt(a0)
	beq.b	?jump00
	bsr.b	?sub
?jump00:
	addq.w	#1,a4
	tst.b	(a4)
	beq.b	?jump001
	subq.b	#1,(a4)
	bra.b	?jump01
?jump001:
	lea	playerwk2,a1
	bclr.b	#1,colicnt(a0)
	beq.b	?jump01
	bsr.b	?sub
?jump01:
	clr.b	colicnt(a0)
?end:
	lea	ita0cchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?sub:
	move.b	patno(a0),d0
	subq.b	#3,d0
	beq.b	?xdirec
	bcc.b	?direc
	addq.b	#3,d0
	bne.b	?direc
?xdirec:
	move.b	#3,mstno(a0)
*	move.w	yspeed(a1),d0
	move.w	#-ita0cjump,yspeed(a1)
*	tst.w	d0
	move.w	yposi(a0),d2
	sub.w	yposi(a1),d2
	bpl.b	?xdirec2
	neg.w	yspeed(a1)
?xdirec2:
	bra.w	?sub2
?direc:
	subq.b	#1,d0
	bne.b	?ydirec
?bdirec:
	move.b	#4,mstno(a0)
	move.w	#$20,d3
	btst.b	#cd_right,cddat(a0)
	bne.b	?bdirec0
	move.w	#$60,d3
?bdirec0:
	move.w	xspeed(a1),d1
	move.w	yspeed(a1),d2
	jsr	atan
	sub.w	d3,d0

	move.w	d0,d1
	bpl.b	?bdirec2
	neg.w	d1
?bdirec2:
	neg.w	d0
	add.w	d3,d0
	cmpi.b	#$40,d1
	bcc.b	?bdirec3
	cmpi.b	#$38,d1
	bcs.b	?bdirec5
	move.w	d3,d0
	bra.b	?bdirec5
?bdirec3:
	subi.w	#$80,d1
	neg.w	d1
	cmpi.b	#$38,d1
	bcs.b	?bdirec5
	move.w	d3,d0
	addi.w	#$80,d0
?bdirec5:
	jsr	sinset
	muls	#-ita0cjump,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a1)
	muls	#-ita0cjump,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a1)

	ifnz	0
	move.w	xposi(a0),d1
	move.w	yposi(a0),d2
	sub.w	xposi(a1),d1
	sub.w	yposi(a1),d2
	jsr	atan
	move.b	d0,d1
*	bpl.b	?bdirec2
*	neg.b	d1
*	subi.b	#$40,d1
*?bdirec2:
	subi.b	#$18,d1
	cmpi.b	#$10,d1
	bcc.b	?bdirec3
	addi.b	#$40,d0
	cmpi.b	#$08,d1
	bcc.b	?bdirec3
	subi.b	#$80,d0
?bdirec3:
	neg.b	d0
	addi.b	#$c0,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?bdirec4
	subi.b	#$80,d0
	neg.b	d0
?bdirec4:
	jsr	sinset
	muls	#-ita0cjump,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a1)
	muls	#-ita0cjump,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a1)
	endif

	bra.b	?sub2
?ydirec:
	move.b	#5,mstno(a0)
	move.w	#-ita0cjump,xspeed(a1)
	move.w	xposi(a0),d2
	sub.w	xposi(a1),d2
	bpl.b	?ydirec2
	neg.w	xspeed(a1)
?ydirec2:
?sub2:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_ballj,cddat(a1)
	bclr.b	#cd_push,cddat(a1)
	clr.b	jumpflag(a1)
	move.w	#$d8,d0
	jsr	soundset
*	lea	flagworkcnt,a2
*	moveq	#0,d0
*	move.b	cdsts(a0),d0
*	beq.b	?jump
*	cmpi.b	#10+$80,2(a2,d0.w)
*	bcc.b	?jump2
*	addq.b	#1,2(a2,d0.w)
*?jump:
	movea.w	a1,a3			;scoreups use
	moveq	#4,d3			;10 ten patno
	moveq	#10/10,d0		;10 ten 
	subi.w	#$2000,sproffset(a0)
	bcc.b	?jump3
	addi.w	#$2000,sproffset(a0)
	move.b	#word*2,r_no0(a0)
	lea	ita0cwk,a1
	move.b	userflag(a0),d1
	andi.w	#$3f,d1
	lea	(a1,d1.w),a1
	addq.b	#1,(a1)
	cmpi.b	#3,(a1)
	bcs.b	?jump3
	moveq	#2,d3			;500 ten patno
	moveq	#500/10,d0		;500 ten
?jump3:
	jsr	scoreups
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#tensuu_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	d3,patno(a1)
?worknai:
?jump2:
	move.b	#4,(a4)			;timer 4 frame wait (no colition timer)
	rts
ita0cmove2:
	lea	ita0cchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	cmpi.b	#3,mstno(a0)
	bcs.w	frameout_	;@@@	bcs.w	frameout
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
frameout_:			;@@@
	jmp	frameout	;@@@
;------------------------------------------------------------------------------
ita0cchg:
	dc.w	ita0cchg0-ita0cchg,ita0cchg1-ita0cchg
	dc.w	ita0cchg2-ita0cchg,ita0cchg3-ita0cchg
	dc.w	ita0cchg4-ita0cchg,ita0cchg5-ita0cchg
ita0cchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
ita0cchg1:
	dc.b	16-1	;timer
	dc.b	01,-1
ita0cchg2:
	dc.b	16-1	;timer
	dc.b	02,-1
ita0cchg3:
	dc.b	04-1	;timer
	dc.b	03,00,03,-3,00
ita0cchg4:
	dc.b	04-1	;timer
	dc.b	04,01,04,-3,01
ita0cchg5:
	dc.b	04-1	;timer
	dc.b	05,02,05,-3,02
;;;	even
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
ita0cpat:
	dc.w	ita0csp00-ita0cpat
	dc.w	ita0csp01-ita0cpat
	dc.w	ita0csp02-ita0cpat
	dc.w	ita0csp03-ita0cpat
	dc.w	ita0csp04-ita0cpat
	dc.w	ita0csp05-ita0cpat
ita0csp00:
; ITA_1            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8,$0d,$0000,$f0

ita0csp01:
; ITA_2            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0008,$f4

ita0csp02:
; ITA_3            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0014,$f8

ita0csp03:
; ITA_1            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8+2,$0d,$0000,$f0

ita0csp04:
; ITA_2            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0+2,$0b,$0008,$f4-2

ita0csp05:
; ITA_3            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0014,$f8-2

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
