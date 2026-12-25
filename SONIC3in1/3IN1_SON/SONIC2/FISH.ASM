;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	fish,fish2,fishpat,fish2pat
	xref	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	xref	actwkchk,emycol_d,soundset,frameoutchk,dualmodesub

yposi_m		equ	$30

*	globals	on
;------------------------------------------------------------------------------
fish:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fish_move_tbl(pc,d0.w),d1
	jsr	fish_move_tbl(pc,d1.w)
	bra.w	frameoutchk
fish_move_tbl:
	dc.w	fishinit-fish_move_tbl
	dc.w	fishmove-fish_move_tbl
fishinit:
	addq.b	#word,r_no0(a0)
	move.l	#fishpat,patbase(a0)
	move.w	#$0470,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#9,colino(a0)
	move.b	#$20/2,sprhsize(a0)
	move.w	#-$700,yspeed(a0)
	move.w	yposi(a0),yposi_m(a0)
fishmove:
	lea	fishchg,a1
	bsr.w	patchg
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump
	move.w	d0,yposi(a0)
	move.w	#-$700,yspeed(a0)
?jump:
	move.b	#1,mstno(a0)
	subi.w	#$0c0,d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump2
	move.b	#0,mstno(a0)
	tst.w	yspeed(a0)
	bmi.b	?jump2
	move.b	#2,mstno(a0)
?jump2:
	rts

;------------------------------------------------------------------------------
fishchg:
	dc.w	fishchg0-fishchg,fishchg1-fishchg,fishchg2-fishchg
fishchg0:
	dc.b	08-1	;timer
	dc.b	00,01,-1
fishchg1:
	dc.b	04-1	;timer
	dc.b	00,01,-1
fishchg2:
	dc.b	08-1	;timer
	dc.b	00,-1
;;;	even
;------------------------------------------------------------------------------
fishpat:
	dc.w	fishsp0-fishpat
	dc.w	fishsp1-fishpat
fishsp0:
; F01              Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$01

	spno	$f0,$0f,$0000,$f0

fishsp1:
; F02              Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$01

	spno	$f0,$0f,$0010,$f0
;;;	even
;------------------------------------------------------------------------------
movecounter	equ	$30
movecounter_m	equ	$32

fish2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fish2_move_tbl(pc,d0.w),d1
	jmp	fish2_move_tbl(pc,d1.w)
fish2_move_tbl:
	dc.w	fish2init-fish2_move_tbl
	dc.w	fish2move-fish2_move_tbl
fish2init:
	addq.b	#word,r_no0(a0)
	move.l	#fish2pat,patbase(a0)
	move.w	#$2486,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#10,colino(a0)
	move.b	#4,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#6,d0
	subq.w	#1,d0
	move.w	d0,movecounter(a0)
	move.w	d0,movecounter_m(a0)

	move.w	#-$040,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	xspeed(a0)
?jump:
fish2move:
	subq.w	#1,movecounter(a0)
	bpl.b	?jump
	move.w	movecounter_m(a0),movecounter(a0)
	neg.w	xspeed(a0)
	bchg.b	#cd_right,cddat(a0)
	move.b	#1,mstno+1(a0)
?jump:
	lea	fish2chg,a1
	bsr.w	patchg
	bsr.w	speedset2
	bra.w	frameoutchk

;------------------------------------------------------------------------------
fish2chg:
	dc.w	fish2chg0-fish2chg
fish2chg0:
	dc.b	08-1	;timer
	dc.b	00,01,02,03,-1
;;;	even
;------------------------------------------------------------------------------
fish2pat:
	dc.w	fish2sp0-fish2pat
	dc.w	fish2sp1-fish2pat
	dc.w	fish2sp2-fish2pat
	dc.w	fish2sp3-fish2pat
fish2sp0:
; F01              Ｈサイズ 032 Ｖサイズ 024
	dc.b	00,$02

	spno	$f4,$0e,$0000,$f0
	spno	$f5,$05,$0018,$10

fish2sp1:
; F02              Ｈサイズ 032 Ｖサイズ 024
	dc.b	00,$02

	spno	$f4,$0e,$000c,$f0
	spno	$f5,$05,$001c,$10

fish2sp2:
; F01              Ｈサイズ 032 Ｖサイズ 024
	dc.b	00,$02

	spno	$f4,$0e,$0000,$f0
	spno	$f5,$05,$1018,$10

fish2sp3:
; F02              Ｈサイズ 032 Ｖサイズ 024
	dc.b	00,$02

	spno	$f4,$0e,$000c,$f0
	spno	$f5,$05,$101c,$10

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
