;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	yukai,yukaipat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	emycol_d,emycol_d2,emycol_r,emycol_l
	xref	speedset,actwkchk,atariridesub,dualmodesub

yposi_m		equ	$30
xposi_m		equ	$32
yukaitimer	equ	$34
yukaiflag	equ	$36
yukaicnt	equ	$38
yukaiwtimer	equ	$3a

*	globals	on
;------------------------------------------------------------------------------
yukai:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yukai_move_tbl(pc,d0.w),d1
	jmp	yukai_move_tbl(pc,d1.w)
yukai_move_tbl:
	dc.w	yukaiinit-yukai_move_tbl
	dc.w	yukaimove-yukai_move_tbl
yukaiinit:
	addq.b	#word,r_no0(a0)
	move.l	#yukaipat,patbase(a0)
	move.w	#$42f0,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$c0/2,sprhsize(a0)
	move.b	#$30/2,sprvsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	bsr.w	yukaiset
yukaimove:
	move.w	xposi(a0),-(sp)
	tst.w	yukaiwtimer(a0)
	beq.s	.jump
	subq.w	#1,yukaiwtimer(a0)
	bne.s	.jump2
.jump:
	jsr	speedset2
	subq.w	#1,yukaitimer(a0)
	bne.s	.jump2
	bsr.w	yukaiset
.jump2:
	move.w	(sp)+,d4
	tst.b	actflg(a0)
	bpl.s	.jump3
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	bsr.w	atariridesub
.jump3:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.s	.frameout
	jmp	actionsub
.frameout:
	jmp	frameout
yukaiset:
	move.b	yukaicnt(a0),d0
	andi.w	#$18,d0
	lea	yukaitbl,a1
	lea	(a1,d0.w),a1
	move.w	(a1)+,xspeed(a0)
	move.w	(a1)+,yspeed(a0)
	move.w	(a1)+,yukaitimer(a0)
	addq.b	#8,yukaicnt(a0)
	move.w	#7,yukaiwtimer(a0)
	rts
yukaitbl:
	dc.w	$0100,$0000,$060,$000
	dc.w	$0000,$0100,$030,$000
	dc.w	-$100,-$040,$060,$000
	dc.w	$0000,-$100,$018,$000
;------------------------------------------------------------------------------
yukaipat:
	dc.w	yukaisp0-yukaipat
yukaisp0:
; YUKA_I           Ｈサイズ 064 Ｖサイズ 048
	dc.b	00,$0c

	spno	$e8,$0e,$0000,$a0
	spno	$00,$0e,$1000,$a0
	spno	$e8,$0e,$0006,$c0
	spno	$00,$0e,$1006,$c0
	spno	$e8,$0e,$0006,$e0
	spno	$00,$0e,$1006,$e0
	spno	$e8,$0e,$0006,$00
	spno	$00,$0e,$1006,$00
	spno	$e8,$0e,$0006,$20
	spno	$00,$0e,$1006,$20
	spno	$e8,$0e,$0006,$40
	spno	$00,$0e,$1006,$40

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end

