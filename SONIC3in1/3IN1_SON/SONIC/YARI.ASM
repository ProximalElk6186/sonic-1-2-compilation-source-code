	list off
	include	equ.lib
	include macro.lib
	list on

	.public	yari,yaripat
	.extern	frameout,speedset2,soundset,frameoutchk,patchg

yari_timer	equ	$30

*	globals	on

;------------------------------------------------------------------------------
yari:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yari_move_tbl(pc,d0.w),d1
	jmp	yari_move_tbl(pc,d1.w)
yari_move_tbl:
	dc.w	yariinit-yari_move_tbl
	dc.w	yarimove-yari_move_tbl
	dc.w	yariwait-yari_move_tbl
yariinit:
	addq.b	#word,r_no0(a0)
	move.l	#yaripat,patbase(a0)
	move.w	#$03cc,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),mstno(a0)
	move.b	#$28/2,sprhsize(a0)
	move.w	#1*60,yari_timer(a0)
yarimove:
	lea	yarichg,a1
	bsr.w	patchg
	moveq	#0,d0
	move.b	patno(a0),d0
	move.b	yaricolitbl(pc,d0.w),colino(a0)
	bra.w	frameoutchk
yaricolitbl:
	dc.b	27+$80,28+$80,29+$80
	dc.b	30+$80,31+$80,32+$80
yariwait:
	subq.w	#1,yari_timer(a0)
	bpl.b	?end
	move.w	#1*60,yari_timer(a0)
	subq.b	#word,r_no0(a0)
	bchg.b	#0,mstno(a0)
?end:
	bra.w	frameoutchk
;------------------------------------------------------------------------------
yarichg:
	dc.w	yarichg0-yarichg,yarichg1-yarichg
	dc.w	yarichg2-yarichg,yarichg3-yarichg
yarichg0:
	dc.b	04-1	;timer
	dc.b	01,02,-4
yarichg1:
	dc.b	04-1	;timer
	dc.b	01,00,-4
yarichg2:
	dc.b	04-1	;timer
	dc.b	04,05,-4
yarichg3:
	dc.b	04-1	;timer
	dc.b	04,03,-4
;------------------------------------------------------------------------------
yaripat:
	dc.w	yarisp0-yaripat
	dc.w	yarisp1-yaripat
	dc.w	yarisp2-yaripat
	dc.w	yarisp3-yaripat
	dc.w	yarisp4-yaripat
	dc.w	yarisp5-yaripat

yarisp0	equ	$
; 11yari1            Ｈサイズ 016 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$04,$00,$00,$f8

yarisp1	equ	$
; 11yari2            Ｈサイズ 032 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$0c,$00,$02,$f8

yarisp2	equ	$
; 11yari3            Ｈサイズ 048 Ｖサイズ 008
	dc.b	$02

	dc.b	$fc,$08,$00,$06,$f8
	dc.b	$fc,$08,$00,$03,$10

yarisp3	equ	$
; 19yari1            Ｈサイズ 008 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$01,$00,$09,$fc

yarisp4	equ	$
; 19yari2            Ｈサイズ 008 Ｖサイズ 032
	dc.b	$01

	dc.b	$e8,$03,$00,$0b,$fc

yarisp5	equ	$
; 19yari3            Ｈサイズ 008 Ｖサイズ 048
	dc.b	$02

	dc.b	$d8,$02,$00,$0b,$fc
	dc.b	$f0,$02,$00,$0f,$fc

;------------------------------------------------------------------------------
	end
