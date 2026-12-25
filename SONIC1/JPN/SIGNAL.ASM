	list off
	include	equ.lib
	include macro.lib
	list on

	.public	signal,signalpat
	.extern	frameout
	.extern	actionsub,soundset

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
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#6,sprpri(a0)
signalmove:
	subq.b	#1,pattim(a0)
	bpl.b	?jump
	move.b	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#6,patno(a0)
	bcs.b	?jump
	move.b	#0,patno(a0)
?jump:
signalfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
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

signalsp0	equ	$
; Z5RIGHT01        Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0c,$00,$31,$f0
	dc.b	$00,$0c,$10,$31,$f0

signalsp1	equ	$
; Z5RIGHT02        Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0c,$00,$35,$f0
	dc.b	$00,$0c,$10,$35,$f0

signalsp2	equ	$
; Z5RIGHT03        Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0c,$00,$39,$f0
	dc.b	$00,$0c,$10,$39,$f0

signalsp3	equ	$
; Z5RIGHT04        Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0c,$00,$3d,$f0
	dc.b	$00,$0c,$10,$3d,$f0

signalsp4	equ	$
; Z5RIGHT05        Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0c,$00,$41,$f0
	dc.b	$00,$0c,$10,$41,$f0

signalsp5	equ	$
; Z5RIGHT06        Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0c,$00,$45,$f0
	dc.b	$00,$0c,$10,$45,$f0

;------------------------------------------------------------------------------
	end

