;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

*	xdef	bamperctr,bamperpatset,bamperpatset1,bamperpatset2,bampercolchk
	xdef	bamperctr,bampercolchk
	xref	bampergetsub,soundset,atan,sinset

bampercellno	equ	$26bc		*$27b2
bampercellno_d	equ	$235e		*$23d9

nocolitimer	equ	$30
jumpflag	equ	$3c		;1: jumpflag
;------------------------------------------------------------------------------
*	patno.w	xposi.w	yposi?w
bamperpatno	equ	0
bamperxposi	equ	2
bamperyposi	equ	4
bamperwklength	equ	6
;------------------------------------------------------------------------------
bamperctr:
	moveq	#0,d0
	move.b	bamperctr_rno,d0
	move.w	bamperctr_tbl(pc,d0.w),d0
	jmp	bamperctr_tbl(pc,d0.w)
bamperctr_tbl:
	dc.w	bamperctrinit-bamperctr_tbl
	dc.w	bamperctrmove-bamperctr_tbl
bamperctrinit:
	addq.b	#word,bamperctr_rno
	lea	bampertbl0,a1
	tst.b	stageno+1
	beq.b	?jump
	lea	bampertbl1,a1
?jump:
	move.w	scra_h_posit,d4
	subq.w	#8,d4
	bhi.b	?jump2
	moveq	#1,d4
	bra.b	?jump2
?loop:
	lea	bamperwklength(a1),a1
?jump2:
	cmp.w	bamperxposi(a1),d4
	bhi.b	?loop
	move.l	a1,bamperwkadr_s
	move.l	a1,bamperwkadr2_s
	addi.w	#320+8*2,d4
	bra.b	?jump3
?loop2:
	lea	bamperwklength(a1),a1
?jump3:
	cmp.w	bamperxposi(a1),d4
	bhi.b	?loop2
	move.l	a1,bamperwkadr_e
	move.l	a1,bamperwkadr2_e
	move.b	#1,bamperctrflag
	rts
bamperctrmove:
	movea.l	bamperwkadr_s,a1
	move.w	scra_h_posit,d4
	subq.w	#8,d4
	bhi.b	?jump2
	moveq	#1,d4
	bra.b	?jump2
?loop:
	lea	bamperwklength(a1),a1
?jump2:
	cmp.w	bamperxposi(a1),d4
	bhi.b	?loop
	bra.b	?jump3
?loop2:
	subq.w	#bamperwklength,a1
?jump3:
	cmp.w	bamperxposi-bamperwklength(a1),d4
	bls.b	?loop2
	move.l	a1,bamperwkadr_s

	movea.l	bamperwkadr_e,a2
	addi.w	#320+8*2,d4
	bra.b	?jump5
?loop3:
	lea	bamperwklength(a2),a2
?jump5:
	cmp.w	bamperxposi(a2),d4
	bhi.b	?loop3
	bra.b	?jump6
?loop4:
	subq.w	#bamperwklength,a2
?jump6:
	cmp.w	bamperxposi-bamperwklength(a2),d4
	bls.b	?loop4
	move.l	a2,bamperwkadr_e
	tst.w	dualmode		; dual mode check
	bne.b	bamperctrmove2
	move.l	a1,bamperwkadr2_s
	move.l	a2,bamperwkadr2_e
	rts
bamperctrmove2:
	movea.l	bamperwkadr2_s,a1
	move.w	sc2a_h_posit,d4
	subq.w	#8,d4
	bhi.b	?jump2
	moveq	#1,d4
	bra.b	?jump2
?loop:
	lea	bamperwklength(a1),a1
?jump2:
	cmp.w	bamperxposi(a1),d4
	bhi.b	?loop
	bra.b	?jump3
?loop2:
	subq.w	#bamperwklength,a1
?jump3:
	cmp.w	bamperxposi-bamperwklength(a1),d4
	bls.b	?loop2
	move.l	a1,bamperwkadr2_s

	movea.l	bamperwkadr2_e,a2
	addi.w	#320+8*2,d4
	bra.b	?jump5
?loop3:
	lea	bamperwklength(a2),a2
?jump5:
	cmp.w	bamperxposi(a2),d4
	bhi.b	?loop3
	bra.b	?jump6
?loop4:
	subq.w	#bamperwklength,a2
?jump6:
	cmp.w	bamperxposi-bamperwklength(a2),d4
	bls.b	?loop4
	move.l	a2,bamperwkadr2_e
?end:
	rts

;------------------------------------------------------------------------------
bampercolchk:
	movea.l	bamperwkadr_s,a1
	movea.l	bamperwkadr_e,a2
	cmpa.w	#playerwk.and.$ffff,a0	;@@@	cmpa.w	#playerwk,a0
	beq.b	?jump1
	movea.l	bamperwkadr2_s,a1
	movea.l	bamperwkadr2_e,a2
?jump1:
	cmpa.l	a1,a2
	beq.w	?end
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	subi.w	#$09,d2
	moveq	#0,d5
	move.b	sprvs(a0),d5
	subq.b	#3,d5
	sub.w	d5,d3
	cmpi.b	#77,patno(a0)
	bne.b	?jump2
	addi.w	#12,d3
	moveq	#10,d5
?jump2:
	move.w	#$12,d4
	add.w	d5,d5
?loop:
	move.w	(a1),d0
	andi.w	#$07*2,d0
	lea	?bampercolitbl(pc,d0.w),a3
	moveq	#0,d1
	move.b	(a3)+,d1
	move.w	bamperxposi(a1),d0
	sub.w	d1,d0
	sub.w	d2,d0
	bcc.b	?jump3
	add.w	d1,d1
	add.w	d1,d0
	bcs.b	?jump4
	bra.w	?jump
?jump3:
	cmp.w	d4,d0
	bhi.w	?jump
?jump4:
	moveq	#0,d1
	move.b	(a3)+,d1
	move.w	bamperyposi(a1),d0
	sub.w	d1,d0
	sub.w	d3,d0
	bcc.b	?jump5
	add.w	d1,d1
	add.w	d1,d0
	bcs.w	?atari
	bra.w	?jump
?jump5:
	cmp.w	d5,d0
	bhi.w	?jump
	bra.b	?atari
?bampercolitbl:
	dc.b	$0040/2,$0040/2	;0
	dc.b	$0040/2,$0040/2	;1	lrrv
	dc.b	$0080/2,$0010/2	;2
	dc.b	$0080/2,$0010/2	;3	udrv
	dc.b	$0010/2,$0080/2	;4
	dc.b	$0010/2,$0080/2	;5	lrrv
?atari:
*you can use d0 d1 d6 a3 a4 a5 a6
	move.w	(a1),d0
	move.w	bamperacttbl(pc,d0.w),d0
	jmp	bamperacttbl(pc,d0.w)
?jump:
	lea	bamperwklength(a1),a1
	cmpa.l	a1,a2
	bne.w	?loop
?end:
	rts
bamperacttbl:
	dc.w	b4040l-bamperacttbl	;bamper left up direction  $40*$40
	dc.w	b4040r-bamperacttbl	;bamper right up direction $40*$40
	dc.w	b8010u-bamperacttbl	;bamper up direction       $80*$10
	dc.w	b8010d-bamperacttbl	;bamper down direction     $80*$10
	dc.w	b1080l-bamperacttbl	;bamper left direction     $10*$80
	dc.w	b1080r-bamperacttbl	;bamper right direction    $10*$80

bamperjump	equ	$0a00

;------------------------------------------------
b4040l:	;bamper left up direction  $40*$40
?downcheck:
	move.w	bamperyposi(a1),d0
	sub.w	yposi(a0),d0
	neg.w	d0
	cmpi.w	#$20,d0
	blt.b	?rightcheck
?downatari:
	move.w	#bamperjump,yspeed(a0)
	bra.w	bamperatarisub
?rightcheck:
	move.w	bamperxposi(a1),d0
	sub.w	xposi(a0),d0
	neg.w	d0
	cmpi.w	#$20,d0
	blt.b	?45rcheck
	move.w	#bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?45rcheck:
	move.w	bamperxposi(a1),d0
	sub.w	xposi(a0),d0
	cmpi.w	#$20,d0
	blt.b	?45rcheck2
	move.w	#$20,d0
?45rcheck2:
	add.w	bamperyposi(a1),d0
	subq.w	#8,d0
	move.w	yposi(a0),d1
	addi.w	#14,d1
	sub.w	d1,d0
	bcc.b	?hazure
?45ratari:
	move.w	#$20,d3
	bsr.b	b4040sub
	bra.w	bamperatarisub
?hazure:
	rts
b4040sub:
	move.w	xspeed(a0),d1
	move.w	yspeed(a0),d2
	jsr	atan
	move.b	d0,debugwork
	sub.w	d3,d0
	move.w	d0,d1
	bpl.b	?bdirec2
	neg.w	d1
?bdirec2:
	neg.w	d0
	add.w	d3,d0
	move.b	d0,debugwork+1
	move.b	d1,debugwork+3

	cmpi.b	#$38,d1
	bcs.b	?bdirec3
	move.w	d3,d0
?bdirec3:
	move.b	d0,debugwork+2
	jsr	sinset
	muls	#-bamperjump,d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	#-bamperjump,d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	rts
;------------------------------------------------
b4040r:	;bamper right up direction $40*$40
?downcheck:
	move.w	bamperyposi(a1),d0
	sub.w	yposi(a0),d0
	neg.w	d0
	cmpi.w	#$20,d0
	blt.b	?leftcheck
?downatari:
	move.w	#bamperjump,yspeed(a0)
	bra.w	bamperatarisub
?leftcheck:
	move.w	bamperxposi(a1),d0
	sub.w	xposi(a0),d0
	cmpi.w	#$20,d0
	blt.b	?45rcheck
	move.w	#-bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?45rcheck:
	move.w	bamperxposi(a1),d0
	sub.w	xposi(a0),d0
	neg.w	d0
	cmpi.w	#$20,d0
	blt.b	?45rcheck2
	move.w	#$20,d0
?45rcheck2:
	add.w	bamperyposi(a1),d0
	subq.w	#8,d0
	move.w	yposi(a0),d1
	addi.w	#14,d1
	sub.w	d1,d0
	bcc.b	?hazure
?45ratari:
	move.w	#$60,d3
	bsr.w	b4040sub
	bra.w	bamperatarisub
?hazure:
	rts
;------------------------------------------------
b8010u:	;bamper up direction       $80*$10
?downcheck:
	move.w	bamperyposi(a1),d0
	sub.w	yposi(a0),d0
	neg.w	d0
	cmpi.w	#$08,d0
	blt.b	?leftcheck
	move.w	#bamperjump,yspeed(a0)
	bra.w	bamperatarisub
?leftcheck:
	move.w	bamperxposi(a1),d0
	sub.w	xposi(a0),d0
	cmpi.w	#$40,d0
	blt.b	?rightcheck
	move.w	#-bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?rightcheck:
	neg.w	d0
	cmpi.w	#$40,d0
	blt.b	?upcheck
	move.w	#bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?upcheck:
	move.w	#$38,d3
	tst.w	d0
	bmi.b	?upcheck2
	move.w	#$48,d3
?upcheck2:
	bsr.w	b4040sub
	bra.w	bamperatarisub

;------------------------------------------------
b8010d:	;bamper down direction     $80*$10
?upcheck:
	move.w	bamperyposi(a1),d0
	sub.w	yposi(a0),d0
	cmpi.w	#$08,d0
	blt.b	?leftcheck
	move.w	#-bamperjump,yspeed(a0)
	bra.w	bamperatarisub
?leftcheck:
	move.w	bamperxposi(a1),d0
	sub.w	xposi(a0),d0
	cmpi.w	#$40,d0
	blt.b	?rightcheck
	move.w	#-bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?rightcheck:
	neg.w	d0
	cmpi.w	#$40,d0
	blt.b	?downcheck
	move.w	#bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?downcheck:
	move.w	#$c8,d3
	tst.w	d0
	bmi.b	?downcheck2
	move.w	#$b8,d3
?downcheck2:
	bsr.w	b4040sub
	bra.w	bamperatarisub

;------------------------------------------------
b1080l:	;bamper left direction     $10*$80
?rightcheck
	move.w	bamperxposi(a1),d0
	sub.w	xposi(a0),d0
	neg.w	d0
	cmpi.w	#$08,d0
	blt.b	?upcheck
	move.w	#bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?upcheck:
	move.w	bamperyposi(a1),d0
	sub.w	yposi(a0),d0
	cmpi.w	#$40,d0
	blt.b	?downcheck
	move.w	#-bamperjump,yspeed(a0)
	bra.w	bamperatarisub
?downcheck:
	neg.w	d0
	cmpi.w	#$40,d0
	blt.b	?leftcheck
	move.w	#bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?leftcheck:
	move.w	#$08,d3
	tst.w	d0
	bmi.b	?leftcheck2
	move.w	#$f8,d3
?leftcheck2:
	bsr.w	b4040sub
	bra.w	bamperatarisub

;------------------------------------------------
b1080r:	;bamper right direction    $10*$80
?leftcheck
	move.w	bamperxposi(a1),d0
	sub.w	xposi(a0),d0
	cmpi.w	#$08,d0
	blt.b	?upcheck
	move.w	#bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?upcheck:
	move.w	bamperyposi(a1),d0
	sub.w	yposi(a0),d0
	cmpi.w	#$40,d0
	blt.b	?downcheck
	move.w	#-bamperjump,yspeed(a0)
	bra.w	bamperatarisub
?downcheck:
	neg.w	d0
	cmpi.w	#$40,d0
	blt.b	?rightcheck
	move.w	#bamperjump,xspeed(a0)
	bra.w	bamperatarisub
?rightcheck:
	move.w	#$78,d3
	tst.w	d0
	bmi.b	?rightcheck2
	move.w	#$88,d3
?rightcheck2:
	bsr.w	b4040sub
	bra.w	bamperatarisub

;------------------------------------------------
bamperatarisub:
	bset.b	#cd_jump,cddat(a0)
	bclr.b	#cd_ballj,cddat(a0)
	bclr.b	#cd_push,cddat(a0)
	clr.b	jumpflag(a0)
	move.w	#$d9,d0
	jmp	soundset

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
b_4040l	equ	00*2	;bamper left up direction  $40*$40
b_4040r	equ	01*2	;bamper right up direction $40*$40
b_8010u	equ	02*2	;bamper up direction       $80*$10
b_8010d	equ	03*2	;bamper down direction     $80*$10
b_1080l	equ	04*2	;bamper left direction     $10*$80
b_1080r	equ	05*2	;bamper right direction    $10*$80

bampertbl0:

	dc.w	b_1080r,$0410,$0540
	dc.w	b_4040l,$0560,$0520
	dc.w	b_1080r,$0810,$0400
	dc.w	b_1080l,$08f0,$0400
	dc.w	b_8010u,$0c40,$01e0
	dc.w	b_8010u,$0cc0,$01e0
	dc.w	b_8010u,$0d40,$01e0
	dc.w	b_8010u,$0dc0,$01e0
	dc.w	b_8010u,$0e40,$01e0
	dc.w	b_8010u,$0e40,$0460
	dc.w	b_8010u,$0ec0,$0460
	dc.w	b_8010u,$0f40,$0460
	dc.w	b_8010u,$0fc0,$0460
	dc.w	b_8010d,$11c0,$0120
	dc.w	b_8010u,$11c0,$01e0
	dc.w	b_8010d,$1240,$0120
	dc.w	b_8010u,$1240,$01e0
	dc.w	b_8010d,$12c0,$0120
	dc.w	b_8010d,$1440,$0320
	dc.w	b_8010u,$1440,$03e0
	dc.w	b_8010d,$1440,$0420
	dc.w	b_8010d,$14c0,$0320
	dc.w	b_1080r,$1590,$0640
	dc.w	b_8010d,$15c0,$0420
	dc.w	b_1080l,$15f0,$06c0
	dc.w	b_1080r,$1610,$06c0
	dc.w	b_8010d,$1640,$0420
	dc.w	b_1080l,$1670,$0640
	dc.w	b_8010d,$19c0,$0220
	dc.w	b_4040l,$19e0,$0360
	dc.w	b_8010d,$1a40,$0220
	dc.w	b_4040r,$1a60,$0320
	dc.w	b_4040r,$1aa0,$06e0
	dc.w	b_8010u,$1ac0,$0360
	dc.w	b_8010d,$1ac0,$0620
	dc.w	b_8010u,$1ac0,$0760
	dc.w	b_8010u,$1b40,$0360
	dc.w	b_8010d,$1b40,$0620
	dc.w	b_8010u,$1b40,$0760
	dc.w	b_8010u,$1bc0,$0360
	dc.w	b_8010d,$1bc0,$0620
	dc.w	b_8010u,$1bc0,$0760
	dc.w	b_8010u,$1c40,$0760
	dc.w	b_8010u,$1cc0,$0760
	dc.w	b_4040l,$1ce0,$0360
	dc.w	b_4040l,$1d20,$0320
	dc.w	b_4040r,$1f60,$0620
	dc.w	b_4040l,$2060,$0620
	dc.w	b_4040l,$20a0,$04a0
	dc.w	b_4040r,$21e0,$01a0
	dc.w	b_4040r,$2260,$04e0
	dc.w	b_1080l,$22f0,$01c0
	dc.w	b_1080l,$23f0,$03c0


	dc.w	0000000,$ffff,$0000

;------------------------------------------------------------------------------


bampertbl1:


	dc.w	0000000,$0000,$0000

	dc.w	b_4040r,$0da0,$05a0
	dc.w	b_4040l,$0ee0,$05a0
	dc.w	b_4040r,$1320,$0320
	dc.w	b_4040l,$1360,$02a0
	dc.w	b_8010u,$1540,$01e0
	dc.w	b_8010d,$1540,$0220
	dc.w	b_8010u,$15c0,$01e0
	dc.w	b_8010d,$15c0,$0220
	dc.w	b_8010u,$1640,$01e0
	dc.w	b_8010d,$1640,$0220
	dc.w	b_8010d,$1740,$0720
	dc.w	b_8010u,$1740,$07e0
	dc.w	b_8010d,$17c0,$0720
	dc.w	b_8010u,$17c0,$07e0
	dc.w	b_1080r,$1810,$0240
	dc.w	b_8010d,$1840,$0720
	dc.w	b_8010u,$1840,$07e0
	dc.w	b_8010d,$18c0,$0720
	dc.w	b_8010u,$18c0,$07e0
	dc.w	b_1080r,$1890,$03c0
	dc.w	b_1080l,$1930,$0240
	dc.w	b_8010d,$1940,$0720
	dc.w	b_8010u,$1940,$07e0
	dc.w	b_8010d,$19c0,$0720
	dc.w	b_8010u,$19c0,$07e0
	dc.w	b_8010d,$1a40,$0720
	dc.w	b_8010u,$1a40,$07e0
	dc.w	b_8010d,$1ac0,$0720
	dc.w	b_8010u,$1ac0,$07e0
	dc.w	b_1080r,$1c90,$0240
	dc.w	b_4040r,$1ca0,$0360
	dc.w	b_4040r,$1d20,$03e0
	dc.w	b_8010u,$1dc0,$01e0
	dc.w	b_8010d,$1dc0,$0220
	dc.w	b_8010u,$1e40,$01e0
	dc.w	b_8010d,$1e40,$0220
	dc.w	b_1080l,$1e70,$0380
	dc.w	b_8010u,$1ec0,$05e0
	dc.w	b_8010d,$1f80,$0590
	dc.w	b_4040r,$2220,$01a0
	dc.w	b_4040r,$2260,$01e0
	dc.w	b_4040r,$22a0,$0220
	dc.w	b_4040r,$22e0,$0260
	dc.w	b_4040r,$23a0,$04e0
	dc.w	b_4040l,$2520,$0520
	dc.w	b_1080l,$2530,$01c0
	dc.w	b_1080l,$2530,$02c0
	dc.w	b_1080l,$2530,$0340
	dc.w	b_1080l,$2530,$03c0
	dc.w	b_1080l,$2530,$04c0
	dc.w	b_4040l,$25a0,$0360
	dc.w	b_4040l,$25e0,$0320


	dc.w	0000000,$ffff,$0000






;------------------------------------------------------------------------------







;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end


















































;------------------------------------------------------------------------------
bamperpatset:
	movea.l	bamperwkadr_s,a0
	movea.l	bamperwkadr_e,a4
	cmpa.l	a0,a4
	bne.b	?jump
	rts
?jump:
	lea	scra_h_posit,a3
?loop:
	tst.w	(a0)
	bmi.w	?jump2

	move.w	bamperxposi(a0),d3
	sub.w	(a3),d3
*	addi.w	#$08,d3
*	bmi.w	?jump2
*	cmpi.w	#$150,d3
*	bge.w	?jump2
*	addi.w	#$78,d3
	addi.w	#$80,d3

	move.w	bamperyposi(a0),d2
	sub.w	4(a3),d2
	andi.w	#$7ff,d2
	addi.w	#$08,d2
	bmi.b	?jump2
	cmpi.w	#$e0+$10,d2
	bge.b	?jump2
	addi.w	#$78,d2

	lea	bamperpat,a1
	moveq	#0,d1
	move.w	bamperpatno(a0),d1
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
	add.w	#bampercellno,d0
	move.w	d0,(a2)+		;pattern number set
	addq.w	#2,a1
	move.w	(a1)+,d0		;read h_offset
	add.w	d3,d0
	move.w	d0,(a2)+		;cell_hposi set
?jump2:
	lea	bamperwklength(a0),a0
	cmpa.l	a0,a4
	bne.w	?loop
?end:
	rts

bamperpatset1:
	lea	scra_h_posit,a3
	move.w	#$78,d6
	movea.l	bamperwkadr_s,a0
	movea.l	bamperwkadr_e,a4
	cmpa.l	a0,a4
	bne.b	bamperpatset3
	rts
bamperpatset2:
	lea	sc2a_h_posit,a3
	move.w	#$78+$e0,d6
	movea.l	bamperwkadr2_s,a0
	movea.l	bamperwkadr2_e,a4
	cmpa.l	a0,a4
	bne.b	bamperpatset3
	rts
bamperpatset3:
?loop:
	tst.w	(a0)
	bmi.w	?jump2

	move.w	bamperxposi(a0),d3
	sub.w	(a3),d3
*	addi.w	#$08,d3
*	bmi.w	?jump2
*	cmpi.w	#$150,d3
*	bge.w	?jump2
*	addi.w	#$78,d3
	addi.w	#$80,d3

	move.w	bamperyposi(a0),d2
	sub.w	4(a3),d2
	andi.w	#$7ff,d2
	addi.w	#$88,d2
	bmi.b	?jump2
	cmpi.w	#$e0+$10+$80,d2
	bge.b	?jump2
	add.w	d6,d2
*	addi.w	#$78,d2

	lea	bamperpat,a1
	moveq	#0,d1
	move.w	bamperpatno(a0),d1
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
	add.w	#bampercellno_d,d0
	move.w	d0,(a2)+		;pattern number set
	move.w	(a1)+,d0		;read h_offset
	add.w	d3,d0
	move.w	d0,(a2)+		;cell_hposi set
?jump2:
	lea	bamperwklength(a0),a0
	cmpa.l	a0,a4
	bne.w	?loop
?end:
	rts
spatsettbl:
	dc.b	$00,$00,$01,$01,$04,$04,$05,$05
	dc.b	$08,$08,$09,$09,$0c,$0c,$0d,$0d

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
bamperpat:
	dc.w	bampersp0-bamperpat
	dc.w	bampersp1-bamperpat
	dc.w	bampersp2-bamperpat
	dc.w	bampersp3-bamperpat
	dc.w	bampersp4-bamperpat
	dc.w	bampersp5-bamperpat
	dc.w	bampersp6-bamperpat
	dc.w	bampersp7-bamperpat
bampersp0:
; 1
*	dc.b	00,$01

	spno	$f8,$05,$0000,$f8

bampersp1:
; 2
*	dc.b	00,$01

	spno	$f8,$05,$0004,$f8

bampersp2:
; 3
*	dc.b	00,$01

	spno	$f8,$01,$0008,$fc

bampersp3:
; 2
*	dc.b	00,$01

	spno	$f8,$05,$0804,$f8

bampersp4:
; 1
*	dc.b	00,$01

	spno	$f8,$05,$000a,$f8

bampersp5:
; 2
*	dc.b	00,$01

	spno	$f8,$05,$180a,$f8

bampersp6:
; 3
*	dc.b	00,$01

	spno	$f8,$05,$080a,$f8

bampersp7:
; 4
*	dc.b	00,$01

	spno	$f8,$05,$100a,$f8

;;;	even
;------------------------------------------------------------------------------
