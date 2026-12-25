	list off
	include	equ.lib
	include macro.lib
	list on

	.public	bobin,bobinpat
	.extern	frameout,patchg,actwkchk
	.extern	actionsub,soundset,atan,sinset,scoreup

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
	move.w	#$0380,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	#23+$c0,colino(a0)
bobinmove:
	tst.b	colicnt(a0)
	beq.w	?end
	clr.b	colicnt(a0)
	lea	playerwk,a1
	move.w	xposi(a0),d1
	move.w	yposi(a0),d2
	sub.w	xposi(a1),d1
	sub.w	yposi(a1),d2
	jsr	atan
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
	bcc.b	?end
	addq.b	#1,2(a2,d0.w)
?jump:
	moveq	#10/10,d0
	jsr	scoreup
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#tensuu_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#4,patno(a1)
?worknai:
?end:
	lea	bobinchg,a1
	bsr.w	patchg
bobinfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	bra.w	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	bra.w	frameout
;------------------------------------------------------------------------------
bobinchg:
	dc.w	bobinchg0-bobinchg,bobinchg1-bobinchg
bobinchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
bobinchg1:
	dc.b	04-1	;timer
	dc.b	01,02,01,02,-3,00
;------------------------------------------------------------------------------
bobinpat:
	dc.w	bobinsp0-bobinpat
	dc.w	bobinsp1-bobinpat
	dc.w	bobinsp2-bobinpat

bobinsp0	equ	$
; BOBIN01          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$07,$00,$00,$f0
	dc.b	$f0,$07,$08,$00,$00

bobinsp1	equ	$
; BOBIN02          Ｈサイズ 024 Ｖサイズ 024
	dc.b	$02

	dc.b	$f4,$06,$00,$08,$f4
	dc.b	$f4,$02,$08,$08,$04

bobinsp2	equ	$
; B0BIN03          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$07,$00,$0e,$f0
	dc.b	$f0,$07,$08,$0e,$00

;------------------------------------------------------------------------------
	end

