	list off
	include	equ.lib
	include macro.lib
	list on

	.public	jyama,jyamapat,taki
	.extern	frameout,frameout2,speedset2
	.extern	actionsub,atariridesub,soundset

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
	move.w	#$63d0,sproffset(a0)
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
	bsr.w	actionsub
jyamafoutchk:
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
taki:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	taki_move_tbl(pc,d0.w),d1
	jmp	taki_move_tbl(pc,d1.w)
taki_move_tbl:
	dc.w	takiinit-taki_move_tbl
	dc.w	takimove-taki_move_tbl
takiinit:
	addq.b	#word,r_no0(a0)
	move.b	#af_scra,actflg(a0)
takimove:
	move.b	systemtimer+3,d0
	andi.b	#$3f,d0
	bne.b	?jump
	move.w	#$d0,d0
	jsr	soundset
?jump:
takifoutchk:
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
jyamapat:
	dc.w	jyamasp0-jyamapat

jyamasp0	equ	$
; JAMA             Ｈサイズ 048 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0b,$00,$00,$e8
	dc.b	$f0,$0b,$00,$0c,$00

;------------------------------------------------------------------------------
	end

jyamasp0	equ	$
; JHAMA            Ｈサイズ 064 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0,$0f,$00,$00,$e0
	dc.b	$f0,$0f,$00,$10,$00

;------------------------------------------------------------------------------
