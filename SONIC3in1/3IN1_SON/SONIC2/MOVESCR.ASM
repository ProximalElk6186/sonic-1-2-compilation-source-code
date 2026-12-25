;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	movescr
	xref	frameout,frameout2,speedset2,frameoutchkn,fcolridechk,pcolplay
	xref	actionsub,actwkchk2,soundset,atariridesub2,atariridesub_t

xposi_m		equ	$30
yposi_m		equ	$32
*movescrtimer	equ	$34
*movescrmode	equ	$36

;------------------------------------------------------------------------------
movescr:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	movescr_move_tbl(pc,d0.w),d1
	jmp	movescr_move_tbl(pc,d1.w)
movescr_move_tbl:
	dc.w	movescrinit-movescr_move_tbl
	dc.w	movescrmove-movescr_move_tbl
movescrinittbl:
	dc.w	$180/2*$100+00
	dc.w	$180/2*$100+00
	dc.w	$180/2*$100+00		;+37
	dc.w	$1c0/2*$100+00		;+38
	dc.w	$180/2*$100+00
movescrinit:
	addq.b	#word,r_no0(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	xposi(a0),xposi_m(a0)
;player ga sindatoki actionsub ga call sarete error ni naru
*	move.b	#af_scra+$80,actflg(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.b	movescrinittbl(pc,d0.w),sprhsize(a0)
*	move.b	movescrinittbl+1(pc,d0.w),colino(a0)
	cmpi.b	#$06,d0
	bcs.b	?end
	bne.b	?jump2
	cmpi.w	#$0380,scra_v_posit
	bcc.b	?end
	bra.b	?frameout
?jump2:
	cmpi.w	#$0380,scra_v_posit
	bcs.b	?end
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	jmp	frameout	;@@@	bra.w	frameout
?end:
movescrmove:
	move.w	yposi_m(a0),d0
	add.w	scrb_v_offset,d0
	move.w	d0,yposi(a0)

	moveq	#0,d0
	move.b	userflag(a0),d0
	move.w	movescrkindtbl(pc,d0.w),d1
	jsr	movescrkindtbl(pc,d1.w)
	tst.b	scrollmode
	beq.w	frameoutchkn_	;@@@	beq.w	frameoutchkn	;@@@	beq.b	frameoutchkn
	rts
movescrkindtbl:
	dc.w	movescr_jimen-movescrkindtbl		;0
	dc.w	movescr_tenjyo-movescrkindtbl		;1
	dc.w	movescr_yogan-movescrkindtbl		;2
	dc.w	movescr_yogan2-movescrkindtbl		;3
	dc.w	movescr_naname-movescrkindtbl		;4
movescr_jimen:
	ifnz	0
	tst.b	movescrmode(a0)
	bne.b	?jump2
	cmpi.w	#$140,scrb_v_offset
	beq.b	?timer
	move.w	gametimer,d0
	andi.w	#3,d0
	bne.b	?jump3
	addq.w	#1,scrb_v_offset
	bra.b	?jump3
?jump2:
	cmpi.w	#$0e0,scrb_v_offset
	beq.b	?timer
	move.w	gametimer,d0
	andi.w	#3,d0
	bne.b	?jump3
	subq.w	#1,scrb_v_offset
	bra.b	?jump3
?timer:
	move.b	#0,scrollshake
	subq.w	#1,movescrtimer(a0)
	bpl.b	?jump3
	move.w	#3*60,movescrtimer(a0)
	eori.b	#1,movescrmode(a0)
	move.b	#1,scrollshake
?jump3:
	endif
movescr_tenjyo:
	move.w	#$180/2+22/2,d1
	move.w	#$100/2,d2
	move.w	#$0081,d3
	move.w	xposi(a0),d4
	jsr	atariridesub2	;@@@	bsr.w	atariridesub2
	jmp	fcolridechk	;@@@	bra.w	fcolridechk
movescr_yogan:
	move.w	#$180/2+22/2,d1
	move.w	#$f0/2,d2
	move.w	#$0079,d3
	move.w	xposi(a0),d4
	jsr	atariridesub2	;@@@	bsr.w	atariridesub2
	jsr	fcolridechk	;@@@	bsr.w	fcolridechk
movescr_yogan_chk:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	move.l	a0,-(sp)
	movea.l	a0,a1
	lea	playerwk,a0
	jsr	pcolplay	;@@@	bsr.w	pcolplay
	movea.l	(sp)+,a0
?jump:
	btst.b	#cd_rideon2,cddat(a0)
	beq.b	?jump2
	move.l	a0,-(sp)
	movea.l	a0,a1
	lea	playerwk2,a0
	jsr	pcolplay	;@@@	bsr.w	pcolplay
	movea.l	(sp)+,a0
?jump2:
	rts

movescr_yogan2:
	move.w	#$1c0/2+22/2,d1
	move.w	#$f0/2,d2
	move.w	#$0079,d3
	move.w	xposi(a0),d4
	jsr	atariridesub2	;@@@	bsr.w	atariridesub2
	jsr	fcolridechk	;@@@	bsr.w	fcolridechk
	bra.b	movescr_yogan_chk

movescr_naname:
	move.w	#$180/2+22/2,d1
	move.w	#$05c/2,d2
	move.w	xposi(a0),d4
	lea	movescrtbl,a2
	jsr	atariridesub_t	;@@@	bsr.w	atariridesub_t
	jmp	fcolridechk	;@@@	bra.w	fcolridechk

;------------------------------------------------------------------------------
movescrtbl:
	dc.b	048,048,048,048,048,048

	dc.b	048,048,047,047,046,046,045,045
	dc.b	044,044,043,043,042,042,041,041
	dc.b	040,040,039,039,038,038,037,037
	dc.b	036,036,035,035,034,034,033,033

	dc.b	032,032,031,031,030,030,029,029
	dc.b	028,028,027,027,026,026,025,025
	dc.b	024,024,023,023,022,022,021,021
	dc.b	020,020,019,019,018,018,017,017
	dc.b	016,016,015,015,014,014,013,013
	dc.b	012,012,011,011,010,010,009,009
	dc.b	008,008,007,007,006,006,005,005
	dc.b	004,004,003,003,002,002,001,001

	dc.b	000,000,-01,-01,-02,-02,-03,-03
	dc.b	-04,-04,-05,-05,-06,-06,-07,-07
	dc.b	-08,-08,-09,-09,-10,-10,-11,-11
	dc.b	-12,-12,-13,-13,-14,-14,-15,-15
	dc.b	-16,-16,-17,-17,-18,-18,-19,-19
	dc.b	-20,-20,-21,-21,-22,-22,-23,-23
	dc.b	-24,-24,-25,-25,-26,-26,-27,-27
	dc.b	-28,-28,-29,-29,-30,-30,-31,-31

	dc.b	-32,-32,-33,-33,-34,-34,-35,-35
	dc.b	-36,-36,-37,-37,-38,-38,-39,-39
	dc.b	-40,-40,-41,-41,-42,-42,-43,-43
	dc.b	-44,-44,-45,-45,-46,-46,-47,-47
	dc.b	-48,-48,-48,-48,-48,-48
;;;	even


	ifnz	0
	dc.b	064,064,064,064,064,064

	dc.b	064,064,063,063,062,062,061,061
	dc.b	060,060,059,059,058,058,057,057
	dc.b	056,056,055,055,054,054,053,053
	dc.b	052,052,051,051,050,050,049,049
	dc.b	048,048,047,047,046,046,045,045
	dc.b	044,044,043,043,042,042,041,041
	dc.b	040,040,039,039,038,038,037,037
	dc.b	036,036,035,035,034,034,033,033

	dc.b	032,032,031,031,030,030,029,029
	dc.b	028,028,027,027,026,026,025,025
	dc.b	024,024,023,023,022,022,021,021
	dc.b	020,020,019,019,018,018,017,017
	dc.b	016,016,015,015,014,014,013,013
	dc.b	012,012,011,011,010,010,009,009
	dc.b	008,008,007,007,006,006,005,005
	dc.b	004,004,003,003,002,002,001,001

	dc.b	000,000,-01,-01,-02,-02,-03,-03
	dc.b	-04,-04,-05,-05,-06,-06,-07,-07
	dc.b	-08,-08,-09,-09,-10,-10,-11,-11
	dc.b	-12,-12,-13,-13,-14,-14,-15,-15
	dc.b	-16,-16,-17,-17,-18,-18,-19,-19
	dc.b	-20,-20,-21,-21,-22,-22,-23,-23
	dc.b	-24,-24,-25,-25,-26,-26,-27,-27
	dc.b	-28,-28,-29,-29,-30,-30,-31,-31

	dc.b	-32,-32,-33,-33,-34,-34,-35,-35
	dc.b	-36,-36,-37,-37,-38,-38,-39,-39
	dc.b	-40,-40,-41,-41,-42,-42,-43,-43
	dc.b	-44,-44,-45,-45,-46,-46,-47,-47
	dc.b	-48,-48,-49,-49,-50,-50,-51,-51
	dc.b	-52,-52,-53,-53,-54,-54,-55,-55
	dc.b	-56,-56,-57,-57,-58,-58,-59,-59
	dc.b	-60,-60,-61,-61,-62,-62,-63,-63
	dc.b	-64,-64,-64,-64,-64,-64
;;;	even
	endif
;------------------------------------------------------------------------------
frameoutchkn_:			;@@@
	jmp	frameoutchkn	;@@@

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
