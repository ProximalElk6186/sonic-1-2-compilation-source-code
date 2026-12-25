;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	cablecar,cablecarpat
	xref	frameout,speedset2,frameoutchk,soundset
	xref	actionsub,actwkchk2,ridechksub,dualmodesub

xposi_m		equ	$30
yposi_m		equ	$32
cablecarcnt	equ	$34

*	globals	on

;------------------------------------------------------------------------------
cablecar:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	cablecar_move_tbl(pc,d0.w),d1
	jmp	cablecar_move_tbl(pc,d1.w)
cablecar_move_tbl:
	dc.w	cablecarinit-cablecar_move_tbl
	dc.w	cablecarmove-cablecar_move_tbl
cablecarinit:
	addq.b	#word,r_no0(a0)
	move.l	#cablecarpat,patbase(a0)
	move.w	#$43e6,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#0,patno(a0)
	move.b	#1,sprpri(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$80/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)

	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#4-1,d0
	move.w	d0,cablecarcnt(a0)
cablecarmove:
	move.w	xposi(a0),-(sp)
	bsr.w	cablecarkind
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	move.w	#-$28,d3
	move.w	(sp)+,d4
	jsr	ridechksub	;@@@	bsr.w	ridechksub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
cablecarkind:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	cablecarkindtbl(pc,d0.w),d1
	jmp	cablecarkindtbl(pc,d1.w)
cablecarkindtbl:
	dc.w	cablecar_wt-cablecarkindtbl		;0
	dc.w	cablecar_dr-cablecarkindtbl		;1
	dc.w	cablecar_dm-cablecarkindtbl		;2
cablecar_wt:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?end
	addq.b	#word,r_no1(a0)
	move.w	#$200,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	xspeed(a0)
?jump:
	move.w	#$100,yspeed(a0)
*	move.w	#$140/2,cablecarcnt(a0)
?end:
	rts
cablecar_dr:
* 1a0 3be
* 2e0 45e
* 140 0a0
	move.w	gametimer,d0
	andi.w	#15,d0
	bne.b	?jump
	move.w	#$e4,d0			*cablecar move se
	jsr	soundset
?jump:
	jsr	speedset2	;@@@	bsr.w	speedset2
	subq.w	#1,cablecarcnt(a0)
	bne.b	?end
	addq.b	#word,r_no1(a0)
	move.b	#2,patno(a0)
	move.w	#0,xspeed(a0)
	move.w	#0,yspeed(a0)

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#bgspr_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	#6,userflag(a1)
?worknai:
?end:
	rts
cablecar_dm:
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0038,yspeed(a0)
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump3
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?jump2
	bclr.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	bclr.b	#cd_rideon,playerwk+cddat
	bset.b	#cd_jump,playerwk+cddat
?jump:
	bclr.b	#cd_rideon2,cddat(a0)
	beq.b	?jump2
	bclr.b	#cd_rideon,playerwk2+cddat
	bset.b	#cd_jump,playerwk2+cddat
?jump2:
	move.w	#$4000,xposi(a0)
?jump3:
	rts

;------------------------------------------------------------------------------
cablecarpat:
	dc.w	cablecarsp00-cablecarpat
	dc.w	cablecarsp01-cablecarpat
	dc.w	cablecarsp02-cablecarpat
	dc.w	cablecarsp03-cablecarpat
	dc.w	cablecarsp04-cablecarpat

cablecarsp00:
; CABLECAR1        Hsize 064 Vsize 128
	dc.b	$00,$0a

	spno	$c0+01,$05,$0000,$e8-00-04
	spno	$d0-00,$03,$0004,$e8+02-04
	spno	$f0-00,$03,$0004,$e8+02-04
	spno	$20-16,$01,$0008,$e8+03-04
	spno	$d0+05,$05,$000a,$10-00-04
	spno	$e0-00,$03,$000e,$10+05-04
	spno	$20-16,$01,$0012,$10+05-04
	spno	$00-00,$03,$000e,$10+05-04
	spno	$30-16,$0d,$0014,$e0-00-00
	spno	$30-16,$0d,$0814,$00-00-00

cablecarsp01:
; CABLECAR2        Hsize 064 Vsize 112
	dc.b	$00,$08

	spno	$c0+01,$05,$0000,$e8-00-04
	spno	$d0-00,$03,$0004,$e8+02-04
	spno	$f0-00,$03,$0004,$e8+02-04
	spno	$20-16,$01,$002c,$e8+02-04
	spno	$d0+05,$05,$000a,$10-00-04
	spno	$e0-00,$03,$000e,$10+05-04
	spno	$20-08,$01,$002e,$10+05-04
	spno	$00-00,$03,$000e,$10+05-04

cablecarsp02:
; CABLECAR1        Hsize 064 Vsize 128
	dc.b	$00,$02

	spno	$30-16,$0d,$0014,$e0-00-00
	spno	$30-16,$0d,$0814,$00-00-00

cablecarsp03:
; LHASHIRA         Hsize 016 Vsize 080
	dc.b	$00,$03

	spno	$d8-00,$05,$001c,$f8-00
	spno	$e8-00,$07,$0020,$f8-00
	spno	$08-00,$07,$0020,$f8-00

cablecarsp04:
; RHASHIRA         Hsize 016 Vsize 080
	dc.b	$00,$03

	spno	$d8-00,$05,$0028,$f8-00
	spno	$e8-00,$07,$0820,$f8-00
	spno	$08-00,$07,$0820,$f8-00

;------------------------------------------------------------------------------
;;;@@@
;;;	[[ use file : bgspr.asm ]]
;;;@@@	dclwb	cablecarpat,$43e6,1,$40/2,1	;06: cablecar pole
;;;	dc.l	(cablecarpat)+(1*$1000000)
	dc.l	cablecarpat_1
	global	cablecarpat_1
cablecarpat_1	equ	(cablecarpat)+(1*$1000000)

;;;@@@	dclwb	cablecarpat,$43e6,3,$10/2,4	;04: cablecar pole
;;;	dc.l	(cablecarpat)+(3*$1000000)
;;;	dc.l	cablecarpat_3
	global	cablecarpat_3
cablecarpat_3	equ	(cablecarpat)+(3*$1000000)

;;;@@@	dclwb	cablecarpat,$43e6,4,$10/2,4	;05: cablecar pole
;;;	dc.l	(cablecarpat)+(4*$1000000)
;;;	dc.l	cablecarpat_4
	global	cablecarpat_4
cablecarpat_4	equ	(cablecarpat)+(4*$1000000)

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
