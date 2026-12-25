;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	tswitch,tswitchpat
	xref	frameoutchk,speedset2
	xref	actionsub,atariridesub,soundset,dualmodesub

tsukamaruflag	equ	$30	;4:

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
tswitch:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tswitch_move_tbl(pc,d0.w),d1
	jmp	tswitch_move_tbl(pc,d1.w)
tswitch_move_tbl:
	dc.w	tswitchinit-tswitch_move_tbl
	dc.w	tswitchmove-tswitch_move_tbl
tswitchinit:
	addq.b	#word,r_no0(a0)
	move.l	#tswitchpat,patbase(a0)
	move.w	#$640e,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
tswitchmove:
	lea	tsukamaruflag(a0),a2
	lea	playerwk,a1
	move.w	swdata1+0,d0
	bsr.b	?sub
	lea	playerwk2,a1
	addq.w	#1,a2
	move.w	swdata2+0,d0
	bsr.b	?sub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?sub:
	tst.b	(a2)
	beq.b	?jump4
	andi.b	#$70,d0
	beq.w	?end
	clr.b	playerflag(a1)
	clr.b	(a2)
	move.b	#18,2(a2)		;wait 0?3 sec
	andi.w	#$0f00,d0
	beq.b	?jump00
	move.b	#60,2(a2)		;wait 1?0 sec
?jump00:
	move.w	#-$300,yspeed(a1)
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lea	switchflag,a3
	lea	(a3,d0.w),a3
	bclr.b	#0,(a3)
	move.b	#0,patno(a0)
	tst.w	tsukamaruflag(a0)
	beq.b	?jump
	move.b	#1,patno(a0)
?jump:
	bra.w	?end
?jump4:
	tst.b	2(a2)
	beq.b	?jump3
	subq.b	#1,2(a2)
	bne.w	?end
?jump3:
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addi.w	#$0c,d0
	cmpi.w	#$18,d0
	bcc.w	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	subi.w	#$28,d1
	cmpi.w	#$10,d1
	bcc.w	?end

	tst.b	playerflag(a1)
	bmi.b	?end
	cmpi.b	#word*2,r_no0(a1)	*playerwk+r_no0
	bcc.b	?end
	tst.w	editmode
	bne.b	?end

	clr.w	xspeed(a1)
	clr.w	yspeed(a1)
	clr.w	mspeed(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$30,yposi(a1)
	move.b	#20,mstno(a1)
	move.b	#1,playerflag(a1)
	move.b	#1,(a2)
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lea	switchflag,a3
	bset.b	#0,(a3,d0.w)
	move.w	#$cd,d0
	jsr	soundset
	move.b	#0,patno(a0)
	tst.w	tsukamaruflag(a0)
	beq.b	?jump2
	move.b	#1,patno(a0)
?jump2:
?end:
	rts

;------------------------------------------------------------------------------
tswitchpat:
	dc.w	tswitchsp00-tswitchpat
	dc.w	tswitchsp01-tswitchpat
tswitchsp00:
; SWICH            Hsize 016 Vsize 096
	dc.b	$00,$03

	spno	$d0,$07,$0000,$f8
	spno	$f0,$07,$0000,$f8
	spno	$10,$07,$0008,$f8

tswitchsp01:
; SWICH            Hsize 016 Vsize 096
	dc.b	$00,$03

	spno	$d0+4,$07,$0000,$f8
	spno	$f0+4,$07,$0000,$f8
	spno	$10+4,$07,$0008,$f8

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
