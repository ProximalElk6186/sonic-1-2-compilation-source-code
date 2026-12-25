;;;	addsym
;;;	nolist
	include	equ.lib
	include	y_equ.lib
	include	macro.lib
;;;	list

	xdef	tuta,tutapat,chainpat
	xref	frameoutchk,speedset2
	xref	actionsub,atariridesub,soundset,dualmodesub

ylength_m	equ	$2e
tsukamaruflag	equ	$30	;4:
swflag		equ	$34
tutaflag	equ	$36
ylength		equ	$38
yaddcounter	equ	$3a
yposi_m		equ	$3c

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
tuta:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tuta_move_tbl(pc,d0.w),d1
	jmp	tuta_move_tbl(pc,d1.w)
tuta_move_tbl:
	dc.w	tutainit-tuta_move_tbl
	dc.w	tutamove-tuta_move_tbl
	dc.w	tutamove2-tuta_move_tbl
tutainit:
	addq.b	#word,r_no0(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	#$100/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
	move.w	yposi(a0),yposi_m(a0)

	cmpi.b	#$06,stageno
	bne.b	?jump2
	addq.b	#word,r_no0(a0)
	move.l	#chainpat,patbase(a0)
	move.w	#chain_vram+4,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.w	#20*8,ylength_m(a0)
	move.b	userflag(a0),d0
	move.b	d0,d1
	andi.b	#$0f,d0
	beq.b	?jump0
	move.w	#12*8,ylength_m(a0)
?jump0:
	move.b	userflag(a0),d0
	move.w	#2,yaddcounter(a0)
	andi.b	#$70,d1
	beq.b	?jump00
	move.w	ylength_m(a0),d0
	move.w	d0,ylength(a0)
	move.b	#1,tutaflag(a0)
	add.w	d0,yposi(a0)
	lsr.w	#4,d0
	addq.w	#1,d0
	move.b	d0,patno(a0)
?jump00:
	bra.w	tutamove2

?jump2:
	move.l	#tutapat,patbase(a0)
	move.w	#$641e,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.w	#22*8,ylength_m(a0)

	move.b	userflag(a0),d0
	bpl.b	?jump
	move.b	#1,swflag(a0)
?jump:
	move.w	#2,yaddcounter(a0)
	andi.b	#$70,d0
	beq.b	?jump3
	move.w	ylength_m(a0),d0
	move.w	d0,ylength(a0)
	move.b	#1,tutaflag(a0)
	add.w	d0,yposi(a0)
	lsr.w	#5,d0
	addq.w	#1,d0
	move.b	d0,patno(a0)
?jump3:
tutamove:
	tst.b	tutaflag(a0)
	beq.b	?jump0
	tst.w	tsukamaruflag(a0)
	bne.b	?upmove
	bra.b	?downmove
?jump0:
	tst.w	tsukamaruflag(a0)
	beq.b	?upmove
*	bra.b	?downmove
?downmove:
	move.w	ylength(a0),d2
	cmp.w	ylength_m(a0),d2
	beq.b	?end
	add.w	yaddcounter(a0),d2
	bra.b	?jump
?upmove:
	move.w	ylength(a0),d2
	beq.b	?end
	sub.w	yaddcounter(a0),d2
?jump:
	move.w	d2,ylength(a0)

	move.w	yposi_m(a0),d0
	add.w	d2,d0
	move.w	d0,yposi(a0)

	move.w	d2,d0
	beq.b	?jump2
	lsr.w	#5,d0
	addq.w	#1,d0
?jump2:
	move.b	d0,patno(a0)
?end:
	lea	tsukamaruflag(a0),a2
	lea	playerwk,a1
	move.w	swdata1+0,d0
	bsr.b	tutasub
	lea	playerwk2,a1
	addq.w	#1,a2
	move.w	swdata2+0,d0
	bsr.b	tutasub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
tutasub:
	tst.b	(a2)
	beq.w	?jump4
	tst.b	actflg(a1)
	bpl.b	?getdown
	cmpi.b	#word*2,r_no0(a1)	*playerwk+r_no0
	bcc.b	?damege
	andi.b	#$70,d0
	beq.w	?jump1
	clr.b	playerflag(a1)
	clr.b	(a2)
	move.b	#18,2(a2)		;wait 0?3 sec
	andi.w	#$0f00,d0
	beq.w	?jump00
	move.b	#60,2(a2)		;wait 1?0 sec
?jump00:
	btst.l	#10,d0			;left lever check
	beq.b	?jump01
	move.w	#-$200,xspeed(a1)
?jump01:
	btst.l	#11,d0			;right lever check
	beq.b	?jump02
	move.w	#$200,xspeed(a1)
?jump02:
	move.w	#-$380,yspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	tst.b	swflag(a0)
	beq.b	?jump0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lea	switchflag,a3
	lea	(a3,d0.w),a3
	bclr.b	#0,(a3)
?jump0:
?end1:
	rts
?getdown:
?damege:
	clr.b	playerflag(a1)
	clr.b	(a2)
	move.b	#60,2(a2)		;wait 1?0 sec
	rts
?jump1:
	move.w	yposi(a0),yposi(a1)
	addi.w	#$94,yposi(a1)
	rts
?jump4:
	tst.b	2(a2)
	beq.b	?jump3
	subq.b	#1,2(a2)
	bne.w	?end
?jump3:
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addi.w	#$10,d0
	cmpi.w	#$20,d0
	bcc.w	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	subi.w	#$88,d1
	cmpi.w	#$18,d1
	bcc.w	?end

	tst.b	playerflag(a1)
	bmi.b	?end
	cmpi.b	#word*2,r_no0(a1)	*playerwk+r_no0
	bcc.b	?end
	tst.w	editmode
	bne.b	?end

	clr.w	xspeed(a1)
	clr.w	yspeed(a1)
	clr.w	mspeed(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$94,yposi(a1)
	move.b	#20,mstno(a1)
	move.b	#1,playerflag(a1)
	move.b	#1,(a2)
	tst.b	swflag(a0)
	beq.b	?end
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lea	switchflag,a3
	bset.b	#0,(a3,d0.w)
	move.w	#$cd,d0
	jsr	soundset
?end:
	rts

;------------------------------------------------------------------------------
tutamove2:
	tst.b	tutaflag(a0)
	beq.b	?jump0
	tst.w	tsukamaruflag(a0)
	bne.b	?upmove
	bra.b	?downmove
?jump0:
	tst.w	tsukamaruflag(a0)
	beq.b	?upmove
*	bra.b	?downmove
?downmove:
	move.w	ylength(a0),d2
	cmp.w	ylength_m(a0),d2
	beq.b	?end
	add.w	yaddcounter(a0),d2
	bra.b	?jump
?upmove:
	move.w	ylength(a0),d2
	beq.b	?end
	sub.w	yaddcounter(a0),d2
?jump:
	move.w	d2,ylength(a0)

	move.w	yposi_m(a0),d0
	add.w	d2,d0
	move.w	d0,yposi(a0)

	move.w	d2,d0
	beq.b	?jump2
	lsr.w	#4,d0
	addq.w	#1,d0
?jump2:
	move.b	d0,patno(a0)
?end:
	lea	tsukamaruflag(a0),a2
	lea	playerwk,a1
	move.w	swdata1+0,d0
	bsr.w	tutasub
	lea	playerwk2,a1
	addq.w	#1,a2
	move.w	swdata2+0,d0
	bsr.w	tutasub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

;------------------------------------------------------------------------------
tutapat:
	dc.w	tutasp00-tutapat
	dc.w	tutasp01-tutapat
	dc.w	tutasp02-tutapat
	dc.w	tutasp03-tutapat
	dc.w	tutasp04-tutapat
	dc.w	tutasp05-tutapat
	dc.w	tutasp06-tutapat
tutasp00:
; TUTA             Hsize 024 Vsize 080
	dc.b	$00,$03

	spno	$30,$03,$0000,$fc
	spno	$50,$03,$0000,$fc
	spno	$70,$09,$0004,$f4

tutasp01:
; TUTA             Hsize 024 Vsize 080
	dc.b	$00,$04

	spno	$10,$03,$0000,$fc
	spno	$30,$03,$0000,$fc
	spno	$50,$03,$0000,$fc
	spno	$70,$09,$0004,$f4

tutasp02:
; TUTA             Hsize 024 Vsize 080
	dc.b	$00,$05

	spno	$f0,$03,$0000,$fc
	spno	$10,$03,$0000,$fc
	spno	$30,$03,$0000,$fc
	spno	$50,$03,$0000,$fc
	spno	$70,$09,$0004,$f4

tutasp03:
; TUTA             Hsize 024 Vsize 080
	dc.b	$00,$06

	spno	$d0,$03,$0000,$fc
	spno	$f0,$03,$0000,$fc
	spno	$10,$03,$0000,$fc
	spno	$30,$03,$0000,$fc
	spno	$50,$03,$0000,$fc
	spno	$70,$09,$0004,$f4

tutasp04:
; TUTA             Hsize 024 Vsize 080
	dc.b	$00,$07

	spno	$b0,$03,$0000,$fc
	spno	$d0,$03,$0000,$fc
	spno	$f0,$03,$0000,$fc
	spno	$10,$03,$0000,$fc
	spno	$30,$03,$0000,$fc
	spno	$50,$03,$0000,$fc
	spno	$70,$09,$0004,$f4

tutasp05:
; TUTA             Hsize 024 Vsize 080
	dc.b	$00,$08

	spno	$90,$03,$0000,$fc
	spno	$b0,$03,$0000,$fc
	spno	$d0,$03,$0000,$fc
	spno	$f0,$03,$0000,$fc
	spno	$10,$03,$0000,$fc
	spno	$30,$03,$0000,$fc
	spno	$50,$03,$0000,$fc
	spno	$70,$09,$0004,$f4

tutasp06:
; TUTA             Hsize 024 Vsize 080
	dc.b	$00,$09

	spno	$80,$01,$0002,$fc
	spno	$90,$03,$0000,$fc
	spno	$b0,$03,$0000,$fc
	spno	$d0,$03,$0000,$fc
	spno	$f0,$03,$0000,$fc
	spno	$10,$03,$0000,$fc
	spno	$30,$03,$0000,$fc
	spno	$50,$03,$0000,$fc
	spno	$70,$09,$0004,$f4

;------------------------------------------------------------------------------
chainpat:
	dc.w	chainsp00-chainpat
	dc.w	chainsp01-chainpat
	dc.w	chainsp02-chainpat
	dc.w	chainsp03-chainpat
	dc.w	chainsp04-chainpat
	dc.w	chainsp05-chainpat
	dc.w	chainsp06-chainpat
	dc.w	chainsp07-chainpat
	dc.w	chainsp08-chainpat
	dc.w	chainsp09-chainpat
	dc.w	chainsp10-chainpat
	dc.w	chainsp11-chainpat
	dc.w	chainsp12-chainpat
chainsp00:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$02

	spno	$60-$10,$01,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp01:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$02

	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp02:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$03

	spno	$40-$10,$01,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp03:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$03

	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp04:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$04

	spno	$20-$10,$01,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4


chainsp05:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$04

	spno	$10-$10,$03,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp06:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$05

	spno	$00-$10,$01,$0000,$fc
	spno	$10-$10,$03,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp07:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$05

	spno	$f0-$10,$03,$0000,$fc
	spno	$10-$10,$03,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp08:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$06

	spno	$e0-$10,$01,$0000,$fc
	spno	$f0-$10,$03,$0000,$fc
	spno	$10-$10,$03,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp09:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$06

	spno	$d0-$10,$03,$0000,$fc
	spno	$f0-$10,$03,$0000,$fc
	spno	$10-$10,$03,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp10:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$07

	spno	$c0-$10,$01,$0000,$fc
	spno	$d0-$10,$03,$0000,$fc
	spno	$f0-$10,$03,$0000,$fc
	spno	$10-$10,$03,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp11:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$07

	spno	$b0-$10,$03,$0000,$fc
	spno	$d0-$10,$03,$0000,$fc
	spno	$f0-$10,$03,$0000,$fc
	spno	$10-$10,$03,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

chainsp12:
; chain             Hsize 024 Vsize 080
	dc.b	$00,$08

	spno	$a0-$10,$01,$0000,$fc
	spno	$b0-$10,$03,$0000,$fc
	spno	$d0-$10,$03,$0000,$fc
	spno	$f0-$10,$03,$0000,$fc
	spno	$10-$10,$03,$0000,$fc
	spno	$30-$10,$03,$0000,$fc
	spno	$50-$10,$03,$0000,$fc
	spno	$70-$10,$0b,$0004,$f4

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end


	tst.w	tsukamaruflag(a0)
	beq.b	?jump2

	move.w	yaddcounter(a0),d0
	bmi.b	?upmove
?downmove:
	add.w	d0,ylength(a0)
	move.w	yposi_m(a0),d0
	add.w	ylength(a0),d0
	move.w	d0,yposi(a0)
	move.w	ylength(a0),d0
	beq.b	?jump
	lsr.w	#5,d0
	addq.w	#1,d0
?jump:
	move.b	d0,patno(a0)
	cmpi.w	#22*8,ylength(a0)
	bne.b	?end
	move.b	#0,tutaflag(a0)
	neg.w	yaddcounter(a0)
	bra.b	?end
?upmove:
	add.w	d0,ylength(a0)
	move.w	yposi_m(a0),d0
	add.w	ylength(a0),d0
	move.w	d0,yposi(a0)
	move.w	ylength(a0),d0
	beq.b	?jump2
	lsr.w	#5,d0
	addq.w	#1,d0
?jump2:
	move.b	d0,patno(a0)
	tst.w	ylength(a0)
	bne.b	?end
	move.b	#0,tutaflag(a0)
	neg.w	yaddcounter(a0)
?end:
