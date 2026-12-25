;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	ldai,ldaipat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	actwkchk,atariridesub,dualmodesub,frameoutchkx
	xref	togedamegesub

yposi_m		equ	$30
yposi_mm	equ	$32
xposi_m		equ	$34
ldaitimer	equ	$36
ldaiflag	equ	$38
moveoffset	equ	$3a
switchno	equ	$3c

;------------------------------------------------------------------------------
ldai:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ldai_move_tbl(pc,d0.w),d1
	jmp	ldai_move_tbl(pc,d1.w)
ldai_move_tbl:
	dc.w	ldaiinit-ldai_move_tbl
	dc.w	ldaimove-ldai_move_tbl
ldaiinittbl:
	dc.b	$80/2,$20/2,0,0	;0:
*x000xxxx patno
*0xxxx000 move kind
*1xxx0000 switch
ldaiinit:
	addq.b	#word,r_no0(a0)
	move.l	#ldaipat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#2,d0
	andi.w	#$1c,d0
	lea	ldaiinittbl(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2)+,sprvsize(a0)
	move.b	(a2)+,patno(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	andi.w	#15,userflag(a0)
ldaimove:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.w	ldaikindtbl(pc,d0.w),d1
	jsr	ldaikindtbl(pc,d1.w)
	move.w	(sp)+,d4
	tst.b	actflg(a0)
	bpl.b	?jump2
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	swap	d6
	andi.w	#$03,d6
	beq.b	?jump2
	move.b	d6,d0
	andi.b	#$01,d0
	beq.b	?jump
	lea	playerwk,a1
	jsr	togedamegesub	;@@@	bsr.w	togedamegesub
	bclr.b	#cd_push,cddat(a0)
?jump:
	andi.b	#$02,d6
	beq.b	?jump2
	lea	playerwk2,a1
	jsr	togedamegesub	;@@@	bsr.w	togedamegesub
	bclr.b	#cd_push2,cddat(a0)
?jump2:
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx

ldaikindtbl:
	dc.w	ldai_wait-ldaikindtbl	;0
	dc.w	ldai_move-ldaikindtbl	;1
ldai_wait:
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	btst.b	#cd_jump,cddat(a1)
	bne.b	?end
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addi.w	#$00c0,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	subi.w	#$40+$c0,d0
?jump:
	cmpi.w	#$0080,d0
	bcc.b	?end
	move.w	yposi(a1),d0
	sub.w	yposi(a0),d0
	addi.w	#$0010,d0
	cmpi.w	#$0020,d0
	bcc.b	?end
	move.b	#1*2,userflag(a0)
	move.w	#$80,ldaitimer(a0)
?end:
	rts
ldai_move:
	tst.w	ldaitimer(a0)
	beq.b	?end
	subq.w	#1,ldaitimer(a0)
	moveq	#-1,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
?jump:
	add.w	d0,xposi(a0)
?end:
	rts

;------------------------------------------------------------------------------
ldaipat:
	dc.w	ldaisp00-ldaipat
ldaisp00:
; DERUDAI          Hsize 048 Vsize 032
	dc.b	$00,$06

	spno	$f0,$05,$242c,$c0
	spno	$00,$05,$242c,$c0
	spno	$f0,$07,$6040,$d0
	spno	$f0,$0f,$6048,$e0
	spno	$f0,$0f,$6048,$00
	spno	$f0,$0f,$6048,$20

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
