;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	sloop
	xref	frameout,speedset2,soundset,frameoutchk,rideonset,sinset


;sploopcnt	equ	$30

sloopflag	equ	$29		;1: sloopflag
playerflag	equ	$2a		;1: playerflag
direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
;------------------------------------------------------------------------------
;	shuttle loop
;------------------------------------------------------------------------------
sloop:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	sloop_move_tbl(pc,d0.w),d1
	jsr	sloop_move_tbl(pc,d1.w)
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	rts
?frameoutd:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	rts
?frameout:
	jmp	frameout
sloop_move_tbl:
	dc.w	sloopinit-sloop_move_tbl
	dc.w	sloopmove-sloop_move_tbl
	dc.w	sloopmove2-sloop_move_tbl
sloopinit:
	addq.b	#word,r_no0(a0)
	move.b	#$1a0/2,sprhsize(a0)
	tst.b	userflag(a0)
	bpl.b	?jump
	addq.b	#word,r_no0(a0)
	bra.w	sloopmove2
?jump:
sloopmove:
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	bsr.b	?sub
	lea	playerwk2,a1
	addq.b	#1,d6
?sub:
	btst.b	d6,cddat(a0)
	bne.w	?rideon
	btst.b	#cd_jump,cddat(a1)
	bne.w	?end

	btst.b	#cd_rideon,cddat(a1)
	bne.b	?plrideon

	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	tst.w	xspeed(a1)
	bmi.b	?right
?left:
	cmpi.w	#-$c0,d0
	bgt.b	?end
	cmpi.w	#-$d0,d0
	blt.b	?end
	bra.b	?jump
?right:
	cmpi.w	#$c0,d0
	blt.b	?end
	cmpi.w	#$d0,d0
	bgt.b	?end
?jump:
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	subi.w	#$10,d1
	cmpi.w	#$30,d1
	bcc.b	?end
	tst.b	playerflag(a1)
	bne.b	?end
	bsr.w	rideonset
	rts
?plrideon:
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	tst.w	xspeed(a1)
	bmi.b	?right2
?left2:
	cmpi.w	#-$b0,d0
	bgt.b	?end
	cmpi.w	#-$c0,d0
	blt.b	?end
	bra.b	?jump0
?right2:
	cmpi.w	#$b0,d0
	blt.b	?end
	cmpi.w	#$c0,d0
	bgt.b	?end
?jump0:
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	subi.w	#$10,d1
	cmpi.w	#$30,d1
	bcc.b	?end
	bsr.w	rideonset
?end:
	rts
?rideon:
	move.w	mspeed(a1),d0
	bpl.b	?jumps
	neg.w	d0
?jumps:
	cmpi.w	#$600,d0
	bcs.b	?jump1

	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	#$d0,d0
	bmi.b	?jump1
	cmp.w	#$1a0,d0
	bcs.b	?jump2
?jump1:
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	d6,cddat(a0)
*	move.b	#0,direc+1(a1)
	move.b	#1-1,direccnt(a1)
	move.b	#4,direcspd(a1)
	rts
?jump2:
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?end
	move.b	slooptbl(pc,d0.w),d1
	ext.w	d1
	move.w	yposi(a0),d2
	add.w	d1,d2
	moveq	#0,d1
	move.b	sprvs(a1),d1
	subi.w	#19,d1
	sub.w	d1,d2
	move.w	d2,yposi(a1)
	lsr.w	#3,d0
	andi.w	#$3f,d0
	move.b	sloopdirtbl(pc,d0.w),direc+1(a1)
	rts

	ifnz	0
	lsr.w	#5-1,d0
	andi.w	#$1e,d0
	move.b	(a2,d0.w),patno(a1)
	addi.b	#12,patno(a1)
	move.b	1(a2,d0.w),d1
	ext.w	d1
	add.w	d1,d2
	endif

sloopdirtbl:
	dc.b	$00,$00
	dc.b	$01,$01,$16,$16,$16,$16,$2c,$2c
	dc.b	$2c,$2c,$42,$42,$42,$42,$58,$58
	dc.b	$58,$58,$6e,$6e,$6e,$6e,$84,$84
	dc.b	$84,$84,$9a,$9a,$9a,$9a,$b0,$b0
	dc.b	$b0,$b0,$c6,$c6,$c6,$c6,$dc,$dc
	dc.b	$dc,$dc,$f2,$f2,$f2,$f2,$01,$01
	dc.b	$00,$00

slooptbl:
	dc.b	032,032,032,032,032,032,032,032
	dc.b	032,032,032,032,032,032,032,032

	dc.b	032,032,032,032,032,032,032,032
	dc.b	032,032,032,032,032,032,031,031
	dc.b	031,031,031,031,031,031,031,031
	dc.b	031,031,031,031,031,030,030,030

	dc.b	030,030,030,030,030,030,029,029
	dc.b	029,029,029,028,028,028,028,027
	dc.b	027,027,027,026,026,026,025,025
	dc.b	025,024,024,024,023,023,022,022

	dc.b	021,021,020,020,019,018,018,017
	dc.b	016,016,015,014,014,013,012,012
	dc.b	011,010,010,009,008,008,007,006
	dc.b	006,005,004,004,003,002,002,001

	dc.b	000,-01,-02,-02,-03,-04,-04,-05
	dc.b	-06,-07,-07,-08,-09,-09,-10,-10
	dc.b	-11,-11,-12,-12,-13,-14,-14,-15
	dc.b	-15,-16,-16,-17,-17,-18,-18,-19

	dc.b	-19,-19,-20,-21,-21,-22,-22,-23
	dc.b	-23,-24,-24,-25,-25,-26,-26,-27
	dc.b	-27,-28,-28,-28,-29,-29,-30,-30
	dc.b	-30,-31,-31,-31,-32,-32,-32,-33

	dc.b	-33,-33,-33,-34,-34,-34,-35,-35
	dc.b	-35,-35,-35,-35,-35,-35,-36,-36
	dc.b	-36,-36,-36,-36,-36,-36,-36,-37
	dc.b	-37,-37,-37,-37,-37,-37,-37,-37


	dc.b	-37,-37,-37,-37,-37,-37,-37,-37
	dc.b	-37,-37,-37,-37,-37,-37,-37,-37
	dc.b	-37,-37,-37,-37,-36,-36,-36,-36
	dc.b	-36,-36,-36,-35,-35,-35,-35,-35

	dc.b	-35,-35,-35,-34,-34,-34,-33,-33
	dc.b	-33,-33,-32,-32,-32,-31,-31,-31
	dc.b	-30,-30,-30,-29,-29,-28,-28,-28
	dc.b	-27,-27,-26,-26,-25,-25,-24,-24

	dc.b	-23,-23,-22,-22,-21,-21,-20,-19
	dc.b	-19,-18,-18,-17,-16,-16,-15,-14
	dc.b	-14,-13,-12,-11,-11,-10,-09,-08
	dc.b	-07,-07,-06,-05,-04,-03,-02,-01

	dc.b	000,001,002,003,004,005,006,007
	dc.b	008,008,009,010,010,011,012,013
	dc.b	013,014,014,015,015,016,016,017
	dc.b	017,018,018,019,019,020,020,021

	dc.b	021,022,022,023,023,024,024,024
	dc.b	025,025,025,025,026,026,026,026
	dc.b	027,027,027,027,028,028,028,028
	dc.b	028,028,029,029,029,029,029,029

	dc.b	029,030,030,030,030,030,030,030
	dc.b	031,031,031,031,031,031,031,031
	dc.b	031,031,032,032,032,032,032,032
	dc.b	032,032,032,032,032,032,032,032

	dc.b	032,032,032,032,032,032,032,032
	dc.b	032,032,032,032,032,032,032,032

sloopmove2:
	lea	playerwk,a1
	lea	sploopcnt,a2
	moveq	#cd_rideon,d6
	bsr.b	?sub
	lea	playerwk2,a1
	lea	sploopcnt2,a2
	addq.b	#1,d6
?sub:
	btst.b	d6,cddat(a0)
	bne.w	?rideon

	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	cmpi.w	#-$c0,d0
	blt.b	?end
	cmpi.w	#$c0,d0
	bge.b	?end
?jump:
	move.w	yposi(a0),d0
	addi.w	#$3c,d0
	move.w	yposi(a1),d2
	move.b	sprvs(a1),d1
	ext.w	d1
	add.w	d2,d1
	addq.w	#4,d1
	sub.w	d1,d0
	bhi.b	?end
	cmpi.w	#-$10,d0
	bcs.b	?end
	cmpi.b	#word*3,r_no0(a1)
	bcc.b	?end
	add.w	d0,d2
	addq.w	#4-1,d2
	move.w	d2,yposi(a1)
	move.b	#1,sloopflag(a1)
	bsr.w	rideonset
	move.w	#$0001,mstno(a1)
	move.b	#0,(a2)			;sploopcnt(a0)
	tst.w	mspeed(a1)
	bne.b	?end
	move.w	#1,mspeed(a1)
?end:
	rts
?rideon:
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump1
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addi.w	#$c0,d0
	bmi.b	?jump0
	cmp.w	#$180,d0
	bcs.b	?jump2
?jump0:
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	d6,cddat(a0)
*	move.b	#0,direc+1(a1)
	move.b	#1-1,direccnt(a1)
	move.b	#4,direcspd(a1)
	bset.b	#cd_jump,cddat(a1)
*	move.b	#0,sloopflag(a1)
	rts
?jump1:
	move.b	(a2),d0
	addi.b	#$20,d0
	cmpi.b	#$40,d0
	bcc.b	?jump11
	asr.w	yspeed(a1)
	bra.b	?jump0
?jump11:
	move.w	#$0,yspeed(a1)
	bra.b	?jump0
?jump2:
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?end

	move.b	(a2),d0			;sploopcnt(a0),d0
	jsr	sinset	;@@@	bsr.w	sinset
	muls	#$5000/2,d1
	swap	d1
	move.w	yposi(a0),d2
	add.w	d1,d2
	moveq	#0,d1
	move.b	sprvs(a1),d1
	subi.w	#19,d1
	sub.w	d1,d2
	move.w	d2,yposi(a1)
	move.b	(a2),d0			;sploopcnt(a0),d0
	move.b	d0,direc+1(a1)
	addq.b	#4,(a2)			;sploopcnt(a0)
	tst.w	mspeed(a1)
	bne.b	?jump3
	move.w	#1,mspeed(a1)
?jump3:
	rts

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
