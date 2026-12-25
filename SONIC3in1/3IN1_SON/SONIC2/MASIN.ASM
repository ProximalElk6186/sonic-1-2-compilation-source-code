;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	masin,masinpat
	xref	frameout,random,actwkchk,patchg,goleset,frameoutchk
	xref	actionsub,atariridesub,soundset,dualmodesub,speedset

yposi_m		equ	$30	;local assign.
msw_flag	equ	$32	;2:
masintimer	equ	$34	;2:
actwkadr	equ	$38	;2:
actwkadr2	equ	$3a	;2:
actwkadr3	equ	$3c	;2:

runaway_tm	equ	$36	;2: friend
friendflag	equ	$38	;2
animal_num	equ	08	;

;------------------------------------------------------------------------------
masin:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	masin_move_tbl(pc,d0.w),d1
	jmp	masin_move_tbl(pc,d1.w)
masin_move_tbl:					;word*
	dc.w	masininit-masin_move_tbl	;$00 
	dc.w	masinmove-masin_move_tbl	;$01 
	dc.w	masinswitch-masin_move_tbl	;$02 
	dc.w	masinkey-masin_move_tbl		;$03 
	dc.w	masinusagi-masin_move_tbl	;$04 
	dc.w	masinclear-masin_move_tbl	;$05 
masintbl: ;	r_no0 sprhsize sprpri patno
	dc.b	$00,word*1,$40/2,4,0	;masin
	dc.b	$28,word*2,$20/2,5,4	;switch
	dc.b	$18,word*3,$10/2,3,5	;key
	dc.b	$00,word*4,$40/2,4,0	;usagi set
masininit:
	movea.l	a0,a1
	lea	actwkadr(a0),a3
	lea	masintbl(pc),a2
	moveq	#4-1,d1
	bra.b	?jump
?loop:
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.w	a1,(a3)+
?jump:
	move.b	actno(a0),actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	yposi(a0),yposi_m(a1)
	move.l	#masinpat,patbase(a1)
	move.w	#$2680,sproffset(a1)
	move.b	#af_scra+$80,actflg(a1)
	moveq	#0,d0
	move.b	(a2)+,d0
	sub.w	d0,yposi(a1)
	move.w	yposi(a1),yposi_m(a1)
	move.b	(a2)+,r_no0(a1)
	move.b	(a2)+,sprhsize(a1)
	move.b	(a2)+,sprpri(a1)
	move.b	(a2)+,patno(a1)
?worknai:
	dbra	d1,?loop
?end:
	rts

masinmove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	masinmove_tbl(pc,d0.w),d1
	jsr	masinmove_tbl(pc,d1.w)
	move.w	#($40+22)/2,d1
	move.w	#$30/2,d2
	move.w	#$18,d3
	move.w	xposi(a0),d4
	jsr	atariridesub
	lea	masinchg,a1
	jsr	patchg
	jmp	frameoutchk
masinmove_tbl:
	dc.w	masinmove0-masinmove_tbl	;$00
	dc.w	masinmove1-masinmove_tbl	;$01
	dc.w	masinmove2-masinmove_tbl	;$02
masinmove0:
	movea.w	actwkadr(a0),a1
	tst.w	msw_flag(a1)
	beq.b	?jump
	movea.w	actwkadr2(a0),a2
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#bakuhatu_act,actno(a1)
	addq.b	#word,r_no0(a1)
	move.w	xposi(a2),xposi(a1)
	move.w	yposi(a2),yposi(a1)
?worknai:
	move.w	#-$400,yspeed(a2)
	move.w	#$800,xspeed(a2)
	addq.b	#word,r_no1(a2)
	move.w	#30-1,masintimer(a0)
	addq.b	#word,r_no1(a0)
?jump:
	rts
masinmove1:
	subq.w	#1,masintimer(a0)
	bpl.b	?end
	move.b	#1,mstno(a0)

	moveq	#animal_num-1,d6
	move.w	#82+09*animal_num,d5
	moveq	#-28,d4
?loop:
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#usagi_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	add.w	d4,xposi(a1)
	move.b	#1,friendflag(a1)
	addq.w	#07,d4
	move.w	d5,runaway_tm(a1)
	subq.w	#8,d5
	dbra	d6,?loop
?worknai:
	movea.w	actwkadr3(a0),a2
	move.w	#60*3,pattim(a2)
	addq.b	#word,r_no1(a2)
	addq.b	#word,r_no1(a0)
?end:
*	rts
masinmove2:
	rts

masinswitch:
	move.w	#($20+22)/2,d1
	move.w	#$10/2,d2
	move.w	#$08,d3
	move.w	xposi(a0),d4
	jsr	atariridesub

	move.w	yposi_m(a0),yposi(a0)
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?jump
	addq.w	#8,yposi(a0)
	clr.b	pltime_f
	move.w	#1,msw_flag(a0)
*	move.b	#1,plautoflag
*	move.w	#$0800,swdata
?jump:
	jmp	frameoutchk
masinkey:
	tst.b	r_no1(a0)
	beq.b	?end
	tst.b	actflg(a0)
	bpl.w	frameout_	;@@@	bpl.w	frameout
	jsr	speedset
?end:
	jmp	frameoutchk
frameout_:			;@@@
	jmp	frameout	;@@@

masinusagi:
	tst.b	r_no1(a0)
	beq.b	?end
	move.b	systemtimer+3,d0
	andi.b	#$07,d0
	bne.b	?jump2
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#usagi_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	jsr	random
	andi.w	#$1f,d0
	subq.w	#06,d0
	tst.w	d1
	bpl.s	?jump
	neg.w	d0
?jump:
	add.w	d0,xposi(a1)
	move.b	#1,friendflag(a1)
	move.w	#12,runaway_tm(a1)
?worknai:
?jump2:
	subq.w	#1,pattim(a0)
	bne.b	?end
	addq.b	#word,r_no0(a0)
	move.w	#60*3,pattim(a0)
?end:
	rts

masinclear:
	moveq	#96-1+16,d0
	moveq	#usagi_act,d1
	lea	actwk10,a1
?loop:
	cmp.b	(a1),d1
	beq.s	?end
	lea	actwide(a1),a1
	dbra	d0,?loop

	jsr	goleset
	jmp	frameout		;Ç≥ÇÊÇ§Ç»ÇÁÅB
?end:
	rts

;------------------------------------------------------------------------------
masinchg:
	dc.w	masinchg0-masinchg,masinchg1-masinchg
masinchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
masinchg1:
	dc.b	04-1	;timer
	dc.b	00,01,02,03,-2,01
;;;	even
;------------------------------------------------------------------------------
masinpat:
	dc.w	masinsp00-masinpat
	dc.w	masinsp01-masinpat
	dc.w	masinsp02-masinpat
	dc.w	masinsp03-masinpat
	dc.w	masinsp04-masinpat
	dc.w	masinsp05-masinpat
masinsp00:
; masin1            Hsize 064 Vsize 064
	dc.b	$00,$07

	spno	$e0,$0d,$0000,$e0
	spno	$e0,$0d,$0800,$00
	spno	$f0,$0a,$0008,$e0
	spno	$f0,$06,$0011,$f8
	spno	$f0,$0a,$0808,$08
	spno	$08,$0e,$0017,$e0
	spno	$08,$0e,$0817,$00

masinsp01:
; masin2            Hsize 064 Vsize 064
	dc.b	$00,$07

	spno	$e0,$0d,$0000,$e0
	spno	$e0,$0d,$0800,$00
	spno	$08,$0e,$0017,$e0
	spno	$08,$0e,$0817,$00

	spno	$e8,$06,$0011,$f8
	spno	$f8,$0a,$0008,$e0
	spno	$f8,$0a,$0808,$08
	spno	$f0,$06,$0023,$f8

masinsp02:
; masin3            Hsize 064 Vsize 064
	dc.b	$00,$07

	spno	$e0,$0d,$0000,$e0
	spno	$e0,$0d,$0800,$00
	spno	$08,$0e,$0017,$e0
	spno	$08,$0e,$0817,$00

	spno	$e0,$06,$0011,$f8
	spno	$00,$0a,$0008,$e0
	spno	$00,$0a,$0808,$08
	spno	$f0,$06,$0023,$f8

masinsp03:
; masin4            Hsize 064 Vsize 064
	dc.b	$00,$05

	spno	$e0,$0d,$0000,$e0
	spno	$e0,$0d,$0800,$00
	spno	$f0,$06,$0023,$f8
	spno	$08,$0e,$0017,$e0
	spno	$08,$0e,$0817,$00

masinsp04:
; SWITCH           Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$0029,$f0
	spno	$f8,$05,$0829,$00

masinsp05:
; KEY              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$002d,$f8

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
