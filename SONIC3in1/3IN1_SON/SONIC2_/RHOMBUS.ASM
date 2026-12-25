;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	rhombus,rhombuspat
	xref	actionsub,frameout,patchg,speedset2,soundset
	xref	emycol_d,emycol_d2,emycol_r,emycol_l
	xref	speedset,actwkchk,atariridesub,dualmodesub,atariridesub_ts

yposi_m		equ	$30
xposi_m		equ	$32
rhombustimer	equ	$34
rhombusflag	equ	$36
rhombuscnt	equ	$38
rhombuswtimer	equ	$3a
rhombusadr	equ	$3c

;------------------------------------------------------------------------------
rhombus:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	rhombus_move_tbl(pc,d0.w),d1
	jmp	rhombus_move_tbl(pc,d1.w)
rhombus_move_tbl:
	dc.w	rhombusinit-rhombus_move_tbl
	dc.w	rhombusmove-rhombus_move_tbl
rhombusinit:
	addq.b	#word,r_no0(a0)
	move.l	#rhombuspat,patbase(a0)
	move.w	#$653f,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$100/2,sprhsize(a0)
	move.b	#$40/2,sprvsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.w	#$000e,d0
	lea	rhombustbl,a1
	move.w	(a1,d0.w),d0
	lea	(a1,d0.w),a1
	move.l	a1,rhombusadr(a0)
	bsr.w	rhombusset
	bset.b	#7,cddat(a0)
	andi.b	#$0f,userflag(a0)
rhombusmove:
	move.w	xposi(a0),-(sp)
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	rhombuskindtbl(pc,d0.w),d1
	jsr	rhombuskindtbl(pc,d1.w)
	move.w	(sp)+,d4
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	lea	rhombusridetbl,a2
	bsr.w	atariridesub_ts
.jump3:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.s	.frameout
	jmp	actionsub
.frameout:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.s	.frameout2
	rts
.frameout2:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.frameout3
	bclr.b	#7,2(a2,d0.w)
.frameout3:
	jmp	frameout
rhombuskindtbl:
	dc.w	rhombus_stop-rhombuskindtbl		;0
	dc.w	rhombus_wt-rhombuskindtbl		;1
	dc.w	rhombus_mv-rhombuskindtbl		;2
rhombus_stop:
	rts
rhombus_wt:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.s	.jump
	addq.b	#1,userflag(a0)
.jump:
	rts
rhombus_mv:
	jsr	speedset2
	subq.w	#1,rhombustimer(a0)
	bne.s	.jump2
	bsr.w	rhombusset
.jump2:
	rts

rhombusset:
	moveq	#0,d0
	move.b	rhombuscnt(a0),d0
	movea.l	rhombusadr(a0),a1
	move.w	(a1)+,d1
	lea	(a1,d0.w),a1
	move.w	(a1)+,xspeed(a0)
	move.w	(a1)+,yspeed(a0)
	move.w	(a1)+,rhombustimer(a0)
	addq.b	#6,rhombuscnt(a0)
	cmp.b	rhombuscnt(a0),d1
	bhi.s	.jump
	move.b	#0,rhombuscnt(a0)
.jump:
	rts
rhombustbl:
	dc.w	rhombustbl0-rhombustbl
	dc.w	rhombustbl1-rhombustbl
	dc.w	rhombustbl2-rhombustbl
	dc.w	rhombustbl3-rhombustbl
	dc.w	rhombustbl4-rhombustbl
rhombustbl0:
	dc.w	2*6
	dc.w	$0100,-$080,$100
	dc.w	-$100,$0080,$100
rhombustbl1:
	dc.w	2*6
	dc.w	$0100,-$080,$180
	dc.w	-$100,$0080,$180
rhombustbl2:
	dc.w	4*6
	dc.w	-$100,$0080,$080
	dc.w	-$100,$0000,$180
	dc.w	$0100,-$080,$080
	dc.w	$0100,$0000,$180
rhombustbl3:
	dc.w	8*6
	dc.w	$0100,-$080,$200
	dc.w	$0100,$0000,$100
	dc.w	-$100,$0080,$100
	dc.w	$0100,$0000,$180
	dc.w	-$100,$0000,$180
	dc.w	$0100,-$080,$100
	dc.w	-$100,$0000,$100
	dc.w	-$100,$0080,$200
rhombustbl4:
	dc.w	4*6
	dc.w	-$100,$0080,$180
	dc.w	$0100,$0000,$200
	dc.w	-$100,$0000,$200
	dc.w	$0100,-$080,$180
;------------------------------------------------------------------------------
rhombusridetbl:
	dc.b	-$1f,$01,-$1e,$02,-$1d,$03,-$1c,$04
	dc.b	-$1b,$05,-$1a,$06,-$19,$07,-$18,$08
	dc.b	-$17,$09,-$16,$0a,-$15,$0b,-$14,$0c
	dc.b	-$13,$0d,-$12,$0e,-$11,$0f,-$10,$10
	dc.b	-$0f,$11,-$0e,$12,-$0d,$13,-$0c,$14
	dc.b	-$0b,$15,-$0a,$16,-$09,$17,-$08,$18
	dc.b	-$07,$19,-$06,$1a,-$05,$1b,-$04,$1c
	dc.b	-$03,$1d,-$02,$1e,-$01,$1f,$000,$20

	dc.b	$001,$21,$002,$22,$003,$23,$004,$24
	dc.b	$005,$25,$006,$26,$007,$27,$008,$28
	dc.b	$009,$29,$00a,$2a,$00b,$2b,$00c,$2c
	dc.b	$00d,$2d,$00e,$2e,$00f,$2f,$010,$30
	dc.b	$011,$31,$012,$32,$013,$33,$014,$34
	dc.b	$015,$35,$016,$36,$017,$37,$018,$38
	dc.b	$019,$39,$01a,$3a,$01b,$3b,$01c,$3c
	dc.b	$01d,$3d,$01e,$3e,$01f,$3f,$020,$40

	dc.b	$020,$40,$020,$3f,$020,$3e,$020,$3d
	dc.b	$020,$3c,$020,$3b,$020,$3a,$020,$39
	dc.b	$020,$38,$020,$37,$020,$36,$020,$35
	dc.b	$020,$34,$020,$33,$020,$32,$020,$31
	dc.b	$020,$30,$020,$2f,$020,$2e,$020,$2d
	dc.b	$020,$2c,$020,$2b,$020,$2a,$020,$29
	dc.b	$020,$28,$020,$27,$020,$26,$020,$25
	dc.b	$020,$24,$020,$23,$020,$22,$020,$21

	dc.b	$020,$20,$020,$1f,$020,$1e,$020,$1d
	dc.b	$020,$1c,$020,$1b,$020,$1a,$020,$19
	dc.b	$020,$18,$020,$17,$020,$16,$020,$15
	dc.b	$020,$14,$020,$13,$020,$12,$020,$11
	dc.b	$020,$10,$020,$0f,$020,$0e,$020,$0d
	dc.b	$020,$0c,$020,$0b,$020,$0a,$020,$09
	dc.b	$020,$08,$020,$07,$020,$06,$020,$05
	dc.b	$020,$04,$020,$03,$020,$02,$020,$01

;------------------------------------------------------------------------------
rhombuspat:
	dc.w	rhombussp00-rhombuspat
rhombussp00:
; RHOMBUS.DS       Hsize 256 Vsize 064
	dc.b	$00,$10

	spno	$10,$0d,$0000,$80
	spno	$00,$0d,$0000,$a0
	spno	$10,$0d,$0008,$a0
	spno	$f0,$0d,$0000,$c0
	spno	$00,$0f,$0010,$c0
	spno	$e0,$0d,$0000,$e0
	spno	$f0,$0d,$0008,$e0
	spno	$00,$0f,$0010,$e0
	spno	$e0,$0f,$0010,$00
	spno	$00,$0d,$0008,$00
	spno	$10,$0d,$1800,$00
	spno	$e0,$0f,$0010,$20
	spno	$00,$0d,$1800,$20
	spno	$e0,$0d,$0008,$40
	spno	$f0,$0d,$1800,$40
	spno	$e0,$0d,$1800,$60

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end

*	tst.w	rhombuswtimer(a0)
*	beq.s	.jump
*	subq.w	#1,rhombuswtimer(a0)
*	bne.s	.jump2
