;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	toge,togepat,togedamegesub
	xref	frameoutchkx,speedset2,playdieset,playdamageset,soundset
	xref	actionsub,actwkchk2,atariridesub,dualmodesub

xposi_m		equ	$30
yposi_m		equ	$32
ylength		equ	$34
toge_flag	equ	$36
toge_timer	equ	$38

plpower		equ	$2b		;1: player power
nocolitimer	equ	$30

plpower_bb	equ	0		; player power baria
plpower_mb	equ	1		; player power muteki
plpower_sb	equ	2		; player power speedup
plpower_ab	equ	3		; player power akuarangu
;------------------------------------------------------------------------------
toge:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	toge_move_tbl(pc,d0.w),d1
	jmp	toge_move_tbl(pc,d1.w)
toge_move_tbl:
	dc.w	togeinit-toge_move_tbl
	dc.w	togemove-toge_move_tbl
	dc.w	togemove2-toge_move_tbl
	dc.w	togemove3-toge_move_tbl
togetbl:
	dc.b	$20/2,$20/2	;00: toge tate 32
	dc.b	$40/2,$20/2	;01: toge tate 64
	dc.b	$60/2,$20/2	;02: toge tate 96
	dc.b	$80/2,$20/2	;03: toge tate 128
	dc.b	$20/2,$20/2	;04: toge yoko 32
	dc.b	$20/2,$40/2	;05: toge yoko 64
	dc.b	$20/2,$60/2	;06: toge yoko 96
	dc.b	$20/2,$80/2	;07: toge yoko 128
togeinit:
	addq.b	#word,r_no0(a0)
	move.l	#togepat,patbase(a0)
	move.w	#$2434,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),d0
	andi.b	#$0f,userflag(a0)
	andi.w	#$f0,d0
	lea	togetbl,a1
	lsr.w	#3,d0
	adda.w	d0,a1
	move.b	(a1)+,sprhsize(a0)
	move.b	(a1)+,sprvsize(a0)
	lsr.w	#1,d0
	move.b	d0,patno(a0)
	cmpi.b	#4,d0
	bcs.s	.jump
	addq.b	#word,r_no0(a0)
	move.w	#$242c,sproffset(a0)
.jump:
	btst.b	#cd_up,cddat(a0)
	beq.s	.jump2
	move.b	#word*3,r_no0(a0)
.jump2:
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	bra.w	dualmodesub
togemove:
;v toge
	bsr.w	togekind
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	move.b	cddat(a0),d6
	andi.b	#$18,d6
	beq.s	.jump2
	move.b	d6,d0
	andi.b	#$08,d0
	beq.s	.jump
	lea	playerwk,a1
	bsr.w	togedamegesub
.jump:
	andi.b	#$10,d6
	beq.s	.jump2
	lea	playerwk2,a1
	bsr.w	togedamegesub
.jump2:
	move.w	xposi_m(a0),d0
	bra.w	frameoutchkx

togemove2:
;h toge
	move.w	xposi(a0),-(sp)
	bsr.w	togekind
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	(sp)+,d4
	bsr.w	atariridesub
	swap	d6
	andi.w	#$03,d6
	beq.s	.jump2
	move.b	d6,d0
	andi.b	#$01,d0
	beq.s	.jump
	lea	playerwk,a1
	bsr.w	togedamegesub
	bclr.b	#cd_push,cddat(a0)
.jump:
	andi.b	#$02,d6
	beq.s	.jump2
	lea	playerwk2,a1
	bsr.w	togedamegesub
	bclr.b	#cd_push2,cddat(a0)
.jump2:
	move.w	xposi_m(a0),d0
	bra.w	frameoutchkx

togemove3:
;v toge reverse
	bsr.w	togekind
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	bsr.w	atariridesub
	swap	d6
	andi.w	#$0c,d6
	beq.s	.jump2
	move.b	d6,d0
	andi.b	#$04,d0
	beq.s	.jump
	lea	playerwk,a1
	bsr.w	togedamegesub
.jump:
	andi.b	#$08,d6
	beq.s	.jump2
	lea	playerwk2,a1
	bsr.w	togedamegesub
.jump2:
	move.w	xposi_m(a0),d0
	bra.w	frameoutchkx

togedamegesub:
	btst.b	#plpower_mb,plpower(a1)	*player power muteki
	bne.s	.jump2
	tst.w	nocolitimer(a1)
	bne.s	.jump2
	cmpi.b	#word*2,r_no0(a1)
	bcc.s	.jump2
	move.l	yposi(a1),d3
	move.w	yspeed(a1),d0
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,d3
	move.l	d3,yposi(a1)
	movea.l	a0,a2
	movea.l	a1,a0
	jsr	playdamageset
	movea.l	a2,a0
.jump2:
.end:
	rts

togekind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	togekindtbl(pc,d0.w),d1
	jmp	togekindtbl(pc,d1.w)
togekindtbl:
	dc.w	toge_no-togekindtbl		;0
	dc.w	toge_ymove-togekindtbl		;1
	dc.w	toge_xmove-togekindtbl		;2
toge_no:
	rts
toge_ymove:
	bsr.w	toge_sub
	moveq	#0,d0
	move.b	ylength(a0),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts
toge_xmove:
	bsr.w	toge_sub
	moveq	#0,d0
	move.b	ylength(a0),d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	rts
toge_sub:
	tst.w	toge_timer(a0)
	beq.s	.jump
	subq.w	#1,toge_timer(a0)
	bne.s	.end
	tst.b	actflg(a0)
	bpl.s	.end
	move.w	#$b6,d0
	jsr	soundset
	bra.s	.end
.jump:
	tst.w	toge_flag(a0)
	beq.s	.jump2
	subi.w	#$800,ylength(a0)
	bcc.s	.end
	move.w	#$000,ylength(a0)
	move.w	#0,toge_flag(a0)
	move.w	#1*60,toge_timer(a0)
	bra.s	.end
.jump2:
	addi.w	#$800,ylength(a0)
	cmpi.w	#$2000,ylength(a0)
	bcs.s	.end
	move.w	#$2000,ylength(a0)
	move.w	#1,toge_flag(a0)
	move.w	#1*60,toge_timer(a0)
.end:
	rts

;------------------------------------------------------------------------------
togepat:
	dc.w	togesp00-togepat
	dc.w	togesp01-togepat
	dc.w	togesp02-togepat
	dc.w	togesp03-togepat
	dc.w	togesp04-togepat
	dc.w	togesp05-togepat
	dc.w	togesp06-togepat
	dc.w	togesp07-togepat
togesp00:
; HARI             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0000,$00

togesp01:
; HARI             Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$f0,$07,$0000,$e0
	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0000,$00
	spno	$f0,$07,$0000,$10

togesp02:
; HARI             Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$f0,$07,$0000,$d0
	spno	$f0,$07,$0000,$e0
	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0000,$00
	spno	$f0,$07,$0000,$10
	spno	$f0,$07,$0000,$20

togesp03:
; HARI             Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$f0,$07,$0000,$c0
	spno	$f0,$07,$0000,$d0
	spno	$f0,$07,$0000,$e0
	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0000,$00
	spno	$f0,$07,$0000,$10
	spno	$f0,$07,$0000,$20
	spno	$f0,$07,$0000,$30

togesp04:
; HARI_S           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0d,$0000,$f0
	spno	$00,$0d,$0000,$f0

togesp05:
; HARI_S           Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$e0,$0d,$0000,$f0
	spno	$f0,$0d,$0000,$f0
	spno	$00,$0d,$0000,$f0
	spno	$10,$0d,$0000,$f0

togesp06:
; HARI_S           Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$d0,$0d,$0000,$f0
	spno	$e0,$0d,$0000,$f0
	spno	$f0,$0d,$0000,$f0
	spno	$00,$0d,$0000,$f0
	spno	$10,$0d,$0000,$f0
	spno	$20,$0d,$0000,$f0

togesp07:
; HARI_S           Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$c0,$0d,$0000,$f0
	spno	$d0,$0d,$0000,$f0
	spno	$e0,$0d,$0000,$f0
	spno	$f0,$0d,$0000,$f0
	spno	$00,$0d,$0000,$f0
	spno	$10,$0d,$0000,$f0
	spno	$20,$0d,$0000,$f0
	spno	$30,$0d,$0000,$f0

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
