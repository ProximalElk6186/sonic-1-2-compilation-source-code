;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	padjet,padjetpat
	xref	actionsub,frameoutchk,speedset2,soundsetf,patchg
	xref	speedset,actwkchk2,atariridesub,dualmodesub,dualmodesub2

yposi_m		equ	$30	;2:
yspeed_s	equ	$32	;4:
padjettimer	equ	$36	;2:
cddatbak	equ	$38	;1:
actwkadr	equ	$3c	;4:

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
padjet:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	padjet_move_tbl(pc,d0.w),d1
	jmp	padjet_move_tbl(pc,d1.w)
padjet_move_tbl:
	dc.w	padjetinit-padjet_move_tbl
	dc.w	padjetmove-padjet_move_tbl
	dc.w	padjetmove2-padjet_move_tbl
padjetinit:
	addq.b	#word,r_no0(a0)
	move.l	#padjetpat,patbase(a0)
	move.w	#$632c,sproffset(a0)
*	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$30/2,sprhsize(a0)
*	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
*	subi.w	#24*8,yposi(a0)			;test
	addq.b	#word,r_no1(a0)
	move.w	#2*60,padjettimer(a0)
	tst.b	userflag(a0)
	beq.b	?jump
	move.b	#word*2,r_no1(a0)
?jump:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	move.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	subi.w	#$10,yposi(a1)
	move.l	#flamepat,patbase(a1)
	move.w	#$62e2,sproffset(a1)
*	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$20/2,sprhsize(a1)
	move.l	a0,actwkadr(a1)
?worknai:
padjetmove:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	padjetkindtbl(pc,d0.w),d1
	jsr	padjetkindtbl(pc,d1.w)
	move.w	(sp)+,d4

	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#$10/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	jsr	atariridesub	;@@@	bsr.w	atariridesub

	jmp	frameoutchk	;@@@	bra.w	frameoutchk

padjetkindtbl:
	dc.w	padjet_wait-padjetkindtbl	;0
	dc.w	padjet_up-padjetkindtbl		;2
	dc.w	padjet_wait2-padjetkindtbl	;4
	dc.w	padjet_up2-padjetkindtbl	;6
	dc.w	padjet_up3-padjetkindtbl	;8
padjet_wait:
	subq.w	#1,padjettimer(a0)
	bpl.b	?end
	move.w	#2*60,padjettimer(a0)
	move.l	#-$96800,yspeed_s(a0)
	addq.b	#word,r_no1(a0)
	move.w	#$d4,d0			*padjet se
	jsr	soundsetf
?end:
	rts
padjet_up:
	move.l	yposi(a0),d1
	add.l	yspeed_s(a0),d1
	move.l	d1,yposi(a0)
	addi.l	#$003800,yspeed_s(a0)
	swap	d1
	cmp.w	yposi_m(a0),d1
	bcs.b	?end
	move.l	yspeed_s(a0),d0
	cmpi.l	#$10000,d0
	bcc.b	?jump
	subq.b	#word,r_no1(a0)
?jump:
	lsr.l	#2,d0
	neg.l	d0
	move.l	d0,yspeed_s(a0)
	move.w	yposi_m(a0),yposi(a0)
?end:
	rts
padjet_wait2:
	move.w	xposi(a0),d2
	move.w	d2,d3
	subi.w	#$10,d2
	addi.w	#$10,d3
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?end
	cmpi.b	#$18,d0
	beq.b	?jump2
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	bsr.b	?sub
	lea	playerwk2,a1
	addq.b	#1,d6
?sub:
	btst.b	d6,cddat(a0)
	beq.b	?end
	move.w	xposi(a1),d0
	cmp.w	d2,d0
	bcs.b	?jump
	cmp.w	d3,d0
	bcc.b	?jump
	move.b	#$01,playerflag(a1)
	move.w	#$000,mspeed(a1)
	move.w	#$000,xspeed(a1)
	move.w	#$000,yspeed(a1)
	bclr.b	#cd_push,cddat(a1)
	bclr.b	#7,sproffset(a1)
	move.l	#-$96800,yspeed_s(a0)
	addq.b	#word,r_no1(a0)
	move.w	#$d4,d0			*padjet se
	jsr	soundsetf
?jump:
?end:
	rts
?jump2:
	lea	playerwk,a1
	move.w	xposi(a1),d0
	cmp.w	d2,d0
	bcs.b	?jump3
	cmp.w	d3,d0
	bcc.b	?jump3
	lea	playerwk2,a2
	move.w	xposi(a2),d0
	cmp.w	d2,d0
	bcs.b	?jump3
	cmp.w	d3,d0
	bcc.b	?jump3
	move.b	#$01,playerflag(a1)
	move.w	#$000,mspeed(a1)
	move.w	#$000,xspeed(a1)
	move.w	#$000,yspeed(a1)
	bclr.b	#cd_push,cddat(a1)
	bclr.b	#7,sproffset(a1)
	move.b	#$01,playerflag(a2)
	move.w	#$000,mspeed(a2)
	move.w	#$000,xspeed(a2)
	move.w	#$000,yspeed(a2)
	bclr.b	#cd_push,cddat(a2)
	bclr.b	#7,sproffset(a2)
	move.l	#-$96800,yspeed_s(a0)
	addq.b	#word,r_no1(a0)
	move.w	#$d4,d0			*padjet se
	jsr	soundsetf
?jump3:
	rts
padjet_up2:
	move.l	yposi(a0),d1
	add.l	yspeed_s(a0),d1
	move.l	d1,yposi(a0)
	addi.l	#$003800,yspeed_s(a0)
	swap	d1
	move.w	yposi_m(a0),d0
	subi.w	#$7d,d0
	cmp.w	d0,d1
	bne.b	?end
	addq.b	#word,r_no1(a0)

	lea	playerwk,a1
	move.b	cddat(a0),d0
	andi.b	#$08,d0
	bsr.b	?sub
	lea	playerwk2,a1
	move.b	cddat(a0),d0
	andi.b	#$10,d0
?sub:
	beq.b	?end
	move.w	xposi(a0),xposi(a1)
	move.b	#2,mstno(a1)
	move.w	#$800,mspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	move.w	#-$1000,yspeed(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#$00,playerflag(a1)
	move.w	#$cc,d0
	jsr	soundsetf
?end:
	rts
padjet_up3:
	rts

padjetmove2:
	movea.l	actwkadr(a0),a1
	move.w	yposi(a0),d0
	sub.w	yposi(a1),d0
	cmpi.w	#$14,d0
	blt.b	?jump
	move.b	#$80+27,colino(a0)
	lea	padjetchg,a1
	jsr	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?jump:
	move.b	#0,colino(a0)
	move.b	#0,patcnt(a0)
	rts
;------------------------------------------------------------------------------
padjetchg:
	dc.w	padjetchg0-padjetchg
padjetchg0:
	dc.b	03-1	;timer
	dc.b	02,00,02,00,02,00,01,-1
;;;	even
;------------------------------------------------------------------------------
padjetpat:
	dc.w	padjetsp00-padjetpat
padjetsp00:
; PAD              Hsize 048 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$0000,$e8
	spno	$f8,$09,$0800,$00

;------------------------------------------------------------------------------
flamepat:
	dc.w	flamesp00-flamepat
	dc.w	flamesp01-flamepat
	dc.w	flamesp02-flamepat
flamesp00:
; 1                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f8,$06,$0000,$f0
	spno	$f8,$06,$0800,$00

flamesp01:
; 2                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$0006,$f0
	spno	$f0,$07,$0806,$00

flamesp02:
; 3                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$00,$05,$000e,$f0
	spno	$00,$05,$080e,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
