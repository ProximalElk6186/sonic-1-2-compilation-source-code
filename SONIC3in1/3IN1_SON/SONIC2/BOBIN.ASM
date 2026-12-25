;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	bobin,bobinpat
	xref	frameout,patchg,actwkchk,frameoutchk,dualmodesub
	xref	actionsub,soundset,atan,sinset,scoreups

*	globals	on
jumpflag	equ	$3c		;1: jumpflag

bobinjump	equ	$0700
;------------------------------------------------------------------------------
bobin:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bobin_move_tbl(pc,d0.w),d1
	jmp	bobin_move_tbl(pc,d1.w)
bobin_move_tbl:
	dc.w	bobininit-bobin_move_tbl
	dc.w	bobinmove-bobin_move_tbl
bobininit:
	addq.b	#word,r_no0(a0)
	move.l	#bobinpat,patbase(a0)
	move.w	#$439a,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	#23+$c0,colino(a0)
bobinmove:
	move.b	colicnt(a0),d0
	beq.w	?end
	lea	playerwk,a1
	bclr.b	#0,colicnt(a0)
	beq.b	?jump00
	bsr.b	?sub
?jump00:
	lea	playerwk2,a1
	bclr.b	#1,colicnt(a0)
	beq.b	?jump01
	bsr.b	?sub
?jump01:
	clr.b	colicnt(a0)
	bra.w	?end
?sub:
	move.w	xposi(a0),d1
	move.w	yposi(a0),d2
	sub.w	xposi(a1),d1
	sub.w	yposi(a1),d2
	jsr	atan
	move.b	gametimer+0,d1
	andi.w	#3,d1
	add.w	d1,d0
	jsr	sinset
	muls	#-bobinjump,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a1)
	muls	#-bobinjump,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_ballj,cddat(a1)
	bclr.b	#cd_push,cddat(a1)
	clr.b	jumpflag(a1)
	move.b	#1,mstno(a0)
	move.w	#$b4,d0
	jsr	soundset
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?jump
	cmpi.b	#10+$80,2(a2,d0.w)
	bcc.b	?jump2
	addq.b	#1,2(a2,d0.w)
?jump:
	moveq	#10/10,d0
	movea.w	a1,a3			;scoreups use
	jsr	scoreups
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#tensuu_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#4,patno(a1)
?worknai:
?jump2:
	rts
?end:
	lea	bobinchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
;------------------------------------------------------------------------------
bobinchg:
	dc.w	bobinchg0-bobinchg,bobinchg1-bobinchg
bobinchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
bobinchg1:
	dc.b	04-1	;timer
	dc.b	01,00,01,-3,00
;;;	even
;------------------------------------------------------------------------------
bobinpat:
	dc.w	bobinsp00-bobinpat
	dc.w	bobinsp01-bobinpat
bobinsp00:
; BOBIN1           Hsize 048 Vsize 048
	dc.b	$00,$02

	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0800,$00

bobinsp01:
; BOBIN2           Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$ec,$0b,$0008,$e8
	spno	$ec,$0b,$0808,$00
	spno	$0c,$05,$0014,$f0
	spno	$0c,$05,$0814,$00

	ifnz	0
bobinpat:
	dc.w	bobinsp0-bobinpat
	dc.w	bobinsp1-bobinpat
	dc.w	bobinsp2-bobinpat

bobinsp0:
; BOBIN01          Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$02

	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0800,$00

bobinsp1:
; BOBIN02          Ｈサイズ 024 Ｖサイズ 024
	dc.b	00,$02

	spno	$f4,$06,$0008,$f4
	spno	$f4,$02,$0808,$04

bobinsp2:
; B0BIN03          Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$02

	spno	$f0,$07,$000e,$f0
	spno	$f0,$07,$080e,$00
;;;	even
	endif
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
