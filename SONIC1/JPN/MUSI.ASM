	list off
	include	equ.lib
	include macro.lib
	list on

	.public	musi,musipat,frameoutchk
	.extern	actionsub,frameout,speedset2,patchg
	.extern	emycol_d,actwkchk,speedset

musi_time	equ	$30
musi_flag	equ	$32
kemuri_timer	equ	$33

*	globals	on
;------------------------------------------------------------------------------
musi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	musi_move_tbl(pc,d0.w),d1
	jmp	musi_move_tbl(pc,d1.w)
musi_move_tbl:
	dc.w	musiinit-musi_move_tbl
	dc.w	musimove-musi_move_tbl
	dc.w	musikemuri-musi_move_tbl
	dc.w	musidie-musi_move_tbl
musiinit:
	move.l	#musipat,patbase(a0)
	move.w	#$04f0,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$28/2,sprhsize(a0)
	tst.b	mstno(a0)
	bne.b	?jump
	move.b	#14,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.b	#12,colino(a0)
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no0(a0)
	bchg.b	#cd_right,cddat(a0)
?end:
	rts
?jump:
	addq.b	#word*2,r_no0(a0)
	bra.w	musikemuri
musimove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	musimove_tbl(pc,d0.w),d1
	jsr	musimove_tbl(pc,d1.w)
	lea	musichg,a1
	bsr.w	patchg
frameoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
*	bmi.w	?frameout
	cmpi.w	#$280,d0
	bhi.w	?frameout
	bra.w	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	bra.w	frameout
musimove_tbl:
	dc.w	musi_0-musimove_tbl
	dc.w	musi_1-musimove_tbl
musi_0:	;wait
	subq.w	#1,musi_time(a0)
	bpl.b	?jump
	addq.b	#word,r_no1(a0)
	move.w	#-$100,xspeed(a0)
	move.b	#1,mstno(a0)
	bchg.b	#cd_right,cddat(a0)
	bne.b	?jump
	neg.w	xspeed(a0)
?jump:
	rts

musi_1:	;move
	bsr.w	speedset2
	jsr	emycol_d
	cmpi.w	#-8,d1
	blt.b	?jump2
	cmpi.w	#12,d1
	bge.b	?jump2
	add.w	d1,yposi(a0)

	subq.b	#1,kemuri_timer(a0)
	bpl.b	?end
	move.b	#16-1,kemuri_timer(a0)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#musi_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	#2,mstno(a1)
?worknai:
?end:
	rts
?jump2:
	subq.b	#word,r_no1(a0)
	move.w	#60-1,musi_time(a0)
	move.w	#$000,xspeed(a0)
	move.b	#0,mstno(a0)
	rts
musikemuri:
	lea	musichg,a1
	bsr.w	patchg
	bra.w	actionsub
musidie:
	bra.w	frameout
;------------------------------------------------------------------------------
musichg:
	dc.w	musichg0-musichg,musichg1-musichg
	dc.w	musichg2-musichg
musichg0:
	dc.b	16-1	;timer
	dc.b	02,-1
musichg1:
	dc.b	08-1	;timer
	dc.b	00,01,00,02,-1
musichg2:
	dc.b	02-1	;timer
	dc.b	03,06,03,06,04,06,04,06,04,06,05,-4
;------------------------------------------------------------------------------
musipat:
	dc.w	musisp0-musipat
	dc.w	musisp1-musipat
	dc.w	musisp2-musipat
	dc.w	musisp3-musipat
	dc.w	musisp4-musipat
	dc.w	musisp5-musipat
	dc.w	musisp6-musipat

musisp0	equ	$
; 01               Ｈサイズ 040 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$0d,$00,$00,$ec
	dc.b	$00,$0c,$00,$08,$ec
	dc.b	$f8,$01,$00,$0c,$0c
	dc.b	$08,$08,$00,$0e,$f4

musisp1	equ	$
; 02               Ｈサイズ 040 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0+1,$0d,$00,$00,$ec
	dc.b	$00+1,$0c,$00,$08,$ec
	dc.b	$f8+1,$01,$00,$0c,$0c
	dc.b	$08+1,$08,$00,$11,$f4

musisp2	equ	$
; 03               Ｈサイズ 040 Ｖサイズ 032
	dc.b	$05

	dc.b	$f0,$0d,$00,$00,$ec
	dc.b	$00,$0c,$00,$14,$ec
	dc.b	$f8,$01,$00,$0c,$0c
	dc.b	$08,$04,$00,$18,$ec
	dc.b	$08,$04,$00,$12,$fc

musisp3	equ	$
; 04               Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01

	dc.b	$fa,$00,$00,$1a,$10

musisp4	equ	$
; 05               Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01

	dc.b	$fa,$00,$00,$1b,$10

musisp5	equ	$
; 06               Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01

	dc.b	$fa,$00,$00,$1c,$10

musisp6	equ	$
	dc.b	$00

;------------------------------------------------------------------------------
	end
