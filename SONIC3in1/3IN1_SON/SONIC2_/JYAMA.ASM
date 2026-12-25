;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	jyama,jyamapat
	xref	frameout,frameout2,speedset2
	xref	actionsub,atariridesub,soundset,dualmodesub

*	globals	on

;------------------------------------------------------------------------------
jyama:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	jyama_move_tbl(pc,d0.w),d1
	jmp	jyama_move_tbl(pc,d1.w)
jyama_move_tbl:
	dc.w	jyamainit-jyama_move_tbl
	dc.w	jyamamove-jyama_move_tbl
jyamainit:
	addq.b	#word,r_no0(a0)
	move.l	#jyamapat,patbase(a0)
	move.w	#$66c0,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$26/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
jyamamove:
*	move.w	#($26+22)/2,d1
	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	#$10,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
jyamafoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub

;------------------------------------------------------------------------------
jyamapat:
	dc.w	jyamasp0-jyamapat

jyamasp0:
; JAMA             Ｈサイズ 048 Ｖサイズ 032
	dc.b	00,$02

	spno	$f0,$0b,$0000,$e8
	spno	$f0,$0b,$000c,$00
	even
;------------------------------------------------------------------------------
	end

jyamasp0:
; JHAMA            Ｈサイズ 064 Ｖサイズ 032
	dc.b	00,$02

	spno	$f0,$0f,$0000,$e0
	spno	$f0,$0f,$0010,$00

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
