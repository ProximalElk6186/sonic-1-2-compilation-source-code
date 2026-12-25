;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	signal,signalpat
	xref	frameout,dualmodesub
	xref	actionsub,soundset

*	globals	on

;------------------------------------------------------------------------------
signal:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	signal_move_tbl(pc,d0.w),d1
	jmp	signal_move_tbl(pc,d1.w)
signal_move_tbl:
	dc.w	signalinit-signal_move_tbl
	dc.w	signalmove-signal_move_tbl
signalinit:
	addq.b	#word,r_no0(a0)
	move.l	#signalpat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#6,sprpri(a0)
signalmove:
	subq.b	#1,pattim(a0)
	bpl.s	.jump
	move.b	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#6,patno(a0)
	bcs.s	.jump
	move.b	#0,patno(a0)
.jump:
signalfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub

;------------------------------------------------------------------------------
signalpat:
	dc.w	signalsp0-signalpat
	dc.w	signalsp1-signalpat
	dc.w	signalsp2-signalpat
	dc.w	signalsp3-signalpat
	dc.w	signalsp4-signalpat
	dc.w	signalsp5-signalpat

signalsp0:
; Z5RIGHT01        Ｈサイズ 032 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0c,$0031,$f0
	spno	$00,$0c,$1031,$f0

signalsp1:
; Z5RIGHT02        Ｈサイズ 032 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0c,$0035,$f0
	spno	$00,$0c,$1035,$f0

signalsp2:
; Z5RIGHT03        Ｈサイズ 032 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0c,$0039,$f0
	spno	$00,$0c,$1039,$f0

signalsp3:
; Z5RIGHT04        Ｈサイズ 032 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0c,$003d,$f0
	spno	$00,$0c,$103d,$f0

signalsp4:
; Z5RIGHT05        Ｈサイズ 032 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0c,$0041,$f0
	spno	$00,$0c,$1041,$f0

signalsp5:
; Z5RIGHT06        Ｈサイズ 032 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0c,$0045,$f0
	spno	$00,$0c,$1045,$f0

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end

