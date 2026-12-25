;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	hasi0c,hasi0cpat
	xref	frameoutchkx,frameoutchkn,speedset2
	xref	actionsub,atariridesub,soundset,dualmodesub

xposi_m		equ	$30
yposi_m		equ	$32
hasi0chsize	equ	$34
hasi0cvsize	equ	$36
hasi0ctimer	equ	$38
hasi0ctimer2	equ	$3a
;------------------------------------------------------------------------------
hasi0c:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	hasi0c_move_tbl(pc,d0.w),d1
	jmp	hasi0c_move_tbl(pc,d1.w)
hasi0c_move_tbl:
	dc.w	hasi0cinit-hasi0c_move_tbl
	dc.w	hasi0cmove-hasi0c_move_tbl
hasi0cinit:
	addq.b	#word,r_no0(a0)
	move.l	#hasi0cpat,patbase(a0)
	move.w	#$437c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
*	move.w	gametimer+0,d0
*	lsr.w	#4,d0
*	andi.b	#$0f,d0
*	move.b	d0,patno(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#4,d0
	move.w	d0,hasi0ctimer(a0)
	bsr.w	hasi0csub
hasi0cmove:
	tst.w	hasi0ctimer(a0)
	beq.b	?jump3
	subq.w	#1,hasi0ctimer(a0)
	jmp	frameoutchkn	;@@@	bra.w	frameoutchkn
?jump3:
	subq.w	#1,hasi0ctimer2(a0)
	bpl.b	hasi0cmove3
	move.w	#16-1,hasi0ctimer2(a0)
	addq.b	#1,patno(a0)
	andi.b	#$0f,patno(a0)
	bne.b	hasi0cmove2
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#4,d0
	move.w	d0,hasi0ctimer(a0)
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
	move.w	xposi_m(a0),xposi(a0)
	bra.b	hasi0csub
hasi0cmove2:
	bsr.b	hasi0csub
hasi0cmove3:
	move.w	hasi0chsize(a0),d1
	addi.w	#22/2,d1
	move.w	hasi0cvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx
hasi0csub:
	moveq	#0,d0
	move.b	patno(a0),d0
	add.w	d0,d0
	add.w	d0,d0
	lea	hasi0ctbl(pc,d0.w),a1
	move.b	(a1)+,d0
	ext.w	d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
?jump:
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	move.b	(a1)+,d0
	ext.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	moveq	#0,d1
	moveq	#0,d2
	moveq	#0,d3
	move.b	(a1)+,d1
	move.b	(a1)+,d2
	move.w	d1,hasi0chsize(a0)
	move.b	d1,sprhsize(a0)
	move.w	d2,hasi0cvsize(a0)
	rts
hasi0ctbl:
	dc_b	$ffd8,$0018,$0010/2,$0010/2
	dc_b	$ffd8,$0010,$0010/2,$0020/2
	dc_b	$ffd8,$0008,$0010/2,$0030/2
	dc_b	$ffd8,$0000,$0010/2,$0040/2
	dc_b	$ffe0,$0000,$0020/2,$0040/2
	dc_b	$ffe8,$00f8,$0030/2,$0030/2
	dc_b	$fff0,$00f0,$0040/2,$0020/2
	dc_b	$fff8,$00e8,$0050/2,$0010/2

	dc_b	$0008,$00e8,$0050/2,$0010/2
	dc_b	$0010,$00f0,$0040/2,$0020/2
	dc_b	$0018,$00f8,$0030/2,$0030/2
	dc_b	$0020,$0000,$0020/2,$0040/2
	dc_b	$0028,$0000,$0010/2,$0040/2
	dc_b	$0028,$0008,$0010/2,$0030/2
	dc_b	$0028,$0010,$0010/2,$0020/2
	dc_b	$0028,$0018,$0010/2,$0010/2

;;;	dc.b	$ffd8,$0018,$0010/2,$0010/2	@@@
;;;	dc.b	$ffd8,$0010,$0010/2,$0020/2
;;;	dc.b	$ffd8,$0008,$0010/2,$0030/2
;;;	dc.b	$ffd8,$0000,$0010/2,$0040/2
;;;	dc.b	$ffe0,$0000,$0020/2,$0040/2
;;;	dc.b	$ffe8,$00f8,$0030/2,$0030/2
;;;	dc.b	$fff0,$00f0,$0040/2,$0020/2
;;;	dc.b	$fff8,$00e8,$0050/2,$0010/2
;;;
;;;	dc.b	$0008,$00e8,$0050/2,$0010/2
;;;	dc.b	$0010,$00f0,$0040/2,$0020/2
;;;	dc.b	$0018,$00f8,$0030/2,$0030/2
;;;	dc.b	$0020,$0000,$0020/2,$0040/2
;;;	dc.b	$0028,$0000,$0010/2,$0040/2
;;;	dc.b	$0028,$0008,$0010/2,$0030/2
;;;	dc.b	$0028,$0010,$0010/2,$0020/2
;;;	dc.b	$0028,$0018,$0010/2,$0010/2

;------------------------------------------------------------------------------
hasi0cpat:
	dc.w	hasi0csp00-hasi0cpat
	dc.w	hasi0csp01-hasi0cpat
	dc.w	hasi0csp02-hasi0cpat
	dc.w	hasi0csp03-hasi0cpat
	dc.w	hasi0csp04-hasi0cpat
	dc.w	hasi0csp05-hasi0cpat
	dc.w	hasi0csp06-hasi0cpat
	dc.w	hasi0csp07-hasi0cpat
	dc.w	hasi0csp07-hasi0cpat
	dc.w	hasi0csp09-hasi0cpat
	dc.w	hasi0csp10-hasi0cpat
	dc.w	hasi0csp11-hasi0cpat
	dc.w	hasi0csp03-hasi0cpat
	dc.w	hasi0csp02-hasi0cpat
	dc.w	hasi0csp01-hasi0cpat
	dc.w	hasi0csp00-hasi0cpat

hasi0csp00:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

hasi0csp01:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$02

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8

hasi0csp02:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$03

	spno	$e8,$05,$0000,$f8
	spno	$f8,$05,$0000,$f8
	spno	$08,$05,$0000,$f8

hasi0csp03:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$04

	spno	$e0,$05,$0000,$f8
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0000,$f8
	spno	$10,$05,$0000,$f8

hasi0csp04:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$05

	spno	$e0,$05,$0000,$00
	spno	$e0,$05,$0000,$f0
	spno	$f0,$05,$0000,$f0
	spno	$00,$05,$0000,$f0
	spno	$10,$05,$0000,$f0

hasi0csp05:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$05

	spno	$e8,$05,$0000,$08
	spno	$e8,$05,$0000,$f8
	spno	$e8,$05,$0000,$e8
	spno	$f8,$05,$0000,$e8
	spno	$08,$05,$0000,$e8

hasi0csp06:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$05

	spno	$f0,$05,$0000,$10
	spno	$f0,$05,$0000,$00
	spno	$f0,$05,$0000,$f0
	spno	$f0,$05,$0000,$e0
	spno	$00,$05,$0000,$e0

hasi0csp07:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$05

	spno	$f8,$05,$0000,$18
	spno	$f8,$05,$0000,$08
	spno	$f8,$05,$0000,$f8
	spno	$f8,$05,$0000,$e8
	spno	$f8,$05,$0000,$d8

hasi0csp09:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$05

	spno	$00,$05,$0000,$10
	spno	$f0,$05,$0000,$10
	spno	$f0,$05,$0000,$00
	spno	$f0,$05,$0000,$f0
	spno	$f0,$05,$0000,$e0

hasi0csp10:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$05

	spno	$08,$05,$0000,$08
	spno	$f8,$05,$0000,$08
	spno	$e8,$05,$0000,$08
	spno	$e8,$05,$0000,$f8
	spno	$e8,$05,$0000,$e8

hasi0csp11:
; HASI             Hsize 016 Vsize 016
	dc.b	$00,$05

	spno	$10,$05,$0000,$00
	spno	$00,$05,$0000,$00
	spno	$f0,$05,$0000,$00
	spno	$e0,$05,$0000,$00
	spno	$e0,$05,$0000,$f0

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
