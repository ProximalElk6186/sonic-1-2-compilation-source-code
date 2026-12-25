	list off
	include	equ.lib
	include macro.lib
	list on

	.public	yukae,yukaepat
	.extern	frameout,frameoutchk,atariridesub
	.extern	actionsub,patchg,soundset
	.extern	rideonchk,ridechk,rideplayset

yukaetimer	equ	$30
yukaetimer_m	equ	$32
yukaeflag	equ	$34
yukaestarttim	equ	$36
yukaeand	equ	$38

*	globals	on
;------------------------------------------------------------------------------
yukae:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yukae_move_tbl(pc,d0.w),d1
	jmp	yukae_move_tbl(pc,d1.w)
yukae_move_tbl:
	dc.w	yukaeinit-yukae_move_tbl
	dc.w	yukaemove-yukae_move_tbl
	dc.w	yukaeride-yukae_move_tbl
	dc.w	yukaeinit2-yukae_move_tbl
yukaeinit:
	addq.b	#word*3,r_no0(a0)
	move.l	#yukaepat,patbase(a0)
	move.w	#$44c3,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	addq.w	#1,d0
*	mulu	#128,d0
	lsl.w	#7,d0
	move.w	d0,d1
	subq.w	#1,d0
	move.w	d0,yukaetimer(a0)
	move.w	d0,yukaetimer_m(a0)
*0   1   2   3   4   5   6   7    8 .... 15
*128 256 384 512 640 768 869 1024   .... 2048
*	move.w	#128-1,yukaetimer(a0)
*	move.w	#128-1,yukaetimer_m(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$f0,d0
	addi.w	#128,d1
	mulu	d1,d0
	lsr.l	#8,d0
	move.w	d0,yukaestarttim(a0)
	subq.w	#1,d1
	move.w	d1,yukaeand(a0)
*00    128
*   64     192
*      128     256
*          192     320(64)
yukaeinit2:
	move.w	gametimer,d0
*	sub.b	userflag(a0),d0
*	andi.w	#$0ff,d0
	sub.w	yukaestarttim(a0),d0
	and.w	yukaeand(a0),d0
	bne.b	?jump0
	subq.b	#word*2,r_no0(a0)
	bra.b	yukaemove
?jump0:
	lea	yukaechg,a1
	jsr	patchg
	bra.w	frameoutchk
yukaemove:
yukaeride:
	subq.w	#1,yukaetimer(a0)
	bpl.b	?jump2
	move.w	#128-1,yukaetimer(a0)
	tst.b	mstno(a0)
	beq.b	?jump1
	move.w	yukaetimer_m(a0),yukaetimer(a0)
?jump1:
	bchg.b	#0,mstno(a0)
?jump2:
	lea	yukaechg,a1
	jsr	patchg
	btst.b	#1,patno(a0)
	bne.b	?jump3
	cmpi.b	#word,r_no0(a0)
	bne.b	?jump5
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	rideonchk
	bra.w	frameoutchk
?jump5:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	jsr	ridechk
	move.w	xposi(a0),d2
	jsr	rideplayset
	bra.w	frameoutchk
?jump3:
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?jump4
	lea	playerwk,a1
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_rideon,cddat(a0)
	move.b	#word,r_no0(a0)
	clr.b	r_no1(a0)
?jump4:
	bra.w	frameoutchk

;------------------------------------------------------------------------------
yukaechg:
	dc.w	yukaechg0-yukaechg,yukaechg1-yukaechg
yukaechg0:
	dc.b	08-1	;timer
	dc.b	00,01,02,03,-2,01
yukaechg1:
	dc.b	08-1	;timer
	dc.b	03,02,01,00,-2,01
;------------------------------------------------------------------------------
yukaepat:
	dc.w	yukaesp0-yukaepat
	dc.w	yukaesp1-yukaepat
	dc.w	yukaesp2-yukaepat
	dc.w	yukaesp3-yukaepat

yukaesp0	equ	$
; YUKA_E1          Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8,$0f,$00,$00,$f0

yukaesp1	equ	$
; YUKA_E2          Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8,$07,$00,$10,$f8

yukaesp2	equ	$
; YUKA_E3          Ｈサイズ 008 Ｖサイズ 032
	dc.b	$01

	dc.b	$f8,$03,$00,$18,$fc

yukaesp3	equ	$
	dc.b	$00

;------------------------------------------------------------------------------
	end

	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
