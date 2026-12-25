	list off
	include	equ.lib
	include macro.lib
	list on

	.public	ring,flyring,ringpat,bigring,ebigring,bigringpat,ringgetsub
	.extern	actionsub,frameout,patchg,actwkchk,soundset
	.extern	speedset2,emycol_d,sinset,divdevset

yposi_m		equ	$30
xposi_m		equ	$32
ringflag	equ	$34
patno_m		equ	$35
ringtimer	equ	$36
ringtimer2	equ	$38
actwkadr	equ	$3c

*	globals	on
;------------------------------------------------------------------------------
ring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ring_move_tbl(pc,d0.w),d1
	jmp	ring_move_tbl(pc,d1.w)
ring_move_tbl:
	dc.w	ringinit-ring_move_tbl
	dc.w	ringmove-ring_move_tbl
	dc.w	ringget-ring_move_tbl
	dc.w	ringdie-ring_move_tbl
	dc.w	ringerase-ring_move_tbl
ringtbl:
	;	xadd,yadd
	dc.b	$10,$00		;0:
	dc.b	$18,$00		;1:
	dc.b	$20,$00		;2:
	dc.b	$00,$10		;3:
	dc.b	$00,$18		;4:
	dc.b	$00,$20		;5:
	dc.b	$10,$10		;6:
	dc.b	$18,$18		;7:
	dc.b	$20,$20		;8:
	dc.b	-$10,$10	;9:
	dc.b	-$18,$18	;a:
	dc.b	-$20,$20	;b:
	dc.b	$10,$08		;c:
	dc.b	$18,$10		;d:
	dc.b	-$10,$08	;e:
	dc.b	-$18,$10	;f:

ringinit:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	lea	2(a2,d0.w),a2
	move.b	(a2),d4
	move.b	userflag(a0),d1
	move.b	d1,d0
	andi.w	#7,d1
	cmpi.w	#7,d1
	bne.b	?jump0
	moveq	#6,d1
?jump0:
	swap	d1
	move.w	#0,d1			;ring flag counter set
	lsr.b	#4,d0
	add.w	d0,d0
	move.b	ringtbl(pc,d0.w),d5
	ext.w	d5
	move.b	ringtbl+1(pc,d0.w),d6
	ext.w	d6
	movea.l	a0,a1
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	lsr.b	#1,d4
	bcs.b	?jump2
	bclr.b	#7,(a2)
	bra.b	?jump
?loop:
	swap	d1
	lsr.b	#1,d4
	bcs.b	?jump2
	bclr.b	#7,(a2)
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	#ring_act,actno(a1)
	addq.b	#word,r_no0(a1)
	move.w	d2,xposi(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	d3,yposi(a1)
	move.l	#ringpat,patbase(a1)
	move.w	#$27b2,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#2,sprpri(a1)
	move.b	#$47,colino(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	cdsts(a0),cdsts(a1)
	move.b	d1,ringflag(a1)
?jump2:
	addq.w	#1,d1
	add.w	d5,d2
	add.w	d6,d3
	swap	d1
	dbra	d1,?loop
?worknai:
	btst.b	#0,(a2)
	bne.w	frameout
ringmove:
*	move.b	systemtimer+3,d0
*	move.b	d0,d1
*	andi.b	#7,d0
*	bne.w	?jump
*	lsr.b	#3,d1
*	andi.b	#3,d1
*	move.b	d1,patno(a0)
*?jump:
	move.b	sys_patno2,patno(a0)
	bsr.w	actionsub
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	ringerase
	rts
ringget:
	addq.b	#word,r_no0(a0)
	move.b	#$00,colino(a0)
	move.b	#1,sprpri(a0)
	bsr.w	ringgetsub
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	move.b	ringflag(a0),d1
	bset.b	d1,2(a2,d0.w)
ringdie:
	lea	ringchg,a1
	bsr.w	patchg
	bra.w	actionsub
ringerase:
	bra.w	frameout
ringgetsub:
	addq.w	#1,plring
	ori.b	#1,plring_f
	move.w	#$b5,d0
*	cmpi.w	#50,plring
*	bcs.b	?jump
*	bset.b	#0,plring_f2
*	beq.b	?1up
	cmpi.w	#100,plring
	bcs.b	?jump
	bset.b	#1,plring_f2
	beq.b	?1up
	cmpi.w	#200,plring
	bcs.b	?jump
	bset.b	#2,plring_f2
	bne.b	?jump
?1up:
	addq.b	#1,pl_suu
	addq.b	#1,pl_suu_f
	move.w	#$88,d0
?jump:
	jmp	soundset

;------------------------------------------------------------------------------
flyring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	flyring_move_tbl(pc,d0.w),d1
	jmp	flyring_move_tbl(pc,d1.w)
flyring_move_tbl:
	dc.w	flyringinit-flyring_move_tbl
	dc.w	flyringmove-flyring_move_tbl
	dc.w	flyringget-flyring_move_tbl
	dc.w	flyringdie-flyring_move_tbl
	dc.w	flyringerase-flyring_move_tbl
flyringinit:
	movea.l	a0,a1
	moveq	#0,d5
	move.w	plring,d5
	moveq	#32,d0			*48,d0
	cmp.w	d0,d5
	bcs.b	?jump0
	move.w	d0,d5
?jump0:
	subq.w	#1,d5
	move.w	#$0288,d4
	bra.b	?jump
?loop:
	bsr.w	actwkchk
	bne.w	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	#flyring_act,actno(a1)
	addq.b	#word,r_no0(a1)
	move.b	#08,sprvs(a1)
	move.b	#08,sprhs(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	#ringpat,patbase(a1)
	move.w	#$27b2,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$47,colino(a1)
	move.b	#$10/2,sprhsize(a1)
*	move.w	#$800,ringtimer2(a1)
	move.b	#$ff,sys_pattim4
	tst.w	d4
	bmi.b	?jump2
	move.w	d4,d0
	bsr.w	sinset
*d0=31($0~$100) d1=fb($100~$0)
*d0=$ffcf($0~$100) d1=$ff05($100~$0)
	move.w	d4,d2
	lsr.w	#8,d2
	asl.w	d2,d0
	asl.w	d2,d1
	move.w	d0,d2
	move.w	d1,d3
	addi.b	#$10,d4
	bcc.b	?jump2
	subi.w	#$80,d4
	bcc.b	?jump2
	move.w	#$0288,d4
?jump2:
	move.w	d2,xspeed(a1)
	move.w	d3,yspeed(a1)
	neg.w	d2
	neg.w	d4
	dbra	d5,?loop
?worknai:
	move.w	#0,plring
	move.b	#$80,plring_f
	move.b	#0,plring_f2
	move.w	#$c6,d0
	jsr	soundset
flyringmove:
	move.b	sys_patno4,patno(a0)
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	bmi.b	?jump
	move.b	systemtimer+3,d0
	add.b	d7,d0
	andi.b	#3,d0
	bne.b	?jump
	jsr	emycol_d
	tst.w	d1
	bpl.b	?jump
	add.w	d1,yposi(a0)
	move.w	yspeed(a0),d0
	asr.w	#2,d0
	sub.w	d0,yspeed(a0)
	neg.w	yspeed(a0)
?jump:
*	move.w	ringtimer(a0),d0
*	add.w	ringtimer2(a0),d0
*	move.w	d0,ringtimer(a0)
*	rol.w	#4,d0
*	andi.b	#3,d0
*	move.b	d0,patno(a0)
*	subi.w	#$008,ringtimer2(a0)
	tst.b	sys_pattim4
	beq.b	flyringerase
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	bcs.b	flyringerase
	bra.w	actionsub
flyringget:
	addq.b	#word,r_no0(a0)
	move.b	#$00,colino(a0)
	move.b	#1,sprpri(a0)
	bsr.w	ringgetsub
flyringdie:
	lea	ringchg,a1
	bsr.w	patchg
	bra.w	actionsub
flyringerase:
	bra.w	frameout

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
bigring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bigring_move_tbl(pc,d0.w),d1
	jmp	bigring_move_tbl(pc,d1.w)
bigring_move_tbl:
	dc.w	bigringinit-bigring_move_tbl
	dc.w	bigringmove-bigring_move_tbl
	dc.w	bigringget-bigring_move_tbl
	dc.w	bigringdie-bigring_move_tbl
bigringinit:
	move.l	#bigringpat,patbase(a0)
	move.w	#$2400,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$80/2,sprhsize(a0)
	tst.b	actflg(a0)
	bpl.b	?jump2
	cmpi.b	#6,chaoscnt
	beq.w	bigringdie
;	cmpi.w	#50,plring	;Origin
	cmpi.w	#$7fff,plring	;Never set Big Ring !!!	1991/06/11
	bcc.b	?jump
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.b	#2,sprpri(a0)
	move.b	#$52,colino(a0)
	move.w	#$c40,bigringcnt
?jump2:
bigringmove:
	move.b	sys_patno2,patno(a0)
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
bigringget:
	subq.b	#word,r_no0(a0)
	move.b	#$00,colino(a0)
*	move.b	#1,sprpri(a0)
	bsr.w	actwkchk
	bne.w	?worknai		;z=0:ok	z=1:no
	move.b	#ebigring_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	a0,actwkadr(a1)
	move.w	playerwk+xposi,d0
	cmp.w	xposi(a0),d0
	bcs.b	?jump
	bset.b	#af_lrrev,actflg(a1)
?jump:
?worknai:
	move.w	#$c3,d0
	jsr	soundset
	bra.b	bigringmove
bigringdie:
	bra.w	frameout

;------------------------------------------------------------------------------
ebigring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ebigring_move_tbl(pc,d0.w),d1
	jmp	ebigring_move_tbl(pc,d1.w)
ebigring_move_tbl:
	dc.w	ebigringinit-ebigring_move_tbl
	dc.w	ebigringmove-ebigring_move_tbl
	dc.w	ebigringdie-ebigring_move_tbl
ebigringinit:
	addq.b	#word,r_no0(a0)
	move.l	#ebigringpat,patbase(a0)
	move.w	#$2462,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#0,sprpri(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#-1,patno(a0)
ebigringmove:
	bsr.b	?sub
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
?sub:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#2-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#8,patno(a0)
	bcc.b	?jump
	cmpi.b	#3,patno(a0)
	bne.b	?end
	movea.l	actwkadr(a0),a1
	move.b	#word*3,r_no0(a1)
	move.b	#28,playerwk+mstno
	move.b	#1,specflag
	clr.b	plpower_m
	clr.b	plpower_b
?end:
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.w	#0,playerwk+actno
*	move.w	#120-1,ringtimer(a0)
	addq.l	#4,sp
	rts
ebigringdie:
	bra.w	frameout

	comment				@
	subq.w	#1,ringtimer(a0)
	bpl.b	?end
	bsr.w	actwkchk
	bne.w	?worknai		;z=0:ok	z=1:no
	move.b	#bigring_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
?worknai:
	bra.w	frameout
?end:
	rts
					@
;------------------------------------------------------------------------------
ringchg:
	dc.w	ringchg0-ringchg
ringchg0:
	dc.b	06-1	;timer
	dc.b	04,05,06,07,-4

ringpat:
	dc.w	ringsp0-ringpat
	dc.w	ringsp1-ringpat
	dc.w	ringsp2-ringpat
	dc.w	ringsp3-ringpat
	dc.w	ringsp4-ringpat
	dc.w	ringsp5-ringpat
	dc.w	ringsp6-ringpat
	dc.w	ringsp7-ringpat
ringsp0	equ	$
; 1                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

ringsp1	equ	$
; 2                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$04,$f8

ringsp2	equ	$
; 3                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$01,$00,$08,$fc

ringsp3	equ	$
; 2                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$08,$04,$f8

ringsp4	equ	$
; 1                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$0a,$f8

ringsp5	equ	$
; 2                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$18,$0a,$f8

ringsp6	equ	$
; 3                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$08,$0a,$f8

ringsp7	equ	$
; 4                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$10,$0a,$f8

;------------------------------------------------------------------------------
bigringpat:
	dc.w	bigringsp0-bigringpat
	dc.w	bigringsp1-bigringpat
	dc.w	bigringsp2-bigringpat
	dc.w	bigringsp3-bigringpat
bigringsp0	equ	$
; BR01             Ｈサイズ 064 Ｖサイズ 064
	dc.b	$0a

	dc.b	$e0,$08,$00,$00,$e8
	dc.b	$e0,$08,$00,$03,$00
	dc.b	$e8,$0c,$00,$06,$e0
	dc.b	$e8,$0c,$00,$0a,$00
	dc.b	$f0,$07,$00,$0e,$e0
	dc.b	$f0,$07,$00,$16,$10
	dc.b	$10,$0c,$00,$1e,$e0
	dc.b	$10,$0c,$00,$22,$00
	dc.b	$18,$08,$00,$26,$e8
	dc.b	$18,$08,$00,$29,$00

bigringsp1	equ	$
; BR02             Ｈサイズ 048 Ｖサイズ 064
	dc.b	$08

	dc.b	$e0,$0c,$00,$2c,$f0
	dc.b	$e8,$08,$00,$30,$e8
	dc.b	$e8,$09,$00,$33,$00
	dc.b	$f0,$07,$00,$39,$e8
	dc.b	$f8,$05,$00,$41,$08
	dc.b	$08,$09,$00,$45,$00
	dc.b	$10,$08,$00,$4b,$e8
	dc.b	$18,$0c,$00,$4e,$f0

bigringsp2	equ	$
; BR03             Ｈサイズ 024 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$07,$00,$52,$f4
	dc.b	$e0,$03,$08,$52,$04
	dc.b	$00,$07,$00,$5a,$f4
	dc.b	$00,$03,$08,$5a,$04

bigringsp3	equ	$
; BR02             Ｈサイズ 048 Ｖサイズ 064
	dc.b	$08

	dc.b	$e0,$0c,$08,$2c,$f0
	dc.b	$e8,$08,$08,$30,$00
	dc.b	$e8,$09,$08,$33,$e8
	dc.b	$f0,$07,$08,$39,$08
	dc.b	$f8,$05,$08,$41,$e8
	dc.b	$08,$09,$08,$45,$e8
	dc.b	$10,$08,$08,$4b,$00
	dc.b	$18,$0c,$08,$4e,$f0

;------------------------------------------------------------------------------
ebigringpat:
	dc.w	ebigringsp0-ebigringpat
	dc.w	ebigringsp1-ebigringpat
	dc.w	ebigringsp2-ebigringpat
	dc.w	ebigringsp3-ebigringpat
	dc.w	ebigringsp4-ebigringpat
	dc.w	ebigringsp5-ebigringpat
	dc.w	ebigringsp6-ebigringpat
	dc.w	ebigringsp7-ebigringpat
ebigringsp0	equ	$
; SP1              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$02

	dc.b	$e0,$0f,$00,$00,$00
	dc.b	$00,$0f,$10,$00,$00

ebigringsp1	equ	$
; SP2              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$0f,$00,$10,$f0
	dc.b	$e0,$07,$00,$20,$10
	dc.b	$00,$0f,$10,$10,$f0
	dc.b	$00,$07,$10,$20,$10

ebigringsp2	equ	$
; SP3              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$0f,$00,$28,$e8
	dc.b	$e0,$0b,$00,$38,$08
	dc.b	$00,$0f,$10,$28,$e8
	dc.b	$00,$0b,$10,$38,$08

ebigringsp3	equ	$
; SP4              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$0f,$08,$34,$e0
	dc.b	$e0,$0f,$00,$34,$00
	dc.b	$00,$0f,$18,$34,$e0
	dc.b	$00,$0f,$10,$34,$00

ebigringsp4	equ	$
; SP5              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$0b,$08,$38,$e0
	dc.b	$e0,$0f,$08,$28,$f8
	dc.b	$00,$0b,$18,$38,$e0
	dc.b	$00,$0f,$18,$28,$f8

ebigringsp5	equ	$
; SP6              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$07,$08,$20,$e0
	dc.b	$e0,$0f,$08,$10,$f0
	dc.b	$00,$07,$18,$20,$e0
	dc.b	$00,$0f,$18,$10,$f0

ebigringsp6	equ	$
; SP7              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$02

	dc.b	$e0,$0f,$08,$00,$e0
	dc.b	$00,$0f,$18,$00,$e0

ebigringsp7	equ	$
; SP8              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$04

	dc.b	$e0,$0f,$00,$44,$e0
	dc.b	$e0,$0f,$08,$44,$00
	dc.b	$00,$0f,$10,$44,$e0
	dc.b	$00,$0f,$18,$44,$00

;------------------------------------------------------------------------------
