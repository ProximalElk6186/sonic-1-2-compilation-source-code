	list off
	include	equ.lib
	include macro.lib
	list on

	.public	bgspr
	.public	hassyapat

	.extern	actionsub,frameout
	.extern	hashipat

*	globals	on

;------------------------------------------------------------------------------
bgspr:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bgspr_move_tbl(pc,d0.w),d1
	jmp	bgspr_move_tbl(pc,d1.w)
bgspr_move_tbl:
	dc.w	bgsprinit-bgspr_move_tbl
	dc.w	bgsprmove-bgspr_move_tbl
bgsprinit:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	mulu	#10,d0
	lea	bgsprtbl(pc,d0.w),a1
	move.l	(a1)+,patbase(a0)
	move.w	(a1)+,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	(a1)+,patno(a0)
	move.b	(a1)+,sprhsize(a0)
	move.b	(a1)+,sprpri(a0)
	move.b	(a1)+,colino(a0)
bgsprmove:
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
*	move.l	#bgsprpat,patbase(a0)
*	move.w	#$0000,sproffset(a0)
*	ori.b	#af_scra,actflg(a0)
*	move.b	#$40/2,sprhsize(a0)
*	move.b	#3,sprpri(a0)
*	move.b	#1,colino(a0)
dclwb	macro	aa,bb,cc,dd,ee,ff
	dc.l	aa
	dc.w	bb
	dc.b	cc,dd,ee,ff
	endm
bgsprtbl:
	dclwb	hassyapat,$44d8,00,$10/2,2,$00	;00: hassya kou
	dclwb	hassyapat,$44d8,00,$10/2,2,$00	;01: hassya kou
	dclwb	hassyapat,$44d8,00,$10/2,2,$00	;02: hassya kou
	dclwb	hashipat ,$438e,01,$20/2,1,$00	;03: hashi pole

;------------------------------------------------------------------------------
hassyapat:
	dc.w	hassyasp0-hassyapat
hassyasp0	equ	$
; HASSYA           Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$00,$00,$f8

;------------------------------------------------------------------------------
	end
