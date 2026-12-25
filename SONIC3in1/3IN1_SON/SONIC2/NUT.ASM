;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	nut,nutpat
	xref	frameoutchk,frameoutchkx,actwkchk2,speedset2,emycol_d
	xref	actionsub,atariridesub,soundset,dualmodesub

nutflag		equ	$2f
xposi_m		equ	$30
yposi_m		equ	$32
movedirec	equ	$34		;2:
length		equ	$36

nut_mode	equ	$38		;1:
nut_mode2	equ	$3c		;1:

moveflag	equ	$01		;1:

;------------------------------------------------------------------------------
nut:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	nut_move_tbl(pc,d0.w),d1
	jmp	nut_move_tbl(pc,d1.w)
nut_move_tbl:
	dc.w	nutinit-nut_move_tbl
	dc.w	nutmove-nut_move_tbl
	dc.w	nutdown-nut_move_tbl
	dc.w	nutmove0-nut_move_tbl
nutinit:
	addq.b	#word,r_no0(a0)
	move.l	#nutpat,patbase(a0)
	move.w	#$2500,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#$18/2-1,sprvs(a0)
	move.b	#4,sprpri(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	userflag(a0),d0
	andi.w	#$7f,d0
	lsl.w	#3,d0
	move.w	d0,length(a0)
nutmove:
	lea	playerwk,a1
	lea	nut_mode(a0),a4
	moveq	#cd_rideon,d6
	bsr.b	nutsub
	lea	playerwk2,a1
	lea	nut_mode2(a0),a4
	moveq	#cd_rideon2,d6
	bsr.b	nutsub
nutmove0:
	andi.w	#$7ff,yposi(a0)
	move.w	#($40+22)/2,d1
	move.w	#$18/2,d2
	move.w	#$0d,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
nutsub:
	btst.b	d6,cddat(a0)
	bne.b	?jump
*	tst.b	nutflag(a0)
*	bne.b	?jump
	clr.b	(a4)
?jump:
	moveq	#0,d0
	move.b	(a4),d0
	move.w	nutmove_tbl(pc,d0.w),d0
	jmp	nutmove_tbl(pc,d0.w)
nutmove_tbl:
	dc.w	nutmove1-nutmove_tbl
	dc.w	nutmove2-nutmove_tbl
	dc.w	nutmove3-nutmove_tbl
nutmove1:
*rideon check
	btst.b	d6,cddat(a0)
	bne.b	?jump
	rts
?jump:
	addq.b	#word,(a4)
	move.b	#0,moveflag(a4)
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcc.b	?jump2
	move.b	#1,moveflag(a4)
?jump2:
*	rts
nutmove2:
*center check
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	tst.b	moveflag(a4)
	beq.b	?jump
	addi.w	#$10-1,d0
?jump:
	cmpi.w	#$10,d0
	bcc.b	?end
	move.w	xposi(a0),xposi(a1)
	addq.b	#word,(a4)
?end:
	rts
nutmove3:
*nut move
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	bcc.b	?right
?left:
*nut down move
*	tst.b	nutflag(a0)
*	beq.b	?jump
*	clr.b	(a4)
*	rts
*?jump:
	add.w	d0,movedirec(a0)
	move.w	xposi(a0),xposi(a1)
	move.w	movedirec(a0),d0
	asr.w	#3,d0
	move.w	d0,d1
	asr.w	#1,d0
	andi.w	#$3,d0
	move.b	d0,patno(a0)
	neg.w	d1
	add.w	yposi_m(a0),d1
	move.w	d1,yposi(a0)
	sub.w	yposi_m(a0),d1
	move.w	length(a0),d0
	cmp.w	d0,d1
	blt.b	?jump2		;x>y
	move.w	d0,d1
	add.w	yposi_m(a0),d1
	move.w	d1,yposi(a0)
	lsl.w	#3,d0
	neg.w	d0
	move.w	d0,movedirec(a0)
	move.b	#0,patno(a0)
	tst.b	userflag(a0)
	bmi.b	?jump1
	clr.b	(a4)
*	move.b	#1,nutflag(a0)
	rts
?jump1:
	move.b	#word*2,r_no0(a0)
?jump2:
	rts

?right:
*nut up move
	add.w	d0,movedirec(a0)
	move.w	xposi(a0),xposi(a1)
	move.w	movedirec(a0),d0
	asr.w	#3,d0
	move.w	d0,d1
	asr.w	#1,d0
	andi.w	#$3,d0
	move.b	d0,patno(a0)
	neg.w	d1
	add.w	yposi_m(a0),d1
	move.w	d1,yposi(a0)
*	clr.b	nutflag(a0)
	rts

nutdown:
*nut fall down
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0038,yspeed(a0)
	jsr	emycol_d	;@@@	bsr.w	emycol_d
	tst.w	d1
	bpl.w	?jump2
	add.w	d1,yposi(a0)
	andi.w	#$7ff,yposi(a0)
	clr.w	yspeed(a0)
	addq.b	#word,r_no0(a0)
?jump2:
	bra.w	nutmove0

;------------------------------------------------------------------------------
nutpat:
	dc.w	nutsp00-nutpat
	dc.w	nutsp01-nutpat
	dc.w	nutsp02-nutpat
	dc.w	nutsp03-nutpat
nutsp00:
; NUT01            Hsize 064 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0e,$0000,$e0
	spno	$f4,$0e,$000c,$00

nutsp01:
; NUT02            Hsize 064 Vsize 024
	dc.b	$00,$03

	spno	$f4,$0a,$0003,$e0
	spno	$f4,$0e,$000c,$f8
	spno	$f4,$02,$0809,$18

nutsp02:
; NUT03            Hsize 064 Vsize 024
	dc.b	$00,$03

	spno	$f4,$06,$0024,$e0
	spno	$f4,$0e,$002a,$f0
	spno	$f4,$06,$0018,$10

nutsp03:
; NUT04            Hsize 064 Vsize 024
	dc.b	$00,$03

	spno	$f4,$02,$0027,$e0
	spno	$f4,$0e,$0018,$e8
	spno	$f4,$0a,$082d,$08

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
