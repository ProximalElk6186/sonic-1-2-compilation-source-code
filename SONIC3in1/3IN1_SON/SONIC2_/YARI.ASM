;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	yari,yaripat
	xref	frameout,speedset2,soundset,frameoutchk,patchg,dualmodesub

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
	bsr.w	dualmodesub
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
	bpl.s	.end
	move.w	#1*60,yari_timer(a0)
	subq.b	#word,r_no0(a0)
	bchg.b	#0,mstno(a0)
.end:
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
	even
;------------------------------------------------------------------------------
yaripat:
	dc.w	yarisp0-yaripat
	dc.w	yarisp1-yaripat
	dc.w	yarisp2-yaripat
	dc.w	yarisp3-yaripat
	dc.w	yarisp4-yaripat
	dc.w	yarisp5-yaripat

yarisp0:
; 11yari1            Ｈサイズ 016 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$04,$0000,$f8

yarisp1:
; 11yari2            Ｈサイズ 032 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$0c,$0002,$f8

yarisp2:
; 11yari3            Ｈサイズ 048 Ｖサイズ 008
	dc.b	00,$02

	spno	$fc,$08,$0006,$f8
	spno	$fc,$08,$0003,$10

yarisp3:
; 19yari1            Ｈサイズ 008 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$01,$0009,$fc

yarisp4:
; 19yari2            Ｈサイズ 008 Ｖサイズ 032
	dc.b	00,$01

	spno	$e8,$03,$000b,$fc

yarisp5:
; 19yari3            Ｈサイズ 008 Ｖサイズ 048
	dc.b	00,$02

	spno	$d8,$02,$000b,$fc
	spno	$f0,$02,$000f,$fc

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
