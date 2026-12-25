;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	bbat,bbatpat

	xref	patchg,frameoutchk,speedset,emycol_d,frameout
	xref	actionsub,actwkchk,random,sinset,speedset2

timer		equ	$2a		;2: a timer
timer2		equ	$2c		;2: a second timer
yposi_m		equ	$2e		;2: the master y position
dir		equ	$3d		;1
cntr		equ	$3e		;1: counter
bat_direc	equ	$3f		;1: the direc. for the hover

bbat:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	bat_move_tbl(pc,d0.w),d1
		jmp	bat_move_tbl(pc,d1.w)
bat_move_tbl:
		dc.w	batinit-bat_move_tbl
		dc.w	batmove-bat_move_tbl
		dc.w	batattack-bat_move_tbl

batinit:
	move.l	#bbatpat,patbase(a0)		; our pattern base 
	move.w	#$2530,sproffset(a0)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
	move.b	#16,sprvs(a0)
	move.b	#08,sprhs(a0)
	addq.b	#word,r_no0(a0)
	move.w	yposi(a0),yposi_m(a0)
	rts


batmove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	batmove_tbl(pc,d0.w),d1
	jsr	batmove_tbl(pc,d1.w)

	bsr	setposi
	lea	batchg,a1			
	bsr.w	patchg
	bra	frameoutchk

batmove_tbl:
	dc.w	bathover-batmove_tbl
	dc.w	batflap-batmove_tbl
	dc.w	batseek-batmove_tbl

setposi:
	move.b	bat_direc(a0),d0	
	jsr	sinset			
	asr.w	#6,d0			
	add.w	yposi_m(a0),d0		
	move.w	d0,yposi(a0)		
	addq.b	#4,bat_direc(a0)	
	rts

seekchk:
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	cmp.w	#128,d0
	bgt.s	.end
	cmp.w	#-128,d0
	blt.s	.end
	move.b	#word*2,r_no1(a0)
	move.b	#2,mstno(a0)			; 
	move.w	#8,timer(a0)			; 
	move.b	#0,cntr(a0)			; 
.end
	rts	


batattack:
	bsr	moveset
	bsr	direcchg
	bsr	fixme
	bsr	speedset2
	lea	batchg,a1			
	bsr.w	patchg
	bra	frameoutchk
	rts

fixme
	tst.b	dir(a0)
	beq.s	.end
	bset	#af_lrrev,actflg(a0)
	bset	#cd_left,cddat(a0)
.end
	rts

attackchk:
	sub.w	#1,timer2(a0)
	bpl.s	.end
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	cmp.w	#96,d0
	bgt.s	.gone
	cmp.w	#-96,d0
	blt.s	.gone
	tst.w	d0
	bpl.s	.cnt
	st	dir(a0)
.cnt
	move.b	#$40,bat_direc(a0)
	move.w	#$400,mspeed(a0)
	move.b	#word*2,r_no0(a0)
	move.b	#3,mstno(a0)
	move.w	#12,timer(a0)
	move.b	#1,cntr(a0)
	moveq	#0,d0
.end
	rts

.gone
	cmp.w	#128,d0
	bgt.s	.norm
	cmp.w	#-128,d0
	bgt.s	.end
.norm
	move.b	#1,mstno(a0)
	move.b	#0,r_no1(a0)
	move.w	#24,timer(a0)
	rts

direcchg:
	tst.b	dir(a0)
	bne.s	.rt
	moveq	#0,d0
	move.b	bat_direc(a0),d0
	cmp.w	#$c0,d0
	bge.s	.done
	addq.b	#2,d0
	move.b	d0,bat_direc(a0)
.end
	rts
.rt
	moveq	#0,d0
	move.b	bat_direc(a0),d0
	cmp.w	#$c0,d0
	beq.s	.done
	subq.b	#2,d0
	move.b	d0,bat_direc(a0)
	rts
.done
	sf	dir(a0)
	move.b	#0,mstno(a0)
	move.b	#word*1,r_no0(a0)
	move.b	#0,r_no1(a0)
	move.w	#24,timer(a0)
	move.b	#1,mstno(a0)
	bclr	#af_lrrev,actflg(a0)
	bclr	#cd_left,cddat(a0)
	rts

moveset:
	move.b	bat_direc(a0),d0
	jsr	sinset
	muls	mspeed(a0),d1
	asr.l	#8,d1
	move.w	d1,xspeed(a0)
	muls	mspeed(a0),d0
	asr.l	#8,d0
	move.w	d0,yspeed(a0)
	rts


bathover:
	sub.w	#1,timer(a0)
	bpl.s	.end
	bsr	seekchk
	beq.s	.end
	jsr	random
	and.b	#$ff,d0
	bne.s	.end
	move.w	#24,timer(a0)
	move.w	#30,timer2(a0)			; a delay before we attack
	addq.b	#word,r_no1(a0)
	move.b	#1,mstno(a0)
	move.b	#0,cntr(a0)
.end
	rts		

batflap:
	subq.b	#1,timer(a0)
	bpl.s	.end
	subq.b	#word,r_no1(a0)			; 
.end
	rts

batseek:
	bsr	attackchk
	beq.s	.cnt
	
	sub.w	#1,timer(a0)
	bne.s	.cnt
	move.b	cntr(a0),d0
	beq.s	.here
	move.b	#0,cntr(a0)
	move.w	#8,timer(a0)
	bset	#af_lrrev,actflg(a0)
	bset	#cd_left,cddat(a0)
	rts
.here
	move.b	#1,cntr(a0)
	move.w	#12,timer(a0)
	bclr	#af_lrrev,actflg(a0)
	bclr	#cd_left,cddat(a0)
.cnt
	rts

	
	


batchg:
	dc.w	batchg00-batchg
	dc.w	batchg01-batchg
	dc.w	batchg02-batchg
	dc.w	batchg03-batchg

batchg00:
	dc.b	2-1
	dc.b	00,05,-1

batchg01:
	dc.b	2-1
	dc.b	01,06,01,06,02,07,02,07,01,06,01,06,-3,00

batchg02:
	dc.b	2-1
	dc.b	01,06,01,06,02,07,03,08,04,09,04,09,03,08,-2,10

batchg03:
	dc.b	4-1
	dc.b	10,11,12,13,14,-1
	even

bbatpat:
	dc.w	batsp00-bbatpat
	dc.w	batsp01-bbatpat
	dc.w	batsp02-bbatpat
	dc.w	batsp03-bbatpat
	dc.w	batsp04-bbatpat
	dc.w	batsp05-bbatpat
	dc.w	batsp06-bbatpat
	dc.w	batsp07-bbatpat
	dc.w	batsp08-bbatpat
	dc.w	batsp09-bbatpat
	dc.w	batsp10-bbatpat
	dc.w	batsp11-bbatpat
	dc.w	batsp12-bbatpat
	dc.w	batsp13-bbatpat
	dc.w	batsp14-bbatpat
;	
;	Map table
;
batsp00:
; BA1              Hsize 064 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0004,$f8
	spno	$f0,$0b,$0008,$05
	spno	$f0,$0b,$0808,$e3

batsp01:
; BA2              Hsize 080 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0004,$f8
	spno	$f6,$0d,$0014,$05
	spno	$f6,$0d,$0814,$db

batsp02:
; BA3              Hsize 080 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0004,$f8
	spno	$f8,$0d,$001c,$04
	spno	$f8,$0d,$081c,$dc

batsp03:
; BA4              Hsize 048 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0004,$f8
	spno	$f8,$05,$0024,$ec
	spno	$f8,$05,$0028,$04

batsp04:
; BA5              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f8,$01,$002c,$00		; old x = 8
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$0004,$f8

batsp05:
; BB1              Hsize 064 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$002e,$f8
	spno	$f0,$0b,$0008,$05
	spno	$f0,$0b,$0808,$e3

batsp06:
; BB2              Hsize 080 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$002e,$f8
	spno	$f6,$0d,$0014,$05
	spno	$f6,$0d,$0814,$db

batsp07:
; BB3              Hsize 080 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$002e,$f8
	spno	$f8,$0d,$001c,$04
	spno	$f8,$0d,$081c,$dc


batsp08:
; BB4              Hsize 048 Vsize 032
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$002e,$f8
	spno	$f8,$05,$0028,$04
	spno	$f8,$05,$0024,$ec

batsp09:
; BB5              Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f8,$01,$002c,$00		; old x = 8
	spno	$f0,$05,$0000,$f8
	spno	$00,$05,$002e,$f8

batsp10:
; BC1              Hsize 080 Vsize 032
	dc.b	$00,$03

	spno	$f0,$07,$0032,$f8
	spno	$f8,$0d,$001c,$04
	spno	$f8,$0d,$081c,$dc

batsp11:
; BC2              Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$07,$0032,$f8
	spno	$f8,$05,$0028,$04
	spno	$f8,$05,$0024,$ec

batsp12:
; BC3              Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f8,$01,$002c,$00		; old x = 8
	spno	$f0,$07,$0032,$f8

batsp13:
; BC3 rev          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f8,$01,$082c,$f8		; old x = 8
	spno	$f0,$07,$0032,$f8

batsp14:
; BC2 rev          Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$07,$0032,$f8
	spno	$f8,$05,$0828,$ec
	spno	$f8,$05,$0824,$04


