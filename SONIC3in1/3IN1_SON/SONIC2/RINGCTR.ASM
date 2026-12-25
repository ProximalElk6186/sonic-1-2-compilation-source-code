;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	ringctr,ringpatset,ringpatset1,ringpatset2,ringcolchk
	xref	ringgetsub,ringgetsub2,ringacttbl

ringcellno	equ	$26bc		*$27b2
ringcellno_d	equ	$235e		*$23d9

nocolitimer	equ	$30
;------------------------------------------------------------------------------
ringctr:
	moveq	#0,d0
	move.b	ringctr_rno,d0
	move.w	ringctr_tbl(pc,d0.w),d0
	jmp	ringctr_tbl(pc,d0.w)
ringctr_tbl:
	dc.w	ringctrinit-ringctr_tbl
	dc.w	ringctrmove-ringctr_tbl
ringctrinit:
	addq.b	#word,ringctr_rno
	bsr.w	ringwkinit
	lea	ringwk,a1
	move.w	scra_h_posit,d4
	subq.w	#8,d4
	bhi.b	?jump2
	moveq	#1,d4
	bra.b	?jump2
?loop:
	lea	ringwklength(a1),a1
?jump2:
	cmp.w	ringxposi(a1),d4
	bhi.b	?loop
	move.w	a1,ringwkadr_s
	move.w	a1,ringwkadr2_s
	addi.w	#320+8*2,d4
	bra.b	?jump3
?loop2:
	lea	ringwklength(a1),a1
?jump3:
	cmp.w	ringxposi(a1),d4
	bhi.b	?loop2
	move.w	a1,ringwkadr_e
	move.w	a1,ringwkadr2_e
*	move.b	#1,ringctrflag
	rts
ringctrmove:
	lea	ringwkadr,a2
	move.w	(a2)+,d1
	subq.w	#1,d1
	bcs.b	?end
?loop:
	move.w	(a2)+,d0
	beq.b	?loop
	movea.w	d0,a1
	subq.b	#1,(a1)
	bne.b	?jump
	move.b	#6,(a1)
	addq.b	#1,1(a1)
	cmp.b	#8,1(a1)
	bne.b	?jump
	move.w	#-1,(a1)
	move.w	#0,-2(a2)
	subq.w	#1,ringwkadr
?jump:
	dbra	d1,?loop
?end:
ringctrmove1:
	movea.w	ringwkadr_s,a1
	move.w	scra_h_posit,d4
	subq.w	#8,d4
	bhi.b	?jump2
	moveq	#1,d4
	bra.b	?jump2
?loop:
	lea	ringwklength(a1),a1
?jump2:
	cmp.w	ringxposi(a1),d4
	bhi.b	?loop
	bra.b	?jump3
?loop2:
	subq.w	#ringwklength,a1
?jump3:
	cmp.w	ringxposi-ringwklength(a1),d4
	bls.b	?loop2
	move.w	a1,ringwkadr_s

	movea.w	ringwkadr_e,a2
	addi.w	#320+8*2,d4
	bra.b	?jump5
?loop3:
	lea	ringwklength(a2),a2
?jump5:
	cmp.w	ringxposi(a2),d4
	bhi.b	?loop3
	bra.b	?jump6
?loop4:
	subq.w	#ringwklength,a2
?jump6:
	cmp.w	ringxposi-ringwklength(a2),d4
	bls.b	?loop4
	move.w	a2,ringwkadr_e
	tst.w	dualmode		; dual mode check
	bne.b	ringctrmove2
	move.w	a1,ringwkadr2_s
	move.w	a2,ringwkadr2_e
	rts
ringctrmove2:
	movea.w	ringwkadr2_s,a1
	move.w	sc2a_h_posit,d4
	subq.w	#8,d4
	bhi.b	?jump2
	moveq	#1,d4
	bra.b	?jump2
?loop:
	lea	ringwklength(a1),a1
?jump2:
	cmp.w	ringxposi(a1),d4
	bhi.b	?loop
	bra.b	?jump3
?loop2:
	subq.w	#ringwklength,a1
?jump3:
	cmp.w	ringxposi-ringwklength(a1),d4
	bls.b	?loop2
	move.w	a1,ringwkadr2_s

	movea.w	ringwkadr2_e,a2
	addi.w	#320+8*2,d4
	bra.b	?jump5
?loop3:
	lea	ringwklength(a2),a2
?jump5:
	cmp.w	ringxposi(a2),d4
	bhi.b	?loop3
	bra.b	?jump6
?loop4:
	subq.w	#ringwklength,a2
?jump6:
	cmp.w	ringxposi-ringwklength(a2),d4
	bls.b	?loop4
	move.w	a2,ringwkadr2_e
?end:
	rts

;------------------------------------------------------------------------------
ringcolchk:
	movea.w	ringwkadr_s,a1
	movea.w	ringwkadr_e,a2
	cmpa.w	#playerwk.and.$ffff,a0	;@@@	cmpa.w	#playerwk,a0
	beq.b	?jump1
	movea.w	ringwkadr2_s,a1
	movea.w	ringwkadr2_e,a2
?jump1:
	cmpa.l	a1,a2
	beq.w	?end
	cmpi.w	#90,nocolitimer(a0)	; 1?5 sec
	bcc.w	?end
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	subi.w	#$08,d2
	moveq	#0,d5
	move.b	sprvs(a0),d5
	subq.b	#3,d5
	sub.w	d5,d3
	cmpi.b	#77,patno(a0)
	bne.b	?jump2
	addi.w	#12,d3
	moveq	#10,d5
?jump2:
	move.w	#$0c/2,d1
	move.w	#$0c/2*2,d6

	move.w	#$10,d4
	add.w	d5,d5
?loop:
	tst.w	(a1)
	bne.w	?jump

	move.w	ringxposi(a1),d0
	sub.w	d1,d0
	sub.w	d2,d0
	bcc.b	?jump3
	add.w	d6,d0
	bcs.b	?jump4
	bra.w	?jump
?jump3:
	cmp.w	d4,d0
	bhi.w	?jump
?jump4:
	move.w	ringyposi(a1),d0
	sub.w	d1,d0
	sub.w	d3,d0
	bcc.b	?jump5
	add.w	d6,d0
	bcs.b	?atari
	bra.w	?jump
?jump5:
	cmp.w	d5,d0
	bhi.w	?jump
?atari:
*	move.b	#-1,ringr_no0(a1)
	move.w	#$0604,(a1)
	bsr.b	?ringget

	lea	ringwkadr+2,a3
?loop2:
	tst.w	(a3)+
	bne.b	?loop2
	move.w	a1,-(a3)
	addq.w	#1,ringwkadr
?jump:
	lea	ringwklength(a1),a1
	cmpa.l	a1,a2
	bne.w	?loop
?end:
	rts
?ringget:
	subq.w	#1,ringsuu
	cmpa.w	#playerwk.and.$ffff,a0	;@@@	cmpa.w	#playerwk,a0
	beq.w	ringgetsub
	bra.w	ringgetsub2

;------------------------------------------------------------------------------
*	r_no0?b patno.b	xposi.w	yposi?w
ringr_no0	equ	0
ringpatno	equ	1
ringxposi	equ	2
ringyposi	equ	4
ringwklength	equ	6

ringwksuu	equ	256
;------------------------------------------------------------------------------
ringpatset:
	movea.w	ringwkadr_s,a0
	movea.w	ringwkadr_e,a4
	cmpa.l	a0,a4
	bne.b	?jump
	rts
?jump:
	lea	scra_h_posit,a3
?loop:
	tst.w	(a0)
	bmi.w	?jump2

	move.w	ringxposi(a0),d3
	sub.w	(a3),d3
*	addi.w	#$08,d3
*	bmi.w	?jump2
*	cmpi.w	#$150,d3
*	bge.w	?jump2
*	addi.w	#$78,d3
	addi.w	#$80,d3

	move.w	ringyposi(a0),d2
	sub.w	4(a3),d2
	andi.w	#$7ff,d2
	addi.w	#$08,d2
	bmi.b	?jump2
	cmpi.w	#$e0+$10,d2
	bge.b	?jump2
	addi.w	#$78,d2

	lea	ringpat,a1
	moveq	#0,d1
	move.b	ringpatno(a0),d1
	bne.b	?jump1
	move.b	sys_patno2,d1
?jump1:
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
*	move.w	(a1)+,d1		;read counter

*	cmpi.b	#sprmax,d5
*	bcc.b	?end

	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.w	(a1)+,d0
	add.w	#ringcellno,d0
	move.w	d0,(a2)+		;pattern number set
	addq.w	#2,a1
	move.w	(a1)+,d0		;read h_offset
	add.w	d3,d0
	move.w	d0,(a2)+		;cell_hposi set
?jump2:
	lea	ringwklength(a0),a0
	cmpa.l	a0,a4
	bne.w	?loop
?end:
	rts

ringpatset1:
	lea	scra_h_posit,a3
	move.w	#$78,d6
	movea.w	ringwkadr_s,a0
	movea.w	ringwkadr_e,a4
	cmpa.l	a0,a4
	bne.b	ringpatset3
	rts
ringpatset2:
	lea	sc2a_h_posit,a3
	move.w	#$78+$e0,d6
	movea.w	ringwkadr2_s,a0
	movea.w	ringwkadr2_e,a4
	cmpa.l	a0,a4
	bne.b	ringpatset3
	rts
ringpatset3:
?loop:
	tst.w	(a0)
	bmi.w	?jump2

	move.w	ringxposi(a0),d3
	sub.w	(a3),d3
*	addi.w	#$08,d3
*	bmi.w	?jump2
*	cmpi.w	#$150,d3
*	bge.w	?jump2
*	addi.w	#$78,d3
	addi.w	#$80,d3

	move.w	ringyposi(a0),d2
	sub.w	4(a3),d2
	andi.w	#$7ff,d2
	addi.w	#$88,d2
	bmi.b	?jump2
	cmpi.w	#$e0+$10+$80,d2
	bge.b	?jump2
	add.w	d6,d2
*	addi.w	#$78,d2

	lea	ringpat,a1
	moveq	#0,d1
	move.b	ringpatno(a0),d1
	bne.b	?jump1
	move.b	sys_patno2,d1
?jump1:
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
*	move.w	(a1)+,d1		;read counter

*	cmpi.b	#sprmax,d5
*	bcc.b	?end

	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set

*	move.b	#$04,(a2)+		;sprite size set
	move.b	(a1)+,d4		;sprite size set
	move.b	spatsettbl(pc,d4.w),(a2)+

	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	addq.w	#2,a1
	move.w	(a1)+,d0
	add.w	#ringcellno_d,d0
	move.w	d0,(a2)+		;pattern number set
	move.w	(a1)+,d0		;read h_offset
	add.w	d3,d0
	move.w	d0,(a2)+		;cell_hposi set
?jump2:
	lea	ringwklength(a0),a0
	cmpa.l	a0,a4
	bne.w	?loop
?end:
	rts
spatsettbl:
	dc.b	$00,$00,$01,$01,$04,$04,$05,$05
	dc.b	$08,$08,$09,$09,$0c,$0c,$0d,$0d

;------------------------------------------------------------------------------
ringwkinit:
	lea	ringwk,a1
	moveq	#0,d0
	move.w	#ringwksuu*6/4-1,d1
?loop0:
	move.l	d0,(a1)+
	dbra	d1,?loop0

	lea	ringwkadr,a1
	move.w	#64/4-1,d1
?loop00:
	move.l	d0,(a1)+
	dbra	d1,?loop00

	moveq	#0,d5
	moveq	#0,d0
	move.w	stageno,d0
	ror.b	#1,d0
	lsr.w	#6,d0
	lea	ringacttbl,a1
	move.w	(a1,d0.w),d0
	lea	(a1,d0.w),a1
	lea	ringwk+ringwklength,a2
?loop:
	move.w	(a1)+,d2
	bmi.b	?jump
	move.w	(a1)+,d3
	bmi.b	?vertical
?horizon
	move.w	d3,d0
	rol.w	#4,d0
	andi.w	#$0007,d0
	andi.w	#$0fff,d3
?loop2:
	move.w	#$0000,(a2)+
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	add.w	#$18,d2
	addq.w	#1,d5
	dbra	d0,?loop2
	bra.b	?loop
?vertical:
	move.w	d3,d0
	rol.w	#4,d0
	andi.w	#$0007,d0
	andi.w	#$0fff,d3
?loop3:
	move.w	#$0000,(a2)+
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	add.w	#$18,d3
	addq.w	#1,d5
	dbra	d0,?loop3
	bra.b	?loop
?jump:
	move.w	d5,ringsuu
	move.w	#0,ringperfect		; ring perfect flag
	moveq	#-1,d0
	move.l	d0,(a2)+

	lea	ringwk+2,a1
	move.w	#ringwksuu-2,d3
?loop4:
	move.w	d3,d4
	lea	6(a1),a2
	move.w	(a1),d0
?loop5:
	tst.w	(a2)
	beq.b	?jump2
	cmp.w	(a2),d0
	bls.b	?jump2
	move.l	(a1),d1
	move.l	(a2),d0
	move.l	d0,(a1)
	move.l	d1,(a2)
	swap	d0
?jump2:
	lea	6(a2),a2
	dbra	d4,?loop5
	lea	6(a1),a1
	dbra	d3,?loop4

	rts

;------------------------------------------------------------------------------
ringpat:
	dc.w	ringsp0-ringpat
	dc.w	ringsp1-ringpat
	dc.w	ringsp2-ringpat
	dc.w	ringsp3-ringpat
	dc.w	ringsp4-ringpat
	dc.w	ringsp5-ringpat
	dc.w	ringsp6-ringpat
	dc.w	ringsp7-ringpat
ringsp0:
; 1
*	dc.b	00,$01

	spno	$f8,$05,$0000,$f8

ringsp1:
; 2
*	dc.b	00,$01

	spno	$f8,$05,$0004,$f8

ringsp2:
; 3
*	dc.b	00,$01

	spno	$f8,$01,$0008,$fc

ringsp3:
; 2
*	dc.b	00,$01

	spno	$f8,$05,$0804,$f8

ringsp4:
; 1
*	dc.b	00,$01

	spno	$f8,$05,$000a,$f8

ringsp5:
; 2
*	dc.b	00,$01

	spno	$f8,$05,$180a,$f8

ringsp6:
; 3
*	dc.b	00,$01

	spno	$f8,$05,$080a,$f8

ringsp7:
; 4
*	dc.b	00,$01

	spno	$f8,$05,$100a,$f8

;;;	even
;------------------------------------------------------------------------------
	end
