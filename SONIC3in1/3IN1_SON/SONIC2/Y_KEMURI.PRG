
	xdef	y_kemuri


*********************************************************
*							*
*	kemuri						*
*							*
*********************************************************
init		set	0
move		set	2
timer_wk	set	$2a	;2:
y_kemuri:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kemuri_init-?act_tbl
		dc.w	y_kemuri_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kemuri_init:
		bsr	y_emy_init
		move.b	#$07,pattim(a0)
		jsr	random	;@@@		bsr	random
		move.w	ranum,d0
		andi.w	#$001c,d0
		sub.w	d0,xposi(a0)
		addi.w	#$10,yposi(a0)
		move.w	#-$0100,yspeed(a0)
		move.w	#-$0100,xspeed(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_kemuri_move:
		jsr	speedset2	;@@@		bsr	speedset2
		subq.b	#1,pattim(a0)
		bpl.b	?jump
		move.b	#8-1,pattim(a0)
		addq.b	#1,patno(a0)
		cmpi.b	#5,patno(a0)
		beq.w	frameout_	;@@@		beq.w	frameout
	?jump:
		jmp	actionsub	;@@@		bra.w	actionsub


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_kemuri_init_tbl:
	dc.l	bakuhatupat	; PATTERN DATA ADDRESS
	dc.w	kemuri_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$18/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA
