	list off
	include	equ.lib
	include macro.lib
	list on

	.public	toge,togepat
	.extern	frameout,speedset2,playdieset,playdamageset,soundset
	.extern	actionsub,actwkchk2,atarichksub,atariridesub

xposi_m		equ	$30
yposi_m		equ	$32
ylength		equ	$34
toge_flag	equ	$36
toge_timer	equ	$38
*	globals	on

;------------------------------------------------------------------------------
toge:
*	bra.w	frameout
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	toge_move_tbl(pc,d0.w),d1
	jmp	toge_move_tbl(pc,d1.w)
toge_move_tbl:
	dc.w	togeinit-toge_move_tbl
	dc.w	togemove-toge_move_tbl
togetbl:
	dc.b	00,$28/2	*,$00	*$83	;00: toge tate 3
	dc.b	01,$20/2	*,$00	*$82	;01: toge yoko
	dc.b	02,$08/2	*,$00	*$83	;02: toge tate 1
	dc.b	03,$38/2	*,$00	*$83	;02: toge tate 3
	dc.b	04,$80/2	*,$00	*$83	;02: toge tate 6
	dc.b	05,$20/2	*,$00	*$83	;02: toge tate 6
togeinit:
	addq.b	#word,r_no0(a0)
	move.l	#togepat,patbase(a0)
	move.w	#$051b,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),d0
	andi.b	#$0f,userflag(a0)
	andi.w	#$f0,d0
	lea	togetbl,a1
	lsr.w	#3,d0
	adda.w	d0,a1
	move.b	(a1)+,patno(a0)
	move.b	(a1)+,sprhsize(a0)
*	move.b	(a1)+,colino(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
togemove:
	bsr.w	togekind
	move.w	#$08/2,d2
	cmpi.b	#5,patno(a0)
	beq.b	?jump0
	cmpi.b	#1,patno(a0)
	bne.b	?jump
	move.w	#$28/2,d2
?jump0:
*横のとげ
	move.w	#($20+22)/2,d1
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	btst.b	#cd_rideon,cddat(a0)
	bne.b	?jump2
	cmpi.w	#1,d4
	beq.b	?jump1
	bra.b	?jump2
?jump:
*縦のとげ
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	btst.b	#cd_rideon,cddat(a0)
	bne.b	?jump1
	tst.w	d4
	bpl.b	?jump2
?jump1:
*プレイヤーダメージ
	tst.b	plpower_m		*player power muteki
	bne.b	?jump2
	move.l	a0,-(sp)
	movea.l	a0,a2
	lea	playerwk,a0
	cmpi.b	#word*2,r_no0(a0)
	bcc.b	?jump3
	move.l	yposi(a0),d3
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,d3
	move.l	d3,yposi(a0)
	jsr	playdamageset
?jump3:
	move.l	(sp)+,a0
?jump2:
	bsr.w	actionsub
*	bra.w	togefoutchk
togefoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts

togekind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	togekindtbl(pc,d0.w),d1
	jmp	togekindtbl(pc,d1.w)
togekindtbl:
	dc.w	toge_no-togekindtbl		;0
	dc.w	toge_ymove-togekindtbl		;1
	dc.w	toge_xmove-togekindtbl		;2
toge_no:
	rts
toge_ymove:
	bsr.w	toge_sub
	moveq	#0,d0
	move.b	ylength(a0),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts
toge_xmove:
	bsr.w	toge_sub
	moveq	#0,d0
	move.b	ylength(a0),d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	rts
toge_sub:
	tst.w	toge_timer(a0)
	beq.b	?jump
	subq.w	#1,toge_timer(a0)
	bne.b	?end
	tst.b	actflg(a0)
	bpl.b	?end
	move.w	#$b6,d0
	jsr	soundset
	bra.b	?end
?jump:
	tst.w	toge_flag(a0)
	beq.b	?jump2
	subi.w	#$800,ylength(a0)
	bcc.b	?end
	move.w	#$000,ylength(a0)
	move.w	#0,toge_flag(a0)
	move.w	#1*60,toge_timer(a0)
	bra.b	?end
?jump2:
	addi.w	#$800,ylength(a0)
	cmpi.w	#$2000,ylength(a0)
	bcs.b	?end
	move.w	#$2000,ylength(a0)
	move.w	#1,toge_flag(a0)
	move.w	#1*60,toge_timer(a0)
?end:
	rts

;------------------------------------------------------------------------------
togepat:
	dc.w	togesp0-togepat
	dc.w	togesp1-togepat
	dc.w	togesp2-togepat
	dc.w	togesp3-togepat
	dc.w	togesp4-togepat
	dc.w	togesp5-togepat

togesp0	equ	$
; TOGE_B           Ｈサイズ 008 Ｖサイズ 032
	dc.b	$03

	dc.b	$f0,$03,$00,$04,$ec
	dc.b	$f0,$03,$00,$04,$fc
	dc.b	$f0,$03,$00,$04,$0c

togesp1	equ	$
; TOGE_A           Ｈサイズ 032 Ｖサイズ 008
	dc.b	$03

	dc.b	$ec,$0c,$00,$00,$f0
	dc.b	$fc,$0c,$00,$00,$f0
	dc.b	$0c,$0c,$00,$00,$f0

togesp2	equ	$
; TOGE_B           Ｈサイズ 008 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$03,$00,$04,$fc

togesp3	equ	$
; TOGE_B           Ｈサイズ 008 Ｖサイズ 032
	dc.b	$03

	dc.b	$f0,$03,$00,$04,$e4
	dc.b	$f0,$03,$00,$04,$fc
	dc.b	$f0,$03,$00,$04,$14

togesp4	equ	$
; TOGE_B           Ｈサイズ 008 Ｖサイズ 032
	dc.b	$06

	dc.b	$f0,$03,$00,$04,$c0
	dc.b	$f0,$03,$00,$04,$d8
	dc.b	$f0,$03,$00,$04,$f0
	dc.b	$f0,$03,$00,$04,$08
	dc.b	$f0,$03,$00,$04,$20
	dc.b	$f0,$03,$00,$04,$38

togesp5	equ	$
; TOGE_A           Ｈサイズ 032 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$0c,$00,$00,$f0

;------------------------------------------------------------------------------
	end
