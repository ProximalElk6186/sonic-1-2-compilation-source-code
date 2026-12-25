
	xdef	y_fball
	xdef	y_ball
	xdef	fball_pt

*xposi_m	equ	$30		;2:
*yposi_m	equ	$32		;2:
*fball_time	equ	$34		;2:
*fball_flag	equ	$36		;1:
direcadd	equ	$36		;1:
fballsuu	equ	$37		;5:
actwkadr	equ	$3c		;4:

*	globals	on
;------------------------------------------------------------------------------
y_fball:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fball_move_tbl(pc,d0.w),d1
	jmp	fball_move_tbl(pc,d1.w)
fball_move_tbl:
	dc.w	fballinit-fball_move_tbl
	dc.w	fballwait-fball_move_tbl
	dc.w	fballmove-fball_move_tbl
	dc.w	fball-fball_move_tbl
	dc.w	fballshot-fball_move_tbl
fballinit:
	move.l	#fball_pt,patbase(a0)
	move.w	#$0000,sproffset(a0)
;	cmpi.b	#5,stageno
;	beq.b	?jump0
;	move.w	#$2429,sproffset(a0)
;?jump0:
;	cmpi.b	#2-1,stageno
;	bne.b	?jump00
;	move.w	#$0467,sproffset(a0)
;?jump00:
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#11,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	move.w	#-$0040,xspeed(a0)
	moveq	#0,d2
	lea	fballsuu(a0),a2
	movea.l	a2,a3
	addq.w	#1,a2
	moveq	#4-1,d1
?loop:
		jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.b	#1,(a3)
	move.w	a1,d5
	subi.w	#actwk&$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+
	move.b	actno(a0),actno(a1)
	move.b	#word*3,r_no0(a1)
*	move.w	xposi(a0),xposi_m(a1)
*	move.w	yposi(a0),yposi_m(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	ori.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#3,patno(a1)
	move.b	#24+$80,colino(a1)
	move.b	d2,direc(a1)
	addi.b	#$40,d2
	move.l	a0,actwkadr(a1)
	dbra	d1,?loop
?worknai:
	moveq	#1,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
?jump:
	move.b	d0,direcadd(a0)

	move.b	userflag(a0),r_no0(a0)
	addq.b	#word,r_no0(a0)
	move.w	#-$40,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump2
	neg.w	xspeed(a0)
?jump2:
	rts
fballwait:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#20*8,d0
	bcc.b	?end
	move.w	playerwk+yposi,d0
	sub.w	yposi(a0),d0
	bcc.b	?jump2
	neg.w	d0
?jump2:
	cmpi.w	#10*8,d0
	bcc.b	?end
	tst.w	editmode
	bne.b	?end
	move.b	#1,mstno(a0)
?end:
		jsr	speedset2	;@@@	bsr.w	speedset2
	lea	fballchg,a1
	jsr	patchg	;@@@	bsr	patchg
	andi.b	#$03,patno(a0)
		jmp	frameoutchk	;@@@	bra	frameoutchk
*	bra.w	fballsub
fballmove:
		jsr	speedset2	;@@@	bsr.w	speedset2
	lea	fball_pg,a1
	jsr	patchg	;@@@	bsr	patchg
	andi.b	#$03,patno(a0)
		jmp	frameoutchk	;@@@	bra	frameoutchk

	ifnz	0
fballsub:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	jmp	actionsub	;@@@	bra.w	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	lea	fballsuu(a0),a2
	moveq	#0,d2
	move.b	(a2)+,d2
	subq.w	#1,d2
	bcs.b	?end
?loop:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a1
	jsr	frameout2	;@@@	bsr.w	frameout2
	dbra	d2,?loop
?end:
	bra.w	frameout_	;@@@	bra.w	frameout
	endif

fball:
	lea	fball_pg,a1
	jsr	patchg	;@@@	bsr	patchg
	movea.l	actwkadr(a0),a1
	cmpi.b	#y_fball_act,actno(a1)
	bne.w	frameout_	;@@@	bne.w	frameout
	cmpi.b	#2,patno(a1)
	bne.b	?jump
	cmpi.b	#$40,direc(a0)
	bne.b	?jump
	addq.b	#word,r_no0(a0)
	move.b	#$00,mstno(a0)
	subq.b	#1,fballsuu(a1)
	bne.b	?jump2
	addq.b	#word,r_no0(a1)
?jump2:
	move.w	#-$200,xspeed(a0)
	btst.b	#cd_right,cddat(a1)
	beq.b	?jump0
	neg.w	xspeed(a0)
?jump0:
	jmp	actionsub	;@@@	bra.w	actionsub
?jump:
	move.b	direc(a0),d0
	jsr	sinset
	asr.w	#4,d1
	add.w	xposi(a1),d1
	move.w	d1,xposi(a0)
	asr.w	#4,d0
	add.w	yposi(a1),d0
	move.w	d0,yposi(a0)
	move.b	direcadd(a1),d0
	add.b	d0,direc(a0)
	jmp	actionsub	;@@@	bra.w	actionsub
fballshot:
		jsr	speedset2	;@@@	bsr.w	speedset2
	tst.b	actflg(a0)
	bpl.w	frameout_	;@@@	bpl.w	frameout
	lea	fball_pg,a1
	jsr	patchg	;@@@	bsr	patchg
	jmp	actionsub	;@@@	bra.w	actionsub

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
fballchg:
	dc.w	fballchg0-fballchg,fballchg1-fballchg
fballchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
;;;	even
fballchg1:
	dc.b	16-1	;timer
	dc.b	01,02,-2,01
;;;	even

fball_pg:
	dc.w	fball_pg00-fball_pg
fball_pg00:
	dc.b	6-1	;timer
	dc.b	03,04,-1
;;;	even
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
fball_pt:
	dc.w	fballsp0-fball_pt
	dc.w	fballsp1-fball_pt
	dc.w	fballsp2-fball_pt
	dc.w	fballsp3-fball_pt
	dc.w	fballsp4-fball_pt

_	set	ball_vram
fballsp0:
; BALL
	dc.b	$00,$01

	spno	$f8,$05,$0000+_,$f8

fballsp1:
; BALL
	dc.b	$00,$01

	spno	$f8,$05,$0000+_,$f8

fballsp2:
; BALL
	dc.b	$00,$01

	spno	$f8,$05,$0000+_,$f8


_	set	fball_vram
fballsp3:
; FIRE BALL
	dc.b	$00,$01

	spno	$f8,$05,$0010+_,$f8

fballsp4:
; FIRE BALL
	dc.b	$00,$01

	spno	$f8,$05,$0810+_,$f8




y_ball:
y_fball_init_tbl:





















	ifnz	0



	xdef	y_ball
	xdef	y_fball
	xdef	fball_pt




*********************************************************
*							*
*	FIRE BALL					*
*							*
*********************************************************
init		set	0
wait		set	2
oya_adr_wk	set	$2a	;2:
my_num_wk	set	$2c	;2:
y_fball:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_fball_init-?act_tbl
		dc.w	y_fball_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_fball_init:
		bsr	y_emy_init
		move.w	my_num_wk(a0),d0
		moveq	#$00,d1
		move.b	?posi_tbl(pc,d0.w),d1
		add.w	d1,xposi(a0)
		move.b	?posi_tbl+1(pc,d0.w),d1
		add.w	d1,yposi(a0)
		rts
	?posi_tbl:
		move.b	$10,$00
		move.b	$00,-$10
		move.b	-$10,$00
		move.b	$00,$10


	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_fball_wait:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	

	*************************************************
	*						*
	*	SET FIRE BALL				*
	*						*
	*************************************************
	set_fball:
		moveq	#$04-1,d6
	?loop0:
		jsr	actwkchk	;@@@		bsr	actwkchk
		bne.b	?end
		move.b	#y_fball_act,actno(a1)
		move.b	userflag(a0),userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	d1,my_num_wk(a1)
		move.l	xposi(a0),xposi(a1)
		move.l	yposi(a0),yposi(a1)
		addq.w	#word,d1
		dbra	d6,?loop0
	?end:
		rts


*********************************************************
*							*
*	BALL						*
*							*
*********************************************************
init		set	0
wait		set	2
y_ball:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_ball_init-?act_tbl
		dc.w	y_ball_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_ball_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_ball_wait:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	




*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_fball_init_tbl:
	dc.l	fball_pt	; PATTERN DATA ADDRESS
	dc.w	$0000		; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	11		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
fball_pg:
	dc.w	fball_pg00-fball_pg
fball_pg00:
	dc.b	06-1	;timer
	dc.b	01,02,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
fball_pt:
	dc.w	fball_pt00-fball_pt
	dc.w	fball_pt01-fball_pt
	dc.w	fball_pt02-fball_pt

_	set	ball_vram
fball_pt00:
	; BALL
	dc.b	$00,$01

	spno	$f8,$05,$0000+_,$f8

_	set	fball_vram
fball_pt01:
	; FIRE BALL
	dc.b	$00,$01

	spno	$f8,$09,$0000+_,$f8

fball_pt02:
	; FIRE BALL
	dc.b	$00,$01

	spno	$f8,$09,$0004+_,$f8
	endif
