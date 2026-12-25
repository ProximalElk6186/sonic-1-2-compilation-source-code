;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	kaiten,kaitenpat
	xref	frameout,frameoutchk,dualmodesub
	xref	actionsub,patchg,soundset
	xref	ridechksub

kaitentimer	equ	$30
kaitentimer_m	equ	$32
kaitenflag	equ	$34
kaitenstarttim	equ	$36
kaitenand	equ	$38

*	globals	on
;------------------------------------------------------------------------------
kaiten:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	kaiten_move_tbl(pc,d0.w),d1
	jmp	kaiten_move_tbl(pc,d1.w)
kaiten_move_tbl:
	dc.w	kaiteninit-kaiten_move_tbl
	dc.w	kaiteninit2-kaiten_move_tbl
	dc.w	kaitenmove-kaiten_move_tbl
kaiteninit:
*	move.b	#$70,userflag(a0)

	addq.b	#word,r_no0(a0)
	move.l	#kaitenpat,patbase(a0)
	move.w	#$e3b0,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$f0,d0
	addi.w	#$10,d0
	move.w	d0,d1
	subq.w	#1,d0
	move.w	d0,kaitentimer(a0)
	move.w	d0,kaitentimer_m(a0)
*0   1   2   3   4   5   6   7    8 .... 15
*128 256 384 512 640 768 869 1024   .... 2048
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	addq.w	#1,d0
	lsl.w	#4,d0
	move.b	d0,kaitenstarttim(a0)
;	subq.w	#1,d1
;	move.w	d1,kaitenand(a0)
kaiteninit2:
	move.b	systemtimer+3,d0
	add.b	kaitenstarttim(a0),d0
	bne.b	kaitenmove2
	addq.b	#word,r_no0(a0)
kaitenmove:
	subq.w	#1,kaitentimer(a0)
	bpl.b	?jump2
	move.w	#128-1,kaitentimer(a0)
	tst.b	mstno(a0)
	beq.b	?jump1
	move.w	kaitentimer_m(a0),kaitentimer(a0)
?jump1:
	bchg.b	#0,mstno(a0)
?jump2:
	lea	kaitenchg,a1
	jsr	patchg
kaitenmove2:
	tst.b	patno(a0)
	bne.b	?jump3
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#16+1,d3
	move.w	xposi(a0),d4
	bsr.w	ridechksub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?jump3:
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
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

;------------------------------------------------------------------------------
kaitenchg:
	dc.w	kaitenchg0-kaitenchg,kaitenchg1-kaitenchg
kaitenchg0:
	dc.b	08-1	;timer
	dc.b	00,01,02,03,04,-2,01
kaitenchg1:
	dc.b	08-1	;timer
	dc.b	04,03,02,01,00,-2,01
;;;	even
;------------------------------------------------------------------------------
kaitenpat:
	dc.w	kaitensp00-kaitenpat
	dc.w	kaitensp01-kaitenpat
	dc.w	kaitensp02-kaitenpat
	dc.w	kaitensp03-kaitenpat
	dc.w	kaitensp04-kaitenpat
kaitensp00:
; KAITEN1          Hsize 032 Vsize 008
	dc.b	$00,$02

	spno	$f0,$0c,$0000,$f0
; KAITEN0          Hsize 032 Vsize 024
	spno	$f8,$0e,$0024,$f0

kaitensp01:
; KAITEN2          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$e8,$0f,$0004,$f0
; KAITEN0          Hsize 032 Vsize 024
	spno	$f8,$0e,$0024,$f0

kaitensp02:
; KAITEN3          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f4,$0f,$0014,$f0
; KAITEN0          Hsize 032 Vsize 024
	spno	$f8,$0e,$0024,$f0

kaitensp03:
; KAITEN2          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$00,$0f,$1004,$f0
; KAITEN0          Hsize 032 Vsize 024
	spno	$f8,$0e,$0024,$f0

kaitensp04:
; KAITEN1          Hsize 032 Vsize 008
	dc.b	$00,$02

	spno	$10,$0c,$1000,$f0
; KAITEN0          Hsize 032 Vsize 024
	spno	$f8,$0e,$0024,$f0

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
