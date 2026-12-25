
	xdef	y_catapalt
	xdef	catapalt_pt


*********************************************************
*							*
*	CATAPALT					*
*							*
*********************************************************
init		set	0
wait		set	2

xspeed_add	equ	$30
xposi_limit	equ	$32
m_xposi		set	$34
y_catapalt:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_catapalt_init-?act_tbl
		dc.w	y_catapalt_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_catapalt_init:
		move.w	#catapalt_ia,d0
		bsr.w	y_emy_init2
		moveq	#0,d0
		move.b	userflag(a0),d0
		lsl.w	#4,d0
		btst.b	#cd_right,cddat(a0)
		bne.b	?jump
		neg.w	d0
	?jump:
		move.w	xposi(a0),d1
		move.w	d1,m_xposi(a0)
		add.w	d1,d0
		move.w	d0,xposi_limit(a0)

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_catapalt_move:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		move.w	#$20/2,d1
		move.w	#$11,d3
		move.w	xposi(a0),d4
		jsr	ridechksub	;@@@		bsr.w	ridechksub
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?act_tbl:
		dc.w	y_catapalt_00-?act_tbl
		dc.w	y_catapalt_01-?act_tbl
		dc.w	y_catapalt_02-?act_tbl
	y_catapalt_00:
		move.b	cddat(a0),d0
		andi.b	#$18,d0
		beq.b	?jump2
		addq.b	#word,r_no1(a0)
		move.w	#$c00,xspeed(a0)
		move.w	#$080,xspeed_add(a0)
		btst.b	#cd_right,cddat(a0)
		bne.b	?jump0
		neg.w	xspeed(a0)
		neg.w	xspeed_add(a0)
	?jump0:
		jsr	speedset2	;@@@		bsr.w	speedset2
		move.b	cddat(a0),d0
		move.b	d0,d1
		andi.b	#$08,d1
		beq.b	?jump1
		lea	playerwk,a1
		bsr.b	y_catapalt_sub
	?jump1:
		andi.b	#$10,d0
		beq.b	?jump2
		lea	playerwk2,a1
		bsr.b	y_catapalt_sub
	?jump2:
		rts
	y_catapalt_sub:
		clr.w	mspeed(a1)
		clr.w	xspeed(a1)
		move.w	xposi(a0),xposi(a1)
		bclr.b	#cd_right,cddat(a1)
		btst.b	#cd_right,cddat(a0)
		bne.b	?sub2
		bset.b	#cd_left,cddat(a1)
	?sub2:
		rts

	y_catapalt_01:
		move.w	xspeed_add(a0),d0
		add.w	d0,xspeed(a0)
		jsr	speedset2	;@@@		bsr.w	speedset2

		move.w	xposi_limit(a0),d0
		sub.w	xposi(a0),d0
		btst.b	#cd_right,cddat(a0)
		beq.b	?jump0
		neg.w	d0
	?jump0:
		tst.w	d0
		bpl.b	?shoot

		move.b	cddat(a0),d0
		andi.b	#$18,d0
		beq.b	?jump1
		move.b	d0,d1
		andi.b	#$08,d1
		beq.b	?jump
		lea	playerwk,a1
		bsr.b	y_catapalt_sub
	?jump:
		andi.b	#$10,d0
		beq.b	?jump1
		lea	playerwk2,a1
		bsr.b	y_catapalt_sub
	?jump1:
		rts
	?sub2:
		move.w	xspeed(a0),xspeed(a1)
		move.w	#-$400,yspeed(a1)
		bset.b	#cd_jump,cddat(a1)
		rts
	?shoot:
		addq.b	#word,r_no1(a0)
		move.w	xposi_limit(a0),xposi(a0)
		move.b	cddat(a0),d0
		andi.b	#$18,d0
		beq.b	?shoot3
		move.b	d0,d1
		andi.b	#$08,d1
		beq.b	?shoot2
		lea	playerwk,a1
		bsr.b	?sub2
	?shoot2:
		andi.b	#$10,d0
		beq.b	?shoot3
		lea	playerwk2,a1
		bsr.b	?sub2
	?shoot3:
*		rts

	y_catapalt_02:
		move.w	xposi(a0),d0
		moveq	#$04,d1
		tst.w	xspeed_add(a0)
		spl.b	d2
		bmi.b	?100
		neg.w	d1
	?100:
		add.w	d1,d0
		cmp.w	m_xposi(a0),d0
		bcc.b	?200
		not.b	d2
	?200:
		tst.b	d2
		bne.b	?set
		clr.b	r_no1(a0)
		move.w	m_xposi(a0),d0
	?set:
		move.w	d0,xposi(a0)
		rts


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_catapalt_init_tbl:
	dc.l	catapalt_pt	; PATTERN DATA ADDRESS
	dc.w	catapalt_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
catapalt_pt:
	dc.w	catapalt_pt00-catapalt_pt

catapalt_pt00:
; CATAPALT.DS      Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$e9,$08,$0000,$f0
	spno	$e1,$01,$0003,$08
