;	addsym
	nolist
	include	"equ.lib"
	include "macro.lib"
	list

	section	code

	xdef	bat,batpat
	xref	actionsub,frameout,speedset2,patchg,soundset
	xref	actwkchk,frameout2,frameoutchk,emycol_u,dualmodesub

bat_time	equ	$32		;2:
bat_flag	equ	$34		;1:
plyposi		equ	$36		;2:
bat_actwk	equ	$3c		;4:

*	globals	on
;------------------------------------------------------------------------------
bat:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bat_move_tbl(pc,d0.w),d1
	jmp	bat_move_tbl(pc,d1.w)
bat_move_tbl:
	dc.w	batinit-bat_move_tbl
	dc.w	batmove-bat_move_tbl
batinit:
	addq.b	#word,r_no0(a0)
	move.l	#batpat,patbase(a0)
	move.w	#$84b8,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#12,sprvs(a0)
	move.b	#2,sprpri(a0)
	move.b	#11,colino(a0)
	move.b	#$20/2,sprhsize(a0)
batmove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	batmove_tbl(pc,d0.w),d1
	jsr	batmove_tbl(pc,d1.w)
	lea	batchg,a1
	bsr.w	patchg
	bra.w	frameoutchk
batmove_tbl:
	dc.w	bat_0-batmove_tbl
	dc.w	bat_1-batmove_tbl
	dc.w	bat_2-batmove_tbl
	dc.w	bat_3-batmove_tbl
bat_0:	;wait
	move.w	#$80,d2
	bsr.w	batwaitsub
	bcc.s	.end
	move.w	playerwk+yposi,d0
	move.w	d0,plyposi(a0)
	sub.w	yposi(a0),d0
	bcs.s	.end
	cmpi.w	#$080,d0
	bcc.s	.end
	tst.w	editmode
	bne.s	.end
	move.b	systemtimer+3,d0
	add.b	d7,d0
	andi.b	#$07,d0
	bne.s	.end
	move.b	#1,mstno(a0)
	addq.b	#word,r_no1(a0)
.end:
	rts
bat_1:	;fall down
	bsr.w	speedset2
	addi.w	#$18,yspeed(a0)
	move.w	#$80,d2
	bsr.w	batwaitsub
*	move.w	playerwk+yposi,d0
	move.w	plyposi(a0),d0
	sub.w	yposi(a0),d0
	bcs.s	.frameout
	cmpi.w	#$10,d0
	bcc.s	.end
	move.w	d1,xspeed(a0)
	move.w	#0,yspeed(a0)
	move.b	#2,mstno(a0)
	addq.b	#word,r_no1(a0)
*	move.w	#$c0,d0
*	jsr	soundset
.end:
	rts
.frameout:
	tst.b	actflg(a0)
	bpl.w	frameout
	rts
bat_2:	;move
	move.b	systemtimer+3,d0
	andi.b	#$0f,d0
	bne.s	.jump_sd
	move.w	#$c0,d0
	jsr	soundset
.jump_sd:
	bsr.w	speedset2
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.s	.jump
	neg.w	d0
.jump:
	cmp.w	#$80,d0
	bcs.s	.end
	move.b	systemtimer+3,d0
	add.b	d7,d0
	andi.b	#$07,d0
	bne.s	.end
	addq.b	#word,r_no1(a0)
.end:
	rts
bat_3:	;ret
	bsr.w	speedset2
	subi.w	#$18,yspeed(a0)
	bsr.w	emycol_u
	tst.w	d1
	bpl.s	.jump
	sub.w	d1,yposi(a0)
	andi.w	#$fff8,xposi(a0)
	clr.w	xspeed(a0)
	clr.w	yspeed(a0)
	clr.b	mstno(a0)
	clr.b	r_no1(a0)
.jump:
	rts

batwaitsub:
	move.w	#$100,d1
	bset.b	#cd_right,cddat(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.s	.jump
	neg.w	d0
	neg.w	d1
	bclr.b	#cd_right,cddat(a0)
.jump:
	cmp.w	d2,d0
*c = in  nc = out
	rts
;------------------------------------------------------------------------------
batchg:
	dc.w	batchg0-batchg,batchg1-batchg,batchg2-batchg
batchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
batchg1:
	dc.b	16-1	;timer
	dc.b	01,-1
batchg2:
	dc.b	04-1	;timer
	dc.b	01,02,03,02,-1
	even
;------------------------------------------------------------------------------
batpat:
	dc.w	batsp0-batpat
	dc.w	batsp1-batpat
	dc.w	batsp2-batpat
	dc.w	batsp3-batpat

batsp0:
; BAT00            Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$f4,$06,$0000,$f8

batsp1:
; BAT01            Ｈサイズ 040 Ｖサイズ 040
	dc.b	00,$02+1

	spno	$f0+2,$0e,$0006,$f4
	spno	$08+2,$04,$0012,$fc
; BAT04            Ｈサイズ 008 Ｖサイズ 008
	spno	$00+2,$00,$0027,$0c

batsp2:
; BAT02            Ｈサイズ 032 Ｖサイズ 032
	dc.b	00,$03+1

	spno	$f8,$04,$0014,$f8
	spno	$00,$0c,$0016,$f0
	spno	$08,$04,$001a,$00
; BAT05            Ｈサイズ 008 Ｖサイズ 008
	spno	$00,$00,$0028,$0c

batsp3:
; BAT03            Ｈサイズ 024 Ｖサイズ 040
	dc.b	00,$03+1

	spno	$f8-2,$09,$001c,$f4+1
	spno	$08-2,$08,$0022,$f4
	spno	$10-2,$04,$0025,$f4
; BAT04            Ｈサイズ 008 Ｖサイズ 008
	spno	$fe-0,$00,$0027,$0c

	ifne	0
	comment				@
batsp4:
; BAT04            Ｈサイズ 008 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$00,$0027,$fc

batsp5:
; BAT05            Ｈサイズ 008 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$00,$0028,$fc
					@
	endc
;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
