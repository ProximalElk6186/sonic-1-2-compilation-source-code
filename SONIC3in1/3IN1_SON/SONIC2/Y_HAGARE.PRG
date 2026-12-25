
	xdef	y_hagare
	xdef	hagare_pt

*********************************************************
*							*
*	HAGARE						*
*							*
*********************************************************
init		set	0
wait		set	2

hagaretimer	equ	$30
tsukamuflag	equ	$32
breaktimer	equ	$3f

*playerflag	equ	$2a		;1: playerflag

y_hagare:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_hagare_init-?act_tbl
		dc.w	y_hagare_move-?act_tbl
		dc.w	y_hagare_move2-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_hagare_init:
		move.w	#hagare_ia,d0
		bsr	y_emy_init2
		moveq	#0,d0
		move.b	userflag(a0),d0
		mulu	#60,d0
		move.w	d0,hagaretimer(a0)

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_hagare_move:
		tst.b	tsukamuflag(a0)
		beq.b	?jump4
		tst.w	hagaretimer(a0)
		beq.b	?jump0
		subq.w	#1,hagaretimer(a0)
		beq.b	?jump3
	?jump0:
		lea	playerwk,a1
		move.w	yposi(a0),d0
		subi.w	#$18,d0
		btst.b	#0,swdata1+0
		beq.b	?jump1
		subq.w	#1,yposi(a1)
		cmp.w	yposi(a1),d0
		bcs.b	?jump1
		move.w	d0,yposi(a1)
	?jump1:
		addi.w	#$30,d0
		btst.b	#1,swdata1+0
		beq.b	?jump2
		addq.w	#1,yposi(a1)
		cmp.w	yposi(a1),d0
		bcc.b	?jump2
		move.w	d0,yposi(a1)
	?jump2:
		move.b	swdata+1,d0
		andi.w	#$70,d0
		beq.b	?end
	?jump3:
		clr.b	colino(a0)
		clr.b	playerwk+playerflag
		clr.b	waterstop
		clr.b	tsukamuflag(a0)
		bra.b	?break
	?jump4:
		tst.b	colicnt(a0)
		beq.b	?end
		lea	playerwk,a1
		move.w	xposi(a0),d0
		subi.w	#$14,d0
		cmp.w	xposi(a1),d0
		bcc.b	?end

		clr.b	colicnt(a0)
		cmpi.b	#word*2,r_no0(a1)
		bcc.b	?end
		clr.w	xspeed(a1)
		clr.w	yspeed(a1)
		move.w	xposi(a0),d0
		subi.w	#$14,d0
		move.w	d0,xposi(a1)
		bset.b	#cd_left,cddat(a1)
		move.b	#17,mstno(a1)
		move.b	#1,playerwk+playerflag
		move.b	#1,waterstop
		move.b	#1,tsukamuflag(a0)
	?end:
		jmp	frameoutchk	;@@@		bra.w	frameoutchk
	?break:
		lea	y_hagare_positbl,a4
		lea	y_hagare_timertbl,a2
		bsr.w	breakgosubh
	y_hagare_move2:
		tst.b	breaktimer(a0)
		beq.b	?jump
		subq.b	#1,breaktimer(a0)
		bra.b	?jump2
	?jump:
		jsr	speedset2	;@@@		bsr.w	speedset2
		addi.w	#$0008,yspeed(a0)
		lea	hagarechg,a1
		jsr	patchg	;@@@		bsr	patchg
	?jump2:
		tst.b	actflg(a0)
		bpl.w	frameout_	;@@@		bpl.w	frameout
		jmp	actionsub	;@@@		bra.w	actionsub

hagarechg:
	dc.w	hagarechg0-hagarechg
hagarechg0:
	dc.b	04-1	;timer
	dc.b	02,03,04,05,01,-1
;;;	even
y_hagare_timertbl:
	dc.b	00*4,01*4,06*4,08*4
y_hagare_positbl:
	dc.w	-$0010,-$010,-$0010,$0010
	dc.w	-$0030,-$010,-$0030,$0010

breakgosubh:
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	move.b	sprpri(a0),d4
	subq.b	#1,d4
	moveq	#4-1,d1
	movea.l	a0,a1
	bra.b	?jump
?loop:
		jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	#word*2,r_no0(a1)
	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra+$80,actflg(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	(a4)+,d0
	add.w	d2,d0
	move.w	d0,xposi(a1)
	move.w	(a4)+,d0
	add.w	d3,d0
	move.w	d0,yposi(a1)
	move.b	d4,sprpri(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#1,patno(a1)
	move.w	#-$400,xspeed(a1)
	move.w	#$0000,yspeed(a1)
	move.b	(a2)+,breaktimer(a1)
	dbra	d1,?loop
?worknai:
	move.w	#$cb,d0			*b9,d0
	jmp	soundset

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_hagare_init_tbl:
	dc.l	hagare_pt	; PATTERN DATA ADDRESS
	dc.w	hagare_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$80/2		; SPRITE H SIZE
	dc.b	33+$c0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
hagare_pt:
	dc.w	hagare_pt00-hagare_pt
	dc.w	hagaresp00-hagare_pt
	dc.w	hagaresp01-hagare_pt
	dc.w	hagaresp02-hagare_pt
	dc.w	hagaresp03-hagare_pt
	dc.w	hagaresp04-hagare_pt

hagare_pt00:
; HAGARE1          Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$e0,$07,$0000,$00-$20
	spno	$e0,$07,$0800,$10-$20

	spno	$00,$07,$0000,$00-$20
	spno	$00,$07,$0800,$10-$20

	spno	$e0,$07,$0000,$e0-$20
	spno	$e0,$07,$0800,$f0-$20

	spno	$00,$07,$0000,$e0-$20
	spno	$00,$07,$0800,$f0-$20

hagaresp00:
; 1                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0800,$00

hagaresp01:
; 2                Hsize 016 Vsize 032
	dc.b	$00,$02

	spno	$f0,$05,$0008,$f8
	spno	$00,$05,$1008,$f8

hagaresp02:
; 3                Hsize 008 Vsize 032
	dc.b	$00,$02

	spno	$f0,$01,$000c,$fc
	spno	$00,$01,$100c,$fc

hagaresp03:
; 3                Hsize 008 Vsize 032
	dc.b	$00,$02

	spno	$f0,$01,$080c,$fc
	spno	$00,$01,$180c,$fc

hagaresp04:
; 2                Hsize 016 Vsize 032
	dc.b	$00,$02

	spno	$f0,$05,$0808,$f8
	spno	$00,$05,$1808,$f8
