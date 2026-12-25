;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	fblock,fblockpat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	emycol_d,emycol_d2,emycol_r,emycol_l
	xref	speedset,actwkchk,atariridesub,dualmodesub

yposi_m		equ	$30
yposi_mm	equ	$32
fblocktimer	equ	$34

*	globals	on
;------------------------------------------------------------------------------
fblock:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fblock_move_tbl(pc,d0.w),d1
	jmp	fblock_move_tbl(pc,d1.w)
fblock_move_tbl:
	dc.w	fblockinit-fblock_move_tbl
	dc.w	fblockmove-fblock_move_tbl
fblockinit:
	addq.b	#word,r_no0(a0)
	move.b	#15,sprvs(a0)
	move.b	#15,sprhs(a0)
	move.l	#fblockpat,patbase(a0)
	move.w	#$4000,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	#$5c0,yposi_mm(a0)
*	move.b	#2,userflag(a0)
fblockmove:
	tst.b	actflg(a0)
	bpl.s	.jump
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	fblockkindtbl(pc,d0.w),d1
	jsr	fblockkindtbl(pc,d1.w)
	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
.jump:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
fblockkindtbl:
	dc.w	fblock_stop-fblockkindtbl	;0
	dc.w	fblock_mv-fblockkindtbl		;1
	dc.w	fblock_mvd-fblockkindtbl	;2
	dc.w	fblock_down-fblockkindtbl	;3
	dc.w	fblock_mv2-fblockkindtbl	;4
fblock_stop:
	rts
fblock_mvd:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.s	.jump
	neg.w	d0
.jump:
	cmpi.w	#$90,d0
	bcc.s	.end
	move.b	#3,userflag(a0)
.end:
fblock_mv:
	moveq	#0,d0
	move.b	sysdirec5,d0
	btst.b	#3,userflag(a0)
	beq.s	.jump
	neg.w	d0
	add.w	#$10,d0
.jump:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
	rts

	ifne	0
	comment				@
	subq.w	#1,fblocktimer(a0)
	bpl.s	.end
	move.w	#64-1,fblocktimer(a0)
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bne.s	.jump
	addi.w	#16,d0
.jump:
	move.w	d0,yposi(a0)
.end:
	rts
					@
	endc
fblock_down:
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	bsr.w	emycol_d
	tst.w	d1
	bpl.w	.jump2
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	move.w	yposi(a0),yposi_m(a0)
*	move.w	yposi_mm(a0),d0
*	cmp.w	yposi(a0),d0
*	bcc.s	.jump2
*	move.w	d0,yposi(a0)
*	move.w	d0,yposi_m(a0)
	move.b	#4,userflag(a0)
	move.w	(a1),d0
	andi.w	#$3ff,d0
	cmpi.w	#$16a,d0		*#744,d0
	bcc.s	.jump2
	move.b	#0,userflag(a0)
.jump2:
	rts
fblock_mv2:
	moveq	#0,d0
	move.b	sysdirec4,d0
	lsr.w	#3,d0
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
	rts

;------------------------------------------------------------------------------
fblockpat:
	dc.w	fblocksp0-fblockpat
fblocksp0:
;                  Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$01

	spno	$f0,$0f,$0001,$f0

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
