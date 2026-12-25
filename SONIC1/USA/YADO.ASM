	list off
	include	equ.lib
	include macro.lib
	list on

	.public	yado,yadopat
	.extern	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	.extern	emycol_d,actwkchk,frameoutchk,kabecolchk

yado_time	equ	$30
yado_flag	equ	$32

*	globals	on
;------------------------------------------------------------------------------
yado:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yado_move_tbl(pc,d0.w),d1
	jmp	yado_move_tbl(pc,d1.w)
yado_move_tbl:
	dc.w	yadoinit-yado_move_tbl
	dc.w	yadomove-yado_move_tbl
yadoinit:
	move.l	#yadopat,patbase(a0)
	move.w	#$247b,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$28/2,sprhsize(a0)
	move.b	#17,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.b	#12+$c0,colino(a0)
	bsr.w	speedset
	bsr.w	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no0(a0)
	bchg.b	#cd_right,cddat(a0)
?end:
	rts
yadomove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	yadomove_tbl(pc,d0.w),d1
	jsr	yadomove_tbl(pc,d1.w)
	lea	yadochg,a1
	bsr.w	patchg
	bra.w	frameoutchk
yadomove_tbl:
	dc.w	yado_0-yadomove_tbl
	dc.w	yado_1-yadomove_tbl
yado_0:	;wait
	subq.w	#1,yado_time(a0)
	bpl.b	?jump
	addq.b	#word,r_no1(a0)
	move.w	#-$100,xspeed(a0)
	move.b	#1,mstno(a0)
	bchg.b	#cd_right,cddat(a0)
	bne.b	?jump
	neg.w	xspeed(a0)
?jump:
	rts

yado_1:	;move
	bsr.w	speedset2
	bsr.w	emycol_d
	cmpi.w	#-8,d1
	blt.b	?jump2
	cmpi.w	#12,d1
	bge.b	?jump2
	add.w	d1,yposi(a0)
	bsr.w	kabecolchk
	bne.b	?jump2
	rts
?jump2:
	subq.b	#word,r_no1(a0)
	move.w	#60-1,yado_time(a0)
	move.w	#$000,xspeed(a0)
	move.b	#0,mstno(a0)
	rts

;------------------------------------------------------------------------------
yadochg:
	dc.w	yadochg0-yadochg
	dc.w	yadochg1-yadochg
yadochg0:
	dc.b	08-1	;timer
	dc.b	00,-1
yadochg1:
	dc.b	08-1	;timer
	dc.b	00,03,01,04,00,03,02,05,-1
;------------------------------------------------------------------------------
yadopat:
	dc.w	yadosp0-yadopat
	dc.w	yadosp1-yadopat
	dc.w	yadosp2-yadopat
	dc.w	yadosp3-yadopat
	dc.w	yadosp4-yadopat
	dc.w	yadosp5-yadopat

yadosp0	equ	$
; Y01              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04+1

	dc.b	$f4,$08,$00,$00,$f4
	dc.b	$fc,$0e,$00,$03,$ec
	dc.b	$ec,$04,$00,$0f,$fc
	dc.b	$f4,$02,$00,$11,$0c
; Y04              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$04,$09,$00,$31,$fc

yadosp1	equ	$
; Y02              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04+1

	dc.b	$f4,$08,$00,$14,$f4
	dc.b	$fc,$0e,$00,$17,$ec
	dc.b	$ec,$04,$00,$0f,$fc
	dc.b	$f4,$02,$00,$11,$0c
; Y04              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$04,$09,$00,$31,$fc

yadosp2	equ	$
; Y03              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04+1

	dc.b	$f4,$09,$00,$23,$f4
	dc.b	$04,$0d,$00,$29,$ec
	dc.b	$ec,$04,$00,$0f,$fc
	dc.b	$f4,$02,$00,$11,$0c
; Y04              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$04,$09,$00,$31,$fc

yadosp3	equ	$
; Y01              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04+1

	dc.b	$f4,$08,$00,$00,$f4
	dc.b	$fc,$0e,$00,$03,$ec
	dc.b	$ec,$04,$00,$0f,$fc
	dc.b	$f4,$02,$00,$11,$0c
; Y05              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$04,$09,$00,$37,$fc

yadosp4	equ	$
; Y02              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04+1

	dc.b	$f4,$08,$00,$14,$f4
	dc.b	$fc,$0e,$00,$17,$ec
	dc.b	$ec,$04,$00,$0f,$fc
	dc.b	$f4,$02,$00,$11,$0c
; Y05              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$04,$09,$00,$37,$fc

yadosp5	equ	$
; Y03              Ｈサイズ 040 Ｖサイズ 040
	dc.b	$04+1

	dc.b	$f4,$09,$00,$23,$f4
	dc.b	$04,$0d,$00,$29,$ec
	dc.b	$ec,$04,$00,$0f,$fc
	dc.b	$f4,$02,$00,$11,$0c
; Y05              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$04,$09,$00,$37,$fc

;------------------------------------------------------------------------------
	end
