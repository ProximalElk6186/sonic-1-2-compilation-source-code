	list	off
	include	equ.lib
	include macro.lib
	list	on

	.public	kazari,kazaripat
	.extern	actionsub,frameout,speedset2,patchg
	.extern	soundset,actwkchk,frameoutchk
	.extern	emycol_d,emycol_r,emycol_l,emycol_u,scronchk

yposi_m		equ	$30
kazaritimer	equ	$32

*	globals	on
;------------------------------------------------------------------------------
kazari:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	kazari_move_tbl(pc,d0.w),d1
	jsr	kazari_move_tbl(pc,d1.w)
	bra.w	frameoutchk
kazari_move_tbl:
	dc.w	kazariinit-kazari_move_tbl
	dc.w	kazarimove-kazari_move_tbl
	dc.w	kazaritama-kazari_move_tbl
	dc.w	kazaritama2-kazari_move_tbl
kazaritbl:
	dc.b	1*30,2*30,3*30,4*30,5*30,6*30,7*30,8*30
kazariinit:
	addq.b	#word,r_no0(a0)
	move.l	#kazaripat,patbase(a0)
	move.w	#$42e9,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)

	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	move.b	kazaritbl(pc,d0.w),pattimm(a0)
	move.b	pattimm(a0),pattim(a0)
	andi.b	#$0f,userflag(a0)
kazarimove:
	subq.b	#1,pattim(a0)
	bne.b	?end
	move.b	pattimm(a0),pattim(a0)
	bsr.w	scronchk
	bne.b	?end			;z=0:ok	z=1:no
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#kazari_act,actno(a1)
	addq.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	cddat(a0),cddat(a1)
?worknai:
?end:
	rts
kazaritama:
	addq.b	#word,r_no0(a0)
	move.b	#8,sprvs(a0)
	move.b	#8,sprhs(a0)
	move.l	#kazaripat,patbase(a0)
	move.w	#$02e9,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$80+24,colino(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#2,patno(a0)
	addi.w	#$08,yposi(a0)
	move.w	#$200,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump
	neg.w	xspeed(a0)
?jump:
	move.w	#$ae,d0
	jsr	soundset
kazaritama2:
	move.b	gametimer+1,d0
	andi.b	#7,d0
	bne.b	?jump
	bchg.b	#0,patno(a0)
?jump:
	bsr.w	speedset2
	btst.b	#cd_right,cddat(a0)
	bne.b	kazari_right
kazari_left:
	moveq	#-8,d3
	bsr.w	emycol_l
	tst.w	d1
	bmi.w	frameout
	rts
kazari_right:
	moveq	#8,d3
	bsr.w	emycol_r
	tst.w	d1
	bmi.w	frameout
	rts

;------------------------------------------------------------------------------
kazaripat:
	dc.w	kazarisp0-kazaripat
	dc.w	kazarisp0-kazaripat
	dc.w	kazarisp1-kazaripat
	dc.w	kazarisp2-kazaripat
kazarisp0	equ	$
; KAZARI           Ｈサイズ 032 Ｖサイズ 032
	dc.b	$03

	dc.b	$f0,$04,$00,$00,$00
	dc.b	$f8,$0d,$00,$02,$f0
	dc.b	$08,$08,$00,$0a,$f8

kazarisp1	equ	$
; 22TAMA1          Ｈサイズ 016 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$04,$00,$0d,$f8

kazarisp2	equ	$
; 22TAMA2          Ｈサイズ 016 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$04,$00,$0f,$f8

;------------------------------------------------------------------------------
