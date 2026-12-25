;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	kageb,kagebpat
	xref	frameout,dualmodesub
	xref	actionsub,atariridesub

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
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#6,sprpri(a0)
	move.b	userflag(a0),patno(a0)
	bclr.b	#4,patno(a0)
	beq.s	.jump
	addq.b	#word,r_no0(a0)
	bra.s	kagebmove2
.jump:
kagebmove:
	move.w	#($10+22)/2,d1
	move.w	#$50/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
kagebmove2:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub

;------------------------------------------------------------------------------
kagebpat:
	dc.w	kagebsp0-kagebpat
	dc.w	kagebsp1-kagebpat
	dc.w	kagebsp2-kagebpat

kagebsp0:
; KAGE_B           Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$04

	spno	$e0,$05,$0004,$f8
; KAGE_C           Ｈサイズ 016 Ｖサイズ 016
	spno	$f0,$05,$0008,$f8
	spno	$00,$05,$0008,$f8
	spno	$10,$05,$0008,$f8

kagebsp1:
; KAGE_C           Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$04

	spno	$e0,$05,$0008,$f8
	spno	$f0,$05,$0008,$f8
	spno	$00,$05,$0008,$f8
	spno	$10,$05,$0008,$f8

kagebsp2:
; KAGE_A           Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$04

	spno	$e0,$05,$0000,$f8
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8
	spno	$10,$05,$0000,$f8
	even
;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
