;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	ytama,ytamapat,firepat
	xref	actionsub,frameout,speedset2,patchg
	xref	soundset,actwkchk2,dualmodesub,frameoutchk
	xref	emycol_d,emycol_d3

yposi_m		equ	$30
ytamatimer	equ	$32
ytamatimer_m	equ	$34
ytamacounter	equ	$36

;------------------------------------------------------------------------------
ytama:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ytama_move_tbl(pc,d0.w),d1
	jmp	ytama_move_tbl(pc,d1.w)
ytama_move_tbl:
	dc.w	ytamainit-ytama_move_tbl
	dc.w	ytamamove-ytama_move_tbl
	dc.w	ytamamove2-ytama_move_tbl
	dc.w	ytamamove3-ytama_move_tbl
	dc.w	ytamafire-ytama_move_tbl
	dc.w	ytamafire2-ytama_move_tbl
	dc.w	ytamafire3-ytama_move_tbl
ytamainit:
	addq.b	#word,r_no0(a0)
	move.b	#8,sprvs(a0)
	move.b	#8,sprhs(a0)
	move.l	#ytamapat,patbase(a0)
	move.w	#$8416,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
*	move.b	#$8b,colino(a0)
	move.w	yposi(a0),yposi_m(a0)

	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#3,d0
	andi.w	#$0780,d0
	neg.w	d0
	move.w	d0,xspeed(a0)
	move.w	d0,yspeed(a0)

	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lsl.w	#4,d0
	move.w	d0,ytamatimer(a0)
	move.w	d0,ytamatimer_m(a0)
ytamamove:
	lea	ytamachg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
ytamamove2:
	cmpi.b	#5,pattim(a0)
	bne.b	?jump

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	bsr.b	?sub
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	bsr.b	?sub
	neg.w	xspeed(a1)
	bset.b	#af_lrrev,actflg(a1)
?worknai:
	move.w	#$ae,d0
	jsr	soundset

	addq.b	#word,r_no0(a0)
?jump:
	lea	ytamachg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?sub:
	move.b	#ytama_act,actno(a1)
	move.b	#word*4,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	xspeed(a0),xspeed(a1)
	move.w	yspeed(a0),yspeed(a1)

	move.b	#8,sprvs(a1)
	move.b	#8,sprhs(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	ori.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#$8b,colino(a1)
	move.w	yposi(a1),yposi_m(a1)
	rts

ytamamove3:
	subq.w	#1,ytamatimer(a0)
	bpl.b	?jump
	move.w	ytamatimer_m(a0),ytamatimer(a0)
	move.b	#word,r_no0(a0)
	move.w	#$0001,mstno(a0)
?jump:
	lea	ytamachg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

ytamafire:
	subq.b	#1,pattim(a0)
	bpl.b	?jump
	move.b	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	andi.b	#1,patno(a0)
?jump:
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
*	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump2
	jmp	frameout	;@@@	bra.w	frameout
?jump2:
	bclr.b	#af_udrev,actflg(a0)
	tst.w	yspeed(a0)
	bmi.b	?jump3
	bset.b	#af_udrev,actflg(a0)
	bsr.w	emycol_d
	tst.w	d1
	bpl.b	?jump3
	add.w	d1,yposi(a0)
	addq.b	#word,r_no0(a0)
	move.b	#2,mstno(a0)
	move.b	#4,patno(a0)
	move.w	#0,yspeed(a0)
	move.l	#firepat,patbase(a0)
	move.w	#$839e,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#0,patno(a0)
	move.w	#10-1,ytamatimer(a0)
	move.b	#4-1,ytamacounter(a0)
?jump3:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

ytamafire2:
	subq.w	#1,ytamatimer(a0)
	bpl.b	?jump2
	move.w	#128-1,ytamatimer(a0)
	subq.b	#1,ytamacounter(a0)
	bmi.b	?jump2
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	moveq	#0,d0
	move.w	#$40/4-1,d1
?loop:
	move.l	(a0,d0.w),(a1,d0.w)
	addq.w	#4,d0
	dbra	d1,?loop
	move.w	#10-1,ytamatimer(a1)
	move.w	#$0200,mstno(a1)
	move.w	#$0e,d0
	tst.w	xspeed(a1)
	bpl.b	?jump
	neg.w	d0
?jump:
	add.w	d0,xposi(a1)
	move.l	a1,-(sp)
	bsr.w	emycol_d3
	movea.l	(sp)+,a1
	add.w	d1,yposi(a1)
?worknai:
?jump2:
	lea	ytamachg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
ytamafire3:
	jmp	frameout	;@@@	bra.w	frameout

;------------------------------------------------------------------------------
ytamachg:
	dc.w	ytamachg0-ytamachg
	dc.w	ytamachg1-ytamachg
	dc.w	ytamachg2-ytamachg
ytamachg0:
	dc.b	12-1	;timer
	dc.b	02,03,-4,04,-3,01
ytamachg1:
	dc.b	128-1	;timer
	dc.b	05,-1
ytamachg2:
	dc.b	06-1	;timer
	dc.b	04,05,02,03,00,01,00,01,02,03,04,05,-4
;;;	even
;------------------------------------------------------------------------------
ytamapat:
	dc.w	ytamasp00-ytamapat
	dc.w	ytamasp01-ytamapat
	dc.w	ytamasp02-ytamapat
	dc.w	ytamasp03-ytamapat
	dc.w	ytamasp04-ytamapat
	dc.w	ytamasp05-ytamapat
ytamasp00:
; 3                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

ytamasp01:
; 4                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

ytamasp02:
; Y1               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f9,$05,$0008,$f8

ytamasp03:
; Y1               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f6,$05,$0008,$f8

ytamasp04:
; Y2               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f6,$05,$000c,$f8

ytamasp05:
	dc.b	$00,$00

;------------------------------------------------------------------------------
firepat:
	dc.w	fire00sp00-firepat
	dc.w	fire00sp01-firepat
	dc.w	fire00sp02-firepat
	dc.w	fire00sp03-firepat
	dc.w	fire00sp04-firepat
	dc.w	fire00sp05-firepat
fire00sp00:
; 1                Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0000,$f8

fire00sp01:
; 1                Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0800,$f8

fire00sp02:
; 3                Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0008,$f8

fire00sp03:
; 3                Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0808,$f8

fire00sp04:
; 5                Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$00,$05,$0010,$f8

fire00sp05:
; 5                Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$00,$05,$0810,$f8


;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
