;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	step
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	emycol_d,emycol_d2,emycol_r,emycol_l,dualmodesub2
	xref	speedset,actwkchk2,atariridesub,frameoutchkx,kdaipat

step_timer	equ	$2c
step_flag	equ	$2e
step_no		equ	$2f
xposi_m		equ	$30
yposi_m		equ	$32
moveoffset	equ	$34
actwkadr	equ	$3c

;------------------------------------------------------------------------------
*stairs:
step:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	step_move_tbl(pc,d0.w),d1
	jsr	step_move_tbl(pc,d1.w)
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx
step_move_tbl:
	dc.w	stepinit-step_move_tbl
	dc.w	stepmove-step_move_tbl
	dc.w	stepmove2-step_move_tbl
stepinit:
	addq.b	#word,r_no0(a0)
	moveq	#moveoffset,d3
	moveq	#2,d4
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	moveq	#moveoffset+3*2,d3
	moveq	#-2,d4
?jump0:
	move.w	xposi(a0),d2
	movea.l	a0,a1
	moveq	#4-1,d1
	bra.b	?jump
?loop:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.w	?worknai		;z=0:ok	z=1:no
	move.b	#word*2,r_no0(a1)
?jump:
	move.b	actno(a0),actno(a1)
	move.l	#kdaipat,patbase(a1)
	move.w	#$6418,sproffset(a1)
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	userflag(a0),userflag(a1)
	move.w	d2,xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	yposi(a1),yposi_m(a1)
	addi.w	#$20,d2
	move.b	d3,step_no(a1)
	move.l	a0,actwkadr(a1)
	add.b	d4,d3
	dbra	d1,?loop
?worknai:
stepmove:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	stepkindtbl(pc,d0.w),d1
	jsr	stepkindtbl(pc,d1.w)
stepmove2:
	movea.l	actwkadr(a0),a2
	moveq	#0,d0
	move.b	step_no(a0),d0
	move.w	(a2,d0.w),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	swap	d6
*	andi.w	#$3c,d6
*	beq.b	?jump
	or.b	d6,step_flag(a2)
*?jump:
	rts
stepkindtbl:
	dc.w	step_wait-stepkindtbl	;0
	dc.w	step_down-stepkindtbl	;1
	dc.w	step_wait2-stepkindtbl	;2
	dc.w	step_down-stepkindtbl	;3
	dc.w	step_wait-stepkindtbl	;4
	dc.w	step_up-stepkindtbl	;5
	dc.w	step_wait2-stepkindtbl	;6
	dc.w	step_up-stepkindtbl	;7
step_wait:
	tst.w	step_timer(a0)
	bne.b	?jump2
	move.b	step_flag(a0),d0
	andi.b	#$30,d0
	beq.b	?end
?jump:
	move.w	#30,step_timer(a0)
?end:
	rts
?jump2:
	subq.w	#1,step_timer(a0)
	bne.b	?end
	addq.b	#1,userflag(a0)
	rts
step_wait2:
	tst.w	step_timer(a0)
	bne.b	?jump2
	move.b	step_flag(a0),d0
	andi.b	#$0c,d0
	beq.b	?end
?jump:
	move.w	#60,step_timer(a0)
?end:
	rts
?jump2:
	subq.w	#1,step_timer(a0)
	bne.b	?jump3
	addq.b	#1,userflag(a0)
	rts
?jump3:
	lea	moveoffset(a0),a1
	move.w	step_timer(a0),d0
	lsr.b	#2,d0
	andi.b	#1,d0
	move.w	d0,(a1)+
	eor.b	#1,d0
	move.w	d0,(a1)+
	eor.b	#1,d0
	move.w	d0,(a1)+
	eor.b	#1,d0
	move.w	d0,(a1)+
	rts
step_down:
	lea	moveoffset(a0),a1
	cmpi.w	#$80,(a1)
	beq.b	?end
	addq.w	#1,(a1)
	moveq	#0,d1
	move.w	(a1)+,d1
	swap	d1
	lsr.l	#1,d1
	move.l	d1,d2
	lsr.l	#1,d1
	move.l	d1,d3
	add.l	d2,d3
	swap	d1
	swap	d2
	swap	d3
	move.w	d3,(a1)+
	move.w	d2,(a1)+
	move.w	d1,(a1)+
?end:
	rts
step_up:
	lea	moveoffset(a0),a1
	cmpi.w	#$ff80,(a1)
	beq.b	?end
	subq.w	#1,(a1)
	moveq	#0,d1
	move.w	(a1)+,d1
	swap	d1
	asr.l	#1,d1
	move.l	d1,d2
	asr.l	#1,d1
	move.l	d1,d3
	add.l	d2,d3
	swap	d1
	swap	d2
	swap	d3
	move.w	d3,(a1)+
	move.w	d2,(a1)+
	move.w	d1,(a1)+
?end:
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
