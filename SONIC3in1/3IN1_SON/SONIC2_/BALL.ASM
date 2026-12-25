;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	bball,bballpat

	xref	patchg,frameoutchk,dualmodesub
	xref	speedset,emycol_d,emycol_l,emycol_r

bball:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ball_move_tbl(pc,d0.w),d1
	jmp	ball_move_tbl(pc,d1.w)
ball_move_tbl:
	dc.w	ballinit-ball_move_tbl
	dc.w	ballmove-ball_move_tbl

ballinit:
	move.l	#bballpat,patbase(a0)
	move.w	#$04c6,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$28/2,sprhsize(a0)
	move.b	#12,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.b	#12,colino(a0)
	addq.b	#word,r_no0(a0)
	move.b	#$40,direc(a0)
	move.w	#-$100,xspeed(a0)
	move.w	#$100,yspeed(a0)
	rts
ballmove:
	bsr	speedset
	bsr	checkhit
	lea	ballchg,a1
	bsr.w	patchg
	bra	frameoutchk

checkhit
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	tst.w	xspeed(a0)
	bpl.s	.rt
	neg.w	d3
	bsr	emycol_l
	tst.w	d1
	bmi.s	.here
	move.w	xposi(a0),d1
	sub.w	#12,d1
	bgt.s	.checkdn
	bra.s	.here

.rt
	bsr	emycol_r
	tst.w	d1
	bmi.s	.here
	move.w	scralim_right,d1
	sub.w	#12,d1
	sub.w	xposi(a0),d1
	bgt.s	.checkdn
.here
	add.w	d1,xposi(a0)
	neg.w	xspeed(a0)
	bchg	#cd_left,cddat(a0)
.checkdn
	bsr	emycol_d
	tst.w	d1
	bpl.s	.cnt
	add.w	d1,yposi(a0)
	move.w	#-$600,yspeed(a0)
.cnt
	rts

ballchg:
	dc.w	ballchg0-ballchg

ballchg0:
	dc.b	4-1
	dc.b	2,1,0,-1
	even


bballpat:
	dc.w	ballsp0-bballpat
	dc.w	ballsp1-bballpat
	dc.w	ballsp2-bballpat
;
;	Map table
;
ballsp0:
; BALL.01          Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0000,$f4

ballsp1:
; BALL.02          Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0009,$f4

ballsp2:
; BALL.03          Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0012,$f4


