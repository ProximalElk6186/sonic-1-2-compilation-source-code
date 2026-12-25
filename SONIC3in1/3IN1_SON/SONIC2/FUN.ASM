;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	fun,funpat,proppat
	xref	frameout,dualmodesub
	xref	actionsub,soundset,frameoutchk

movetimer	equ	$30
moveflag	equ	$32
pattimer	equ	$34

direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
fun:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fun_move_tbl(pc,d0.w),d1
	jmp	fun_move_tbl(pc,d1.w)
fun_move_tbl:
	dc.w	funinit-fun_move_tbl
	dc.w	funmoveh-fun_move_tbl
	dc.w	funmovev-fun_move_tbl
;--------------------------------------
funinit:
	addq.b	#word,r_no0(a0)
	move.l	#funpat,patbase(a0)
	move.w	#$6403,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	tst.b	userflag(a0)
	bpl.b	?jump
	addq.b	#word,r_no0(a0)
	move.l	#proppat,patbase(a0)
	bra.w	funmovev
?jump:
;--------------------------------------
funmoveh:
	btst.b	#1,userflag(a0)
	bne.b	?jump2
	subq.w	#1,movetimer(a0)
	bpl.b	?jump2
	move.w	#$0,pattimer(a0)
	move.w	#2*60,movetimer(a0)
	bchg.b	#0,moveflag(a0)
	beq.b	?jump2
	move.w	#3*60,movetimer(a0)
?jump2:
	tst.b	moveflag(a0)
	beq.w	?jump1
	subq.b	#1,pattim(a0)
	bpl.b	?end
	cmpi.w	#$400,pattimer(a0)
	bcc.b	?end
	addi.w	#$2a,pattimer(a0)
	move.b	pattimer(a0),pattim(a0)
	bra.b	?jump12
?jump1:
	lea	playerwk,a1
	bsr.w	?sub
	lea	playerwk2,a1
	bsr.w	?sub

	subq.b	#1,pattim(a0)
	bpl.b	?end

	move.b	#1-1,pattim(a0)		*#2-1,pattim(a0)
?jump12:
	addq.b	#1,patcnt(a0)
	cmpi.b	#6,patcnt(a0)
	bcs.b	?jump7
	move.b	#0,patcnt(a0)
?jump7:
	moveq	#0,d0
	btst.b	#0,userflag(a0)
	beq.b	?jump9
	moveq	#6-1,d0
?jump9:
	add.b	patcnt(a0),d0
	move.b	d0,patno(a0)
?end:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?sub:
	cmpi.b	#word*2,r_no0(a1)
	bcc.b	?jump6
	tst.b	playerflag(a1)
	bne.b	?jump6
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump3
	neg.w	d0
?jump3:
	addi.w	#10*8,d0
	cmpi.w	#30*8,d0		*20*8
	bcc.b	?jump6

	move.w	yposi(a1),d1
	addi.w	#12*8,d1		*2*8
	sub.w	yposi(a0),d1
	bcs.b	?jump6
	cmpi.w	#14*8,d1		*4*8
	bcc.b	?jump6

	subi.w	#10*8,d0
	bcc.b	?jump8
	not.w	d0
	add.w	d0,d0
?jump8:
	addi.w	#12*8,d0
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump4
	neg.w	d0
?jump4:
	neg.b	d0
	asr.w	#4,d0
	btst.b	#0,userflag(a0)
	beq.b	?jump5
	neg.w	d0
?jump5:
	add.w	d0,xposi(a1)
?jump6:
	rts
;--------------------------------------
funmovev:
	btst.b	#1,userflag(a0)
	bne.b	?jump2
	subq.w	#1,movetimer(a0)
	bpl.b	?jump2
	move.w	#$0,pattimer(a0)
	move.w	#2*60,movetimer(a0)
	bchg.b	#0,moveflag(a0)
	beq.b	?jump2
	move.w	#3*60,movetimer(a0)
?jump2:
	tst.b	moveflag(a0)
	beq.w	?jump1
	subq.b	#1,pattim(a0)
	bpl.b	?end
	cmpi.w	#$400,pattimer(a0)
	bcc.b	?end
	addi.w	#$2a,pattimer(a0)
	move.b	pattimer(a0),pattim(a0)
	bra.b	?jump12
?jump1:
	lea	playerwk,a1
	bsr.w	?sub
	lea	playerwk2,a1
	bsr.w	?sub

	subq.b	#1,pattim(a0)
	bpl.b	?end

	move.b	#1-1,pattim(a0)		*#2-1,pattim(a0)
?jump12:
	addq.b	#1,patcnt(a0)
	cmpi.b	#6,patcnt(a0)
	bcs.b	?jump7
	move.b	#0,patcnt(a0)
?jump7:
	moveq	#0,d0
	btst.b	#0,userflag(a0)
	beq.b	?jump9
	moveq	#6-1,d0
?jump9:
	add.b	patcnt(a0),d0
	move.b	d0,patno(a0)
?end:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?sub:
	cmpi.b	#word*2,r_no0(a1)
	bcc.b	?jump6
	tst.b	playerflag(a1)
	bne.b	?jump6
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addi.w	#08*8,d0
	cmpi.w	#16*8,d0
	bcc.b	?jump6

	moveq	#0,d1
	move.b	sysdirec5,d1
	add.w	yposi(a1),d1
	addi.w	#12*8,d1
	sub.w	yposi(a0),d1
	bcs.b	?jump6
	cmpi.w	#18*8,d1
	bcc.b	?jump6

	subi.w	#12*8,d1
	bcs.b	?jump8
	not.w	d1
	add.w	d1,d1
?jump8:
	addi.w	#12*8,d1
	neg.w	d1
	asr.w	#4,d1
	add.w	d1,yposi(a1)
	bset.b	#cd_jump,cddat(a1)
	move.w	#0,yspeed(a1)
	move.w	#1,mspeed(a1)
	tst.b	direc+1(a1)
	bne.b	?jump6
	move.b	#1,direc+1(a1)
	move.b	#0,mstno(a1)
	move.b	#128-1,direccnt(a1)
	move.b	#8,direcspd(a1)
?jump6:
	rts

;------------------------------------------------------------------------------
funpat:
	dc.w	funsp00-funpat
	dc.w	funsp01-funpat
	dc.w	funsp02-funpat
	dc.w	funsp03-funpat
	dc.w	funsp04-funpat
	dc.w	funsp05-funpat
	dc.w	funsp04-funpat
	dc.w	funsp03-funpat
	dc.w	funsp02-funpat
	dc.w	funsp01-funpat
	dc.w	funsp00-funpat
funsp00:
; 1                Hsize 008 Vsize 032
	dc.b	$00,$03

	spno	$f3,$02,$0000,$f4
; 1                Hsize 016 Vsize 032
	spno	$f0,$05,$0007,$fc
	spno	$00,$05,$1007,$fc

funsp01:
; 1R               Hsize 008 Vsize 032
	dc.b	$00,$03

	spno	$f5,$02,$1000,$f4
; 1                Hsize 016 Vsize 032
	spno	$f0,$05,$0007,$fc
	spno	$00,$05,$1007,$fc

funsp02:
; 2                Hsize 008 Vsize 032
	dc.b	$00,$03

	spno	$f0,$03,$0003,$f4
; 1                Hsize 016 Vsize 032
	spno	$f0,$05,$0007,$fc
	spno	$00,$05,$1007,$fc

funsp03:
; 1                Hsize 008 Vsize 032
	dc.b	$00,$03

	spno	$f3,$02,$0000,$f4
; 2                Hsize 016 Vsize 032
	spno	$f0,$05,$000b,$fc
	spno	$00,$05,$100b,$fc

funsp04:
; 1R               Hsize 008 Vsize 032
	dc.b	$00,$03

	spno	$f5,$02,$1000,$f4
; 2                Hsize 016 Vsize 032
	spno	$f0,$05,$000b,$fc
	spno	$00,$05,$100b,$fc

funsp05:
; 2                Hsize 008 Vsize 032
	dc.b	$00,$03

	spno	$f0,$03,$0003,$f4
; 2                Hsize 016 Vsize 032
	spno	$f0,$05,$000b,$fc
	spno	$00,$05,$100b,$fc


proppat:
	dc.w	propsp00-proppat
	dc.w	propsp01-proppat
	dc.w	propsp02-proppat
	dc.w	propsp03-proppat
	dc.w	propsp04-proppat
	dc.w	propsp05-proppat
	dc.w	propsp04-proppat
	dc.w	propsp03-proppat
	dc.w	propsp02-proppat
	dc.w	propsp01-proppat
	dc.w	propsp00-proppat
propsp00:
; 1                Hsize 032 Vsize 008
	dc.b	$00,$03

	spno	$f4,$08,$000f,$f3
; 1                Hsize 032 Vsize 016
	spno	$fc,$05,$0016,$f0
	spno	$fc,$05,$0816,$00

propsp01:
; 1R               Hsize 032 Vsize 008
	dc.b	$00,$03

	spno	$f4,$08,$080f,$f5
; 1                Hsize 032 Vsize 016
	spno	$fc,$05,$0016,$f0
	spno	$fc,$05,$0816,$00

propsp02:
; 2                Hsize 032 Vsize 008
	dc.b	$00,$03

	spno	$f4,$0c,$0012,$f0
; 1                Hsize 032 Vsize 016
	spno	$fc,$05,$0016,$f0
	spno	$fc,$05,$0816,$00

propsp03:
; 1                Hsize 032 Vsize 008
	dc.b	$00,$03

	spno	$f4,$08,$000f,$f3
; 2                Hsize 032 Vsize 016
	spno	$fc,$05,$001a,$f0
	spno	$fc,$05,$081a,$00

propsp04:
; 1R               Hsize 032 Vsize 008
	dc.b	$00,$03

	spno	$f4,$08,$080f,$f5
; 2                Hsize 032 Vsize 016
	spno	$fc,$05,$001a,$f0
	spno	$fc,$05,$081a,$00

propsp05:
; 2                Hsize 032 Vsize 008
	dc.b	$00,$03

	spno	$f4,$0c,$0012,$f0
; 2                Hsize 032 Vsize 016
	spno	$fc,$05,$001a,$f0
	spno	$fc,$05,$081a,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
