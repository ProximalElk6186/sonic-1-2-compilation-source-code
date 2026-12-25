;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	steam,steampat
	xref	frameout,speedset2,dualmodesub,frameoutchk
	xref	actionsub,patchg,soundset,atariridesub3,actwkchk

speed_m		equ	$30
steam_timer	equ	$32
yposi_m		equ	$34
yoffset		equ	$36

direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer
dashmode	equ	$39		;1: dash mode
;------------------------------------------------------------------------------
;userflag	nnnnabjs
;------------------------------------------------------------------------------
steam:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	steam_move_tbl(pc,d0.w),d1
	jmp	steam_move_tbl(pc,d1.w)
steam_move_tbl:
	dc.w	steaminit-steam_move_tbl
	dc.w	steammove-steam_move_tbl
	dc.w	steammove2-steam_move_tbl
steaminit:
	addq.b	#word,r_no0(a0)
	move.l	#steampat,patbase(a0)
	move.w	#$6000,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#7,patno(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	#$10,yoffset(a0)
	addi.w	#$10,yposi(a0)
steammove:
	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	#$10,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	bsr.w	steammovesub
?jump:
	movem.l	(sp)+,d1-d4
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	btst.b	#cd_rideon2,cddat(a0)
	beq.b	?jump2
	bsr.w	steammovesub
?jump2:
	move.b	r_no1(a0),d0
	bne.b	?jump3
	subq.w	#1,steam_timer(a0)
	bpl.b	?end
	move.w	#60-1,steam_timer(a0)
	addq.b	#word,r_no1(a0)
	bra.b	?end
?jump3:
	subq.b	#word,d0
	bne.b	?jump4
	subq.w	#8,yoffset(a0)
	bne.b	?jump31
	addq.b	#word,r_no1(a0)
	bsr.b	?sub
	addi.w	#$28,xposi(a1)
	bsr.b	?sub
	subi.w	#$28,xposi(a1)
	bset.b	#af_lrrev,actflg(a1)
?jump31:
	move.w	yoffset(a0),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	bra.b	?end
?jump4:
	subq.b	#word,d0
	bne.b	?jump5
	subq.w	#1,steam_timer(a0)
	bpl.b	?end
	move.w	#60-1,steam_timer(a0)
	addq.b	#word,r_no1(a0)
	bra.b	?end
?jump5:
	addq.w	#8,yoffset(a0)
	cmpi.w	#16,yoffset(a0)
	bne.b	?jump51
	clr.b	r_no1(a0)
?jump51:
	move.w	yoffset(a0),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
?end:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?sub:
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	addq.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi_m(a0),yposi(a1)
	move.b	#08-1,pattim(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	#$2405,sproffset(a1)
	ori.b	#af_scra,actflg(a1)
	move.b	#$30/2,sprhsize(a1)
	move.b	#4,sprpri(a1)
?worknai:
	rts
steammovesub:
	cmpi.b	#word,r_no1(a0)
	beq.b	?sub
	rts
?sub:
	move.w	#-$a00,yspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#16,mstno(a1)
	move.b	#word,r_no0(a1)
	move.b	#0,dashmode(a1)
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
steammove2:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#08-1,pattim(a0)
	move.b	#0,colino(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#3,patno(a0)
	bne.b	?jump
	move.b	#$80+38,colino(a0)
?jump:
	cmpi.b	#7,patno(a0)
	beq.w	frameout_	;@@@	beq.w	frameout
?end:
	jmp	actionsub	;@@@	bra.w	actionsub

frameout_:			;@@@
	jmp	frameout	;@@@
;------------------------------------------------------------------------------
steampat:
	dc.w	steamsp00-steampat
	dc.w	steamsp01-steampat
	dc.w	steamsp02-steampat
	dc.w	steamsp03-steampat
	dc.w	steamsp04-steampat
	dc.w	steamsp05-steampat
	dc.w	steamsp06-steampat
	dc.w	steamsp07-steampat
steamsp00:
; STEAM1.DS        Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fb+4,$00,$0000,$e8

steamsp01:
; STEAM2.DS        Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fb+4,$04,$0001,$e8

steamsp02:
; STEAM3.DS        Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8+4,$05,$0003,$e8+4

steamsp03:
; STEAM4.DS        Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f8+4,$05,$0007,$e8+16
; STEAM3.DS        Hsize 016 Vsize 016
	spno	$f8+4,$05,$0003,$e8+8

steamsp04:
; STEAM4.DS        Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f8+4,$05,$1007,$e8+24
; STEAM5.DS        Hsize 008 Vsize 016
	spno	$f8+4,$01,$100b,$e8+16

steamsp05:
; STEAM6.DS        Hsize 008 Vsize 016
	dc.b	$00,$03

	spno	$f8+4,$01,$000d,$e8+36
; STEAM5.DS        Hsize 008 Vsize 016
	spno	$f8+4,$01,$000b,$e8+28
; STEAM6.DS        Hsize 008 Vsize 016
	spno	$f8+4,$01,$180d,$e8+20

steamsp06:
; STEAM6.DS        Hsize 008 Vsize 016
	dc.b	$00,$02

	spno	$f8+4,$01,$000d,$e8+40
; STEAM6.DS        Hsize 008 Vsize 016
	spno	$f8+4,$01,$180d,$e8+32

steamsp07:
; STMTRAP.DS       Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$0015,$f0
	spno	$f0,$07,$001d,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
