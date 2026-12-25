;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	bubbler,bubblerpat

	xref	frameoutchk,dualmodesub,patchg,frameout
	xref	speedset2,actwkchk

timer	equ	$2a

bubbler:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bubbler_move_tbl(pc,d0.w),d1
	jmp	bubbler_move_tbl(pc,d1.w)
bubbler_move_tbl:
	dc.w	bubblerinit-bubbler_move_tbl
	dc.w	bubblermove-bubbler_move_tbl
	dc.w	bubblerexp-bubbler_move_tbl

bubblerinit:
	move.l	#bubblerpat,patbase(a0)
	move.w	#$24f9,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$28/2,sprhsize(a0)
	move.b	#12,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.b	#12,colino(a0)
	addq.b	#word,r_no0(a0)
	move.b	#0,mstno(a0)
	move.w	#182-1,timer(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bmi.s	.end
	bset	#cd_left,cddat(a0)
.end
	rts

bubblermove:
	sub.w	#1,timer(a0)
	bmi.s	.done
	cmp.w	#182-88,timer(a0)
	bne.s	.cnt
	sub.w	#4,yposi(a0)
.cnt
	cmp.w	#182-98,timer(a0)
	bne.s	.cnt2
	sub.w	#4,yposi(a0)	
.cnt2
	lea	bubblerchg,a1
	bsr.w	patchg
	bra	frameoutchk
.done
	addq.b	#word,r_no0(a0)
	move.b	#0,r_no1(a0)
	move.b	#8,patno(a0)
	move.w	#4,timer(a0)
	bra	frameoutchk

bubblerexp:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	bubblerexp_tbl(pc,d0.w),d1
	jmp	bubblerexp_tbl(pc,d1.w)
bubblerexp_tbl:
	dc.w	bubblerexpinit-bubblerexp_tbl
	dc.w	bubblercloudmv-bubblerexp_tbl
	dc.w	lastexp-bubblerexp_tbl

positbl:
	dc.w	-4,-4,8,0,-4,4
speedtbl
	dc.w	-$20,$20,-$30,$20,$20,$20
bubblerexpinit:
	move.l	d7,-(sp)
	moveq	#3-1,d7
	lea	positbl,a2
	lea	speedtbl,a3
.loop
	bsr	actwkchk
	bne.s	.out
	move.b	(a0),(a1)
	move.b	#word*2,r_no0(a1)
	move.b	#word,r_no1(a1)	
	move.l	#bubblerpat,patbase(a1)
	move.w	#$24f9,sproffset(a1)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$28/2,sprhsize(a1)
	move.b	#12,sprvs(a1)
	move.b	#08,sprhs(a1)
	move.w	xposi(a0),d1
	add.w	(a2)+,d1
	move.w	d1,xposi(a1)
	move.w	yposi(a0),d1
	add.w	(a2)+,d1
	move.w	d1,yposi(a1)
	move.w	(a3)+,xspeed(a1)
	move.w	(a3)+,yspeed(a1)
	move.b	#9,patno(a1)
	dbra	d7,.loop	
.out
	move.l	(sp)+,d7
	move.b	#word*2,r_no1(a0)
	bra	frameoutchk

lastexp:
	sub.w	#1,timer(a0)
	beq	frameout
	bra	frameoutchk	

bubblercloudmv:
	bsr	speedset2
	bra	frameoutchk


bubblerchg:
	dc.w	bubblerchg0-bubblerchg

bubblerchg0:
	dc.b	2-1
	dc.b	0,0,0,0,1,1,1,1,1,1,1
	dc.b	0,0,0,0,1,1,1,1,1,1,1
	dc.b	0,0,0,0,1,1,1,1,1,1,1
	dc.b	2,2,2,2,2,3,3,3,3,3

	dc.b	4,4,4,4,4,5,5,5,5,5
	dc.b	6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
	dc.b	6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
	dc.b	7,7,8,8,7,7,8,8,-1
	even

bubblerpat:
	dc.w	bubblersp0-bubblerpat
	dc.w	bubblersp1-bubblerpat
	dc.w	bubblersp2-bubblerpat
	dc.w	bubblersp3-bubblerpat
	dc.w	bubblersp4-bubblerpat
	dc.w	bubblersp5-bubblerpat
	dc.w	bubblersp6-bubblerpat
	dc.w	bubblersp7-bubblerpat
	dc.w	bubblersp8-bubblerpat
	dc.w	bubblersp9-bubblerpat

bubblersp0:
	dc.b	$00,$01
	spno	$fc,$00,$0000,$fc
bubblersp1:
	dc.b	$00,$01
	spno	$fc,$00,$0001,$fc
bubblersp2:
	dc.b	$00,$01
	spno	$fc,$04,$0002,$f8
bubblersp3:
	dc.b	$00,$03
	spno	$f8,$00,$0001,$fc
	spno	$fc,$04,$0002,$fa
	spno	$fc,$04,$0002,$f6
bubblersp4:
	dc.b	$00,$03
	spno	$00,$04,$0002,$fc
	spno	$00,$04,$0002,$f4
	spno	$f8,$05,$0004,$f8
bubblersp5:
	dc.b	$00,$03
	spno	$04,$04,$0002,$fe
	spno	$04,$04,$0002,$f2
	spno	$f6,$05,$0004,$f8
bubblersp6:
	dc.b	$00,$04
	spno	$02,$04,$0002,$f8
	spno	$04,$04,$0002,$00
	spno	$04,$04,$0002,$f0
	spno	$f5,$09,$0008,$f4
bubblersp7:
	dc.b	$00,$03
	spno	$f8,$09,$000e,$f4
	spno	$fc,$09,$000e,$f8
	spno	$fc,$09,$000e,$f0
bubblersp8:
	dc.b	$00,$01
	spno	$f8,$09,$000e,$f4
bubblersp9:
	dc.b	$00,$01
	spno	$f8,$05,$0014,$f8
		
	

 IFNE 0
;
;	Map table
;
bubblersp0:
; BUB.1            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0000,$fc

bubblersp1:
; BUB.2            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0001,$fc

bubblersp2:
; BUB.3            Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0002,$f8

bubblersp3:
; BUB.4            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

bubblersp4:
; BUBFACE          Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0008,$f4

bubblersp5:
; BUBPOP           Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$000e,$f4

bubblersp6:
; BUBCLOUD         Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0014,$f8

 ENDC
