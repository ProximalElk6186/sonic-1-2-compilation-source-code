	list off
	include	equ.lib
	include macro.lib
	list on

	.public	belt
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk

dirspeed	equ	$36
colisize	equ	$38
beltflag	equ	$3a

fcolflag	equ	$38		;1: foot colition flag
falltimer	equ	$3e		;2: fall timer

*	globals	on

;------------------------------------------------------------------------------
belt:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	belt_move_tbl(pc,d0.w),d1
	jmp	belt_move_tbl(pc,d1.w)
belt_move_tbl:
	dc.w	beltinit-belt_move_tbl
	dc.w	beltmove-belt_move_tbl
beltinit:
	addq.b	#word,r_no0(a0)
*	move.l	#beltpat,patbase(a0)
*	move.w	#$c344,sproffset(a0)
*	move.b	#af_scra,actflg(a0)
*	move.b	#4,sprpri(a0)
*	move.b	#$10/2,sprhsize(a0)
	move.b	#$80,colisize(a0)
	move.b	userflag(a0),d1
	andi.b	#$0f,d1
	beq.b	?jump
	move.b	#$38,colisize(a0)
?jump:
	move.b	userflag(a0),d1
	andi.b	#$f0,d1
	ext.w	d1
	asr.w	#4,d1
	move.w	d1,dirspeed(a0)
beltmove:
	bsr.b	beltsub
beltfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	rts
?frameout:
	jmp	frameout
beltsub:
*$6d0-$6ad=$023
	moveq	#0,d2
	move.b	colisize(a0),d2
	move.w	d2,d3
	add.w	d3,d3
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d2,d0
	cmp.w	d3,d0
	bcc.b	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	addi.w	#$30,d1
	cmpi.w	#$30,d1
	bcc.b	?end
	btst.b	#cd_walk,cddat(a1)
	bne.b	?end
	move.w	dirspeed(a0),d0
	add.w	d0,xposi(a1)
?end:
	rts
;------------------------------------------------------------------------------
	comment				@
beltpat:
	dc.w	beltsp0-beltpat

beltsp0	equ	$
; KAGE             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8
					@
;------------------------------------------------------------------------------
	end
