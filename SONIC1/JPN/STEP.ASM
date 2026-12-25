	list off
	include	equ.lib
	include macro.lib
	list on

	.public	step,steppat
	.extern	actionsub,frameout,patchg,speedset2,soundset
	.extern	emycol_d,emycol_d2,emycol_r,emycol_l
	.extern	speedset,actwkchk2,rideonset,ridechk,atariridesub

xposi_m		equ	$30
yposi_m		equ	$32
step_timer	equ	$34
step_flag	equ	$36
step_no		equ	$37
moveoffset	equ	$38
actwkadr	equ	$3c

*	globals	on
;------------------------------------------------------------------------------
*stairs:
step:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	step_move_tbl(pc,d0.w),d1
	jsr	step_move_tbl(pc,d1.w)
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
step_move_tbl:
	dc.w	stepinit-step_move_tbl
	dc.w	stepmove-step_move_tbl
	dc.w	stepmove2-step_move_tbl
stepinit:
	addq.b	#word,r_no0(a0)
	moveq	#moveoffset,d3
	moveq	#1,d4
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	moveq	#moveoffset+3,d3
	moveq	#-1,d4
?jump0:
	move.w	xposi(a0),d2
	movea.l	a0,a1
	moveq	#4-1,d1
	bra.b	?jump
?loop:
	bsr.w	actwkchk2
	bne.w	?worknai		;z=0:ok	z=1:no
	move.b	#word*2,r_no0(a1)
?jump:
	move.b	#step_act,actno(a1)
	move.l	#steppat,patbase(a1)
*	move.w	#$4480,sproffset(a1)
	move.w	#$4000,sproffset(a1)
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
	move.b	(a2,d0.w),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	tst.b	d4
	bpl.b	?jump
	move.b	d4,step_flag(a2)
?jump:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?end
	move.b	#1,step_flag(a2)
?end:
	rts
stepkindtbl:
	dc.w	step_wait-stepkindtbl	;0
	dc.w	step_down-stepkindtbl	;1
	dc.w	step_wait2-stepkindtbl	;2
	dc.w	step_down-stepkindtbl	;3
step_wait:
	tst.w	step_timer(a0)
	bne.b	?jump2
	cmpi.b	#1,step_flag(a0)
	bne.b	?end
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
	tst.b	step_flag(a0)
	bpl.b	?end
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
	move.b	d0,(a1)+
	eor.b	#1,d0
	move.b	d0,(a1)+
	eor.b	#1,d0
	move.b	d0,(a1)+
	eor.b	#1,d0
	move.b	d0,(a1)+
	rts
step_down:
	lea	moveoffset(a0),a1
	cmpi.b	#$80,(a1)
	beq.b	?end
	addq.b	#1,(a1)
	moveq	#0,d1
	move.b	(a1)+,d1
	swap	d1
	lsr.l	#1,d1
	move.l	d1,d2
	lsr.l	#1,d1
	move.l	d1,d3
	add.l	d2,d3
	swap	d1
	swap	d2
	swap	d3
	move.b	d3,(a1)+
	move.b	d2,(a1)+
	move.b	d1,(a1)+
?end:
	rts
step_up:
	rts
;------------------------------------------------------------------------------
steppat:
	dc.w	stepsp0-steppat
stepsp0	equ	$
; UP_DOWN          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$0f,$00,$21,$f0

;------------------------------------------------------------------------------
	end

