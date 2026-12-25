;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	gem,gempat
	xref	frameout,frameout2,speedset2
	xref	actionsub,atariridesub,soundset,dualmodesub

*	globals	on

;------------------------------------------------------------------------------
gem:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	gem_move_tbl(pc,d0.w),d1
	jmp	gem_move_tbl(pc,d1.w)
gem_move_tbl:
	dc.w	geminit-gem_move_tbl
	dc.w	gemmove-gem_move_tbl
geminit:
	addq.b	#word,r_no0(a0)
	move.l	#gempat,patbase(a0)
	move.w	#$6392,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
gemmove:
	move.w	#$40/2,d1
	move.w	#$20/2,d2
	move.w	#$10,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
gemfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
	jmp	actionsub	;@@@	bra.w	actionsub

;------------------------------------------------------------------------------
gempat:
	dc.w	gemsp00-gempat
gemsp00:
; GEM              Hsize 064 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$0000,$e0
	spno	$f0,$0f,$0010,$00

;------------------------------------------------------------------------------

frameout_:			;@@@
	jmp	frameout	;@@@
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
