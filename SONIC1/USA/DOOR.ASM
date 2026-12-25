	list off
	include	equ.lib
	include macro.lib
	list on

	.public	door,atarichksub,doorpat
	.extern	frameout,frameout2,speedset2,sinset,playdieset
	.extern	actionsub,actwkchk,rideonchk_h,ridechk,rideplayset2
	.extern	frameoutchk,patchg,atariridesub

*	globals	on

doortimer	equ	$30
doortimer_m	equ	$32
doorflag	equ	$34
;------------------------------------------------------------------------------
door:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	door_move_tbl(pc,d0.w),d1
	jmp	door_move_tbl(pc,d1.w)
door_move_tbl:
	dc.w	doorinit-door_move_tbl
	dc.w	doormove-door_move_tbl
doorinit:
	addq.b	#word,r_no0(a0)
	move.l	#doorpat,patbase(a0)
	move.w	#$42e8,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
doormove:
	move.w	#$40,d1
	clr.b	mstno(a0)
	move.w	playerwk+xposi,d0
	add.w	d1,d0
	cmp.w	xposi(a0),d0
	bcs.b	?jump2
	sub.w	d1,d0
	sub.w	d1,d0
	cmp.w	xposi(a0),d0
	bcc.b	?jump2
	add.w	d1,d0
	cmp.w	xposi(a0),d0
	bcc.b	?jump
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump2
	bra.b	?jump1
?jump:
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump2
?jump1:
	move.b	#1,mstno(a0)
?jump2:
	lea	doorchg,a1
	bsr.w	patchg

	tst.b	patno(a0)
	bne.b	?jump3
	move.w	#($0c+22)/2,d1
	move.w	#$40/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
?jump3:
	bra.w	frameoutchk
;------------------------------------------------------------------------------
doorchg:
	dc.w	doorchg0-doorchg,doorchg1-doorchg
doorchg0:
	dc.b	01-1	;timer
	dc.b	08,07,06,05,04,03,02,01,00,-2,01
doorchg1:
	dc.b	01-1	;timer
	dc.b	00,01,02,03,04,05,06,07,08,-2,01
;------------------------------------------------------------------------------
doorpat:
	dc.w	doorsp0-doorpat
	dc.w	doorsp1-doorpat
	dc.w	doorsp2-doorpat
	dc.w	doorsp3-doorpat
	dc.w	doorsp4-doorpat
	dc.w	doorsp5-doorpat
	dc.w	doorsp6-doorpat
	dc.w	doorsp7-doorpat
	dc.w	doorsp8-doorpat
doorsp0	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$e0,$07,$08,$00,$f8
	dc.b	$00,$07,$08,$00,$f8

doorsp1	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$dc,$07,$08,$00,$f8
	dc.b	$04,$07,$08,$00,$f8

doorsp2	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$d8,$07,$08,$00,$f8
	dc.b	$08,$07,$08,$00,$f8

doorsp3	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$d4,$07,$08,$00,$f8
	dc.b	$0c,$07,$08,$00,$f8

doorsp4	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$d0,$07,$08,$00,$f8
	dc.b	$10,$07,$08,$00,$f8

doorsp5	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$cc,$07,$08,$00,$f8
	dc.b	$14,$07,$08,$00,$f8

doorsp6	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$c8,$07,$08,$00,$f8
	dc.b	$18,$07,$08,$00,$f8

doorsp7	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$c4,$07,$08,$00,$f8
	dc.b	$1c,$07,$08,$00,$f8

doorsp8	equ	$
; DOOR             Ｈサイズ 016 Ｖサイズ 032
	dc.b	$02

	dc.b	$c0,$07,$08,$00,$f8
	dc.b	$20,$07,$08,$00,$f8

;------------------------------------------------------------------------------
atarichksub:
	bsr.w	atarichk
	beq.b	?jump5
	bmi.w	?y_atari
*	move.w	d0,d1
*	addi.w	#22,d1
*	cmpi.w	#22*2,d1
*	bhi.b	?playdie
?x_atari:
	tst.w	d0
	beq.w	?jump8
	bmi.b	?jump3
	tst.w	xspeed(a1)
	bmi.b	?jump8
*	btst.b	#cd_right,cddat(a1)
*	bne.b	?jump5
	bra.b	?jump4
?jump3:
	tst.w	xspeed(a1)
	bpl.b	?jump8
*	btst.b	#cd_left,cddat(a1)
*	beq.b	?jump5
?jump4:
	sub.w	d0,xposi(a1)
	move.w	#0,mspeed(a1)
	move.w	#0,xspeed(a1)
?jump8:
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump7
	bset.b	#cd_push,cddat(a1)
	bset.b	#cd_push,cddat(a0)
	rts
?jump5:
	btst.b	#cd_push,cddat(a0)
	beq.b	?end
	move.w	#$0001,mstno(a1)
?jump7:
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
?end:
	rts
?y_atari:
	tst.w	yspeed(a1)
*	beq.b	?playdie
	bpl.b	?y_atari2
	tst.w	d3
	bpl.b	?y_atari2
	sub.w	d3,yposi(a1)
	move.w	#0,yspeed(a1)
*	neg.w	yspeed(a1)
?y_atari2:
	rts
*?playdie:
*	move.l	a0,-(sp)
*	movea.l	a1,a0
*	jsr	playdieset
*	move.l	(sp)+,a0
*	rts
atarichk:
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.b	?end
	move.w	d1,d3
	add.w	d3,d3
	cmp.w	d3,d0
	bhi.b	?end
	move.b	sprvs(a1),d3
	ext.w	d3
	add.w	d3,d2
	move.w	yposi(a1),d3
	sub.w	yposi(a0),d3
	add.w	d2,d3
	bmi.b	?end
	move.w	d2,d4
	add.w	d4,d4
	cmp.w	d4,d3
	bcc.b	?end

	tst.b	playerflag
	bmi.b	?end
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?end
	tst.w	editmode
	bne.b	?end

	move.w	d0,d5
	cmp.w	d0,d1
	bcc.b	?jump1
	add.w	d1,d1
	sub.w	d1,d0
	move.w	d0,d5
	neg.w	d5
?jump1:
	move.w	d3,d1
	cmp.w	d3,d2
	bcc.b	?jump2
	sub.w	d4,d3
	move.w	d3,d1
	neg.w	d1
?jump2:
	cmp.w	d1,d5
	bhi.b	?jump_y
?jump_x:
	moveq	#1,d4
	rts
?jump_y:
	moveq	#-1,d4
	rts
?end:
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
	end

yposi_m		equ	$30
*	globals	on

;------------------------------------------------------------------------------
door:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	door_move_tbl(pc,d0.w),d1
	jmp	door_move_tbl(pc,d1.w)
door_move_tbl:
	dc.w	doorinit-door_move_tbl
	dc.w	doormove-door_move_tbl
	dc.w	doormove2-door_move_tbl
doorinit:
	addq.b	#word,r_no0(a0)
	move.l	#doorpat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.w	yposi(a0),d0
	subi.w	#$20,d0
	move.w	d0,yposi_m(a0)
	move.b	#$16/2,sprhsize(a0)
	move.b	#5,sprpri(a0)
	tst.b	userflag(a0)
	beq.b	?jump
	move.b	#1,patno(a0)
	move.w	#$4000,sproffset(a0)
	move.b	#4,sprpri(a0)
	addq.b	#word,r_no0(a0)
?jump:
doormove:
	tst.w	switchflag
	beq.b	?jump
	sub.w	#1,yposi(a0)
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	beq.w	frameout
?jump:
	move.w	#($16+22)/2,d1
	move.w	#$20/2,d2
	bsr.w	atarichksub
doormove2:
	bsr.w	actionsub
doorfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts

