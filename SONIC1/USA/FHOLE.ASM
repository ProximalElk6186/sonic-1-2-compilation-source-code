	list off
	include	equ.lib
	include macro.lib
	list on

	.public	fhole
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk,rideonchk_h,ridechk,rideplayset2

*	globals	on

;------------------------------------------------------------------------------
fhole:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fhole_move_tbl(pc,d0.w),d1
	jmp	fhole_move_tbl(pc,d1.w)
fhole_move_tbl:
	dc.w	fholeinit-fhole_move_tbl
	dc.w	fholemove-fhole_move_tbl
	dc.w	fholeride-fhole_move_tbl
	dc.w	fholedie-fhole_move_tbl
	dc.w	fholeerase-fhole_move_tbl
fholeinit:
	addq.b	#word,r_no0(a0)
	move.l	#fholepat,patbase(a0)
	move.w	#$4000,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#5,sprpri(a0)
	tst.b	userflag(a0)
	bne.b	?jump
	move.b	#1,sprpri(a0)
	move.b	#word*3,r_no0(a0)
	rts
?jump:
fholemove:
	move.w	#$40/2,d1			*ride on length
	move.w	#-$14,d3
	bsr.w	rideonchk_h
	bsr.w	actionsub
	bra.w	fholefoutchk

fholeride:
	move.w	#$40/2,d1			*ride on length
	bsr.w	ridechk
	move.w	xposi(a0),d2
	move.w	#-$14,d3
	bsr.w	rideplayset2
	bsr.w	actionsub
	bra.w	fholefoutchk
	rts

fholefoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	rts
?frameout:
	bsr.w	frameout
	rts

fholedie:
	bsr.w	actionsub
	bra.w	fholefoutchk
fholeerase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
fholepat:
	dc.w	fholesp0-fholepat
	dc.w	fholesp1-fholepat

fholesp0	equ	$
; ANA_A            Ｈサイズ 064 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0,$0a,$00,$89,$e0
	dc.b	$f0,$0a,$08,$89,$08
	dc.b	$f8,$05,$00,$92,$f8
	dc.b	$08,$0c,$00,$96,$f0

fholesp1	equ	$
; ANA_B            Ｈサイズ 064 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8,$0f,$00,$9a,$e0
	dc.b	$e8,$0f,$08,$9a,$00
	dc.b	$08,$0d,$00,$aa,$e0
	dc.b	$08,$0d,$08,$aa,$00

;------------------------------------------------------------------------------
	end
