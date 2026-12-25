	list off
	include	equ.lib
	include macro.lib
	list on

	.public	bryuka,bryukapat
	.extern	frameout,speedset2,soundset,speedset,frameoutchk
	.extern	actionsub,atariridesub,actwkchk,actionsub2,breakgosub,scoreup

*	globals	on

speed_m		equ	$30
mstno_stk	equ	$32
emyscorecnt_stk	equ	$34
;------------------------------------------------------------------------------
bryuka:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bryuka_move_tbl(pc,d0.w),d1
	jsr	bryuka_move_tbl(pc,d1.w)
	bra.w	frameoutchk
bryuka_move_tbl:
	dc.w	bryukainit-bryuka_move_tbl
	dc.w	bryukamove-bryuka_move_tbl
	dc.w	bryukamove2-bryuka_move_tbl
bryukainit:
	addq.b	#word,r_no0(a0)
	move.l	#bryukapat,patbase(a0)
	move.w	#$42b8,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),patno(a0)
bryukamove:
	move.w	emyscorecnt,emyscorecnt_stk(a0)
	move.b	playerwk+mstno,mstno_stk(a0)
	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	btst.b	#cd_rideon,cddat(a0)
	bne.b	?jump
?end:
	rts
?jump:
	cmpi.b	#2,mstno_stk(a0)
	bne.b	?end
	move.w	emyscorecnt_stk(a0),emyscorecnt
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)		;05
	move.b	#2,mstno(a1)
	move.w	#-$300,yspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	bclr.b	#cd_rideon,cddat(a0)
	clr.b	r_no1(a0)
	move.b	#1,patno(a0)
	lea	bryukaspdtbl,a4
	moveq	#04-1,d1
	move.w	#$0038,d2
	bsr.w	breakgosub
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#tensuu_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	emyscorecnt,d2
	addq.w	#2,emyscorecnt
	cmpi.w	#6,d2
	bcs.b	?jump5
	moveq	#6,d2
?jump5:
	moveq	#0,d0
	move.w	bryscoretbl(pc,d2.w),d0
	cmpi.w	#16*2,emyscorecnt
	bcs.b	?jump6
	move.w	#10000/10,d0
	moveq	#10,d2
?jump6:
	jsr	scoreup
	lsr.w	#1,d2
	move.b	d2,patno(a1)
?worknai:
bryukamove2:
	bsr.w	speedset2
	addi.w	#$0038,yspeed(a0)
	bsr.w	actionsub
	tst.b	actflg(a0)
	bpl.w	frameout
	rts
bryukaspdtbl:
	dc.w	-$200,-$200,-$100,-$100
	dc.w	$0200,-$200,$0100,-$100
bryscoretbl:
	dc.w	100/10,200/10,500/10,1000/10

;------------------------------------------------------------------------------
bryukapat:
	dc.w	bryukasp0-bryukapat
	dc.w	bryukasp1-bryukapat

bryukasp0	equ	$
; BLOCK1           Ｈサイズ 032 Ｖサイズ 016
	dc.b	$02

	dc.b	$f0,$0d,$00,$00,$f0
	dc.b	$00,$0d,$00,$00,$f0

bryukasp1	equ	$
; BLOCK1           Ｈサイズ 032 Ｖサイズ 016
	dc.b	$04

	dc.b	$f0,$05,$80,$00,$f0
	dc.b	$00,$05,$80,$00,$f0
	dc.b	$f0,$05,$80,$00,$00
	dc.b	$00,$05,$80,$00,$00

;------------------------------------------------------------------------------
