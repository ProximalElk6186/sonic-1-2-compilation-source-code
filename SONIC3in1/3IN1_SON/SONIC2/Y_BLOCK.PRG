
	xdef	y_block
	xdef	block_pt


*********************************************************
*							*
*	BLOCK						*
*							*
*********************************************************
init		set	0
wait		set	2

mstno_stk	equ	$30

y_block:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_block_init-?act_tbl
		dc.w	y_block_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_block_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_block_move:
		move.b	playerwk+mstno,mstno_stk(a0)
		move.w	xposi(a0),-(sp)
		move.w	#($20+22)/2,d1
		move.w	#$10/2,d2
		move.w	#$09,d3
		move.w	(sp)+,d4
		jsr	atariridesub	;@@@		bsr.w	atariridesub
		btst.b	#cd_rideon,cddat(a0)
		bne.b	?jump
		jmp	frameoutchk	;@@@		bra.w	frameoutchk
	?jump:
		cmpi.b	#2,mstno_stk(a0)
		bne.b	?jump2
		move.w	#$2880,scralim_left
		bclr.b	#cd_rideon,cddat(a0)
		move.b	#bakuhatu_act,actno(a0)
		move.b	#word,r_no0(a0)
		bset.b	#cd_jump,playerwk+cddat
		bclr.b	#cd_rideon,playerwk+cddat
		lea	mapwka+08*256+$50,a1
		move.l	#$8a707172,(a1)+
		move.w	#$7374,(a1)+
		lea	mapwka+09*256+$50,a1
		move.l	#$6e787978,(a1)+
		move.w	#$787a,(a1)+
		move.b	#1,efectmoveflag
	?jump2:
		jmp	frameoutchk	;@@@		bra.w	frameoutchk

*ff8850	8a 8a 8b8c 8d  74 7c7c 7576 7700 0000 0000   *....?t||uvw.....*
*ff8950	6e 8e 8f8e 8e  7a 7b7b 7d7e 7f00 0000 0000   *n...?z{{}~......*

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_block_init_tbl:
	dc.l	block_pt	; PATTERN DATA ADDRESS
	dc.w	block_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
block_pt:
	dc.w	block_pt00-block_pt

block_pt00:
futa06sp00:
; FUTA.DS          Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$0000,$f0
	spno	$f8,$05,$0800,$00
