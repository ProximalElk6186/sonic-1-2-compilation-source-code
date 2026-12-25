
	xdef	y_b_fire
	xdef	b_fire_pt


*********************************************************
*							*
*	b_fire						*
*							*
*********************************************************
init		set	0
wait		set	2
disp_wk		set	$2a	;1:
m_xposi		set	$2c	;2:
y_b_fire:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_b_fire_init-?act_tbl
		dc.w	y_b_fire_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_b_fire_init:
		bsr	y_emy_init
		move.w	xposi(a0),m_xposi(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_b_fire_wait:
		move.w	m_xposi(a0),d0
		move.w	scrb_h_offset,d1
		cmpi.w	#$380,d1
		bcc.w	frameout_	;@@@		bcc.w	frameout
		add.w	d1,d0
		move.w	d0,xposi(a0)
		bchg	#0,disp_wk(a0)
		beq.w	return
		jmp	actionsub	;@@@		bra	actionsub

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_b_fire_init_tbl:
	dc.l	b_fire_pt	; PATTERN DATA ADDRESS
	dc.w	b_fire_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
b_fire_pt:
	dc.w	b_fire_pt00-b_fire_pt

b_fire_pt00:
; B_FIRE           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0d,$0000,$f0
	spno	$00,$0d,$1000,$f0
