;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	cork,corkpat
	xref	frameout,speedset2,soundset,speedset,frameoutchk,dualmodesub
	xref	actionsub,atariridesub,actwkchk2,actionsub2,breakgosub,scoreup
	xref	frameoutchkn,terminalspdset

speed_m		equ	$30
mstno_stk	equ	$32
mstno_stk2	equ	$33
yspeed_stk	equ	$34
yspeed_stk2	equ	$36
emyscorecnt_stk	equ	$38

cork_mode	equ	$2c		;1:
cork_mode2	equ	$36		;1:

moveflag	equ	$01		;1:
movetimer	equ	$02		;2:
movecnt		equ	$04		;2:
moveadr		equ	$06		;4:

playerflag	equ	$2a		;1: playerflag
rideactwkno	equ	$3d		;1: ride action work no

auto_framein	equ	2*2
;------------------------------------------------------------------------------
cork:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	cork_move_tbl(pc,d0.w),d1
	jmp	cork_move_tbl(pc,d1.w)
cork_move_tbl:
	dc.w	corkinit-cork_move_tbl
	dc.w	corkmove-cork_move_tbl
	dc.w	corkmove2-cork_move_tbl
	dc.w	corkmove3-cork_move_tbl
corkinit:
	addq.b	#word,r_no0(a0)
	move.l	#corkpat,patbase(a0)
	move.w	#$6332,sproffset(a0)
	tst.b	userflag(a0)
	beq.b	?jump
	move.w	#$63ff,sproffset(a0)
	move.b	#2,patno(a0)
?jump:
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	bset.b	#7,cddat(a0)
	move.b	#4,sprpri(a0)
corkmove:
	move.b	playerwk+mstno,mstno_stk(a0)
	move.b	playerwk2+mstno,mstno_stk2(a0)
	move.w	playerwk+yspeed,yspeed_stk(a0)
	move.w	playerwk2+yspeed,yspeed_stk2(a0)

	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	bne.b	?jump
?end:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?jump:
	cmpi.b	#$18,d0
	bne.b	?jump1
;1p&2p
	cmpi.b	#2,mstno_stk(a0)
	beq.b	?jump0
	cmpi.b	#2,mstno_stk2(a0)
	bne.b	?end
?jump0:
	lea	playerwk,a1
	move.b	mstno_stk(a0),d0
	move.w	yspeed_stk(a0),d1
	bsr.b	?sub2
	lea	playerwk2,a1
	move.b	mstno_stk2(a0),d0
	move.w	yspeed_stk2(a0),d1
	bsr.b	?sub2
	bra.w	?jump3
?jump1:
	move.b	d0,d1
	andi.b	#$08,d1
	beq.b	?jump2
;1p
	cmpi.b	#2,mstno_stk(a0)
	bne.b	?end
	lea	playerwk,a1
	move.w	yspeed_stk(a0),d1
	bsr.b	?sub
	bra.b	?jump3
?sub2:
	cmpi.b	#2,d0
	bne.b	?sub1
?sub:
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
	move.w	d1,yspeed(a1)
?sub1:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	rts
?jump2:
	andi.b	#$10,d0
	beq.w	?end
;2p
	cmpi.b	#2,mstno_stk2(a0)
	bne.w	?end
	lea	playerwk2,a1
	move.w	yspeed_stk2(a0),d1
	bsr.b	?sub
?jump3:
	andi.b	#$e7,cddat(a0)

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	moveq	#0,d0
	move.w	#$2c/4-1,d1
?loop:
	move.l	(a0,d0.w),(a1,d0.w)
	addq.w	#4,d0
	dbra	d1,?loop
	move.b	#word*3,r_no0(a1)
?worknai:
	lea	corkspdtbl,a4
	addq.b	#1,patno(a0)
	moveq	#16-1,d1
	move.w	#$18,d2
	jsr	breakgosub	;@@@	bsr.w	breakgosub
corkmove2:
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	tst.b	actflg(a0)
	bpl.w	frameout_	;@@@	bpl.w	frameout
	jmp	actionsub	;@@@	bra.w	actionsub
corkmove3:
	lea	playerwk,a1
	lea	cork_mode(a0),a4
	bsr.b	?sub
	lea	playerwk2,a1
	lea	cork_mode2(a0),a4
	bsr.b	?sub
	move.b	cork_mode(a0),d0
	add.b	cork_mode2(a0),d0
	beq.w	frameoutchkn_	;@@@	beq.w	frameoutchkn
	rts
?sub:
	moveq	#0,d0
	move.b	(a4),d0
	move.w	corkmove_tbl(pc,d0.w),d0
	jmp	corkmove_tbl(pc,d0.w)
corkmove_tbl:
	dc.w	corkmove00-corkmove_tbl
	dc.w	corkmove01-corkmove_tbl
corkmove00:
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addi.w	#$10,d0
	cmpi.w	#$20,d0
	bcc.w	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	tst.b	userflag(a0)
	beq.b	?jump0
	addi.w	#$10,d1
?jump0:
	cmpi.w	#$20/2,d1
	bcc.w	?end
	cmpa.w	#playerwk2.and.$ffff,a1	;@@@	cmpa.w	#playerwk2,a1
	bne.b	?jump00
	cmpi.w	#auto_framein,automode
	beq.w	?end
?jump00

	addq.b	#word,(a4)
	move.b	#$81,playerflag(a1)
	move.b	#2,mstno(a1)
	move.w	#$800,mspeed(a1)
	tst.b	userflag(a0)
	beq.b	?jump
	move.w	xposi(a0),xposi(a1)
	move.w	#$000,xspeed(a1)
	move.w	#-$800,yspeed(a1)
	bra.b	?jump2
?jump:
	move.w	yposi(a0),yposi(a1)
	move.w	#$800,xspeed(a1)
	move.w	#$000,yspeed(a1)
?jump2:
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bset.b	#cd_rideon,cddat(a1)
	move.w	a0,d0
	subi.w	#actwk&$ffff,d0
	lsr.w	#6,d0
	andi.w	#$007f,d0
	move.b	d0,rideactwkno(a1)

	move.w	#$be,d0
	jsr	soundset
?end:
	rts

corkmove01:
	tst.b	actflg(a1)
	bmi.b	?jump
	move.b	#$00,playerflag(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#0,(a4)
	rts
?jump:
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

corkspdtbl:
	dc.w	-$200*2,-$200*2,-$100*2,-$200*2,$0100*2,-$200*2,$0200*2,-$200*2
	dc.w	-$1e0*2,-$100*2,-$0e0*2,-$100*2,$00e0*2,-$100*2,$01e0*2,-$100*2
	dc.w	-$1c0*2,$0100*2,-$0c0*2,$0100*2,$00c0*2,$0100*2,$01c0*2,$0100*2
	dc.w	-$1a0*2,$0200*2,-$0a0*2,$0200*2,$00a0*2,$0200*2,$01a0*2,$0200*2

;------------------------------------------------------------------------------
corkpat:
	dc.w	corksp00-corkpat
	dc.w	corksp01-corkpat
	dc.w	corksp02-corkpat
	dc.w	corksp03-corkpat
corksp00:
; CORK             Hsize 008 Vsize 032
	dc.b	$00,$04

	spno	$f0,$03,$0000,$f0
	spno	$f0,$03,$0000,$f8
	spno	$f0,$03,$0000,$00
	spno	$f0,$03,$0000,$08

corksp01:
; CORK             Hsize 008 Vsize 032
	dc.b	$00,$10

	spno	$f0,$00,$0000,$f0
	spno	$f0,$00,$0000,$f8
	spno	$f0,$00,$0000,$00
	spno	$f0,$00,$0000,$08

	spno	$f8,$00,$0001,$f0
	spno	$f8,$00,$0001,$f8
	spno	$f8,$00,$0001,$00
	spno	$f8,$00,$0001,$08

	spno	$00,$00,$0002,$f0
	spno	$00,$00,$0002,$f8
	spno	$00,$00,$0002,$00
	spno	$00,$00,$0002,$08

	spno	$08,$00,$0003,$f0
	spno	$08,$00,$0003,$f8
	spno	$08,$00,$0003,$00
	spno	$08,$00,$0003,$08

corksp02:
; CORK_V           Hsize 032 Vsize 008
	dc.b	$00,$04

	spno	$f0,$0c,$0000,$f0
	spno	$f8,$0c,$0000,$f0
	spno	$00,$0c,$0000,$f0
	spno	$08,$0c,$0000,$f0

corksp03:
; CORK_V           Hsize 032 Vsize 008
	dc.b	$00,$10

	spno	$f0,$00,$0000,$f0
	spno	$f0,$00,$0001,$f8
	spno	$f0,$00,$0002,$00
	spno	$f0,$00,$0003,$08

	spno	$f8,$00,$0000,$f0
	spno	$f8,$00,$0001,$f8
	spno	$f8,$00,$0002,$00
	spno	$f8,$00,$0003,$08

	spno	$00,$00,$0000,$f0
	spno	$00,$00,$0001,$f8
	spno	$00,$00,$0002,$00
	spno	$00,$00,$0003,$08

	spno	$08,$00,$0000,$f0
	spno	$08,$00,$0001,$f8
	spno	$08,$00,$0002,$00
	spno	$08,$00,$0003,$08

;------------------------------------------------------------------------------
frameoutchkn_:			;@@@
	jmp	frameoutchkn	;@@@
frameout_:			;@@@
	jmp	frameout	;@@@
frameoutchk_:			;@@@
	jmp	frameoutchk	;@@@
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
