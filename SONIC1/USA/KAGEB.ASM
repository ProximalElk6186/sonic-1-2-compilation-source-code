	list off
	include	equ.lib
	include macro.lib
	list on

	.public	kageb,kagebpat
	.extern	frameout
	.extern	actionsub,atarichksub

*	globals	on

;------------------------------------------------------------------------------
kageb:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	kageb_move_tbl(pc,d0.w),d1
	jmp	kageb_move_tbl(pc,d1.w)
kageb_move_tbl:
	dc.w	kagebinit-kageb_move_tbl
	dc.w	kagebmove-kageb_move_tbl
	dc.w	kagebmove2-kageb_move_tbl
kagebinit:
	addq.b	#word,r_no0(a0)
	move.l	#kagebpat,patbase(a0)
	move.w	#$434c,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#6,sprpri(a0)
	move.b	userflag(a0),patno(a0)
	bclr.b	#4,patno(a0)
	beq.b	?jump
	addq.b	#word,r_no0(a0)
	bra.b	kagebmove2
?jump:
kagebmove:
	move.w	#($10+22)/2,d1
	move.w	#$50/2,d2
	bsr.w	atarichksub
kagebmove2:
	bsr.w	actionsub
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts

;------------------------------------------------------------------------------
kagebpat:
	dc.w	kagebsp0-kagebpat
	dc.w	kagebsp1-kagebpat
	dc.w	kagebsp2-kagebpat

kagebsp0	equ	$
; KAGE_B           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$04

	dc.b	$e0,$05,$00,$04,$f8
; KAGE_C           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f0,$05,$00,$08,$f8
	dc.b	$00,$05,$00,$08,$f8
	dc.b	$10,$05,$00,$08,$f8

kagebsp1	equ	$
; KAGE_C           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$04

	dc.b	$e0,$05,$00,$08,$f8
	dc.b	$f0,$05,$00,$08,$f8
	dc.b	$00,$05,$00,$08,$f8
	dc.b	$10,$05,$00,$08,$f8

kagebsp2	equ	$
; KAGE_A           Ｈサイズ 016 Ｖサイズ 032
	dc.b	$04

	dc.b	$e0,$05,$00,$00,$f8
	dc.b	$f0,$05,$00,$00,$f8
	dc.b	$00,$05,$00,$00,$f8
	dc.b	$10,$05,$00,$00,$f8

;------------------------------------------------------------------------------
	end
