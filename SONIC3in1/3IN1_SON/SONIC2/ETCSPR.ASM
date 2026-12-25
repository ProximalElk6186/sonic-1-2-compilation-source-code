;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	water,taki,takipat,scopec,scopecpat,scoli,scolipat,hashira
	xdef	bakuhatu,rollc,clselect,ballchange
	xref	frameout,frameoutchk,atariridesub,atariridesub2,actwkchk
	xref	actionsub,patchg,soundset,scronchk,dualmodesub,colichgpat
	xref	frameoutchkn

*** yama ************************************************************************
	xdef	bakuhatupat
	xdef	bakuhatusp00
	xdef	bakuhatusp01
	xdef	bakuhatusp02
	xdef	bakuhatusp03
	xdef	bakuhatusp04
*********************************************************************************

;------------------------------------------------------------------------------
xoffset		equ	$30
wflag		equ	$32
;------------------------------------------------------------------------------
water:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	water_move_tbl(pc,d0.w),d1
	jmp	water_move_tbl(pc,d1.w)
water_move_tbl:
	dc.w	waterinit-water_move_tbl
	dc.w	watermove-water_move_tbl
	dc.w	watermove2-water_move_tbl
waterinit:
	addq.b	#word,r_no0(a0)
	move.l	#waterpat,patbase(a0)
	move.w	#$8400,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$100/2,sprhsize(a0)
	move.w	xposi(a0),xoffset(a0)
	cmpi.b	#$0f,stageno
	bne.b	?jump
	addq.b	#word,r_no0(a0)
	move.l	#suimenpat,patbase(a0)
	bra.w	watermove2
?jump:
watermove:
	ifnz	0
	move.w	scra_h_posit,d1
	andi.w	#$ffe0,d1
	add.w	xoffset(a0),d1
	btst.b	#0,gametimer+1
	beq.b	?jump
	addi.w	#32,d1
?jump:
	move.w	d1,xposi(a0)
	endif

	move.w	waterposi,d1
	move.w	d1,yposi(a0)
	*
	tst.b	wflag(a0)
	bne.b	?jump0
	btst.b	#7,swdata1+1
	beq.b	?jump1
	addq.b	#3,patno(a0)
	move.b	#1,wflag(a0)
	bra.b	?jump2
?jump0:
	tst.w	pauseflag		; master cut
	bne.b	?jump2			; master cut
	move.b	#0,wflag(a0)
	subq.b	#3,patno(a0)
?jump1:
*	subq.b	#1,pattim(a0)
*	bpl.b	?jump2
*	move.b	#8-1,pattim(a0)
*	addq.b	#1,patno(a0)
*	cmpi.b	#3,patno(a0)
*	bcs.b	?jump2
*	move.b	#0,patno(a0)
?jump2:
	lea	waterpattbl,a1
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	(a1,d1.w),patno(a0)
	addq.b	#1,patcnt(a0)
	andi.b	#63,patcnt(a0)
	jmp	actionsub	;@@@	bra.w	actionsub
waterpattbl:
	dc.b	0,1,0,1,0,1,0,1,0,1,0,1,0,1,0,1
	dc.b	1,2,1,2,1,2,1,2,1,2,1,2,1,2,1,2
	dc.b	2,1,2,1,2,1,2,1,2,1,2,1,2,1,2,1
	dc.b	1,0,1,0,1,0,1,0,1,0,1,0,1,0,1,0

watermove2:
	move.w	waterposi,d1
	move.w	d1,yposi(a0)
	*
	tst.b	wflag(a0)
	bne.b	?jump0
	btst.b	#7,swdata1+1
	beq.b	?jump1
	addq.b	#2,patno(a0)
	move.b	#1,wflag(a0)
	bra.b	?jump2
?jump0:
	tst.w	pauseflag		; master cut
	bne.b	?jump2			; master cut
	move.b	#0,wflag(a0)
	subq.b	#2,patno(a0)
?jump1:
	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#6-1,pattim(a0)
	addq.b	#1,patno(a0)
	andi.b	#1,patno(a0)
?jump2:
	jmp	actionsub	;@@@	bra.w	actionsub

;------------------------------------------------------------------------------
waterpat:
	dc.w	watersp0-waterpat
	dc.w	watersp1-waterpat
	dc.w	watersp2-waterpat
	dc.w	watersp3-waterpat
	dc.w	watersp4-waterpat
	dc.w	watersp5-waterpat

watersp0:
; SUIMEN1          Hsize 032 Vsize 016
	dc.b	$00,$03

	spno	$f8+0,$0d,$0000,$a0
	spno	$f8+0,$0d,$0000,$e0
	spno	$f8+0,$0d,$0000,$20

watersp1:
; SUIMEN2          Hsize 032 Vsize 016
	dc.b	00,$03

	spno	$f8+0,$0d,$0008,$a0
	spno	$f8+0,$0d,$0008,$e0
	spno	$f8+0,$0d,$0008,$20

watersp2:
; SUIMEN3          Hsize 032 Vsize 008
	dc.b	00,$03

	spno	$f8+0,$0d,$0010,$a0
	spno	$f8+0,$0d,$0010,$e0
	spno	$f8+0,$0d,$0010,$20

watersp3:
; SUIMEN1          Hsize 032 Vsize 008
	dc.b	00,$06

	spno	$f8+0,$0d,$0000,$a0
	spno	$f8+0,$0d,$0008,$c0
	spno	$f8+0,$0d,$0000,$e0
	spno	$f8+0,$0d,$0008,$00
	spno	$f8+0,$0d,$0000,$20
	spno	$f8+0,$0d,$0008,$40

watersp4:
; SUIMEN2          Hsize 032 Vsize 008
	dc.b	00,$06

	spno	$f8+0,$0d,$0008,$a0
	spno	$f8+0,$0d,$0010,$c0
	spno	$f8+0,$0d,$0008,$e0
	spno	$f8+0,$0d,$0010,$00
	spno	$f8+0,$0d,$0008,$20
	spno	$f8+0,$0d,$0010,$40

watersp5:
; SUIMEN3          Hsize 032 Vsize 008
	dc.b	00,$06

	spno	$f8+0,$0d,$0010,$a0
	spno	$f8+0,$0d,$0008,$c0
	spno	$f8+0,$0d,$0010,$e0
	spno	$f8+0,$0d,$0008,$00
	spno	$f8+0,$0d,$0010,$20
	spno	$f8+0,$0d,$0008,$40
;;;	even

suimenpat:
	dc.w	suimensp00-suimenpat
	dc.w	suimensp01-suimenpat
	dc.w	suimensp02-suimenpat
	dc.w	suimensp03-suimenpat

suimensp00:
; 1                Hsize 032 Vsize 016
	dc.b	$00,$03

	spno	$f8+4,$0d,$0000,$a0
	spno	$f8+4,$0d,$0000,$e0
	spno	$f8+4,$0d,$0000,$20

suimensp01:
; 11               Hsize 032 Vsize 016
	dc.b	$00,$03

	spno	$f8+4,$0d,$0008,$a0
	spno	$f8+4,$0d,$0008,$e0
	spno	$f8+4,$0d,$0008,$20

suimensp02:
; 1                Hsize 032 Vsize 016
	dc.b	$00,$06

	spno	$f8+4,$0d,$0000,$a0
	spno	$f8+4,$0d,$0000,$c0
	spno	$f8+4,$0d,$0000,$e0
	spno	$f8+4,$0d,$0000,$00
	spno	$f8+4,$0d,$0000,$20
	spno	$f8+4,$0d,$0000,$40

suimensp03:
; 11               Hsize 032 Vsize 016
	dc.b	$00,$06

	spno	$f8+4,$0d,$0008,$a0
	spno	$f8+4,$0d,$0008,$c0
	spno	$f8+4,$0d,$0008,$e0
	spno	$f8+4,$0d,$0008,$00
	spno	$f8+4,$0d,$0008,$20
	spno	$f8+4,$0d,$0008,$40


;------------------------------------------------------------------------------
taki:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	taki_move_tbl(pc,d0.w),d1
	jmp	taki_move_tbl(pc,d1.w)
taki_move_tbl:
	dc.w	takiinit-taki_move_tbl
	dc.w	takimove-taki_move_tbl
takiinit:
	addq.b	#word,r_no0(a0)
	move.l	#takipat,patbase(a0)
	move.w	#$239e,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.w	xposi(a0),xoffset(a0)
	move.b	#0,sprpri(a0)

	move.b	#$100/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
takimove:
	tst.w	dualmode		; dual mode check
	bne.b	?frameoutd

	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
?frameoutd:
	move.w	xposi(a0),d1
	move.w	d1,d2
	subi.w	#$40,d1
	addi.w	#$40,d2

	move.b	userflag(a0),d3

	move.b	#0,patno(a0)
	move.w	playerwk+xposi,d0
	cmp.w	d1,d0
	bcs.b	?jump
	cmp.w	d2,d0
	bcc.b	?jump
	move.b	#1,patno(a0)
	add.b	d3,patno(a0)
	jmp	actionsub	;@@@	bra.w	actionsub
?jump:
	move.w	playerwk2+xposi,d0
	cmp.w	d1,d0
	bcs.b	?end
	cmp.w	d2,d0
	bcc.b	?end
	move.b	#1,patno(a0)
?end:
	add.b	d3,patno(a0)
	jmp	actionsub	;@@@	bra.w	actionsub

;------------------------------------------------------------------------------
takipat:
	dc.w	takisp00-takipat
	dc.w	takisp01-takipat
	dc.w	takisp02-takipat
	dc.w	takisp03-takipat
	dc.w	takisp04-takipat
	dc.w	takisp05-takipat
	dc.w	takisp06-takipat
	dc.w	takisp07-takipat

takisp00:
takisp06:
; TAKI_T           Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$80,$0d,$0000,$e0
	spno	$80,$0d,$0000,$00

takisp01:
; TAKI_T           Hsize 032 Vsize 016
	dc.b	$00,$12

	spno	$80,$0d,$0000,$e0
	spno	$80,$0d,$0000,$00
; TAKI             Hsize 032 Vsize 064
	spno	$80,$0f,$0008,$e0
	spno	$80,$0f,$0008,$00
	spno	$a0,$0f,$0008,$e0
	spno	$a0,$0f,$0008,$00
	spno	$c0,$0f,$0008,$e0
	spno	$c0,$0f,$0008,$00
	spno	$e0,$0f,$0008,$e0
	spno	$e0,$0f,$0008,$00
	spno	$00,$0f,$0008,$e0
	spno	$00,$0f,$0008,$00
	spno	$20,$0f,$0008,$e0
	spno	$20,$0f,$0008,$00
	spno	$40,$0f,$0008,$e0
	spno	$40,$0f,$0008,$00
	spno	$60,$0f,$0008,$e0
	spno	$60,$0f,$0008,$00

takisp02:
takisp04:
	dc.b	$00,$00

takisp03:
; TAKI             Hsize 032 Vsize 064
	dc.b	$00,$04

	spno	$e0,$0f,$0008,$e0
	spno	$e0,$0f,$0008,$00
	spno	$00,$0f,$0008,$e0
	spno	$00,$0f,$0008,$00

takisp05:
; TAKI             Hsize 032 Vsize 064
	dc.b	$00,$0a

	spno	$c0,$0f,$0008,$e0
	spno	$c0,$0f,$0008,$00
	spno	$e0,$0f,$0008,$e0
	spno	$e0,$0f,$0008,$00
	spno	$00,$0f,$0008,$e0
	spno	$00,$0f,$0008,$00
	spno	$20,$0f,$0008,$e0
	spno	$20,$0f,$0008,$00
	spno	$40,$0f,$0008,$e0
	spno	$40,$0f,$0008,$00

takisp07:
; TAKI_T           Hsize 032 Vsize 016
	dc.b	$00,$0e

	spno	$80,$0d,$0000,$e0
	spno	$80,$0d,$0000,$00
; TAKI             Hsize 032 Vsize 064
	spno	$80,$0f,$0008,$e0
	spno	$80,$0f,$0008,$00
	spno	$a0,$0f,$0008,$e0
	spno	$a0,$0f,$0008,$00
	spno	$c0,$0f,$0008,$e0
	spno	$c0,$0f,$0008,$00
	spno	$e0,$0f,$0008,$e0
	spno	$e0,$0f,$0008,$00
	spno	$00,$0f,$0008,$e0
	spno	$00,$0f,$0008,$00
	spno	$20,$0f,$0008,$e0
	spno	$20,$0f,$0008,$00

;------------------------------------------------------------------------------
;	scope colition
scopec:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	scopec_move_tbl(pc,d0.w),d1
	jmp	scopec_move_tbl(pc,d1.w)
scopec_move_tbl:
	dc.w	scopecinit-scopec_move_tbl
	dc.w	scopecmove-scopec_move_tbl
scopecinittbl:
	*	 40*40  80*40 100*40
	dc.b	$80+22,$80+20,$80+21
;;;	even
scopecinit:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.b	scopecinittbl(pc,d0.w),colino(a0)

	move.l	#scopecpatr,patbase(a0)
	tst.w	editmode
	beq.b	?jump
	move.l	#scopecpat,patbase(a0)
?jump:
	move.w	#$8680,sproffset(a0)
	move.b	#af_scra+$80,actflg(a0)
	move.b	#$100/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),patno(a0)
scopecmove:
*	bset.b	#af_screen,actflg(a0)
*	ori.b	#$80,actflg(a0)
*	cmpi.b	#word*3,playerwk+r_no0
*	bcs.b	?plydie
*	bclr.b	#af_screen,actflg(a0)
*	andi.b	#$7f,actflg(a0)
*?plydie:
	tst.w	dualmode		; dual mode check
	bne.b	?jump0
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
?jump0:
	tst.w	editmode
	beq.b	?jump
	jsr	actionsub	;@@@	bsr.w	actionsub
?jump:
	rts

scopecpatr:
	dc.w	scopecsp0r-scopecpatr
	dc.w	scopecsp0r-scopecpatr
	dc.w	scopecsp0r-scopecpatr
scopecsp0r:
	dc.b	$00,$00

scopecpat:
	dc.w	scopecsp0-scopecpat
	dc.w	scopecsp1-scopecpat
	dc.w	scopecsp2-scopecpat
scopecsp0:
	dc.b	00,$04
	spno	$e0,$05,$0034,$e0
	spno	$e0,$05,$0034,$10
	spno	$10,$05,$0034,$e0
	spno	$10,$05,$0034,$10
scopecsp1:
	dc.b	00,$04
	spno	$e0,$05,$0034,$c0
	spno	$e0,$05,$0034,$30
	spno	$10,$05,$0034,$c0
	spno	$10,$05,$0034,$30
scopecsp2:
	dc.b	00,$04
	spno	$e0,$05,$0034,$80
	spno	$e0,$05,$0034,$70
	spno	$10,$05,$0034,$80
	spno	$10,$05,$0034,$70

;------------------------------------------------------------------------------
scoli:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	scoli_move_tbl(pc,d0.w),d1
	jmp	scoli_move_tbl(pc,d1.w)
scoli_move_tbl:
	dc.w	scoliinit-scoli_move_tbl
	dc.w	scolimove-scoli_move_tbl
scoliinit:
	addq.b	#word,r_no0(a0)
	move.l	#scolipat,patbase(a0)
	move.w	#$8680,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
*	move.b	#4,sprpri(a0)

	move.b	userflag(a0),d0
	move.b	d0,d1
	andi.w	#$f0,d0
	addi.w	#$10,d0
	lsr.w	#1,d0
	move.b	d0,sprhsize(a0)
	andi.w	#$0f,d1
	addq.w	#1,d1
	lsl.w	#4-1,d1
	move.b	d1,sprvsize(a0)
scolimove:
*	bsr.w	scronchk
*	bne.b	?jump3			;z=0:ok	z=1:no
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub2
?jump3:
	tst.w	dualmode		; dual mode check
	bne.b	?jump0
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
?jump0:
*	tst.w	editmode
*	beq.b	?jump
*	jmp	actionsub
*?jump:
	rts
;------------------------------------------------------------------------------
scolipat:
	dc.w	scolisp0-scolipat
	dc.w	scolisp1-scolipat
	dc.w	scolisp2-scolipat
scolisp0:
	dc.b	00,$04
	spno	$f0,$05,$001c,$f0
	spno	$f0,$05,$001c,$00
	spno	$00,$05,$001c,$f0
	spno	$00,$05,$001c,$00
scolisp1:
	dc.b	00,$04
	spno	$e0,$05,$001c,$c0
	spno	$e0,$05,$001c,$30
	spno	$10,$05,$001c,$c0
	spno	$10,$05,$001c,$30
scolisp2:
	dc.b	00,$04
	spno	$e0,$05,$001c,$80
	spno	$e0,$05,$001c,$70
	spno	$10,$05,$001c,$80
	spno	$10,$05,$001c,$70
;;;	even
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
hashira:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	hashira_move_tbl(pc,d0.w),d1
	jmp	hashira_move_tbl(pc,d1.w)
hashira_move_tbl:
	dc.w	hashirainit-hashira_move_tbl
	dc.w	hashiramove-hashira_move_tbl
hashirainit:
	addq.b	#word,r_no0(a0)
	move.l	#hashirapat,patbase(a0)
	move.w	#$c373,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#$20/2,sprhsize(a0)
	move.b	#7,sprpri(a0)
hashiramove:
*	move.b	scra_h_posit,d1
*	lsr.b	#2,d1
*	andi.w	#3,d1
*	move.b	d1,patno(a0)
*	andi.w	#1,d1
*	beq.b	?jump2

	move.w	scra_h_posit,d1
	andi.w	#$3ff,d1
	cmpi.w	#$2e0,d1
	bcc.b	?jump
	asr.w	#1,d1
	move.w	d1,d0
	asr.w	#1,d1
	add.w	d1,d0
	neg.w	d0
	move.w	d0,hposi(a0)
*	move.b	#7,sprpri(a0)

	move.w	scra_v_posit,d1
	asr.w	#1,d1
*0-390
	andi.w	#$3f,d1
	neg.w	d1
	addi.w	#$100,d1
	move.w	d1,vposi(a0)
	jmp	actionsub	;@@@	bra.w	actionsub
?jump:
	rts

	ifnz	0
?jump2:
	move.l	scra_h_posit,d1
	add.l	d1,d1
	swap	d1
	move.w	d1,d0
	andi.w	#$200,d0
	bne.b	?jump
	neg.w	d1
	move.w	d1,hposi(a0)
	move.b	#0,sprpri(a0)

	move.l	scra_v_posit,d1
	add.l	d1,d1
	swap	d1
	andi.w	#$3f,d1
	neg.w	d1
	addi.w	#$100,d1
	move.w	d1,vposi(a0)
	jmp	actionsub	;@@@	bra.w	actionsub
	endif

;------------------------------------------------------------------------------
hashirapat:
	dc.w	hashirasp00-hashirapat
*	dc.w	hashirasp01-hashirapat
*	dc.w	hashirasp00-hashirapat
*	dc.w	hashirasp02-hashirapat
hashirasp00:
; HASHIRA-A        Hsize 032 Vsize 032
	dc.b	00,$09

	spno	$80,$0f,$a000,$f0
	spno	$a0,$0f,$b000,$f0
	spno	$c0,$0f,$a000,$f0
	spno	$e0,$0f,$b000,$f0
	spno	$00,$0f,$a000,$f0
	spno	$20,$0f,$b000,$f0
	spno	$40,$0f,$a000,$f0
	spno	$60,$0f,$b000,$f0
	spno	$7f,$0f,$a000,$f0

	ifnz	0
hashirasp01:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$09

	spno	$80,$05,$0010,$f8
; 2                Hsize 016 Vsize 032
	spno	$90,$07,$0014,$f8
	spno	$b0,$07,$0014,$f8
	spno	$d0,$07,$0014,$f8
	spno	$f0,$07,$0014,$f8
	spno	$10,$07,$0014,$f8
	spno	$30,$07,$0014,$f8
	spno	$50,$07,$0014,$f8
	spno	$70,$05,$0014,$f8

hashirasp02:
; 1                Hsize 008 Vsize 008
	dc.b	$00,$09

	spno	$88,$00,$001c,$fc
; 2                Hsize 008 Vsize 032
	spno	$90,$03,$201d,$fc
	spno	$b0,$03,$201d,$fc
	spno	$d0,$03,$201d,$fc
	spno	$f0,$03,$201d,$fc
	spno	$10,$03,$201d,$fc
	spno	$30,$03,$201d,$fc
	spno	$50,$03,$201d,$fc
	spno	$70,$03,$201d,$fc

	endif
;------------------------------------------------------------------------------
emytensuu	equ	$3e
;------------------------------------------------------------------------------
bakuhatu:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bakuhatu_move_tbl(pc,d0.w),d1
	jmp	bakuhatu_move_tbl(pc,d1.w)
bakuhatu_move_tbl:
	dc.w	bakuhatuinit-bakuhatu_move_tbl
	dc.w	bakuhatuinit2-bakuhatu_move_tbl
	dc.w	bakuhatumove-bakuhatu_move_tbl
bakuhatuinit:
	addq.b	#word,r_no0(a0)
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#usagi_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	emytensuu(a0),emytensuu(a1)
?worknai:
bakuhatuinit2:
	addq.b	#word,r_no0(a0)
	move.l	#bakuhatupat,patbase(a0)
	move.w	#$05a4,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#0,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	#4-1,pattim(a0)
	move.b	#0,patno(a0)
	move.w	#$c1,d0		*	af,d0
	jsr	soundset
bakuhatumove:
	subq.b	#1,pattim(a0)
	bpl.b	?jump
	move.b	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#5,patno(a0)
	beq.w	frameout_	;@@@	beq.w	frameout
?jump:
	jmp	actionsub	;@@@	bra.w	actionsub

;------------------------------------------------------------------------------
bakuhatupat:
	dc.w	bakuhatusp00-bakuhatupat
	dc.w	bakuhatusp01-bakuhatupat
	dc.w	bakuhatusp02-bakuhatupat
	dc.w	bakuhatusp03-bakuhatupat
	dc.w	bakuhatusp04-bakuhatupat
bakuhatusp00:
; B1               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

bakuhatusp01:
; B2               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$2004,$f0

bakuhatusp02:
; B3               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$2014,$f0

bakuhatusp03:
; B4               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$2024,$f0

bakuhatusp04:
; B5               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$2034,$f0

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
colisize	equ	$32
rollcflag	equ	$34

ballmode	equ	$39		;1: ball mode

auto_framein	equ	2*2
;------------------------------------------------------------------------------
;	roll colition
rollc:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	rollc_move_tbl(pc,d0.w),d1
	jsr	rollc_move_tbl(pc,d1.w)
*	tst.w	debugflag
*	beq.w	frameoutchkn
*	jmp	frameoutchk
	jmp	frameoutchkn
rollc_move_tbl:
	dc.w	rollcinit-rollc_move_tbl
	dc.w	rollcmove-rollc_move_tbl
	dc.w	rollcmove2-rollc_move_tbl
rollcinit:
	addq.b	#word,r_no0(a0)
	move.l	#colichgpat,patbase(a0)
	move.w	#$06bc,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#5,sprpri(a0)
	move.b	userflag(a0),d0
	btst.l	#2,d0
	beq.b	?jump
	addq.b	#word,r_no0(a0)
	andi.w	#$07,d0
	move.b	d0,patno(a0)
	andi.w	#$03,d0
	add.w	d0,d0
	move.w	?tbl(pc,d0.w),colisize(a0)

	move.w	yposi(a0),d1
	lea	playerwk,a1
	cmp.w	yposi(a1),d1
	bcc.b	?jump1
	move.b	#1,rollcflag(a0)
?jump1:
	lea	playerwk2,a1
	cmp.w	yposi(a1),d1
	bcc.b	?jump2
	move.b	#1,rollcflag+1(a0)
?jump2:
	bra.w	rollcmove2
?tbl:
	dc.w	$20,$40,$80,$100
?jump:
	andi.w	#$03,d0
	move.b	d0,patno(a0)
	add.w	d0,d0
	move.w	?tbl(pc,d0.w),colisize(a0)

	move.w	xposi(a0),d1
	lea	playerwk,a1
	cmp.w	xposi(a1),d1
	bcc.b	?jump3
	move.b	#1,rollcflag(a0)
?jump3:
	lea	playerwk2,a1
	cmp.w	xposi(a1),d1
	bcc.b	?jump4
	move.b	#1,rollcflag+1(a0)
?jump4:
rollcmove:
	tst.w	editmode
	bne.b	?end
	move.w	xposi(a0),d1
	lea	rollcflag(a0),a2
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
	cmpi.w	#auto_framein,automode
	beq.b	?end
?sub:
	tst.b	(a2)+
	bne.b	?leftchk
?rightchk:
	cmp.w	xposi(a1),d1
	bhi.b	?end
	move.b	#1,-1(a2)
?rightchk2:
	move.w	yposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	bcs.b	?end
	cmp.w	d3,d4
	bcc.b	?end
*right
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump3
	move.b	#1,ballmode(a1)
	bra.b	ballchange
?jump3:
	move.b	#0,ballmode(a1)
?end:
	rts
?leftchk:
	cmp.w	xposi(a1),d1
	bls.b	?end
	move.b	#0,-1(a2)
?leftchk2:
	move.w	yposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	bcs.b	?end
	cmp.w	d3,d4
	bcc.b	?end
*left
	btst.b	#af_lrrev,actflg(a0)
	beq.b	?jump5
	move.b	#1,ballmode(a1)
	bra.b	ballchange
?jump5:
	move.b	#0,ballmode(a1)
	rts

ballchange:
	btst.b	#cd_ball,cddat(a1)
	beq.b	?ballchange
	rts
?ballchange:
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)		;05
	move.b	#2,mstno(a1)
	addq.w	#19-14,yposi(a1)
	move.w	#$be,d0			*$a1,d0
	jsr	soundset
*	tst.w	mspeed(a1)
*	bne.b	?ballchangeend
*	move.w	#$200,mspeed(a1)
*?ballchangeend:
	rts

rollcmove2:
	tst.w	editmode
	bne.b	?end
	move.w	yposi(a0),d1
	lea	rollcflag(a0),a2
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	tst.b	(a2)+
	bne.b	?upchk
?downchk:
	cmp.w	yposi(a1),d1
	bhi.b	?end
	move.b	#1,-1(a2)
?downchk2:
	move.w	xposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	xposi(a1),d4
	cmp.w	d2,d4
	bcs.b	?end
	cmp.w	d3,d4
	bcc.b	?end
*down
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump3
	move.b	#1,ballmode(a1)
	bra.w	ballchange
?jump3:
	move.b	#0,ballmode(a1)
?end:
	rts
?upchk:
	cmp.w	yposi(a1),d1
	bls.b	?end
	move.b	#0,-1(a2)
?upchk2:
	move.w	xposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	xposi(a1),d4
	cmp.w	d2,d4
	bcs.b	?end
	cmp.w	d3,d4
	bcc.b	?end
*up
	btst.b	#af_lrrev,actflg(a0)
	beq.b	?jump5
	move.b	#1,ballmode(a1)
	bra.w	ballchange
?jump5:
	move.b	#0,ballmode(a1)
	rts

;------------------------------------------------------------------------------

	ifnz	0
;------------------------------------------------------------------------------
;	roll colition
rollc:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	rollc_move_tbl(pc,d0.w),d1
	jmp	rollc_move_tbl(pc,d1.w)
rollc_move_tbl:
	dc.w	rollcinit-rollc_move_tbl
	dc.w	rollcmove-rollc_move_tbl
rollcinittbl:
	*	 40*40  80*40 100*40
	dc.b	$c0+06,$80+20,$80+21
;;;	even
rollcinit:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.b	rollcinittbl(pc,d0.w),colino(a0)

	move.l	#rollcpat,patbase(a0)
	move.w	#$8680,sproffset(a0)
	move.b	#af_scra+$80,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#7,sprpri(a0)
	move.b	userflag(a0),patno(a0)
rollcmove:
	move.b	colicnt(a0),d0
	beq.w	?end
	lea	playerwk,a1
	bclr.b	#0,colicnt(a0)
	beq.b	?jump00
	bsr.b	?sub
?jump00:
	lea	playerwk2,a1
	bclr.b	#1,colicnt(a0)
	beq.b	?jump01
	bsr.b	?sub
?jump01:
	clr.b	colicnt(a0)
	bra.w	?end
?sub:
	btst.b	#cd_ball,cddat(a1)
	beq.b	?ballchange
	rts
?ballchange:
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)		;05
	move.b	#2,mstno(a1)
	addq.w	#19-14,yposi(a1)
	move.w	#$be,d0			*$a1,d0
	jsr	soundset
	tst.w	mspeed(a1)
	bne.b	?ballchangeend
	move.w	#$200,mspeed(a1)
?ballchangeend:
	rts
?end:
	tst.w	dualmode		; dual mode check
	bne.b	?jump0
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
?jump0:
	tst.w	editmode
	beq.b	?jump
	jsr	actionsub	;@@@	bsr.w	actionsub
?jump:
	rts

rollcpat:
*	dc.w	rollcsp0-rollcpat
*	dc.w	rollcsp0-rollcpat
*	dc.w	rollcsp0-rollcpat
*rollcsp0:
*	dc.b	$00,$00

	dc.w	rollcsp0-rollcpat
	dc.w	rollcsp1-rollcpat
	dc.w	rollcsp2-rollcpat
rollcsp0:
	dc.b	00,$04
	spno	$f0,$05,$0038,$f0
	spno	$f0,$05,$0038,$00
	spno	$00,$05,$0038,$f0
	spno	$00,$05,$0038,$00
rollcsp1:
	dc.b	00,$04
	spno	$e0,$05,$0038,$c0
	spno	$e0,$05,$0038,$30
	spno	$10,$05,$0038,$c0
	spno	$10,$05,$0038,$30
rollcsp2:
	dc.b	00,$04
	spno	$e0,$05,$0038,$80
	spno	$e0,$05,$0038,$70
	spno	$10,$05,$0038,$80
	spno	$10,$05,$0038,$70

	endif
;------------------------------------------------------------------------------
*colisize	equ	$32
clselflag	equ	$34
;------------------------------------------------------------------------------
;	clselect colition
clselect:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	clselect_move_tbl(pc,d0.w),d1
	jsr	clselect_move_tbl(pc,d1.w)
*	tst.w	debugflag
*	beq.w	frameoutchkn
*	jmp	frameoutchk
	jmp	frameoutchkn
clselect_move_tbl:
	dc.w	clselectinit-clselect_move_tbl
	dc.w	clselectmove-clselect_move_tbl
clselectinittbl:
	dc.w	$20,$40,$80,$100
clselectinit:
	addq.b	#word,r_no0(a0)
	move.l	#colichgpat,patbase(a0)
	move.w	#$06bc,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#5,sprpri(a0)
	move.b	userflag(a0),d0
	andi.w	#$03,d0
	move.b	d0,patno(a0)
	add.w	d0,d0
	move.w	clselectinittbl(pc,d0.w),colisize(a0)

	move.w	xposi(a0),d1
	lea	playerwk,a1
	cmp.w	xposi(a1),d1
	bcc.b	?jump3
	move.b	#1,clselflag(a0)
?jump3:
	lea	playerwk2,a1
	cmp.w	xposi(a1),d1
	bcc.b	?jump4
	move.b	#1,clselflag+1(a0)
?jump4:
clselectmove:
	tst.w	editmode
	bne.b	?end
	move.w	xposi(a0),d1
	lea	clselflag(a0),a2
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	tst.b	(a2)+
	bne.b	?leftchk
?rightchk:
	cmp.w	xposi(a1),d1
	bhi.b	?end
	move.b	#1,-1(a2)
?rightchk2:
	move.w	yposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	bcs.b	?end
	cmp.w	d3,d4
	bcc.b	?end
*right
	btst.b	#af_lrrev,actflg(a0)
	bne.b	?jump3
	move.b	#1,clselectflag
	rts
?jump3:
	move.b	#0,clselectflag
?end:
	rts
?leftchk:
	cmp.w	xposi(a1),d1
	bls.b	?end
	move.b	#0,-1(a2)
?leftchk2:
	move.w	yposi(a0),d2
	move.w	d2,d3
	move.w	colisize(a0),d4
	sub.w	d4,d2
	add.w	d4,d3
	move.w	yposi(a1),d4
	cmp.w	d2,d4
	bcs.b	?end
	cmp.w	d3,d4
	bcc.b	?end
*left
	btst.b	#af_lrrev,actflg(a0)
	beq.b	?jump5
	move.b	#1,clselectflag
	rts
?jump5:
	move.b	#0,clselectflag
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------


	ifnz	0
;------------------------------------------------------------------------------
boutimer	equ	$30
tsukamuflag	equ	$32
playerflag	equ	$2a		;1: playerflag

bou:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bou_move_tbl(pc,d0.w),d1
	jmp	bou_move_tbl(pc,d1.w)
bou_move_tbl:
	dc.w	bouinit-bou_move_tbl
	dc.w	boumove-bou_move_tbl
	dc.w	boumove2-bou_move_tbl
bouinit:
	addq.b	#word,r_no0(a0)
	move.l	#boupat,patbase(a0)
	move.w	#$43de,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	#33+$c0,colino(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	mulu	#60,d0
	move.w	d0,boutimer(a0)
boumove:
	tst.b	tsukamuflag(a0)
*	tst.b	playerwk+playerflag
	beq.b	?jump4
	tst.w	boutimer(a0)
	beq.b	?jump0
	subq.w	#1,boutimer(a0)
	bne.b	?jump0
	move.b	#1,patno(a0)
	bra.b	?jump3
?jump0:
	lea	playerwk,a1
	move.w	yposi(a0),d0
	subi.w	#$18,d0
	btst.b	#0,swdata1+0
	beq.b	?jump1
	subq.w	#1,yposi(a1)
	cmp.w	yposi(a1),d0
	bcs.b	?jump1
	move.w	d0,yposi(a1)
?jump1:
	addi.w	#$24,d0
	btst.b	#1,swdata1+0
	beq.b	?jump2
	addq.w	#1,yposi(a1)
	cmp.w	yposi(a1),d0
	bcc.b	?jump2
	move.w	d0,yposi(a1)
?jump2:
	move.b	swdata+1,d0
	andi.w	#$70,d0
	beq.b	?end
?jump3:
	clr.b	colino(a0)
	addq.b	#word,r_no0(a0)
	clr.b	playerwk+playerflag
	clr.b	waterstop
	clr.b	tsukamuflag(a0)
	bra.b	?end
?jump4:
	tst.b	colicnt(a0)
	beq.b	?end
	lea	playerwk,a1
	move.w	xposi(a0),d0
	addi.w	#$14,d0
	cmp.w	xposi(a1),d0
	bcc.b	?end
	clr.b	colicnt(a0)
	cmpi.b	#word*2,r_no0(a1)
	bcc.b	?end
	clr.w	xspeed(a1)
	clr.w	yspeed(a1)
	move.w	xposi(a0),d0
	addi.w	#$14,d0
	move.w	d0,xposi(a1)
	bclr.b	#cd_right,cddat(a1)
	move.b	#17,mstno(a1)
	move.b	#1,playerwk+playerflag
	move.b	#1,waterstop
	move.b	#1,tsukamuflag(a0)
?end:
boumove2:
	bra.w	frameoutchk

;------------------------------------------------------------------------------
boupat:
	dc.w	bousp0-boupat
	dc.w	bousp1-boupat

bousp0:
; BOU1             Ｈサイズ 008 Ｖサイズ 032
	dc.b	00,$02

	spno	$e0,$03,$0000,$fc
	spno	$00,$03,$1000,$fc

bousp1:
; BOU2             Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$04

	spno	$e0,$01,$0000,$fc
	spno	$f0,$05,$0004,$fc
	spno	$00,$05,$1004,$fc
	spno	$10,$01,$1000,$fc
;;;	even

;------------------------------------------------------------------------------
bentimer	equ	$30
bentimer_m	equ	$32
ben:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ben_move_tbl(pc,d0.w),d1
	jmp	ben_move_tbl(pc,d1.w)
ben_move_tbl:
	dc.w	beninit-ben_move_tbl
	dc.w	benmove-ben_move_tbl
beninit:
	addq.b	#word,r_no0(a0)
	move.l	#benpat,patbase(a0)
	move.w	#$4328,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$50/2,sprhsize(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	mulu	#60,d0
	move.w	d0,bentimer_m(a0)
benmove:
	subq.w	#1,bentimer(a0)
	bpl.b	?jump2
	move.w	bentimer_m(a0),bentimer(a0)
	bchg.b	#0,mstno(a0)
	tst.b	actflg(a0)
	bpl.b	?jump2
	move.w	#$bb,d0
	jsr	soundset
?jump2:
	lea	benchg,a1
	bsr.w	patchg
	clr.b	waterstop
	tst.b	patno(a0)
	bne.b	?jump3
	move.w	playerwk+xposi,d0
	cmp.w	xposi(a0),d0
	bcc.b	?jump3
	move.b	#1,waterstop
	move.w	#($10+22)/2,d1
	move.w	#$40/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
?jump3:
	bra.w	frameoutchk
;------------------------------------------------------------------------------
benchg:
	dc.w	benchg0-benchg,benchg1-benchg
benchg0:
	dc.b	04-1	;timer
	dc.b	00,01,02,-2,01
benchg1:
	dc.b	04-1	;timer
	dc.b	02,01,00,-2,01
;;;	even
;------------------------------------------------------------------------------
benpat:
	dc.w	bensp0-benpat
	dc.w	bensp1-benpat
	dc.w	bensp2-benpat

bensp0:
; BEN1             Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$02

	spno	$e0,$07,$0000,$f8
	spno	$00,$07,$1000,$f8

bensp1:
; BEN2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$02

	spno	$da,$0f,$0008,$f8+3
	spno	$06,$0f,$1008,$f8+3

bensp2:
; BEN3             Ｈサイズ 032 Ｖサイズ 016
	dc.b	00,$02

	spno	$d8,$0d,$0018,$00
	spno	$18,$0d,$1018,$00
;;;	even
;------------------------------------------------------------------------------
	endif

frameout_:			;@@@
	jmp	frameout	;@@@
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
