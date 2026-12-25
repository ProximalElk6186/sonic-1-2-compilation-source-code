	list off
	include	equ.lib
	include macro.lib
	list on

	.public	aruma,arumapat
	.extern	actionsub,frameout,speedset2,patchg
	.extern	emycol_d,actwkchk,speedset,frameoutchk

aruma_time	equ	$30
aruma_flag	equ	$32
kemuri_timer	equ	$33

*	globals	on
;------------------------------------------------------------------------------
aruma:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	aruma_move_tbl(pc,d0.w),d1
	jmp	aruma_move_tbl(pc,d1.w)
aruma_move_tbl:
	dc.w	arumainit-aruma_move_tbl
	dc.w	arumamove-aruma_move_tbl
arumainit:
	move.b	#14,sprvs(a0)
	move.b	#08,sprhs(a0)
	bsr.w	speedset
	bsr.w	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no0(a0)
	move.l	#arumapat,patbase(a0)
	move.w	#$04b8,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
?end:
	rts
arumamove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	arumamove_tbl(pc,d0.w),d1
	jsr	arumamove_tbl(pc,d1.w)
	lea	arumachg,a1
	bsr.w	patchg
*	bra.w	frameoutchk
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bgt.w	?frameout
	bra.w	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	bra.w	frameout
arumamove_tbl:
	dc.w	aruma_0-arumamove_tbl
	dc.w	aruma_1-arumamove_tbl
	dc.w	aruma_2-arumamove_tbl
	dc.w	aruma_3-arumamove_tbl
aruma_0:	;wait
	move.w	playerwk+xposi,d0
	subi.w	#$100,d0
	bcs.b	?end
	sub.w	xposi(a0),d0
	bcs.b	?end
	addq.b	#word*2,r_no1(a0)
	move.b	#2,mstno(a0)
	move.w	#$700,xspeed(a0)
	move.b	#$8e,colino(a0)
?end:
	addq.l	#4,sp
	rts

aruma_1:	;hensin
	cmpi.b	#2,mstno(a0)
	beq.b	?jump
	subq.w	#1,aruma_time(a0)
	bpl.b	?end
	move.b	#1,mstno(a0)
	move.w	#$700,xspeed(a0)
	move.b	#$8e,colino(a0)
?end:
	rts
?jump:
	addq.b	#word,r_no1(a0)
	rts

aruma_2:	;move
	bsr.w	arumasub
	bsr.w	speedset2
	bsr.w	emycol_d
	cmpi.w	#-8,d1
	blt.b	?jump2
	cmpi.w	#12,d1
	bge.b	?jump2
	add.w	d1,yposi(a0)
	rts
?jump2:
	addq.b	#word,r_no1(a0)
	bset.b	#0,aruma_flag(a0)
	beq.b	?jump3
	move.w	#-$600,yspeed(a0)
?jump3:
	rts
aruma_3:	;jump
	bsr.w	speedset
	tst.w	yspeed(a0)
	bmi.b	?end
	bsr.w	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	subq.b	#word,r_no1(a0)
	move.w	#0,yspeed(a0)
?end:
	rts

arumasub:
	tst.b	aruma_flag(a0)
	bmi.b	?end
	move.w	playerwk+xposi,d0
	subi.w	#$030,d0
	sub.w	xposi(a0),d0
	bcc.b	?end
	move.b	#0,mstno(a0)
	move.b	#$0e,colino(a0)
	clr.w	xspeed(a0)
	move.w	#2*60,aruma_time(a0)
	move.b	#word,r_no1(a0)
	bset.b	#7,aruma_flag(a0)
?end:
	rts

;------------------------------------------------------------------------------
arumachg:
	dc.w	arumachg0-arumachg,arumachg1-arumachg
	dc.w	arumachg2-arumachg
arumachg0:
	dc.b	16-1	;timer
	dc.b	02,01,00,-2,01
arumachg1:
	dc.b	16-1	;timer
	dc.b	01,02,-3,02
arumachg2:
	dc.b	04-1	;timer
	dc.b	03,04,02,-1
;------------------------------------------------------------------------------
arumapat:
	dc.w	arumasp0-arumapat
	dc.w	arumasp1-arumapat
	dc.w	arumasp2-arumapat
	dc.w	arumasp3-arumapat
	dc.w	arumasp4-arumapat

arumasp0	equ	$
; A01              Ｈサイズ 032 Ｖサイズ 024
	dc.b	$01+$01

	dc.b	$e0-2,$0e,$00,$00,$f0
; A02              Ｈサイズ 032 Ｖサイズ 024
	dc.b	$f8-2,$0e,$00,$0c,$f0

arumasp1	equ	$
; A01              Ｈサイズ 032 Ｖサイズ 024
	dc.b	$01+$01

	dc.b	$e8-2,$0e,$00,$00,$f0
; A03              Ｈサイズ 032 Ｖサイズ 016
	dc.b	$00-2,$0d,$00,$18,$f0

arumasp2	equ	$
; A04              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$20,$f0

arumasp3	equ	$
; A05              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$30,$f0

arumasp4	equ	$
; A06              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$40,$f0

;------------------------------------------------------------------------------
	end
