;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	mamabub,mamabubpat
	
	xref	frameoutchk,patchg,dualmodesub,speedset2
	xref	random,speedset,actwkchk,frameout,emycol_d

timer	equ	$2a
parent	equ	$2c

mamabub:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	mamabub_move_tbl(pc,d0.w),d1
	jmp	mamabub_move_tbl(pc,d1.w)
mamabub_move_tbl:
	dc.w	mamabubinit-mamabub_move_tbl
	dc.w	mamabubmove-mamabub_move_tbl
	dc.w	mamasparkle-mamabub_move_tbl
	dc.w	mamaafb-mamabub_move_tbl

mamabubinit:
	move.l	#mamabubpat,patbase(a0)
	move.w	#$24e1,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$28/2,sprhsize(a0)
	move.b	#12,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.b	#12,colino(a0)
	addq.b	#word,r_no0(a0)
	move.w	#15,timer(a0)
	move.w	#-$100,xspeed(a0)
	btst	#cd_left,cddat(a0)
	beq.s	.out
	neg.w	xspeed(a0)
.out
	bsr	actwkchk
	bne.s	.done
	move.b	(a0),(a1)
	move.l	#mamabubpat,patbase(a1)
	move.w	#$04e1,sproffset(a1)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$28/2,sprhsize(a1)
	move.b	#12,sprvs(a1)
	move.b	#08,sprhs(a1)
	move.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.l	a0,parent(a1)
.done
	rts

mamaafb:
	move.l	parent(a0),a1
	tst.b	(a1)
	beq	frameout
	move.b	cddat(a1),cddat(a0)
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	add.w	#1,yposi(a0)
	move.w	#21,d0
	btst	#cd_left,cddat(a0)
	beq.s	.cnt
	neg.w	d0
.cnt
	add.w	d0,xposi(a0)
	lea	mamabubchg,a1
	bsr.w	patchg
	bra	frameoutchk

mamabubmove:
	bsr	speedset2
	bsr	chksparkles
;;	lea	mamabubchg,a1
;;	bsr.w	patchg
	bra	frameoutchk

chksparkles:
	sub.w	#1,timer(a0)
	bne.s	.end
	bsr	actwkchk
	bne.s	.end
	move.b	(a0),(a1)
	move.b	#word*2,r_no0(a1)
	move.w	#120,timer(a1)
	move.l	a0,parent(a1)
.end
	rts

mamasparkle:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	sparkle_tbl(pc,d0.w),d1
	jmp	sparkle_tbl(pc,d1.w)
sparkle_tbl:
	dc.w	sparklem-sparkle_tbl
	dc.w	sparkles-sparkle_tbl

sparklem:
	subq.w	#1,timer(a0)
	bmi.w	.done
	bsr	random
	and.w	#$7f,d0
	bne.w	.out
	bsr	actwkchk
	bne.s	.out

	move.b	(a0),(a1)
	move.l	#mamabubpat,patbase(a1)
	move.w	#$64e1,sproffset(a1)
	move.b	#word*2,r_no0(a1)
	add.b	#word,r_no1(a1)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#8/2,sprvs(a1)
	move.b	#08,sprhs(a1)
	move.b	#1,mstno(a1)
	move.l	parent(a0),a2
	tst.b	(a2)
	beq.s	.done	
	move.b	cddat(a2),cddat(a1)
	move.b	actflg(a2),actflg(a1)
	move.w	xposi(a2),xposi(a1)
	move.w	yposi(a2),yposi(a1)
	add.w	#7,yposi(a1)
	add.w	#7,xposi(a1)
	btst	#cd_left,cddat(a1)
	beq.s	.out
	sub.w	#14,xposi(a1)
.out
	rts	
.done
	move.l	parent(a0),a1
	move.w	#60,timer(a1)
	bra	frameout

sparkles:
	bsr	speedset
	bsr	emycol_d
	tst.w	d1
	bpl.s	.out
	add.w	d1,yposi(a0)
	move.b	#bubbler_act,actno(a0)
	move.b	#0,r_no0(a0)
	move.b	#0,r_no0(a0)
.out
	lea	mamabubchg,a1
	bsr.w	patchg
	bra	frameoutchk

mamabubchg:
	dc.w	mamabubchg0-mamabubchg
	dc.w	mamabubchg1-mamabubchg

mamabubchg0:
	dc.b	4-1
	dc.b	1,6,-1

mamabubchg1:
	dc.b	4-1
	dc.b	2,5,3,4,-1
	even

mamabubpat:
	dc.w	mamabubsp0-mamabubpat
	dc.w	mamabubsp1-mamabubpat
	dc.w	mamabubsp2-mamabubpat
	dc.w	mamabubsp3-mamabubpat
	dc.w	mamabubsp4-mamabubpat
	dc.w	mamabubsp5-mamabubpat
	dc.w	mamabubsp6-mamabubpat

mamabubsp0:
	dc.b	$00,$01
	spno	$f0,$0f,$0000,$f0

mamabubsp1:
	dc.b	$00,$01
	spno	$f8,$01,$0012,$fc

mamabubsp2:
	dc.b	$00,$01
	spno	$fc,$00,$0014,$fc

mamabubsp3:
	dc.b	$00,$01
	spno	$fc,$00,$0015,$fc

mamabubsp4:
	dc.b	$00,$01
	spno	$fc,$00,$0016,$fc

mamabubsp5:
	dc.b	$00,$01
	spno	$fc,$00,$0017,$fc

mamabubsp6:
	dc.b	$00,$01
	spno	$f8,$01,$0010,$fc

 IFNE 0
;
;	Map table
;
mamabubsp0:
; MAMABUB          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

mamabubsp1:
; ROCKET.1         Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0010,$fc

mamabubsp2:
; ROCKET.2         Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0012,$fc

mamabubsp3:
; SPKL.1           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0014,$fc

mamabubsp4:
; SPKL.2           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0015,$fc

mamabubsp5:
; SPKL.3           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0016,$fc

mamabubsp6:
; SPKL.4           Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0017,$fc
 ENDC

