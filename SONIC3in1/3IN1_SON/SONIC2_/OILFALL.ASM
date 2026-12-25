;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	oilfall,oilfallpat
	xref	frameout,frameoutchk,atariridesub,atariridesub2
	xref	actionsub,patchg,soundset,scronchk,dualmodesub

;------------------------------------------------------------------------------
oilfall:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	oilfall_move_tbl(pc,d0.w),d1
	jmp	oilfall_move_tbl(pc,d1.w)
oilfall_move_tbl:
	dc.w	oilfallinit-oilfall_move_tbl
	dc.w	oilfallmove-oilfall_move_tbl
oilfallinit:
	addq.b	#word,r_no0(a0)
	move.l	#oilfallpat,patbase(a0)
	move.w	#$23ae,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$40/2,sprhsize(a0)
	move.w	xposi(a0),xoffset(a0)
	move.b	#0,sprpri(a0)

	move.b	#$100/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
oilfallmove:
	tst.w	dualmode		; dual mode check
	bne.s	.frameoutd

	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
.frameoutd:
	move.w	xposi(a0),d1
	move.w	d1,d2
	subi.w	#$40,d1
	addi.w	#$40,d2

	move.b	userflag(a0),d3

	move.b	#0,patno(a0)
	move.w	playerwk+xposi,d0
	cmp.w	d1,d0
	bcs.s	.jump
	cmp.w	d2,d0
	bcc.s	.jump
	move.b	#1,patno(a0)
	add.b	d3,patno(a0)
	bra.w	actionsub
.jump:
	move.w	playerwk2+xposi,d0
	cmp.w	d1,d0
	bcs.s	.end
	cmp.w	d2,d0
	bcc.s	.end
	move.b	#1,patno(a0)
.end:
	add.b	d3,patno(a0)
	bra.w	actionsub

;------------------------------------------------------------------------------
oilfallpat:
	dc.w	oilfallsp00-oilfallpat
	dc.w	oilfallsp01-oilfallpat
	dc.w	oilfallsp02-oilfallpat
	dc.w	oilfallsp03-oilfallpat
	dc.w	oilfallsp04-oilfallpat
	dc.w	oilfallsp05-oilfallpat
	dc.w	oilfallsp06-oilfallpat
	dc.w	oilfallsp07-oilfallpat

oilfallsp00:
; OIL_FBAS         Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0006,$f0

oilfallsp00:
; OIL_FALL         Hsize 024 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$0000,$f4
	spno	$f8,$0d,$0006,$f0




oilfallsp01:
; OIL_FBAS         Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0006,$f0

oilfallsp02:
; SM_DROP          Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$000e,$fc

oilfallsp03:
; LG_DROP          Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$000f,$fc

