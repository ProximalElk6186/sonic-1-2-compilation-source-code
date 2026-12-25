;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	hammar,hammarpat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	emycol_d,emycol_d2,emycol_r,emycol_l
	xref	speedset,actwkchk,atariridesub,dualmodesub

vlength		equ	$2e
yposi_m		equ	$30
yposi_mm	equ	$32
xposi_m		equ	$34
hammartimer	equ	$36
hammarflag	equ	$38
moveoffset	equ	$3a
moveoffset_m	equ	$3c
switchno	equ	$3e

*	globals	on
;------------------------------------------------------------------------------
hammar:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	hammar_move_tbl(pc,d0.w),d1
	jmp	hammar_move_tbl(pc,d1.w)
hammar_move_tbl:
	dc.w	hammarinit-hammar_move_tbl
	dc.w	hammarmove-hammar_move_tbl
hammarinittbl:
	dc.b	$80/2,$18/2,$40,$01	;0:
	dc.b	$20/2,$40/2,$40,$01	;1:
*x000xxxx patno
*xxxx0000 move kind
*1xxx0000 switch
hammarinit:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#2,d0
	andi.w	#$1c,d0
	lea	hammarinittbl(pc,d0.w),a3
	move.b	(a3)+,sprhsize(a0)
	move.b	(a3)+,vlength(a0)
	lsr.w	#2,d0
	move.b	d0,patno(a0)
	bne.b	?jump
	move.b	#$d8/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
?jump:
	move.l	#hammarpat,patbase(a0)
	move.w	#$2000,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)

	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)

	moveq	#0,d0
	move.b	(a3)+,d0
	move.w	d0,moveoffset_m(a0)

*	moveq	#0,d0
*	move.b	userflag(a0),d0
*	bpl.b	?end
*	andi.b	#$0f,d0
*	move.b	d0,switchno(a0)
*	move.b	(a3),userflag(a0)
*	lea	flagworkcnt,a2
*	moveq	#0,d0
*	move.b	cdsts(a0),d0
*	beq.b	?end
*	bclr.b	#7,2(a2,d0.w)
*?end:
	andi.b	#15,userflag(a0)
hammarmove:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	hammarkindtbl(pc,d0.w),d1
	jsr	hammarkindtbl(pc,d1.w)
	move.w	(sp)+,d4
	tst.b	actflg(a0)
	bpl.b	?jump
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	vlength(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	jsr	atariridesub	;@@@	bsr.w	atariridesub
?jump:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	jmp	frameout
hammarkindtbl:
	dc.w	hammar_stop-hammarkindtbl	;0
	dc.w	hammar_updown-hammarkindtbl	;1
hammar_stop:
	rts
hammar_updown:
	tst.b	hammarflag(a0)
	bne.b	?jump4
	tst.w	moveoffset(a0)
	beq.b	?jump2
	subq.w	#8,moveoffset(a0)
	bra.b	?end
?jump2:
	subq.w	#1,hammartimer(a0)
	bpl.b	?end
	move.w	#90,hammartimer(a0)
	move.b	#1,hammarflag(a0)
?jump4:
	move.w	moveoffset(a0),d0
	cmp.w	moveoffset_m(a0),d0
	beq.b	?jump5
	addq.w	#8,moveoffset(a0)
	bra.b	?end
?jump5:
	subq.w	#1,hammartimer(a0)
	bpl.b	?end
	move.w	#90,hammartimer(a0)
	clr.b	hammarflag(a0)
?end:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	#$40,d0
?jump:
	move.w	yposi_m(a0),d1
	add.w	d0,d1
	move.w	d1,yposi(a0)
?jump3:
	rts

;------------------------------------------------------------------------------
hammarpat:
	dc.w	hammarsp00-hammarpat
	dc.w	hammarsp01-hammarpat
hammarsp00:
; PISTON.DS        Hsize 128 Vsize 128
	dc.b	$00,$0a

	spno	$c0+$34,$0e,$0001,$c0
	spno	$c0+$34,$0e,$0801,$e0
	spno	$c0+$34,$0e,$0001,$00
	spno	$c0+$34,$0e,$0801,$20
	spno	$d8+$34,$07,$000d,$d8
	spno	$f8+$34,$07,$000d,$d8
	spno	$18+$34,$07,$000d,$d8
	spno	$d8+$34,$07,$000d,$18
	spno	$f8+$34,$07,$000d,$18
	spno	$18+$34,$07,$000d,$18

hammarsp01:
; PILEDRVR.DS      Hsize 032 Vsize 064
	dc.b	$00,$04

	spno	$e0,$07,$0057,$f0
	spno	$e0,$07,$0857,$00
	spno	$00,$07,$1057,$f0
	spno	$00,$07,$1857,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
