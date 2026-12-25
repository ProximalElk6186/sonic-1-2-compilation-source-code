;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	tobira,tobirapat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	speedset,actwkchk2,atariridesub,dualmodesub,frameoutchk

xposi_stk	equ	$2e
yposi_m		equ	$30
yposi_mm	equ	$32
xposi_m		equ	$34
tobiratimer	equ	$36
tobiraflag	equ	$38
moveoffset	equ	$3a
moveoffset_m	equ	$3c
switchno	equ	$3e

actwkadr	equ	$3c
;------------------------------------------------------------------------------
tobira:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tobira_move_tbl(pc,d0.w),d1
	jmp	tobira_move_tbl(pc,d1.w)
tobira_move_tbl:
	dc.w	tobirainit-tobira_move_tbl
	dc.w	tobiramove-tobira_move_tbl
	dc.w	tobiramove2-tobira_move_tbl
	dc.w	tobiramove3-tobira_move_tbl
tobirainittbl:
	dc.b	$80/2,$18/2,$80,$01	;0:
	dc.b	$40/2,$18/2,$40,$03	;1:
	dc.b	$20/2,$20/2,$20,$00	;2:
	dc.b	$80/2,$18/2,$80,$07	;3:
*x000xxxx patno
*0xxxx000 move kind
*1xxx0000 switch
tobirainit:
	addq.b	#word,r_no0(a0)
	move.l	#tobirapat,patbase(a0)
	move.w	#$6000,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#2,d0
	andi.w	#$1c,d0
	lea	tobirainittbl(pc,d0.w),a3
	move.b	(a3)+,sprhsize(a0)
	move.b	(a3)+,sprvsize(a0)
	lsr.w	#2,d0
	move.b	d0,patno(a0)

	cmpi.b	#1,d0
	bne.b	?jump
	bset.b	#7,cddat(a0)
?jump:
	cmpi.b	#2,d0
	bne.b	?jump1
	addq.b	#word*2,r_no0(a0)
	move.l	#wheelpat,patbase(a0)
	move.w	#$655f,sproffset(a0)
	bra.w	tobiramove3
?jump1:
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)

	moveq	#0,d0
	move.b	(a3)+,d0
	move.w	d0,moveoffset_m(a0)

	moveq	#0,d0
	move.b	userflag(a0),d0
	bpl.w	?end
	andi.b	#$0f,d0
	move.b	d0,switchno(a0)
	move.b	(a3),userflag(a0)
	cmpi.b	#7,(a3)
	bne.b	?jump3
	move.w	moveoffset_m(a0),moveoffset(a0)
?jump3:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	addq.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$34-$80,xposi(a1)
	addi.w	#$14,yposi(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump2
	subi.w	#$34*2-$80,xposi(a1)
	bset.b	#af_lrrev,actflg(a1)
?jump2:
	move.l	#wheelpat,patbase(a1)
	move.w	#$655f,sproffset(a1)
	ori.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#4,sprpri(a1)
	move.l	a0,actwkadr(a1)
?worknai:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?end
	bclr.b	#7,2(a2,d0.w)
?end:
	andi.b	#15,userflag(a0)
tobiramove:
	move.w	xposi(a0),xposi_stk(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	tobirakindtbl(pc,d0.w),d1
	jsr	tobirakindtbl(pc,d1.w)
	move.w	xposi_stk(a0),d4
*	tst.b	actflg(a0)
*	bpl.b	?jump
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/4,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
*	move.w	xposi(a0),d4		;9/18 Y.Naka
	jsr	atariridesub	;@@@	bsr.w	atariridesub
?jump:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	jmp	frameout
tobirakindtbl:
	dc.w	tobira_stop-tobirakindtbl	;0
	dc.w	tobira_swl-tobirakindtbl	;1
	dc.w	tobira_swr-tobirakindtbl	;2
	dc.w	tobira_lrm-tobirakindtbl	;3
	dc.w	tobira_wt-tobirakindtbl		;4
	dc.w	tobira_rm-tobirakindtbl		;5
	dc.w	tobira_swl2-tobirakindtbl	;6
	dc.w	tobira_swr2-tobirakindtbl	;7
tobira_stop:
	rts
tobira_swl2:
	tst.b	tobiraflag(a0)
	bne.b	?jump2
	subq.w	#1,tobiratimer(a0)
	bne.b	tobira_swlend
	move.b	#1,tobiraflag(a0)
?jump2:
	bra.b	tobira_swls
tobira_swl:
	tst.b	tobiraflag(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.b	tobira_swlend
	move.b	#1,tobiraflag(a0)
?jump2:
tobira_swls:
	move.w	moveoffset_m(a0),d0
	cmp.w	moveoffset(a0),d0
	beq.b	tobira_swl3
	addq.w	#2,moveoffset(a0)
tobira_swlend:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	#$80,d0
?jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	move.w	d1,xposi_stk(a0)
	rts
tobira_swl3:
	addq.b	#1,userflag(a0)
	move.w	#3*60,tobiratimer(a0)
	clr.b	tobiraflag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	tobira_swlend
	bset.b	#0,2(a2,d0.w)
	bra.b	tobira_swlend

tobira_swr2:
	tst.b	tobiraflag(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	switchno(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.b	tobira_swrend
	move.b	#1,tobiraflag(a0)
?jump2:
	bra.b	tobira_swrs
tobira_swr:
	tst.b	tobiraflag(a0)
	bne.b	?jump2
	subq.w	#1,tobiratimer(a0)
	bne.b	tobira_swrend
	move.b	#1,tobiraflag(a0)
?jump2:
tobira_swrs:
	tst.w	moveoffset(a0)
	beq.b	tobira_swr3
	subq.w	#2,moveoffset(a0)
tobira_swrend:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	d0
	add.w	#$80,d0
?jump:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	move.w	d1,xposi_stk(a0)
	rts
tobira_swr3:
	subq.b	#1,userflag(a0)
	move.w	#3*60,tobiratimer(a0)
	clr.b	tobiraflag(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	tobira_swrend
	bclr.b	#0,2(a2,d0.w)
	bra.b	tobira_swrend

tobira_lrm:
	move.w	xposi_m(a0),d4
	move.w	d4,d5
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump0
	subi.w	#$20,d4
	addi.w	#$60,d5
	bra.b	?jump1
?jump0:
	subi.w	#$a0,d4
	subi.w	#$20,d5
?jump1:
	move.w	yposi(a0),d2
	move.w	d2,d3
	subi.w	#$10,d2
	addi.w	#$40,d3

	moveq	#0,d1
	move.w	playerwk+xposi,d0
	cmp.w	d4,d0
	bcs.b	?jump
	cmp.w	d5,d0
	bcc.b	?jump
	move.w	playerwk+yposi,d0
	cmp.w	d2,d0
	bcs.b	?jump
	cmp.w	d3,d0
	bcc.b	?jump
	moveq	#1,d1
?jump:
	move.w	playerwk2+xposi,d0
	cmp.w	d4,d0
	bcs.b	?jump2
	cmp.w	d5,d0
	bcc.b	?jump2
	move.w	playerwk2+yposi,d0
	cmp.w	d2,d0
	bcs.b	?jump2
	cmp.w	d3,d0
	bcc.b	?jump2
	moveq	#1,d1
?jump2:
	tst.b	d1
	beq.b	?rightmove
?leftmove:
	move.w	moveoffset_m(a0),d0
	cmp.w	moveoffset(a0),d0
	beq.b	?end
	addi.w	#16,moveoffset(a0)
	bra.b	?jump3
?rightmove:
	tst.w	moveoffset(a0)
	beq.b	?jump3
	subi.w	#16,moveoffset(a0)
?jump3:
	move.w	moveoffset(a0),d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump4
	neg.w	d0
	add.w	#$40,d0
?jump4:
	move.w	xposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,xposi(a0)
	move.w	d1,xposi_stk(a0)
?end:
	rts

tobira_wt:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	addq.b	#1,userflag(a0)
?jump
	rts
tobira_rm:
	tst.b	tobiraflag(a0)
	bne.b	?jump2
	addq.w	#2,xposi(a0)
	cmpi.b	#$05,stageno
	bne.b	?jump1
	cmpi.w	#$1cc0,xposi(a0)
	beq.b	?jump0
	cmpi.w	#$2940,xposi(a0)
	bne.b	?jump3
?jump0:
	move.b	#0,userflag(a0)
	bra.b	?jump3
?jump1:
	cmpi.w	#$1bc0,xposi(a0)
	bne.b	?jump3
	move.b	#1,tobiraflag(a0)
	bra.b	?jump3
?jump2:
	subq.w	#2,xposi(a0)
	cmpi.w	#$1880,xposi(a0)
	bne.b	?jump3
	move.b	#0,tobiraflag(a0)
?jump3:
	move.w	xposi(a0),xposi_m(a0)
	move.w	xposi(a0),tobiraposiwk
	rts

tobiramove2:
	movea.l	actwkadr(a0),a1
*	tst.b	tobiraflag(a1)
*	beq.b	?jump
	move.w	moveoffset(a1),d0
tobiramove2sub:
	andi.w	#7,d0
	move.b	?tbl(pc,d0.w),patno(a0)
?jump:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?tbl:
	dc.b	00,00,02,02,02,01,01,01
tobiramove3:
	move.w	tobiraposiwk,d0
	bra.b	tobiramove2sub

;------------------------------------------------------------------------------
tobirapat:
	dc.w	tobirasp00-tobirapat
	dc.w	tobirasp01-tobirapat
	dc.w	tobirasp00-tobirapat
	dc.w	tobirasp00-tobirapat
tobirasp00:
; SCRWPLAT.DS      Hsize 128 Vsize 024
	dc.b	$00,$04

	spno	$f4,$0e,$004b,$c0
	spno	$f4,$0e,$004b,$e0
	spno	$f4,$0e,$004b,$00
	spno	$f4,$0e,$004b,$20

tobirasp01:
; CRANK.DS         Hsize 224 Vsize 056
	dc.b	$00,$02

	spno	$f4,$0e,$0039,$e0
	spno	$f4,$0e,$0839,$00

;------------------------------------------------------------------------------
wheelpat:
	dc.w	wheelsp00-wheelpat
	dc.w	wheelsp01-wheelpat
	dc.w	wheelsp02-wheelpat
wheelsp00:
; 1                Hsize 032 Vsize 024
	dc.b	$00,$02

	spno	$f4,$06,$0000,$f0
	spno	$f4,$06,$0800,$00

wheelsp01:
; 2                Hsize 032 Vsize 024
	dc.b	$00,$02

	spno	$f4,$06,$0006,$f0
	spno	$f4,$06,$1806,$00

wheelsp02:
; 3                Hsize 032 Vsize 024
	dc.b	$00,$02

	spno	$f4,$06,$1006,$f0
	spno	$f4,$06,$0806,$00


;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
