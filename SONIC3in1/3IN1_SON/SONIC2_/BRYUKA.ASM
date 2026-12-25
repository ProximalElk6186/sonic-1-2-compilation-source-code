;	addsym
	nolist
	include	"equ.lib"
	include "macro.lib"
	list

	section	code

	xdef	bryuka,bryukapat,stone,stonepat,bfutapat
	xref	frameout,speedset2,soundset,speedset,frameoutchk,dualmodesub
	xref	actionsub,atariridesub,actwkchk,actionsub2,breakgosub,scoreup

*	globals	on

speed_m		equ	$30
mstno_stk	equ	$32
mstno_stk2	equ	$33
yspeed_stk	equ	$34
yspeed_stk2	equ	$36
emyscorecnt_stk	equ	$38
;------------------------------------------------------------------------------
bryuka:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bryuka_move_tbl(pc,d0.w),d1
	jmp	bryuka_move_tbl(pc,d1.w)
bryuka_move_tbl:
	dc.w	bryukainit-bryuka_move_tbl
	dc.w	bryukamove-bryuka_move_tbl
	dc.w	bryukamove2-bryuka_move_tbl
bryukainittbl:
	dc.b	$48/2,0
	dc.b	$40/2,2
	dc.b	$30/2,4
	dc.b	$20/2,6
	dc.b	$10/2,8
bryukainit:
	addq.b	#word,r_no0(a0)
	move.l	#bryukapat,patbase(a0)
	move.w	#$c000,sproffset(a0)
	jsr	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$1e,d0
	lea	bryukainittbl(pc,d0.w),a2
	move.b	(a2)+,sprvsize(a0)
	move.b	(a2)+,patno(a0)
	move.b	#$40/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
bryukamove:
	move.w	emyscorecnt,emyscorecnt_stk(a0)
	move.b	playerwk+mstno,mstno_stk(a0)
	move.b	playerwk2+mstno,mstno_stk2(a0)
*	move.w	playerwk+yspeed,yspeed_stk(a0)
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	jsr	atariridesub
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	bne.s	.jump
.end:
	jmp	frameoutchk
.jump:
	cmpi.b	#$18,d0
	bne.s	.jump1
;1p&2p
	cmpi.b	#2,mstno_stk(a0)
	bne.s	.jump00
	tst.b	userflag(a0)
	bmi.s	.jump0
	cmpi.b	#rideonflagb,playerwk+rideonwk
	beq.s	.jump0
.jump00:
	move.b	#rideonflag,playerwk+rideonwk
	move.b	#hitcolflag,playerwk+hitcolwk

	cmpi.b	#2,mstno_stk2(a0)
	bne.s	.jump01
	tst.b	userflag(a0)
	bmi.s	.jump0
	cmpi.b	#rideonflagb,playerwk2+rideonwk
	beq.s	.jump0
.jump01:
	move.b	#rideonflag,playerwk2+rideonwk
	move.b	#hitcolflag,playerwk2+hitcolwk
	bra.s	.end
.jump0:
	lea	playerwk,a1
	move.b	mstno_stk(a0),d0
	bsr.s	.sub2
	lea	playerwk2,a1
	move.b	mstno_stk2(a0),d0
	bsr.s	.sub2
	bra.w	.jump3
.jump1:
	move.b	d0,d1
	andi.b	#$08,d1
	beq.s	.jump2
;1p
	cmpi.b	#2,mstno_stk(a0)
	bne.s	.jump10
	tst.b	userflag(a0)
	bmi.s	.jump11
	cmpi.b	#rideonflagb,playerwk+rideonwk
	beq.s	.jump11
.jump10:
	move.b	#rideonflag,playerwk+rideonwk
	move.b	#hitcolflag,playerwk+hitcolwk
	bra.w	.end
.jump11:
	lea	playerwk,a1
	bsr.s	.sub
	bra.s	.jump3
.sub2:
	cmpi.b	#2,d0
	bne.s	.sub1
.sub:
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
*	move.w	yspeed_stk(a0),playerwk+yspeed
*	move.w	#-$300,yspeed(a1)
.sub1:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	rts
.jump2:
	andi.b	#$10,d0
	beq.w	.end
;2p
	cmpi.b	#2,mstno_stk2(a0)
	bne.s	.jump20
	tst.b	userflag(a0)
	bmi.s	.jump21
	cmpi.b	#rideonflagb,playerwk2+rideonwk
	beq.s	.jump21
.jump20:
	move.b	#rideonflag,playerwk2+rideonwk
	move.b	#hitcolflag,playerwk2+hitcolwk
	bra.w	.end
.jump21:
	lea	playerwk2,a1
	bsr.s	.sub
.jump3:
	move.w	emyscorecnt_stk(a0),emyscorecnt
	andi.b	#$e7,cddat(a0)
	lea	bryukaspdtbl,a4
	moveq	#0,d0
	move.b	patno(a0),d0
	addq.b	#1,patno(a0)
	move.l	d0,d1
	add.w	d0,d0
	add.w	d0,d0
	lea	(a4,d0.w),a4
	neg.w	d1
	addi.w	#10-1,d1
*	moveq	#10-1,d1
*	move.w	#$25,d3
	move.w	#$18,d2
	jsr	breakgosub
	bsr.w	tensuusetsub
bryukamove2:
	jsr	speedset2
	addi.w	#$0018,yspeed(a0)
	tst.b	actflg(a0)
	bpl.w	frameout_
	jmp	actionsub
bryukaspdtbl:
	dc.w	-$200/2,-$200*4,$0200/2,-$200*4
	dc.w	-$1c0/2,-$1c0*4,$01c0/2,-$1c0*4
	dc.w	-$180/2,-$180*4,$0180/2,-$180*4
	dc.w	-$140/2,-$140*4,$0140/2,-$140*4
	dc.w	-$100/2,-$100*4,$0100/2,-$100*4

;------------------------------------------------------------------------------
spdtbladr	equ	$3c
;------------------------------------------------------------------------------
stone:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	stone_move_tbl(pc,d0.w),d1
	jmp	stone_move_tbl(pc,d1.w)
stone_move_tbl:
	dc.w	stoneinit-stone_move_tbl
	dc.w	stonemove-stone_move_tbl
	dc.w	stonemove2-stone_move_tbl
stoneinit:
	addq.b	#word,r_no0(a0)
	move.l	#stonepat,patbase(a0)
	move.w	#$43b2,sproffset(a0)
	move.b	#$30/2,sprhsize(a0)
	move.l	#stonespdtbl,spdtbladr(a0)

	cmpi.b	#$0d,stageno
	bne.s	.jump
	move.l	#bfutapat,patbase(a0)
	move.w	#$6430,sproffset(a0)
	move.b	#$20/2,sprhsize(a0)
	move.l	#bfutaspdtbl,spdtbladr(a0)
.jump:
	jsr	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
stonemove:
	move.w	emyscorecnt,emyscorecnt_stk(a0)
	move.b	playerwk+mstno,mstno_stk(a0)
	move.b	playerwk2+mstno,mstno_stk2(a0)
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	jsr	atariridesub
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	bne.s	.jump
.end:
	jmp	frameoutchk
.jump:
	cmpi.b	#$18,d0
	bne.s	.jump1
;1p&2p
	cmpi.b	#2,mstno_stk(a0)
	beq.s	.jump0
	cmpi.b	#2,mstno_stk2(a0)
	bne.s	.end
.jump0:
	lea	playerwk,a1
	move.b	mstno_stk(a0),d0
	bsr.s	.sub2
	lea	playerwk2,a1
	move.b	mstno_stk2(a0),d0
	bsr.s	.sub2
	bra.w	.jump3
.jump1:
	move.b	d0,d1
	andi.b	#$08,d1
	beq.s	.jump2
;1p
	cmpi.b	#2,mstno_stk(a0)
	bne.s	.end
	lea	playerwk,a1
	bsr.s	.sub
	bra.s	.jump3
.sub2:
	cmpi.b	#2,d0
	bne.s	.sub1
.sub:
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
*	move.w	yspeed_stk(a0),playerwk+yspeed
	move.w	#-$300,yspeed(a1)
.sub1:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	rts
.jump2:
	andi.b	#$10,d0
	beq.w	.end
;2p
	cmpi.b	#2,mstno_stk2(a0)
	bne.w	.end
	lea	playerwk2,a1
	bsr.s	.sub
.jump3:
	move.w	emyscorecnt_stk(a0),emyscorecnt
	andi.b	#$e7,cddat(a0)
*	lea	stonespdtbl,a4
	move.l	spdtbladr(a0),a4
*	addq.b	#1,patno(a0)
*	moveq	#6-1,d1
*	move.w	#$18,d2
	jsr	breakgosub
	bsr.w	tensuusetsub
stonemove2:
	jsr	speedset2
	addi.w	#$0018,yspeed(a0)
	tst.b	actflg(a0)
	bpl.w	frameout_
	jmp	actionsub
frameout_:
	jmp	frameout

stonespdtbl:
	dc.w	-$200,-$200,$0000,-$280,$0200,-$200
	dc.w	-$1c0,-$1c0,$0000,-$200,$01c0,-$1c0
bfutaspdtbl:
	dc.w	-$100,-$200,$0100,-$200
	dc.w	-$0c0,-$1c0,$00c0,-$1c0

;------------------------------------------------------------------------------
tensuusetsub:
	jsr	actwkchk
	bne.s	.worknai		;z=0:ok	z=1:no
	move.b	#tensuu_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	emyscorecnt,d2
	addq.w	#2,emyscorecnt
	cmpi.w	#6,d2
	bcs.s	.jump5
	moveq	#6,d2
.jump5:
	moveq	#0,d0
	move.w	bryscoretbl(pc,d2.w),d0
	cmpi.w	#16*2,emyscorecnt
	bcs.s	.jump6
	move.w	#10000/10,d0
	moveq	#10,d2
.jump6:
	jsr	scoreup
	lsr.w	#1,d2
	move.b	d2,patno(a1)
.worknai:
	rts
bryscoretbl:
	dc.w	100/10,200/10,500/10,1000/10
;------------------------------------------------------------------------------
bryukapat:
	dc.w	bryukasp00-bryukapat
	dc.w	bryukasp01-bryukapat
	dc.w	bryukasp02-bryukapat
	dc.w	bryukasp03-bryukapat
	dc.w	bryukasp04-bryukapat
	dc.w	bryukasp05-bryukapat
	dc.w	bryukasp06-bryukapat
	dc.w	bryukasp07-bryukapat
	dc.w	bryukasp08-bryukapat
	dc.w	bryukasp09-bryukapat
bryukasp00:
; FUTA             Hsize 032 Vsize 080
	dc.b	$00,$09

	spno	$d8,$0d,$0012,$f0
	spno	$e8,$05,$004a,$f0
	spno	$e8,$05,$004a,$00
	spno	$f8,$05,$004e,$f0
	spno	$f8,$05,$004e,$00
	spno	$08,$05,$0052,$f0
	spno	$08,$05,$0052,$00
	spno	$18,$05,$0052,$f0
	spno	$18,$05,$0052,$00

bryukasp01:
; FUTA             Hsize 032 Vsize 080
	dc.b	$00,$0a

	spno	$d8,$05,$0012,$f0
	spno	$d8,$05,$0016,$00
	spno	$e8,$05,$004a,$f0
	spno	$e8,$05,$004a,$00
	spno	$f8,$05,$004e,$f0
	spno	$f8,$05,$004e,$00
	spno	$08,$05,$0052,$f0
	spno	$08,$05,$0052,$00
	spno	$18,$05,$0052,$f0
	spno	$18,$05,$0052,$00

bryukasp02:
bryukasp03:
; FUTA             Hsize 032 Vsize 080
	dc.b	$00,$08

	spno	$e0,$05,$004a,$f0
	spno	$e0,$05,$004a,$00
	spno	$f0,$05,$004e,$f0
	spno	$f0,$05,$004e,$00
	spno	$00,$05,$0052,$f0
	spno	$00,$05,$0052,$00
	spno	$10,$05,$0052,$f0
	spno	$10,$05,$0052,$00

bryukasp04:
bryukasp05:
; FUTA             Hsize 032 Vsize 080
	dc.b	$00,$06

	spno	$e8,$05,$004e,$f0
	spno	$e8,$05,$004e,$00
	spno	$f8,$05,$0052,$f0
	spno	$f8,$05,$0052,$00
	spno	$08,$05,$0052,$f0
	spno	$08,$05,$0052,$00

bryukasp06:
bryukasp07:
; FUTA             Hsize 032 Vsize 080
	dc.b	$00,$04

	spno	$f0,$05,$0052,$f0
	spno	$f0,$05,$0052,$00
	spno	$00,$05,$0052,$f0
	spno	$00,$05,$0052,$00

bryukasp08:
bryukasp09:
; FUTA             Hsize 032 Vsize 080
	dc.b	$00,$02

	spno	$f8,$05,$0052,$f0
	spno	$f8,$05,$0052,$00

;------------------------------------------------------------------------------
stonepat:
	dc.w	stonesp00-stonepat
stonesp00:
; STONE            Hsize 048 Vsize 032
	dc.b	$00,$06

	spno	$f0,$05,$0000,$e8
	spno	$f0,$05,$0004,$f8
	spno	$f0,$05,$0008,$08
	spno	$00,$05,$000c,$e8
	spno	$00,$05,$0010,$f8
	spno	$00,$05,$0010,$08

bfutapat:
	dc.w	bfutasp00-bfutapat
bfutasp00:
; B-FUTA           Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f0
	spno	$f0,$05,$0800,$00
	spno	$00,$05,$0000,$f0
	spno	$00,$05,$0800,$00

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
